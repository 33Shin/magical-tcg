extends Effect
## While a creature named `to` is its owner's Active, that creature may also use this
## creature's attacks, paid for by the Energy attached to this creature (the Active needs
## none of its own). The attack is the Active's own in every other way: its element,
## its damage, what its steps count on the attacker, and an extra cost is discarded
## from it. An Active of no element (the Bellstar Effigy token) meets no Weakness or
## Resistance with it.


func lend_attacks(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	var c: Card = x.c
	if c == host or c.owner_id != host.owner_id or g.P[c.owner_id].active != c:
		return
	if DB.species_of(c.data) != str(src.def.get("to", "")):
		return
	var more: Array = []
	for atk: Dictionary in host.data.get("attacks", []):
		var lent := atk.duplicate()
		lent["payer"] = host
		more.append(lent)
	if not more.is_empty():
		x.list = (x.list as Array) + more
		_trace(g, host, "lends its attacks to " + c.data.name)


## Test runs (--log): say once a turn that it changed something.
var _said := {}


func _trace(g: Game, host: Card, what: String) -> void:
	if not g.verbose:
		return
	var k := "%s|%d" % [host.net_id, int(g.P[0].turns) + int(g.P[1].turns)]
	if not _said.has(k):
		_said[k] = true
		print("[abil] %s: %s" % [host.data.name, what])
