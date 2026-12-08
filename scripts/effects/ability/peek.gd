extends Effect
## Look at one of: the top card of either deck, a random card in the opponent's hand,
## or one of either player's Prize cards (a person chooses which one).


func _choices(g: Game, p: int) -> Array:
	var out: Array = []
	if not g.P[p].deck.is_empty():
		out.append([I18n.t("The top card of your deck"), "deck", p])
	if not g.P[1 - p].deck.is_empty():
		out.append([I18n.t("The top card of the opponent's deck"), "deck", 1 - p])
	if not g.P[1 - p].hand.is_empty():
		out.append([I18n.t("A random card in the opponent's hand"), "hand", 1 - p])
	if not g.P[p].prizes.is_empty():
		out.append([I18n.t("One of your Sigils"), "prize", p])
	if not g.P[1 - p].prizes.is_empty():
		out.append([I18n.t("One of the opponent's Sigils"), "prize", 1 - p])
	return out


func can_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	return not _choices(g, c.owner_id).is_empty()


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	var p := c.owner_id
	var opts := _choices(g, p)
	if opts.is_empty():
		return
	var pick: Array = opts[0]
	if g.human(p):
		pick = opts[await g.choices.choose_option(ab.name, opts.map(func(o: Array) -> String: return o[0]),
				opts.map(func(o: Array) -> String: return "sigil" if o[1] == "prize" else String(o[1])))]
	var q: int = pick[2]
	var d: Dictionary
	match pick[1]:
		"deck":
			d = g.P[q].deck[-1]
		"hand":
			d = (g.rules.any_of(g.P[q].hand) as Card).data
		_:
			var prizes: Array = g.P[q].prizes
			if g.human(p):
				# Picked in the Sigil window, where each Sigil sits on its numbered spot,
				# and turned over there for the person at this screen.
				var at: int = await g.combat.look_at_sigil(q, pick[0], I18n.t("Look at which Sigil?"))
				d = (prizes[clampi(at, 0, prizes.size() - 1)] as Card).data
			else:
				d = (g.rules.any_of(prizes) as Card).data
	g.journal.note(I18n.t("P%d looks at a card: %s") % [p, String(pick[0]).to_lower()])
	# A Sigil has been looked at already, in its window.
	if g.mine(p) and pick[1] != "prize":
		g.hud.show_cards(pick[0], [g.table.tile(d)], false)


## The AI has no use for what it sees.
func ai_use(_g: Game, _c: Card, _ab: Dictionary) -> bool:
	return false
