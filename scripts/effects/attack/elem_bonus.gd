extends Effect
## If the Defender is of element `elem`, the attack's base damage is multiplied by
## `mult` (2 by default). Put it first, before steps that add damage.


func _hits(x: Dictionary, op: Dictionary) -> bool:
	var d: Card = x.d
	return d != null and d.data.elem == str(op.elem)


func power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	if _hits(x, op):
		x.base = int(x.base) * int(op.get("mult", 2))


func ai_power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	if _hits(x, op):
		x.base = float(x.base) * float(op.get("mult", 2))


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
