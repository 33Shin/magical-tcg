extends Effect
## Each player fills their Bench with Basic creatures taken at random from their deck
## (all of them, if there are too few), then shuffles the deck.


func _basics(g: Game, q: int) -> Array:
	var deck: Array = g.P[q].deck
	return range(deck.size()).filter(func(k: int) -> bool: return DB.matches(deck[k], "basic"))


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	for q: int in [int(x.p), 1 - int(x.p)]:
		var pl: Dictionary = g.P[q]
		var deck: Array = pl.deck
		var put := 0
		while pl.bench.size() < Game.BENCH_MAX and not g.over:
			var idx := _basics(g, q)
			if idx.is_empty():
				break
			var at: int = g.rules.any_of(idx)
			var d: Dictionary = deck[at]
			deck.remove_at(at)
			g.journal.note(I18n.t("P%d's %s comes out of the deck") % [q, d.name])
			var c := g.rules.make_card(d, q)
			c.snap(g.rules.deck_top(q), Card.FLAT_DOWN, Game.PILE_S)
			g.table.update_deck(q)
			g.sfx("draw", -4.0, 0.7)
			await g.moves.place_basic(q, c)
			put += 1
		if put > 0:
			g.rules.mix(deck)
			await g.table.shuffle_anim(q)


## Good when it fills our Bench more than theirs.
func ai_score(g: Game, x: Dictionary, _op: Dictionary) -> float:
	var p: int = x.p
	var mine := mini(Game.BENCH_MAX - g.P[p].bench.size(), _basics(g, p).size())
	var theirs: int = Game.BENCH_MAX - g.P[1 - p].bench.size()
	return 6.0 * float(mine - theirs)
