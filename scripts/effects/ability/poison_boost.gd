extends Effect
## Until the end of its owner's next turn, every Poisoned creature takes `n` damage (20
## if not given) from Poison between turns instead of its usual amount. It stops working
## while this creature's ability does (Asleep, Confused, Paralyzed) or once it leaves
## play. Give the ability "flip": true to make it depend on a coin.


## The meta that holds the last turn (counted over both players) it lasts through.
const KEY := "poison_boost_until"


func _turns(g: Game) -> int:
	return int(g.P[0].turns) + int(g.P[1].turns)


func listens() -> bool:
	return true


## Worth it when a Poisoned creature of the opponent's is in play or about to be.
func ai_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	var foe: Card = g.P[1 - c.owner_id].active
	var mine: Card = g.P[c.owner_id].active
	if mine != null and mine.poison and (foe == null or not foe.poison):
		return false
	if foe != null and foe.poison:
		return true
	# Its owner's Active can poison.
	if mine != null:
		for atk: Dictionary in g.rules.attacks_of(mine):
			for op: Dictionary in atk.get("fx", []):
				if op.op == "status" and str(op.get("s", "")) == "poison" and str(op.get("who", "")) != "self":
					return true
	return false


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	# Through the end of the owner's next turn: this turn and the two after it.
	c.set_meta(KEY, _turns(g) + 2)
	g.journal.note(I18n.t("Until the end of its owner's next turn, Poison does %d damage") % int(ab.get("n", 20)), c)
	Sfx.play("status_poison")
	g.fx.shockwave(c.position, DB.STATUS_COL.poison, 2.4, 0.6)
	await g.wait(0.4)


func poison_dmg(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	if int(host.get_meta(KEY, -1)) >= _turns(g) and host.zone in ["active", "bench"]:
		x.n = maxi(int(x.n), int(src.def.get("n", 20)))
