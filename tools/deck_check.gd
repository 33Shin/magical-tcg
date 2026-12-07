extends SceneTree
## Self-test for scripts/decks.gd: checks every deck list and walks through what a deck
## editor does (copy, change, save, reload, delete). Run from the project folder:
##   Godot --path . --headless -s tools/deck_check.gd

var failed := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
	print("%s  %s" % ["ok  " if ok else "FAIL", what])


func _init() -> void:
	var all := Decks.premade()
	check(all.size() > 0, "%d ready-made decks load" % all.size())
	for d: Dictionary in all:
		var p := Decks.problems(d)
		var built := Decks.build(d)
		var opening: Array = built.slice(built.size() - 7)
		var has_basic: bool = opening.filter(func(c: Dictionary) -> bool: return DB.matches(c, "basic")).size() >= 2
		check(p.is_empty() and built.size() == Decks.SIZE and has_basic, "%s is legal, builds to 60 and opens with two Basics %s" % [d.id, p])

	# Viewer.
	var first: Dictionary = all[0]
	var secs := Decks.sections(first)
	var n := 0
	for s: Dictionary in secs:
		n += int(s.n)
	check(n == Decks.SIZE and secs[0].type == "unit", "sections() covers the whole deck, creatures first")
	var st := Decks.stats(first)
	check(st.total == Decks.SIZE and st.basics > 0 and not Decks.elems(first).is_empty(), "stats() and elems(): %s, %s" % [st.types, Decks.elems(first)])
	check(Decks.pool().size() == DB.CARDS.size(), "pool() lists all %d cards" % DB.CARDS.size())
	check(Decks.pool({"type": "unit", "elem": "ember", "stage": 2}).size() == 1, "pool() filters by type, element and stage")
	check(Decks.pool({"text": "poisoned"}).size() > 3, "pool() searches rules text")

	# Editor.
	check(not Decks.add(first, "Pell the Motley") and Decks.why_not(first, "Pell the Motley") != "", "a ready-made deck cannot be changed")
	var mine := Decks.copy_of(first, "Deck Check Scratch")
	check(mine.user and Decks.legal(mine), "copy_of() gives an editable, legal copy")
	check(not Decks.add(mine, "Pell the Motley"), "a full deck takes no more cards")
	# A basic Energy card of the deck's, whichever deck is first.
	var shard := ""
	for k: String in mine.cards:
		if DB.matches(DB.by_name(k), "energy") and not DB.by_name(k).has("provides"):
			shard = k
			break
	check(Decks.remove(mine, shard) and Decks.count(mine) == 59 and not Decks.legal(mine), "remove() takes a card out; 59 cards is not legal")
	var had := Decks.copies(mine, "Pell the Motley")
	check(Decks.add(mine, "Pell the Motley") and Decks.copies(mine, "Pell the Motley") == had + 1, "add() puts a card in")
	Decks.set_count(mine, "Pell the Motley", 9)
	check(Decks.copies(mine, "Pell the Motley") == Decks.COPIES, "set_count() stops at 4 copies")
	Decks.set_count(mine, shard, 30)
	check(Decks.copies(mine, shard) == 30, "basic Energy has no copy limit")
	# Levels of one creature share its name, and so its four copies.
	var lv := Decks.blank("Deck Check Levels")
	Decks.set_count(lv, "Ninewick Vixen • Lv. 32", 3)
	check(Decks.add(lv, "Ninewick Vixen • Lv. 35") and not Decks.add(lv, "Ninewick Vixen • Lv. 35") and Decks.named(lv, "Ninewick Vixen • Lv. 35") == Decks.COPIES, "two levels of a creature share its 4 copies")
	Decks.set_count(lv, "Ninewick Vixen • Lv. 35", 4)
	check(Decks.copies(lv, "Ninewick Vixen • Lv. 35") == 1, "set_count() leaves room for the other levels")
	lv.cards["Ninewick Vixen • Lv. 35"] = 2
	check(Decks.problems(lv).any(func(m: String) -> bool: return m.contains("5 cards named Ninewick Vixen")), "problems() reports too many cards of one name")
	# An Exalted creature needs an earlier stage of its line, but not its Ascended one.
	var ex: Dictionary = Decks.pool({"type": "unit", "stage": 2})[0]
	var mid: Dictionary = DB.by_name(ex.evolves)
	var line := Decks.blank("Deck Check Line")
	Decks.set_count(line, ex.name, 1)
	check(Decks.problems(line).any(func(m: String) -> bool: return m.contains("ascends from")), "problems() reports an Exalted creature alone")
	Decks.set_count(line, mid.evolves, 1)
	check(not Decks.problems(line).any(func(m: String) -> bool: return m.contains("ascends from")), "an Exalted creature with only its Base creature is allowed")
	# Take out the Base creature some Ascended one in the deck grows from, whichever deck is first.
	var under := ""
	for cname: String in mine.cards:
		var cd: Dictionary = DB.by_name(cname)
		if cd.get("type", "") == "unit" and int(cd.get("stage", 0)) == 1 and mine.cards.has(cd.get("evolves", "")):
			under = cd.evolves
			break
	check(under != "", "the first deck has an evolution line to test with")
	Decks.set_count(mine, under, 0)
	check(Decks.problems(mine).any(func(m: String) -> bool: return m.contains("ascends from")), "problems() reports an Ascension card with nothing under it")
	var err := Decks.save(mine)
	check(err == "" and mine.id == "deck-check-scratch", "save() writes it as %s %s" % [mine.id, err])
	var back := Decks.find(mine.id)
	check(not back.is_empty() and back.user and back.cards == mine.cards, "the saved deck reads back the same")
	check(Decks.delete(back) and Decks.find(mine.id).is_empty(), "delete() removes it")

	print("\n%s" % ("All deck checks passed." if failed == 0 else "%d deck checks FAILED." % failed))
	quit(1 if failed > 0 else 0)
