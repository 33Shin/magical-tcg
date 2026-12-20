"""The game's own sounds, made new with ElevenLabs Sound Effects (model v3) instead of
taken from its library: the moments that give the game its character, and the cues the
library had nothing good for. cue: (seconds asked for, prompt). One generation gives four
takes; tools/sfx_el.py reads them from sfx_takes_el/_own/<cue>/ (see docs/making_sounds.md).

The results are sounds, not tunes, where the music plays at the same moment (the title,
VICTORY, DEFEAT): a melody of their own would clash with it.
"""

LOCK = " Storybook fantasy card game sound effect, clean studio recording, starts at once, no background noise, no music bed, no voices."

G = {
    # Title and getting into a game
    "title_intro": (3.0, "A slow soft airy swell of magical dust rising from silence, a gentle breath of wind with faint fine glitter, wondrous and calm, no notes and no melody."),
    "title_logo": (2.0, "Deep warm magical impact as a golden emblem lands: a soft low boom with a bright glittering shimmer tail, no melody."),
    "title_start": (1.5, "Bright rising magical whoosh with sparkling chimes, a journey begins, short cinematic transition."),
    "battle_start": (2.0, "Bold short battle horn call with one deep drum hit, heroic and brief, a duel begins."),
    "match_found": (2.0, "Bright heroic two-note brass fanfare with a crystal shimmer, an opponent has been found, short sting."),
    "deck_complete": (1.5, "Short bright rising three-note crystal chime, a task completed, small and rewarding."),
    # A duel's frame
    "setup_start": (1.5, "A soft drum roll swelling briefly into a warm magical shimmer, getting ready for a duel, short."),
    "first_player": (1.5, "One short bright brass horn call, the first move is announced, brief and noble."),
    "turn_start_you": (1.5, "Warm bright two-note bell chime rising gently, your turn begins, soft short tail."),
    "turn_start_foe": (1.5, "Low warm two-note bell chime falling gently, the opponent's turn begins, soft short tail."),
    "game_win": (3.0, "A triumphant burst of magical light: a quick rising whoosh into a big warm shimmering impact, then glittering golden sparkles raining down. Joyful and grand, no melody, no instruments playing a tune."),
    "game_lose": (3.0, "A magical light going out: a deep muffled low boom, then a slow falling airy whoosh fading into silence. Somber and gentle, no melody, no instruments playing a tune."),
    # Big moments on the table
    "evolve": (1.5, "Rising magical transformation: a swelling shimmer and a bright burst of light as a creature grows stronger, bright and clean."),
    "creature_slam": (1.5, "A heavy magical card slammed onto a wooden table: a deep powerful bass thud with a short rumbling magical shockwave tail."),
    "knock_out": (1.5, "A magical creature dissolving into embers: a soft crackle of sparks fading away with a falling airy whoosh and a low descending tone."),
    "revive": (1.5, "A creature rising again from ashes: a soft ember crackle swelling into a warm bright magical chime."),
    "domain_cast": (1.5, "A vast land spell cast: a deep rising whoosh with a wide shimmering swell, bright and clean."),
    "domain_land": (1.5, "A magical realm settling over a battlefield: a soft deep boom spreading into a wide airy shimmer."),
    "sigil_break": (1.2, "A magical golden seal shattering: a bright glassy break with a rewarding golden sparkle burst, short."),
    # An attack's hit by Aether type (2026-12-20). The Weakness hits were made twice: the user picked from the
    # first round and put those picks on the normal hits (take 5 of each), then asked for bigger ones.
    "attack_hit_ember": (1.0, "A fire attack hits: a punchy impact with a quick roaring burst of flame and a crackle of sparks, short."),
    "attack_hit_weak_ember": (1.6, "A devastating fire strike: a sharp cracking impact, then a massive erupting fireball with a roaring blaze, a deep sub-bass boom and a rumbling shockwave with falling embers. Enormous and overwhelming."),
    "attack_hit_tide": (1.0, "A water attack hits: a punchy impact with a hard splash of water and a quick wet spray, short."),
    "attack_hit_weak_tide": (1.6, "A devastating water strike: a sharp cracking impact, then a colossal tidal wave crashing down, a deep sub-bass watery boom and a rumbling shockwave with heavy spray raining down. Enormous and overwhelming."),
    "attack_hit_grove": (1.0, "A nature attack hits: a punchy woody impact, a thick vine whip crack with a rustle of leaves and snapping twigs, short."),
    "attack_hit_weak_grove": (1.6, "A devastating nature strike: a sharp cracking whip impact, then a colossal ancient tree crashing down, huge trunks splintering, a deep sub-bass earthy boom and a rumbling shockwave with a storm of leaves. Enormous and overwhelming."),
    "attack_hit_storm": (1.0, "A lightning attack hits: a punchy impact with a sharp electric zap and a quick crackle of sparks, short."),
    "attack_hit_weak_storm": (1.6, "A devastating lightning strike: a blinding sharp electric crack, then a colossal thunderclap exploding overhead, a deep sub-bass boom and rolling thunder with crackling arcs of electricity. Enormous and overwhelming."),
    "attack_hit_void": (1.0, "A dark magic attack hits: a punchy impact with a deep hollow dark pulse and a short eerie reversed whoosh, short."),
    "attack_hit_weak_void": (1.6, "A devastating dark magic strike: a sharp cracking impact, then a colossal implosion sucking the air in and bursting out as a dark roaring shockwave, a deep sub-bass boom and a hollow tearing rumble. Enormous and overwhelming."),
    "attack_hit_stone": (1.0, "A rock attack hits: a punchy impact of heavy stone striking stone, a hard crack with a few falling pebbles, short."),
    "attack_hit_weak_stone": (1.6, "A devastating rock strike: a sharp cracking impact, then a colossal boulder shattering a cliff face, a deep sub-bass ground-shaking boom and a rumbling landslide of falling rubble. Enormous and overwhelming."),
    # A Native creature has no Aether: it hits with its body
    "attack_hit_native": (0.8, "A martial arts strike lands: a fast tight whoosh into a hard sharp punch impact, a dry fleshy smack with a solid body thud, like a kung fu film hit. Very short and punchy."),
    "attack_hit_weak_native": (1.5, "A devastating physical blast: a colossal punch landing with explosive force, a sharp bone-cracking impact, then a burst of compressed air blasting outward with a deep sub-bass boom and a short rumbling shockwave. Pure physical force, no magic, no fire. Enormous and overwhelming."),
    # Marks that had no sound of their own
    "mark_hush": (0.8, "A magic seal closing over a creature, silencing it: a soft muffled thump with a quick dull downward shimmer, as if sound is swallowed. Very short and dry."),
    "mark_exposed": (1.0, "A protective ward cracking open: a short glassy crack with a thin bright ringing sting, sharp and vulnerable. Very short and dry."),
    "mark_reflect": (1.0, "A magic mirror shield flashing: a quick bright glassy ping with a short shimmering ricochet. Very short and clean."),
}

# Cues the library has no good sound for (read through, see sfx_takes_el/fit.json): made new
# from the cue's own description in tools/sfx_cue_prompts.py, or from the words here.
REWORD = {
    "attack_declare": "A creature readies its attack: a short fierce rising magical swell with a bright glint at its top.",
    "mark_spent": "A soft low airy puff of breath fading out, like a tired creature breathing out, short.",
    "ui_type": "One tiny soft tap of a quill nib on parchment, a single extremely short tick, dry and close.",
}
# Nothing in the library fits: the new sound leads.
POOR = ["ui_arm", "creature_select", "attack_declare", "blinded", "bench_splash", "paralysis_end",
        "mark_weaken", "mark_disarm", "mark_spent"]
# The library's best is only close, and the sound is the game's own magic: the new sound leads.
MAGIC = ["ability_use", "energy_fetch", "energy_rekindle", "energy_move", "charm_bind", "domain_replaced",
         "deck_call", "projectile", "rain_hit", "wound_move", "burn_healed", "mark_brace", "mark_veil",
         "mark_charge", "mark_focus", "shield_down", "weakness_change", "counters_rise", "orb_unform",
         "sigil_deal", "drag_aim", "counter_aim", "recoil", "resisted", "bench_hit"]
# The library's best is only close, and the sound is a plain one (menus, cards, coins): the
# library's leads and the new sounds are the other choices.
PLAIN = ["ui_back", "ui_toggle_on", "ui_toggle_off", "ui_select", "ui_type", "ui_popup", "key_bound",
         "settings_reset", "menu_whoosh", "deck_pick", "deck_new", "deck_delete", "deck_set_active",
         "deck_confirm", "deck_save", "card_hover_foil", "net_status", "net_fail", "end_turn", "shuffle_cut",
         "shuffle_riffle", "deck_search", "scry_done", "coin_tails", "promote", "ko_to_ashes", "tactics_banned",
         "tutorial_line"]
FIRST = set(G) | set(POOR) | set(MAGIC)
# The library has a good sound for each of these (sfx_takes_el/order.json), but it hands out its
# files at a trickle (about 200, then a few every quarter of an hour): made new meanwhile.
# Once a cue's library sounds are on disk they lead again (`sfx_el.py need`, then `build`).
REST = ["deck_card_add", "deck_card_remove", "card_hover", "online_host", "online_join", "your_move",
        "menu_open", "menu_close", "journal_open", "journal_close", "window_open", "window_tuck",
        "window_untuck", "viewer_open", "viewer_close", "pick_on", "pick_off", "pick_clear",
        "pick_confirm", "order_place", "order_return", "action_pick", "target_pick", "target_cancel",
        "bench_pick", "not_allowed", "hand_hover", "card_lift", "card_return", "orb_form", "card_draw",
        "deck_pulse", "cards_reveal", "reveal_to_hand", "return_to_deck", "mill",
        "hand_discard", "coin_toss", "coin_land", "coin_bounce", "coin_heads",
        "mulligan", "sigil_set", "sigil_gleam", "setup_flip", "setup_land", "creature_land",
        "ability_trigger", "no_effect", "energy_bind", "orb_sink", "energy_scatter", "energy_discard",
        "relic_bind", "charm_expire", "tactic_cast", "tactic_trigger", "transform", "devolve",
        "token_vanish", "leave_play", "switch_active", "retreat_pay", "attack_lunge",
        "attack_missed", "blocked", "confused_self_hit", "bond_drag", "guarded", "immune", "ping_hit",
        "zap_strike", "snipe_hit", "spell_hit", "thorns", "spite", "field_sparks", "hex", "sigil_window",
        "sigil_pick", "sigil_ready", "sigil_peek", "status_poison", "status_burn", "status_asleep",
        "status_paralyzed", "status_confused", "poison_tick", "burn_tick", "wake_up", "cure", "heal",
        "mark_harden", "mark_halve", "mark_blind", "mark_seal", "mark_root", "mark_bond", "mark_spur",
        "mark_attune", "marks_fade", "shield_up", "element_shift", "resistance_change", "mimic",
        "counter_lift", "counter_drop", "counter_return", "counters_done", "tutorial_next"]
# The library's sounds for these are on disk and lead; the new ones are the other choices.
LIB = ["ui_hover", "ui_click", "ui_tab", "ui_dropdown", "ui_slider", "volume_test", "ui_error", "ui_quit",
       "screen_open", "loading_in", "loading_done", "deck_deal", "deck_open", "deck_copy", "picker_open",
       "shuffle_square"]


def _more():
    import math
    from sfx_cue_prompts import P
    for cue in POOR + MAGIC + PLAIN + REST + LIB:
        text, _, keep = P[cue]
        G[cue] = (max(0.5, math.ceil((keep + 0.3) * 10) / 10), REWORD.get(cue, text))


SIGNATURE = list(G)
_more()


def prompt(cue):
    return G[cue][1] + LOCK


if __name__ == "__main__":
    import json, sys
    cues = sys.argv[2:] or list(G)
    json.dump([[c, prompt(c), G[c][0]] for c in cues], open(sys.argv[1], "w", encoding="utf-8"))
    print("%d cues, %.0f s, about %d credits" % (len(cues), sum(G[c][0] for c in cues), sum(G[c][0] for c in cues) * 14))
