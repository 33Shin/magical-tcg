extends Effect
## Its owner's Benched creatures take no damage from attacks and tactics. With
## "attacks_only": true only attacks are kept off; with "while_active": true it works
## only while this creature is its owner's Active; with "no_status": true it stops while
## this creature has any Special Condition (Poisoned and Burned too).


func guards_bench(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	var def: Dictionary = src.def
	if host.owner_id != x.p:
		return
	if def.get("attacks_only", false) and str(x.get("by", "")) != "attack":
		return
	if def.get("while_active", false) and g.P[host.owner_id].active != host:
		return
	if def.get("no_status", false) and not g.status.status_list(host).is_empty():
		return
	x.ok = true
	_trace(g, host, "guards the Reserve")


## Test runs (--log): say once a turn that it changed something.
var _said := {}


func _trace(g: Game, host: Card, what: String) -> void:
	if not g.verbose:
		return
	var k := "%s|%d" % [host.net_id, int(g.P[0].turns) + int(g.P[1].turns)]
	if not _said.has(k):
		_said[k] = true
		print("[abil] %s: %s" % [host.data.name, what])
