extends Effect
## While its owner's Active is a creature whose name contains `named` (any, if not
## given), damage the opponent's attacks do to that Active is reduced by an amount picked
## at random from `cuts` ([0, 10, 20] if not given), picked anew for each attack.


func _covers(g: Game, host: Card, a: Card, d: Card, def: Dictionary) -> bool:
	if d == null or a == null or d.owner_id != host.owner_id or a.owner_id == host.owner_id:
		return false
	if g.P[host.owner_id].active != d or g.turn_p == host.owner_id:
		return false
	return not def.has("named") or DB.species_of(d.data).contains(str(def.named))


## The meta on the Defender holding this ability's roll for the attack under way.
func _key(host: Card) -> String:
	return "shroud_" + host.net_id.replace(":", "_")


func _turns(g: Game) -> int:
	return int(g.P[0].turns) + int(g.P[1].turns)


## The roll is made once, as the attack is about to land (a question such as
## damage_taken must not use the dice: the attack window asks it too).
func before_hit(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	var d: Card = x.d
	if not _covers(g, host, x.a, d, src.def):
		return
	var cuts: Array = src.def.get("cuts", [0, 10, 20])
	var cut := int(g.rules.any_of(cuts))
	d.set_meta(_key(host), [_turns(g), cut])
	g.journal.note(I18n.t("%s shrouds %s: %d less damage") % [host.data.name, d.data.name, cut], host, d)


func damage_taken(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	var d: Card = x.d
	if not _covers(g, host, x.a, d, src.def):
		return
	var roll: Array = d.get_meta(_key(host), [])
	if roll.size() == 2 and int(roll[0]) == _turns(g):
		x.n -= int(roll[1])
