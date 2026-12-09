extends Effect
## Take every Energy card off all of the attacker's side's creatures and put each one
## back on one of them at random.


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var p: int = x.p
	var us: Array = g.rules.creatures(p).filter(func(u: Card) -> bool: return u.hp > 0)
	var all: Array = []
	for u: Card in us:
		all.append_array(u.attached)
		u.attached = []
	if all.is_empty() or us.is_empty():
		return
	g.rules.mix(all)
	for e: Card in all:
		var t: Card = g.rules.any_of(us)
		t.attached.append(e)
		e.host = t
	g.journal.note(I18n.t("P%d's %d crystals are scattered at random among their creatures") % [p, all.size()])
	Sfx.play("energy_scatter")
	g.table.layout_field(p, 0.45)
	for u: Card in us:
		u.punch(0.1)
	await g.wait(0.6)
	g.refresh()


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return -6.0
