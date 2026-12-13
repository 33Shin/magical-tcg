class_name GameJournal
extends RefCounted
## The game log and the replay. note() keeps every line of what happened. The log panel
## shows them in the player's words; the replay file written when the game ends holds
## them as they are, with the decks, the seed and the result. Nothing plays a replay
## back yet.

var g: Game

## Every name the log may meet, longest first: [name, kind].
var _log_names: Array = []
## For each line of game_log, the Card behind each of its `cards` (null if none).
var _log_refs: Array = []
## Where replays are kept.
const REPLAY_DIR := "user://replays"
## Verbs in the log that do not just drop an "s" after "You".
const LOG_VERBS := {"has": "have", "goes": "go", "searches": "search", "switches": "switch", "attaches": "attach"}


func _init(game: Game) -> void:
	g = game


## Keep a line of what happened. `a` and `b` are the cards it is about (a Card, or a
## card's data for one that is not on the table): the log shows them beside the line.
func note(msg: String, a: Variant = null, b: Variant = null) -> void:
	var t := 0
	if g.P.size() == 2 and not g.setup:
		t = g.P[0].turns + g.P[1].turns
	var said := _log_marked(log_line(msg))
	var about: Array = [a, b].filter(func(x: Variant) -> bool: return x != null)
	if about.is_empty():
		# No card was given: the ones the line names are shown.
		for piece: Array in said:
			if piece[1] == "card" and about.size() < 2:
				var live := _card_named(piece[0])
				var d := DB.card(DB.id_of_name(piece[0]))
				if live != null:
					about.append(live)
				elif not d.is_empty():
					about.append(d)
	var cards: Array = []
	var refs: Array = []
	for x: Variant in about:
		cards.append(_log_card(x))
		refs.append(x if x is Card else null)
	var e := {"turn": t, "player": g.turn_p, "text": msg, "cards": cards}
	g.game_log.append(e)
	_log_refs.append(refs)
	if g.hud != null:
		var mine: bool = g.turn_p == 0
		if msg.begins_with("P0") or msg.ends_with("(P0)"):
			mine = true
		elif msg.begins_with("P1") or msg.ends_with("(P1)"):
			mine = false
		var head := tr("Before the first turn") if t == 0 else tr("Turn %d  ·  %s") % [t, tr("you") if g.turn_p == 0 else tr("the opponent")]
		g.hud.log_add({"head": head, "mine": mine, "text": said, "cards": cards})
	if g.verbose:
		print("[P%d t%d] %s" % [g.turn_p, g.P[g.turn_p].turns, msg])


## A line of the log cut into pieces, [words, kind]: kind is "card", "attack" or
## "ability" for a name (the log panel puts it on a block of that kind's colour) and
## "" for the words between.
func _log_marked(text: String) -> Array:
	if _log_names.is_empty():
		var seen := {}
		for d: Dictionary in DB.CARDS:
			for n: String in [String(d.name), DB.species_of(d)]:
				if not seen.has(n):
					seen[n] = "card"
			for atk: Dictionary in d.get("attacks", []):
				if not seen.has(atk.name):
					seen[atk.name] = "attack"
			var ab: Dictionary = d.get("ability", {})
			if ab.has("name") and not seen.has(ab.name):
				seen[ab.name] = "ability"
		for n: String in seen:
			if n.length() >= 3:
				_log_names.append([n, seen[n]])
		_log_names.sort_custom(func(x: Array, y: Array) -> bool: return String(x[0]).length() > String(y[0]).length())
	# Whole names only, the longest first, none inside another.
	var spans: Array = []
	for pair: Array in _log_names:
		var n: String = pair[0]
		var at := text.find(n)
		while at >= 0:
			var end := at + n.length()
			var whole := (at == 0 or not _is_letter(text[at - 1])) and (end == text.length() or not _is_letter(text[end]))
			var free := whole
			for sp: Array in spans:
				if at < sp[1] and end > sp[0]:
					free = false
			if free:
				spans.append([at, end, pair[1]])
			at = text.find(n, end)
	spans.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var out: Array = []
	var from := 0
	for sp: Array in spans:
		if sp[0] > from:
			out.append([text.substr(from, sp[0] - from), ""])
		out.append([text.substr(sp[0], sp[1] - sp[0]), sp[2]])
		from = sp[1]
	if from < text.length():
		out.append([text.substr(from), ""])
	return out


func _is_letter(ch: String) -> bool:
	return ch.to_lower() != ch.to_upper() or ch.is_valid_int()


## The creature in play with this name (null if there is none).
func _card_named(n: String) -> Card:
	for p in g.P.size():
		for c: Card in g.rules.creatures(p):
			if c.data.name == n:
				return c
	return null


## A creature's HP has changed: the line of the log that told of it (the latest one
## about this creature, a few lines back at most) shows the new HP.
func log_hurt(c: Card) -> void:
	for i in range(g.game_log.size() - 1, maxi(g.game_log.size() - 6, -1), -1):
		var k: int = _log_refs[i].find(c)
		if k >= 0:
			g.game_log[i].cards[k].hp = maxi(c.hp, 0)
			if g.hud != null:
				g.hud.log_state(i, k, g.game_log[i].cards[k])
			return


## A card as the log keeps it, as it is at this moment: its name and, for a creature
## on the table, its HP, the Energy attached to it and what it is under. A name that
## begins with "#" is a picture that is not a card's face: "#back", "#back1" (the
## opponent's back), "#heads", "#tails".
func _log_card(x: Variant) -> Dictionary:
	if x is String:
		return {"name": x, "id": x, "unit": false, "energy": [], "status": "", "hp": 0, "max_hp": 0}
	if x is Dictionary:
		return {"name": String(x.name), "id": String(x.get("id", "")), "unit": false, "energy": [], "status": "", "hp": 0, "max_hp": 0}
	var c: Card = x
	var unit: bool = c.data.type == "unit" and c.max_hp > 0
	return {
		"name": String(c.data.name), "id": String(c.data.id), "unit": unit,
		"energy": g.rules.energy_pool(c) if unit and not c.attached.is_empty() else [],
		"status": g.status.status_text(c) if unit else "",
		"hp": maxi(c.hp, 0), "max_hp": c.max_hp, "foil": Foils.key(String(c.data.id), c.finish),
	}


## One line of the log as the player reads it: "P0 plays X" is "You play X".
func log_line(raw: String) -> String:
	var s := raw
	if s.begins_with("KO ") and s.ends_with(")") and s.rfind(" (P") > 0:
		var at := s.rfind(" (P")
		return (tr("Your %s is defeated") if s[at + 3] == "0" else tr("The opponent's %s is defeated")) % s.substr(3, at - 3)
	if s.begins_with("GAME OVER, winner P"):
		return (tr("Game over: you win. %s") if s[19] == "0" else tr("Game over: the opponent wins. %s")) % s.substr(s.find(": ") + 2)
	if I18n.lang() != "en":
		# A translated line keeps P0 / P1 for the players (the rewording below is
		# English grammar): they are named in its place.
		if s.begins_with("P0"):
			s = tr("You") + s.substr(2)
		elif s.begins_with("P1"):
			s = tr("The opponent") + s.substr(2)
		return s.replace("P0", tr("you")).replace("P1", tr("the opponent"))
	if s.begins_with("P0's "):
		s = "Your " + s.substr(5)
	elif s.begins_with("P1's "):
		s = "The opponent's " + s.substr(5)
	elif s.begins_with("P0 "):
		var rest := s.substr(3)
		var verb := rest.get_slice(" ", 0)
		var plain: String = LOG_VERBS.get(verb, verb.trim_suffix("s"))
		s = "You " + plain + rest.substr(verb.length()).replace(" their ", " your ")
	elif s.begins_with("P1 "):
		s = "The opponent " + s.substr(3)
	s = s.replace("P0's", "your").replace("P1's", "the opponent's")
	return s[0].to_upper() + s.substr(1)


## Write the game to a replay file and return where it went ("" if it could not be
## written). end_game() does this once the game is over.
func save_replay() -> String:
	if g.replay_decks.size() < 2:
		return ""
	DirAccess.make_dir_recursive_absolute(REPLAY_DIR)
	var names: Array = []
	for d: Dictionary in g.replay_decks:
		names.append(String(d.name).validate_filename().replace(" ", "_").substr(0, 28))
	var path := "%s/%s_%s_vs_%s.json" % [REPLAY_DIR, g.replay_stamp, names[0], names[1]]
	var data := {
		"game": "Aetherfall", "format": 2, "started": g.replay_stamp, "seed": str(g.replay_seed),
		"online": g.online, "battleground": g.ground_id, "first_player": g.first_p,
		"players": [{"who": "you", "deck": g.replay_decks[0]}, {"who": "opponent", "deck": g.replay_decks[1]}],
		"turns": g.P[0].turns + g.P[1].turns if g.P.size() == 2 else 0,
		"result": g.replay_result,
		"log": g.game_log,
	}
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("Could not write the replay %s" % path)
		return ""
	f.store_string(JSON.stringify(data, " ") + "\n")
	f.close()
	return ProjectSettings.globalize_path(path)


## A deck as a replay keeps it: its name, and how many of each card (by id).
func replay_deck(deck: Dictionary) -> Dictionary:
	var counts := {}
	for c: Dictionary in deck.cards:
		counts[c.id] = int(counts.get(c.id, 0)) + 1
	return {"name": String(deck.name), "cards": counts}
