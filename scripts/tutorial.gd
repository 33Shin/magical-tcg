class_name Tutorial
extends RefCounted
## The tutorial: one scripted duel in which High Archivist Oriel, the old barn owl who
## keeps the Waymeet Archive, teaches the main rules as they come up. Both decks are
## stacked, so every card arrives when its lesson needs it; the opponent's turns are
## played from a script; and on the player's turns only the move being taught can be
## made (the rules ask may_play(), may_target(), may_attack(), may_retreat() and
## may_end()). Special Conditions are left out on purpose.
##
## The duel is played to 4 Sigils, one lesson each:
##   1. Bind Crystals for Aether, choose the attack that wins, break a Sigil.
##   2. Hurt and about to fall: Ascend for more HP, live through the blow, then strike
##      back with the stronger attack.
##   3. Withdraw a creature that would fall, and send in one the foe is Weak to.
##   4. The foe Ascends into something too big to beat: a Tactic pulls its small
##      Reserve creature out instead, for the last Sigil.
##
## How the numbers work out (the player goes first; HP after each blow):
##   P1  Ember on Kiln Newt. No attack on the first turn.
##   O1  Tallow Mouse: Runefang 20 -> Newt 30/50.
##   P2  Ember on Newt. Cast a Coal 30 (burns an Ember) -> Mouse (30) out.   Sigil 1
##   O2  Pebble Mole: Understone Passage 10 -> Newt 20/50. Siltbrand (30) is coming.
##   P3  Ascend into Cindercrest Drake (80, 30 damage kept). Grove on it: 2 Aether.
##   O3  Siltbrand 30 -> Drake 20/80: the Newt would have fallen.
##   P4  Grove: 3 Aether. Crescent Cut 30 -> Mole (30) out.                  Sigil 2
##   O4  Candlehoof Foal (40) gets an Ember: Cinderlash (30) is coming.
##   P5  The Drake's 30 cannot finish the Foal (its Furnace Torrent needs two Ember,
##       and it has one). Compass Shard to the Reserve, Withdraw the Drake, Tide on
##       the Shard: Ribbon Snap 20, doubled by Weakness -> Foal out.             Sigil 3
##   O5  Coalback Pup Ascends into Slagmaw Hound (100).
##   P6  Summon the West Wind pulls the second Foal out; Ribbon Snap 40.     Sigil 4

## Sigils each side lays out (a full duel has Game.PRIZES).
const PRIZES := 4
## The battleground the lesson is played on.
const GROUND := "hall"
## Whose picture the teacher's window shows.
const PROFESSOR := "High Archivist Oriel"

const HOUND := "Slagmaw Hound • Lv. 45"

## The player's cards in the order they come: the opening hand, the 4 Sigils, then one
## draw a turn (turns 1 to 6), then spares so the deck never runs dry.
const PLAYER_CARDS := [
	"Kiln Newt", "Ember Crystal", "Ember Crystal", "Grove Crystal", "Grove Crystal", "Compass Shard", "Tide Crystal",
	"Grove Crystal", "Tide Crystal", "Grove Crystal", "Tide Crystal",
	"Grove Crystal", "Tide Crystal", "Cindercrest Drake", "Grove Crystal", "Tide Crystal", "Summon the West Wind",
	"Grove Crystal", "Grove Crystal", "Tide Crystal", "Tide Crystal", "Grove Crystal", "Grove Crystal",
]
## The opponent's, the same way (turns 1 to 5).
const FOE_CARDS := [
	"Tallow Mouse", "Pebble Mole", "Coalback Pup", "Candlehoof Foal", "Candlehoof Foal", "Ember Crystal", "Stone Crystal",
	"Ember Crystal", "Ember Crystal", "Ember Crystal", "Ember Crystal",
	"Stone Crystal", "Ember Crystal", HOUND, "Ember Crystal", "Ember Crystal",
	"Ember Crystal", "Ember Crystal", "Stone Crystal", "Stone Crystal", "Ember Crystal", "Ember Crystal",
]

var g: Game
## The player's moves are made by the script too (`--tutorial-demo`), to check the
## lesson plays through.
var demo := false

# What the player may do right now.
var _play := ""
var _onto := ""
var _attack := -1
var _retreat := false
var _end := false

## Lessons running on the player's turn (see player_turn() and settle()).
var _running := 0
signal _settled
signal _next

var _layer: CanvasLayer
var _box: PanelContainer
var _text: Label
var _btn: Button


func _init(game: Game, demo_mode := false) -> void:
	g = game
	demo = demo_mode


## Player `p`'s deck, as {name, cards}, top card last.
func deck(p: int) -> Dictionary:
	var out: Array = []
	for n: String in (PLAYER_CARDS if p == 0 else FOE_CARDS):
		var d := DB.by_name(n)
		if d.is_empty():
			push_error("Tutorial: no card called %s" % n)
			continue
		out.append(d)
	out.reverse()
	return {"name": I18n.t("Tutorial"), "cards": out}


# ───────────────────────────────────────────── what the player may do ──

func may_play(c: Card) -> bool:
	return c.data.name == _play


## Whether hand card `c` may go onto creature `t`.
func may_target(c: Card, t: Card) -> bool:
	return c.data.name == _play and (_onto == "" or t.data.name == _onto)


func may_attack(i: int) -> bool:
	return i == _attack


func may_retreat() -> bool:
	return _retreat


func may_end() -> bool:
	return _end


func _allow(play := "", onto := "", attack := -1, retreat := false, end := false) -> void:
	_play = play
	_onto = onto
	_attack = attack
	_retreat = retreat
	_end = end
	g.refresh()


## The opponent's creature to step up when theirs falls: the next one the lesson needs.
func promote_pick(p: int) -> Card:
	var want := "Coalback Pup"
	match g.P[0].prizes.size():
		3:
			want = "Pebble Mole"
		2:
			want = "Candlehoof Foal"
	for c: Card in g.P[p].bench:
		if c.data.name == want:
			return c
	return g.P[p].bench[0]


# ──────────────────────────────────────────────────────── the lessons ──

## Before the cards are dealt.
func intro() -> void:
	await _say(I18n.t("Welcome to the Waymeet Archive! I am Oriel, keeper of its books, and today I will teach you to duel."))
	await _say(I18n.t("Each duelist guards a row of Sigils. Whenever you defeat one of your opponent's creatures, you break one of your Sigils and take the card it guards. Break your last Sigil and you win. A full duel has 6; today we play with 4."))


## The player's part of a turn (0: the set-up), played alongside it. The turn waits
## for it with settle() before it moves on.
func player_turn(n: int) -> void:
	_running += 1
	match n:
		0:
			await _setup()
		1:
			await _turn1()
		2:
			await _turn2()
		3:
			await _turn3()
		4:
			await _turn4()
		5:
			await _turn5()
		6:
			await _turn6()
		_:
			_allow("", "", -1, false, true)
	_running -= 1
	_settled.emit()


## Wait until the lesson of this turn has said all it has to say.
func settle() -> void:
	while _running > 0:
		await _settled
	_allow()
	_hide()


func _setup() -> void:
	await _say(I18n.t("First, set out your creatures. The one in front is your Vanguard: it attacks, and it takes the blows. Others wait behind it, in your Reserve."))
	await _ask_play(I18n.t("Drag Kiln Newt from your hand onto the table to make it your Vanguard."), "Kiln Newt", "",
		func() -> bool: return g.P[0].active != null)
	await _ask_end(I18n.t("Well placed. Press Begin to start the duel."))


func _turn1() -> void:
	await _say(I18n.t("Creatures fight with Aether, and Aether comes from Crystals. Once each turn you may bind one Crystal from your hand to one of your creatures."))
	await _ask_play(I18n.t("Drag an Ember Crystal onto Kiln Newt."), "Ember Crystal", "Kiln Newt", _bound)
	await _ask_end(I18n.t("Whoever goes first may not attack on the very first turn, so that is all for now. Press End Turn."))


func _turn2() -> void:
	await _say(I18n.t("The Mouse bit your Newt for 20. Damage stays on a creature, and at 0 HP it is defeated. Kiln Newt has 30 HP left."))
	await _ask_play(I18n.t("Bind your second Ember Crystal to Kiln Newt."), "Ember Crystal", "Kiln Newt", _bound)
	await _ask_attack(I18n.t("Now attack! Click Kiln Newt to see its attacks. Copperclaw does 10 damage. Cast a Coal does 30, but burns one of the Newt's Ember Crystals. The Mouse has 30 HP: choose Cast a Coal."), 1)
	await _say(I18n.t("One Sigil broken! Pick the attack that wins the fight, even when it costs you a Crystal."))


func _turn3() -> void:
	await _say(I18n.t("You drew Cindercrest Drake, the Ascended form of Kiln Newt. Ascending lays it over the Newt: the damage stays, but the Drake has 80 HP and stronger attacks."))
	await _ask_play(I18n.t("Drag Cindercrest Drake onto Kiln Newt to Ascend it."), "Cindercrest Drake", "Kiln Newt",
		func() -> bool: return g.P[0].active != null and g.P[0].active.data.name == "Cindercrest Drake")
	await _ask_play(I18n.t("Bind a Grove Crystal to the Drake. Crescent Cut needs 3 Aether of any kind, so it cannot strike yet, but it can take a blow now."), "Grove Crystal", "Cindercrest Drake", _bound)
	await _ask_end(I18n.t("Press End Turn and let the Mole do its worst."))


func _turn4() -> void:
	await _ask_play(I18n.t("Bind another Grove Crystal to the Drake: that makes 3 Aether."), "Grove Crystal", "Cindercrest Drake", _bound)
	await _ask_attack(I18n.t("Strike with Crescent Cut: 30 damage, exactly the Mole's HP."), 0)
	await _say(I18n.t("Two Sigils broken! Ascending kept your creature alive and gave it the strength to win the trade."))


func _turn5() -> void:
	await _say(I18n.t("Crescent Cut does 30, but the Foal has 40 HP. Trade blows and your Drake falls first. A wise duelist does not fight a losing fight."))
	await _say(I18n.t("Look at the bottom of the Foal's card: it is Weak to Tide. Attacks from a Tide creature do double damage to it."))
	await _ask_play(I18n.t("Drag Compass Shard, a Tide creature, onto the table. It joins your Reserve."), "Compass Shard", "",
		func() -> bool: return g.P[0].bench.any(func(u: Card) -> bool: return u.data.name == "Compass Shard"))
	_allow("", "", -1, true)
	_say(I18n.t("Now Withdraw the Drake to safety: click it and choose Withdraw. It costs 1 Crystal (pick any one if asked), and the Shard takes its place."), false)
	if demo:
		await _demo_retreat()
	await _until(func() -> bool: return g.P[0].active != null and g.P[0].active.data.name == "Compass Shard")
	await _ask_play(I18n.t("Bind the Tide Crystal to Compass Shard."), "Tide Crystal", "Compass Shard", _bound)
	await _ask_attack(I18n.t("Attack with Ribbon Snap: 20 damage, doubled by Weakness to 40."), 0)
	await _say(I18n.t("Three Sigils broken, and your Drake rests safe in the Reserve."))


func _turn6() -> void:
	await _say(I18n.t("You need not beat the Hound to win. Defeating any creature breaks a Sigil, and a small Candlehoof Foal still waits in their Reserve."))
	await _say(I18n.t("You drew Summon the West Wind, a Tactic. A Tactic is played from your hand for what it says, then discarded. This one swaps the opponent's Vanguard with a creature from their Reserve."))
	await _ask_play(I18n.t("Drag Summon the West Wind onto the table, then choose their Candlehoof Foal."), "Summon the West Wind", "Candlehoof Foal",
		func() -> bool: return g.P[1].active != null and g.P[1].active.data.name == "Candlehoof Foal")
	await _ask_attack(I18n.t("Finish it with Ribbon Snap!"), 0)


## The opponent's set-up.
func opp_setup() -> void:
	for n: String in ["Tallow Mouse", "Pebble Mole", "Coalback Pup"]:
		await g.moves.play_card(1, _hand(1, n))
		await g.wait(0.15)


## The opponent's turn `n`.
func opp_turn(n: int) -> void:
	await g.wait(0.5)
	match n:
		1:
			await _foe_play("Candlehoof Foal")
			await _foe_play("Ember Crystal", "Tallow Mouse")
			await _foe_attack(0)
		2:
			await _foe_play("Candlehoof Foal")
			await _foe_play("Stone Crystal", "Pebble Mole")
			await _foe_attack(0)
			await _say(I18n.t("The Mole hit for 10: Kiln Newt has 20 HP left. Next turn, with a second Stone Crystal, the Mole can use Siltbrand for 30. The Newt will not survive that."))
		3:
			await _foe_play("Stone Crystal", "Pebble Mole")
			await _foe_attack(1)
			await _say(I18n.t("Siltbrand hit for 30. That would have finished the Newt, but the Drake still stands, with 20 HP."))
		4:
			await _foe_play("Ember Crystal", "Candlehoof Foal")
			await _say(I18n.t("Candlehoof Foal steps up. With one more Ember Crystal it can use Cinderlash for 30 next turn: more than your Drake's 20 HP."))
		5:
			await _foe_play(HOUND, "Coalback Pup")
			await _foe_play("Ember Crystal", HOUND)
			await _say(I18n.t("The opponent Ascended Coalback Pup into Slagmaw Hound: 100 HP. Your Shard's 20 damage would barely scratch it, and the Hound will soon strike for 50."))


## At the end of the duel, before going back to the menu.
func finish(winner: int) -> void:
	if winner == 0:
		await _say(I18n.t("Splendid! You bound Crystals, chose your attacks, Ascended, Withdrew, struck a Weakness and played a Tactic. That is the heart of every duel. The Archive's decks await you!"), true, I18n.t("Back to the menu"))
	else:
		await _say(I18n.t("No matter: every scholar stumbles. Come back and try again whenever you like."), true, I18n.t("Back to the menu"))
	print("TUTORIAL OVER: winner P%d" % winner)


# ──────────────────────────────────────────────────────────── helpers ──

func _bound() -> bool:
	return g.P[0].energy_played


## Ask for hand card `card` to be played (onto `onto`), and wait until `done` holds.
func _ask_play(text: String, card: String, onto: String, done: Callable) -> void:
	_allow(card, onto)
	_say(text, false)
	if demo:
		await g.wait(0.5)
		await g.moves.play_card(0, _hand(0, card), _creature(onto) if onto != "" else null)
	await _until(done)
	_allow()


## Ask for attack `i` and wait until its Sigil has been broken.
func _ask_attack(text: String, i: int) -> void:
	var before: int = g.P[0].prizes.size()
	_allow("", "", i)
	_say(text, false)
	if demo:
		_demo_attack(i)
	await _until(func() -> bool: return g.phase == "prize" or g.P[0].prizes.size() < before)
	if g.phase == "prize":
		_say(I18n.t("Defeated! Now break one of your Sigils: click it, then Confirm. The card it guards joins your hand."), false)
	await _until(func() -> bool: return g.P[0].prizes.size() < before)
	_allow()


## Let the turn (or the set-up) be ended.
func _ask_end(text: String) -> void:
	_allow("", "", -1, false, true)
	_say(text, false)
	if demo:
		await g.wait(0.5)
		g.turn_done.emit()


func _until(cond: Callable) -> void:
	while not g.over and not cond.call():
		await g.refreshed


func _demo_attack(i: int) -> void:
	await g.wait(0.5)
	# The AI's way through the attack: no Sigil window, a Sigil taken at random.
	g.auto = true
	g.busy += 1
	await g.combat.attack(0, i)
	g.busy -= 1
	g.auto = false
	g.turn_done.emit()


func _demo_retreat() -> void:
	await g.wait(0.5)
	g.auto = true
	await g.combat.retreat(0, g.P[0].bench[0])
	g.auto = false


func _foe_play(card: String, onto := "") -> void:
	var c := _hand(1, card)
	if c == null:
		return
	var t: Card = null
	if onto != "":
		for u: Card in g.rules.creatures(1):
			if u.data.name == onto:
				t = u
				break
	await g.moves.play_card(1, c, t)
	await g.wait(0.35)


func _foe_attack(i: int) -> void:
	if g.over or not g.rules.can_use_attack(1, i):
		return
	await g.combat.attack(1, i)


func _hand(p: int, card: String) -> Card:
	for c: Card in g.P[p].hand:
		if c.data.name == card:
			return c
	push_error("Tutorial: P%d has no %s in hand" % [p, card])
	return null


## The player's creature called `n`, or the opponent's (for a Tactic aimed at them).
func _creature(n: String) -> Card:
	for u: Card in g.rules.creatures(0) + g.rules.creatures(1):
		if u.data.name == n:
			return u
	return null


# ──────────────────────────────────────────────────── Oriel's window ──

## Oriel says `text`. With `next` it waits for the player to press the button (`button`
## names it); without, the words stay up while the player does what they ask.
func _say(text: String, next := true, button := "") -> void:
	_build()
	_text.text = text
	Sfx.play("tutorial_line")
	_btn.visible = next
	if next:
		_btn.text = button if button != "" else I18n.t("Next")
	# A wrapped Label only knows its height once it has been laid out at its width:
	# shrink the window to fit after that.
	_box.reset_size()
	_box.reset_size.call_deferred()
	_place_box.call_deferred()
	if not _box.visible:
		_box.visible = true
		UiKit.appear(_box, 0.0, 0.2)
	if not next:
		return
	if demo:
		await g.wait(0.3)
	else:
		await _next
	_btn.visible = false


## Put the window where it hides the fewest creatures in play: up beside the opponent's
## corner panel unless that covers them (the one to attack, say), else up on the right,
## or halfway down on either side.
func _place_box() -> void:
	if _box == null or not is_instance_valid(_box):
		return
	var vis := g.get_viewport().get_visible_rect().size
	var sz := _box.size
	var right := vis.x - sz.x - 190.0
	var mid := vis.y * 0.5 - sz.y * 0.5
	var spots := [Vector2(Hud.HINT_X, 52), Vector2(right, 72), Vector2(Hud.HINT_X, mid), Vector2(right, mid)]
	var cards: Array = []
	for p: int in g.seats():
		for c: Card in g.rules.creatures(p):
			cards.append(g.controls._screen_rect(c))
	var best: Vector2 = spots[0]
	var least := INF
	for at: Vector2 in spots:
		var box := Rect2(at, sz).grow(6.0)
		var hid := 0.0
		for r: Rect2 in cards:
			hid += box.intersection(r).get_area()
		if hid < least - 1.0:
			least = hid
			best = at
	_box.position = best


func _hide() -> void:
	if _box != null:
		_box.visible = false


func _build() -> void:
	if _layer != null:
		return
	# Over the HUD (layer 1), under its menu window.
	_layer = CanvasLayer.new()
	_layer.layer = 10
	g.add_child(_layer)
	_box = PanelContainer.new()
	_box.add_theme_stylebox_override("panel", UiKit.panel_style(16))
	_box.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	# Beside the opponent's corner panel.
	_box.position = Vector2(Hud.HINT_X, 52)
	# Narrow enough to sit beside the Vanguards in the middle, not over them.
	_box.custom_minimum_size = Vector2(540, 0)
	_box.visible = false
	_layer.add_child(_box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	_box.add_child(row)
	var face := TextureRect.new()
	face.texture = UiKit.art(DB.by_name(PROFESSOR))
	face.custom_minimum_size = Vector2(112, 112)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(face)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 8)
	row.add_child(col)
	UiKit.label(col, I18n.t("Oriel, the Archivist"), 22, UiKit.GOLD)
	_text = UiKit.label(col, "", 19, UiKit.INK, false)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = 380
	_btn = UiKit.button(I18n.t("Next"), 18, true)
	_btn.custom_minimum_size = Vector2(140, 42)
	_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	_btn.set_meta("cue", "tutorial_next")
	_btn.pressed.connect(func() -> void: _next.emit())
	col.add_child(_btn)
