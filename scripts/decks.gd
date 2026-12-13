class_name Decks
## Deck lists: the ready-made ones in data/decklists.json and the player's own, kept
## in user://decks/. This is everything a deck viewer and a deck editor need; neither
## has to know how a list is stored or what makes it legal.
##
## A deck is a Dictionary:
##   id      unique name used in files and on the command line ("fever-dream")
##   name    what the player sees
##   about   a sentence or two on how it plays
##   cards   card id -> how many
##   foils   card id -> {finish -> how many}: the foil copies among a card's `cards`
##           (Foils). A foil copy plays as the plain card; only its look differs.
##   user    true for the player's own decks, which are the only ones that can be
##           changed, saved and deleted
##
## Viewer:  all(), find(), sections(), stats(), elems(), problems(), text()
## Editor:  blank(), copy_of(), pool(), limit(), can_add(), add(), remove(),
##          set_count(), rename(), save(), delete(); held(), versions() for foils
## Game:    build()

const FILE := "res://data/decklists.json"
const USER_DIR := "user://decks"
## Cards in a deck, and how many of one card it may hold (basic Energy: any number).
const SIZE := 60
const COPIES := 4

const TYPE_ORDER := ["unit", "tactic", "gear", "field", "energy"]
## Shown translated where used: I18n.t(TYPE_TITLE[t]).
const TYPE_TITLE := {
	"unit":
		"Creatures", #i18n
	"tactic":
		"Tactics", #i18n
	"gear":
		"Relics", #i18n
	"field":
		"Domains", #i18n
	"energy":
		"Crystals", #i18n
}
const ELEM_ORDER := ["ember", "tide", "grove", "storm", "void", "neutral", "native"]

static var _premade: Array = _load_premade()


# ── reading ──────────────────────────────────────────────────────────────────

static func _load_premade() -> Array:
	var out: Array = []
	var list: Variant = DB._read(FILE)
	if not list is Array:
		push_error("%s must hold a list of decks" % FILE)
		return out
	var seen := {}
	for d: Variant in list:
		var deck := _clean(d, false)
		if deck.is_empty() or seen.has(deck.id):
			push_error("%s: every deck needs its own id, a name and cards: %s" % [FILE, d])
			continue
		seen[deck.id] = true
		for msg: String in problems(deck):
			push_error("%s, deck %s: %s" % [FILE, deck.id, msg])
		out.append(deck)
	return out


## A deck as it came from elsewhere (over the network), read as one of the ready-made
## decks: {} if it is no deck at all.
static func read(d: Variant) -> Dictionary:
	return _clean(d, false)


## A deck read from a file, with the fields the rest of the code relies on.
static func _clean(d: Variant, user: bool) -> Dictionary:
	if not d is Dictionary or not d.get("cards") is Dictionary or String(d.get("id", "")) == "":
		return {}
	var cards := {}
	for n: Variant in d.cards:
		if int(d.cards[n]) > 0:
			cards[_card_key(String(n))] = int(d.cards[n])
	var deck := {"id": String(d.id), "name": String(d.get("name", d.id)), "about": String(d.get("about", "")), "cards": cards, "foils": {}, "user": user}
	# Foil copies of cards the deck holds, in finishes those cards come in, and no more of
	# them than the deck has copies.
	var foils: Variant = d.get("foils")
	if foils is Dictionary:
		for n0: Variant in foils:
			var n := _card_key(String(n0))
			if foils[n0] is Dictionary and cards.has(n):
				for f: Variant in foils[n0]:
					if Foils.has(n, String(f)) and int(foils[n0][f]) > 0:
						if not deck.foils.has(n):
							deck.foils[n] = {}
						deck.foils[n][String(f)] = int(foils[n0][f])
				_trim(deck, n)
	return deck


## A card in a deck file: its id. Decks saved before cards had ids list names; those are
## read as the id of the card with that name.
static func _card_key(k: String) -> String:
	if DB.card(k).is_empty() and DB.id_of_name(k) != "":
		return DB.id_of_name(k)
	return k


## Whether the expansions are switched on (Settings "game/expansions", the switch at the
## top left of the title screen).
static func expansions_on() -> bool:
	return bool(Settings.get_v("game/expansions"))


## Whether every card of `deck` is from the Core Set.
static func core_only(deck: Dictionary) -> bool:
	for k: String in deck.cards:
		if String(DB.card(k).get("expansion", "core")) != "core":
			return false
	return true


## The ready-made decks that are offered: all of them, or with the expansions switched
## off only those made of Core Set cards.
static func premade() -> Array:
	return _premade if expansions_on() else _premade.filter(core_only)


## The player's own decks, read from disk, by name.
static func mine() -> Array:
	var out: Array = []
	if not DirAccess.dir_exists_absolute(USER_DIR):
		return out
	for f: String in DirAccess.get_files_at(USER_DIR):
		if f.ends_with(".json"):
			var deck := _clean(DB._read(USER_DIR + "/" + f), true)
			if not deck.is_empty():
				deck.id = f.get_basename()
				out.append(deck)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.name.naturalnocasecmp_to(b.name) < 0)
	return out


## Every deck offered: the player's own first (whatever cards they hold), then the
## ready-made ones (see premade()).
static func all() -> Array:
	return mine() + premade()


## The deck with this id, or {} if there is none; also a ready-made deck that is not
## offered while the expansions are switched off.
static func find(id: String) -> Dictionary:
	for d: Dictionary in mine() + _premade:
		if d.id == id:
			return d
	return {}


# ── looking at a deck ────────────────────────────────────────────────────────

static func count(deck: Dictionary) -> int:
	var n := 0
	for k: String in deck.cards:
		n += int(deck.cards[k])
	return n


static func copies(deck: Dictionary, card: String) -> int:
	return int(deck.cards.get(card, 0))


## The foil copies among `card`'s: finish -> how many.
static func foils(deck: Dictionary, card: String) -> Dictionary:
	return deck.get("foils", {}).get(card, {})


## How many copies of one version of `card` the deck holds: `finish` "" is the plain print.
static func held(deck: Dictionary, card: String, finish := "") -> int:
	if finish != "":
		return int(foils(deck, card).get(finish, 0))
	var n := copies(deck, card)
	for f: String in foils(deck, card):
		n -= int(foils(deck, card)[f])
	return maxi(n, 0)


## The versions of `card` the deck holds, as {finish, n}: the plain print first ("").
static func versions(deck: Dictionary, card: String) -> Array:
	var out: Array = []
	if held(deck, card) > 0:
		out.append({"finish": "", "n": held(deck, card)})
	for f: String in Foils.FINISHES:
		if held(deck, card, f) > 0:
			out.append({"finish": f, "n": held(deck, card, f)})
	return out


## Foil counts that no longer fit `card`'s copies come down, the last finish first, and
## empty ones go.
static func _trim(deck: Dictionary, card: String) -> void:
	if not deck.has("foils") or not deck.foils.has(card):
		return
	var f: Dictionary = deck.foils[card]
	var over := -copies(deck, card)
	for k: String in f:
		over += int(f[k])
	var ks: Array = f.keys()
	ks.reverse()
	for k: String in ks:
		var cut := mini(over, int(f[k]))
		if cut > 0:
			f[k] = int(f[k]) - cut
			over -= cut
		if int(f[k]) <= 0:
			f.erase(k)
	if f.is_empty():
		deck.foils.erase(card)


## How many cards with the name of card `card` (an id) the deck holds. A creature's
## levels and Echo printings all bear one name ("Spark Kit • Lv. 12" and "Spark Kit •
## Lv. 16" are both Spark Kit), and it is the name the copy limit counts.
static func named(deck: Dictionary, card: String) -> int:
	var sp := DB.species_of(DB.card(card))
	var n := 0
	for k: String in deck.cards:
		if DB.species_of(DB.card(k)) == sp:
			n += int(deck.cards[k])
	return n


## Where a card sorts in a list: creatures by element with each line kept together and
## in order, then tactics, Gear, Fields and Energy.
static func _key(d: Dictionary) -> String:
	var line := DB.species_of(d)
	var hops := 0
	var at := d
	while at.has("evolves") and hops < 3:
		at = DB.card(at.evolves)
		if at.is_empty():
			break
		line = DB.species_of(at)
		hops += 1
	var sub := "%s|%d" % [line, int(d.get("stage", 0))] if d.type == "unit" else String(d.get("kind", ""))
	# Primes close their element; special Energy follows the basic Lanterns.
	var late := 1 if int(d.get("prize", 1)) > 1 or d.has("provides") else 0
	return "%d|%d|%d|%s|%s|%s" % [TYPE_ORDER.find(d.type), ELEM_ORDER.find(d.elem), late, sub, d.name, d.id]


## The deck's cards in reading order, as {card, n}. `card` is the card's data from DB.
## Ids the catalogue does not know are left out; problems() reports them.
static func rows(deck: Dictionary) -> Array:
	var out: Array = []
	for k: String in deck.cards:
		var d := DB.card(k)
		if not d.is_empty():
			out.append({"card": d, "n": int(deck.cards[k])})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _key(a.card) < _key(b.card))
	return out


## rows() split up for display: [{type, title, n, rows}], empty sections left out.
static func sections(deck: Dictionary) -> Array:
	var out: Array = []
	var all_rows := rows(deck)
	for t: String in TYPE_ORDER:
		var part: Array = all_rows.filter(func(r: Dictionary) -> bool: return r.card.type == t)
		if part.is_empty():
			continue
		var n := 0
		for r: Dictionary in part:
			n += int(r.n)
		out.append({"type": t, "title": I18n.t(TYPE_TITLE[t]), "n": n, "rows": part})
	return out


## Numbers for a deck's summary panel:
##   total      cards in the deck
##   types      type -> cards
##   basics     Basic creatures
##   creatures  element -> creature cards
##   energy     element -> basic Energy cards
##   special    special Energy cards
##   costs      element -> Energy symbols of it across every attack ("any" included),
##              which shows what the deck needs against what `energy` gives it
static func stats(deck: Dictionary) -> Dictionary:
	var s := {"total": 0, "types": {}, "basics": 0, "creatures": {}, "energy": {}, "special": 0, "costs": {}}
	for r: Dictionary in rows(deck):
		var d: Dictionary = r.card
		var n: int = r.n
		s.total += n
		s.types[d.type] = int(s.types.get(d.type, 0)) + n
		match d.type:
			"unit":
				s.creatures[d.elem] = int(s.creatures.get(d.elem, 0)) + n
				if d.stage == 0:
					s.basics += n
				for atk: Dictionary in d.attacks:
					for c: String in atk.cost:
						s.costs[c] = int(s.costs.get(c, 0)) + n
			"energy":
				if d.has("provides"):
					s.special += n
				else:
					s.energy[d.elem] = int(s.energy.get(d.elem, 0)) + n
	return s


## The elements of the deck's creatures, the one with most cards first. Use it for the
## colours of a deck's tile.
static func elems(deck: Dictionary) -> Array:
	var c: Dictionary = stats(deck).creatures
	var out: Array = c.keys()
	out.sort_custom(func(a: String, b: String) -> bool:
		return c[a] > c[b] if c[a] != c[b] else ELEM_ORDER.find(a) < ELEM_ORDER.find(b)
	)
	return out


## The cards that show what a deck is about: its Primes and its highest evolutions.
static func key_cards(deck: Dictionary, n: int) -> Array:
	var units := rows(deck).filter(func(r: Dictionary) -> bool: return r.card.type == "unit")
	units.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		var kx := int(x.card.stage) * 10 + (15 if int(x.card.get("prize", 1)) > 1 else 0) + int(x.n)
		var ky := int(y.card.stage) * 10 + (15 if int(y.card.get("prize", 1)) > 1 else 0) + int(y.n)
		return kx > ky
	)
	return units.slice(0, n).map(func(r: Dictionary) -> String: return r.card.id)


## The card whose picture stands for the deck: its first key card, or any card it has.
static func cover(deck: Dictionary) -> Dictionary:
	var keys := key_cards(deck, 1)
	if not keys.is_empty():
		return DB.card(keys[0])
	var any := rows(deck)
	return any[0].card if not any.is_empty() else {}


## The elements of a deck in words: "Ember and Void".
static func elem_text(deck: Dictionary) -> String:
	var names: Array = elems(deck).map(func(e: String) -> String: return I18n.t(DB.elem_name(e)))
	if names.size() == 2:
		return I18n.t("%s and %s") % names
	return ", ".join(names)


## How many cards of one name a deck may hold (see named()).
static func limit(card: String) -> int:
	return SIZE if DB.matches(DB.card(card), "energy") else COPIES


## Everything that stops the deck from being played, in words for the player. An empty
## list means the deck is legal.
static func problems(deck: Dictionary) -> Array:
	var out: Array = []
	var basics := 0
	var names: Array = deck.cards.keys()
	names.sort()
	var counted := {}
	for k: String in names:
		var d := DB.card(k)
		var n := copies(deck, k)
		if d.is_empty():
			out.append(I18n.t("%s is not a card.") % k)
			continue
		var sp := DB.species_of(d)
		if not counted.has(sp):
			counted[sp] = true
			var all := named(deck, k)
			if all > limit(k):
				if all == n:
					out.append(I18n.t("%d copies of %s; the most allowed is %d.") % [n, d.name, limit(k)])
				else:
					out.append(I18n.t("%d cards named %s; the most allowed is %d, whatever their level.") % [all, sp, limit(k)])
		if d.type == "unit" and d.stage == 0:
			basics += n
		if d.has("evolves") and not _has_under(deck, d):
			out.append(I18n.t("%s ascends from %s, which is not in the deck.") % [d.name, DB.evolves_species(d)])
	var total := count(deck)
	if total != SIZE:
		out.push_front(I18n.t("The deck has %d cards; it needs exactly %d.") % [total, SIZE])
	if basics == 0:
		out.append(I18n.t("The deck has no Base creature to start with."))
	return out


## Whether the deck holds a creature that Ascension card `d` can go onto: any earlier
## stage of its line. An Exalted creature does not need its Ascended one, since Rite of
## Coronation puts it straight onto the Base creature.
static func _has_under(deck: Dictionary, d: Dictionary) -> bool:
	var below: String = d.get("evolves", "")
	for hop in 3:
		if below == "":
			break
		var sp := DB.species_of(DB.card(below))
		for o: String in deck.cards:
			if DB.species_of(DB.card(o)) == sp and copies(deck, o) > 0:
				return true
		below = DB.card(below).get("evolves", "")
	return false


static func legal(deck: Dictionary) -> bool:
	return problems(deck).is_empty()


## The deck as plain text, for the log and for exporting.
static func text(deck: Dictionary) -> String:
	var lines: Array = ["%s  [%s]%s" % [deck.name, deck.id, "  (yours)" if deck.user else ""]]
	if deck.about != "":
		lines.append(deck.about)
	for sec: Dictionary in sections(deck):
		lines.append("  %s (%d)" % [sec.title, sec.n])
		for r: Dictionary in sec.rows:
			lines.append("    %2d  %s" % [r.n, r.card.name])
	for msg: String in problems(deck):
		lines.append("  ! " + msg)
	return "\n".join(lines)


# ── the card pool ────────────────────────────────────────────────────────────

## Every card a deck can be built from, in reading order (only the Core Set's while the
## expansions are switched off). `filter` narrows it down:
##   type   "unit", "tactic", "gear", "field" or "energy"
##   elem   an element, or "neutral"
##   stage  0, 1 or 2 (creatures only)
##   text   words that must all appear in the card's name, rules text or attacks
static func pool(filter := {}) -> Array:
	var words: PackedStringArray = String(filter.get("text", "")).to_lower().split(" ", false)
	var core := not expansions_on()
	var out: Array = DB.CARDS.filter(func(d: Dictionary) -> bool:
		if core and String(d.get("expansion", "core")) != "core":
			return false
		if filter.has("type") and d.type != filter.type:
			return false
		if filter.has("elem") and d.elem != filter.elem:
			return false
		if filter.has("stage") and (d.type != "unit" or d.stage != int(filter.stage)):
			return false
		if not words.is_empty():
			var hay := _search_text(d)
			for w: String in words:
				if not hay.contains(w):
					return false
		return true
	)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _key(a) < _key(b))
	return out


## The words a card is found by: its names and its text, in English and in the language in
## use (so a search works in either).
static func _search_text(d: Dictionary) -> String:
	var texts: Array = [d.get("text", "")]
	var parts: Array = [d.name, DB.evolves_species(d), d.id]
	for atk: Dictionary in d.get("attacks", []):
		parts.append(atk.name)
		texts.append(atk.get("text", ""))
	if d.has("ability"):
		parts.append(d.ability.name)
		texts.append(d.ability.get("text", ""))
	for t: String in texts:
		parts.append(t)
		if I18n.card(t) != t:
			parts.append(I18n.card(t))
	return " ".join(parts).to_lower()


# ── changing a deck ──────────────────────────────────────────────────────────
# These work on the Dictionary in memory. Nothing reaches the disk until save().

## A new, empty deck of the player's.
static func blank(name := "") -> Dictionary:
	return {"id": "", "name": name if name != "" else I18n.t("New Deck"), "about": "", "cards": {}, "foils": {}, "user": true}


## The player's own copy of any deck, ready to be edited and saved under a new id.
static func copy_of(deck: Dictionary, name := "") -> Dictionary:
	return {"id": "", "name": name if name != "" else I18n.t("%s (copy)") % deck.name, "about": deck.about, "cards": deck.cards.duplicate(), "foils": deck.get("foils", {}).duplicate(true), "user": true}


static func rename(deck: Dictionary, name: String, about := "") -> void:
	deck.name = name.strip_edges()
	deck.about = about.strip_edges()


## Why one more copy of `card` cannot go in, or "" if it can. `finish` is the version
## ("" the plain print); every version counts towards the same limit.
static func why_not(deck: Dictionary, card: String, finish := "") -> String:
	if not deck.user:
		return I18n.t("Ready-made decks cannot be changed. Make a copy first.")
	var d := DB.card(card)
	if d.is_empty():
		return I18n.t("%s is not a card.") % card
	if finish != "" and not Foils.has(card, finish):
		return I18n.t("%s does not come in %s.") % [d.name, Foils.title(finish)]
	if count(deck) >= SIZE:
		return I18n.t("The deck is full.")
	if named(deck, card) >= limit(card):
		if named(deck, card) == copies(deck, card):
			return I18n.t("A deck can hold only %d copies of %s.") % [limit(card), d.name]
		return I18n.t("A deck can hold only %d cards named %s, whatever their level.") % [limit(card), DB.species_of(d)]
	return ""


static func can_add(deck: Dictionary, card: String, finish := "") -> bool:
	return why_not(deck, card, finish) == ""


## Put one more copy of `card` in, in `finish` ("" the plain print). Returns whether it
## went in.
static func add(deck: Dictionary, card: String, finish := "") -> bool:
	if not can_add(deck, card, finish):
		return false
	deck.cards[card] = copies(deck, card) + 1
	if finish != "":
		if not deck.has("foils"):
			deck.foils = {}
		if not deck.foils.has(card):
			deck.foils[card] = {}
		deck.foils[card][finish] = held(deck, card, finish) + 1
	return true


## Take one copy of `card` out, in `finish` ("" the plain print). Returns whether there
## was one. Any card the deck holds comes out, one at a time, even one it should not hold:
## a name the catalogue no longer has, or more copies than the limit (a deck file written
## by hand, or by an older game).
static func remove(deck: Dictionary, card: String, finish := "") -> bool:
	if not deck.user or held(deck, card, finish) == 0:
		return false
	var n := copies(deck, card) - 1
	if n == 0:
		deck.cards.erase(card)
	else:
		deck.cards[card] = n
	if finish != "":
		deck.foils[card][finish] = held(deck, card, finish) - 1
	_trim(deck, card)
	return true


## Take every copy of `card` out. Returns whether there was one.
static func drop(deck: Dictionary, card: String) -> bool:
	if not deck.user or copies(deck, card) == 0:
		return false
	deck.cards.erase(card)
	_trim(deck, card)
	return true


## Set how many copies of `card` the deck holds, within the limit for its name (other
## levels of it already in the deck leave less room). Unlike add(),
## this does not stop at a full deck: problems() will say so.
static func set_count(deck: Dictionary, card: String, n: int) -> void:
	if not deck.user or DB.card(card).is_empty():
		return
	n = clampi(n, 0, maxi(limit(card) - (named(deck, card) - copies(deck, card)), 0))
	if n == 0:
		deck.cards.erase(card)
	else:
		deck.cards[card] = n
	# Where fewer copies are left than it had foils, the foils are the ones that go.
	_trim(deck, card)


## Write one of the player's decks to disk. A deck that has never been saved is given
## an id made from its name. A deck may be saved while it is still unfinished; only
## legal ones can be played. Returns "" or what went wrong.
static func save(deck: Dictionary) -> String:
	if not deck.user:
		return I18n.t("Ready-made decks cannot be changed. Make a copy first.")
	if String(deck.name).strip_edges() == "":
		return I18n.t("The deck needs a name.")
	if deck.id == "":
		deck.id = _free_id(deck.name)
	DirAccess.make_dir_recursive_absolute(USER_DIR)
	var f := FileAccess.open(_path(deck.id), FileAccess.WRITE)
	if f == null:
		return I18n.t("Could not write the deck (error %d).") % FileAccess.get_open_error()
	var out := {"id": deck.id, "name": deck.name, "about": deck.about, "cards": deck.cards}
	if not deck.get("foils", {}).is_empty():
		out.foils = deck.foils
	f.store_string(JSON.stringify(out, "  ") + "\n")
	return ""


## Remove one of the player's decks from disk.
static func delete(deck: Dictionary) -> bool:
	if not deck.user or deck.id == "" or not FileAccess.file_exists(_path(deck.id)):
		return false
	return DirAccess.remove_absolute(_path(deck.id)) == OK


static func _path(id: String) -> String:
	return "%s/%s.json" % [USER_DIR, id]


## An id nobody uses yet: the name in lower case with dashes, numbered if taken.
static func _free_id(name: String) -> String:
	var base := ""
	for ch: String in name.to_lower():
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			base += ch
		elif not base.ends_with("-") and base != "":
			base += "-"
	base = base.trim_suffix("-")
	if base == "":
		base = "deck"
	var id := base
	var i := 2
	while not find(id).is_empty():
		id = "%s-%d" % [base, i]
		i += 1
	return id


# ── playing a deck ───────────────────────────────────────────────────────────

## The deck as shuffled card data for a game (last element = top card); a foil copy's
## data names its finish (Foils.tagged), and plays as the card. Nothing is
## arranged: an opening hand without a Basic creature is a mulligan (Game.mulligans).
## `rng` shuffles it instead of the global dice: an online game gives both players'
## games the same one.
static func build(deck: Dictionary, rng: RandomNumberGenerator = null) -> Array:
	var out: Array = []
	for r: Dictionary in rows(deck):
		var looks: Array = []
		for v: Dictionary in versions(deck, r.card.id):
			for i: int in v.n:
				looks.append(v.finish)
		for i: int in r.n:
			out.append(Foils.tagged(r.card, looks[i] if i < looks.size() else ""))
	if rng == null:
		out.shuffle()
	else:
		for i in range(out.size() - 1, 0, -1):
			var k := rng.randi_range(0, i)
			var held: Dictionary = out[i]
			out[i] = out[k]
			out[k] = held
	return out
