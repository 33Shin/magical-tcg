extends Effect
## While this creature is on its owner's Bench, no creature in play (either player's) has
## Weakness or Resistance.


func _on(g: Game, src: Dictionary) -> bool:
	var host: Card = src.host
	return g.P[host.owner_id].bench.has(host)


func weakness(g: Game, src: Dictionary, x: Dictionary) -> void:
	if _on(g, src):
		if str(x.elem) != "":
			_trace(g, src.host, "no Weakness for " + x.c.data.name)
		x.elem = ""


func resistance(g: Game, src: Dictionary, x: Dictionary) -> void:
	if _on(g, src):
		x.elem = ""


## Test runs (--log): say once a turn that it changed something.
var _said := {}


func _trace(g: Game, host: Card, what: String) -> void:
	if not g.verbose:
		return
	var k := "%s|%d" % [host.net_id, int(g.P[0].turns) + int(g.P[1].turns)]
	if not _said.has(k):
		_said[k] = true
		print("[abil] %s: %s" % [host.data.name, what])
