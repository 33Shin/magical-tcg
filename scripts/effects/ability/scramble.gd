extends Effect
## Take every damage counter (10 damage each) off the opponent's creatures and put them
## back on those creatures at random, never so many on one that it would be knocked out.


func _foes(g: Game, c: Card) -> Array:
	return g.rules.creatures(1 - c.owner_id)


func _counters(g: Game, c: Card) -> int:
	var n := 0
	for u: Card in _foes(g, c):
		n += maxi(u.max_hp - u.hp, 0) / 10
	return n


func can_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	return _counters(g, c) > 0 and _foes(g, c).size() > 1


## Worth it when the opposing Active carries less than its share of the damage: spread
## at random, more of it is likely to land where the next attack strikes.
func ai_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	var foes := _foes(g, c)
	var act: Card = g.P[1 - c.owner_id].active
	if act == null or foes.size() < 2:
		return false
	var total := _counters(g, c)
	return total >= 2 and float((act.max_hp - act.hp) / 10) < float(total) / foes.size()


func use(g: Game, c: Card, _ab: Dictionary, _target: Card) -> void:
	var foes := _foes(g, c)
	var total := _counters(g, c)
	if total <= 0:
		return
	var room: Array = []
	var got: Array = []
	for u: Card in foes:
		room.append(maxi(u.max_hp / 10 - 1, 0))
		got.append(0)
	# Each counter goes to a creature picked at random among those with room for it.
	for k in total:
		var open: Array = range(foes.size()).filter(func(i: int) -> bool: return got[i] < room[i])
		if open.is_empty():
			break
		got[g.rules.any_of(open)] += 1
	var col: Color = DB.col(c.data.elem)
	Sfx.play("hex")
	for i in foes.size():
		var u: Card = foes[i]
		var before := u.max_hp - u.hp
		u.hp = u.max_hp - got[i] * 10
		u.refresh_stats()
		if u.max_hp - u.hp != before:
			g.fx.shockwave(u.position, col, 1.2, 0.4)
			u.flash(col, 0.4)
		g.journal.note(I18n.t("%s now has %d damage") % [u.data.name, got[i] * 10], u)
	await g.wait(0.6)
