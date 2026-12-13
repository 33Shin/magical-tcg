extends Effect
## Remove one Special Condition from its owner's Active (a person chooses which; the AI
## the worst). With "bench_only": true it can only be used while this creature is on the
## Bench. Give the ability "flip": true to make it depend on a coin.


## The worst first.
const ORDER := ["paralyzed", "asleep", "confused", "burn", "poison"]


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	var act: Card = g.P[c.owner_id].active
	if ab.get("bench_only", false) and not g.P[c.owner_id].bench.has(c):
		return false
	return act != null and not g.status.status_list(act).is_empty()


func use(g: Game, c: Card, _ab: Dictionary, _target: Card) -> void:
	var act: Card = g.P[c.owner_id].active
	if act == null:
		return
	var list := g.status.status_list(act)
	if list.is_empty():
		return
	list.sort_custom(func(a: String, b: String) -> bool: return ORDER.find(a) < ORDER.find(b))
	var s: String = list[0]
	if list.size() > 1 and g.human(c.owner_id):
		var i := await g.choices.choose_option(I18n.t("Choose the affliction to remove"), list.map(func(k: String) -> String: return I18n.t(DB.STATUS_NAME[k])))
		if i >= 0 and i < list.size():
			s = list[i]
	match s:
		"poison":
			act.poison = false
			act.poison_n = 10
		"burn":
			act.burn = false
		_:
			act.cond = ""
	g.journal.note(I18n.t("%s is no longer %s") % [act.data.name, I18n.t(DB.STATUS_NAME[s])], act)
	Sfx.play("cure")
	act.flash(Color(0.7, 1.0, 0.8), 0.5)
	g.fx.number(act.position + Vector3(0, 0.6, 0), I18n.t("Cured"), Color(0.7, 1.0, 0.8))
	g.status.update_status(act)
	await g.wait(0.4)
