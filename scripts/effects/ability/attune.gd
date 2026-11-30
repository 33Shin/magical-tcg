extends Effect
## For the rest of the turn every Energy attached to this creature counts as element
## `elem`. (Give the ability "repeat": true; using it twice in a turn changes nothing.)


func can_use(_g: Game, c: Card, _ab: Dictionary) -> bool:
	return not c.attached.is_empty() and not c.marks.has("attune")


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	c.marks["attune"] = {"n": 1, "ends": c.owner_id, "skip": 0, "elem": ab.elem}
	g.update_status(c)
	g.note(I18n.t("%s's Energy all counts as %s this turn") % [c.data.name, I18n.t(DB.elem_name(ab.elem))])
	c.wave(DB.ELEM[ab.elem])
	await g.wait(0.4)


## Worth it only when it lets the Active pay for an attack it could not otherwise.
func ai_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	return c == g.P[c.owner_id].active and not g.missing(c).is_empty()
