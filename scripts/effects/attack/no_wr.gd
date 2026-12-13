extends Effect
## Weakness and Resistance do not apply to this attack's damage. Unlike `pierce`, what
## else protects the Defender, and what comes after Weakness and Resistance, still does.


func power(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	x["no_wr"] = true


func ai_power(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	x["no_wr"] = true


func preview(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	x["no_wr"] = true
