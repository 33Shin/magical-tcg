extends Effect
## For the rest of the turn, attacks by its owner's creatures that ascend from the
## creature named `from` do `n` more damage to the opposing Active (while this creature
## stays in play with its ability working). Give the ability "flip": true to make it
## depend on a coin.


## The meta that holds the turn (counted over both players) it was used in.
const KEY := "line_boost_turn"


func _turns(g: Game) -> int:
	return int(g.P[0].turns) + int(g.P[1].turns)


func _of_line(a: Card, ab: Dictionary) -> bool:
	return DB.evolves_species(a.data) == str(ab.get("from", ""))


func listens() -> bool:
	return true


## Worth it when the Active is of the line and can attack this turn.
func ai_use(g: Game, c: Card, ab: Dictionary) -> bool:
	var act: Card = g.P[c.owner_id].active
	return act != null and _of_line(act, ab) and g.rules.can_attack(c.owner_id) and int(c.get_meta(KEY, -1)) != _turns(g)


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	c.set_meta(KEY, _turns(g))
	g.journal.note(I18n.t("This turn, attacks of creatures that ascend from %s do %d more damage") % [str(ab.get("from", "")), int(ab.get("n", 10))], c)
	Sfx.play("mark_charge")
	g.fx.shockwave(c.position, DB.col(c.data.elem), 2.0, 0.5)
	await g.wait(0.4)


func attack_bonus(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	var a: Card = x.a
	if int(host.get_meta(KEY, -1)) == _turns(g) and a.owner_id == host.owner_id and g.turn_p == host.owner_id and _of_line(a, src.def):
		x.n += int(src.def.get("n", 10))
