extends Effect
## No Tactic cards can be played, by either player.


func can_play_tactic(g: Game, src: Dictionary, x: Dictionary) -> void:
	x.ok = false
	_trace(g, src.host, "no Tactic can be played")


## Test runs (--log): say once a turn that it changed something.
var _said := {}


func _trace(g: Game, host: Card, what: String) -> void:
	if not g.verbose:
		return
	var k := "%s|%d" % [host.net_id, int(g.P[0].turns) + int(g.P[1].turns)]
	if not _said.has(k):
		_said[k] = true
		print("[abil] %s: %s" % [host.data.name, what])
