extends Effect
## The card is played as a Basic creature with `hp` HP (10 if not given). In play it is
## a creature with no attacks that cannot retreat or be given Special Conditions, and
## knocking it out gives no Prize card. Its owner may discard it from play on their
## turn (creature menu). It does not count as the turn's Divine Tactic.


func can_play(g: Game, p: int, _c: Card) -> bool:
	var pl: Dictionary = g.P[p]
	return pl.active == null or pl.bench.size() < Game.BENCH_MAX


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var d: Dictionary = c.data
	var hp := int(d.get("hp", 10))
	var unit := {
		"id": d.id, "name": d.name, "type": "unit", "elem": d.elem, "stage": 0, "hp": hp, "retreat": 0,
		"weak": "", "resist": "", "attacks": [], "prize": 0, "token": true, "was": d.id,
		"text": d.get("text", ""),
	}
	c.become(unit, g.faces[d.id])
	c.max_hp = hp
	c.hp = hp
	c.marks = {}
	c.cond = ""
	c.refresh_stats()
	c.set_glow(Color.WHITE, 0.0)
	await g.moves.place_basic(p, c)


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return g.P[p].bench.size() < 3
