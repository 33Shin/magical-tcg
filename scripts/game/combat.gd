class_name GameCombat
extends RefCounted
## Attacking, abilities, withdrawing, Knock Outs, Prize cards and promoting a new
## Active.

var g: Game

## The Prize window, in camera space: its panel, the quad it is drawn on (with room
## for its shadow) and the height of its centre.
const PRIZE_PANEL := Vector2(7.5, 3.25)
const PRIZE_QUAD := Vector2(8.3, 4.0)
const PRIZE_Y := 0.4
## How far in front of the camera the panel hangs, and the row of Sigils before it.
const PRIZE_Z := -6.35
const PRIZE_ROW_Z := -6.0
## The whole window is drawn at this size, shrunk about its centre, so that it stays clear
## of the players' corner panels. The sizes here are its full ones; _panel_at() places
## a point of it.
const PRIZE_K := 2.0 / 3.0
## The spots on the panel, one for every Sigil dealt, each with its number beneath: how
## far apart they are, their size, and how high they and their numbers sit (from the
## panel's centre). A Sigil is held on the spot it was dealt to, so a broken Sigil's
## spot stays empty.
const SPOT_GAP := 1.185
const SPOT_SIZE := Vector2(0.9, 1.22)
const SPOT_Y := 0.2
const SPOT_NUM_Y := -0.57
var prize_frame: MeshInstance3D
## The Sigils held in the Prize window while it is open: one player's, either's.
var prize_row: Array = []
## The Sigil turned face up in the window to be looked at, or null.
var prize_shown: Card = null
## The window's panel on screen: a click outside it closes a Sigil being looked at.
var prize_rect := Rect2()
var prize_dim: MeshInstance3D


func _init(game: Game) -> void:
	g = game


## Extra damage the attacker's Gear, its side's abilities and the Field add.
func attack_bonus(a: Card) -> int:
	return int(g.rules.ask("attack_bonus", {"a": a, "n": 0}).n)


## Damage an attack with `base` damage does to the Defender, after bonuses, Weakness
## (x2), Resistance (-20) and armour. Returns [damage, weak, resisted].
## `pierce` ignores Weakness, Resistance and everything protecting the Defender.
## `no_wr` ignores only Weakness and Resistance (the `no_wr` attack step).
func calc_damage(a: Card, d: Card, base: int, pierce := false, no_wr := false) -> Array:
	if base <= 0:
		return [0, false, false]
	var dmg := base + attack_bonus(a) + g.status.marked(a, "charge") - g.status.marked(a, "weaken")
	if pierce:
		return [maxi(dmg + (g.status.marked(a, "spur") + g.status.charm(a, "dmg") if dmg > 0 else 0), 0), false, false]
	# A plea (the `brace` step with "from": "defender") takes its share off before
	# Weakness and Resistance, and only from the creature it was made to.
	if d.marks.has("plea") and a.marks.has("pleaded") and str(d.marks.plea.get("from", "")) == a.net_id:
		dmg = maxi(dmg - int(d.marks.plea.n), 0)
	# An attacker of no element (a token swinging a lent attack) meets no Weakness or Resistance.
	var no_elem: bool = String(a.data.get("elem", "")) == ""
	var weak: bool = not no_wr and not no_elem and g.status.weak_of(d) == a.data.elem
	var res: bool = not no_wr and not no_elem and g.status.resist_of(d) == a.data.elem
	if weak:
		dmg *= 2
	if res:
		dmg -= 20
	# Added after Weakness and Resistance, and only to an attack that still does damage.
	if dmg > 0:
		dmg += g.status.marked(a, "spur") + g.status.charm(a, "dmg")
	dmg = int(g.rules.ask("damage_taken", {"a": a, "d": d, "n": dmg}).n)
	# Damage to a creature left open by its own attack (the `expose` step) is doubled.
	if d.marks.has("exposed"):
		dmg *= 2
	if d.marks.has("halve"):
		dmg = (dmg / 20) * 10
	dmg -= g.status.marked(d, "brace") + g.status.charm(d, "armor")
	if dmg <= g.status.marked(d, "harden"):
		dmg = 0
	if d.shield or d.marks.has("veil"):
		dmg = 0
	return [maxi(dmg, 0), weak, res]


## The Benched creature best suited to fight: closest to attacking, then most HP.
func best_bench(p: int) -> Card:
	var pl: Dictionary = g.P[p]
	if pl.bench.is_empty():
		return null
	var c: Card = pl.bench[0]
	for u: Card in pl.bench:
		if g.rules.missing(u).size() < g.rules.missing(c).size() or (g.rules.missing(u).size() == g.rules.missing(c).size() and u.hp > c.hp):
			c = u
	return c


## Swap player `p`'s Active with their benched creature `b`. Going to the Bench
## removes every Special Condition.
func swap_active(p: int, b: Card) -> void:
	var pl: Dictionary = g.P[p]
	var a: Card = pl.active
	if a == null or not pl.bench.has(b):
		return
	g.journal.note(tr("P%d switches %s for %s") % [p, a.data.name, b.data.name], a, b)
	pl.bench[pl.bench.find(b)] = a
	pl.active = b
	a.zone = "bench"
	b.zone = "active"
	a.armed = false
	b.armed = false
	a.marks = {}
	g.status.cure(a)
	g.table.reface(a)
	Sfx.play("switch_active")
	g.table.layout_field(p, 0.4)
	g.refresh()
	await g.wait(0.55)


## An effect makes player `p` switch their Active with a Benched creature they choose.
func force_switch(p: int) -> void:
	if g.P[p].active == null or g.P[p].bench.is_empty():
		return
	var b := await g.choices.pick_bench(p, tr("Choose a Reserve creature to switch in"))
	if b != null:
		await swap_active(p, b)


## The Energy cards to discard for a retreat: the ones the creature needs least.
func _retreat_discards(a: Card, cost: int) -> Array:
	var wanted: Array = []
	for atk: Dictionary in g.rules.attacks_of(a):
		wanted.append_array(atk.cost)
	var keep := func(e: Card) -> int:
		var gives := DB.provides(e.data)
		if gives.size() > 1 or gives.has("wild"):
			return 3
		return 2 if wanted.has(e.data.elem) else 1
	var cards: Array = a.attached.duplicate()
	cards.sort_custom(func(x: Card, y: Card) -> bool: return keep.call(x) < keep.call(y))
	var out: Array = []
	var paid := 0
	for e: Card in cards:
		if paid >= cost:
			break
		out.append(e)
		paid += DB.provides(e.data).size()
	return out


## Pay the Active's retreat cost and swap it with benched creature `b`.
func retreat(p: int, b: Card) -> void:
	var pl: Dictionary = g.P[p]
	var a: Card = pl.active
	g.busy += 1
	if g.online and p == 0:
		g.net.send(["retreat", b.net_id])
	pl.retreated = true
	a.armed = false
	# Pay one Energy card at a time. A person picks each card whenever there is a real
	# choice (the cards differ and not all of them are needed); otherwise, and for the
	# AI, the cards the creature needs least go first.
	var cost := g.rules.retreat_cost(p)
	var paid := 0
	while paid < cost and not a.attached.is_empty():
		var left := cost - paid
		var e: Card = _retreat_discards(a, left)[0]
		var names := {}
		var total := 0
		for k: Card in a.attached:
			names[k.data.name] = true
			total += DB.provides(k.data).size()
		if names.size() > 1 and total > left and g.human(p):
			var title := tr("%s  ·  choose a crystal to discard to withdraw%s") % [a.data.name, "" if left == 1 else "  " + tr("(%d more to pay)") % left]
			var i: int = await g.choices.choose_card(title, a.attached.map(func(k: Card) -> Dictionary: return g.table.tile(k)))
			if i >= 0 and i < a.attached.size():
				e = a.attached[i]
		a.attached.erase(e)
		paid += DB.provides(e.data).size()
		g.moves.to_grave(e)
		Sfx.play("retreat_pay")
		g.table.layout_field(p, 0.2)
		await g.wait(0.12)
	g.journal.note(tr("P%d withdraws %s") % [p, a.data.name], a)
	var was_cond: String = a.cond
	await swap_active(p, b)
	# Passives that answer a withdrawal (Effect.withdrew), then whatever they knocked out.
	await g.rules.tell("withdrew", {"p": p, "c": a, "b": b, "cond": was_cond})
	await check_ko()
	g.busy -= 1
	g.refresh()


## Use a creature's once-per-turn ability.
func use_ability(c: Card) -> void:
	var ab := g.rules.ability_of(c, "active")
	if ab.is_empty():
		return
	var p := c.owner_id
	var col: Color = DB.col(c.data.elem)
	var eff := Effects.of("ability", ab.op)
	var target: Card = null
	if g.online and p == 0:
		g.net.send(["abil", c.net_id])
	if eff.needs_target() and not (g.human(p) and eff.picks_itself(g, c, ab)):
		var opts := eff.targets(g, c, ab)
		if opts.size() > 1 and g.human(p):
			target = await g.choices.pick_target(c, opts)
		elif not opts.is_empty():
			target = eff.ai_pick(g, c, ab, opts)
		if target == null:
			return
	g.busy += 1
	c.ability_used = not ab.get("repeat", false)
	g.journal.note(tr("%s uses its ability %s") % [c.data.name, ab.name], c)
	Sfx.play("ability_use")
	c.flash(col.lerp(Color.WHITE, 0.4), 0.5)
	c.punch(0.14)
	g.fx.number(c.position + Vector3(0, 0.9, 0), ab.name, col.lightened(0.45))
	g.fx.shockwave(c.position, col, 1.6, 0.5)
	g.refresh()
	await g.wait(0.45)
	if ab.get("flip", false) and not await g.choices.flip(c, {"effect": ab.name, "purpose": GameChoices.purpose_of(ab)}):
		Sfx.play("no_effect")
		g.fx.number(c.position + Vector3(0, 0.6, 0), tr("No effect"), Color(0.8, 0.8, 0.85))
	else:
		await eff.use(g, c, ab, target)
	await g.wait(0.3)
	await check_ko()
	g.busy -= 1
	g.refresh()


## The Active creature uses attack number `idx` on the opposing Active. Ends the turn.
func attack(p: int, idx: int) -> void:
	var a: Card = g.P[p].active
	var d: Card = g.P[1 - p].active
	if a == null or d == null:
		return
	var atk: Dictionary = g.rules.attacks_of(a)[idx]
	var ops: Array = atk.get("fx", [])
	if g.online and p == 0:
		g.net.send(["atk", idx])
	var prev := g.phase
	g.phase = "anim"
	g.controls.close_menu()
	g.table.layout_field(p, 0.2, a)
	g.refresh()
	Sfx.play("attack_declare")
	g.fx.number(a.position + Vector3(0, 0.9, 0), atk.name, (DB.col(a.data.elem) as Color).lightened(0.45))
	await g.wait(0.3)
	var ec: Dictionary = atk.get("extra_cost", {})
	if not ec.is_empty():
		var ec_n: int = a.attached.size() if str(ec.energy) == "all" else int(ec.energy)
		await g.moves.discard_energy(a, ec_n, ec.get("elem", ""), p)
		await g.wait(0.3)
	if a.cond == "confused":
		var clear := await g.choices.flip(a, {"effect": atk.name, "purpose": tr("Confuse Attack Check")})
		if not clear:
			g.journal.note(tr("%s is confused and hurts itself") % a.data.name, a)
			Sfx.play("confused_self_hit")
			g.status.deal(a, int(g.rules.ask("confused_hit", {"a": a, "n": 30}).n))
			await g.wait(0.6)
			await check_ko()
			g.phase = prev
			return
	if a.marks.has("blind") and not await g.choices.flip(a, {"effect": atk.name, "purpose": tr("Blind Attack Check")}):
		g.journal.note(tr("%s is blinded and its attack fails") % a.data.name, a)
		Sfx.play("blinded")
		g.fx.number(a.position + Vector3(0, 0.6, 0), tr("Blinded"), Color(0.8, 0.8, 0.85))
		await g.wait(0.6)
		g.phase = prev
		return
	# Work out the damage: coin flips and counting effects come first. A step may add
	# further steps to x.ops (an attack that copies another one does).
	ops = ops.duplicate()
	var x := {"p": p, "a": a, "d": d, "atk": atk, "base": int(atk.dmg), "hit": true, "dmg": 0, "pierce": false, "ops": ops}
	if a.marks.has("focus") and a.marks.focus.name == atk.name:
		x.base = int(x.base) * int(a.marks.focus.n)
	var oi := 0
	while oi < ops.size():
		await Effects.of("attack", ops[oi].op).power(g, x, ops[oi])
		oi += 1
	# A step may have brought in a new Defender before the blow (`pull` with "before").
	d = x.d
	# Passives that can stop the attack hear of it if it does damage or anything else.
	if x.hit and not x.pierce and (int(x.base) > 0 or not ops.is_empty()):
		await g.rules.tell("before_hit", x)
	var base: int = x.base
	var hit: bool = x.hit
	if not hit:
		g.journal.note(tr("%s uses %s, but it fails") % [a.data.name, atk.name], a)
		Sfx.play("attack_missed")
		g.fx.number(a.position + Vector3(0, 0.6, 0), tr("Missed"), Color(0.8, 0.8, 0.85))
		await g.wait(0.6)
		# A step marked "always" happens even when the attack fails ("does nothing and
		# takes 20 itself").
		var always := ops.filter(func(o: Dictionary) -> bool: return o.get("always", false))
		for op: Dictionary in always:
			if not g.over:
				await Effects.of("attack", op.op).after(g, x, op)
		if not always.is_empty():
			await check_ko()
		g.phase = prev
		return
	var r := calc_damage(a, d, base, x.pierce, x.get("no_wr", false))
	# A Defender that may slip away (the `dodge_turn` step) flips for the damage.
	if int(r[0]) > 0 and not x.pierce and d.marks.has("dodge"):
		if await g.choices.flip(d, {"effect": String(d.marks.dodge.get("name", "")), "purpose": tr("Dodge Check")}):
			g.journal.note(tr("%s slips out of the way") % d.data.name, d)
			g.fx.number(d.position + Vector3(0, 0.6, 0), tr("Dodged"), Color(0.7, 0.9, 1.0))
			r = [0, r[1], r[2]]
	var dmg: int = r[0]
	var weak: bool = r[1]
	g.journal.note(tr("%s uses %s on %s for %d%s%s (%d hp left)") % [a.data.name, atk.name, d.data.name, dmg, " " + tr("WEAK") if weak else "", " " + tr("RESIST") if r[2] else "", d.hp - dmg], a, d)
	await strike(a, d, dmg, weak and dmg > 0)
	if base > 0 and dmg == 0 and not x.pierce and (d.shield or d.marks.has("veil") or d.marks.has("harden")):
		Sfx.play("blocked")
		g.fx.number(d.position + Vector3(0, 0.6, 0), tr("Blocked"), Color(0.7, 0.9, 1.0))
	elif r[2]:
		Sfx.play("resisted")
		g.fx.number(d.position + Vector3(0, 0.35, 0), tr("Resisted"), Color(0.8, 0.85, 0.95))
	x.dmg = dmg
	d.last_hit = dmg
	var had := g.status.status_list(d)
	if dmg > 0:
		await g.rules.tell("after_hit", x)
	if dmg > 0 and d.hp <= 0 and d.marks.has("bond") and a.hp > 0:
		g.journal.note(tr("%s is dragged down with %s") % [a.data.name, d.data.name], a)
		Sfx.play("bond_drag")
		g.fx.number(a.position + Vector3(0, 0.6, 0), tr("Bond"), DB.col(d.data.elem))
		g.status.deal(a, a.hp, true)
		await g.wait(0.4)
	# A Defender marked "reflect" (the `reflect` step) hits back for as much, even as it falls.
	if dmg > 0 and d.marks.has("reflect") and a.hp > 0:
		g.journal.note(tr("%s strikes back at %s for %d") % [d.data.name, a.data.name, dmg], d, a)
		Sfx.play("spite")
		g.fx.impact(a.position, DB.col(d.data.elem), 0.9)
		g.status.deal(a, dmg)
		await g.wait(0.4)
	# Everything the attack does besides damage.
	for op: Dictionary in ops:
		if g.over:
			break
		if op.has("flip"):
			var heads := await g.choices.flip(a, {"effect": atk.name, "purpose": GameChoices.purpose_of(op)})
			# "flip" is "heads" or "tails"; plain true means heads.
			if heads != (str(op.flip) != "tails"):
				continue
		await Effects.of("attack", op.op).after(g, x, op)
	# What the attack left on the Defender besides damage, for an attack that answers it.
	d = x.d
	d.last_fx = g.status.status_list(d).filter(func(s: String) -> bool: return not had.has(s))
	await g.wait(0.2)
	await check_ko()
	# What the `promote_status` step left for the next Vanguard lasts only this attack.
	for q: int in g.seats():
		g.P[q].erase("promote_status")
	g.phase = prev


func strike(a: Card, d: Card, dmg: int, weak: bool) -> void:
	var home: Vector3 = a.home[0]
	var q: Quaternion = a.home[1]
	var s: float = a.home[2]
	var tgt := d.position
	var dir := tgt - home
	dir.y = 0.0
	dir = dir.normalized()
	var col: Color = DB.col(a.data.elem)
	var power := clampf(dmg / 40.0, 0.6, 3.0)
	# anticipation: rear back and rise
	a.move(home - dir * 0.65 + Vector3(0, 0.6, 0), q, s * 1.12, 0.24, Vector3.ZERO, Tween.TRANS_CUBIC, Tween.EASE_OUT)
	await g.wait(0.27)
	Sfx.play("attack_lunge")
	var hit := tgt - dir * 1.95 + Vector3(0, 0.25, 0)
	a.move(hit, q, s * 1.12, 0.09, Vector3.ZERO, Tween.TRANS_QUAD, Tween.EASE_IN)
	await g.wait(0.09)
	# Freeze on contact so the hit registers, then let both cards recoil on their springs.
	g.table.hitstop(0.05 + 0.02 * power)
	g.fx.impact((hit + tgt) * 0.5, col, 0.9 + 0.35 * power)
	if weak:
		g.fx.shockwave(tgt, Color.WHITE, 2.6, 0.5)
		g.fx.light(tgt, col, 7.0, 0.6)
	g.table.shake(0.3 + 0.2 * power)
	# Each Aether type has its own hit, and its own harder one on a Weakness.
	# Stone is the element whose id is "neutral"; anything without a type hits as a Native does.
	var hit_cue := "attack_hit_weak_%s" if weak else "attack_hit_%s"
	var typed_cue: String = hit_cue % ("stone" if a.data.elem == "neutral" else a.data.elem)
	Sfx.play(typed_cue if Sfx.CUES.has(typed_cue) else hit_cue % "native")
	g.status.deal(d, dmg, weak)
	var shove := dir * (3.0 + 1.5 * power) + Vector3(0, 1.5, 0)
	d.kick(shove)
	for e: Card in d.attached + d.under:
		e.kick(shove)
	a.settle(home, q, s, 0.36, 0.66)
	a.vel = -dir * 5.0 + Vector3(0, 2.5, 0)
	await g.wait(0.5)


## Knock out every creature at 0 HP, hand out Prize cards, then fill empty Active spots.
func check_ko() -> void:
	var ko: Array = []
	for p: int in g.seats():
		for c: Card in g.rules.creatures(p):
			if c.hp <= 0:
				ko.append(c)
	if ko.is_empty() or g.over:
		return
	var owed := [0, 0]
	# Every creature knocked out goes to its Ashes at the same time; the Sigils are only
	# taken once all of them (and the cards that were on them) have landed there.
	var going := [ko.size()]
	for c: Card in ko:
		var p := c.owner_id
		owed[1 - p] += DB.sigils(c.data)
		if g.P[p].active == c:
			g.P[p].active = null
		else:
			g.P[p].bench.erase(c)
		_knock_out_then(c, going)
	while going[0] > 0:
		await g.get_tree().process_frame
	await g.wait(0.2)
	g.table.layout_field(0)
	g.table.layout_field(1)
	g.refresh()
	for p: int in g.seats():
		await take_prizes(p, owed[p])
	for p: int in g.seats():
		if g.P[p].prizes.is_empty():
			g.end_game(p, tr("You broke your last Sigil.") if p == 0 else tr("The opponent broke their last Sigil."))
			return
	for p: int in g.seats():
		if g.rules.creatures(p).is_empty():
			g.end_game(1 - p, tr("You have no creatures left in play.") if p == 0 else tr("The opponent has no creatures left in play."))
			return
	for p: int in g.seats():
		if g.P[p].active == null:
			await promote(p)


func _knock_out_then(c: Card, going: Array) -> void:
	await knock_out(c)
	going[0] -= 1


## Knock out creature `c`: it burns away and comes back on top of its Ashes, with the
## cards that were on it. Returns once all of it lies still there.
func knock_out(c: Card) -> void:
	var p := c.owner_id
	var col: Color = DB.col(c.data.elem)
	c.zone = "grave"
	g.journal.note("KO %s (P%d)" % [c.data.name, p], c)
	var loose: Array = c.attached + c.under + c.charms
	if c.tool != null:
		loose.append(c.tool)
	c.attached = []
	c.under = []
	c.charms = []
	g.fx.burst(c.position + Vector3(0, 0.15, 0), col.lerp(Color(1.0, 0.6, 0.2), 0.5), 44, 2.4, false, 1.1, 0.18, Vector3(0, 3.5, 0))
	c.dissolve(0.75)
	Sfx.play("knock_out")
	for e: Card in loose:
		g.moves.to_grave(e)
	await g.wait(0.8)
	c.snap(g.rules.grave_top(p), Card.FLAT_UP, Game.PILE_S)
	g.moves.reset_unit(c)
	g.table.printed(c)
	g.P[p].grave.append(c)
	c.undissolve(0.4)
	Sfx.play("ko_to_ashes")
	await g.wait(0.4)
	for e: Card in loose:
		while is_instance_valid(e) and e.zone == "grave" and e.in_motion():
			await g.get_tree().process_frame


## Player `p` takes `n` Prize cards into their hand. The AI takes them at random. For
## the human every Prize card flies up to its own numbered spot in a window in front of
## the camera, still face down; they click the ones they want and press Confirm, and the
## rest fly back.
func take_prizes(p: int, n: int) -> void:
	var pl: Dictionary = g.P[p]
	n = mini(n, pl.prizes.size())
	if n <= 0:
		return
	var gold := Color(1.0, 0.85, 0.4)
	var taken: Array = []
	var choose: bool = pl.prizes.size() > n
	if g.online and p == 1 and choose:
		for k: Variant in (await g.netplay.take("z"))[1]:
			if int(k) >= 0 and int(k) < pl.prizes.size() and not taken.has(pl.prizes[int(k)]):
				taken.append(pl.prizes[int(k)])
	elif g.online and g.bot and choose:
		taken = pl.prizes.slice(0, n)
	elif not g.auto and p == 0 and choose:
		taken = await _pick_sigils(p, n, tr("Select your Sigil") if n == 1 else tr("Select your Sigils"), true)
	else:
		var pool: Array = pl.prizes.duplicate()
		g.rules.mix(pool)
		taken = pool.slice(0, n)
	if g.online and p == 0 and choose:
		g.net.send(["z", taken.map(func(z: Card) -> int: return pl.prizes.find(z))])
	for c: Card in taken:
		pl.prizes.erase(c)
		c.set_glow(Color.WHITE, 0.0)
		g.refresh()
		# The player sees which card it was; the opponent's stays face down.
		g.journal.note(tr("P%d breaks a Sigil, %d left") % [p, pl.prizes.size()], c if p == 0 else "#back1")
		Sfx.play("sigil_break")
		c.flash(gold, 0.5)
		if c.position.y < 1.0:
			g.fx.shockwave(c.position, gold, 1.5, 0.55)
			g.fx.burst(c.position + Vector3(0, 0.1, 0), gold, 16, 2.2, false, 0.7, 0.16, Vector3(0, 3, 0))
		await g.moves.into_hand(p, c, true, 1.0, Game.PRIZE_SPEED)


## The person at this screen looks at one of player `q`'s Sigils, in the Prize window:
## they pick it (`note` asks which), it turns face up on its spot, and the Close button
## or a click outside the window ends it. Returns its place among `q`'s Sigils. Online
## it travels as any choice does.
func look_at_sigil(q: int, title: String, note: String) -> int:
	var row: Array = g.P[q].prizes
	if g.online and g.asking == 1:
		return clampi(int((await g.netplay.take("c"))[1]), 0, row.size() - 1)
	var at := randi() % row.size()
	if not (g.online and g.bot):
		var got: Array = await _pick_sigils(q, 1, title, false, note, true)
		at = maxi(row.find(got[0]), 0) if not got.is_empty() else 0
	if g.online:
		g.net.send(["c", at])
	return at


## Open the Prize window on player `q`'s Sigils: each flies up to its own numbered spot,
## still face down; the person clicks `n` of them and presses Confirm. Returns the ones
## chosen. The rest fly back to their places on the table, and so do the chosen ones
## unless they are to `keep` in the air (to be taken into the hand). `note` goes under
## the title in place of the count. With `show` the chosen Sigil is then turned face up
## on its spot, to be looked at until the window is closed.
func _pick_sigils(q: int, n: int, title: String, keep: bool, note := "", show := false) -> Array:
	var prev := g.phase
	g.phase = "prize"
	g.controls.close_menu()
	g.hud.hide_cards()
	g.prize_need = n
	g.prize_sel = []
	prize_row = g.P[q].prizes.duplicate()
	Sfx.play("sigil_window")
	_prize_window(true, title, note)
	for c: Card in prize_row:
		var s := _prize_slot(c.spot)
		c.flying = true
		# Sigils played face up (tactic/open_sigils) stay face up in the window too.
		c.move(s[0], g.cam_q if g.P[q].get("sigils_open", false) else s[1], s[2], 0.5, Vector3(0, 1.6, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
		await g.wait(0.07)
	await g.wait(0.5)
	g.hud.set_hint("")
	g.refresh()
	if show and prize_row.size() == 1:
		# Nothing to pick among: the only Sigil is turned over at once.
		g.prize_sel = [prize_row[0]]
	else:
		await g.prize_confirmed
	var taken: Array = g.prize_sel.duplicate()
	if show and not taken.is_empty():
		prize_shown = taken[0]
		var s := _prize_slot(prize_shown.spot)
		Sfx.play("sigil_peek")
		prize_shown.move(s[0], g.cam_q, s[2], 0.45, Vector3.ZERO, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
		g.hud.prize_looking()
		g.refresh()
		await g.prize_confirmed
		prize_shown = null
		g.hud.show_preview(null)
	var row := prize_row
	prize_row = []
	g.prize_sel = []
	g.phase = prev
	_prize_window(false)
	g.hud.set_hint("")
	for c: Card in row:
		c.set_glow(Color.WHITE, 0.0)
		if not keep or not taken.has(c):
			c.move(c.home[0], c.home[1], c.home[2], 0.5, Vector3(0, 1.6, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
			c.flying = false
			await g.wait(0.05)
	return taken


## Show or hide the Prize window: a framed panel hung in front of the camera behind
## the row of cards, the table dimmed beyond it, and its `title` and Confirm button
## (`note` under the title, in place of the count of Sigils chosen).
func _prize_window(on: bool, title := "", note := "") -> void:
	if prize_frame == null:
		prize_dim = MeshInstance3D.new()
		var dm := QuadMesh.new()
		dm.size = Vector2(30, 18)
		var dmat := StandardMaterial3D.new()
		dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dmat.albedo_color = Color(0.0, 0.0, 0.02, 0.0)
		dm.material = dmat
		prize_dim.mesh = dm
		prize_dim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		prize_dim.position = Vector3(0, 0, -6.6)
		# See-through things are drawn farthest first, by the distance to their centre.
		# The cards at the ends of the row are farther from the camera than the centre of
		# the window behind them, so the window was drawn over their glow. Counted 1.5
		# farther, the dimming and the frame are drawn after everything on the table (13
		# and more away) and before the whole row (6.7 at most).
		prize_dim.sorting_offset = -1.5
		g.cam.add_child(prize_dim)
		prize_frame = MeshInstance3D.new()
		var fm := QuadMesh.new()
		fm.size = PRIZE_QUAD
		var fmat := ShaderMaterial.new()
		fmat.shader = load("res://shaders/frame.gdshader")
		fmat.set_shader_parameter("quad_size", PRIZE_QUAD)
		fmat.set_shader_parameter("panel_size", PRIZE_PANEL)
		fmat.set_shader_parameter("spot_gap", SPOT_GAP)
		fmat.set_shader_parameter("spot_size", SPOT_SIZE)
		fmat.set_shader_parameter("spot_y", SPOT_Y)
		prize_frame.mesh = fm
		prize_frame.material_override = fmat
		prize_frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		prize_frame.position = Vector3(0, PRIZE_Y, PRIZE_Z)
		prize_frame.scale = Vector3(PRIZE_K, PRIZE_K, 1.0)
		prize_frame.sorting_offset = -1.5
		g.cam.add_child(prize_frame)
	prize_frame.visible = true
	(prize_frame.material_override as ShaderMaterial).set_shader_parameter("spots", g.prize_count())
	prize_dim.visible = true
	g.hud.btn_hidden = on
	g.hud.btn.visible = not on and g.hud.btn.text != ""
	# HP and damage numbers draw over everything, so put them away while it is open,
	# including those of cards that come into play or are turned over meanwhile.
	Card.hush_labels(g.net_cards.values(), on)
	if on:
		g.hud.set_hint("")
		g.hud.show_preview(null, -1, 0, "")
	var dmat: StandardMaterial3D = (prize_dim.mesh as QuadMesh).material
	var tw := g.create_tween().set_parallel(true)
	tw.tween_method(func(v: float) -> void: prize_frame.set_instance_shader_parameter("fade", v), 0.0 if on else 1.0, 1.0 if on else 0.0, 0.28)
	tw.tween_property(dmat, "albedo_color:a", 0.55 if on else 0.0, 0.28)
	if on:
		# Screen heights of the frame's top edge, its two hairlines and its bottom edge
		# (0.62 and 0.74 are the strip heights in frame.gdshader).
		var ys: Array = []
		for y: float in [PRIZE_PANEL.y * 0.5, PRIZE_PANEL.y * 0.5 - 0.62, -PRIZE_PANEL.y * 0.5 + 0.74, -PRIZE_PANEL.y * 0.5]:
			ys.append(g.cam.unproject_position(g.cam_xf * _panel_at(0.0, y)).y)
		# And where the number under each spot goes.
		var nums: Array = []
		for i in g.prize_count():
			nums.append(g.cam.unproject_position(g.cam_xf * _panel_at(_spot_x(i), SPOT_NUM_Y)))
		g.hud.show_prize_ui(title, note, g.prize_need, ys[0], ys[1], ys[2], ys[3], nums)
		var a := g.cam.unproject_position(g.cam_xf * _panel_at(-PRIZE_PANEL.x * 0.5, PRIZE_PANEL.y * 0.5))
		var b := g.cam.unproject_position(g.cam_xf * _panel_at(PRIZE_PANEL.x * 0.5, -PRIZE_PANEL.y * 0.5))
		prize_rect = Rect2(a, b - a)
	else:
		g.hud.hide_prize_ui()
		tw.chain().tween_callback(func() -> void:
			prize_frame.visible = false
			prize_dim.visible = false
		)


## Point (`x`, `y`) of the window's panel, from its centre in its full-size units, in
## camera space.
func _panel_at(x: float, y: float) -> Vector3:
	return Vector3(x * PRIZE_K, PRIZE_Y + y * PRIZE_K, PRIZE_Z)


## How far along the panel spot `i` is from its middle.
func _spot_x(i: int) -> float:
	return (i - (g.prize_count() - 1) * 0.5) * SPOT_GAP


## Where the Sigil of spot `i` is held in the window: over its spot, chosen or not (a
## chosen one is told by its glow, and stays inside its spot).
func _prize_slot(i: int) -> Array:
	# The spot on the panel, brought forward along the line of sight to the row of cards.
	var lp := _panel_at(_spot_x(i), SPOT_Y) * (PRIZE_ROW_Z / PRIZE_Z)
	return [g.cam_xf * lp, g.cam_q * Quaternion(Vector3.UP, PI), 0.62 * PRIZE_K]


## The human clicked Prize card `c` in the window: choose it or put it back.
func toggle_prize(c: Card) -> void:
	if g.prize_sel.has(c):
		g.prize_sel.erase(c)
	elif g.prize_sel.size() < g.prize_need:
		g.prize_sel.append(c)
	elif g.prize_need == 1:
		g.prize_sel = [c]
	else:
		c.nudge()
		return
	Sfx.play("sigil_pick")
	g.refresh()


## Move a benched creature into the empty Active spot.
func promote(p: int) -> void:
	var pl: Dictionary = g.P[p]
	if pl.bench.is_empty():
		return
	# A lone Benched creature steps up by itself: there is nothing to choose. Both
	# games of an online match skip the choice alike, so no message is sent for it.
	var c: Card = pl.bench[0]
	if pl.bench.size() > 1 and p == 1 and g.tutorial != null:
		c = g.tutorial.promote_pick(p)
	elif pl.bench.size() > 1:
		c = await g.choices.pick_bench(p, tr("Your Vanguard was defeated: click a Reserve creature to take its place"))
	g.journal.note(tr("P%d promotes %s") % [p, c.data.name], c)
	pl.bench.erase(c)
	pl.active = c
	c.zone = "active"
	Sfx.play("promote")
	g.table.layout_field(p, 0.4)
	g.refresh()
	await g.wait(0.6)
	# The attack that defeated the last Vanguard may leave the new one a Special
	# Condition (the `promote_status` step).
	var s := String(pl.get("promote_status", ""))
	if s != "":
		pl.erase("promote_status")
		g.status.afflict(c, s)
		await g.wait(0.4)


## What attack `atk` of `a` would do to `d` right now, for the window it is chosen from:
## the damage after everything that changes it (what the attack counts, marks, Gear,
## Fields, Weakness, Resistance, whatever protects the Defender), and where coins come
## into it. `lo` and `hi` are the damage with every coin against the attacker and with
## every coin for it; `open` means heads can keep adding to `hi`. Nothing is changed.
func attack_preview(a: Card, d: Card, atk: Dictionary) -> Dictionary:
	var out := {"printed": int(atk.dmg), "lo": 0, "hi": 0, "open": false, "vary": false, "may_fail": false, "fails": false,
		"coin_before": false, "coin_after": false, "weak": false, "resist": false, "blocked": false}
	if d == null:
		out.lo = int(atk.dmg)
		out.hi = int(atk.dmg)
		return out
	var sides: Array = []
	for best: bool in [false, true]:
		var x := {"p": a.owner_id, "a": a, "d": d, "atk": atk, "base": int(atk.dmg), "hit": true, "dmg": 0, "pierce": false, "ops": [],
			"best": best, "coin": false, "coin_after": false, "open": false, "vary": false}
		if a.marks.has("focus") and a.marks.focus.name == atk.name:
			x.base = int(x.base) * int(a.marks.focus.n)
		for op: Dictionary in atk.get("fx", []):
			var e := Effects.of("attack", op.op)
			e.preview(g, x, op)
			if e.flips_after(op):
				x.coin_after = true
		var r := calc_damage(a, d, int(x.base), x.pierce, x.get("no_wr", false)) if x.hit else [0, false, false]
		x["r"] = r
		sides.append(x)
	var worst: Dictionary = sides[0]
	var best_x: Dictionary = sides[1]
	out.lo = int(worst.r[0])
	out.hi = int(best_x.r[0])
	out.open = best_x.open
	out.vary = best_x.vary
	out.coin_before = best_x.coin or worst.coin
	out.coin_after = best_x.coin_after or worst.coin_after
	out.fails = not best_x.hit
	out.may_fail = not worst.hit and best_x.hit
	out.weak = best_x.r[1] and out.hi > 0
	out.resist = best_x.r[2]
	out.blocked = best_x.hit and int(best_x.base) > 0 and out.hi == 0
	# A Confused or blinded attacker flips before it may attack at all.
	if a.cond == "confused" or a.marks.has("blind"):
		out.coin_before = true
		out.may_fail = not out.fails
		out.lo = 0
	return out


## Why player `p` cannot use attack `i` of their Active now, in words; "" if they can.
func attack_why(p: int, i: int) -> String:
	if g.rules.can_use_attack(p, i):
		return ""
	var a: Card = g.P[p].active
	if a == null:
		return ""
	if g.setup:
		return tr("Not during set-up")
	if g.P[1 - p].active == null:
		return tr("There is nothing to attack")
	if a.cond == "asleep" or a.cond == "paralyzed":
		return tr("%s cannot attack") % tr(DB.STATUS_NAME[a.cond])
	if p == g.first_p and g.P[p].turns <= 1:
		return tr("No attack on the first turn of the game")
	if a.marks.has("disarm"):
		return tr("Its attacks are disarmed this turn")
	if a.locked.has(i):
		return tr("This attack is spent for the rest of the game")
	for m: String in ["seal", "spent"]:
		if a.marks.has(m) and int(a.marks[m].n) == i:
			return tr("This attack cannot be used this turn")
	var atk: Dictionary = g.rules.attacks_of(a)[i]
	var lack := g.rules.missing_for(g.rules.payer_of(a, atk), atk.cost)
	if not lack.is_empty():
		var parts: Array = []
		for k: String in lack:
			var t := "%d %s" % [lack.count(k), tr("Raw") if k == "any" else tr(DB.elem_name(k))]
			if not parts.has(t):
				parts.append(t)
		return tr("Needs more Aether: %s") % ", ".join(parts)
	if not g.rules.can_pay_extra(a, atk):
		return tr("Not enough Aether to pay for it")
	return tr("Cannot be used now")
