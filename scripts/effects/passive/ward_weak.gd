extends Effect
## Its owner's creatures of element `elem` (all of them, if not given) have no Weakness.


func weakness(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	var c: Card = x.c
	if c.owner_id == host.owner_id and (not src.def.has("elem") or c.data.elem == str(src.def.elem)):
		if str(x.elem) != "":
			_trace(g, host, "no Weakness for " + c.data.name)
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
