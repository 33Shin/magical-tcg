extends Effect
## This attack's damage is not affected by Weakness, Resistance or anything protecting
## the Defender.


func power(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	x.pierce = true


func ai_power(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	x.pierce = true
