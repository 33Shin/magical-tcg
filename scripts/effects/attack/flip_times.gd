extends Effect
## Flip `n` coins: `each` more damage per heads. With "n": "attached" it is one coin
## for each Energy card attached to the attacker (each of element `elem` only, if
## given). With "discard": true the attacker then discards one such Energy card for
## every heads. The number of heads is kept in x.heads for later steps (`status` with
## `if_heads`).
## Other coin counts: "n": "counters" (one per damage counter, 10 damage, on the
## attacker), "foe_bench" (one per creature on the opponent's Bench), "dark_bench" (one
## per creature with "Dark" in its name on the attacker's own Bench). With "foe": true
## the opponent flips the coins; with "count": "tails" the damage is per tails instead.
## With `recoil` the attacker then does that much damage to itself for every heads.


func _coins(g: Game, x: Dictionary, op: Dictionary) -> int:
	var a: Card = x.a
	match str(op.n):
		"attached":
			var el: String = op.get("elem", "")
			return a.attached.filter(func(e: Card) -> bool: return el == "" or e.data.elem == el).size()
		"counters":
			return maxi(a.max_hp - a.hp, 0) / 10
		"foe_bench":
			return g.P[1 - a.owner_id].bench.size()
		"dark_bench":
			return g.P[a.owner_id].bench.filter(func(u: Card) -> bool: return (" " + u.data.name + " ").contains(" Dark ")).size()
	return int(op.n)


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	# All the coins are flipped at the same time.
	var why := {"effect": x.atk.name, "purpose": I18n.t("Damage Multiplier ×%d") % int(op.each)}
	if op.get("foe", false):
		why["p"] = 1 - int(x.p)
	var res: Array = await g.choices.flips(_coins(g, x, op), x.a, why)
	var heads: int = res.count(true)
	x.base += (res.size() - heads if str(op.get("count", "heads")) == "tails" else heads) * int(op.each)
	x["heads"] = int(x.get("heads", 0)) + heads
	if op.has("recoil"):
		x["recoil_heads"] = heads


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	if op.has("recoil") and int(x.get("recoil_heads", 0)) > 0 and a.hp > 0:
		var r: int = int(op.recoil) * int(x.recoil_heads)
		g.journal.note(I18n.t("%s takes %d recoil") % [a.data.name, r])
		Sfx.play("recoil")
		g.status.deal(a, r)
		await g.wait(0.3)
	var n := int(x.get("heads", 0))
	if not op.get("discard", false) or n <= 0 or a.hp <= 0:
		return
	var el: String = op.get("elem", "")
	var pool: Array = a.attached.filter(func(e: Card) -> bool: return el == "" or e.data.elem == el)
	for e: Card in pool.slice(0, n):
		a.attached.erase(e)
		g.journal.note(I18n.t("%s is discarded from %s") % [e.data.name, a.data.name], a, e)
		g.moves.to_grave(e)
		Sfx.play("energy_discard")
		await g.wait(0.12)
	g.table.layout_field(a.owner_id, 0.25)
	await g.wait(0.3)


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base += float(_coins(g, x, op)) * float(op.each) * 0.5


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var s := 0.0
	if op.get("discard", false):
		s -= 4.0 * float(_coins(g, x, op)) * 0.5
	if op.has("recoil"):
		s -= float(op.recoil) * float(_coins(g, x, op)) * 0.25
	return s


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	x.coin = true
	if x.best:
		x.base += _coins(g, x, op) * int(op.each)
