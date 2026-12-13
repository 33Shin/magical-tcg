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
		# The opening hand is random and a hand with no Base creature is redealt (see
		# game.gd mulligans()), so a deck only needs enough Bases that this is not common.
		var basics: int = built.filter(func(c: Dictionary) -> bool: return DB.matches(c, "basic")).size()
		check(p.is_empty() and built.size() == Decks.SIZE and basics >= 6, "%s is legal, builds to 60 and holds %d Base creatures %s" % [d.id, basics, p])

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
	var ember_ex := DB.CARDS.filter(func(c: Dictionary) -> bool: return c.type == "unit" and c.elem == "ember" and int(c.stage) == 2).size()
	check(ember_ex > 0 and Decks.pool({"type": "unit", "elem": "ember", "stage": 2}).size() == ember_ex, "pool() filters by type, element and stage")
	check(Decks.pool({"text": "poisoned"}).size() > 3, "pool() searches rules text")

	# Editor.
	check(not Decks.add(first, "cor-191") and Decks.why_not(first, "cor-191") != "", "a ready-made deck cannot be changed")
	var mine := Decks.copy_of(first, "Deck Check Scratch")
	check(mine.user and Decks.legal(mine), "copy_of() gives an editable, legal copy")
	check(not Decks.add(mine, "cor-191"), "a full deck takes no more cards")
	# A basic Energy card of the deck's, whichever deck is first.
	var shard := ""
	for k: String in mine.cards:
		if DB.matches(DB.card(k), "energy") and not DB.card(k).has("provides"):
			shard = k
			break
	check(Decks.remove(mine, shard) and Decks.count(mine) == 59 and not Decks.legal(mine), "remove() takes a card out; 59 cards is not legal")
	var had := Decks.copies(mine, "cor-191")
	check(Decks.add(mine, "cor-191") and Decks.copies(mine, "cor-191") == had + 1, "add() puts a card in")
	Decks.set_count(mine, "cor-191", 9)
	check(Decks.copies(mine, "cor-191") == Decks.COPIES, "set_count() stops at 4 copies")
	Decks.set_count(mine, shard, 30)
	check(Decks.copies(mine, shard) == 30, "basic Energy has no copy limit")
	# Levels of one creature share its name, and so its four copies.
	var lv := Decks.blank("Deck Check Levels")
	Decks.set_count(lv, "cor-005", 3)
	check(Decks.add(lv, "cor-006") and not Decks.add(lv, "cor-006") and Decks.named(lv, "cor-006") == Decks.COPIES, "two levels of a creature share its 4 copies")
	Decks.set_count(lv, "cor-006", 4)
	check(Decks.copies(lv, "cor-006") == 1, "set_count() leaves room for the other levels")
	lv.cards["cor-006"] = 2
	check(Decks.problems(lv).any(func(m: String) -> bool: return m.contains("5 cards named Ninewick Vixen")), "problems() reports too many cards of one name")
	# An Exalted creature needs an earlier stage of its line, but not its Ascended one.
	var ex: Dictionary = Decks.pool({"type": "unit", "stage": 2})[0]
	var mid: Dictionary = DB.card(ex.evolves)
	var line := Decks.blank("Deck Check Line")
	Decks.set_count(line, ex.id, 1)
	check(Decks.problems(line).any(func(m: String) -> bool: return m.contains("ascends from")), "problems() reports an Exalted creature alone")
	Decks.set_count(line, mid.evolves, 1)
	check(not Decks.problems(line).any(func(m: String) -> bool: return m.contains("ascends from")), "an Exalted creature with only its Base creature is allowed")
	# Take out the Base creature some Ascended one in the deck grows from, whichever deck is first.
	var under := ""
	for cname: String in mine.cards:
		var cd: Dictionary = DB.card(cname)
		if cd.get("type", "") == "unit" and int(cd.get("stage", 0)) == 1 and mine.cards.has(cd.get("evolves", "")):
			under = cd.evolves
			break
	check(under != "", "the first deck has an evolution line to test with")
	Decks.set_count(mine, under, 0)
	check(Decks.problems(mine).any(func(m: String) -> bool: return m.contains("ascends from")), "problems() reports an Ascension card with nothing under it")
	# Foil versions (data/foils.json): every Crystal comes in Uncommon and Rare, every
	# Divine Tactic in Rare and Sigil, every Exalted creature in Rare, Gilt and
	# Relic; all versions share the 4 copies.
	var divine := ""
	for d: Dictionary in DB.CARDS:
		var want: Array = []
		if d.type == "energy":
			want = ["uncommon", "rare"]
		elif d.type == "tactic" and d.get("kind", "") == "divine":
			want = ["rare", "sigil"]
			divine = d.id
		elif d.type == "unit" and int(d.get("stage", 0)) == 2:
			want = ["rare", "relic", "gilt"]
		for f: String in want:
			check(Foils.has(d.id, f), "%s comes in %s" % [d.name, Foils.title(f)])
	check(Foils.of("cor-191").is_empty(), "Pell the Motley has no foil")
	var fo := Decks.blank("Deck Check Foils")
	check(not Decks.add(fo, "cor-191", "sigil"), "a card with no foil cannot go in as one")
	check(Decks.add(fo, divine, "sigil") and Decks.add(fo, divine, "sigil") and Decks.add(fo, divine), "add() puts foil and plain copies in")
	check(Decks.copies(fo, divine) == 3 and Decks.held(fo, divine, "sigil") == 2 and Decks.held(fo, divine) == 1, "held() counts each version: %s" % [fo])
	check(Decks.add(fo, divine) and not Decks.add(fo, divine, "sigil") and not Decks.add(fo, divine), "every version counts towards the same 4 copies")
	check(Decks.versions(fo, divine).size() == 2 and Decks.versions(fo, divine)[0].finish == "", "versions() lists the plain print first")
	check(Decks.remove(fo, divine) and Decks.remove(fo, divine) and not Decks.remove(fo, divine) and Decks.held(fo, divine, "sigil") == 2, "remove() takes one version out and no other")
	Decks.set_count(fo, divine, 1)
	check(Decks.held(fo, divine, "sigil") == 1 and Decks.held(fo, divine) == 0, "set_count() below the foils takes foils off")
	check(Decks.remove(fo, divine, "sigil") and Decks.copies(fo, divine) == 0 and fo.foils.is_empty(), "the last foil out leaves nothing behind")
	var err := Decks.save(mine)
	check(err == "" and mine.id == "deck-check-scratch", "save() writes it as %s %s" % [mine.id, err])
	var back := Decks.find(mine.id)
	check(not back.is_empty() and back.user and back.cards == mine.cards, "the saved deck reads back the same")
	# A legal deck with foils in it, saved and read back.
	var fd := Decks.copy_of(first, "Deck Check Foil Deck")
	Decks.set_count(fd, divine, 0)
	for k in 2:
		Decks.remove(fd, shard)
	while Decks.count(fd) > Decks.SIZE - 2:
		Decks.remove(fd, shard)
	check(Decks.add(fd, divine, "sigil") and Decks.add(fd, divine), "a deck takes a foil copy beside a plain one")
	while Decks.count(fd) < Decks.SIZE:
		Decks.add(fd, shard)
	check(Decks.legal(fd) and Decks.save(fd) == "", "the deck with a foil is legal and saves")
	var fback := Decks.find(fd.id)
	check(fback.foils == fd.foils and Decks.held(fback, divine, "sigil") == 1, "its foils read back the same: %s" % [fback.foils])
	check(Decks.build(fback).filter(func(c: Dictionary) -> bool: return c.id == divine).size() == 2, "a foil copy plays as the card")
	check(Decks.delete(fback), "the foil deck is removed again")
	check(Decks.delete(back) and Decks.find(mine.id).is_empty(), "delete() removes it")

	# The expansions switch (title screen): off hides the ready-made decks with expansion
	# cards and the expansion cards in the editor, but never the player's own decks.
	var was_on := Decks.expansions_on()
	Settings.set_v("game/expansions", true)
	var every := Decks.premade().size()
	var with_din := Decks.premade().filter(func(d: Dictionary) -> bool: return not Decks.core_only(d)).size()
	var own := Decks.copy_of(Decks.find("din-deck-001"), "Deck Check Expansion")
	check(with_din > 0 and not own.is_empty() and Decks.save(own) == "", "a deck of expansion cards saves as the player's own")
	Settings.set_v("game/expansions", false)
	check(Decks.premade().size() == every - with_din and Decks.premade().all(Decks.core_only), "switched off, %d ready-made decks with expansion cards are hidden" % with_din)
	check(Decks.all().any(func(d: Dictionary) -> bool: return d.id == own.id), "switched off, the player's own expansion deck still shows")
	check(Decks.pool().all(func(d: Dictionary) -> bool: return String(d.expansion) == "core"), "switched off, the editor offers only Core Set cards")
	check(not Decks.find("din-deck-001").is_empty(), "find() still finds a hidden ready-made deck")
	Settings.set_v("game/expansions", was_on)
	check(Decks.delete(Decks.find(own.id)), "the expansion deck is removed again")

	print("\n%s" % ("All deck checks passed." if failed == 0 else "%d deck checks FAILED." % failed))
	quit(1 if failed > 0 else 0)
