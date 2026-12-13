extends Effect
## Do `n` damage to a creature chosen at random from every other creature in play,
## friend or foe; with `who` "foe", from the opponent's creatures only. No Weakness or
## Resistance.


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	await strike(g, c, int(ab.n), str(ab.get("who", "any")))


## The strike itself, from creature `c`. The attack step of the same name uses it too.
func strike(g: Game, c: Card, n: int, who := "any", attack := false) -> void:
	var all: Array = g.rules.creatures(1 - c.owner_id)
	if who != "foe":
		all = g.everyone().filter(func(u: Card) -> bool: return u != c)
	if all.is_empty():
		return
	var t: Card = g.rules.any_of(all)
	var col: Color = DB.col(c.data.elem)
	await g.wait(g.fx.projectile(c.position + Vector3(0, 3, 0), t.position, col, 0.3, 2.0, 0.6))
	# Nothing an attack does reaches a veiled creature (an ability still does).
	if attack and t.marks.has("veil"):
		g.journal.note(I18n.t("%s strikes at %s, but it is untouchable") % [c.data.name, t.data.name])
		g.fx.number(t.position + Vector3(0, 0.6, 0), I18n.t("Blocked"), Color(0.7, 0.9, 1.0))
		await g.wait(0.3)
		return
	# Nor does an attack's damage reach a guarded Bench.
	if attack and t.zone == "bench" and g.status.guarded(t.owner_id, "attack", t):
		g.journal.note(I18n.t("%s strikes at %s, but it is guarded in the Reserve") % [c.data.name, t.data.name])
		g.fx.number(t.position + Vector3(0, 0.6, 0), I18n.t("Guarded"), Color(0.8, 0.9, 1.0))
		await g.wait(0.3)
		return
	g.fx.impact(t.position, col, 1.0)
	Sfx.play("zap_strike")
	g.journal.note(I18n.t("%s strikes %s for %d") % [c.data.name, t.data.name, n])
	g.status.deal(t, n)
	await g.wait(0.3)
