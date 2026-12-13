extends Effect
## While this creature is its owner's Active, the opposing Active's Retreat Cost is `n`
## (1 if not given) more.


func retreat_cost(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	if int(x.p) != host.owner_id and g.P[host.owner_id].active == host:
		x.n += int(src.def.get("n", 1))
		_trace(g, host, "opposing Retreat Cost raised")


## Test runs (--log): say once a turn that it changed something.
var _said := {}


func _trace(g: Game, host: Card, what: String) -> void:
	if not g.verbose:
		return
	var k := "%s|%d" % [host.net_id, int(g.P[0].turns) + int(g.P[1].turns)]
	if not _said.has(k):
		_said[k] = true
		print("[abil] %s: %s" % [host.data.name, what])
