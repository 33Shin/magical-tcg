# -*- coding: utf-8 -*-
"""The English sentence patterns that every card's rules text is built from.

A card's text is matched as a run of these templates, one after another, separated
by single spaces (tools/l10n/build.py). Each language translates every template once
(tools/l10n/<lang>.json), so the same rule reads the same on every card.

Placeholders (the same name twice in one template must hold the same value):
    {c} {c2}       a card, attack or ability name: stays English in every language
    {n} {n2} {n3}  a number
    {e} {e2}       an element: Ember, Tide, Grove, Storm, Void, Stone (translated)
    {s} {s2}       an Affliction: Asleep, Burned, Confused, Paralyzed, Poisoned
                   (translated)

The words are the game's final vocabulary (design/terms.md). To add a card whose
text matches no template, add a template here and translate it in every language
file; build.py names what is missing.
"""

T = [
    # ── Crystals ─────────────────────────────────────────────────────────────
    ("provides_1", "Provides 1 {e} Aether."),
    ("provides_prism", "Provides {n} Prism Aether."),

    # ── Paying for an attack with crystals ───────────────────────────────────
    ("discard_e_1", "Discard 1 {e} Crystal bound to {c} in order to use this attack."),
    ("discard_e_n", "Discard {n} {e} Crystals bound to {c} in order to use this attack."),
    ("discard_n", "Discard {n} crystals bound to {c} in order to use this attack."),
    ("discard_all", "Discard all crystals bound to {c} in order to use this attack."),
    ("discard_any_mill", "You may discard any number of {e} Crystals bound to {c} when you use this attack. If you do, discard that many cards from the top of your opponent's deck."),

    # ── Damage that counts something ─────────────────────────────────────────
    ("atk_per_counter_self", "This attack does {n} damage plus {n2} more damage for each damage counter on {c}."),
    ("per_counter_self", "Does {n} damage plus {n2} more damage for each damage counter on {c}."),
    ("per_counter_foe", "Does {n} damage plus {n2} more damage for each damage counter on the opposing Vanguard."),
    ("minus_per_counter_self", "Does {n} damage minus {n2} damage for each damage counter on {c}."),
    ("times_counters_self", "Does {n} damage times the number of damage counters on {c}."),
    ("per_crystal_foe", "Does {n} damage plus {n2} more damage for each crystal bound to the opposing Vanguard."),
    ("times_crystals_foe", "Does {n} damage times the number of crystals bound to the opposing Vanguard."),
    ("per_own_reserve", "Does {n} damage plus {n2} more damage for each of your Reserve creatures."),
    ("per_named_in_play", "Does {n} damage plus {n2} more damage for each {c} you have in play."),
    ("per_spare_crystal", "Does {n} damage plus {n2} more damage for each {e} Crystal bound to {c} but not used to pay for this attack's Aether cost. You can't add more than {n3} damage in this way."),
    ("half_hp", "Does damage to the opposing Vanguard equal to half the opposing Vanguard's remaining HP (rounded up to the nearest 10)."),
    ("random_damage_effect", "Does a random amount of damage to the opposing Vanguard and may cause a random effect to the opposing Vanguard."),

    # ── Damage to itself ─────────────────────────────────────────────────────
    ("self_damage", "{c} does {n} damage to itself."),
    ("coin_tails_self_damage", "Flip a coin. If tails, {c} does {n} damage to itself."),

    # ── Coins ────────────────────────────────────────────────────────────────
    ("coins_times", "Flip {n} coins. This attack does {n2} damage times the number of heads."),
    ("coins_until_tails", "Flip a coin until you get tails. This attack does {n} damage times the number of heads."),
    ("coins_per_crystal", "Flip a number of coins equal to the number of crystals bound to {c}. This attack does {n} damage times the number of heads."),
    ("coin_bonus", "Flip a coin. If heads, this attack does {n} damage plus {n2} more damage; if tails, this attack does {n} damage."),
    ("coin_bonus_or_recoil", "Flip a coin. If heads, this attack does {n} damage plus {n2} more damage; if tails, this attack does {n} damage and {c} does {n3} damage to itself."),
    ("coin_tails_nothing", "Flip a coin. If tails, this attack does nothing."),
    ("tails_nothing_at_all", "If tails, this attack does nothing (not even damage)."),
    ("coin_draw", "Flip a coin. If heads, draw a card."),
    ("coin_until_used", "Either way, you can't use this attack again as long as {c} stays in play (even moving {c} to the Reserve won't let you use it again)."),

    # ── Afflictions ──────────────────────────────────────────────────────────
    ("foe_is", "The opposing Vanguard is now {s}."),
    ("coin_foe_is", "Flip a coin. If heads, the opposing Vanguard is now {s}."),
    ("coin_foe_is_both", "Flip a coin. If heads, the opposing Vanguard is now {s} and {s2}."),
    ("coin_foe_is_or", "Flip a coin. If heads, the opposing Vanguard is now {s}; if tails, it is now {s2}."),
    ("strong_poison", "It now takes {n} Poison damage instead of {n2} after each player's turn (even if it was already Poisoned)."),
    ("both_are_after", "Both the opposing Vanguard and {c} are now {s} (after doing damage)."),
    ("self_is_after", "{c} is now {s} (after doing damage)."),
    ("coin_tails_self_is_after", "Flip a coin. If tails, {c} is now {s} (after doing damage)."),
    ("own_vanguard_is", "Your Vanguard is now {s}."),
    ("cure_both", "Your Vanguard and the opposing Vanguard are no longer Asleep, Confused, Paralyzed, or Poisoned."),
    ("cure_own", "Your Vanguard is no longer Asleep, Confused, Paralyzed, or Poisoned."),
    ("immune_afflictions", "{c} can't become Asleep, Confused, Paralyzed, or Poisoned."),
    ("unless_foe_is", "You can't use this attack unless the opposing Vanguard is {s}."),
    ("cleansed_as_ascended", "{c} is no longer Asleep, Confused, Paralyzed, Poisoned, or anything else that might be the result of an attack (just as if you had ascended it)."),
    ("that_cleansed_as_ascended", "That creature is no longer Asleep, Confused, Paralyzed, Poisoned, or anything else that might be the result of an attack (just as if you had ascended it)."),

    # ── Limits on the opposing Vanguard ──────────────────────────────────────
    ("coin_foe_cant_attack_self", "Flip a coin. If heads, the opposing Vanguard can't attack {c} during your opponent's next turn."),
    ("coin_foe_cant_attack", "Flip a coin. If heads, the opposing Vanguard can't attack during your opponent's next turn."),
    ("coin_foe_cant_withdraw", "Flip a coin. If heads, the opposing Vanguard can't withdraw during your opponent's next turn."),
    ("foe_attack_may_fail", "If the opposing Vanguard tries to attack during your opponent's next turn, your opponent flips a coin. If tails, that attack does nothing."),
    ("lock_attack", "Choose 1 of the opposing Vanguard's attacks. That creature can't use that attack during your opponent's next turn."),
    ("moving_ends", "(Moving either creature to the Reserve or ascending it ends this effect.)"),

    # ── Protection ───────────────────────────────────────────────────────────
    ("coin_prevent_all", "Flip a coin. If heads, during your opponent's next turn, prevent all effects of attacks, including damage, done to {c}."),
    ("prevent_all_next", "During your opponent's next turn, prevent all effects of attacks, including damage, done to {c}."),
    ("coin_prevent_damage", "Flip a coin. If heads, prevent all damage done to {c} during your opponent's next turn."),
    ("other_effects_happen", "(Any other effects of attacks still happen.)"),
    ("reduce_attacks_next", "All damage done by attacks to {c} during your opponent's next turn is reduced by {n} (after applying Weakness and Resistance)."),
    ("reduce_all_next", "All damage done to {c} during your opponent's next turn is reduced by {n} (after applying Weakness and Resistance)."),
    ("reduce_from_foe", "If the opposing Vanguard attacks {c} during your opponent's next turn, any damage done by the attack is reduced by {n} (after applying Weakness and Resistance)."),
    ("prevent_small_next", "During your opponent's next turn, whenever {n} or less damage is done to {c} (after applying Weakness and Resistance), prevent that damage."),
    ("prevent_big", "Whenever an attack (including your own) does {n} or more damage to {c} (after applying Weakness and Resistance), prevent that damage."),
    ("halve_always", "Whenever an attack (even your own) does damage to {c} (after applying Weakness and Resistance), that attack only does half the damage to {c} (rounded down to the nearest 10)."),
    ("halve_next", "Whenever an attack does damage to {c} (after applying Weakness and Resistance) during your opponent's next turn, that attack only does half the damage to {c} (rounded down to the nearest 10)."),
    ("coin_prevent_each", "Whenever an attack does anything to {c}, flip a coin. If heads, prevent all effects of that attack, including damage, done to {c}."),
    ("ward_ascended", "Prevent all effects of attacks, including damage, done to {c} by Ascended and Exalted creatures (excluding your own)."),
    ("thorns", "Whenever your opponent's attack damages {c} (even if {c} is defeated), this ability does {n} damage to the attacking creature."),
    ("revenge", "If a creature defeats {c} during your opponent's next turn, defeat that creature."),
    ("mirror_hit", "If {c} was attacked last turn, do the final result of that attack on {c} to the opposing Vanguard."),

    # ── Healing ──────────────────────────────────────────────────────────────
    ("may_heal_1_self", "Unless all damage from this attack is prevented, you may remove 1 damage counter from {c}."),
    ("drain_half", "Remove a number of damage counters from {c} equal to half the damage done to the opposing Vanguard (after applying Weakness and Resistance) (rounded up to the nearest 10)."),
    ("drain_full", "Remove a number of damage counters from {c} equal to the damage done to the opposing Vanguard (after applying Weakness and Resistance)."),
    ("fewer_named_all", "If {c} has fewer damage counters than that, remove all of them."),
    ("fewer_that_all", "If that creature has fewer damage counters than that, remove all of them."),
    ("fewer_the_all", "If the creature has fewer damage counters than that, remove all of them."),
    ("fewer_each_all", "If a creature has fewer damage counters than that, remove all of them from that creature."),
    ("heal_n_self", "Remove {n} damage counter from {c}."),
    ("heal_all_self", "Remove all damage counters from {c}."),
    ("heal_n_own", "Remove {n} damage counters from 1 of your creatures."),
    ("enter_heal_each", "When you put {c} into play, remove {n} damage counters from each of your creatures."),
    ("coin_heal_1_self", "Flip a coin. If heads, remove a damage counter from {c}. This attack can't be used if {c} has no damage counters on it."),
    ("heal_all_own_strip", "Remove all damage counters from all of your own creatures with damage counters on them, then discard all crystals bound to those creatures."),
    ("pay_crystal_heal", "Discard 1 crystal bound to 1 of your own creatures in order to remove {n} damage counters from that creature."),

    # ── Switching and the Reserve ────────────────────────────────────────────
    ("switch_foe_choose", "If your opponent has any Reserve creatures, choose 1 of them and switch it with the opposing Vanguard."),
    ("switch_foe_they", "If your opponent has any Reserve creatures, they choose 1 of them and switch it with the opposing Vanguard."),
    ("coin_switch_foe_they", "Flip a coin. If heads and if your opponent has any Reserve creatures, they choose 1 of them and switch it with the opposing Vanguard."),
    ("switch_foe_their", "If your opponent has any Reserve creatures, choose 1 of them and switch it with their Vanguard."),
    ("switch_foe_tactic", "Choose 1 of your opponent's Reserve creatures and switch it with their Vanguard."),
    ("switch_foe_random", "If your opponent has any Reserve creatures, switch the opposing Vanguard with 1 of them chosen at random."),
    ("damage_before_switch", "(Do the damage before switching the creature.)"),
    ("damage_before_switch_even", "(Do the damage before switching the creature. Switch the creature even if {c} is defeated.)"),
    ("switch_self", "Switch {c} with 1 of your Reserve creatures."),
    ("switch_self_random", "Switch {c} with 1 of your Reserve creatures chosen at random."),
    ("switch_own_tactic", "Switch 1 of your Reserve creatures with your Vanguard."),
    ("reserve_to_vanguard", "Once during your turn (before your attack), if {c} is in your Reserve, you may switch it with your Vanguard."),
    ("withdraw_aid", "As long as {c} is in your Reserve, pay 1 less Aether to withdraw your Vanguard."),

    # ── Damage to the Reserve ────────────────────────────────────────────────
    ("no_wr_reserve", "(Don't apply Weakness and Resistance for Reserve creatures.)"),
    ("no_wr", "(Don't apply Weakness and Resistance.)"),
    ("no_wr_attack", "Don't apply Weakness and Resistance for this attack."),
    ("other_effects_after_wr", "(Any other effects that would happen after applying Weakness and Resistance still happen.)"),
    ("all_reserves", "Does {n} damage to each creature in each player's Reserve."),
    ("own_reserves", "Does {n} damage to each of your own Reserve creatures."),
    ("snipe_choose", "If your opponent has any Reserve creatures, choose 1 of them and this attack does {n} damage to it."),
    ("snipe_n", "Choose {n} of your opponent's Reserve creatures and this attack does {n2} damage to each of them."),
    ("snipe_n_fewer", "If your opponent has fewer than {n} Reserve creatures, do the damage to each of them."),
    ("coin_foe_or_own_reserve", "Flip a coin. If heads, this attack does {n} damage to each of your opponent's Reserve creatures. If tails, this attack does {n} damage to each of your own Reserve creatures."),
    ("same_element_reserve", "If the opposing Vanguard isn't Stone, this attack does {n} damage to each Reserve creature of the same element as the opposing Vanguard (including your own)."),
    ("coin_each_foe_reserve", "For each of your opponent's Reserve creatures, flip a coin. If heads, this attack does {n} damage to that creature."),
    ("tails_recoil", "Then, {c} does {n} damage times the number of tails to itself."),
    ("random_foe", "Does {n} damage to 1 of your opponent's creatures chosen at random."),
    ("random_any", "Choose a creature other than {c} at random. This attack does {n} damage to that creature."),

    # ── Summoning from the deck and the Ashes ────────────────────────────────
    ("call_named", "Search your deck for a Base creature named {c} and put it into your Reserve."),
    ("call_named_or", "Search your deck for a Base creature named {c} or {c2} and put it into your Reserve."),
    ("call_element", "Search your deck for a {e} Base creature card and put it into your Reserve."),
    ("coin_call_random", "Flip a coin. If heads, put a Base creature card chosen at random from your deck into your Reserve."),
    ("attack_reserve_full", "(You can't use this attack if your Reserve is full.)"),
    ("fill_reserves", "Each player fills their Reserve with Base creatures chosen at random from their deck. If a player has fewer Base creatures than that in their deck, they choose all of them. Each player shuffles their deck afterward."),
    ("revive_own", "Put 1 Base creature card from your Ashes into your Reserve. Put damage counters on that creature equal to half its HP (rounded down to the nearest 10)."),
    ("play_reserve_full", "(You can't play {c} if your Reserve is full.)"),
    ("revive_foe", "Choose 1 Base creature card from your opponent's Ashes and put it into their Reserve."),
    ("play_foe_reserve_full", "(You can't play {c} if your opponent's Reserve is full.)"),

    # ── Abilities ────────────────────────────────────────────────────────────
    ("once_use", "Once during your turn (before your attack), you may use this ability."),
    ("blocked_if", "This ability can't be used if {c} is Asleep, Confused, or Paralyzed."),
    ("blocked_if_already", "This ability can't be used if {c} is already Asleep, Confused, or Paralyzed."),
    ("blocked_if_already_attacks", "This ability can't be used if {c} is already Asleep, Confused, or Paralyzed when your opponent attacks."),
    ("stops_while", "This ability stops working while {c} is Asleep, Confused, or Paralyzed."),
    ("attune", "As often as you like during your turn (before your attack), you may make all Aether from crystals bound to {c} count as {e} Aether for the rest of the turn."),
    ("move_crystal", "As often as you like during your turn (before your attack), you may take 1 {e} Crystal bound to 1 of your creatures and bind it to a different one."),
    ("extra_bind", "As often as you like during your turn (before your attack), you may bind 1 {e} Crystal to 1 of your {e} creatures. (This doesn't count as your 1 crystal bind for the turn.)"),
    ("coin_heal_own", "Once during your turn (before your attack), you may flip a coin. If heads, remove 1 damage counter from 1 of your creatures."),
    ("shift_element", "Once during your turn (before your attack), you may change the element of {c} to the element of any other creature in play other than Stone."),
    ("peek", "Once during your turn (before your attack), you may look at one of the following: the top card of either player's deck, a random card from your opponent's hand, or one of either player's Sigils."),
    ("silence", "Ignore all Abilities other than {c}."),
    ("no_ascension", "No more Ascension cards can be played."),
    ("hand_face_up", "Your opponent plays with their hand face up."),
    ("move_counter_own", "As often as you like during your turn (before your attack), you may move 1 damage counter from 1 of your creatures to another as long as you don't defeat that creature."),
    ("move_counter_to_self", "As often as you like during your turn (before your attack), you may move 1 damage counter from 1 of your creatures to {c} as long as you don't defeat {c}."),
    ("move_counter_foe", "Once during your turn (before your attack), you may move 1 damage counter from 1 of your opponent's creatures to another (even if it would defeat the other creature)."),
    ("return_self", "At any time during your turn (before your attack), you may return {c} to your hand."),
    ("discard_bound_to", "(Discard all cards bound to {c}.)"),
    ("return_self_blocked", "This ability can't be used the turn you put {c} into play or if {c} is Asleep, Confused, or Paralyzed."),
    ("enter_crystals", "When you put {c} into play during your turn (not during set-up), put from {n} to {n2} (chosen at random) {e} Crystals from your deck into your hand."),
    ("enter_random_hit", "When you put {c} into play during your turn (not during set-up), do {n} damage to a creature other than {c} chosen at random."),
    ("enter_coin_foe_is", "When you put {c} into play during your turn (not during set-up), flip a coin. If heads, the opposing Vanguard is now {s}."),

    # ── Attacks that change things ───────────────────────────────────────────
    ("double_next", "During your next turn, {c}'s {c2} attack's base damage is doubled."),
    ("copy_attack", "Choose 1 of the opposing Vanguard's attacks. {c} copies that attack except for its Aether cost."),
    ("copy_stays_stone", "(No matter what element the opposing Vanguard is, {c}'s element is still Stone.)"),
    ("bounce_foe", "Unless this attack defeats the opposing Vanguard, return the opposing Vanguard and all cards bound to it to your opponent's hand."),
    ("reweak", "If the opposing Vanguard has a Weakness, you may change it to an element of your choice other than Stone."),
    ("reresist_self", "Change {c}'s Resistance to an element of your choice other than Stone."),
    ("strip_one", "If the opposing Vanguard has any crystals bound to it, choose 1 of them and discard it."),
    ("rebind_random", "Remove all crystals bound to all of your creatures, then bind each of them again at random."),
    ("mimic_rest_of_game", "For the rest of the game, replace {c} with a copy of a Base creature card (other than {c}) chosen at random from your deck."),
    ("attach_from_deck", "Search your deck for a basic Crystal and bind it to 1 of your creatures."),
    ("crystals_from_ashes_hand", "Put up to {n} crystals from your Ashes into your hand."),
    ("crystals_from_ashes_bind", "Choose up to {n} crystals from your Ashes and bind them to {c}."),
    ("tactic_from_ashes", "Put a Tactic from your Ashes into your hand."),
    ("foe_reshuffle_creatures", "If your opponent has any Base creature or Ascension cards in their hand, your opponent shuffles them into their deck. Then, your opponent puts an equal number of Base creature or Ascension cards chosen at random from their deck into their hand. Your opponent shuffles their deck afterward."),
    ("ban_tactics", "Your opponent can't play Tactics during their next turn."),

    # ── Drawing, searching, the deck ─────────────────────────────────────────
    ("shuffle_after", "Shuffle your deck afterward."),
    ("draw_1", "Draw a card."),
    ("draw_n", "Draw {n} cards."),
    ("discard_hand_draw", "Discard your hand, then draw {n} cards."),
    ("foe_hand_reshuffle", "Your opponent shuffles their hand into their deck, then draws {n} cards."),
    ("hand_reshuffle_coin", "Shuffle your hand into your deck. Flip a coin. If heads, draw {n} cards. If tails, draw {n2} card."),
    ("look_own_top", "Look at up to {n} cards from the top of your deck and rearrange them as you like."),
    ("look_either_top", "Look at up to {n} cards from the top of either player's deck and rearrange them as you like."),
    ("coin_ashes_to_top", "Flip a coin. If heads, put a card in your Ashes on top of your deck."),
    ("search_crystal_hand", "Search your deck for a basic Crystal and put it into your hand."),
    ("coin_search_creature", "Flip a coin. If heads, you may search your deck for any Base creature or Ascension card. Show that card to your opponent, then put it into your hand."),
    ("trade_creature", "Trade 1 of the Base creature or Ascension cards in your hand for 1 of the Base creature or Ascension cards from your deck. Show both cards to your opponent."),
    ("trade_for_crystals", "Trade {n} of the other cards in your hand for up to {n2} basic Crystals from your Ashes."),
    ("discard_to_search", "Discard {n} of the other cards from your hand in order to search your deck for any card and put it into your hand."),
    ("discard_to_tactic", "Discard {n} of the other cards from your hand in order to put a Tactic from your Ashes into your hand."),
    ("shuffle_to_draw", "Shuffle {n} of the other cards from your hand into your deck in order to draw a card."),
    ("show_hands_shuffle_tactics", "You and your opponent show each other your hands, then shuffle all the Tactics from your hands into your decks."),

    # ── Tactics on creatures ─────────────────────────────────────────────────
    ("shuffle_reserve_creature", "Choose a creature in your Reserve. Shuffle it and any cards bound to it into your deck."),
    ("return_base_to_hand", "Choose 1 of your creatures in play and return its Base creature card to your hand."),
    ("discard_bound_to_that", "(Discard all cards bound to that card.)"),
    ("skip_to_exalted", "Put an Exalted card from your hand on the matching Base creature. You can only play this card when you would be allowed to ascend that creature anyway."),
    ("strip_stage", "Choose 1 of your own creatures in play and a stage (Ascended or Exalted). Discard all Ascension cards of that stage or higher bound to that creature."),
    ("descend_any", "Choose an Ascended or Exalted creature (yours or your opponent's). Return the highest-stage Ascension card on that creature to its owner's hand."),
    ("strip_foe_one", "Choose 1 crystal bound to 1 of your opponent's creatures and discard it."),
    ("strip_foe_two", "Discard 1 crystal bound to 1 of your own creatures in order to choose 1 of your opponent's creatures and up to 2 crystals bound to it. Discard those crystals."),
    ("relic_spur", "Bind {c} to your Vanguard. At the end of your turn, discard {c}. If this creature's attack does damage to any Vanguard (after applying Weakness and Resistance), the attack does {n} more damage to that Vanguard."),
    ("relic_guard", "Bind {c} to 1 of your creatures. At the end of your opponent's next turn, discard {c}. Damage done to that creature by attacks is reduced by {n} (after applying Weakness and Resistance)."),
    ("decoy", "Play {c} as if it were a Base creature. While in play, {c} counts as a creature (instead of a Tactic). {c} has no attacks, can't withdraw, and can't be Asleep, Confused, Paralyzed, or Poisoned. If {c} is defeated, it doesn't count as a defeated creature."),
    ("discard_anyway", "(Discard it anyway.)"),
    ("decoy_discard", "At any time during your turn before your attack, you may discard {c}."),
    ("decoy_discard_from_play", "At any time during your turn before your attack, you may discard {c} from play."),
    ("use_ability_to", "(Use its Ability to do this.)"),
    ("pell", "{c} wants you to play him as a Base creature, but you can't. A mysterious creature not listed in The Gilded Bestiary. He asks kids around the world, “Who is cuter: Spark Kit or me?”"),
]
