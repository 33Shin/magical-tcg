extends Effect
## Does to the Defender what the last attack did to the attacker during the opponent's
## last turn: the same damage (no Weakness or Resistance) and the same Special
## Conditions. Fails if that attack did neither.


func power(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	if a.last_hit <= 0 and a.last_fx.is_empty():
		x.hit = false
	else:
		x.base = a.last_hit
		x.pierce = true
		# Kept here: the attacker's own record may be gone by the time the blow lands.
		x["mirror"] = a.last_fx.duplicate()


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var d: Card = x.d
	if d.hp <= 0 or d.marks.has("veil"):
		return
	for s: String in x.get("mirror", []):
		g.status.afflict(d, s)


func ai_power(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	x.base = float(a.last_hit)
	x.pierce = true


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
