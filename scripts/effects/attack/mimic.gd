extends Effect
## Use one of the Defender's attacks as this attack: the one that would do the most, or
## with "choose": true one the attacker chooses. Its Energy cost is ignored. With
## "coin": true a coin is flipped first: on tails the attack does nothing.


## The Defender's attacks that can be copied.
func _list(g: Game, x: Dictionary) -> Array:
	return g.rules.attacks_of(x.d).filter(func(atk: Dictionary) -> bool:
		return not atk.get("fx", []).any(func(o: Dictionary) -> bool: return o.op == "mimic"))


func _best(g: Game, x: Dictionary) -> Dictionary:
	var best := {}
	var top := -1.0
	for atk: Dictionary in _list(g, x):
		var e := g.ai.est_damage(x.a, x.d, atk)
		if e > top:
			top = e
			best = atk
	return best


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var atk := _best(g, x)
	if atk.is_empty():
		x.hit = false
		return
	if op.get("coin", false) and not await g.choices.flip(x.a, {"effect": x.atk.name, "purpose": I18n.t("Attack Check")}):
		x.hit = false
		return
	var list := _list(g, x)
	if op.get("choose", false) and g.human(x.p) and list.size() > 1:
		atk = list[await g.choices.choose_option(I18n.t("Copy which attack?"), list.map(func(k: Dictionary) -> String: return "%s    %d" % [k.name, int(k.dmg)]),
				list.map(func(_k: Dictionary) -> String: return "attack"))]
	var a: Card = x.a
	g.journal.note(I18n.t("%s copies %s") % [a.data.name, atk.name])
	Sfx.play("mimic")
	g.fx.number(a.position + Vector3(0, 0.6, 0), atk.name, Color(0.9, 0.9, 1.0))
	await g.wait(0.4)
	x.base = int(atk.dmg)
	var ops: Array = x.ops
	ops.append_array(atk.get("fx", []))


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var atk := _best(g, x)
	if not atk.is_empty():
		x.base = float(atk.dmg)
		if op.get("coin", false):
			x.mult = float(x.get("mult", 1.0)) * 0.5


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	var atk := _best(g, x)
	if atk.is_empty() or (op.get("coin", false) and not x.best):
		x.hit = false
	else:
		x.base = int(atk.dmg)
	if op.get("coin", false):
		x.coin = true
