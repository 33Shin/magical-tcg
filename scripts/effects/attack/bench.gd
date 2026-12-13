extends Effect
## `n` damage to each Benched creature: the opponent's, or with `who` "own" / "all".
## With `elem` only creatures of that element are hit ("defender" = the Defender's;
## a Stone or Native Defender has no type to match, so nothing is hit). With
## "not_dark": true creatures with "Dark" in their name are spared.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var p: int = x.p
	var d: Card = x.d
	var who: String = op.get("who", "foe")
	var el: String = op.get("elem", "")
	if el == "defender":
		if not DB.typed(d.data.elem):
			return
		el = d.data.elem
	var hitlist: Array = []
	if who != "own":
		hitlist.append_array(g.P[1 - p].bench)
	if who != "foe":
		hitlist.append_array(g.P[p].bench)
	if el != "":
		hitlist = hitlist.filter(func(u: Card) -> bool: return u.data.elem == el)
	if op.get("not_dark", false):
		hitlist = hitlist.filter(func(u: Card) -> bool: return not (" " + u.data.name + " ").contains(" Dark "))
	for u: Card in hitlist:
		g.status.bench_hit(u, int(op.n))
	if not hitlist.is_empty():
		Sfx.play("bench_splash")
		await g.wait(0.4)
