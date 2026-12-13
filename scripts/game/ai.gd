class_name GameAI
extends RefCounted
## The computer player.

var g: Game


func _init(game: Game) -> void:
	g = game


## The hand card the AI can best do without.
func spare_card(p: int, opts: Array) -> Card:
	var names: Array = g.rules.creatures(p).map(func(u: Card) -> String: return DB.species_of(u.data))
	var energy: int = g.P[p].hand.filter(func(h: Card) -> bool: return h.data.type == "energy").size()
	var worth := func(h: Card) -> int:
		match h.data.type:
			"unit":
				if h.data.stage == 0:
					return 3
				return 5 if names.has(DB.evolves_species(h.data)) else 1
			"energy":
				return 2 if energy > 2 else 4
			"tactic":
				return 3
		return 2
	var best: Card = opts[0]
	for h: Card in opts:
		if worth.call(h) < worth.call(best):
			best = h
	return best


func setup(p: int) -> void:
	var basics: Array = g.P[p].hand.filter(func(c: Card) -> bool: return c.data.type == "unit" and c.data.stage == 0)
	basics.sort_custom(func(a: Card, b: Card) -> bool: return a.data.hp > b.data.hp)
	for i in mini(basics.size(), 3):
		await g.moves.play_card(p, basics[i])
		await g.wait(0.15)


## How much creature `u` wants Energy card `e`.
func _energy_score(p: int, e: Card, u: Card) -> float:
	# Attacks another creature's Energy pays for (lent ones) need none on this one.
	var atks := g.rules.attacks_of(u).filter(func(k: Dictionary) -> bool: return not k.has("payer"))
	if atks.is_empty():
		return Effects.of("tactic", e.data.bind_fx).ai_bind(g, e, u) if e.data.has("bind_fx") else 0.0
	# Build towards the biggest attack.
	var need := g.rules.missing_for(u, atks[-1].cost)
	var gives := DB.provides(e.data)
	var s := 0.1
	if need.is_empty():
		s = 0.1
	elif gives.has("wild") or need.has(gives[0]):
		s = 3.0
	elif need.has("any"):
		s = 2.0
	elif u.data.elem == e.data.elem and u.data.stage < 2:
		s = 0.6
	if u == g.P[p].active:
		s += 0.5
	# A Crystal that does something to the creature it is bound to (its "bind_fx").
	if e.data.has("bind_fx"):
		s += Effects.of("tactic", e.data.bind_fx).ai_bind(g, e, u)
	return s


## Rough expected damage of an attack, for the AI.
func est_damage(a: Card, d: Card, atk: Dictionary) -> float:
	var x := {"p": a.owner_id, "a": a, "d": d, "atk": atk, "base": float(atk.dmg), "mult": 1.0}
	for op: Dictionary in atk.get("fx", []):
		Effects.of("attack", op.op).ai_power(g, x, op)
	if float(x.base) <= 0.0:
		return 0.0
	return float(g.combat.calc_damage(a, d, int(x.base), x.get("pierce", false), x.get("no_wr", false))[0]) * float(x.mult)


## The attack the AI likes best right now, or -1 if it cannot attack.
func pick_attack(p: int) -> int:
	var a: Card = g.P[p].active
	var d: Card = g.P[1 - p].active
	var best := -1
	var top := -INF
	if a == null or d == null:
		return -1
	var atks := g.rules.attacks_of(a)
	for i in atks.size():
		if not g.rules.can_use_attack(p, i):
			continue
		var atk: Dictionary = atks[i]
		var e := est_damage(a, d, atk)
		var score := e
		if e >= d.hp:
			score += 1000.0
		var x := {"p": p, "a": a, "d": d, "atk": atk, "est": e}
		for op: Dictionary in atk.get("fx", []):
			score += Effects.of("attack", op.op).ai_score(g, x, op)
		if score > top:
			top = score
			best = i
	return best


## The most damage player `p`'s Active could do to `d` with an attack it can pay for.
func reach(p: int, d: Card) -> float:
	var a: Card = g.P[p].active
	var top := 0.0
	if a == null or g.rules.blocked(a):
		return 0.0
	for atk: Dictionary in g.rules.attacks_of(a):
		if g.rules.missing_for(g.rules.payer_of(a, atk), atk.cost).is_empty():
			top = maxf(top, est_damage(a, d, atk))
	return top


func target(p: int, c: Card, opts: Array) -> Card:
	if opts.is_empty():
		return null
	var best: Card = opts[0]
	match c.data.type:
		"energy":
			for u: Card in opts:
				if _energy_score(p, c, u) > _energy_score(p, c, best):
					best = u
		"unit", "gear":
			if opts.has(g.P[p].active):
				best = g.P[p].active
		"tactic":
			best = Effects.of("tactic", c.data.fx).ai_target(g, p, c, opts)
	return best


## Which deck card the AI takes with a search effect (index into the deck, or -1).
func search(p: int, what: String) -> int:
	var deck: Array = g.P[p].deck
	var pick := -1
	var names: Array = g.rules.creatures(p).map(func(u: Card) -> String: return DB.species_of(u.data))
	var need: Array = []
	for u: Card in g.rules.creatures(p):
		need.append_array(g.rules.missing(u))
	for i in deck.size():
		var d: Dictionary = deck[i]
		if not DB.matches(d, what):
			continue
		if pick < 0:
			pick = i
		if what == "evolve" and names.has(DB.evolves_species(d)):
			pick = i
		elif what == "energy" and need.has(d.elem):
			pick = i
	return pick


func wants(p: int, c: Card) -> bool:
	return Effects.of("tactic", c.data.fx).ai_wants(g, p, c)


func turn(p: int) -> void:
	var pl: Dictionary = g.P[p]
	await g.wait(0.5)
	for round in 2:
		# Bench every Basic.
		for x: Variant in pl.hand.duplicate():
			if g.over:
				return
			# A hand reshuffle earlier in this loop frees the cards it put back.
			if not is_instance_valid(x):
				continue
			var c: Card = x
			if c.zone == "hand" and c.data.type == "unit" and c.data.stage == 0 and g.rules.playable_by(p, c):
				await g.moves.play_card(p, c)
				await g.wait(0.2)
		# Evolve whatever can.
		var guard := 0
		var again := true
		while again and guard < 8 and not g.over:
			again = false
			guard += 1
			for c: Card in pl.hand:
				if c.data.type == "unit" and c.data.stage > 0 and g.rules.playable_by(p, c):
					await g.moves.play_card(p, c)
					await g.wait(0.25)
					again = true
					break
		# Attach the Energy that helps most; then, as long as a passive makes more
		# attachments free, whatever still pays towards an attack.
		for attach_try in 12:
			if g.over or g.rules.creatures(p).is_empty():
				break
			var spare: bool = pl.energy_played
			var pick: Card = null
			var onto: Card = null
			var top := 1.9 if spare else -1.0
			for c: Card in pl.hand:
				if c.data.type != "energy":
					continue
				for u: Card in g.rules.targets_for(p, c):
					# An attachment that is free anyway is better than spending the turn's one.
					var s := _energy_score(p, c, u) + (0.2 if not spare and g.rules.free_energy(p, c, u) else 0.0)
					if s > top:
						top = s
						pick = c
						onto = u
			if pick == null:
				break
			await g.moves.play_card(p, pick, onto)
			await g.wait(0.2)
		# Gear, Fields and tactics.
		for x: Variant in pl.hand.duplicate():
			if g.over:
				return
			# A hand reshuffle earlier in this loop frees the cards it put back.
			if not is_instance_valid(x):
				continue
			var c: Card = x
			if c.zone != "hand" or not g.rules.playable_by(p, c):
				continue
			var want := false
			match c.data.type:
				"gear":
					want = true
				"field":
					want = g.field == null or g.field.owner_id != p
				"tactic":
					want = wants(p, c)
			if want:
				await g.moves.play_card(p, c)
				await g.wait(0.3)
		# Abilities.
		for u: Card in g.rules.creatures(p):
			if g.over:
				return
			if g.rules.can_use_ability(u) and Effects.of("ability", u.data.ability.op).ai_use(g, u, u.data.ability):
				await g.combat.use_ability(u)
				await g.wait(0.2)
	if g.over:
		return
	# Swap out an Active that cannot attack for a benched creature that can.
	if pl.active != null and not g.rules.can_pay(pl.active) and g.rules.can_retreat(p):
		for u: Card in pl.bench:
			if g.rules.can_pay(u):
				await g.combat.retreat(p, u)
				break
	var idx := pick_attack(p)
	if idx >= 0 and not g.over:
		pl.active.armed = true
		g.table.layout_field(p, 0.25)
		g.refresh()
		await g.wait(0.55)
		pl.active.armed = false
		await g.combat.attack(p, idx)
	await g.wait(0.45)
