extends Effect
## Heal all damage from each of your creatures. Discard every Energy attached to the
## creatures healed this way.


func can_play(g: Game, p: int, _c: Card) -> bool:
	return g.creatures(p).any(func(u: Card) -> bool: return u.hp < u.max_hp)


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var col: Color = DB.ELEM[c.data.elem]
	for u: Card in g.creatures(p):
		if u.hp >= u.max_hp:
			continue
		g.heal(u, u.max_hp)
		g.fx.shockwave(u.position, col, 1.6, 0.5)
		for e: Card in u.attached.duplicate():
			u.attached.erase(e)
			g.to_grave(e)
		await g.wait(0.2)
	g.layout_field(p, 0.25)
	await g.wait(0.4)


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	var lost := 0
	var healed := 0
	for u: Card in g.creatures(p):
		if u.hp < u.max_hp:
			healed += u.max_hp - u.hp
			lost += u.attached.size()
	return healed >= 60 and lost <= 1
