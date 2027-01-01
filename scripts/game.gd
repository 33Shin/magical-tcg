class_name Game
extends Node3D
## Aetherfall sandbox: a 3D card table for a creature-battling card game.
## Player 0 is the human at the bottom of the screen, player 1 is a simple AI, or
## another person playing over the network (see net.gd).
##
## This file keeps the shared state, the start-up and the order of a turn. The rest is
## in parts under scripts/game/, each reached through a field here (`g.rules` and so on
## from a card effect):
##   rules     questions about the state: costs, what may be played where, passives
##   moves     cards changing zone: drawing, playing, evolving, searching, discarding
##   status    damage, healing, Special Conditions and marks
##   combat    attacks, abilities, withdrawing, Knock Outs, Prize cards
##   choices   picking cards, creatures and options; coin flips; showing cards
##   ai        the computer player
##   controls  the mouse, the action window, what is drawn each frame
##   table     the 3D table, the card faces, the piles and card layout
##   journal   the game log and the replay file
##   netplay   online play
##   tester    --test, the scripted mouse run
##
## Rules in brief: each side fights with one Active creature and keeps up to five on
## the Bench. Once per turn you may attach one Energy, play one Divine Tactic and retreat
## once (paying the Active's retreat cost in Energy). Attacks need the right Energy
## attached and end the turn; they may flip coins and leave Special Conditions
## (Poisoned, Burned, Asleep, Paralyzed, Confused) that act between turns. Weakness
## doubles damage, Resistance takes 20 off. Creatures evolve up their line (not on the
## turn they came into play) and may have abilities. Gear attaches to a creature; a
## Field stays in play for both sides. Knocking out a creature lets you take a Prize
## card; take all six, or leave the opponent with no creatures or no
## card to draw, and you win.
##
## Command line (after `--`):  --auto            both sides are played by the AI
##                             --test            scripted mouse input plays your seat
##                             --shots=<dir>     save periodic screenshots, then quit
##                             --shot-full       keep shots at the window size (not 630 tall)
##                             --big-preview     the hover preview and the card on the stack as
##                                               large as on a phone (Hud.preview_large)
##                             --view-shape=W:H  take the shots on a screen of that shape (21:9,
##                                               4:3), the view grown to fill it, 1080 tall
##                             --snap=<s>        with --shots: save what is on screen (a menu too)
##                                               as snap.png after s seconds, then quit
##                             --ui=attack|cards|sigils with --shots: at --shot-start open your Active's
##                                               attack window, a card choice from your hand, or the
##                                               Sigil window (two Sigils gone, one chosen;
##                                               --ui=look: the opponent's, one turned over),
##                                               --ui=wound: Pass the Wound by hand, frames as a
##                                               counter is lifted, carried and dropped
##                                               (--ui=wound110,100: with that much damage);
##                                               --ui=log: the game log open (loghover: the mouse
##                                               on one of its cards, shown large on the right),
##                                               --ui=coins8: the coin toss window with that
##                                               many coins (coins9t: each with a tag),
##                                               --ui=pick3: a choice of three of eight cards, three
##                                               picked, their numbers showing (pick3opt: one
##                                               needed, so the other two picks are optional),
##                                               --ui=find1: a deck search with one card to take
##                                               (find1twice: taken by a sloppy double click),
##                                               --ui=top7: Grand Lantern of Calling's window of the
##                                               top 7 cards (top7none: none of them fits;
##                                               top7take: one is taken, frames as the rest drop back),
##                                               --ui=ko: a knockout, frames until the Sigil window,
##                                               which opens once the card is on the Ashes,
##                                               --ui=conds: the frame explaining Special Conditions
##                                               beside the preview, on either side,
##                                               --ui=masq: Masquerade of Fates shows the opponent's
##                                               hand first (masq0: a hand with no creature),
##                                               --ui=piles: the mouse over each deck and Ashes
##                                               pile in turn, a frame of each),
##                                               --ui=aim: a target picked with a finger (the
##                                               arrow while it is down, picked where it lifts)
##                                               and with a mouse, each step checked,
##                                               --ui=crowd: Reserve creatures crowded with
##                                               Crystals and bound Tactics, an Ascension over
##                                               the hand, a two-card choice (frames of each),
##                                               --ui=exalt: the opponent ascends into an Exalted
##                                               creature (frames as the card slams down),
##                                               save it full size as ui_<name>.png and quit
##                             --faces=<dir>     save every card face as a PNG
##                             --card-check=<f>  play every card whose id starts with f (or the
##                                               ids listed, comma between) on a staged board,
##                                               as a person and as the AI; --card-out=<file>
##                                               names the report (see card_check.gd)
##                             --log             print game events to the console
##                             --host[=port]     host an online game straight away, with
##                                               the deck named by --deck
##                             --join=<address>  join the online game hosted at that address
##                             --net-bot         the AI plays your seat in an online game
##                             --avatar=<id>     play as this avatar for this run (two copies on
##                                               one computer otherwise wear the same one)
##                             --fx              keep showing the targeting arrow and the
##                                               draw effect, to look at them
##                             --status=<list>   draw every Active creature with these
##                                               looks, to see them. Special Conditions:
##                                               poison,burn,asleep,paralyzed,confused;
##                                               shield and marks: shield,veil,armour,
##                                               power,weaken,blind,disarm,seal,spent,
##                                               root,bond,attune
##                             --ui-audit=<file> report interface text that does not fit its box,
##                                               frame or the window (see ui_audit.gd);
##                                               --ui-audit-tag=<name> names the run
##                             --bg              keep the window from taking the focus (test,
##                                               shot and bot runs do this without it)
##                             --lang=<code>     show the interface in this language for this run
##                                               (en, ja, fr, de, it, es), not saved
##                             --ground=<id>     the battleground: an id from data/grounds, e.g. hall, forge05 (default: random)
##                             --lab             add the mechanics-lab test cards (data/lab);
##                                               their decks are --deck=lab-a .. lab-h
##                             --player-time=<s> seconds each player has for the game (1800 unless
##                                               given; 0: no limit)
##                             --seed=<n>        roll everything from this seed, so an
##                                               --auto game plays the same way each time;
##                                               the run quits when the game ends

signal turn_done
## Sent at the end of every refresh(): the tutorial watches the table by it.
signal refreshed
signal target_chosen(t: Variant)
## The human picked card number `i` in a selectable card window.
signal choice_made(i: int)
## The pictures of the coin's two sides: [heads, tails]. Loaded at the first flip.
var coin_tex: Array = []
## The human settled a card picking window: the indices of the cards, in the order picked.
signal cards_chosen(picks: Array)
## The human pressed Confirm on their choice of Prize cards.
signal prize_confirmed
## The human ended a turn of moving damage counters (GameChoices.drag_counters).
signal wound_done
const BENCH_Z := [3.5, -3.5]
const BENCH_MAX := 5
## The middle of each side's first row of Sigils, the one nearest the centre line (the
## far one a touch further out in table units, since it looks smaller from the camera).
const PRIZE_Z := [1.15, -1.2]
## The x of the Ash piles and the decks.
const PILE_X := -5.675
## From the Ash pile's centre to the deck's: a pile's depth and the gap between them.
const GRAVE_GAP := 1.51
const PRIZES := 6
const PRIZE_S := 0.5
const PILE_S := 0.72
const HAND_S := 0.52
const CARD_STEP := 0.012

const COL_PLAY := Color(0.12, 0.5, 1.0)
## A dragged card held over the table, where letting go plays it.
const COL_DROP := Color(1.0, 0.5, 0.08)
const COL_READY := Color(1.0, 0.65, 0.2)
const COL_ATTACK := Color(1.0, 0.3, 0.15)
const COL_TARGET := Color(1.0, 0.9, 0.3)
const COL_PICK := Color(0.35, 0.6, 1.0)
## The colour of the turn effects on the table. It is the
## battleground's own accent colour (`mid_color`); this is the stone hall's.
const COL_TURN := Color(1.0, 0.84, 0.55)
var turn_col := COL_TURN
## The player whose half the turn effects belong on now, or -1 outside the turns.
var _turn_lit := -1


var cam: Camera3D
var cam_xf: Transform3D
var cam_q: Quaternion
var fx: Fx
var hud: Hud
var faces := {}
## Faces redrawn for creatures an effect has changed, by what they now show.
var alt_faces := {}
var back_tex: Texture2D
## The back the opponent chose, in an online game (null: their cards wear `back_tex`).
var opp_back_tex: Texture2D

## Per player: deck (card data, top last), hand, active, bench, prizes, grave (Cards),
## plus the once-per-turn flags.
var P: Array = []
var phase := "anim"
var busy := 0
var turn_p := 0
var first_p := 0
## Seconds each player has for the whole game: 30 minutes. A player's time runs during
## their own turns, from the draw, in real seconds whatever the game's speed; the player
## whose time is gone loses. 0: no limit. The tutorial keeps no time. `--player-time=`
## sets another.
const PLAYER_TIME := 1800.0
var player_time := PLAYER_TIME
## Seconds each player has left, and whether the turn player's are running.
var time_left: Array[float] = [PLAYER_TIME, PLAYER_TIME]
var clock_on := false
## The opponent's avatar and name, as an online game sent them.
var foe_avatar := ""
var foe_name := ""
## Every line note() was given: {turn, player, text, cards}. See "the game log" below.
var game_log: Array = []
var replay_decks: Array = []
var replay_seed := 0
var replay_stamp := ""
var replay_result := {}
var setup := false
var over := false
## The player left the battle from the menu (leave_battle).
var _leaving := false
var auto := false
## Quit when the game ends instead of starting another (a `--seed` run).
var one_game := false
## An online game: player 1 is another person, whose game is linked to this one
## through `net`. Both games play the same decisions out from the same seed.
var net: Net
var online := false
## Which seat this game's player 0 holds: 0 for the host, 1 for the one who joined.
## Wherever the order of the two players could matter, both games go by seat.
var seat := 0
## The player the next choice window is for; human() sets it.
var asking := 0
## The AI plays this game's own seat in an online game (`--net-bot`, for testing).
var bot := false
## Everything random in the rules is rolled here, so two online games roll alike.
## (What is random only to the eye, like a card's wobble, uses the global functions.)
var rng := RandomNumberGenerator.new()
var net_cards := {}
## The tutorial being played (see tutorial.gd), or null.
var tutorial: Tutorial = null
## `--tutorial-demo`: the tutorial plays the player's moves too.
var tutorial_demo := false
var net_decks: Array = []
## The menu screen to open on when the scene is loaded again after a game: "decks" or
## "online", the one that game was started from ("" = the title screen).
static var _resume := ""
## Online set-up: the opponent's is played out here while this player does their own.
## `_foe_set` is whether the opponent has finished, `_me_set` whether this player has.
var foe_set := false
var me_set := false
signal _foe_set_up

var hover: Card = null
var hover_hand := -1
## Right-clicking a card in the hand shows it in the big preview; it stays on for
## whichever hand card is hovered until the mouse leaves the hand.
var hand_peek := false
var drag: Card = null
## The creature the dragged card would be played onto if released now.
var drop_t: Card = null
## Moving damage counters by hand (phase "wound", GameChoices.drag_counters): the
## creature whose ability it is (src), the damage one counter holds (n), and the tests
## for where one can be taken from (take: u) and put down (put: from, u).
var wound := {}
## Prize selection: how many the human must take, and the ones picked so far.
var prize_need := 0
var prize_sel: Array = []
## The Field card in play, shared by both players.
var field: Card = null
## The creature whose action menu is open.
var sel: Card = null
var target_src: Card = null
var target_opts: Array = []
var trauma := 0.0
var mouse_pos := Vector2(-1000, -1000)
## The pointer is a finger (the mouse the engine makes of a touch), not a mouse or the
## controller's pointer: it is nowhere until it lands (see Touch).
var finger := false
## Whether the opponent's hand is lying face up at the moment.
var _hand_open := false
var test_mode := false
## `--card-check=<filter>`: play the cards it names on a staged board (GameCardCheck).
var card_check := ""
var card_out := "user://card_check.txt"
var card_round := 0
var card_snap := ""
var verbose := false

## The battleground this game is played on (see scripts/ground.gd); "" picks one at
## random.
var ground_id := ""
## What was asked for: a battleground's id, or "" for a random one.
var ground_want := ""
## How far the Benches lie from the centre line (see GameTable.active_z).
var bench_z := BENCH_Z[0]
## Where the decks, the discard piles and the prize cards lie on this battleground (a
## battleground may move them in to keep them on its table; see Table.set_ground).
var deck_pos: Array = pile_spots({})[0]
var grave_pos: Array = pile_spots({})[1]
var prize_x := 5.55
var shot_dir := ""
## --ui: which real window to open for a screenshot of it (attack, cards).
var ui_demo := ""
## The window size for shots (--shot-size=WxH), to see the game on other screen shapes.
var shot_size := Vector2i(1600, 900)
## The monitor the shot window opens on (--shot-screen=N, from 0); by default the one
## the window was started on (Godot's own `--screen N`), so test runs started on a
## second screen stay there.
var shot_screen := -1
var shot_dt := 0.5
## Save shots at the window's own size (--shot-full), not shrunk to 630 tall.
var shot_full := false
## --view-shape: the screen shape to take shots on (width / height), 0 for the usual 16:9.
var view_shape := 0.0
var shot_end := 20.0
var shot_start := 0.0
## --snap=<s> (with --shots): one picture of whatever is on screen, menus included, saved
## as snap.png that many seconds after start, then quit. Negative: not asked for.
var snap_at := -1.0
var shot_next := 0.0


## The game's parts (see the top of this file).
var table: GameTable
var journal: GameJournal
var rules: GameRules
var moves: GameMoves
var status: GameStatus
var combat: GameCombat
var choices: GameChoices
var ai: GameAI
var controls: GameControls
var netplay: GameOnline
var tester: GameTest
var padplay: GamePadPlay


func _init() -> void:
	table = GameTable.new(self)
	journal = GameJournal.new(self)
	rules = GameRules.new(self)
	moves = GameMoves.new(self)
	status = GameStatus.new(self)
	combat = GameCombat.new(self)
	choices = GameChoices.new(self)
	ai = GameAI.new(self)
	controls = GameControls.new(self)
	netplay = GameOnline.new(self)
	tester = GameTest.new(self)
	padplay = GamePadPlay.new(self)


func _ready() -> void:
	# The window opens without taking focus (display/window/size/no_focus), so test and
	# screenshot runs stay behind whatever you are using. A game you start yourself
	# takes the focus here.
	if not Settings.background_run():
		get_window().set_flag(Window.FLAG_NO_FOCUS, false)
		DisplayServer.window_move_to_foreground()
	randomize()
	rng.randomize()
	# The menus start with the plain pointer (a duel left another one up).
	Cursors.use(Input.CURSOR_ARROW)
	net = Net.new()
	net.name = "Net"
	add_child(net)
	Effects.check()
	Settings.start()
	Settings.in_battle = false
	PadDemo.maybe_start(self)
	var want := ["", ""]
	var net_mode := ""
	var net_addr := ""
	var list_decks := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--deck="):
			want[0] = a.substr(7)
		elif a.begins_with("--deck2="):
			want[1] = a.substr(8)
		elif a == "--decks":
			list_decks = true
		elif a == "--tutorial-demo":
			tutorial_demo = true
			one_game = true
		elif a == "--host" or a.begins_with("--host="):
			net_mode = "host"
			net_addr = ":" + a.substr(7) if a.length() > 7 else ""
		elif a.begins_with("--join="):
			net_mode = "join"
			net_addr = a.substr(7)
		elif a == "--net-bot":
			bot = true
		elif a == "--auto":
			auto = true
		elif a == "--test":
			test_mode = true
		elif a.begins_with("--card-check="):
			card_check = a.substr(13)
			auto = true
		elif a.begins_with("--card-out="):
			card_out = a.substr(11)
		elif a.begins_with("--card-snap="):
			card_snap = a.substr(12)
		elif a.begins_with("--card-round="):
			card_round = int(a.substr(13))
		elif a == "--log":
			verbose = true
		elif a == "--fx":
			fx_demo = true
		elif a.begins_with("--status="):
			show_status = Array(a.substr(9).split(",", false))
		elif a.begins_with("--lang="):
			I18n.set_lang(a.substr(7))
		elif a.begins_with("--ui-audit="):
			var at := ""
			for t: String in OS.get_cmdline_user_args():
				if t.begins_with("--ui-audit-tag="):
					at = t.substr(15)
			UiAudit.start(get_tree(), a.substr(11), at)
		elif a.begins_with("--ground="):
			ground_want = a.substr(9)
		elif a.begins_with("--set="):
			DB.only_set = a.substr(6)
		elif a.begins_with("--ui="):
			ui_demo = a.substr(5)
		elif a.begins_with("--shots="):
			shot_dir = a.substr(8)
		elif a.begins_with("--shot-screen="):
			shot_screen = int(a.get_slice("=", 1))
		elif a.begins_with("--shot-size="):
			var wh := a.substr(12).split("x")
			shot_size = Vector2i(int(wh[0]), int(wh[1]))
		elif a == "--shot-full":
			shot_full = true
		elif a.begins_with("--view-shape="):
			var sh := a.get_slice("=", 1).split(":")
			view_shape = float(sh[0]) / float(sh[1])
			shot_size = Vector2i(int(round(1080.0 * view_shape / 2.0)) * 2, 1080)
		elif a.begins_with("--shot-dt="):
			shot_dt = float(a.substr(10))
		elif a.begins_with("--shot-end="):
			shot_end = float(a.substr(11))
		elif a.begins_with("--shot-start="):
			shot_start = float(a.substr(13))
		elif a.begins_with("--snap="):
			snap_at = float(a.substr(7))
		elif a.begins_with("--player-time="):
			player_time = maxf(float(a.substr(14)), 0.0)
		elif a.begins_with("--seed="):
			# The same seed plays the same AI game again, to compare two versions.
			rng.seed = int(a.substr(7))
			seed(int(a.substr(7)))
			one_game = true
	if list_decks:
		# Print every deck list, with whatever is wrong with it, and leave.
		for d: Dictionary in Decks.all():
			print(Decks.text(d) + "
")
		set_process(false)
		get_tree().quit()
		return
	shot_next = shot_start
	if shot_dir != "" and snap_at >= 0.0:
		get_tree().create_timer(snap_at, true, false, true).timeout.connect(func() -> void:
			await RenderingServer.frame_post_draw
			UiAudit.audit_now()
			get_viewport().get_texture().get_image().save_png(shot_dir + "/snap.png")
			get_tree().quit())
	if shot_dir != "":
		# Shots are saved 16:9 (or --shot-size's shape) to be compared with each other: take them
		# in a window of their own, whatever the screen (a portrait one would stretch them) and the settings.
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		if view_shape > 0.0:
			# Another screen shape: let the view grow to fill it, not sit between bars.
			get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		DisplayServer.window_set_size(shot_size)
		var scr := DisplayServer.window_get_current_screen() if shot_screen < 0 else shot_screen
		scr = clampi(scr, 0, DisplayServer.get_screen_count() - 1)
		DisplayServer.window_set_position(DisplayServer.screen_get_position(scr))
	ground_id = ground_want
	# The loading screen covers the table until the first screen is up (not in the AI
	# and screenshot runs, which want the table at once).
	if loading_wanted():
		LoadingScreen.open(get_tree())
	table.build_world()
	hud = Hud.new()
	add_child(hud)
	hud.preview_quad = table.preview_quad
	hud.main_pressed.connect(controls.on_main_pressed)
	hud.action_chosen.connect(controls.on_action)
	hud.prize_pressed.connect(controls.on_prize_pressed)
	hud.surrender_pressed.connect(func() -> void:
		if online:
			net.send(["quit"])
		end_game(1, tr("You surrendered."))
	)
	hud.leave_pressed.connect(leave_battle.bind(false))
	hud.exit_pressed.connect(leave_battle.bind(true))
	hud.face_of = func(card: String) -> Texture2D:
		if card == "#back":
			return back_tex
		if card == "#back1":
			return opp_back_tex if opp_back_tex != null else back_tex
		if card == "#heads" or card == "#tails":
			if coin_tex.is_empty():
				coin_tex = [table.load_image_tex("res://art/coin/heads"), table.load_image_tex("res://art/coin/tails")]
			return coin_tex[0 if card == "#heads" else 1]
		return faces.get(card)
	net.verbose = verbose
	net.quit.connect(func() -> void: end_game(0, tr("The opponent surrendered.")))
	net.timed_out.connect(func() -> void:
		if online and P.size() == 2:
			time_left[1] = 0.0
			time_out(1))
	net.lost.connect(func(why: String) -> void:
		if online:
			end_game(0, why, tr("GAME ENDED"))
	)
	if "--menu" in OS.get_cmdline_user_args():
		hud.toggle_settings()
	hud.cards_picked.connect(func(picks: Array) -> void:
		if phase == "choose":
			cards_chosen.emit(picks)
	)
	hud.pick_changed.connect(refresh)
	hud.language_changed.connect(refresh)
	fx = Fx.new()
	fx.cam = cam
	add_child(fx)
	hud.set_hint("")
	hud.set_button("", false)
	await table.bake_faces(func(f: float) -> void: LoadingScreen.progress(f))
	if LoadingScreen.is_up():
		await LoadingScreen.close()
	# A person at the table chooses the decks first, and can go to the deck editor and
	# back; `--deck=` and the AI modes skip that.
	var pick_ui: bool = want[0] == "" and not auto and DB.only_set == ""
	var visit := 0
	# No battleground named on the command line: the screen starts on the last one played.
	var ground_sel := ground_want if ground_want != "" else "?"
	# The screen shown first: the title, or the one the last game was started from. The
	# test run goes straight to the decks.
	var screen := "decks" if test_mode else ("title" if _resume == "" else _resume)
	_resume = ""
	# The deck viewer is opened from the title or from the Online screen, to choose the
	# active deck; Go Back returns there.
	var decks_from := "title"
	# The battleground chosen on the Online screen, kept while the deck viewer is open.
	var online_ground: Variant = null
	# `--show=<screen>` opens on that screen: online, decks, editor (the deck editor),
	# avatars (the Online screen with the window to choose an avatar open), or one the title screen lays over itself
	# (single, settings, exit), for looking at them.
	var show_avatars := false
	var show_editor := false
	for arg in OS.get_cmdline_user_args():
		if arg == "--show=online" or arg == "--show=decks":
			screen = arg.substr(7)
		elif arg == "--show=avatars":
			screen = "online"
			show_avatars = true
		elif arg == "--show=editor":
			screen = "decks"
			show_editor = true
		elif arg == "--tutorial" or arg == "--tutorial-demo":
			screen = "tutorial"
	while true:
		while pick_ui:
			if screen == "title":
				var title := TitleScreen.new()
				title.faces = _title_faces()
				title.back = back_tex
				add_child(title)
				Music.play("title")
				screen = await title.chosen
				if screen == "tutorial":
					await cover()
				title.queue_free()
				continue
			if screen == "tutorial":
				# The tutorial duel, against its own stacked decks on its battleground.
				tutorial = Tutorial.new(self, tutorial_demo)
				net_mode = ""
				table.set_ground(Tutorial.GROUND)
				break
			if screen == "online":
				# A game against a person: "host" on the battleground chosen there, or "join"
				# at the address typed in, where the host's battleground is played on.
				var lobby := OnlineScreen.new()
				lobby.faces = faces
				lobby.ground_id = online_ground if online_ground != null else ground_sel
				lobby.show_avatars = show_avatars
				show_avatars = false
				add_child(lobby)
				Music.play("menu")
				Sfx.play("screen_open")
				var went: Array = await lobby.chosen
				lobby.queue_free()
				online_ground = lobby.ground_id
				if went[0] == "back":
					screen = "title"
					continue
				if went[0] == "decks":
					screen = "decks"
					decks_from = "online"
					continue
				want[0] = went[1]
				net_mode = went[0]
				net_addr = went[2]
				if net_mode == "host":
					ground_sel = lobby.ground_id
					table.set_ground(ground_sel)
				break
			if show_editor:
				# `--show=editor`: straight into the deck editor, on the active deck.
				show_editor = false
				var ed := DeckScreen.new()
				ed.faces = faces
				ed.start_id = want[0]
				add_child(ed)
				Music.play("menu")
				want[0] = await ed.done
				ed.queue_free()
				continue
			var sel := DeckSelect.new()
			sel.faces = faces
			sel.start_id = want[0]
			sel.foe_id = want[1]
			sel.ground_id = ground_sel
			sel.for_online = decks_from == "online"
			add_child(sel)
			Music.play("menu")
			Sfx.play("screen_open")
			if test_mode:
				sel.demo(visit)
			visit += 1
			var picked: Array = await sel.chosen
			if picked[0] != "back" and picked[0] != "edit":
				# A battle: the loading screen covers the menu before it goes, while the
				# battleground is loaded and the decks are laid out.
				await cover()
			ground_sel = sel.ground_id
			sel.queue_free()
			want[0] = picked[1]
			want[1] = picked[2]
			if picked[0] == "back":
				screen = decks_from
				decks_from = "title"
				continue
			if picked[0] == "edit":
				var editor := DeckScreen.new()
				editor.faces = faces
				editor.start_id = want[0]
				add_child(editor)
				Sfx.play("screen_open")
				if test_mode:
					editor.demo()
				want[0] = await editor.done
				editor.queue_free()
				continue
			# A battle against the computer.
			net_mode = ""
			table.set_ground(ground_sel)
			break
		if net_mode == "" or await netplay.open(net_mode, net_addr, want[0]):
			break
		# Backed out of the online game: choose again.
		net_mode = ""
		pick_ui = true
		screen = "online"
	if pick_ui:
		# When this game ends, the player comes back to where it was started (from the
		# tutorial, to the title).
		_resume = "" if tutorial != null else screen
	Settings.in_battle = not online and not auto and not test_mode
	Engine.time_scale = Settings.time_scale()
	replay_seed = rng.seed
	replay_stamp = Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	for p in 2:
		var deck: Dictionary = net_decks[p ^ seat] if online else (tutorial.deck(p) if tutorial != null else _pick_deck(want[p]))
		replay_decks.append(journal.replay_deck(deck))
		print("P%d plays the deck %s" % [p, deck.name])
		P.append({
			"deck": deck.cards, "deck_name": deck.name, "hand": [], "active": null, "bench": [],
			"prizes": [], "grave": [], "energy_played": false, "divine_played": false, "tactic_ban": false, "retreated": false, "turns": 0,
		})
		table.build_deck_node(p)
		table.update_deck(p)
	_seat_duelists()
	if LoadingScreen.is_up():
		# A few frames for the battleground's pictures to reach the screen, then the
		# painting finishes and fades away as the duel begins.
		LoadingScreen.progress(0.5)
		for i in 3:
			await get_tree().process_frame
		await LoadingScreen.close()
	if test_mode:
		tester.run()
	Music.play("battle")
	_run()



## Put both players in their corners of the table: avatar and name.
func _seat_duelists() -> void:
	time_left = [player_time, player_time]
	var me := Avatars.chosen()
	var foe := foe_avatar
	if not online or not Avatars.has(foe):
		# Any avatar but the player's own. Its own dice: the game's are left as they are,
		# so a seeded game plays the same with or without it.
		var dice := RandomNumberGenerator.new()
		dice.randomize()
		var pool: Array = Avatars.ids().filter(func(id: String) -> bool: return id != me)
		foe = String(pool[dice.randi() % pool.size()]) if not pool.is_empty() else me
	var mine_name := player_name(Settings.get_v("player/name"))
	hud.set_duelist(0, me, mine_name if mine_name != "" else tr("You"))
	hud.set_duelist(1, foe, foe_name if online and foe_name != "" else tr("Opponent"))


## A player's name made fit to show: one line, at most 16 characters. "" for none.
static func player_name(raw: Variant) -> String:
	if not raw is String:
		return ""
	var out := ""
	for ch: String in String(raw).strip_edges():
		if ch.unicode_at(0) >= 32 and ch.unicode_at(0) != 127:
			out += ch
	return out.left(16).strip_edges()


## Where the decks and the Ash piles lie on battleground `gdef` (its own `pile_x` and
## `grave_gap` if it gives them): [decks, Ash piles], each [yours, the opponent's]. The
## Ash pile's edge nearest the centre line lines up with that of the first row of Sigils
## on the other side of the table; the deck lies right behind it, nearer its player.
static func pile_spots(gdef: Dictionary) -> Array:
	var x := float(gdef.get("pile_x", PILE_X))
	var gap := float(gdef.get("grave_gap", GRAVE_GAP))
	var inset := CardMesh.H * (PILE_S - PRIZE_S) * 0.5
	var z0 := float(PRIZE_Z[0]) + inset
	var z1 := float(PRIZE_Z[1]) - inset
	return [[Vector3(x, 0, z0 + gap), Vector3(x, 0, z1 - gap)], [Vector3(x, 0, z0), Vector3(x, 0, z1)]]


## The material on the back of player `p`'s cards: their own chosen back.
func back_mat(p: int) -> ShaderMaterial:
	if p == 1 and opp_back_tex != null:
		return Card.opp_back_mat(opp_back_tex)
	return Card.back_mat(back_tex)

# ─────────────────────────────────────────────────────────── start-up ──

## The deck a player starts with, as {name, cards}: the deck list with id `want`, or
## a random legal one if none is asked for. "generated" (or the --set option) builds
## one from two random elements instead, as DB.deck() does.
func _pick_deck(want: String) -> Dictionary:
	if want.begins_with("lab"):
		var lab: Variant = DB._read(DB.LAB_DIR + "/decks.json")
		for ld: Dictionary in (lab if lab is Array else []):
			if ld.id == want:
				return {"name": ld.name, "cards": Decks.build(ld)}
		push_error("No lab deck called %s (lab decks need --lab)" % want)
	if want == "generated" or (want == "" and DB.only_set != ""):
		var el := DB.random_elems()
		return {"name": "%s and %s" % [String(el[0]).capitalize(), String(el[1]).capitalize()], "cards": DB.deck(el)}
	var d := Decks.find(want)
	if want != "" and (d.is_empty() or not Decks.legal(d)):
		push_error("No playable deck called %s; a random one is used instead" % want)
		d = {}
	if d.is_empty():
		var legal: Array = Decks.all().filter(func(x: Dictionary) -> bool: return Decks.legal(x))
		if legal.is_empty():
			return _pick_deck("generated")
		d = legal.pick_random()
	return {"name": d.name, "cards": Decks.build(d)}


## --fx: keep showing the targeting arrow and the draw effect.
var fx_demo := false
## --status=: looks every Active creature is drawn with, whatever it really has.
var show_status: Array = []


## The card faces carry the rules and flavour text in the language in use, drawn once
## into pictures; a change of language draws them all again.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready() and not faces.is_empty():
		table.relocalize_faces()


# ──────────────────────────────────────────────────────────── helpers ──

## Wait `t` seconds. Once the game has left the tree (a battle left part-way, the
## scene reloading) it never returns, so the play that awaited it stops there.
func wait(t: float) -> void:
	if not is_inside_tree():
		await tree_entered
		return
	await get_tree().create_timer(t).timeout


## Aims that only ever point at the player's own creatures.
const OWN_AIMS := ["hurt", "sick", "bench", "own", "evolved"]


func refresh() -> void:
	if P.size() < 2:
		return
	var open := rules.hand_open(1)
	if open != _hand_open:
		_hand_open = open
		table.layout_hand(1, 0.3)
	var act := rules.can_act()
	var lit: Array = []
	if phase == "target":
		lit = target_opts
	elif phase == "promote":
		lit = P[0].bench
	elif drag != null and rules.needs_target(drag):
		lit = rules.targets_for(0, drag)
	for c: Card in P[0].hand:
		if c == drag:
			continue
		c.set_glow(COL_PLAY, 1.0 if (act and rules.playable(c)) else 0.0)
	for c: Card in P[0].prizes + P[1].prizes:
		# The Sigils in the window (either player's) are lit: gold once chosen.
		if phase == "prize" and combat.prize_row.has(c) and (combat.prize_shown == null or c == combat.prize_shown):
			c.set_glow(COL_DROP if prize_sel.has(c) else COL_PICK, 1.3 if prize_sel.has(c) else 1.0)
		else:
			c.set_glow(COL_PICK, 0.0)
	for p in 2:
		for c: Card in rules.creatures(p):
			var g := 0.0
			var col := COL_READY
			if c.armed:
				g = 1.0
				col = COL_ATTACK
			elif c == drop_t and phase != "wound":
				g = 1.3
				col = COL_DROP
			elif lit.has(c):
				g = 1.0
				col = COL_PICK if phase == "promote" else COL_TARGET
			elif act and p == 0 and c == P[0].active and rules.can_attack(0):
				g = 0.55
			elif act and p == 0 and rules.can_use_ability(c):
				g = 0.4
				col = COL_PLAY
			c.set_glow(col, g)
	# Moving damage counters: those that can be picked up now shine (none while one is
	# held). The cards themselves are not outlined.
	if phase == "wound" and not wound.is_empty():
		for c: Card in rules.creatures(0):
			c.counter_live(not controls.holding() and wound.take.call(c))
	var a: Card = P[0].active
	var txt := tr("End Turn")
	var en := act and a != null and (tutorial == null or tutorial.may_end())
	if over:
		txt = tr("Game Over")
		en = false
	elif phase == "promote":
		txt = tr("Choose a Creature")
		en = false
	elif phase == "target":
		txt = tr("Choose a Target")
		en = false
	elif phase == "wound":
		txt = tr("Done")
		en = true
	elif phase == "prize":
		txt = tr("Break a Sigil")
		en = false
		hud.set_prize_count(prize_sel.size(), prize_need)
	elif phase == "choose" and hud.picking():
		# The main button settles a card picking window, once enough cards are selected.
		# A window with nothing to pick (a search that finds nothing) only goes on.
		if hud.pick_need == 0:
			txt = tr("Done")
		elif hud.pick_need == 1 and hud.pick_least == 1:
			txt = tr("Confirm")
		else:
			txt = tr("Confirm  %d / %d") % [hud.pick_sel.size(), hud.pick_need]
		en = hud.pick_ready()
	elif phase == "choose":
		txt = tr("Choose an Option")
		en = false
	elif setup:
		txt = tr("Begin")
	elif auto:
		txt = tr("Auto-play")
	elif turn_p == 1:
		txt = tr("Opponent's Turn")
	hud.set_button(txt, en)
	if setup:
		hud.set_phase(tr("Set up"))
	elif turn_p == 0:
		var bits: Array = [tr("Your turn")]
		if not P[0].energy_played:
			bits.append(tr("Crystal"))
		if rules.divine_left(0):
			bits.append(tr("Divine"))
		if not P[0].retreated:
			bits.append(tr("Withdraw"))
		hud.set_phase("  ·  ".join(bits))
	else:
		hud.set_phase(tr("Opponent's turn"))
	refreshed.emit()


func end_game(winner: int, why: String, title := "") -> void:
	if over:
		return
	over = true
	_turn_lit = -1
	_show_turn_fx()
	if online:
		net.send(["over"])
		if bot:
			print("NET OVER: seat %d wins. %s" % [winner ^ seat, why])
	if title == "":
		title = tr("VICTORY") if winner == 0 else tr("DEFEAT")
	hud.set_surrender_enabled(false)
	journal.note("GAME OVER, winner P%d: %s" % [winner, why])
	replay_result = {"winner": winner, "why": why}
	var kept := journal.save_replay()
	if kept != "":
		print("Replay saved: %s" % kept)
	phase = "anim"
	fx.arrow_hide()
	hud.set_hint(why)
	hud.banner(title, Color(1.0, 0.85, 0.4) if winner == 0 else Color(1.0, 0.4, 0.35), 3.2)
	Sfx.play("game_win" if winner == 0 else "game_lose")
	Music.play("victory" if winner == 0 else "defeat", 0.5)
	refresh()
	turn_done.emit()
	wound_done.emit()
	if tutorial != null:
		await wait(1.5)
		await tutorial.finish(winner)
	else:
		await wait(4.6)
	if online:
		# Let the other game reach its own end before the link is closed under it.
		var held := 0.0
		while net.is_open() and not net.peer_over and held < 12.0:
			await wait(0.25)
			held += 0.25
		if bot:
			get_tree().quit()
			return
	if _leaving:
		# The player is already on the way out through the menu.
		return
	if one_game:
		get_tree().quit()
		return
	Settings.in_battle = false
	Engine.time_scale = Settings.time_scale()
	# Cover the table before the scene is loaded again, so it never shows empty.
	await cover()
	get_tree().reload_current_scene()


## Leave the battle from the menu, without playing it out: back to the title screen, or
## out of the game altogether (`quit`). An online opponent is told, and wins.
func leave_battle(quit: bool) -> void:
	if _leaving:
		return
	_leaving = true
	if online and not over:
		net.send(["quit"])
		net.send(["over"])
	# Nothing more is played, and no end of game is shown.
	over = true
	Settings.in_battle = false
	Engine.time_scale = Settings.time_scale()
	if quit:
		# A few frames for the word to reach an online opponent before the link goes.
		for i in 6:
			await get_tree().process_frame
		get_tree().quit()
		return
	# The title screen, not the screen this battle was started from.
	_resume = ""
	await cover()
	get_tree().reload_current_scene()


## Whether this run shows the loading screen: not in AI or screenshot runs.
func loading_wanted() -> bool:
	return not auto and shot_dir == ""


## The faces the title's turning card shows: every creature's.
func _title_faces() -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for d: Dictionary in DB.CARDS:
		if d.type == "unit" and faces.has(d.id):
			out.append(faces[d.id])
	return out


## Fade the loading screen in over what is showing, and return once it covers it all.
func cover() -> void:
	if loading_wanted():
		await LoadingScreen.cover(get_tree())


# ─────────────────────────────────────────────────────────── game flow ──

func _run() -> void:
	await wait(0.5)
	if tutorial != null:
		# The lesson is written for the player going first.
		await tutorial.intro()
		first_p = 0
		hud.banner(tr("You go first"), COL_TURN, 1.2)
		Sfx.play("first_player")
		await wait(1.5)
	else:
		await first_toss()
	table.shuffle_anim(1)
	await table.shuffle_anim(0)
	await wait(0.3)
	for i in 7:
		moves.draw_card(0, false)
		await wait(0.12 / DRAW_SPEED)
		moves.draw_card(1)
		await wait(0.12 / DRAW_SPEED)
	await wait(1.0)
	# The tutorial's hands are stacked: no mulligan is ever needed.
	if tutorial == null:
		await mulligans()
	await do_setup()
	if card_check != "":
		var cc := GameCardCheck.new(self)
		cc.round_n = card_round
		cc.snap_dir = card_snap
		cc._rng.seed = 7 + card_round
		await cc.run(card_check, card_out)
		get_tree().quit()
		return
	turn_p = first_p
	while not over:
		await take_turn(turn_p)
		if over:
			break
		turn_p = 1 - turn_p


## The coin toss for who goes first. One player, picked at random, calls heads or
## tails; a coin is flipped, and whoever wins it (the caller if the call was right,
## else the other player) chooses to go first or second. The AI always goes first.
func first_toss() -> void:
	var caller: int = seats()[rng.randi() % 2]
	var heads := true
	if human(caller) and not test_mode:
		heads = await choices.choose_option(tr("Coin toss for the first turn: call it"), [tr("Heads"), tr("Tails")], ["coin:heads", "coin:tails"]) == 0
	else:
		heads = randi() % 2 == 0
	var call_name := tr("Heads") if heads else tr("Tails")
	journal.note(tr("P%d calls %s") % [caller, call_name])
	var came: bool = (await choices.flips(1, null, {"p": caller, "purpose": tr("Who Goes First")}, [(tr("Your call: %s") if mine(caller) else tr("Opponent: %s")) % call_name]))[0]
	var winner: int = caller if came == heads else 1 - caller
	journal.note(tr("P%d wins the toss") % winner)
	first_p = winner
	if human(winner) and not test_mode:
		if await choices.choose_option(tr("You won the toss: go first or second?"), [tr("Go first"), tr("Go second")], ["play", "clock"]) == 1:
			first_p = 1 - winner
	journal.note(tr("P%d goes first") % first_p)
	if not auto:
		hud.banner(tr("You go first") if first_p == 0 else tr("The opponent goes first"), COL_TURN, 1.2)
		Sfx.play("first_player")
		await wait(1.5)


## The mulligan: a player whose opening hand holds no Basic creature shows it, shuffles
## it back into the deck and draws seven new cards, as often as it takes (only the
## first is played out; further ones are counted on screen). Whoever did
## that less often is then offered one extra card for each mulligan the other player
## took beyond their own, and may draw any number of them.
func mulligans() -> void:
	var is_basic := func(d: Dictionary) -> bool: return DB.matches(d, "basic")
	var took: Array[int] = [0, 0]
	for p: int in seats():
		var pl: Dictionary = P[p]
		if over or pl.hand.any(func(c: Card) -> bool: return is_basic.call(c.data)):
			continue
		# A deck without a single Basic could never stop.
		if not pl.deck.any(is_basic):
			continue
		took[p] = 1
		journal.note(tr("P%d has no Base creature in hand: mulligan") % p)
		hud.banner(tr("MULLIGAN"), Color(1.0, 0.8, 0.5), 0.9)
		Sfx.play("mulligan")
		if p == 1 and not auto:
			# The opponent's hand is shown, as the rule asks.
			hud.show_cards(tr("The opponent has no Base creature  ·  mulligan"), pl.hand.map(func(c: Card) -> Dictionary: return table.tile(c)), false)
			await wait(2.4)
			if hud.viewing():
				hud.hide_cards()
		else:
			hud.set_hint(tr("You have no Base creature  ·  mulligan") if p == 0 else "")
			await wait(1.6)
			hud.set_hint("")
		await moves.return_to_deck(p, pl.hand.duplicate(), true, false)
		# Only that first one is played out. If the next seven cards would again hold no
		# Basic, those mulligans happen unseen - the deck is just shuffled again and the
		# count goes up on screen - so the hand that is drawn can always be played.
		var top := func() -> Array: return pl.deck.slice(maxi(pl.deck.size() - 7, 0))
		while took[p] < 60 and not top.call().any(is_basic):
			took[p] += 1
			rules.mix(pl.deck)
			journal.note(tr("P%d has no Base creature in hand: mulligan %d") % [p, took[p]])
			hud.banner(tr("MULLIGAN  x%d") % took[p], Color(1.0, 0.8, 0.5), 0.5)
			Sfx.play("mulligan", 1.0 + 0.06 * took[p])
			await wait(0.75)
		if took[p] > 1:
			await wait(0.5)
		for i in 7:
			moves.draw_card(p, false)
			await wait(0.12 / DRAW_SPEED)
		await wait(1.0)
	if took[0] == took[1] or over:
		return
	var who := 0 if took[0] < took[1] else 1
	# Never so many that the Prize cards and a first draw could not be dealt.
	var most := mini(absi(took[0] - took[1]), P[who].deck.size() - PRIZES - 1)
	if most <= 0:
		return
	var n := most
	if human(who):
		var labels: Array = []
		var icons: Array = []
		for k in range(most, -1, -1):
			labels.append(tr("Draw no extra card") if k == 0 else (tr("Draw 1 extra card") if k == 1 else tr("Draw %d extra cards") % k))
			icons.append("skip" if k == 0 else "draw")
		var more: int = took[1 - who] - took[who]
		var title: String
		if who == 0:
			title = tr("The opponent took %d more mulligan than you") if more == 1 else tr("The opponent took %d more mulligans than you")
		else:
			title = tr("You took %d more mulligan than the opponent") if more == 1 else tr("You took %d more mulligans than the opponent")
		title = title % more
		var skip: int = await choices.choose_option(title, labels, icons)
		n = most - skip
	journal.note((tr("P%d draws %d extra card for the mulligans") if n == 1 else tr("P%d draws %d extra cards for the mulligans")) % [who, n])
	for i in n:
		moves.draw_card(who, false)
		await wait(0.12 / DRAW_SPEED)
	if n > 0:
		await wait(1.0)


## Both players lay out their Prize cards, side by side.
func deal_prizes() -> void:
	for i in prize_count():
		for p in 2:
			deal_prize(p, i)
		await wait(0.15 / PRIZE_SPEED)
	await wait(0.8)
	# With all twelve down, a gleam runs along both rows.
	var gold := Color(1.0, 0.85, 0.4)
	for i in prize_count():
		for p in 2:
			if i < P[p].prizes.size():
				var c: Card = P[p].prizes[i]
				c.flash(gold, 0.55)
				c.punch(0.1)
		Sfx.play("sigil_gleam", 1.0 + i * 0.07)
		await wait(0.055)
	await wait(0.5)


## How many Prize cards (Sigils) each player lays out.
func prize_count() -> int:
	return Tutorial.PRIZES if tutorial != null else PRIZES


func deal_prize(p: int, i: int) -> void:
	var pl: Dictionary = P[p]
	if pl.deck.is_empty():
		return
	var start := rules.deck_top(p)
	var c := rules.make_card(pl.deck.pop_back(), p)
	c.snap(start, Card.FLAT_DOWN, PILE_S)
	table.update_deck(p)
	c.zone = "prize"
	c.spot = i
	c.home = [table.prize_pos(p, i), Card.FLAT_DOWN, PRIZE_S]
	pl.prizes.append(c)
	Sfx.play("sigil_deal", 1.0 + i * 0.04)
	# Straight from the deck to its spot, rising and falling in one clean arc, and
	# landing with a ring of gold.
	var dst := table.prize_pos(p, i)
	var dur := 0.6 / PRIZE_SPEED
	c.flying = true
	c.move(dst, Card.FLAT_DOWN, PRIZE_S, dur, Vector3(0, 3.4, 0), Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	await wait(dur)
	c.flying = false
	var gold := Color(1.0, 0.85, 0.4)
	Sfx.play("sigil_set", 1.0 + i * 0.06)
	c.punch(0.2)
	c.flash(gold, 0.35)
	fx.shockwave(dst, gold, 0.85, 0.42)
	fx.burst(dst + Vector3(0, 0.08, 0), gold, 8, 1.5, true, 0.4, 0.13)
	table.shake(0.05)


## Both players put a Basic creature in the Active spot (and any others on the Bench)
## before the first turn. The opponent's lie face down until both players are ready;
## then the Prize cards are laid out, the creatures are turned over and the game starts.
func do_setup() -> void:
	setup = true
	turn_p = 0
	hud.banner(tr("SET UP"), Color(0.85, 0.9, 1.0))
	Sfx.play("setup_start")
	await wait(0.9)
	if tutorial != null:
		await tutorial.opp_setup()
	elif not online:
		await ai.setup(1)
	else:
		# Each player sets up at their own table, both at once: the opponent's creatures
		# come down here, face down, the moment they are put down there.
		foe_set = false
		me_set = false
		_remote_setup()
	if auto or (online and bot):
		await ai.setup(0)
	else:
		phase = "main"
		refresh()
		if tutorial != null:
			tutorial.player_turn(0)
		await turn_done
		phase = "anim"
		refresh()
		if tutorial != null:
			await tutorial.settle()
	if online and not over:
		net.send(["end", ""])
		me_set = true
		refresh()
		if not foe_set:
			hud.set_hint(tr("Waiting for the opponent to set up"))
			await _foe_set_up
	hud.set_hint("")
	if not over:
		phase = "anim"
		refresh()
		await deal_prizes()
	await reveal_setup()
	setup = false
	hud.set_hint("")
	refresh()


## Follow the opponent's set-up as their game reports it, alongside this player's own.
func _remote_setup() -> void:
	await netplay.remote_turn()
	foe_set = true
	_foe_set_up.emit()


## Turn the opponent's face-down set-up creatures over, the Active one first.
func reveal_setup() -> void:
	var cards: Array = rules.creatures(1).filter(func(c: Card) -> bool: return c.hidden)
	if cards.is_empty() or over:
		return
	await wait(0.35)
	for c: Card in cards:
		c.hidden = false
		var pos: Vector3 = c.home[0]
		var s: float = c.home[2]
		c.home[1] = Card.FLAT_UP
		c.flying = true
		c.move(pos, Card.FLAT_UP, s, 0.42, Vector3(0, 1.3, 0), Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		Sfx.play("setup_flip")
		await wait(0.42)
		c.flying = false
		var col: Color = DB.col(c.data.elem)
		c.set_labels(true)
		c.refresh_stats()
		c.punch(0.14)
		c.flash(col.lerp(Color.WHITE, 0.5), 0.45)
		fx.shockwave(pos, col, 1.5, 0.5)
		Sfx.play("setup_land")
		await wait(0.12)
	await wait(0.45)


## Put the turn effects (the motes rising from the active player's half of the table,
## the chevrons beside the centre, the wave at a change of turn) where they belong.
func _show_turn_fx() -> void:
	fx.turn_side(_turn_lit, turn_col, bench_z + 1.6)


func take_turn(p: int) -> void:
	turn_p = p
	phase = "anim"
	var pl: Dictionary = P[p]
	pl.turns += 1
	pl.energy_played = false
	pl.divine_played = false
	pl.retreated = false
	clock_on = false
	for c: Card in rules.creatures(p):
		c.fresh = false
		c.armed = false
		c.ability_used = false
	hud.banner(tr("YOUR TURN") if p == 0 else tr("OPPONENT'S TURN"), Color(0.55, 0.9, 1.0) if p == 0 else Color(1.0, 0.55, 0.45))
	_turn_lit = p
	_show_turn_fx()
	table.layout_field(p, 0.4)
	refresh()
	# The duel's music, until either player is two Sigils from the end: then the tense set.
	# Offline only: an online duel keeps the battle music to its end.
	var left := mini(P[0].prizes.size(), P[1].prizes.size())
	Music.play("tense" if not online and left <= 2 and left < prize_count() else "battle", 2.0)
	Sfx.play("turn_start_you" if p == 0 else "turn_start_foe")
	await wait(0.95)
	# An effect (the `skip_draw` attack step) may have taken this turn's draw away.
	var no_draw: bool = pl.get("skip_draw", false)
	pl.erase("skip_draw")
	if no_draw:
		journal.note(tr("P%d does not draw a card this turn") % p)
		hud.banner(tr("NO DRAW"), Color(0.8, 0.8, 0.85), 0.5)
	elif pl.deck.is_empty():
		end_game(1 - p, tr("You have no cards left to draw.") if p == 0 else tr("The opponent has no cards left to draw."))
		return
	else:
		await moves.draw_card(p)
	if over:
		return
	clock_on = true
	if online and p == 1:
		await netplay.remote_turn()
	elif p == 1 and tutorial != null:
		await tutorial.opp_turn(pl.turns)
	elif p == 1 or auto or (online and bot):
		await ai.turn(p)
	else:
		phase = "main"
		refresh()
		if tutorial != null:
			tutorial.player_turn(pl.turns)
		await turn_done
		phase = "anim"
		controls.close_menu()
		hud.set_hint("")
		refresh()
		if tutorial != null:
			await tutorial.settle()
	clock_on = false
	if online and p == 0 and not over:
		net.send(["end", netplay.state_id()])
	if not over:
		await checkup(p)


## Between turns, after player `p`'s: Special Conditions act on both Active creatures,
## then end-of-turn healing, then anything at 0 HP is knocked out.
func checkup(p: int) -> void:
	for q: int in [p, 1 - p]:
		var a: Card = P[q].active
		if a == null:
			continue
		if a.poison:
			# Passives may make Poison stronger (Effect.poison_dmg).
			var pn := int(rules.ask("poison_dmg", {"c": a, "n": a.poison_n}).n)
			journal.note(tr("%s takes %d from poison") % [a.data.name, pn], a)
			Sfx.play("poison_tick")
			a.flash(DB.STATUS_COL.poison, 0.5)
			status.deal(a, pn)
			await wait(0.5)
		if a.burn and a.hp > 0:
			journal.note(tr("%s takes 20 from its burn") % a.data.name, a)
			Sfx.play("burn_tick")
			a.flash(DB.STATUS_COL.burn, 0.5)
			status.deal(a, 20)
			await wait(0.4)
			if await choices.flip(a, {"effect": tr(DB.STATUS_NAME.burn), "purpose": tr("Burn Recovery Check")}):
				a.burn = false
				Sfx.play("burn_healed")
				fx.number(a.position + Vector3(0, 0.6, 0), tr("Burn healed"), Color(0.7, 1.0, 0.8))
				await wait(0.3)
		if a.cond == "asleep" and a.hp > 0:
			if await choices.flip(a, {"effect": tr(DB.STATUS_NAME.asleep), "purpose": tr("Wake-Up Check")}):
				a.cond = ""
				Sfx.play("wake_up")
				fx.number(a.position + Vector3(0, 0.6, 0), tr("Woke up"), Color(0.7, 1.0, 0.8))
				await wait(0.3)
		status.update_status(a)
	var mine: Card = P[p].active
	if mine != null and mine.cond == "paralyzed":
		Sfx.play("paralysis_end")
		mine.cond = ""
		status.update_status(mine)
	await rules.tell("turn_end", {"p": p})
	status.expire_marks(p)
	P[p].tactic_ban = false
	# The opponent's `shelter` lasted through this turn.
	P[1 - p].erase("shelter")
	for u: Card in rules.creatures(1 - p):
		if u.shield:
			u.shield = false
			Sfx.play("shield_down")
			status.update_status(u)
	await combat.check_ko()


## `present` holds the player's drawn card up to the camera for a beat before it joins
## the hand; the opening deal skips that to stay brisk.
## How much faster than their original pace cards are drawn, and Prize cards are dealt
## and taken.
const DRAW_SPEED := 1.5
const PRIZE_SPEED := 1.2


## Whether player `p`'s choices are made by a person rather than the AI. Ask this
## right before opening a choice window for them: in an online game both players are
## people, and the window that follows is then answered by whoever `p` is.
func human(p: int) -> bool:
	if online:
		asking = p
		return true
	return not auto and p == 0


## Whether player `p` is the person at this screen.
func mine(p: int) -> bool:
	return not auto and p == 0


## The two players in seat order. Both games of an online match walk them alike.
func seats() -> Array:
	return [seat, 1 - seat]


## Every creature in play, in seat order.
func everyone() -> Array:
	return rules.creatures(seat) + rules.creatures(1 - seat)


func _input(e: InputEvent) -> void:
	if e is InputEventMouse:
		mouse_pos = e.position
		finger = e.device == InputEvent.DEVICE_ID_EMULATION


func _process(dt: float) -> void:
	controls.process(dt)
	_tick_clock(dt)


## Keep the corner panels up to date: the card counts, whose turn it is, and each
## player's time. The turn player's runs, in real seconds whatever the game's speed.
func _tick_clock(dt: float) -> void:
	if P.size() < 2:
		return
	for p in 2:
		hud.set_counts(p, P[p].hand.size(), P[p].deck.size(), P[p].grave.size())
	var timed := player_time > 0.0 and tutorial == null
	var runs := clock_on and timed and not over
	if runs:
		time_left[turn_p] = maxf(time_left[turn_p] - dt / maxf(Engine.time_scale, 0.001), 0.0)
		# An online opponent's own game keeps their time, and says when it is gone: the
		# two games never count quite alike.
		if time_left[turn_p] <= 0.0 and (turn_p == 0 or not online):
			time_out(turn_p)
	hud.set_clock(_turn_lit, time_left if timed else [], runs)


## Player `p`'s time is gone: they lose the game. An online opponent is told.
func time_out(p: int) -> void:
	if over:
		return
	journal.note(tr("P%d ran out of time") % p)
	if online and p == 0:
		net.send(["time"])
	end_game(1 - p, tr("You ran out of time.") if p == 0 else tr("The opponent ran out of time."))


func _unhandled_input(e: InputEvent) -> void:
	controls.unhandled_input(e)


# ── what a controller asks (see Pad and GamePadPlay) ─────────────────────────

func pad_points() -> Array:
	return padplay.points()


func pad_cycle() -> Array:
	return padplay.cycle()


func pad_dragging() -> bool:
	return padplay.dragging()


func pad_lift_spot() -> Vector2:
	return padplay.lift_spot()


func pad_back() -> String:
	return padplay.back()


func pad_main() -> bool:
	return padplay.main()


func pad_focus() -> Array:
	return padplay.focus()


# ── what a finger asks (see Touch) ───────────────────────────────────────────

func touch_hold() -> bool:
	return controls.touch_hold()
