extends Effect
## While this creature is on its owner's Bench, attacks (either player's) do no damage to
## it.


func guards_bench(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	if x.get("c") == host and str(x.get("by", "")) == "attack" and g.P[host.owner_id].bench.has(host):
		x.ok = true
		_trace(g, host, "takes no damage in the Reserve")


## Test runs (--log): say once a turn that it changed something.
var _said := {}


func _trace(g: Game, host: Card, what: String) -> void:
	if not g.verbose:
		return
	var k := "%s|%d" % [host.net_id, int(g.P[0].turns) + int(g.P[1].turns)]
	if not _said.has(k):
		_said[k] = true
		print("[abil] %s: %s" % [host.data.name, what])
