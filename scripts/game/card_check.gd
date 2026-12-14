class_name GameCardCheck
extends RefCounted
## `--card-check=<filter>`: plays every card the filter names on a fresh, staged board,
## once with a person's windows (answered here, as a player would) and once by the AI,
## and writes what each play changed. The filter is an id prefix ("din") or a list of
## ids ("din-194,din-010"). `--card-out=<file>` names the report (default
## user://card_check.txt). Every attack, active ability, ability on entering play,
## Tactic and Crystal is played; a creature with a passive is attacked by the opponent
## and then attacks once itself. A play that waits too long is reported as HANG.
##
## Each line of the report: the card, how it was played, then what changed (hands,
## decks, Ashes, Sigils, creatures with HP, conditions, marks and bound cards) and the
## log lines the play wrote. Errors go to the console between "@@CARD" lines, so a log
## file shows which play raised them.

var g: Game
var out: Array[String] = []
## The id of the card being played, for the console marker.
var _now := ""
var _answering := false
var _done := false
var _rng := RandomNumberGenerator.new()
var _foe_id := ""
var _basics := {}
var _filler: Array = []
## Windows the person was shown during the play being checked.
var _windows := 0
## Which round this is (`--card-round=`): menus are answered with the first option in
## round 0, the last in round 1, one at random after that.
var round_n := 0
## `--card-snap=<dir>`: a screenshot of each card window as it opens, named by the play.
var snap_dir := ""
## Attack and ability steps that look through the deck.
const DECK_OPS := ["call", "evolve_from_deck", "attach_from_deck", "search", "fetch", "rebirth", "dig", "topdeck", "scry"]


func _init(game: Game) -> void:
	g = game


func run(filter: String, path: String) -> void:
	var ids: Array = []
	for d: Dictionary in DB.CARDS:
		var id := String(d.id)
		if filter.contains(","):
			if Array(filter.split(",")).has(id):
				ids.append(id)
		elif id.begins_with(filter) or id == filter:
			ids.append(id)
	_prepare()
	_answering = true
	_answer()
	for id: String in ids:
		for mode: String in ["you", "ai"]:
			for play: Dictionary in _plays(DB.card(id)):
				await _check(id, mode, play)
	_answering = false
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("\n".join(out) + "\n")
	f.close()
	print("CARDCHECK done: %d lines in %s" % [out.size(), ProjectSettings.globalize_path(path)])


## The ways card data `d` is played: one dictionary per play.
func _plays(d: Dictionary) -> Array:
	var plays: Array = []
	match String(d.type):
		"unit":
			var ab: Dictionary = d.get("ability", {})
			for i in d.get("attacks", []).size():
				plays.append({"how": "atk", "i": i})
				for op: Dictionary in d.attacks[i].get("fx", []):
					if String(op.op) in DECK_OPS:
						plays.append({"how": "atk", "i": i, "thin": true})
						break
			if not ab.is_empty():
				match String(ab.kind):
					"active":
						plays.append({"how": "abil"})
						if String(ab.op) in DECK_OPS:
							plays.append({"how": "abil", "thin": true})
					"enter":
						plays.append({"how": "enter"})
					"passive":
						plays.append({"how": "passive"})
			if int(d.stage) > 0 and ab.get("kind", "") != "enter":
				plays.append({"how": "evolve"})
		"energy":
			plays.append({"how": "bind"})
		_:
			plays.append({"how": "play"})
			if String(d.get("fx", "")) in ["search", "digger", "topdeck", "challenge", "recycle", "scry"]:
				plays.append({"how": "play", "thin": true})
	return plays


func _prepare() -> void:
	_rng.seed = 7 + round_n
	for d: Dictionary in DB.CARDS:
		if d.type == "energy" and not d.has("provides"):
			_basics[d.elem] = d.id
	# A sturdy opponent: a Core Basic with a cheap attack.
	for d: Dictionary in DB.CARDS:
		if String(d.id).begins_with("cor-") and d.type == "unit" and int(d.stage) == 0 and d.elem == "neutral" and not d.has("ability"):
			var atks: Array = d.get("attacks", [])
			if not atks.is_empty() and atks[0].cost.size() <= 2 and int(atks[0].dmg) > 0:
				_foe_id = d.id
				break
	for d: Dictionary in DB.CARDS:
		if not String(d.id).begins_with("lab"):
			_filler.append(d.id)


# ─────────────────────────────────────────────────────────── one play ──

func _check(id: String, mode: String, play: Dictionary) -> void:
	var d := DB.card(id)
	_now = "%s %s %s%s%s" % [id, mode, play.how, str(play.get("i", "")), " thin" if play.get("thin", false) else ""]
	_windows = 0
	print("@@CARD %s" % _now)
	g.auto = mode == "ai"
	var x: Card = await _stage(d, play)
	var before := _snap()
	var log0 := g.game_log.size()
	var note := ""
	var act := Callable()
	match String(play.how):
		"atk":
			act = func() -> void: await g.combat.attack(0, int(play.i))
		"abil":
			if not g.rules.can_use_ability(x):
				note = "ABILITY NOT USABLE  "
			act = func() -> void: await g.combat.use_ability(x)
		"enter", "evolve":
			var on: Card = g.P[0].active if int(d.stage) > 0 else null
			if not g.rules.playable_by(0, x):
				note = "NOT PLAYABLE  "
			act = func() -> void: await g.moves.play_card(0, x, on)
		"passive":
			act = func() -> void:
				g.turn_p = 1
				await g.combat.attack(1, 0)
				g.turn_p = 0
				if g.P[0].active != null and g.P[1].active != null:
					await g.combat.attack(0, 0)
				await g.checkup(0)
		"bind":
			if not g.rules.playable_by(0, x):
				note = "NOT PLAYABLE  "
			act = func() -> void: await g.moves.play_card(0, x, g.P[0].active)
		"play":
			if not g.rules.playable_by(0, x):
				note = "NOT PLAYABLE  "
			act = func() -> void: await g.moves.play_card(0, x, null)
	_done = false
	_go(act)
	var t0 := Time.get_ticks_msec()
	while not _done and Time.get_ticks_msec() - t0 < 30000:
		await g.get_tree().process_frame
	if not _done:
		note += "HANG (phase %s)  " % g.phase
		push_error("CARDCHECK HANG %s" % _now)
		_unstick()
		var t1 := Time.get_ticks_msec()
		while not _done and Time.get_ticks_msec() - t1 < 5000:
			await g.get_tree().process_frame
	var said: Array = []
	for i in range(log0, g.game_log.size()):
		said.append(String(g.game_log[i].text))
	if mode == "you":
		note += "windows %d  " % _windows
	out.append("%s | %s | %s%s | log: %s" % [_now, d.name, note, _diff(before, _snap()), "; ".join(said)])
	g.over = false


func _go(act: Callable) -> void:
	await act.call()
	_done = true


## Answer whatever a stuck play is waiting for, to let it end.
func _unstick() -> void:
	g.target_chosen.emit(null)
	g.choice_made.emit(0)
	g.cards_chosen.emit([])
	g.wound_done.emit()
	g.prize_confirmed.emit()


## Answer the person's windows as they open: the first creature offered, the first
## option, as many lit cards as asked for.
func _answer() -> void:
	while _answering:
		await g.get_tree().process_frame
		if g.auto:
			continue
		match g.phase:
			"target":
				await g.wait(0.15)
				if g.phase == "target" and not g.target_opts.is_empty():
					_windows += 1
					g.target_chosen.emit(g.target_opts[0])
					await g.wait(0.1)
			"promote":
				await g.wait(0.15)
				if g.phase == "promote" and not g.P[0].bench.is_empty():
					_windows += 1
					g.target_chosen.emit(g.P[0].bench[0])
					await g.wait(0.1)
			"wound":
				await g.wait(0.15)
				if g.phase == "wound":
					_windows += 1
					g.wound_done.emit()
					await g.wait(0.1)
			"choose":
				await g.wait(0.3)
				if g.phase != "choose":
					continue
				_windows += 1
				if snap_dir != "":
					await g.wait(0.6)
					await RenderingServer.frame_post_draw
					g.get_viewport().get_texture().get_image().save_png(snap_dir.path_join("%s_%d.png" % [_now.replace(" ", "_"), _windows]))
				if g.hud.menu != null:
					var n: int = maxi(g.choices.options_open, 1)
					g.choice_made.emit(0 if round_n == 0 else (n - 1 if round_n == 1 else _rng.randi() % maxi(n, 1)))
				else:
					for i in g.hud.browser_items.size():
						if g.hud.browser_items[i].get("on", true) and g.hud.pick_sel.size() < g.hud.pick_need:
							g.hud._toggle_pick(i)
					if g.hud.btn.disabled:
						push_error("CARDCHECK %s: Confirm not lit with %d of %d picked" % [_now, g.hud.pick_sel.size(), g.hud.pick_need])
					g.hud.main_pressed.emit()
				await g.wait(0.2)
			"prize":
				await g.wait(0.3)
				if g.phase != "prize":
					continue
				_windows += 1
				if g.prize_sel.size() < g.prize_need:
					for c: Card in g.combat.prize_row:
						if g.prize_sel.size() < g.prize_need and not g.prize_sel.has(c):
							g.combat.toggle_prize(c)
				g.prize_confirmed.emit()
				await g.wait(0.3)


# ─────────────────────────────────────────────────────────── the board ──

## Clear the table and lay out the same board each time around card data `d`: player 0
## with `d` in play (a creature) or in hand, damaged creatures with Crystals, a deck
## that holds what searches look for, Ashes and Sigils; player 1 likewise.
func _stage(d: Dictionary, play: Dictionary) -> Card:
	for n in g.get_children():
		if n is Card:
			n.queue_free()
	await g.get_tree().process_frame
	g.net_cards = {}
	g.field = null
	g.combat.prize_row = []
	g.over = false
	g.setup = false
	g.busy = 0
	g.turn_p = 0
	for p in 2:
		var pl: Dictionary = g.P[p]
		var keep: String = pl.deck_name
		pl.clear()
		pl.merge({"deck": [], "deck_name": keep, "hand": [], "active": null, "bench": [], "prizes": [], "grave": [],
			"energy_played": false, "divine_played": false, "tactic_ban": false, "retreated": false, "turns": 3})
	var x: Card = null
	var me: Dictionary = g.P[0]
	var unit: bool = d.type == "unit"
	var how := String(play.how)
	# Player 0's Active.
	if unit and how in ["atk", "abil", "passive"]:
		x = _unit(0, d, "active", 30)
		if int(d.stage) > 0:
			var base := DB.card(String(d.get("evolves", "")))
			if not base.is_empty():
				var u := g.rules.make_card(_as_unit(base), 0)
				u.zone = "under"
				x.under.append(u)
		_fuel(x, d)
		if how == "abil" and d.get("ability", {}).get("bench_only", false):
			# Used from the Bench: a plain Active takes its place, Poisoned for a cure to lift.
			me.active = null
			x.zone = "bench"
			me.bench.append(x)
			var a2 := _unit(0, _a_basic("grove"), "active", 20)
			_crystal(a2, "grove")
			a2.poison = true
			a2.cond = "asleep"
	elif unit and int(d.stage) > 0:
		var base := DB.card(String(d.get("evolves", "")))
		var a := _unit(0, base if not base.is_empty() else _a_basic(String(d.elem)), "active", 30)
		_fuel(a, d)
	else:
		var a := _unit(0, _a_basic(String(d.get("elem", "grove")) if d.has("elem") else "grove"), "active", 30)
		_crystal(a, String(a.data.elem))
		_crystal(a, String(a.data.elem))
	# Player 0's Bench: one damaged, each with a Crystal; one of them Ascends from a card in hand.
	var evo := _an_evolve()
	var b1 := _unit(0, DB.card(String(evo.evolves)), "bench", 20)
	_crystal(b1, String(b1.data.elem))
	var b2 := _unit(0, _a_basic("tide"), "bench", 0)
	_crystal(b2, "tide")
	b1.fresh = false
	b2.fresh = false
	# Hand.
	if x == null:
		x = g.rules.make_card(d, 0)
		x.zone = "hand"
		me.hand.append(x)
	for hd: Dictionary in [DB.card(_basics.get(String(d.get("elem", "ember")), _basics.ember)), _a_basic("storm"), evo, _a_tactic(), DB.card(_basics.void)]:
		var h := g.rules.make_card(hd, 0)
		h.zone = "hand"
		me.hand.append(h)
	# Deck, Ashes, Sigils.
	me.deck = _deck_for(d)
	if play.get("thin", false):
		# Nothing for a search to find: Stone Crystals only.
		me.deck = []
		for i in 12:
			me.deck.append(DB.card(_basics.neutral))
	var ashes: Array = [_basics.ember, _basics.grove, "cor-228", _a_basic("ember").id, evo.id, _a_tactic().id, _dark_evolve().id]
	for sp: String in _named(d):
		var nid := DB.id_of_name(sp)
		for c: Dictionary in DB.CARDS:
			if nid == "" and DB.species_of(c) == sp:
				nid = c.id
		if nid != "":
			ashes.append(nid)
	_grave(0, ashes)
	_prizes(0)
	# Player 1.
	var fa := _unit(1, DB.card(_foe_id), "active", 10)
	fa.max_hp = 300
	fa.hp = 290
	fa.refresh_stats()
	_crystal(fa, "neutral")
	_crystal(fa, "neutral")
	_crystal(fa, "storm")
	var f1 := _unit(1, _a_basic("grove"), "bench", 20)
	_crystal(f1, "grove")
	_unit(1, _a_basic("void"), "bench", 0)
	for hd: Dictionary in [DB.card(_basics.grove), _a_basic("ember"), _a_tactic(), _an_evolve(), DB.card(_basics.storm)]:
		var h := g.rules.make_card(hd, 1)
		h.zone = "hand"
		g.P[1].hand.append(h)
	var fd: Array = []
	for i in 25:
		fd.append(DB.card(_filler[_rng.randi() % _filler.size()]))
	g.P[1].deck = fd
	_grave(1, [_basics.storm, _basics.tide, _a_basic("grove").id, _a_tactic().id])
	_prizes(1)
	for p in 2:
		g.table.update_deck(p)
		g.table.layout_hand(p, 0.0)
		g.table.layout_field(p, 0.0)
		g.moves.restack_grave(p)
		for u: Card in g.rules.creatures(p):
			g.status.update_status(u)
	g.phase = "main"
	g.refresh()
	await g.wait(0.3)
	return x


## A card played as a creature (tactic/token_summon) as it is in play.
func _as_unit(d: Dictionary) -> Dictionary:
	if d.type != "tactic" or d.get("fx", "") != "token_summon":
		return d
	return {"id": d.id, "name": d.name, "type": "unit", "elem": d.get("elem", ""), "stage": 0, "hp": int(d.get("hp", 10)),
		"retreat": 0, "weak": "", "resist": "", "attacks": [], "prize": 0, "token": true, "was": d.id, "text": d.get("text", "")}


func _unit(p: int, d: Dictionary, zone: String, dmg: int) -> Card:
	var c := g.rules.make_card(_as_unit(d), p)
	c.zone = zone
	c.fresh = false
	if zone == "active":
		g.P[p].active = c
	else:
		g.P[p].bench.append(c)
	c.hp = c.max_hp - mini(dmg, c.max_hp / 2)
	c.refresh_stats()
	return c


func _crystal(c: Card, elem: String) -> void:
	var e := g.rules.make_card(DB.card(_basics.get(elem, _basics.neutral)), c.owner_id)
	e.zone = "attached"
	e.host = c
	c.attached.append(e)


## Crystals for every attack of `d`, and one more of its own element.
func _fuel(c: Card, d: Dictionary) -> void:
	var need := {}
	var anys := 0
	for atk: Dictionary in d.get("attacks", []):
		var have := {}
		var a := 0
		for k: String in atk.cost:
			if k == "any":
				a += 1
			else:
				have[k] = int(have.get(k, 0)) + 1
		for k: String in have:
			need[k] = maxi(int(need.get(k, 0)), int(have[k]))
		anys = maxi(anys, a)
	var own := String(d.elem) if _basics.has(String(d.elem)) else "neutral"
	for k: String in need:
		for i in int(need[k]):
			_crystal(c, k)
	for i in anys + 1:
		_crystal(c, own)


func _grave(p: int, ids: Array) -> void:
	for id: String in ids:
		var c := g.rules.make_card(DB.card(id), p)
		c.zone = "grave"
		g.P[p].grave.append(c)


func _prizes(p: int) -> void:
	for i in 6:
		var c := g.rules.make_card(DB.card(_filler[_rng.randi() % _filler.size()]), p)
		c.zone = "prize"
		c.spot = i
		c.home = [g.table.prize_pos(p, i), Card.FLAT_DOWN, Game.PRIZE_S]
		c.snap(c.home[0], c.home[1], c.home[2])
		g.P[p].prizes.append(c)


## A deck that holds something for every search: Basic and Ascension creatures (Dark
## ones and ones of each element among them), every kind of Crystal and Tactic, the
## cards searches name, the cards `d` Ascends from and into.
func _deck_for(d: Dictionary) -> Array:
	var ids: Array = _basics.values() + ["cor-228", "din-208", "din-210"]
	ids.append(_dark_evolve().id)
	ids.append(_dark_evolve().id)
	for e: String in ["ember", "grove", "tide", "storm", "neutral", "void", "native"]:
		var b := _a_basic(e)
		if not b.is_empty():
			ids.append(b.id)
		for c: Dictionary in DB.CARDS:
			if c.type == "unit" and int(c.stage) > 0 and c.elem == e and not String(c.id).begins_with("lab"):
				ids.append(c.id)
				break
	for c: Dictionary in DB.CARDS:
		if String(c.id).begins_with("lab"):
			continue
		if c.get("evolves", "") == d.id or (d.has("evolves") and c.id == d.evolves):
			ids.append(c.id)
		if c.has("find_name"):
			var n := DB.id_of_name(String(c.find_name))
			if n != "":
				ids.append(n)
	for sp: String in _named(d):
		for c: Dictionary in DB.CARDS:
			if DB.species_of(c) == sp and not String(c.id).begins_with("lab"):
				ids.append(c.id)
				ids.append(c.id)
				break
	ids.append(_an_evolve().id)
	ids.append(_a_tactic().id)
	for c: Dictionary in DB.CARDS:
		if c.type == "tactic" and c.kind == "divine" and String(c.id).begins_with("cor-"):
			ids.append(c.id)
			break
	while ids.size() < 30:
		ids.append(_filler[_rng.randi() % _filler.size()])
	var deck: Array = []
	for id: String in ids:
		var c := DB.card(id)
		if not c.is_empty():
			deck.append(c)
	deck.shuffle()
	return deck


## The creatures (species) card data `d`'s steps name: `names` of its attacks' steps,
## `card` of its ability.
func _named(d: Dictionary) -> Array:
	var out: Array = []
	for atk: Dictionary in d.get("attacks", []):
		for op: Dictionary in atk.get("fx", []):
			if op.has("names"):
				out.append_array(op.names if op.names is Array else [op.names])
	var ab: Dictionary = d.get("ability", {})
	if ab.has("card"):
		out.append(String(ab.card))
	if d.has("find_name"):
		out.append(String(d.find_name))
	return out


func _a_basic(elem: String) -> Dictionary:
	for c: Dictionary in DB.CARDS:
		if String(c.id).begins_with("cor-") and c.type == "unit" and int(c.stage) == 0 and c.elem == elem and not c.has("ability"):
			return c
	for c: Dictionary in DB.CARDS:
		if c.type == "unit" and int(c.stage) == 0 and c.elem == elem and not String(c.id).begins_with("lab"):
			return c
	return DB.card(_foe_id)


func _an_evolve() -> Dictionary:
	for c: Dictionary in DB.CARDS:
		if String(c.id).begins_with("cor-") and c.type == "unit" and int(c.stage) == 1 and not c.has("ability"):
			var base := DB.card(String(c.evolves))
			if not base.is_empty() and int(base.stage) == 0:
				return c
	return {}


func _dark_evolve() -> Dictionary:
	var all: Array = DB.CARDS.filter(func(c: Dictionary) -> bool: return c.type == "unit" and int(c.stage) > 0 and DB.species_of(c).begins_with("Dark "))
	return all[_rng.randi() % all.size()]


func _a_tactic() -> Dictionary:
	for c: Dictionary in DB.CARDS:
		if String(c.id).begins_with("cor-") and c.type == "tactic" and c.kind == "normal" and c.get("fx", "") == "draw":
			return c
	return {}


# ─────────────────────────────────────────────────────────── what changed ──

func _unit_text(c: Card) -> String:
	if c == null:
		return "-"
	var s := "%s %d/%d" % [c.data.id, c.hp, c.max_hp]
	var st: Array = g.status.status_list(c)
	if c.shield:
		st.append("shield")
	for m: String in c.marks:
		st.append("m:" + m)
	if not st.is_empty():
		s += " [%s]" % ",".join(st)
	if not c.attached.is_empty():
		s += " +" + ",".join(c.attached.map(func(e: Card) -> String: return String(e.data.id)))
	if not c.under.is_empty():
		s += " under " + ",".join(c.under.map(func(e: Card) -> String: return String(e.data.id)))
	if c.weak_as != "":
		s += " weak:" + c.weak_as
	if c.resist_as != "":
		s += " resist:" + c.resist_as
	if c.has_meta("counters"):
		s += " counters:" + str(c.get_meta("counters"))
	if c.ability_used:
		s += " (ability used)"
	return s


func _snap() -> Dictionary:
	var s := {}
	for p in 2:
		var pl: Dictionary = g.P[p]
		s["P%d hand" % p] = pl.hand.map(func(c: Card) -> String: return String(c.data.id))
		s["P%d deck" % p] = [str(pl.deck.size())]
		s["P%d ashes" % p] = pl.grave.map(func(c: Card) -> String: return String(c.data.id))
		s["P%d sigils" % p] = [str(pl.prizes.size())]
		s["P%d active" % p] = [_unit_text(pl.active)]
		s["P%d bench" % p] = pl.bench.map(_unit_text)
		var flags: Array = []
		for k: String in pl:
			if not k in ["deck", "deck_name", "hand", "active", "bench", "prizes", "grave", "turns"] and pl[k] is bool and pl[k]:
				flags.append(k)
			elif not k in ["deck", "deck_name", "hand", "active", "bench", "prizes", "grave", "turns", "energy_played", "divine_played", "tactic_ban", "retreated"]:
				flags.append("%s=%s" % [k, str(pl[k]).left(40)])
		s["P%d flags" % p] = flags
	s["field"] = [String(g.field.data.id) if g.field != null and is_instance_valid(g.field) else "-"]
	s["over"] = [str(g.over)]
	return s


func _diff(a: Dictionary, b: Dictionary) -> String:
	var parts: Array = []
	for k: String in a:
		var x: Array = a[k]
		var y: Array = b[k]
		if x == y:
			continue
		if k.ends_with("deck") or k.ends_with("active") or k == "field" or k == "over" or k.ends_with("sigils"):
			parts.append("%s %s→%s" % [k, ",".join(x), ",".join(y)])
			continue
		var gone: Array = x.duplicate()
		var came: Array = []
		for v: String in y:
			if gone.has(v):
				gone.erase(v)
			else:
				came.append(v)
		var t := k
		if not came.is_empty():
			t += " +" + " +".join(came)
		if not gone.is_empty():
			t += " -" + " -".join(gone)
		parts.append(t)
	return "NO CHANGE" if parts.is_empty() else "  ·  ".join(parts)
