extends Effect
## Remove all Special Conditions from one of your creatures.


func aim() -> String:
	return "sick"


func run(g: Game, _p: int, c: Card, target: Card) -> void:
	var col: Color = DB.col(c.data.elem)
	await g.wait(g.fx.projectile(c.position, target.position, col, 0.4, 2.2, 0.8))
	g.status.cure(target)
	Sfx.play("cure")
	target.flash(col, 0.6)
	g.fx.shockwave(target.position, col, 1.8, 0.6)
	g.fx.number(target.position + Vector3(0, 0.6, 0), I18n.t("Cured"), col.lightened(0.3))


## AI: a curing Crystal goes where there is something to cure.
func ai_bind(g: Game, _e: Card, u: Card) -> float:
	return 1.0 if not g.status.status_list(u).is_empty() else 0.0


func ai_target(g: Game, p: int, _c: Card, opts: Array) -> Card:
	var a: Card = g.P[p].active
	return a if opts.has(a) else opts[0]
