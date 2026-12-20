class_name Sfx
extends RefCounted
## Every sound the game makes, by cue: one cue per thing that happens, so each can get a
## sound of its own. A cue plays res://sfx/<cue>.wav when that file exists; until then it
## borrows one of the shared sounds (sfx/hover.wav, tap, draw, land, slam, cast, hit, blast,
## die, turn, swing), tuned by the borrowed pitch so the borrowings still differ.
##
## The volume is the cue's own level in the mix and holds for its own file too; the
## borrowed pitch is dropped once the cue has its own file. tools/sfx_comfy.py makes the
## cue files (same names) and the sound list artifact lists every cue from CUES.

const DIR := "res://sfx/"
## A cue fired again this soon (ms) is dropped, so a wave of cards hit at once sounds once.
const REPEAT_MS := 25

## cue: [borrowed sound, volume dB, borrowed pitch, group, what it is]
const CUES := {
	# Menus
	"ui_hover": ["hover", -16.0, 1.2, "Menus", "The mouse comes over a button"],
	"ui_click": ["tap", -10.0, 1.25, "Menus", "A button is pressed"],
	"ui_back": ["swing", -12.0, 1.3, "Menus", "Back, or a window closed"],
	"ui_tab": ["tap", -11.0, 1.1, "Menus", "A tab or filter is chosen"],
	"ui_toggle_on": ["tap", -11.0, 1.5, "Menus", "A switch is turned on"],
	"ui_toggle_off": ["tap", -11.0, 1.0, "Menus", "A switch is turned off"],
	"ui_dropdown": ["draw", -14.0, 1.4, "Menus", "A drop-down list opens"],
	"ui_select": ["tap", -11.0, 1.35, "Menus", "An item is picked from a drop-down list"],
	"ui_type": ["hover", -18.0, 1.5, "Menus", "A key is typed in a text field"],
	"ui_slider": ["hover", -18.0, 1.0, "Menus", "A slider moves"],
	"volume_test": ["tap", -6.0, 1.0, "Menus", "A volume slider is let go, to hear the new level"],
	"ui_error": ["hit", -12.0, 1.6, "Menus", "That cannot be done (the thing shakes)"],
	"ui_arm": ["tap", -8.0, 0.7, "Menus", "First press of a button that asks to be pressed again"],
	"ui_popup": ["cast", -12.0, 1.5, "Menus", "A question window appears"],
	"ui_quit": ["turn", -8.0, 0.7, "Menus", "Exit the game"],
	"key_bound": ["tap", -8.0, 1.6, "Menus", "A new key is set for an action"],
	"settings_reset": ["cast", -10.0, 0.8, "Menus", "Every setting goes back to its default"],
	"screen_open": ["draw", -12.0, 0.9, "Menus", "A menu screen opens (decks, online, deck editor)"],
	"menu_whoosh": ["swing", -14.0, 1.1, "Menus", "The title menu's options fly in"],

	# Title
	"title_intro": ["turn", -12.0, 0.6, "Title", "The title scene fades up from the dark"],
	"title_logo": ["slam", -10.0, 1.3, "Title", "The game's name lands"],
	"title_start": ["cast", -8.0, 1.0, "Title", "A mode is chosen on the title (online, decks, tutorial)"],

	# Loading
	"loading_in": ["swing", -14.0, 0.7, "Loading", "The loading screen covers everything"],
	"loading_done": ["cast", -12.0, 1.4, "Loading", "The loading card is fully painted"],

	# Decks
	"deck_deal": ["draw", -12.0, 1.2, "Decks", "Deck tiles or card grid dealt onto the screen"],
	"deck_pick": ["tap", -10.0, 1.0, "Decks", "A deck tile is clicked"],
	"deck_open": ["draw", -8.0, 0.9, "Decks", "A deck is opened in the editor"],
	"deck_new": ["cast", -8.0, 1.2, "Decks", "A new empty deck is made"],
	"deck_copy": ["draw", -8.0, 1.1, "Decks", "A deck is copied"],
	"deck_delete": ["die", -8.0, 1.3, "Decks", "A deck is deleted"],
	"deck_set_active": ["land", -8.0, 1.4, "Decks", "The active deck changes"],
	"battle_start": ["slam", -6.0, 1.1, "Decks", "Battle is pressed"],
	"deck_confirm": ["land", -6.0, 1.2, "Decks", "Use this deck (online)"],
	"deck_card_add": ["land", -10.0, 1.5, "Decks", "A card is put into the deck"],
	"deck_card_remove": ["draw", -10.0, 1.4, "Decks", "A card is taken out of the deck"],
	"deck_complete": ["turn", -6.0, 1.3, "Decks", "The deck reaches its full count and can be played"],
	"deck_save": ["land", -6.0, 1.0, "Decks", "Done: back to the decks"],
	"card_hover": ["hover", -18.0, 1.0, "Decks", "A card in the editor grid is pointed at"],
	"card_hover_foil": ["hover", -16.0, 1.4, "Decks", "A foil card in the editor grid is pointed at"],

	# Online
	"online_host": ["cast", -8.0, 0.9, "Online", "Host a game"],
	"online_join": ["cast", -8.0, 1.1, "Online", "Join a game"],
	"net_status": ["tap", -10.0, 1.2, "Online", "The lobby says something new (waiting, connecting)"],
	"net_fail": ["die", -8.0, 1.5, "Online", "Cannot host or join, or the link is lost"],
	"match_found": ["turn", -4.0, 1.2, "Online", "Both players are in: the match begins"],

	# Battle UI
	"your_move": ["tap", -10.0, 1.8, "Battle UI", "The main button lights up: your move again"],
	"end_turn": ["turn", -10.0, 0.8, "Battle UI", "End Turn is pressed"],
	"menu_open": ["draw", -10.0, 1.1, "Battle UI", "The battle menu opens"],
	"menu_close": ["draw", -12.0, 0.9, "Battle UI", "The battle menu closes"],
	"journal_open": ["draw", -11.0, 1.2, "Battle UI", "The game log opens"],
	"journal_close": ["draw", -12.0, 1.0, "Battle UI", "The game log closes"],
	"window_open": ["draw", -11.0, 1.25, "Battle UI", "A list of options opens"],
	"window_tuck": ["swing", -12.0, 1.2, "Battle UI", "The choice window is put aside"],
	"window_untuck": ["swing", -12.0, 0.9, "Battle UI", "The choice window comes back"],
	"viewer_open": ["draw", -9.0, 1.1, "Battle UI", "A deck, Ashes or hand viewer opens"],
	"viewer_close": ["draw", -12.0, 0.85, "Battle UI", "The viewer closes"],
	"picker_open": ["draw", -8.0, 1.0, "Battle UI", "A window to pick cards opens"],
	"pick_on": ["tap", -9.0, 1.3, "Battle UI", "A card in the picker is selected"],
	"pick_off": ["tap", -10.0, 1.0, "Battle UI", "A card in the picker is let go"],
	"pick_clear": ["swing", -12.0, 1.2, "Battle UI", "The whole selection is cleared"],
	"pick_confirm": ["land", -8.0, 1.3, "Battle UI", "The pick is confirmed"],
	"order_place": ["tap", -9.0, 1.4, "Battle UI", "A card is put into the new order"],
	"order_return": ["tap", -10.0, 0.9, "Battle UI", "A card is sent back out of the order"],
	"action_pick": ["tap", -8.0, 1.15, "Battle UI", "An attack or ability is chosen in the action window"],
	"creature_select": ["hover", -8.0, 0.8, "Battle UI", "One of your creatures is clicked: its action window opens"],
	"target_pick": ["tap", -7.0, 1.2, "Battle UI", "A target is clicked"],
	"target_cancel": ["swing", -12.0, 1.2, "Battle UI", "Targeting is cancelled (right-click)"],
	"bench_pick": ["tap", -7.0, 1.0, "Battle UI", "A Reserve creature is picked (to step up or switch in)"],
	"not_allowed": ["hit", -12.0, 1.7, "Battle UI", "A card wiggles: that cannot be done"],

	# Hand
	"hand_hover": ["hover", -14.0, 1.0, "Hand", "A card in hand pops up under the mouse"],
	"card_lift": ["draw", -12.0, 1.4, "Hand", "A card is picked up from the hand"],
	"card_return": ["draw", -12.0, 0.9, "Hand", "A dragged card goes back into the hand"],
	"drag_aim": ["hover", -12.0, 1.2, "Hand", "A creature lights up under the dragged card"],
	"orb_form": ["cast", -13.0, 1.7, "Hand", "The dragged card turns into its orb over a target"],
	"orb_unform": ["cast", -13.0, 1.3, "Hand", "The orb turns back into the card"],

	# Deck
	"card_draw": ["draw", -6.0, 1.0, "Deck", "A card is drawn (either player)"],
	"shuffle_cut": ["draw", -7.0, 0.9, "Deck", "The deck is cut in two to shuffle"],
	"shuffle_riffle": ["tap", -15.0, 1.5, "Deck", "Cards cascade as the deck is shuffled"],
	"shuffle_square": ["land", -9.0, 1.4, "Deck", "The shuffled deck is squared up"],
	"deck_search": ["draw", -8.0, 0.8, "Deck", "The deck opens to search it"],
	"deck_pulse": ["cast", -10.0, 0.9, "Deck", "The deck answers a draw spell"],
	"cards_reveal": ["draw", -4.0, 0.85, "Deck", "Cards are shown to both players"],
	"reveal_to_hand": ["draw", -6.0, 1.0, "Deck", "The shown cards go into the hand"],
	"return_to_deck": ["draw", -10.0, 0.75, "Deck", "A card flies back onto the deck"],
	"scry_done": ["draw", -6.0, 0.8, "Deck", "The top cards are put back in a new order"],
	"mill": ["draw", -8.0, 0.8, "Deck", "The top card of the deck burns to the Ashes"],
	"hand_discard": ["tap", -8.0, 0.9, "Deck", "A card goes from a hand to the Ashes (either player)"],

	# Setup
	"coin_toss": ["tap", -5.0, 1.6, "Setup", "Coins are thrown"],
	"coin_land": ["land", -12.0, 1.9, "Setup", "A coin lands"],
	"coin_bounce": ["land", -16.0, 2.1, "Setup", "A coin bounces"],
	"coin_heads": ["land", -6.0, 1.7, "Setup", "The coins settle: heads"],
	"coin_tails": ["land", -6.0, 1.2, "Setup", "The coins settle: tails"],
	"first_player": ["turn", -6.0, 1.2, "Setup", "Who goes first is shown"],
	"mulligan": ["tap", -6.0, 0.8, "Setup", "Mulligan: no creature in the opening hand"],
	"setup_start": ["turn", -8.0, 0.9, "Setup", "SET UP: place your opening creatures"],
	"sigil_deal": ["draw", -13.0, 1.25, "Setup", "A Sigil leaves the deck"],
	"sigil_set": ["land", -11.0, 1.15, "Setup", "A Sigil lands in its row"],
	"sigil_gleam": ["tap", -12.0, 1.3, "Setup", "A gold gleam runs along the Sigil rows"],
	"setup_flip": ["draw", -8.0, 0.9, "Setup", "The opponent's hidden opening creature turns over"],
	"setup_land": ["land", -6.0, 1.1, "Setup", "It lands face up"],

	# Turns
	"turn_start_you": ["turn", -4.0, 1.0, "Turns", "YOUR TURN"],
	"turn_start_foe": ["turn", -6.0, 0.85, "Turns", "OPPONENT'S TURN"],
	"game_win": ["turn", -2.0, 1.25, "Turns", "VICTORY"],
	"game_lose": ["turn", -2.0, 0.6, "Turns", "DEFEAT"],

	# Play
	"creature_land": ["land", -5.0, 1.0, "Play", "A creature is put on the field"],
	"creature_slam": ["slam", 0.0, 1.0, "Play", "A big (stage 2) creature slams down"],
	"evolve": ["cast", -4.0, 1.0, "Play", "A creature Ascends: the card beneath flashes"],
	"ability_trigger": ["cast", -8.0, 1.4, "Play", "A creature's ability fires as it comes into play"],
	"ability_use": ["cast", -6.0, 1.2, "Play", "An ability is used"],
	"no_effect": ["tap", -10.0, 0.5, "Play", "No effect: a coin failed"],
	"energy_bind": ["tap", -5.0, 1.0, "Play", "A Crystal binds to a creature"],
	"orb_sink": ["cast", -5.0, 1.35, "Play", "The orb dives into the creature"],
	"energy_fetch": ["draw", -4.0, 0.7, "Play", "A Crystal is pulled from the deck"],
	"energy_rekindle": ["tap", -4.0, 1.15, "Play", "A Crystal flies from the Ashes onto a creature"],
	"energy_move": ["tap", -5.0, 1.0, "Play", "A Crystal moves between creatures"],
	"energy_scatter": ["swing", -6.0, 1.2, "Play", "All Crystals are scattered among your creatures"],
	"energy_discard": ["tap", -8.0, 0.9, "Play", "A Crystal goes to the Ashes"],
	"relic_bind": ["tap", -4.0, 0.85, "Play", "A Relic is bound to a creature"],
	"charm_bind": ["tap", -5.0, 1.1, "Play", "A short-lived Tactic is bound to a creature"],
	"charm_expire": ["tap", -12.0, 0.7, "Play", "A bound Tactic runs out and goes to the Ashes"],
	"domain_cast": ["cast", -5.0, 0.9, "Play", "A Domain is played"],
	"domain_land": ["land", -4.0, 0.9, "Play", "The Domain settles over the field"],
	"domain_replaced": ["swing", -10.0, 0.7, "Play", "The old Domain is swept away"],
	"tactic_cast": ["cast", -5.0, 1.0, "Play", "A Tactic is played"],
	"tactic_trigger": ["cast", -7.0, 1.3, "Play", "The Tactic flashes as it takes effect"],
	"deck_call": ["draw", -4.0, 0.7, "Play", "A creature is called from the deck to the Reserve"],
	"revive": ["cast", -6.0, 0.9, "Play", "A creature returns from the Ashes"],
	"transform": ["cast", -4.0, 0.8, "Play", "A creature becomes a copy of another"],
	"devolve": ["cast", -6.0, 0.7, "Play", "An Ascended card is peeled back"],
	"token_vanish": ["tap", -6.0, 0.9, "Play", "A token leaves play"],
	"leave_play": ["swing", -6.0, 0.8, "Play", "A creature leaves play for the hand or deck"],
	"switch_active": ["swing", -8.0, 0.8, "Play", "The Vanguard and a Reserve creature swap places"],
	"retreat_pay": ["tap", -8.0, 0.9, "Play", "A Crystal is paid to withdraw"],
	"promote": ["land", -5.0, 1.0, "Play", "A Reserve creature steps up to the Vanguard"],
	"projectile": ["swing", -10.0, 1.5, "Play", "A spell or ability flies at its target"],

	# Combat
	"attack_declare": ["swing", -12.0, 1.3, "Combat", "The attack's name rises over the attacker"],
	"attack_lunge": ["swing", -6.0, 1.0, "Combat", "The attacker lunges"],
	# An attack's hit sounds of the attacker's Aether type, harder on a Weakness: attack_hit_<type>
	# and attack_hit_weak_<type>. Stone is the element whose id is "neutral"; a Native creature
	# has no Aether and hits with its body.
	"attack_hit_ember": ["hit", -1.0, 1.0, "Combat", "An Ember attack lands"],
	"attack_hit_weak_ember": ["blast", -1.0, 1.0, "Combat", "An Ember attack lands on a Weakness"],
	"attack_hit_tide": ["hit", -1.0, 1.0, "Combat", "A Tide attack lands"],
	"attack_hit_weak_tide": ["blast", -1.0, 1.0, "Combat", "A Tide attack lands on a Weakness"],
	"attack_hit_grove": ["hit", -1.0, 1.0, "Combat", "A Grove attack lands"],
	"attack_hit_weak_grove": ["blast", -1.0, 1.0, "Combat", "A Grove attack lands on a Weakness"],
	"attack_hit_storm": ["hit", -1.0, 1.0, "Combat", "A Storm attack lands"],
	"attack_hit_weak_storm": ["blast", -1.0, 1.0, "Combat", "A Storm attack lands on a Weakness"],
	"attack_hit_void": ["hit", -1.0, 1.0, "Combat", "A Void attack lands"],
	"attack_hit_weak_void": ["blast", -1.0, 1.0, "Combat", "A Void attack lands on a Weakness"],
	"attack_hit_stone": ["hit", -1.0, 1.0, "Combat", "A Stone attack lands"],
	"attack_hit_weak_stone": ["blast", -1.0, 1.0, "Combat", "A Stone attack lands on a Weakness"],
	"attack_hit_native": ["hit", -1.0, 1.0, "Combat", "A Native creature's attack lands (physical, no Aether)"],
	"attack_hit_weak_native": ["blast", -1.0, 1.0, "Combat", "A Native creature's attack lands on a Weakness"],
	"attack_missed": ["swing", -8.0, 1.4, "Combat", "Missed"],
	"blinded": ["swing", -8.0, 0.7, "Combat", "Blinded: the attack fails"],
	"blocked": ["tap", -4.0, 0.6, "Combat", "Blocked: no damage gets through"],
	"resisted": ["hit", -8.0, 1.4, "Combat", "Resisted"],
	"confused_self_hit": ["hit", -3.0, 1.0, "Combat", "A Confused creature hurts itself"],
	"bond_drag": ["die", -6.0, 1.4, "Combat", "Bond: the attacker is dragged down too"],
	"recoil": ["hit", -6.0, 0.8, "Combat", "The attacker hurts itself"],
	"bench_splash": ["hit", -5.0, 1.2, "Combat", "The Reserve is hit"],
	"bench_hit": ["hit", -6.0, 1.3, "Combat", "One Reserve creature is hit"],
	"guarded": ["tap", -6.0, 0.6, "Combat", "Guarded: the Reserve takes no damage"],
	"immune": ["tap", -6.0, 0.6, "Combat", "Immune: the condition does not take"],
	"ping_hit": ["hit", -4.0, 1.0, "Combat", "An ability's small shot hits"],
	"zap_strike": ["blast", -3.0, 1.0, "Combat", "A bolt strikes from the sky"],
	"snipe_hit": ["hit", -4.0, 1.0, "Combat", "A sniped creature is hit"],
	"spell_hit": ["blast", -1.0, 1.0, "Combat", "A damage Tactic hits"],
	"rain_hit": ["blast", -1.0, 0.9, "Combat", "A volley hits every foe"],
	"thorns": ["hit", -6.0, 1.2, "Combat", "Thorns hurt the attacker"],
	"spite": ["hit", -6.0, 0.9, "Combat", "A defeated creature hurts its attacker"],
	"field_sparks": ["blast", -8.0, 1.3, "Combat", "The Domain zaps the attacker"],
	"wound_move": ["tap", -5.0, 1.0, "Combat", "Damage moves from one creature to another"],
	"hex": ["tap", -5.0, 0.8, "Combat", "A hex moves damage onto a foe"],
	"knock_out": ["die", -3.0, 1.0, "Combat", "A creature is defeated and dissolves"],
	"ko_to_ashes": ["land", -12.0, 0.8, "Combat", "The defeated card settles on the Ashes"],

	# Sigils
	"sigil_window": ["draw", -5.0, 0.85, "Sigils", "The Sigil window opens"],
	"sigil_pick": ["hover", -8.0, 1.1, "Sigils", "A Sigil is picked or let go"],
	"sigil_ready": ["tap", -8.0, 1.6, "Sigils", "Enough Sigils are picked: Confirm lights up"],
	"sigil_peek": ["draw", -6.0, 1.15, "Sigils", "A Sigil is turned over to look at"],
	"sigil_break": ["draw", -4.0, 0.85, "Sigils", "A Sigil breaks and its card joins the hand"],

	# Status
	"status_poison": ["tap", -6.0, 0.7, "Status", "Poisoned"],
	"status_burn": ["tap", -6.0, 0.6, "Status", "Burned"],
	"status_asleep": ["tap", -6.0, 0.75, "Status", "Asleep"],
	"status_paralyzed": ["tap", -6.0, 0.65, "Status", "Paralyzed"],
	"status_confused": ["tap", -6.0, 0.8, "Status", "Confused"],
	"poison_tick": ["hit", -8.0, 1.3, "Status", "Poison hurts between turns"],
	"burn_tick": ["hit", -8.0, 0.8, "Status", "Burn hurts between turns"],
	"burn_healed": ["cast", -10.0, 1.6, "Status", "The burn heals"],
	"wake_up": ["cast", -10.0, 1.5, "Status", "The creature wakes up"],
	"paralysis_end": ["tap", -12.0, 1.4, "Status", "Paralysis wears off"],
	"cure": ["cast", -8.0, 1.4, "Status", "Conditions are cured"],
	"heal": ["cast", -8.0, 1.5, "Status", "Damage is healed"],

	# Marks
	"mark_brace": ["tap", -8.0, 0.9, "Marks", "Braced: it takes less damage"],
	"mark_harden": ["tap", -8.0, 0.8, "Marks", "Hardened: small hits are stopped"],
	"mark_veil": ["cast", -8.0, 1.6, "Marks", "Untouchable"],
	"mark_halve": ["tap", -8.0, 0.85, "Marks", "Half damage"],
	"mark_weaken": ["tap", -8.0, 0.6, "Marks", "Weakened"],
	"mark_blind": ["swing", -10.0, 0.6, "Marks", "Blinded"],
	"mark_disarm": ["tap", -8.0, 0.55, "Marks", "Cannot attack"],
	"mark_seal": ["tap", -8.0, 0.6, "Marks", "An attack is locked"],
	"mark_spent": ["tap", -14.0, 0.8, "Marks", "The attack needs to recover"],
	"mark_root": ["tap", -8.0, 0.5, "Marks", "Cannot withdraw"],
	"mark_bond": ["cast", -8.0, 0.7, "Marks", "Bond"],
	"mark_charge": ["cast", -6.0, 1.1, "Marks", "Empowered"],
	"mark_focus": ["cast", -6.0, 1.2, "Marks", "Focused"],
	"mark_spur": ["cast", -6.0, 1.3, "Marks", "Bonus damage"],
	"mark_attune": ["cast", -8.0, 1.0, "Marks", "Attuned"],
	"mark_hush": ["tap", -8.0, 0.45, "Marks", "Ability sealed"],
	"mark_exposed": ["tap", -8.0, 0.7, "Marks", "Exposed: it takes double damage"],
	"mark_reflect": ["cast", -8.0, 0.8, "Marks", "Mirrored: it hits back"],
	"marks_fade": ["swing", -14.0, 1.4, "Marks", "Marks wear off at the end of a turn"],
	"shield_up": ["cast", -6.0, 1.3, "Marks", "A shield rises"],
	"shield_down": ["swing", -12.0, 1.2, "Marks", "The shield fades"],
	"element_shift": ["cast", -8.0, 0.9, "Marks", "The creature takes another element"],
	"weakness_change": ["tap", -8.0, 0.7, "Marks", "The foe's Weakness changes"],
	"resistance_change": ["tap", -8.0, 1.2, "Marks", "The attacker's Resistance changes"],
	"tactics_banned": ["tap", -8.0, 0.5, "Marks", "No Tactics next turn"],
	"mimic": ["cast", -8.0, 1.1, "Marks", "An attack is copied"],

	# Damage counters
	"counters_rise": ["cast", -10.0, 1.1, "Damage counters", "Damage counters grow to be dragged"],
	"counter_lift": ["tap", -8.0, 1.4, "Damage counters", "A damage counter is picked up"],
	"counter_aim": ["hover", -12.0, 1.2, "Damage counters", "A creature lights up under the counter"],
	"counter_drop": ["tap", -5.0, 1.0, "Damage counters", "The counter is dropped on a creature"],
	"counter_return": ["tap", -10.0, 0.8, "Damage counters", "The counter goes back"],
	"counters_done": ["land", -8.0, 1.2, "Damage counters", "Done moving counters"],

	# Tutorial
	"tutorial_line": ["tap", -12.0, 1.4, "Tutorial", "The guide says a new line"],
	"tutorial_next": ["tap", -9.0, 1.2, "Tutorial", "Next"],
}

static var _own := {}
static var _last := {}


## The sound a cue plays now: its own file, else the borrowed one (null if neither loads).
static func stream_of(cue: String) -> AudioStream:
	# Kept on the tree's root rather than in a static, so the sounds are let go with the
	# tree when the game closes.
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	if not tree.root.has_meta("sfx_streams"):
		tree.root.set_meta("sfx_streams", {})
	var cache: Dictionary = tree.root.get_meta("sfx_streams")
	if not cache.has(cue):
		var own := DIR + cue + ".wav"
		_own[cue] = ResourceLoader.exists(own)
		var s: AudioStream = load(own) if _own[cue] else null
		if s == null and CUES.has(cue):
			var base := DIR + String(CUES[cue][0]) + ".wav"
			s = load(base) if ResourceLoader.exists(base) else null
		cache[cue] = s
	return cache[cue]


## True once the cue has a sound file of its own.
static func has_own(cue: String) -> bool:
	stream_of(cue)
	return bool(_own.get(cue, false))


## Play a cue. pitch and db shift it for one call: a rising run of taps, a quieter echo.
static func play(cue: String, pitch := 1.0, db := 0.0) -> void:
	if not CUES.has(cue):
		push_warning("Sfx: no cue %s" % cue)
		return
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return
	var now := Time.get_ticks_msec()
	if now - int(_last.get(cue, -100000)) < REPEAT_MS:
		return
	_last[cue] = now
	var s := stream_of(cue)
	if s == null:
		return
	var c: Array = CUES[cue]
	var pl := AudioStreamPlayer.new()
	pl.stream = s
	pl.bus = Settings.BUS_SFX
	pl.volume_db = float(c[1]) + db
	pl.pitch_scale = (1.0 if has_own(cue) else float(c[2])) * pitch * randf_range(0.96, 1.04)
	tree.root.add_child(pl)
	pl.finished.connect(pl.queue_free)
	# A sound still playing when the game closes is stopped, or the audio server keeps
	# its playback past the end.
	pl.tree_exiting.connect(pl.stop)
	pl.play()
