extends Effect
## This creature cannot be given Special Conditions.


func can_afflict(_g: Game, src: Dictionary, x: Dictionary) -> void:
	if src.host == x.c:
		x.ok = false
