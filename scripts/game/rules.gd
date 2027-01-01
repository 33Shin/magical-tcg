class_name GameRules
extends RefCounted
## Questions about the state of the game: what a creature can pay for, what may be
## played where, what the passives in play say.

var g: Game

var _net_n := [0, 0]


func _init(game: Game) -> void:
	g = game


## `d` may be a foil copy's data (Foils.tagged): the card is made from the card's own
## data, printed in that finish.
func make_card(d: Dictionary, p: int) -> Card:
	var c := Card.new()
	g.add_child(c)
	if d.has("foil"):
		c.finish = String(d.foil)
		d = DB.card(d.id)
	c.setup(d, g.faces[d.id], g.back_mat(p))
	c.owner_id = p
	# Numbered by seat, in the order each seat's cards appear: the same card bears the
	# same number in both games of an online match.
	var s := p ^ g.seat
	c.net_id = "%d:%d" % [s, _net_n[s]]
	_net_n[s] += 1
	g.net_cards[c.net_id] = c
	return c


func deck_top(p: int) -> Vector3:
	var base: Vector3 = g.deck_pos[p]
	return base + Vector3(0, g.table.deck_h(p, g.P[p].deck.size()) + 0.03, 0)


func grave_top(p: int) -> Vector3:
	var base: Vector3 = g.grave_pos[p]
	return base + Vector3(0, g.P[p].grave.size() * Game.CARD_STEP + 0.02, 0)


## The player's creatures in play, Active first.
func creatures(p: int) -> Array:
	var out: Array = []
	if g.P[p].active != null:
		out.append(g.P[p].active)
	out.append_array(g.P[p].bench)
	return out


## Every card lying in the play area, including attached Energy, Gear and earlier stages.
func field_cards() -> Array:
	var out: Array = []
	for p in 2:
		for c: Card in creatures(p):
			out.append(c)
			out.append_array(c.attached)
			out.append_array(c.under)
			out.append_array(c.charms)
			if c.tool != null:
				out.append(c.tool)
	return out


## The creature a field card belongs to (itself, or the one it is tucked under).
func creature_of(c: Card) -> Card:
	if c != null and (c.zone == "attached" or c.zone == "under"):
		return c.host
	return c


## Its own attacks, and any a passive lends it (each lent one carries "payer", the
## creature whose Energy pays for it: see payer_of()).
func attacks_of(c: Card) -> Array:
	var own: Array = c.data.get("attacks", [])
	var x := ask("lend_attacks", {"c": c, "list": own})
	return x.list


## The creature whose Energy pays for attack `atk` of `c`: `c` itself unless it was lent.
func payer_of(c: Card, atk: Dictionary) -> Card:
	var p: Variant = atk.get("payer", null)
	return p if p is Card and is_instance_valid(p) else c


## Energy symbols attached to a creature; "wild" pays for any element.
func energy_pool(c: Card) -> Array:
	var pool: Array = []
	for e: Card in c.attached:
		pool.append_array(DB.provides(e.data))
	if c.marks.has("attune"):
		for i in pool.size():
			pool[i] = c.marks.attune.elem
	return ask("energy_pool", {"c": c, "pool": pool}).pool


## Energy the creature still lacks for `cost`, e.g. ["ember", "any"].
func missing_for(c: Card, cost: Array) -> Array:
	var pool := energy_pool(c)
	var out: Array = []
	var any := 0
	for k: String in cost:
		if k == "any":
			any += 1
		elif pool.has(k):
			pool.erase(k)
		elif pool.has("wild"):
			pool.erase("wild")
		else:
			out.append(k)
	for i in maxi(any - pool.size(), 0):
		out.append("any")
	return out


## What the creature lacks for the attack it is closest to affording.
func missing(c: Card) -> Array:
	var best: Array = []
	var first := true
	for atk: Dictionary in attacks_of(c):
		var m := missing_for(payer_of(c, atk), atk.cost)
		if first or m.size() < best.size():
			best = m
			first = false
	return best


func can_pay(c: Card) -> bool:
	return not attacks_of(c).is_empty() and missing(c).is_empty()


## Asleep and Paralyzed creatures can neither attack nor retreat.
func blocked(c: Card) -> bool:
	return c.cond == "asleep" or c.cond == "paralyzed"


## Whether attack `i` of creature `c` is one it can use only while under its present
## condition (an `only_if` step with "who": "self" naming it, e.g. "asleep"): being
## Asleep does not stop that attack.
func cond_attack(c: Card, i: int) -> bool:
	var atks := attacks_of(c)
	if c.cond == "" or i < 0 or i >= atks.size():
		return false
	return atks[i].get("fx", []).any(func(o: Dictionary) -> bool:
		return o.op == "only_if" and str(o.get("who", "")) == "self" and str(o.get("s", "")) == c.cond)


## The player who goes first cannot attack on their first turn.
func can_use_attack(p: int, i: int) -> bool:
	var a: Card = g.P[p].active
	if a == null or g.P[1 - p].active == null or g.setup or (blocked(a) and not cond_attack(a, i)):
		return false
	if g.P[p].get("turn_over", false):
		return false
	if p == g.first_p and g.P[p].turns <= 1:
		return false
	if a.marks.has("disarm") or a.locked.has(i):
		return false
	if p == 0 and g.tutorial != null and not g.tutorial.may_attack(i):
		return false
	for m: String in ["seal", "spent"]:
		if a.marks.has(m) and int(a.marks[m].n) == i:
			return false
	var atks := attacks_of(a)
	if i < 0 or i >= atks.size():
		return false
	# A step marked "only_if_damaged" needs damage on the attacker to be used at all.
	for op: Dictionary in atks[i].get("fx", []):
		if op.get("only_if_damaged", false) and a.hp >= a.max_hp:
			return false
		if not Effects.of("attack", op.op).usable(g, p, a, op):
			return false
	return missing_for(payer_of(a, atks[i]), atks[i].cost).is_empty() and can_pay_extra(a, atks[i])


## An attack's `extra_cost`: {"energy": n} Energy cards (of `elem`, if given) discarded
## from the attacker to use it, or {"energy": "all"} for every one attached.
func can_pay_extra(a: Card, atk: Dictionary) -> bool:
	var ec: Dictionary = atk.get("extra_cost", {})
	if ec.is_empty() or str(ec.get("energy", 0)) == "all":
		return true
	var el: String = ec.get("elem", "")
	var all_count: bool = el == "" or (a.marks.has("attune") and a.marks.attune.elem == el)
	var have: int = a.attached.filter(func(e: Card) -> bool:
		return all_count or e.data.elem == el or DB.provides(e.data).has("wild")).size()
	return have >= int(ec.energy)


func can_attack(p: int) -> bool:
	var a: Card = g.P[p].active
	if a == null:
		return false
	for i in attacks_of(a).size():
		if can_use_attack(p, i):
			return true
	return false


## The creature's ability if it is of `kind` and working (Asleep, Paralyzed and
## Confused creatures lose theirs, unless the ability says "any_cond": true), otherwise an
## empty dictionary.
func ability_of(c: Card, kind: String) -> Dictionary:
	var ab: Dictionary = c.data.get("ability", {})
	if ab.is_empty() or ab.kind != kind or (c.cond != "" and not ab.get("any_cond", false)):
		return {}
	if ab.op != "silence" and g.status.silenced(c):
		return {}
	return ab


## Every passive effect in play: working passive abilities, Gear and the Field. Each
## entry holds its effect script (fx), the creature it sits on (host, null for the
## Field) and its data (def).
func sources() -> Array:
	var out: Array = []
	for p: int in g.seats():
		for u: Card in creatures(p):
			var ab := ability_of(u, "passive")
			if not ab.is_empty():
				out.append({"fx": Effects.of("passive", ab.op), "host": u, "def": ab})
			# An active ability whose effect lasts (Effect.listens()) hears events too.
			var act := ability_of(u, "active")
			if not act.is_empty() and Effects.of("ability", act.op).listens():
				out.append({"fx": Effects.of("ability", act.op), "host": u, "def": act})
			if u.tool != null:
				out.append({"fx": Effects.of("passive", u.tool.data.op), "host": u, "def": u.tool.data})
	if g.field != null:
		out.append({"fx": Effects.of("field", g.field.data.op), "host": null, "def": g.field.data})
	return out


## Put a question to every passive in play: each may change the values in `x`, which
## is returned. See the events listed in effects/effect.gd.
func ask(event: String, x: Dictionary) -> Dictionary:
	for src: Dictionary in sources():
		src.fx.call(event, g, src, x)
	return x


## Announce something that happened to every passive in play, waiting for each one
## that reacts to finish.
func tell(event: String, x: Dictionary) -> void:
	for src: Dictionary in sources():
		await src.fx.call(event, g, src, x)


func retreat_cost(p: int) -> int:
	var a: Card = g.P[p].active
	if a == null:
		return 0
	return maxi(int(ask("retreat_cost", {"p": p, "a": a, "n": int(a.data.retreat)}).n), 0)


## Retreating is allowed once per turn and costs Energy from the Active.
func can_retreat(p: int) -> bool:
	var a: Card = g.P[p].active
	if a == null or g.P[p].retreated or g.P[p].bench.is_empty() or g.setup or blocked(a) or a.marks.has("root") or a.data.get("token", false):
		return false
	if g.P[p].get("turn_over", false):
		return false
	if p == 0 and g.tutorial != null and not g.tutorial.may_retreat():
		return false
	if not ask("can_retreat", {"p": p, "a": a, "ok": true}).ok:
		return false
	return energy_pool(a).size() >= retreat_cost(p)


func can_use_ability(c: Card) -> bool:
	var ab := ability_of(c, "active")
	if ab.is_empty() or c.ability_used or g.setup or g.P[c.owner_id].get("turn_over", false):
		return false
	return Effects.of("ability", ab.op).can_use(g, c, ab)


func needs_target(c: Card) -> bool:
	match c.data.type:
		"energy", "gear":
			return true
		"unit":
			return c.data.stage > 0
		"tactic":
			return tactic_aim(c) != ""
	return false


## Whether a passive in play lets player `p` attach Energy card `e` to `t` without
## using up the turn's Energy attachment.
func free_energy(p: int, e: Card, t: Card) -> bool:
	return ask("free_energy", {"p": p, "e": e, "t": t, "ok": false}).ok


## What a tactic card is aimed at: the card's own `aim` if it gives one, otherwise its
## effect's.
func tactic_aim(c: Card) -> String:
	var kind: String = c.data.get("aim", "")
	return kind if kind != "" else Effects.of("tactic", c.data.fx).aim_for(c)


## The creatures a hand card may legally be played onto (in the tutorial, only the one
## the lesson asks for).
func targets_for(p: int, c: Card) -> Array:
	var opts := _targets_for(p, c)
	if p == 0 and g.tutorial != null:
		opts = opts.filter(func(u: Card) -> bool: return g.tutorial.may_target(c, u))
	return opts


func _targets_for(p: int, c: Card) -> Array:
	match c.data.type:
		"energy":
			# Once the turn's Energy is attached, only attachments a passive makes free.
			if g.P[p].energy_played:
				return creatures(p).filter(func(u: Card) -> bool: return free_energy(p, c, u))
			return creatures(p)
		"gear":
			return creatures(p).filter(func(u: Card) -> bool: return u.tool == null)
		"unit":
			if c.data.stage == 0 or g.P[p].turns <= 1 or not ask("can_evolve", {"ok": true}).ok:
				return []
			var from := DB.evolves_species(c.data)
			return creatures(p).filter(func(u: Card) -> bool: return DB.species_of(u.data) == from and not u.fresh)
		"tactic":
			var kind := tactic_aim(c)
			var opts := aim_targets(p, kind)
			# A cost paid in Energy comes off the creature the card is played on, so
			# that creature must have it.
			var en := int(c.data.get("cost", {}).get("energy", 0))
			if en > 0 and Game.OWN_AIMS.has(kind):
				opts = opts.filter(func(u: Card) -> bool: return u.attached.size() >= en)
			return opts
	return []


## The creatures an effect of player `p` aimed at `kind` may choose from.
func aim_targets(p: int, kind: String) -> Array:
	match kind:
		"foe":
			return creatures(1 - p)
		"hurt":
			return creatures(p).filter(func(u: Card) -> bool: return u.hp < u.max_hp)
		"sick":
			return creatures(p).filter(func(u: Card) -> bool: return not g.status.status_list(u).is_empty())
		"bench":
			return g.P[p].bench.duplicate() if g.P[p].active != null else []
		"foe_bench":
			return g.P[1 - p].bench.duplicate() if g.P[1 - p].active != null else []
		"own":
			return creatures(p)
		"foe_energy":
			return creatures(1 - p).filter(func(u: Card) -> bool: return not u.attached.is_empty())
		"evolved":
			return creatures(p).filter(func(u: Card) -> bool: return not u.under.is_empty())
		"foe_evolved":
			return creatures(1 - p).filter(func(u: Card) -> bool: return not u.under.is_empty())
		"any_evolved":
			return (creatures(p) + creatures(1 - p)).filter(func(u: Card) -> bool: return not u.under.is_empty())
	return []


func deck_has(p: int, what: String) -> bool:
	return g.P[p].deck.any(func(d: Dictionary) -> bool: return DB.matches(d, what))


## Cards in a player's discard pile that a recover effect may take.
func grave_cards(p: int, what: String) -> Array:
	return g.P[p].grave.filter(func(c: Card) -> bool: return DB.matches(c.data, what))


## Whether the rules let player `p` play this hand card right now.
func playable_by(p: int, c: Card) -> bool:
	var d: Dictionary = c.data
	var pl: Dictionary = g.P[p]
	var room: bool = pl.active == null or pl.bench.size() < Game.BENCH_MAX
	if g.setup:
		return d.type == "unit" and d.stage == 0 and room
	# A Tactic ended the turn (tactic/mutual_draw): nothing more is played.
	if pl.get("turn_over", false):
		return false
	match d.type:
		"energy":
			return not targets_for(p, c).is_empty()
		"unit":
			if d.stage == 0:
				return room
			return not targets_for(p, c).is_empty()
		"gear":
			return not targets_for(p, c).is_empty()
		"field":
			return g.field == null or g.field.data.name != d.name
		"tactic":
			# A card played as a creature is not a Divine Tactic being played.
			# A ban (the book calls every tactic a support card) stops them all.
			if pl.get("tactic_ban", false):
				return false
			if not ask("can_play_tactic", {"p": p, "c": c, "ok": true}).ok:
				return false
			if d.kind == "divine" and d.fx != "token_summon" and not divine_left(p):
				return false
			return can_pay_cost(p, c) and Effects.of("tactic", d.fx).can_play(g, p, c)
	return false


## Whether player `p` may still play a Divine Tactic this turn: one a turn, and none on
## their own first turn, whoever goes first.
func divine_left(p: int) -> bool:
	return g.P[p].turns > 1 and not g.P[p].divine_played


func can_act() -> bool:
	return g.phase == "main" and g.busy == 0 and g.turn_p == 0 and not g.auto and not g.over


func playable(c: Card) -> bool:
	return can_act() and playable_by(0, c) and (g.tutorial == null or g.tutorial.may_play(c))


## Whether a passive makes player `p` play with their hand face up.
func hand_open(p: int) -> bool:
	return ask("shows_hand", {"p": p, "ok": false}).ok


## Shuffle `a` with the rules' dice.
func mix(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := g.rng.randi_range(0, i)
		var held: Variant = a[i]
		a[i] = a[j]
		a[j] = held


## One of `a` at random, by the rules' dice.
func any_of(a: Array) -> Variant:
	return a[g.rng.randi_range(0, a.size() - 1)]


## A tactic's extra `cost`: {"discard": n} other cards from the hand (of kind `what`, if
## given), {"return": n,
## "what": kind} hand cards shuffled into the deck, {"energy": n} Energy discarded from
## one of the player's creatures.
func can_pay_cost(p: int, c: Card) -> bool:
	var cost: Dictionary = c.data.get("cost", {})
	if cost.is_empty():
		return true
	var others: Array = g.P[p].hand.filter(func(h: Card) -> bool: return h != c)
	var what: String = cost.get("what", "any")
	# {"discard": n, "what": kind}: only cards of that kind can be discarded.
	if int(cost.get("discard", 0)) > others.filter(func(h: Card) -> bool: return DB.matches(h.data, what)).size():
		return false
	if int(cost.get("return", 0)) > others.filter(func(h: Card) -> bool: return DB.matches(h.data, what)).size():
		return false
	var en := int(cost.get("energy", 0))
	if en > 0 and not creatures(p).any(func(u: Card) -> bool: return u.attached.size() >= en):
		return false
	return true
