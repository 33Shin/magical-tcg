# Card details

Every card with all its details, in collector-number order. Generated from
`data/cards`, `data/expansions.json` and `data/foils.json` by
`python tools/card_details.py`: edit those, not this file. The short list, one
row a card, is [expansions.md](expansions.md).

Weakness doubles damage (×2); Resistance takes −20 off it. Raw Aether can be paid
with any Crystal. Stone's id in the data is `neutral`. Effect lines name the
engine primitive and its numbers ([primitives.md](primitives.md)).

439 cards.

## Contents

- [Core Set — Ember creatures](#core-set--ember-creatures) (17)
- [Core Set — Tide creatures](#core-set--tide-creatures) (31)
- [Core Set — Grove creatures](#core-set--grove-creatures) (40)
- [Core Set — Storm creatures](#core-set--storm-creatures) (23)
- [Core Set — Void creatures](#core-set--void-creatures) (21)
- [Core Set — Stone creatures](#core-set--stone-creatures) (20)
- [Core Set — Native creatures](#core-set--native-creatures) (35)
- [Core Set — Tactics](#core-set--tactics) (30)
- [Core Set — Divine Tactics](#core-set--divine-tactics) (4)
- [Core Set — Energy](#core-set--energy) (7)
- [Darkness Invasion — Ember creatures](#darkness-invasion--ember-creatures) (17)
- [Darkness Invasion — Tide creatures](#darkness-invasion--tide-creatures) (31)
- [Darkness Invasion — Grove creatures](#darkness-invasion--grove-creatures) (36)
- [Darkness Invasion — Storm creatures](#darkness-invasion--storm-creatures) (15)
- [Darkness Invasion — Void creatures](#darkness-invasion--void-creatures) (25)
- [Darkness Invasion — Stone creatures](#darkness-invasion--stone-creatures) (24)
- [Darkness Invasion — Native creatures](#darkness-invasion--native-creatures) (40)
- [Darkness Invasion — Tactics](#darkness-invasion--tactics) (10)
- [Darkness Invasion — Divine Tactics](#darkness-invasion--divine-tactics) (9)
- [Darkness Invasion — Energy](#darkness-invasion--energy) (4)

## Core Set — Ember creatures

### COR 001/228 · Kiln Newt

**Creature** · Ember · Base · **50 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/kiln_newt.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Copperclaw** | 1 Raw | 10 | — | — |
| **Cast a Coal** | 1 Ember + 1 Raw | 30 | Discard 1 Ember Crystal bound to Kiln Newt in order to use this attack. | — |

*The first kiln was built around a sleeping egg. Its descendants still answer the potters’ bells.*

<img src="../art/cards/core/kiln_newt.png" width="160" alt="Kiln Newt">

### COR 002/228 · Cindercrest Drake

**Creature** · Ember · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Kiln Newt |
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/cindercrest_drake.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Crescent Cut** | 3 Raw | 30 | — | — |
| **Furnace Torrent** | 2 Ember + 1 Raw | 50 | Discard 1 Ember Crystal bound to Cindercrest Drake in order to use this attack. | — |

*The first kiln was built around a sleeping egg. Its descendants still answer the potters’ bells.*

<img src="../art/cards/core/cindercrest_drake.png" width="160" alt="Cindercrest Drake">

### COR 003/228 · Crownfire Wyrm

**Creature** · Ember · Exalted · **120 HP**

| | |
|---|---|
| Ascends from | Cindercrest Drake |
| Weakness | Tide (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/crownfire_wyrm.png` |

**Ability: Kiln Consecration** (As often as you like)

> As often as you like during your turn (before your attack), you may make all Aether from crystals bound to Crownfire Wyrm count as Ember Aether for the rest of the turn. This ability can't be used if Crownfire Wyrm is Asleep, Confused, or Paralyzed.

Effect: `attune` elem=ember, repeat=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Crownfire Vortex** | 4 Ember | 100 | Discard 2 crystals bound to Crownfire Wyrm in order to use this attack. | — |

*The first kiln was built around a sleeping egg. Its descendants still answer the potters’ bells.*

<img src="../art/cards/core/crownfire_wyrm.png" width="160" alt="Crownfire Wyrm">

### COR 004/228 · Hearthwick Fox

**Creature** · Ember · Base · **50 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/hearthwick_fox.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Prismatic Discord** | 2 Ember | 10 | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |

*Each flame it tends marks a promise still kept by a household.*

<img src="../art/cards/core/hearthwick_fox.png" width="160" alt="Hearthwick Fox">

### COR 005/228 · Ninewick Vixen • Lv. 32

**Creature** · Ember · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Hearthwick Fox |
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/ninewick_vixen.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Light the False Beacon** | 2 Raw | — | If your opponent has any Reserve creatures, choose 1 of them and switch it with the opposing Vanguard. | `pull` |
| **Crucible Flare** | 4 Ember | 80 | Discard 1 Ember Crystal bound to Ninewick Vixen in order to use this attack. | — |

*Each flame it tends marks a promise still kept by a household.*

<img src="../art/cards/core/ninewick_vixen.png" width="160" alt="Ninewick Vixen • Lv. 32">

### COR 006/228 · Ninewick Vixen • Lv. 35

**Creature** · Ember · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Hearthwick Fox |
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/ninewick_vixen.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Masquerade of Fates** | 2 Ember | — | If your opponent has any Base creature or Ascension cards in their hand, your opponent shuffles them into their deck. Then, your opponent puts an equal number of Base creature or Ascension cards chosen at random from their deck into their hand. Your opponent shuffles their deck afterward. | `foe_unit_shuffle` |
| **Cinder Sarabande** | 3 Ember | — | Flip 8 coins. This attack does 10 damage times the number of heads. | `flip_times` n=8, each=10 |

*Each flame it tends marks a promise still kept by a household.*

<img src="../art/cards/core/ninewick_vixen.png" width="160" alt="Ninewick Vixen • Lv. 35">

### COR 007/228 · Coalback Pup

**Creature** · Ember · Base · **60 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/coalback_pup.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Kindle the Beacon** | 1 Ember + 1 Raw | 20 | — | — |

*It carries the village forge on its back. The brass lantern at its collar stays lit even in rain.*

<img src="../art/cards/core/coalback_pup.png" width="160" alt="Coalback Pup">

### COR 008/228 · Slagmaw Hound • Lv. 34

**Creature** · Ember · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Coalback Pup |
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/slagmaw_hound.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lanternflash Lunge** | 2 Raw | 10 | Flip a coin. If heads, this attack does 10 damage plus 20 more damage; if tails, this attack does 10 damage. | `flip_bonus` n=20 |
| **Wrath of the Forge** | 2 Ember | 40 | Discard 2 Ember Crystals bound to Slagmaw Hound in order to use this attack. This attack does 40 damage plus 10 more damage for each damage counter on Slagmaw Hound. | `per_damage` n=10 |

*It carries the village forge on its back. The brass lantern at its collar stays lit even in rain.*

<img src="../art/cards/core/slagmaw_hound.png" width="160" alt="Slagmaw Hound • Lv. 34">

### COR 009/228 · Slagmaw Hound • Lv. 45

**Creature** · Ember · Ascended · **100 HP**

| | |
|---|---|
| Ascends from | Coalback Pup |
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/slagmaw_hound.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Furnace Torrent** | 2 Ember + 1 Raw | 50 | Discard 1 Ember Crystal bound to Slagmaw Hound in order to use this attack. | — |
| **Topple the Standard** | 2 Ember + 2 Raw | 80 | Slagmaw Hound does 30 damage to itself. | `recoil` n=30 |

*It carries the village forge on its back. The brass lantern at its collar stays lit even in rain.*

<img src="../art/cards/core/slagmaw_hound.png" width="160" alt="Slagmaw Hound • Lv. 45">

### COR 010/228 · Candlehoof Foal

**Creature** · Ember · Base · **40 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/candlehoof_foal.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Shatterstep** | 2 Raw | 20 | — | — |
| **Cinderlash** | 2 Ember | 30 | — | — |

*Its hoofprints burn just long enough for a lost rider to follow them home.*

<img src="../art/cards/core/candlehoof_foal.png" width="160" alt="Candlehoof Foal">

### COR 011/228 · Pyrecrest Courser

**Creature** · Ember · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Candlehoof Foal |
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/pyrecrest_courser.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ring the Flagstones** | 2 Raw | 20 | Flip a coin. If heads, this attack does 20 damage plus 10 more damage; if tails, this attack does 20 damage. | `flip_bonus` n=10 |
| **Quicksilver Step** | 2 Ember + 1 Raw | 30 | Flip a coin. If heads, during your opponent's next turn, prevent all effects of attacks, including damage, done to Pyrecrest Courser. | `veil` flip=heads |

*Its hoofprints burn just long enough for a lost rider to follow them home.*

<img src="../art/cards/core/pyrecrest_courser.png" width="160" alt="Pyrecrest Courser">

### COR 012/228 · Crucible Imp • Lv. 24

**Creature** · Ember · Base · **50 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/crucible_imp.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Furnace Gauntlet** | 2 Ember | 30 | — | — |
| **Furnace Torrent** | 2 Ember + 1 Raw | 50 | Discard 1 Ember Crystal bound to Crucible Imp in order to use this attack. | — |

*Glassblowers trade scraps of ruby glass for a puff of its white-hot breath.*

<img src="../art/cards/core/crucible_imp.png" width="160" alt="Crucible Imp • Lv. 24">

### COR 013/228 · Crucible Imp • Lv. 31

**Creature** · Ember · Base · **70 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/crucible_imp.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Draw the Ash Curtain** | 1 Ember | 10 | If the opposing Vanguard tries to attack during your opponent's next turn, your opponent flips a coin. If tails, that attack does nothing. | `blind` |
| **Sootfall** | 2 Ember | 20 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |

*Glassblowers trade scraps of ruby glass for a puff of its white-hot breath.*

<img src="../art/cards/core/crucible_imp.png" width="160" alt="Crucible Imp • Lv. 31">

### COR 014/228 · Crown of Ash Phoenix Prime • Lv. 35

**Creature** · Ember · Base · **70 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/crown_of_ash_phoenix_prime.png` |
| Other data | prize=2 |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Burn the Archive** | 1 Ember | — | You may discard any number of Ember Crystals bound to Crown of Ash Phoenix Prime when you use this attack. If you do, discard that many cards from the top of your opponent's deck. | `mill` n=discarded, elem=ember |
| **Pinnacle Plunge** | 4 Ember | 80 | Flip a coin. If tails, this attack does nothing. | `flip_fail` |

*Its crown outlasts each fiery passing, waiting in the ashes for another brow.*

<img src="../art/cards/core/crown_of_ash_phoenix_prime.png" width="160" alt="Crown of Ash Phoenix Prime • Lv. 35">

### COR 015/228 · Crown of Ash Phoenix Prime • Lv. 37

**Creature** · Ember · Base · **100 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Phantom |
| Picture | `art/cards/core/crown_of_ash_phoenix_prime.png` |
| Other data | prize=2 |

**Ability: Bequest of Ash** (On summon)

> When you put Crown of Ash Phoenix Prime into play during your turn (not during set-up), put from 1 to 4 (chosen at random) Ember Crystals from your deck into your hand. Shuffle your deck afterward.

Effect: `enter_draw_energy` elem=ember, max=4

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pinnacle Plunge** | 3 Ember | 70 | Flip a coin. If tails, this attack does nothing. | `flip_fail` |

*Its crown outlasts each fiery passing, waiting in the ashes for another brow.*

<img src="../art/cards/core/crown_of_ash_phoenix_prime.png" width="160" alt="Crown of Ash Phoenix Prime • Lv. 37">

### COR 171/228 · Ember Prism Familiar • Lv. 22

**Creature** · Ember · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Prism Kit |
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/ember_prism_familiar.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Runefang** | 3 Raw | 30 | — | — |
| **Reckon the Scars** | 3 Raw | 10 | Does 10 damage plus 10 more damage for each damage counter on Ember Prism Familiar. | `per_damage` n=10 |

*Its amber collar holds the last warmth of a hearth gone cold.*

<img src="../art/cards/core/ember_prism_familiar.png" width="160" alt="Ember Prism Familiar • Lv. 22">

### COR 172/228 · Ember Prism Familiar • Lv. 28

**Creature** · Ember · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Prism Kit |
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/ember_prism_familiar.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lanternflash Lunge** | 2 Raw | 10 | Flip a coin. If heads, this attack does 10 damage plus 20 more damage; if tails, this attack does 10 damage. | `flip_bonus` n=20 |
| **Furnace Torrent** | 2 Ember + 2 Raw | 60 | Discard 1 Ember Crystal bound to Ember Prism Familiar in order to use this attack. | — |

*Its amber collar holds the last warmth of a hearth gone cold.*

<img src="../art/cards/core/ember_prism_familiar.png" width="160" alt="Ember Prism Familiar • Lv. 28">

## Core Set — Tide creatures

### COR 016/228 · Brassbell Page

**Creature** · Tide · Base · **40 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/brassbell_page.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pearl Snare** | 1 Tide | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Close the Brass Shutters** | 1 Tide + 1 Raw | — | Flip a coin. If heads, prevent all damage done to Brassbell Page during your opponent's next turn. (Any other effects of attacks still happen.) | `shield` flip=heads |

*In the sunken quarter, divers signal through brass helmets. A third peal means the admiral has opened the floodgates.*

<img src="../art/cards/core/brassbell_page.png" width="160" alt="Brassbell Page">

### COR 017/228 · Fathom Diver

**Creature** · Tide · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Brassbell Page |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/fathom_diver.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Close the Brass Shutters** | 1 Tide + 1 Raw | — | Flip a coin. If heads, prevent all damage done to Fathom Diver during your opponent's next turn. (Any other effects of attacks still happen.) | `shield` flip=heads |
| **Runefang** | 1 Tide + 2 Raw | 40 | — | — |

*In the sunken quarter, divers signal through brass helmets. A third peal means the admiral has opened the floodgates.*

<img src="../art/cards/core/fathom_diver.png" width="160" alt="Fathom Diver">

### COR 018/228 · Admiral of the Drowned Bells

**Creature** · Tide · Exalted · **100 HP**

| | |
|---|---|
| Ascends from | Fathom Diver |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Rare, Relic, Phantom, Gilt |
| Picture | `art/cards/core/admiral_of_the_drowned_bells.png` |

**Ability: Admiral’s Raincall** (Always on)

> As often as you like during your turn (before your attack), you may bind 1 Tide Crystal to 1 of your Tide creatures. (This doesn't count as your 1 crystal bind for the turn.) This ability can't be used if Admiral of the Drowned Bells is Asleep, Confused, or Paralyzed.

Effect: `fuel` elem=tide

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Open the Sluice** | 3 Tide | 40 | Does 40 damage plus 10 more damage for each Tide Crystal bound to Admiral of the Drowned Bells but not used to pay for this attack's Aether cost. You can't add more than 20 damage in this way. | `extra_energy` n=10, elem=tide, max=2 |

*In the sunken quarter, divers signal through brass helmets. A third peal means the admiral has opened the floodgates.*

<img src="../art/cards/core/admiral_of_the_drowned_bells.png" width="160" alt="Admiral of the Drowned Bells">

### COR 019/228 · Wellwater Novice

**Creature** · Tide · Base · **50 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/wellwater_novice.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Chime of Dissonance** | 1 Void | — | Your opponent can't play Tactics during their next turn. | `ban_tactics` |
| **Silverclaw Flurry** | 1 Tide | — | Flip 3 coins. This attack does 10 damage times the number of heads. | `flip_times` n=3, each=10 |

*The order listens for answers by lowering a silver cup into a sealed well.*

<img src="../art/cards/core/wellwater_novice.png" width="160" alt="Wellwater Novice">

### COR 020/228 · Cistern Diviner

**Creature** · Tide · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Wellwater Novice |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/cistern_diviner.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Violet Interdict** | 1 Void | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Horizon Lance** | 2 Tide + 1 Raw | 20 | If the opposing Vanguard has any crystals bound to it, choose 1 of them and discard it. | `discard_foe` n=1 |

*The order listens for answers by lowering a silver cup into a sealed well.*

<img src="../art/cards/core/cistern_diviner.png" width="160" alt="Cistern Diviner">

### COR 021/228 · Ripple Mote

**Creature** · Tide · Base · **40 HP**

| | |
|---|---|
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/ripple_mote.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Sluice Bolt** | 1 Tide | 10 | Does 10 damage plus 10 more damage for each Tide Crystal bound to Ripple Mote but not used to pay for this attack's Aether cost. You can't add more than 20 damage in this way. | `extra_energy` n=10, elem=tide, max=2 |

*A spiral appears in still water wherever the current court is about to convene.*

<img src="../art/cards/core/ripple_mote.png" width="160" alt="Ripple Mote">

### COR 022/228 · Eddy Warden

**Creature** · Tide · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Ripple Mote |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/eddy_warden.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Seal of Forgetting** | 2 Tide | — | Choose 1 of the opposing Vanguard's attacks. That creature can't use that attack during your opponent's next turn. | `seal` choose=true |
| **Twofold Rebuke** | 2 Tide + 1 Raw | — | Flip 2 coins. This attack does 30 damage times the number of heads. | `flip_times` n=2, each=30 |

*A spiral appears in still water wherever the current court is about to convene.*

<img src="../art/cards/core/eddy_warden.png" width="160" alt="Eddy Warden">

### COR 023/228 · Maelstrom Regent

**Creature** · Tide · Exalted · **90 HP**

| | |
|---|---|
| Ascends from | Eddy Warden |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/maelstrom_regent.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Sluice Bolt** | 2 Tide + 1 Raw | 30 | Does 30 damage plus 10 more damage for each Tide Crystal bound to Maelstrom Regent but not used to pay for this attack's Aether cost. You can't add more than 20 damage in this way. | `extra_energy` n=10, elem=tide, max=2 |
| **Drowned Stairwell** | 2 Tide + 2 Raw | 40 | If the opposing Vanguard has any crystals bound to it, choose 1 of them and discard it. | `discard_foe` n=1 |

*A spiral appears in still water wherever the current court is about to convene.*

<img src="../art/cards/core/maelstrom_regent.png" width="160" alt="Maelstrom Regent">

### COR 024/228 · Tideglass Polyp

**Creature** · Tide · Base · **30 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/core/tideglass_polyp.png` |

**Ability: Slip the Lantern Ring** (Once a turn)

> At any time during your turn (before your attack), you may return Tideglass Polyp to your hand. (Discard all cards bound to Tideglass Polyp.) This ability can't be used the turn you put Tideglass Polyp into play or if Tideglass Polyp is Asleep, Confused, or Paralyzed.

Effect: `recall` not_fresh=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Vitriol Drop** | 1 Tide | 10 | — | — |

*A curtain of luminous threads guards the divers’ way into the deep archive.*

<img src="../art/cards/core/tideglass_polyp.png" width="160" alt="Tideglass Polyp">

### COR 025/228 · Abyssal Veilkeeper

**Creature** · Tide · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Tideglass Polyp |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/abyssal_veilkeeper.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Belfry Dissonance** | 1 Tide | — | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |
| **Veilthread Prick** | 2 Tide | 10 | The opposing Vanguard is now Poisoned. | `status` s=poison |

*A curtain of luminous threads guards the divers’ way into the deep archive.*

<img src="../art/cards/core/abyssal_veilkeeper.png" width="160" alt="Abyssal Veilkeeper">

### COR 026/228 · Rimewhisker Pup

**Creature** · Tide · Base · **60 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/rimewhisker_pup.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Battering Crown** | 1 Tide | 10 | — | — |

*Under the ice its song follows the old roads swallowed by the sea.*

<img src="../art/cards/core/rimewhisker_pup.png" width="160" alt="Rimewhisker Pup">

### COR 027/228 · Glacier Selkie

**Creature** · Tide · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Rimewhisker Pup |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/glacier_selkie.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Polar Ribbon** | 2 Tide + 1 Raw | 50 | — | — |
| **Glacier Needle** | 2 Tide + 2 Raw | 30 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*Under the ice its song follows the old roads swallowed by the sea.*

<img src="../art/cards/core/glacier_selkie.png" width="160" alt="Glacier Selkie">

### COR 028/228 · Pearl Latch

**Creature** · Tide · Base · **30 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/pearl_latch.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Belfry Dissonance** | 1 Tide | — | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |
| **Bar the Pearl Gate** | 1 Tide | — | Flip a coin. If heads, prevent all damage done to Pearl Latch during your opponent's next turn. (Any other effects of attacks still happen.) | `shield` flip=heads |

*Pearl fishers know the click of a living gate closing on the tide.*

<img src="../art/cards/core/pearl_latch.png" width="160" alt="Pearl Latch">

### COR 029/228 · Portcullis Clam

**Creature** · Tide · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Pearl Latch |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/portcullis_clam.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Seal the Gate** | 2 Tide | 30 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. If tails, this attack does nothing (not even damage). | `either` heads=[{"op": "status", "s": "paralyzed"}], tails=[{"op": "fail"}] |
| **Thorn Battery** | 2 Tide | — | Flip 2 coins. This attack does 30 damage times the number of heads. | `flip_times` n=2, each=30 |

*Pearl fishers know the click of a living gate closing on the tide.*

<img src="../art/cards/core/portcullis_clam.png" width="160" alt="Portcullis Clam">

### COR 030/228 · Keyclaw Hatchling

**Creature** · Tide · Base · **50 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/keyclaw_hatchling.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ring the Kin Bell** | 1 Tide | — | Search your deck for a Base creature named Keyclaw Hatchling and put it into your Reserve. Shuffle your deck afterward. (You can't use this attack if your Reserve is full.) | `call` names=["Keyclaw Hatchling"] |
| **Blacksmith’s Clasp** | 1 Tide + 1 Raw | 20 | — | — |

*A locksmith at the harbor pays handsomely for its discarded claws.*

<img src="../art/cards/core/keyclaw_hatchling.png" width="160" alt="Keyclaw Hatchling">

### COR 031/228 · Lockbreaker Crab

**Creature** · Tide · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Keyclaw Hatchling |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/lockbreaker_crab.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Last Wick Lashing** | 1 Tide | — | Does 10 damage times the number of damage counters on Lockbreaker Crab. | `per_damage` n=10 |
| **Harbor Maul** | 2 Tide + 1 Raw | 40 | — | — |

*A locksmith at the harbor pays handsomely for its discarded claws.*

<img src="../art/cards/core/lockbreaker_crab.png" width="160" alt="Lockbreaker Crab">

### COR 032/228 · Brinequill Fry

**Creature** · Tide · Base · **40 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/core/brinequill_fry.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Draw the Ash Curtain** | 1 Tide | 10 | If the opposing Vanguard tries to attack during your opponent's next turn, your opponent flips a coin. If tails, that attack does nothing. | `blind` |

*Its shed spines serve as pens for charts that must be written underwater.*

<img src="../art/cards/core/brinequill_fry.png" width="160" alt="Brinequill Fry">

### COR 033/228 · Reef Quillwyrm

**Creature** · Tide · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Brinequill Fry |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/reef_quillwyrm.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Sluice Bolt** | 1 Tide + 1 Raw | 20 | Does 20 damage plus 10 more damage for each Tide Crystal bound to Reef Quillwyrm but not used to pay for this attack's Aether cost. You can't add more than 20 damage in this way. | `extra_energy` n=10, elem=tide, max=2 |
| **Quicksilver Step** | 1 Tide + 2 Raw | 20 | Flip a coin. If heads, during your opponent's next turn, prevent all effects of attacks, including damage, done to Reef Quillwyrm. | `veil` flip=heads |

*Its shed spines serve as pens for charts that must be written underwater.*

<img src="../art/cards/core/reef_quillwyrm.png" width="160" alt="Reef Quillwyrm">

### COR 034/228 · Giltfin Fry

**Creature** · Tide · Base · **40 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/core/giltfin_fry.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Herald’s Charge** | 1 Tide | 10 | — | — |

*It wears a circlet of trapped air that no tide can wash away.*

<img src="../art/cards/core/giltfin_fry.png" width="160" alt="Giltfin Fry">

### COR 035/228 · Crownfin Marquis

**Creature** · Tide · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Giltfin Fry |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/crownfin_marquis.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Herald’s Charge** | 1 Tide | 10 | — | — |
| **Cascade of Bells** | 1 Tide + 1 Raw | 30 | — | — |

*It wears a circlet of trapped air that no tide can wash away.*

<img src="../art/cards/core/crownfin_marquis.png" width="160" alt="Crownfin Marquis">

### COR 036/228 · Compass Shard

**Creature** · Tide · Base · **40 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/compass_shard.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ribbon Snap** | 1 Tide | 20 | — | — |

*Its facets turn toward a star that appears on no sailor’s chart.*

<img src="../art/cards/core/compass_shard.png" width="160" alt="Compass Shard">

### COR 037/228 · Astral Wayfinder

**Creature** · Tide · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Compass Shard |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/astral_wayfinder.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Renew the Ward** | 2 Tide | — | Discard 1 Tide Crystal bound to Astral Wayfinder in order to use this attack. Remove all damage counters from Astral Wayfinder. | `heal_self` all=true |
| **Still the Pole Star** | 1 Tide + 2 Raw | 20 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*Its facets turn toward a star that appears on no sailor’s chart.*

<img src="../art/cards/core/astral_wayfinder.png" width="160" alt="Astral Wayfinder">

### COR 038/228 · Brinecurl Larva

**Creature** · Tide · Base · **30 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/brinecurl_larva.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gatehouse Rush** | 1 Raw | 10 | — | — |
| **Last Wick Lashing** | 1 Tide | — | Does 10 damage times the number of damage counters on Brinecurl Larva. | `per_damage` n=10 |

*On the ninth wave the sea lights up from below, tracing turquoise runes across a mantle of midnight blue.*

<img src="../art/cards/core/brinecurl_larva.png" width="160" alt="Brinecurl Larva">

### COR 039/228 · Ninth Wave Kraken Prime

**Creature** · Tide · Ascended · **100 HP**

| | |
|---|---|
| Ascends from | Brinecurl Larva |
| Weakness | Grove (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/ninth_wave_kraken_prime.png` |
| Other data | prize=2 |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wyrm’s Grievance** | 3 Tide | 50 | — | — |
| **Pearlstring Volley** | 4 Tide | 40 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*On the ninth wave the sea lights up from below, tracing turquoise runes across a mantle of midnight blue.*

<img src="../art/cards/core/ninth_wave_kraken_prime.png" width="160" alt="Ninth Wave Kraken Prime">

### COR 040/228 · Ferryback Familiar

**Creature** · Tide · Base · **80 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/ferryback_familiar.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Sluice Bolt** | 1 Tide | 10 | Does 10 damage plus 10 more damage for each Tide Crystal bound to Ferryback Familiar but not used to pay for this attack's Aether cost. You can't add more than 20 damage in this way. | `extra_energy` n=10, elem=tide, max=2 |
| **Prismatic Discord** | 2 Tide | 10 | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |

*A brass lamp at its prow shows stranded travelers the safe channel.*

<img src="../art/cards/core/ferryback_familiar.png" width="160" alt="Ferryback Familiar">

### COR 041/228 · Hoarfrost Swan Prime • Lv. 35

**Creature** · Tide · Base · **70 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/hoarfrost_swan_prime.png` |
| Other data | prize=2 |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Rimebound Breath** | 3 Tide | 30 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Whiteout Canticle** | 4 Tide | 10 | Flip a coin. If heads, this attack does 10 damage to each of your opponent's Reserve creatures. If tails, this attack does 10 damage to each of your own Reserve creatures. (Don't apply Weakness and Resistance for Reserve creatures.) | `either` heads=[{"op": "bench", "n": 10}], tails=[{"op": "bench", "n": 10, "who": "own"}] |

*Its pinions cast the stained-glass blue of a winter chapel over the lake.*

<img src="../art/cards/core/hoarfrost_swan_prime.png" width="160" alt="Hoarfrost Swan Prime • Lv. 35">

### COR 042/228 · Hoarfrost Swan Prime • Lv. 37

**Creature** · Tide · Base · **100 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Phantom |
| Picture | `art/cards/core/hoarfrost_swan_prime.png` |
| Other data | prize=2 |

**Ability: First Frost Edict** (On summon)

> When you put Hoarfrost Swan Prime into play during your turn (not during set-up), flip a coin. If heads, the opposing Vanguard is now Paralyzed.

Effect: `status` s=paralyzed, flip=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Chapel Frost** | 3 Tide | — | Does 40 damage to 1 of your opponent's creatures chosen at random. Don't apply Weakness and Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) | `zap` n=40, who=foe |

*Its pinions cast the stained-glass blue of a winter chapel over the lake.*

<img src="../art/cards/core/hoarfrost_swan_prime.png" width="160" alt="Hoarfrost Swan Prime • Lv. 37">

### COR 175/228 · Tide Prism Familiar • Lv. 29

**Creature** · Tide · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Prism Kit |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/tide_prism_familiar.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Center the Facet** | 1 Raw | — | During your next turn, Tide Prism Familiar's Runefang attack's base damage is doubled. | `charge` mult=2 |
| **Runefang** | 3 Raw | 30 | — | — |

*In the tide pools its collar and the water become a single sheet of blue.*

<img src="../art/cards/core/tide_prism_familiar.png" width="160" alt="Tide Prism Familiar • Lv. 29">

### COR 176/228 · Tide Prism Familiar • Lv. 42

**Creature** · Tide · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Prism Kit |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/tide_prism_familiar.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lanternflash Lunge** | 2 Raw | 10 | Flip a coin. If heads, this attack does 10 damage plus 20 more damage; if tails, this attack does 10 damage. | `flip_bonus` n=20 |
| **Sluice Bolt** | 2 Tide + 1 Raw | 30 | Does 30 damage plus 10 more damage for each Tide Crystal bound to Tide Prism Familiar but not used to pay for this attack's Aether cost. You can't add more than 20 damage in this way. | `extra_energy` n=10, elem=tide, max=2 |

*In the tide pools its collar and the water become a single sheet of blue.*

<img src="../art/cards/core/tide_prism_familiar.png" width="160" alt="Tide Prism Familiar • Lv. 42">

### COR 186/228 · Spiral Reliquary Snail

**Creature** · Tide · Ascended · **40 HP**

| | |
|---|---|
| Ascends from | Sealed Amber Fossil |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/spiral_reliquary_snail.png` |

**Ability: Read the Spiral** (Always on)

> Your opponent plays with their hand face up. This ability stops working while Spiral Reliquary Snail is Asleep, Confused, or Paralyzed.

Effect: `face_up`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Sluice Bolt** | 1 Tide | 10 | Does 10 damage plus 10 more damage for each Tide Crystal bound to Spiral Reliquary Snail but not used to pay for this attack's Aether cost. You can't add more than 20 damage in this way. | `extra_energy` n=10, elem=tide, max=2 |

*The spiral in its shell records a tide older than the moon.*

<img src="../art/cards/core/spiral_reliquary_snail.png" width="160" alt="Spiral Reliquary Snail">

### COR 187/228 · First-Tide Oracle

**Creature** · Tide · Exalted · **70 HP**

| | |
|---|---|
| Ascends from | Spiral Reliquary Snail |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/first-tide_oracle.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Sluice Bolt** | 1 Tide + 1 Raw | 20 | Does 20 damage plus 10 more damage for each Tide Crystal bound to First-Tide Oracle but not used to pay for this attack's Aether cost. You can't add more than 20 damage in this way. | `extra_energy` n=10, elem=tide, max=2 |
| **Thorn Battery** | 2 Tide | — | Flip 2 coins. This attack does 30 damage times the number of heads. | `flip_times` n=2, each=30 |

*The spiral in its shell records a tide older than the moon.*

<img src="../art/cards/core/first-tide_oracle.png" width="160" alt="First-Tide Oracle">

## Core Set — Grove creatures

### COR 043/228 · Acorn Fawn

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/acorn_fawn.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Taproot Tithe** | 2 Grove | 20 | Unless all damage from this attack is prevented, you may remove 1 damage counter from Acorn Fawn. | `heal_self` n=10, if_dealt=true, may=true |

*A lantern hangs from each new tine. Foresters date the oldest roads by the rings of light beneath them.*

<img src="../art/cards/core/acorn_fawn.png" width="160" alt="Acorn Fawn">

### COR 044/228 · Amberhart Guardian

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Acorn Fawn |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/amberhart_guardian.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Living Briar Lash** | 1 Grove + 2 Raw | 30 | — | — |
| **Widow’s Pollen** | 3 Grove | 20 | The opposing Vanguard is now Poisoned. | `status` s=poison |

*A lantern hangs from each new tine. Foresters date the oldest roads by the rings of light beneath them.*

<img src="../art/cards/core/amberhart_guardian.png" width="160" alt="Amberhart Guardian">

### COR 045/228 · Thousand-Ring Stag Prime • Lv. 64

**Creature** · Grove · Exalted · **100 HP**

| | |
|---|---|
| Ascends from | Amberhart Guardian |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/thousand-ring_stag_prime.png` |
| Other data | prize=2 |

**Ability: Noon Benediction** (Once a turn)

> Once during your turn (before your attack), you may use this ability. Your Vanguard and the opposing Vanguard are no longer Asleep, Confused, Paralyzed, or Poisoned. This ability can't be used if Thousand-Ring Stag Prime is Asleep, Confused, or Paralyzed.

Effect: `cure_all` who=active

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Empty the Wellspring** | 4 Grove | 40 | Remove a number of damage counters from Thousand-Ring Stag Prime equal to half the damage done to the opposing Vanguard (after applying Weakness and Resistance) (rounded up to the nearest 10). If Thousand-Ring Stag Prime has fewer damage counters than that, remove all of them. | `drain` half=true |

*A lantern hangs from each new tine. Foresters date the oldest roads by the rings of light beneath them.*

<img src="../art/cards/core/thousand-ring_stag_prime.png" width="160" alt="Thousand-Ring Stag Prime • Lv. 64">

### COR 046/228 · Thousand-Ring Stag Prime • Lv. 67

**Creature** · Grove · Exalted · **100 HP**

| | |
|---|---|
| Ascends from | Amberhart Guardian |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/thousand-ring_stag_prime.png` |
| Other data | prize=2 |

**Ability: Walk the Rootways** (As often as you like)

> As often as you like during your turn (before your attack), you may take 1 Grove Crystal bound to 1 of your creatures and bind it to a different one. This ability can't be used if Thousand-Ring Stag Prime is Asleep, Confused, or Paralyzed.

Effect: `move_energy` elem=grove, repeat=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Solstice Lance** | 4 Grove | 60 | — | — |

*A lantern hangs from each new tine. Foresters date the oldest roads by the rings of light beneath them.*

<img src="../art/cards/core/thousand-ring_stag_prime.png" width="160" alt="Thousand-Ring Stag Prime • Lv. 67">

### COR 047/228 · Silk Wick

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/silk_wick.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gossamer Binding** | 1 Grove | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*Silk spinners leave empty lanterns in the windows; by morning their wicks have woven wings.*

<img src="../art/cards/core/silk_wick.png" width="160" alt="Silk Wick">

### COR 048/228 · Lantern Chrysalis

**Creature** · Grove · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Silk Wick |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/lantern_chrysalis.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Temper the Husk** | 2 Raw | — | Flip a coin. If heads, prevent all damage done to Lantern Chrysalis during your opponent's next turn. (Any other effects of attacks still happen.) | `shield` flip=heads |
| **Stilling Pollen** | 2 Grove | 20 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*Silk spinners leave empty lanterns in the windows; by morning their wicks have woven wings.*

<img src="../art/cards/core/lantern_chrysalis.png" width="160" alt="Lantern Chrysalis">

### COR 049/228 · Moonveil Seraph

**Creature** · Grove · Exalted · **70 HP**

| | |
|---|---|
| Ascends from | Lantern Chrysalis |
| Weakness | Ember (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/moonveil_seraph.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pennant Squall** | 2 Raw | 20 | If your opponent has any Reserve creatures, they choose 1 of them and switch it with the opposing Vanguard. (Do the damage before switching the creature.) | `switch_foe` |
| **Empty the Wellspring** | 4 Grove | 40 | Remove a number of damage counters from Moonveil Seraph equal to half the damage done to the opposing Vanguard (after applying Weakness and Resistance) (rounded up to the nearest 10). If Moonveil Seraph has fewer damage counters than that, remove all of them. | `drain` half=true |

*Silk spinners leave empty lanterns in the windows; by morning their wicks have woven wings.*

<img src="../art/cards/core/moonveil_seraph.png" width="160" alt="Moonveil Seraph">

### COR 050/228 · Briar Grub

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/briar_grub.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Belladonna Thorn** | 1 Grove | 10 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |

*Pilgrims bind these thorn cases with gold thread. Nothing cuts the thread from the outside.*

<img src="../art/cards/core/briar_grub.png" width="160" alt="Briar Grub">

### COR 051/228 · Thorn Reliquary

**Creature** · Grove · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Briar Grub |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/thorn_reliquary.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Temper the Husk** | 2 Raw | — | Flip a coin. If heads, prevent all damage done to Thorn Reliquary during your opponent's next turn. (Any other effects of attacks still happen.) | `shield` flip=heads |
| **Widow’s Pollen** | 2 Grove | 20 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |

*Pilgrims bind these thorn cases with gold thread. Nothing cuts the thread from the outside.*

<img src="../art/cards/core/thorn_reliquary.png" width="160" alt="Thorn Reliquary">

### COR 052/228 · Saint of a Thousand Barbs

**Creature** · Grove · Exalted · **80 HP**

| | |
|---|---|
| Ascends from | Thorn Reliquary |
| Weakness | Ember (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/saint_of_a_thousand_barbs.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Paired Thorn Lances** | 3 Raw | — | Flip 2 coins. This attack does 30 damage times the number of heads. | `flip_times` n=2, each=30 |
| **Belladonna Thorn** | 3 Grove | 40 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |

*Pilgrims bind these thorn cases with gold thread. Nothing cuts the thread from the outside.*

<img src="../art/cards/core/saint_of_a_thousand_barbs.png" width="160" alt="Saint of a Thousand Barbs">

### COR 053/228 · Ribbon Asp

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/ribbon_asp.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Distillate of Nightshade** | 1 Grove | — | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |
| **Coil of Silk** | 1 Grove + 1 Raw | 20 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*Its scales repeat the forbidden pattern on the last empress’s funeral robe.*

<img src="../art/cards/core/ribbon_asp.png" width="160" alt="Ribbon Asp">

### COR 054/228 · Brocade Basilisk

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Ribbon Asp |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/brocade_basilisk.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Midnight Toll** | 1 Grove | 10 | Flip a coin. If heads and if your opponent has any Reserve creatures, they choose 1 of them and switch it with the opposing Vanguard. (Do the damage before switching the creature.) | `switch_foe` flip=heads |
| **Adder’s Seal** | 2 Grove + 1 Raw | 20 | The opposing Vanguard is now Poisoned. | `status` s=poison |

*Its scales repeat the forbidden pattern on the last empress’s funeral robe.*

<img src="../art/cards/core/brocade_basilisk.png" width="160" alt="Brocade Basilisk">

### COR 055/228 · Rose Briarling

**Creature** · Grove · Base · **60 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/rose_briarling.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Silverclaw Flurry** | 1 Grove | — | Flip 3 coins. This attack does 10 damage times the number of heads. | `flip_times` n=3, each=10 |
| **Ring the Kin Bell** | 2 Grove | — | Search your deck for a Base creature named Rose Briarling or Blackthorn Briarling and put it into your Reserve. Shuffle your deck afterward. (You can't use this attack if your Reserve is full.) | `call` names=["Rose Briarling", "Blackthorn Briarling"] |

*At the western gate the oath is sworn on a thorn that has never drawn blood.*

<img src="../art/cards/core/rose_briarling.png" width="160" alt="Rose Briarling">

### COR 056/228 · Roseguard Duelist

**Creature** · Grove · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Rose Briarling |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/roseguard_duelist.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Belfry Dissonance** | 1 Grove | — | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |
| **Twin Heel Sigil** | 1 Grove + 2 Raw | — | Flip 2 coins. This attack does 30 damage times the number of heads. | `flip_times` n=2, each=30 |

*At the western gate the oath is sworn on a thorn that has never drawn blood.*

<img src="../art/cards/core/roseguard_duelist.png" width="160" alt="Roseguard Duelist">

### COR 057/228 · Queen of the Rose Gate

**Creature** · Grove · Exalted · **90 HP**

| | |
|---|---|
| Ascends from | Roseguard Duelist |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/queen_of_the_rose_gate.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Oath of the Thorn King** | 1 Grove + 1 Raw | 20 | Does 20 damage plus 20 more damage for each King of the Thorn March you have in play. | `per_named` n=20 |
| **Titan’s Signet** | 2 Grove + 2 Raw | 50 | — | — |

*At the western gate the oath is sworn on a thorn that has never drawn blood.*

<img src="../art/cards/core/queen_of_the_rose_gate.png" width="160" alt="Queen of the Rose Gate">

### COR 058/228 · Blackthorn Briarling

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/blackthorn_briarling.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Risk the Thorn** | 1 Grove | 30 | Flip a coin. If tails, this attack does nothing. | `flip_fail` |

*The eastern gate opens only to a crown cut fresh from living blackthorn.*

<img src="../art/cards/core/blackthorn_briarling.png" width="160" alt="Blackthorn Briarling">

### COR 059/228 · Blackthorn Cavalier

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Blackthorn Briarling |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/blackthorn_cavalier.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Twin Heel Sigil** | 1 Grove + 2 Raw | — | Flip 2 coins. This attack does 30 damage times the number of heads. | `flip_times` n=2, each=30 |
| **Spiral Lance** | 2 Grove + 2 Raw | 50 | — | — |

*The eastern gate opens only to a crown cut fresh from living blackthorn.*

<img src="../art/cards/core/blackthorn_cavalier.png" width="160" alt="Blackthorn Cavalier">

### COR 060/228 · King of the Thorn March

**Creature** · Grove · Exalted · **90 HP**

| | |
|---|---|
| Ascends from | Blackthorn Cavalier |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Rare, Relic, Phantom, Gilt |
| Picture | `art/cards/core/king_of_the_thorn_march.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Rattle the Chains** | 1 Grove + 2 Raw | 30 | Flip a coin. If heads, this attack does 30 damage plus 10 more damage; if tails, this attack does 30 damage and King of the Thorn March does 10 damage to itself. | `either` heads=[{"op": "plus", "n": 10}], tails=[{"op": "recoil", "n": 10}] |
| **Venom of the Thorn Throne** | 3 Grove | 20 | The opposing Vanguard is now Poisoned. It now takes 20 Poison damage instead of 10 after each player's turn (even if it was already Poisoned). | `status` s=poison, n=20 |

*The eastern gate opens only to a crown cut fresh from living blackthorn.*

<img src="../art/cards/core/king_of_the_thorn_march.png" width="160" alt="King of the Thorn March">

### COR 061/228 · Belfry Pip

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/core/belfry_pip.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Belfry Dissonance** | 2 Raw | — | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |
| **Crimson Tithe** | 1 Grove + 1 Raw | 10 | Remove a number of damage counters from Belfry Pip equal to the damage done to the opposing Vanguard (after applying Weakness and Resistance). If Belfry Pip has fewer damage counters than that, remove all of them. | `drain` |

*Under the bell tower, echoes cling to its wings like drops of rain.*

<img src="../art/cards/core/belfry_pip.png" width="160" alt="Belfry Pip">

### COR 062/228 · Gloamwing Reaver

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Belfry Pip |
| Weakness | Void (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/gloamwing_reaver.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Mantle Sweep** | 3 Raw | 30 | — | — |
| **Crimson Tithe** | 2 Grove + 1 Raw | 20 | Remove a number of damage counters from Gloamwing Reaver equal to the damage done to the opposing Vanguard (after applying Weakness and Resistance). If Gloamwing Reaver has fewer damage counters than that, remove all of them. | `drain` |

*Under the bell tower, echoes cling to its wings like drops of rain.*

<img src="../art/cards/core/gloamwing_reaver.png" width="160" alt="Gloamwing Reaver">

### COR 063/228 · Rose Ink Novice

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/rose_ink_novice.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Stilling Pollen** | 1 Grove | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Summon the Seedlings** | 2 Grove | — | Search your deck for a Base creature named Rose Ink Novice and put it into your Reserve. Shuffle your deck afterward. (You can't use this attack if your Reserve is full.) | `call` names=["Rose Ink Novice"] |

*In the garden school a spell is planted, never spoken. A master can make a dead cane flower.*

<img src="../art/cards/core/rose_ink_novice.png" width="160" alt="Rose Ink Novice">

### COR 064/228 · Thornweaver

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Rose Ink Novice |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/thornweaver.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Widow’s Pollen** | 1 Grove | — | The opposing Vanguard is now Poisoned. | `status` s=poison |
| **Reek of the Black Chapel** | 2 Grove | 20 | Both the opposing Vanguard and Thornweaver are now Confused (after doing damage). | `status` s=confused; `status` s=confused, who=self |

*In the garden school a spell is planted, never spoken. A master can make a dead cane flower.*

<img src="../art/cards/core/thornweaver.png" width="160" alt="Thornweaver">

### COR 065/228 · Sylvara

**Creature** · Grove · Exalted · **80 HP**

| | |
|---|---|
| Ascends from | Thornweaver |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/sylvara.png` |

**Ability: Stitch of Mercy** (Once a turn)

> Once during your turn (before your attack), you may flip a coin. If heads, remove 1 damage counter from 1 of your creatures. This ability can't be used if Sylvara is Asleep, Confused, or Paralyzed.

Effect: `heal` n=10, flip=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Waltz of the Rose Court** | 3 Grove | — | Flip 3 coins. This attack does 40 damage times the number of heads. Sylvara is now Confused (after doing damage). | `flip_times` n=3, each=40; `status` s=confused, who=self |

*In the garden school a spell is planted, never spoken. A master can make a dead cane flower.*

<img src="../art/cards/core/sylvara.png" width="160" alt="Sylvara">

### COR 066/228 · Sporelight Mite

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/sporelight_mite.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Copperclaw** | 2 Raw | 20 | — | — |
| **Dust of Deep Sleep** | 2 Grove | — | The opposing Vanguard is now Asleep. | `status` s=asleep |

*The lanterns on its back share one root with every mushroom in the vault.*

<img src="../art/cards/core/sporelight_mite.png" width="160" alt="Sporelight Mite">

### COR 067/228 · Mycelium Knight

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Sporelight Mite |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/mycelium_knight.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Dust of Deep Sleep** | 2 Grove | — | The opposing Vanguard is now Asleep. | `status` s=asleep |
| **Crescent Cut** | 3 Raw | 30 | — | — |

*The lanterns on its back share one root with every mushroom in the vault.*

<img src="../art/cards/core/mycelium_knight.png" width="160" alt="Mycelium Knight">

### COR 068/228 · Inkmoth

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/inkmoth.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Stilling Pollen** | 1 Grove | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Crimson Tithe** | 1 Grove + 1 Raw | 10 | Remove a number of damage counters from Inkmoth equal to the damage done to the opposing Vanguard (after applying Weakness and Resistance). If Inkmoth has fewer damage counters than that, remove all of them. | `drain` |

*Scribes leave their inkwells uncorked for the velvet wings that dust the margins purple.*

<img src="../art/cards/core/inkmoth.png" width="160" alt="Inkmoth">

### COR 069/228 · Quillwing Enchanter

**Creature** · Grove · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Inkmoth |
| Weakness | Ember (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/quillwing_enchanter.png` |

**Ability: Turn the Prism** (Once a turn)

> Once during your turn (before your attack), you may change the element of Quillwing Enchanter to the element of any other creature in play other than Stone. This ability can't be used if Quillwing Enchanter is Asleep, Confused, or Paralyzed.

Effect: `shift_elem`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Poisoner’s Pigment** | 2 Grove | 10 | Flip a coin. If heads, the opposing Vanguard is now Confused and Poisoned. | `either` heads=[{"op": "status", "s": "confused"}, {"op": "status", "s": "poison"}], tails=[] |

*Scribes leave their inkwells uncorked for the velvet wings that dust the margins purple.*

<img src="../art/cards/core/quillwing_enchanter.png" width="160" alt="Quillwing Enchanter">

### COR 070/228 · Pitcher Sprig

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/pitcher_sprig.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Living Briar Lash** | 1 Grove | 10 | — | — |
| **Ring the Kin Bell** | 1 Grove | — | Search your deck for a Base creature named Pitcher Sprig and put it into your Reserve. Shuffle your deck afterward. (You can't use this attack if your Reserve is full.) | `call` names=["Pitcher Sprig"] |

*Golden cups grow along the abbey wall. Guests are warned never to drink from one that tilts toward them.*

<img src="../art/cards/core/pitcher_sprig.png" width="160" alt="Pitcher Sprig">

### COR 071/228 · Goblet Creeper

**Creature** · Grove · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Pitcher Sprig |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/goblet_creeper.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Widow’s Pollen** | 1 Grove | 10 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |
| **Leaves of Green Glass** | 2 Grove | 30 | — | — |

*Golden cups grow along the abbey wall. Guests are warned never to drink from one that tilts toward them.*

<img src="../art/cards/core/goblet_creeper.png" width="160" alt="Goblet Creeper">

### COR 072/228 · Banquet Maw

**Creature** · Grove · Exalted · **80 HP**

| | |
|---|---|
| Ascends from | Goblet Creeper |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/banquet_maw.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Light the False Beacon** | 1 Grove | — | If your opponent has any Reserve creatures, choose 1 of them and switch it with their Vanguard. | `pull` |
| **Vitriol Drop** | 2 Grove | 20 | Flip a coin. If heads, the opposing Vanguard can't withdraw during your opponent's next turn. | `root` flip=heads |

*Golden cups grow along the abbey wall. Guests are warned never to drink from one that tilts toward them.*

<img src="../art/cards/core/banquet_maw.png" width="160" alt="Banquet Maw">

### COR 073/228 · Gutterwax Ooze

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/gutterwax_ooze.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pitch of the Undercroft** | 1 Raw | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Fold into a Facet** | 1 Grove | — | All damage done by attacks to Gutterwax Ooze during your opponent's next turn is reduced by 20 (after applying Weakness and Resistance). | `brace` n=20 |

*The wax beneath the chapel floor remembers every candle offered above it.*

<img src="../art/cards/core/gutterwax_ooze.png" width="160" alt="Gutterwax Ooze">

### COR 074/228 · Blackwax Abbot

**Creature** · Grove · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Gutterwax Ooze |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/blackwax_abbot.png` |

**Ability: Incense of Silence** (Always on)

> Ignore all Abilities other than Incense of Silence. This ability stops working while Blackwax Abbot is Asleep, Confused, or Paralyzed.

Effect: `silence`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Black Chalice** | 3 Grove | 30 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |

*The wax beneath the chapel floor remembers every candle offered above it.*

<img src="../art/cards/core/blackwax_abbot.png" width="160" alt="Blackwax Abbot">

### COR 075/228 · Acorn Council

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/acorn_council.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Swing the Dreamweight** | 1 Void | — | The opposing Vanguard is now Asleep. | `status` s=asleep |
| **Taproot Tithe** | 2 Grove | 20 | Unless all damage from this attack is prevented, you may remove 1 damage counter from Acorn Council. | `heal_self` n=10, if_dealt=true, may=true |

*Each acorn speaks in a different voice. Agreement sounds like leaves in rain.*

<img src="../art/cards/core/acorn_council.png" width="160" alt="Acorn Council">

### COR 076/228 · Council Oak

**Creature** · Grove · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Acorn Council |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/council_oak.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Through the Keyhole** | 1 Void | — | Switch Council Oak with 1 of your Reserve creatures. | `switch_self` |
| **Burst of the Acorn Council** | 1 Raw | — | Flip a number of coins equal to the number of crystals bound to Council Oak. This attack does 20 damage times the number of heads. | `flip_times` n=attached, each=20 |

*Each acorn speaks in a different voice. Agreement sounds like leaves in rain.*

<img src="../art/cards/core/council_oak.png" width="160" alt="Council Oak">

### COR 077/228 · Soot Bladder

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon, Rare, Sigil |
| Picture | `art/cards/core/soot_bladder.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Censer Miasma** | 2 Grove | 10 | Flip a coin. If heads, the opposing Vanguard is now Poisoned; if tails, it is now Confused. | `status_either` heads=poison, tails=confused |

*Chimney sweeps recognize its hiding place by the sweetness of the smoke.*

<img src="../art/cards/core/soot_bladder.png" width="160" alt="Soot Bladder">

### COR 078/228 · Twin Flue Fiend

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Soot Bladder |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/twin_flue_fiend.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Sootfall** | 2 Grove | 20 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |
| **Shatter the Vessel** | 2 Grove + 1 Raw | 60 | Does 10 damage to each creature in each player's Reserve. (Don't apply Weakness and Resistance for Reserve creatures.) Twin Flue Fiend does 60 damage to itself. | `bench` n=10, who=all; `recoil` n=60 |

*Chimney sweeps recognize its hiding place by the sweetness of the smoke.*

<img src="../art/cards/core/twin_flue_fiend.png" width="160" alt="Twin Flue Fiend">

### COR 079/228 · Knotvine Tangle • Lv. 8

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/knotvine_tangle.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gilded Fetters** | 1 Grove + 1 Raw | 20 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Widow’s Pollen** | 3 Grove | 20 | The opposing Vanguard is now Poisoned. | `status` s=poison |

*Its vines begin in different gardens but end in the same impossible knot.*

<img src="../art/cards/core/knotvine_tangle.png" width="160" alt="Knotvine Tangle • Lv. 8">

### COR 080/228 · Knotvine Tangle • Lv. 12

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/knotvine_tangle.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Stilling Pollen** | 1 Grove | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Nightshade Lash** | 2 Grove + 1 Raw | 10 | The opposing Vanguard is now Poisoned. | `status` s=poison |

*Its vines begin in different gardens but end in the same impossible knot.*

<img src="../art/cards/core/knotvine_tangle.png" width="160" alt="Knotvine Tangle • Lv. 12">

### COR 081/228 · Crescent Mantid

**Creature** · Grove · Base · **70 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/core/crescent_mantid.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Rite of Crossed Crescents** | 1 Grove | — | During your next turn, Crescent Mantid's Crescent Cut attack's base damage is doubled. | `charge` mult=2 |
| **Crescent Cut** | 3 Raw | 30 | — | — |

*Gardeners hang silver crescents on the hedge to mark the paths it may prune.*

<img src="../art/cards/core/crescent_mantid.png" width="160" alt="Crescent Mantid">

### COR 082/228 · Visehorn Scarab

**Creature** · Grove · Base · **60 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/visehorn_scarab.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Blacksmith’s Clasp** | 2 Grove | 20 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Fall of the Portcullis** | 2 Grove + 2 Raw | 50 | — | — |

*Its antlers close with the measured precision of a jeweler’s vise.*

<img src="../art/cards/core/visehorn_scarab.png" width="160" alt="Visehorn Scarab">

## Core Set — Storm creatures

### COR 083/228 · Spark Kit • Lv. 12

**Creature** · Storm · Base · **40 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/spark_kit.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wicktooth Cut** | 1 Raw | 10 | — | — |
| **Stormglass Recoil** | 1 Storm + 1 Raw | 30 | Flip a coin. If tails, Spark Kit does 10 damage to itself. | `flip_recoil` n=10 |

*Couriers follow the blue sparks caught in its whiskers when fog hides the road.*

<img src="../art/cards/core/spark_kit.png" width="160" alt="Spark Kit • Lv. 12">

### COR 084/228 · Spark Kit • Lv. 14

**Creature** · Storm · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/spark_kit.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wicklight Arc** | 2 Storm | 10 | If your opponent has any Reserve creatures, choose 1 of them and this attack does 10 damage to it. (Don't apply Weakness and Resistance for Reserve creatures.) | `snipe` n=10 |

*Couriers follow the blue sparks caught in its whiskers when fog hides the road.*

<img src="../art/cards/core/spark_kit.png" width="160" alt="Spark Kit • Lv. 14">

### COR 085/228 · Spark Kit • Lv. 16

**Creature** · Storm · Base · **60 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/spark_kit.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wardhound’s Warning** | 1 Raw | — | If the opposing Vanguard attacks Spark Kit during your opponent's next turn, any damage done by the attack is reduced by 10 (after applying Weakness and Resistance). (Moving either creature to the Reserve or ascending it ends this effect.) | `brace` n=10 |
| **Lanternbolt** | 2 Storm | 20 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*Couriers follow the blue sparks caught in its whiskers when fog hides the road.*

<img src="../art/cards/core/spark_kit.png" width="160" alt="Spark Kit • Lv. 16">

### COR 086/228 · Spark Kit • Echo • Lv. 16

**Creature** · Storm · Base · **60 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/spark_kit_echo.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wardhound’s Warning** | 1 Raw | — | If the opposing Vanguard attacks Spark Kit during your opponent's next turn, any damage done by the attack is reduced by 10 (after applying Weakness and Resistance). (Moving either creature to the Reserve or ascending it ends this effect.) | `brace` n=10 |
| **Lanternbolt** | 2 Storm | 20 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*Couriers follow the blue sparks caught in its whiskers when fog hides the road.*

<img src="../art/cards/core/spark_kit_echo.png" width="160" alt="Spark Kit • Echo • Lv. 16">

### COR 087/228 · Stormruff Sentinel • Lv. 40

**Creature** · Storm · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Spark Kit • Echo • Lv. 16 |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/stormruff_sentinel.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Quicksilver Step** | 1 Storm + 2 Raw | 20 | Flip a coin. If heads, during your opponent's next turn, prevent all effects of attacks, including damage, done to Stormruff Sentinel. | `veil` flip=heads |
| **Anvilcloud Judgment** | 3 Storm + 1 Raw | 60 | Flip a coin. If tails, Stormruff Sentinel does 30 damage to itself. | `flip_recoil` n=30 |

*Couriers follow the blue sparks caught in its whiskers when fog hides the road.*

<img src="../art/cards/core/stormruff_sentinel.png" width="160" alt="Stormruff Sentinel • Lv. 40">

### COR 088/228 · Stormruff Sentinel • Lv. 45

**Creature** · Storm · Ascended · **90 HP**

| | |
|---|---|
| Ascends from | Spark Kit • Echo • Lv. 16 |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/stormruff_sentinel.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ringing Cataclysm** | 4 Storm | 10 | Choose 3 of your opponent's Reserve creatures and this attack does 10 damage to each of them. (Don't apply Weakness and Resistance for Reserve creatures.) If your opponent has fewer than 3 Reserve creatures, do the damage to each of them. | `snipe` n=10, count=3 |

*Couriers follow the blue sparks caught in its whiskers when fog hides the road.*

<img src="../art/cards/core/stormruff_sentinel.png" width="160" alt="Stormruff Sentinel • Lv. 45">

### COR 089/228 · Kitebound Spark Kit

**Creature** · Storm · Base · **40 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/kitebound_spark_kit.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lanternbolt** | 1 Storm | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Ride the High Draft** | 3 Raw | 30 | Flip a coin. If heads, during your opponent's next turn, prevent all effects of attacks, including damage, done to Kitebound Spark Kit. If tails, this attack does nothing (not even damage). | `either` heads=[{"op": "veil"}], tails=[{"op": "fail"}] |

*A kite of beaten gold carries the smallest courier above the storm.*

<img src="../art/cards/core/kitebound_spark_kit.png" width="160" alt="Kitebound Spark Kit">

### COR 090/228 · Waveborne Spark Kit • Lv. 13

**Creature** · Storm · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/waveborne_spark_kit.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ride the Ninth Wave** | 2 Tide | 30 | — | — |

*Reef pilots lash a sliver of driftglass beneath its paws before the tide turns.*

<img src="../art/cards/core/waveborne_spark_kit.png" width="160" alt="Waveborne Spark Kit • Lv. 13">

### COR 091/228 · Waveborne Spark Kit • Echo • Lv. 13

**Creature** · Storm · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/waveborne_spark_kit_echo.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ride the Ninth Wave** | 2 Tide | 30 | — | — |

*Reef pilots lash a sliver of driftglass beneath its paws before the tide turns.*

<img src="../art/cards/core/waveborne_spark_kit_echo.png" width="160" alt="Waveborne Spark Kit • Echo • Lv. 13">

### COR 092/228 · Lodestone Mote • Lv. 13

**Creature** · Storm · Base · **40 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/lodestone_mote.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Blue Arc Binding** | 1 Storm | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Shatter the Vessel** | 1 Storm + 1 Raw | 40 | Does 10 damage to each creature in each player's Reserve. (Don't apply Weakness and Resistance for Reserve creatures.) Lodestone Mote does 40 damage to itself. | `bench` n=10, who=all; `recoil` n=40 |

*When the observatory clock loses a minute, the motes gather to put it back.*

<img src="../art/cards/core/lodestone_mote.png" width="160" alt="Lodestone Mote • Lv. 13">

### COR 093/228 · Lodestone Mote • Lv. 15

**Creature** · Storm · Base · **40 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/lodestone_mote.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gatehouse Rush** | 1 Raw | 10 | — | — |
| **Orrery Unbound** | 1 Storm + 1 Raw | — | Remove all crystals bound to all of your creatures, then bind each of them again at random. | `reattach_random` |

*When the observatory clock loses a minute, the motes gather to put it back.*

<img src="../art/cards/core/lodestone_mote.png" width="160" alt="Lodestone Mote • Lv. 15">

### COR 094/228 · Orrery Swarm • Lv. 28

**Creature** · Storm · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Lodestone Mote • Lv. 15 |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/orrery_swarm.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Blue Arc Binding** | 2 Storm + 1 Raw | 30 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Shatter the Vessel** | 2 Storm + 2 Raw | 80 | Does 20 damage to each creature in each player's Reserve. (Don't apply Weakness and Resistance for Reserve creatures.) Orrery Swarm does 80 damage to itself. | `bench` n=20, who=all; `recoil` n=80 |

*When the observatory clock loses a minute, the motes gather to put it back.*

<img src="../art/cards/core/orrery_swarm.png" width="160" alt="Orrery Swarm • Lv. 28">

### COR 095/228 · Orrery Swarm • Lv. 35

**Creature** · Storm · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Lodestone Mote • Lv. 15 |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/orrery_swarm.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Resonant Fracture** | 1 Storm + 1 Raw | 20 | Don't apply Weakness and Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) | `pierce` |
| **Shatter the Vessel** | 4 Storm | 100 | Does 20 damage to each creature in each player's Reserve. (Don't apply Weakness and Resistance for Reserve creatures.) Orrery Swarm does 100 damage to itself. | `bench` n=20, who=all; `recoil` n=100 |

*When the observatory clock loses a minute, the motes gather to put it back.*

<img src="../art/cards/core/orrery_swarm.png" width="160" alt="Orrery Swarm • Lv. 35">

### COR 096/228 · Sparkglass Bead

**Creature** · Storm · Base · **40 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/sparkglass_bead.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gatehouse Rush** | 1 Raw | 10 | — | — |

*The storm abbey hangs its censers on silk; an iron chain would ring the bells too soon.*

<img src="../art/cards/core/sparkglass_bead.png" width="160" alt="Sparkglass Bead">

### COR 097/228 · Thunder Censer • Lv. 35

**Creature** · Storm · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Sparkglass Bead |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/thunder_censer.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Resonant Fracture** | 2 Storm | 30 | Don't apply Weakness and Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) | `pierce` |
| **Lodestone Conduit** | 3 Storm | — | Search your deck for a basic Crystal and bind it to 1 of your creatures. Shuffle your deck afterward. | `attach_from_deck` what=energy |

*The storm abbey hangs its censers on silk; an iron chain would ring the bells too soon.*

<img src="../art/cards/core/thunder_censer.png" width="160" alt="Thunder Censer • Lv. 35">

### COR 098/228 · Thunder Censer • Lv. 42

**Creature** · Storm · Ascended · **90 HP**

| | |
|---|---|
| Ascends from | Sparkglass Bead |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/thunder_censer.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gatehouse Rush** | 2 Raw | 20 | — | — |
| **Arc of Seven Bells** | 3 Storm | 20 | If the opposing Vanguard isn't Stone, this attack does 10 damage to each Reserve creature of the same element as the opposing Vanguard (including your own). | `bench` n=10, elem=defender, who=all |

*The storm abbey hangs its censers on silk; an iron chain would ring the bells too soon.*

<img src="../art/cards/core/thunder_censer.png" width="160" alt="Thunder Censer • Lv. 42">

### COR 099/228 · Tesla Lynx Kit • Lv. 20

**Creature** · Storm · Base · **60 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/tesla_lynx_kit.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Curtain of Mica** | 1 Storm | — | Whenever an attack does damage to Tesla Lynx Kit (after applying Weakness and Resistance) during your opponent's next turn, that attack only does half the damage to Tesla Lynx Kit (rounded down to the nearest 10). (Any other effects of attacks still happen.) | `halve_turn` |
| **Lanternflash Lunge** | 2 Raw | 10 | Flip a coin. If heads, this attack does 10 damage plus 20 more damage; if tails, this attack does 10 damage. | `flip_bonus` n=20 |

*Gold fittings on its harness draw stray lightning away from the bell tower.*

<img src="../art/cards/core/tesla_lynx_kit.png" width="160" alt="Tesla Lynx Kit • Lv. 20">

### COR 100/228 · Tesla Lynx Kit • Lv. 35

**Creature** · Storm · Base · **70 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/tesla_lynx_kit.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lanternbolt** | 1 Storm | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Cloudsmith’s Fist** | 1 Storm + 1 Raw | 30 | Flip a coin. If heads, this attack does 30 damage plus 10 more damage; if tails, this attack does 30 damage and Tesla Lynx Kit does 10 damage to itself. | `either` heads=[{"op": "plus", "n": 10}], tails=[{"op": "recoil", "n": 10}] |

*Gold fittings on its harness draw stray lightning away from the bell tower.*

<img src="../art/cards/core/tesla_lynx_kit.png" width="160" alt="Tesla Lynx Kit • Lv. 35">

### COR 101/228 · Anvilcloud Roc Prime • Lv. 40

**Creature** · Storm · Base · **80 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/anvilcloud_roc_prime.png` |
| Other data | prize=2 |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Storm over the Aerie** | 4 Storm | 40 | For each of your opponent's Reserve creatures, flip a coin. If heads, this attack does 20 damage to that creature. (Don't apply Weakness and Resistance for Reserve creatures.) Then, Anvilcloud Roc Prime does 10 damage times the number of tails to itself. | `per_foe_bench_flip` n=20, recoil=10 |

*Lightning runs from its gold pauldrons into the lanterns hung beneath its wings.*

<img src="../art/cards/core/anvilcloud_roc_prime.png" width="160" alt="Anvilcloud Roc Prime • Lv. 40">

### COR 102/228 · Anvilcloud Roc Prime • Lv. 64

**Creature** · Storm · Base · **90 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/anvilcloud_roc_prime.png` |
| Other data | prize=2 |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Anvilcloud Judgment** | 3 Storm + 1 Raw | 60 | Flip a coin. If tails, Anvilcloud Roc Prime does 30 damage to itself. | `flip_recoil` n=30 |
| **Empty the Stormvault** | 4 Storm | 100 | Discard all crystals bound to Anvilcloud Roc Prime in order to use this attack. | — |

*Lightning runs from its gold pauldrons into the lanterns hung beneath its wings.*

<img src="../art/cards/core/anvilcloud_roc_prime.png" width="160" alt="Anvilcloud Roc Prime • Lv. 64">

### COR 103/228 · Anvilcloud Roc Prime • Lv. 68

**Creature** · Storm · Base · **100 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Phantom |
| Picture | `art/cards/core/anvilcloud_roc_prime.png` |
| Other data | prize=2 |

**Ability: Roc’s Arrival** (On summon)

> When you put Anvilcloud Roc Prime into play during your turn (not during set-up), do 30 damage to a creature other than Anvilcloud Roc Prime chosen at random. (Don't apply Weakness and Resistance.)

Effect: `zap` n=30

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Hammer of the Cloudsmith** | 3 Storm | — | Choose a creature other than Anvilcloud Roc Prime at random. This attack does 70 damage to that creature. Don't apply Weakness and Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) | `zap` n=70 |

*Lightning runs from its gold pauldrons into the lanterns hung beneath its wings.*

<img src="../art/cards/core/anvilcloud_roc_prime.png" width="160" alt="Anvilcloud Roc Prime • Lv. 68">

### COR 173/228 · Storm Prism Familiar • Lv. 24

**Creature** · Storm · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Prism Kit |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/storm_prism_familiar.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Twin Heel Sigil** | 2 Raw | — | Flip 2 coins. This attack does 20 damage times the number of heads. | `flip_times` n=2, each=20 |
| **Numbing Quill** | 4 Raw | 30 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*A violet spark leaps between the points of its rain-bright collar.*

<img src="../art/cards/core/storm_prism_familiar.png" width="160" alt="Storm Prism Familiar • Lv. 24">

### COR 174/228 · Storm Prism Familiar • Lv. 29

**Creature** · Storm · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Prism Kit |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/storm_prism_familiar.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lanternflash Lunge** | 2 Raw | 10 | Flip a coin. If heads, this attack does 10 damage plus 20 more damage; if tails, this attack does 10 damage. | `flip_bonus` n=20 |
| **Barbed Constellation** | 2 Storm + 1 Raw | — | Flip 4 coins. This attack does 20 damage times the number of heads. | `flip_times` n=4, each=20 |

*A violet spark leaps between the points of its rain-bright collar.*

<img src="../art/cards/core/storm_prism_familiar.png" width="160" alt="Storm Prism Familiar • Lv. 29">

## Core Set — Void creatures

### COR 104/228 · Violet Vesper Novice

**Creature** · Void · Base · **30 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/core/violet_vesper_novice.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Violet Interdict** | 1 Void | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*The choir rehearses in silence; only the lantern glass vibrates when a singer misses a note.*

<img src="../art/cards/core/violet_vesper_novice.png" width="160" alt="Violet Vesper Novice">

### COR 105/228 · Hollow Cantor

**Creature** · Void · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Violet Vesper Novice |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/hollow_cantor.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Renew the Ward** | 2 Void | — | Discard 1 Void Crystal bound to Hollow Cantor in order to use this attack. Remove all damage counters from Hollow Cantor. | `heal_self` all=true |
| **Grand Veil Invocation** | 2 Void + 1 Raw | 50 | — | — |

*The choir rehearses in silence; only the lantern glass vibrates when a singer misses a note.*

<img src="../art/cards/core/hollow_cantor.png" width="160" alt="Hollow Cantor">

### COR 106/228 · Grandmaster of the Silent Choir

**Creature** · Void · Exalted · **80 HP**

| | |
|---|---|
| Ascends from | Hollow Cantor |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Rare, Relic, Phantom, Gilt |
| Picture | `art/cards/core/grandmaster_of_the_silent_choir.png` |

**Ability: Pass the Wound** (As often as you like)

> As often as you like during your turn (before your attack), you may move 1 damage counter from 1 of your creatures to another as long as you don't defeat that creature. This ability can't be used if Grandmaster of the Silent Choir is Asleep, Confused, or Paralyzed.

Effect: `move_damage` n=10, repeat=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Prismatic Discord** | 3 Void | 30 | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |

*The choir rehearses in silence; only the lantern glass vibrates when a singer misses a note.*

<img src="../art/cards/core/grandmaster_of_the_silent_choir.png" width="160" alt="Grandmaster of the Silent Choir">

### COR 107/228 · Drowsy Tide Imp • Lv. 9

**Creature** · Void · Base · **40 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/drowsy_tide_imp.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Battering Crown** | 1 Raw | 10 | — | — |
| **Seal of Forgetting** | 2 Void | — | Choose 1 of the opposing Vanguard's attacks. That creature can't use that attack during your opponent's next turn. | `seal` choose=true |

*The reef keeps time by the bubbles rising from its long afternoon dream.*

<img src="../art/cards/core/drowsy_tide_imp.png" width="160" alt="Drowsy Tide Imp • Lv. 9">

### COR 108/228 · Drowsy Tide Imp • Lv. 18

**Creature** · Void · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/drowsy_tide_imp.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Reverie at Low Tide** | 1 Raw | — | Flip a coin. If heads, remove a damage counter from Drowsy Tide Imp. This attack can't be used if Drowsy Tide Imp has no damage counters on it. | `heal_self` n=10, flip=true, only_if_damaged=true |
| **Salvage the Vault** | 2 Void | — | Discard 1 Void Crystal bound to Drowsy Tide Imp in order to use this attack. Put a Tactic from your Ashes into your hand. | `salvage` n=1, what=tactic |

*The reef keeps time by the bubbles rising from its long afternoon dream.*

<img src="../art/cards/core/drowsy_tide_imp.png" width="160" alt="Drowsy Tide Imp • Lv. 18">

### COR 109/228 · Dreamreef Anchorite

**Creature** · Void · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Drowsy Tide Imp • Lv. 18 |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/dreamreef_anchorite.png` |

**Ability: Shoulder the Burden** (As often as you like)

> As often as you like during your turn (before your attack), you may move 1 damage counter from 1 of your creatures to Dreamreef Anchorite as long as you don't defeat Dreamreef Anchorite. This ability can't be used if Dreamreef Anchorite is Asleep, Confused, or Paralyzed.

Effect: `move_damage` n=10, repeat=true, to=self

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Violet Interdict** | 2 Void | 20 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*The reef keeps time by the bubbles rising from its long afternoon dream.*

<img src="../art/cards/core/dreamreef_anchorite.png" width="160" alt="Dreamreef Anchorite">

### COR 110/228 · Votive Wisp • Lv. 8

**Creature** · Void · Base · **30 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/core/votive_wisp.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Somnolent Incense** | 1 Void | — | Flip a coin. If heads, the opposing Vanguard is now Asleep. | `status` s=asleep, flip=heads |
| **Last Votive Oath** | 1 Void + 1 Raw | — | Discard 1 Void Crystal bound to Votive Wisp in order to use this attack. If a creature defeats Votive Wisp during your opponent's next turn, defeat that creature. | `bond` |

*In the empty theater its lantern guides the audience to seats that vanished years ago.*

<img src="../art/cards/core/votive_wisp.png" width="160" alt="Votive Wisp • Lv. 8">

### COR 111/228 · Votive Wisp • Lv. 17

**Creature** · Void · Base · **50 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/core/votive_wisp.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Taste the Seal** | 1 Void | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Distill the Shards** | 2 Void | — | Put up to 2 crystals from your Ashes into your hand. Votive Wisp does 10 damage to itself. | `salvage` n=2, what=anyenergy; `recoil` n=10 |

*In the empty theater its lantern guides the audience to seats that vanished years ago.*

<img src="../art/cards/core/votive_wisp.png" width="160" alt="Votive Wisp • Lv. 17">

### COR 112/228 · Shroud Usher • Lv. 17

**Creature** · Void · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Votive Wisp • Lv. 17 |
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/shroud_usher.png` |

**Ability: Become the Glass** (Always on)

> Whenever an attack does anything to Shroud Usher, flip a coin. If heads, prevent all effects of that attack, including damage, done to Shroud Usher. This ability stops working while Shroud Usher is Asleep, Confused, or Paralyzed.

Effect: `dodge_any`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **The Unlit Stair** | 1 Void + 1 Raw | 10 | The opposing Vanguard is now Asleep. | `status` s=asleep |

*In the empty theater its lantern guides the audience to seats that vanished years ago.*

<img src="../art/cards/core/shroud_usher.png" width="160" alt="Shroud Usher • Lv. 17">

### COR 113/228 · Shroud Usher • Lv. 22

**Creature** · Void · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Votive Wisp • Lv. 17 |
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/shroud_usher.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Swing the Dreamweight** | 1 Void | — | The opposing Vanguard is now Asleep. | `status` s=asleep |
| **Feast of Sleep** | 2 Void | 50 | You can't use this attack unless the opposing Vanguard is Asleep. | `only_if` s=asleep |

*In the empty theater its lantern guides the audience to seats that vanished years ago.*

<img src="../art/cards/core/shroud_usher.png" width="160" alt="Shroud Usher • Lv. 22">

### COR 114/228 · King Behind the Veil

**Creature** · Void · Exalted · **80 HP**

| | |
|---|---|
| Ascends from | Shroud Usher • Lv. 22 |
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/king_behind_the_veil.png` |

**Ability: Tithe of Shadows** (Once a turn)

> Once during your turn (before your attack), you may move 1 damage counter from 1 of your opponent's creatures to another (even if it would defeat the other creature). This ability can't be used if King Behind the Veil is Asleep, Confused, or Paralyzed.

Effect: `hex` n=10

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Echo in the Crypt** | 3 Void | 10 | If your opponent has any Reserve creatures, choose 1 of them and this attack does 10 damage to it. (Don't apply Weakness and Resistance for Reserve creatures.) | `snipe` n=10 |

*In the empty theater its lantern guides the audience to seats that vanished years ago.*

<img src="../art/cards/core/king_behind_the_veil.png" width="160" alt="King Behind the Veil">

### COR 115/228 · Pillowshade Novice

**Creature** · Void · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/pillowshade_novice.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Bell Mallet** | 1 Raw | 10 | — | — |
| **Prismatic Discord** | 2 Void | 10 | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |

*Its brass pendulum ticks only in the dreams of those who watch it.*

<img src="../art/cards/core/pillowshade_novice.png" width="160" alt="Pillowshade Novice">

### COR 116/228 · Pendulum Mesmerist

**Creature** · Void · Ascended · **90 HP**

| | |
|---|---|
| Ascends from | Pillowshade Novice |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/pendulum_mesmerist.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Consult the Waterglass** | 1 Void | — | Look at up to 3 cards from the top of either player's deck and rearrange them as you like. | `scry` n=3, who=choose |
| **Echo in the Crypt** | 3 Void | 10 | If your opponent has any Reserve creatures, choose 1 of them and this attack does 10 damage to it. (Don't apply Weakness and Resistance for Reserve creatures.) | `snipe` n=10 |

*Its brass pendulum ticks only in the dreams of those who watch it.*

<img src="../art/cards/core/pendulum_mesmerist.png" width="160" alt="Pendulum Mesmerist">

### COR 117/228 · Glasswall Apprentice

**Creature** · Void · Base · **40 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/glasswall_apprentice.png` |

**Ability: Window Without Glass** (Always on)

> Whenever an attack (including your own) does 30 or more damage to Glasswall Apprentice (after applying Weakness and Resistance), prevent that damage. (Any other effects of attacks still happen.) This ability can't be used if Glasswall Apprentice is Asleep, Confused, or Paralyzed.

Effect: `wall` n=30

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Count the Silent Bells** | 1 Void + 1 Raw | 10 | Does 10 damage plus 10 more damage for each damage counter on the opposing Vanguard. | `per_foe_damage` n=10 |

*A fingertip on empty air leaves a brief print of frost where its ward begins.*

<img src="../art/cards/core/glasswall_apprentice.png" width="160" alt="Glasswall Apprentice">

### COR 118/228 · Frost Masque Novice

**Creature** · Void · Base · **70 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/frost_masque_novice.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Twofold Rebuke** | 1 Void | — | Flip 2 coins. This attack does 10 damage times the number of heads. | `flip_times` n=2, each=10 |
| **Count the Silent Bells** | 2 Void + 1 Raw | 20 | Does 20 damage plus 10 more damage for each damage counter on the opposing Vanguard. | `per_foe_damage` n=10 |

*Each ribbon sewn to the masque holds a winter dance in its folds.*

<img src="../art/cards/core/frost_masque_novice.png" width="160" alt="Frost Masque Novice">

### COR 119/228 · Exiled Mirror Scion • Lv. 53

**Creature** · Void · Base · **60 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/exiled_mirror_scion.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Weight of the Unseen** | 1 Void + 1 Raw | 10 | Does 10 damage plus 10 more damage for each crystal bound to the opposing Vanguard. | `per_foe_energy` n=10 |
| **Violet Aegis** | 2 Void | — | Discard 1 Void Crystal bound to Exiled Mirror Scion in order to use this attack. During your opponent's next turn, prevent all effects of attacks, including damage, done to Exiled Mirror Scion. | `veil` |

*The mirror court sealed every looking glass except the one from which its heir escaped.*

<img src="../art/cards/core/exiled_mirror_scion.png" width="160" alt="Exiled Mirror Scion • Lv. 53">

### COR 120/228 · Exiled Mirror Scion • Lv. 60

**Creature** · Void · Base · **70 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/exiled_mirror_scion.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gather Lost Facets** | 1 Void | — | Choose up to 2 crystals from your Ashes and bind them to Exiled Mirror Scion. | `recharge` n=2, what=anyenergy |
| **Mirrorfire** | 2 Void + 1 Raw | 40 | — | — |

*The mirror court sealed every looking glass except the one from which its heir escaped.*

<img src="../art/cards/core/exiled_mirror_scion.png" width="160" alt="Exiled Mirror Scion • Lv. 60">

### COR 121/228 · Exiled Mirror Scion • Echo • Lv. 60

**Creature** · Void · Base · **70 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/exiled_mirror_scion_echo.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gather Lost Facets** | 1 Void | — | Choose up to 2 crystals from your Ashes and bind them to Exiled Mirror Scion. | `recharge` n=2, what=anyenergy |
| **Mirrorfire** | 2 Void + 1 Raw | 40 | — | — |

*The mirror court sealed every looking glass except the one from which its heir escaped.*

<img src="../art/cards/core/exiled_mirror_scion_echo.png" width="160" alt="Exiled Mirror Scion • Echo • Lv. 60">

### COR 122/228 · Opal Wishling • Lv. 8

**Creature** · Void · Base · **40 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/opal_wishling.png` |

**Ability: Ward of First Light** (Always on)

> Prevent all effects of attacks, including damage, done to Opal Wishling by Ascended and Exalted creatures (excluding your own). This ability stops working while Opal Wishling is Asleep, Confused, or Paralyzed.

Effect: `aloof` all=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Violet Interdict** | 1 Void | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*It hides in the pale fire at the heart of an opal until someone makes a wish.*

<img src="../art/cards/core/opal_wishling.png" width="160" alt="Opal Wishling • Lv. 8">

### COR 123/228 · Opal Wishling • Lv. 15

**Creature** · Void · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/core/opal_wishling.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Unwritten Sigil** | 1 Void + 1 Raw | — | Does a random amount of damage to the opposing Vanguard and may cause a random effect to the opposing Vanguard. | `unwritten` |

*It hides in the pale fire at the heart of an opal until someone makes a wish.*

<img src="../art/cards/core/opal_wishling.png" width="160" alt="Opal Wishling • Lv. 15">

### COR 124/228 · Opal Wishling • Lv. 23

**Creature** · Void · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/opal_wishling.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pulse of the Veil** | 1 Void | — | Does 10 damage times the number of crystals bound to the opposing Vanguard. | `per_foe_energy` n=10 |
| **Unravel the Crown** | 2 Void | — | Choose an Ascended or Exalted creature (yours or your opponent's). Return the highest-stage Ascension card on that creature to its owner's hand. | `devolve` who=any |

*It hides in the pale fire at the heart of an opal until someone makes a wish.*

<img src="../art/cards/core/opal_wishling.png" width="160" alt="Opal Wishling • Lv. 23">

## Core Set — Stone creatures

### COR 125/228 · Dune Thimble

**Creature** · Stone · Base · **40 HP**

| | |
|---|---|
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/dune_thimble.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pocket of Dune Dust** | 1 Stone | 10 | If the opposing Vanguard tries to attack during your opponent's next turn, your opponent flips a coin. If tails, that attack does nothing. | `blind` |

*The dune glows red where its claws have turned sand to glass.*

<img src="../art/cards/core/dune_thimble.png" width="160" alt="Dune Thimble">

### COR 126/228 · Glassblade Burrower

**Creature** · Stone · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Dune Thimble |
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/glassblade_burrower.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Crescent Cut** | 2 Raw | 20 | — | — |
| **Silverclaw Flurry** | 2 Stone | — | Flip 3 coins. This attack does 20 damage times the number of heads. | `flip_times` n=3, each=20 |

*The dune glows red where its claws have turned sand to glass.*

<img src="../art/cards/core/glassblade_burrower.png" width="160" alt="Glassblade Burrower">

### COR 127/228 · Pebble Mole

**Creature** · Stone · Base · **30 HP**

| | |
|---|---|
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/core/pebble_mole.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Understone Passage** | 1 Stone | 10 | — | — |
| **Siltbrand** | 2 Stone | 30 | — | — |

*A line of trembling flagstones marks the newest passage beneath the mint.*

<img src="../art/cards/core/pebble_mole.png" width="160" alt="Pebble Mole">

### COR 128/228 · Vaultbreaker Pack

**Creature** · Stone · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Pebble Mole |
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/vaultbreaker_pack.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Crescent Cut** | 2 Stone + 1 Raw | 40 | — | — |
| **Break the Keystone** | 4 Stone | 70 | Does 10 damage to each of your own Reserve creatures. (Don't apply Weakness and Resistance for Reserve creatures.) | `bench` n=10, who=own |

*A line of trembling flagstones marks the newest passage beneath the mint.*

<img src="../art/cards/core/vaultbreaker_pack.png" width="160" alt="Vaultbreaker Pack">

### COR 129/228 · Rune Mason’s Apprentice

**Creature** · Stone · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/rune_masons_apprentice.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Sweep the Threshold** | 1 Stone | 20 | — | — |

*The guild cuts its vows into keystones. Its grandmaster once held an arch in place barehanded until dawn.*

<img src="../art/cards/core/rune_masons_apprentice.png" width="160" alt="Rune Mason’s Apprentice">

### COR 130/228 · Glyphwright Champion

**Creature** · Stone · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Rune Mason’s Apprentice |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/glyphwright_champion.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Split the Keystone** | 2 Stone + 1 Raw | 50 | Does 50 damage minus 10 damage for each damage counter on Glyphwright Champion. | `minus_damage` n=10 |
| **Oathbreaker’s Hold** | 2 Stone + 2 Raw | 60 | Glyphwright Champion does 20 damage to itself. | `recoil` n=20 |

*The guild cuts its vows into keystones. Its grandmaster once held an arch in place barehanded until dawn.*

<img src="../art/cards/core/glyphwright_champion.png" width="160" alt="Glyphwright Champion">

### COR 131/228 · Grandmaster of the Living Arch

**Creature** · Stone · Exalted · **100 HP**

| | |
|---|---|
| Ascends from | Glyphwright Champion |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/grandmaster_of_the_living_arch.png` |

**Ability: Answer the Blow** (Always on)

> Whenever your opponent's attack damages Grandmaster of the Living Arch (even if Grandmaster of the Living Arch is defeated), this ability does 10 damage to the attacking creature. (Don't apply Weakness and Resistance.) This ability can't be used if Grandmaster of the Living Arch is already Asleep, Confused, or Paralyzed when your opponent attacks.

Effect: `thorns` n=10, even_if_ko=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Cast Down the Pillar** | 3 Stone + 1 Raw | 60 | — | — |

*The guild cuts its vows into keystones. Its grandmaster once held an arch in place barehanded until dawn.*

<img src="../art/cards/core/grandmaster_of_the_living_arch.png" width="160" alt="Grandmaster of the Living Arch">

### COR 132/228 · Cobblekin

**Creature** · Stone · Base · **50 HP**

| | |
|---|---|
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/cobblekin.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Cairnfall** | 1 Stone + 1 Raw | — | Flip a coin until you get tails. This attack does 10 damage times the number of heads. | `flip_until` each=10 |

*The masons left one stone unchiseled in every wall, so the cathedral could find its feet.*

<img src="../art/cards/core/cobblekin.png" width="160" alt="Cobblekin">

### COR 133/228 · Basalt Porter

**Creature** · Stone · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Cobblekin |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/basalt_porter.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Set the Enamel** | 2 Stone | — | During your opponent's next turn, whenever 30 or less damage is done to Basalt Porter (after applying Weakness and Resistance), prevent that damage. (Any other effects of attacks still happen.) | `harden` n=30 |
| **Cairn Sling** | 2 Stone + 1 Raw | 40 | — | — |

*The masons left one stone unchiseled in every wall, so the cathedral could find its feet.*

<img src="../art/cards/core/basalt_porter.png" width="160" alt="Basalt Porter">

### COR 134/228 · Cathedral Colossus

**Creature** · Stone · Exalted · **80 HP**

| | |
|---|---|
| Ascends from | Basalt Porter |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 4 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/cathedral_colossus.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Fall of the White Keep** | 3 Stone + 1 Raw | 60 | — | — |
| **Shatter the Vessel** | 4 Stone | 100 | Does 20 damage to each creature in each player's Reserve. (Don't apply Weakness and Resistance for Reserve creatures.) Cathedral Colossus does 100 damage to itself. | `bench` n=20, who=all; `recoil` n=100 |

*The masons left one stone unchiseled in every wall, so the cathedral could find its feet.*

<img src="../art/cards/core/cathedral_colossus.png" width="160" alt="Cathedral Colossus">

### COR 135/228 · Cairncoil Wyrmling

**Creature** · Stone · Base · **90 HP**

| | |
|---|---|
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/cairncoil_wyrmling.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Cairn Sling** | 1 Stone | 10 | — | — |
| **Set the Enamel** | 2 Stone | — | During your opponent's next turn, whenever 30 or less damage is done to Cairncoil Wyrmling (after applying Weakness and Resistance), prevent that damage. (Any other effects of attacks still happen.) | `harden` n=30 |

*Travelers stack loose stones beside its trail, never realizing who collects them.*

<img src="../art/cards/core/cairncoil_wyrmling.png" width="160" alt="Cairncoil Wyrmling">

### COR 136/228 · Ossuary Page

**Creature** · Stone · Base · **40 HP**

| | |
|---|---|
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/ossuary_page.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Petitioner’s Plea** | 1 Raw | — | If the opposing Vanguard attacks Ossuary Page during your opponent's next turn, any damage done by the attack is reduced by 20 (after applying Weakness and Resistance). (Moving either creature to the Reserve or ascending it ends this effect.) | `brace` n=20 |
| **Reckon the Scars** | 2 Stone | 10 | Does 10 damage plus 10 more damage for each damage counter on Ossuary Page. | `per_damage` n=10 |

*The oathkeeper returns each borrowed bone to its niche before sunrise.*

<img src="../art/cards/core/ossuary_page.png" width="160" alt="Ossuary Page">

### COR 137/228 · Ivory Oathkeeper • Lv. 26

**Creature** · Stone · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Ossuary Page |
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/ivory_oathkeeper.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Returning Tusk** | 2 Stone | — | Flip 2 coins. This attack does 30 damage times the number of heads. | `flip_times` n=2, each=30 |
| **Light the Guest Lantern** | 2 Stone + 1 Raw | — | Search your deck for a Stone Base creature card and put it into your Reserve. Shuffle your deck afterward. (You can't use this attack if your Reserve is full.) | `call` elem=neutral |

*The oathkeeper returns each borrowed bone to its niche before sunrise.*

<img src="../art/cards/core/ivory_oathkeeper.png" width="160" alt="Ivory Oathkeeper • Lv. 26">

### COR 138/228 · Ivory Oathkeeper • Lv. 32

**Creature** · Stone · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Ossuary Page |
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/ivory_oathkeeper.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ivory Cudgel** | 1 Stone + 1 Raw | 10 | Flip a coin. If heads, the opposing Vanguard can't attack during your opponent's next turn. | `disarm` flip=heads |
| **Banshee’s Peal** | 3 Stone | — | Each player fills their Reserve with Base creatures chosen at random from their deck. If a player has fewer Base creatures than that in their deck, they choose all of them. Each player shuffles their deck afterward. | `fill_bench` |

*The oathkeeper returns each borrowed bone to its niche before sunrise.*

<img src="../art/cards/core/ivory_oathkeeper.png" width="160" alt="Ivory Oathkeeper • Lv. 32">

### COR 139/228 · Ribbonstep Initiate

**Creature** · Stone · Base · **60 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/ribbonstep_initiate.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ribbon Across the Hall** | 2 Stone | — | If your opponent has any Reserve creatures, choose 1 of them and this attack does 20 damage to it. (Don't apply Weakness and Resistance for Reserve creatures.) | `snipe` n=20 |
| **Vault the Belfry** | 3 Stone | 50 | — | — |

*Its sash traces the arc of each kick in a script taught only at dawn.*

<img src="../art/cards/core/ribbonstep_initiate.png" width="160" alt="Ribbonstep Initiate">

### COR 140/228 · Sigilfist Initiate

**Creature** · Stone · Base · **70 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/sigilfist_initiate.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Apprentice’s Mark** | 1 Stone | 20 | — | — |
| **Seventh Knuckle Seal** | 2 Stone + 1 Raw | 40 | — | — |

*Fresh warding ink shines across its knuckles before each bout.*

<img src="../art/cards/core/sigilfist_initiate.png" width="160" alt="Sigilfist Initiate">

### COR 141/228 · Rampart Calf

**Creature** · Stone · Base · **70 HP**

| | |
|---|---|
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/rampart_calf.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Basilisk Glance** | 1 Raw | — | Flip a coin. If heads, the opposing Vanguard can't attack Rampart Calf during your opponent's next turn. (Moving either creature to the Reserve or ascending it ends this effect.) | `disarm` flip=heads |
| **Herald’s Charge** | 1 Stone + 2 Raw | 30 | — | — |

*The stone clinging to its hide bears the mason’s mark of a long-fallen fort.*

<img src="../art/cards/core/rampart_calf.png" width="160" alt="Rampart Calf">

### COR 142/228 · Bastion Lancer

**Creature** · Stone · Ascended · **100 HP**

| | |
|---|---|
| Ascends from | Rampart Calf |
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/bastion_lancer.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Herald’s Charge** | 1 Stone + 2 Raw | 30 | — | — |
| **Break the Gate** | 4 Stone | 50 | Bastion Lancer does 20 damage to itself. If your opponent has any Reserve creatures, they choose 1 of them and switch it with the opposing Vanguard. (Do the damage before switching the creature. Switch the creature even if Bastion Lancer is defeated.) | `recoil` n=20; `switch_foe` |

*The stone clinging to its hide bears the mason’s mark of a long-fallen fort.*

<img src="../art/cards/core/bastion_lancer.png" width="160" alt="Bastion Lancer">

### COR 144/228 · Brazen Bell Ogre

**Creature** · Stone · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Clapper Imp |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/brazen_bell_ogre.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Silverclaw Flurry** | 2 Stone | — | Flip 3 coins. This attack does 20 damage times the number of heads. | `flip_times` n=3, each=20 |
| **Shatter the Clapper** | 2 Stone + 1 Raw | 50 | Flip a coin. If tails, Brazen Bell Ogre is now Confused (after doing damage). | `either` heads=[], tails=[{"op": "status", "s": "confused", "who": "self"}] |

*Bell founders cool their molds before dusk; one cracked note will rouse the ogre.*

<img src="../art/cards/core/brazen_bell_ogre.png" width="160" alt="Brazen Bell Ogre">

### COR 184/228 · Saint of Amber Blades

**Creature** · Stone · Exalted · **60 HP**

| | |
|---|---|
| Ascends from | Amber Buckler Beetle |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/saint_of_amber_blades.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Harvest Moon Cut** | 2 Stone | 30 | — | — |
| **Drink the Wellspring** | 4 Stone | 40 | Remove a number of damage counters from Saint of Amber Blades equal to half the damage done to the opposing Vanguard (after applying Weakness and Resistance) (rounded up to the nearest 10). If Saint of Amber Blades has fewer damage counters than that, remove all of them. | `drain` half=true |

*An amber seal split open in the armory; the blades inside were still sharp.*

<img src="../art/cards/core/saint_of_amber_blades.png" width="160" alt="Saint of Amber Blades">

## Core Set — Native creatures

### COR 143/228 · Clapper Imp

**Creature** · Native · Base · **30 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/core/clapper_imp.png` |

**Ability: Lift the Veil** (Once a turn)

> Once during your turn (before your attack), you may look at one of the following: the top card of either player's deck, a random card from your opponent's hand, or one of either player's Sigils. This ability can't be used if Clapper Imp is Asleep, Confused, or Paralyzed.

Effect: `peek`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Copperclaw** | 1 Raw | 10 | — | — |

*Bell founders cool their molds before dusk; one cracked note will rouse the ogre.*

<img src="../art/cards/core/clapper_imp.png" width="160" alt="Clapper Imp">

### COR 145/228 · Giltwing Fledgling

**Creature** · Native · Base · **40 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/giltwing_fledgling.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pennant Squall** | 2 Raw | 10 | If your opponent has any Reserve creatures, they choose 1 of them and switch it with the opposing Vanguard. (Do the damage before switching the creature.) | `switch_foe` |

*Every pennant in the cliff city bears a feather freely given by the flock.*

<img src="../art/cards/core/giltwing_fledgling.png" width="160" alt="Giltwing Fledgling">

### COR 146/228 · Pennant Falcon

**Creature** · Native · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Giltwing Fledgling |
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/pennant_falcon.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pennant Squall** | 2 Raw | 20 | If your opponent has any Reserve creatures, they choose 1 of them and switch it with the opposing Vanguard. (Do the damage before switching the creature.) | `switch_foe` |
| **Answer in Silver** | 3 Raw | — | If Pennant Falcon was attacked last turn, do the final result of that attack on Pennant Falcon to the opposing Vanguard. | `mirror` |

*Every pennant in the cliff city bears a feather freely given by the flock.*

<img src="../art/cards/core/pennant_falcon.png" width="160" alt="Pennant Falcon">

### COR 147/228 · Herald of the High Aerie • Lv. 38

**Creature** · Native · Exalted · **80 HP**

| | |
|---|---|
| Ascends from | Pennant Falcon |
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/herald_of_the_high_aerie.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Glasswind** | 3 Raw | — | Does 30 damage to 1 of your opponent's creatures chosen at random. Don't apply Weakness and Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) | `zap` n=30, who=foe |
| **Unseat the Court** | 4 Raw | 20 | Switch Herald of the High Aerie with 1 of your Reserve creatures chosen at random. If your opponent has any Reserve creatures, switch the opposing Vanguard with 1 of them chosen at random. (Do the damage before switching the creature.) | `switch_self` random=true; `switch_foe` random=true |

*Every pennant in the cliff city bears a feather freely given by the flock.*

<img src="../art/cards/core/herald_of_the_high_aerie.png" width="160" alt="Herald of the High Aerie • Lv. 38">

### COR 148/228 · Herald of the High Aerie • Lv. 40

**Creature** · Native · Exalted · **80 HP**

| | |
|---|---|
| Ascends from | Pennant Falcon |
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/herald_of_the_high_aerie.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Mantle Sweep** | 2 Raw | 20 | — | — |
| **Tempest of Lost Pennants** | 3 Raw | 30 | Unless this attack defeats the opposing Vanguard, return the opposing Vanguard and all cards bound to it to your opponent's hand. | `scoop_foe_cond` |

*Every pennant in the cliff city bears a feather freely given by the flock.*

<img src="../art/cards/core/herald_of_the_high_aerie.png" width="160" alt="Herald of the High Aerie • Lv. 40">

### COR 149/228 · Tallow Mouse

**Creature** · Native · Base · **30 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/core/tallow_mouse.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Runefang** | 1 Raw | 20 | — | — |

*Chandlers leave a saucer of wax out at night to keep little teeth from their best candles.*

<img src="../art/cards/core/tallow_mouse.png" width="160" alt="Tallow Mouse">

### COR 150/228 · Wicktooth Prowler

**Creature** · Native · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Tallow Mouse |
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/wicktooth_prowler.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Runefang** | 1 Raw | 20 | — | — |
| **Crescent Rend** | 3 Raw | — | Does damage to the opposing Vanguard equal to half the opposing Vanguard's remaining HP (rounded up to the nearest 10). | `halve` |

*Chandlers leave a saucer of wax out at night to keep little teeth from their best candles.*

<img src="../art/cards/core/wicktooth_prowler.png" width="160" alt="Wicktooth Prowler">

### COR 151/228 · Needle Rook

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/core/needle_rook.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Quillprick** | 1 Raw | 10 | — | — |
| **Answer in Silver** | 3 Raw | — | If Needle Rook was attacked last turn, do the final result of that attack on Needle Rook to the opposing Vanguard. | `mirror` |

*The iron weathercocks above the library all point away from the rookery.*

<img src="../art/cards/core/needle_rook.png" width="160" alt="Needle Rook">

### COR 152/228 · Spire Impaler

**Creature** · Native · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Needle Rook |
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/spire_impaler.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Quicksilver Step** | 3 Raw | 20 | Flip a coin. If heads, during your opponent's next turn, prevent all effects of attacks, including damage, done to Spire Impaler. | `veil` flip=heads |
| **Spire-Boring Beak** | 4 Raw | 40 | — | — |

*The iron weathercocks above the library all point away from the rookery.*

<img src="../art/cards/core/spire_impaler.png" width="160" alt="Spire Impaler">

### COR 153/228 · Bellstar Sprite

**Creature** · Native · Base · **40 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/bellstar_sprite.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Chapel Refrain** | 1 Raw | — | Flip a coin. If heads, the opposing Vanguard is now Asleep. | `status` s=asleep, flip=heads |
| **Borrowed Refrain** | 3 Raw | — | Choose 1 of the opposing Vanguard's attacks. Borrowed Refrain copies that attack except for its Aether cost. (No matter what element the opposing Vanguard is, Bellstar Sprite's element is still Stone.) | `mimic` choose=true |

*It reads the spaces between bell notes as easily as a scribe reads ink.*

<img src="../art/cards/core/bellstar_sprite.png" width="160" alt="Bellstar Sprite">

### COR 154/228 · Carillon Oracle

**Creature** · Native · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Bellstar Sprite |
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/carillon_oracle.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Borrowed Refrain** | 1 Raw | — | Choose 1 of the opposing Vanguard's attacks. Borrowed Refrain copies that attack except for its Aether cost. (No matter what element the opposing Vanguard is, Carillon Oracle's element is still Stone.) | `mimic` choose=true |
| **Fold into a Facet** | 2 Raw | — | All damage done by attacks to Carillon Oracle during your opponent's next turn is reduced by 20 (after applying Weakness and Resistance). | `brace` n=20 |

*It reads the spaces between bell notes as easily as a scribe reads ink.*

<img src="../art/cards/core/carillon_oracle.png" width="160" alt="Carillon Oracle">

### COR 155/228 · Hushbell Imp • Lv. 12

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/hushbell_imp.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lamplighter’s Salve** | 1 Raw | — | Remove 1 damage counter from Hushbell Imp. | `heal_self` n=10 |
| **Breach the Battlement** | 3 Raw | 40 | Hushbell Imp does 20 damage to itself. | `recoil` n=20 |

*Caravan guards stuff their ears with wool when the little choir begins its evening round.*

<img src="../art/cards/core/hushbell_imp.png" width="160" alt="Hushbell Imp • Lv. 12">

### COR 156/228 · Hushbell Imp • Lv. 13

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/hushbell_imp.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ballad of Open Doors** | 1 Raw | — | Flip a coin. If heads, put a Base creature card chosen at random from your deck into your Reserve. (You can't use this attack if your Reserve is full.) | `call` random=true, flip=heads |
| **Brocade Mantle** | 2 Raw | 10 | All damage done to Hushbell Imp during your opponent's next turn is reduced by 10 (after applying Weakness and Resistance). | `brace` n=10 |

*Caravan guards stuff their ears with wool when the little choir begins its evening round.*

<img src="../art/cards/core/hushbell_imp.png" width="160" alt="Hushbell Imp • Lv. 13">

### COR 157/228 · Hushbell Imp • Lv. 14

**Creature** · Native · Base · **60 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/hushbell_imp.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Evensong** | 1 Raw | — | The opposing Vanguard is now Asleep. | `status` s=asleep |
| **Bell Mallet** | 2 Raw | 20 | — | — |

*Caravan guards stuff their ears with wool when the little choir begins its evening round.*

<img src="../art/cards/core/hushbell_imp.png" width="160" alt="Hushbell Imp • Lv. 14">

### COR 158/228 · Velvet Chorister

**Creature** · Native · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Hushbell Imp • Lv. 14 |
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/velvet_chorister.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Evensong** | 1 Raw | — | The opposing Vanguard is now Asleep. | `status` s=asleep |
| **Choir of the Benches** | 3 Raw | 10 | Does 10 damage plus 10 more damage for each of your Reserve creatures. | `per_bench` n=10 |

*Caravan guards stuff their ears with wool when the little choir begins its evening round.*

<img src="../art/cards/core/velvet_chorister.png" width="160" alt="Velvet Chorister">

### COR 159/228 · Silverglass Kitten • Lv. 14

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/silverglass_kitten.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Silverpaw Feint** | 2 Raw | — | Does 20 damage to 1 of your opponent's creatures chosen at random. Don't apply Weakness and Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) | `zap` n=20, who=foe |

*Its reflection wears a jeweled collar even when the cat slips free of its own.*

<img src="../art/cards/core/silverglass_kitten.png" width="160" alt="Silverglass Kitten • Lv. 14">

### COR 160/228 · Silverglass Kitten • Lv. 15

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/silverglass_kitten.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Toll of Silver** | 2 Raw | 10 | Flip a coin. If heads, draw a card. | `draw` n=1, flip=heads |

*Its reflection wears a jeweled collar even when the cat slips free of its own.*

<img src="../art/cards/core/silverglass_kitten.png" width="160" alt="Silverglass Kitten • Lv. 15">

### COR 161/228 · Mirror Cat

**Creature** · Native · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Silverglass Kitten • Lv. 15 |
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/mirror_cat.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Copperclaw** | 2 Raw | 20 | — | — |
| **Velvet Ambush** | 3 Raw | 30 | If the opposing Vanguard attacks Mirror Cat during your opponent's next turn, any damage done by the attack is reduced by 10 (after applying Weakness and Resistance). (Moving either creature to the Reserve or ascending it ends this effect.) | `brace` n=10 |

*Its reflection wears a jeweled collar even when the cat slips free of its own.*

<img src="../art/cards/core/mirror_cat.png" width="160" alt="Mirror Cat">

### COR 162/228 · Wandrush Pilgrim

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/wandrush_pilgrim.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pilgrim’s Reed** | 1 Raw | 30 | Flip a coin. If tails, this attack does nothing. Either way, you can't use this attack again as long as Wandrush Pilgrim stays in play (even moving Wandrush Pilgrim to the Reserve won't let you use it again). | `flip_fail`; `spent_permanent` |
| **Break the Urn** | 3 Raw | 30 | — | — |

*Its walking stick is a living reed cut from the first ford on its pilgrimage.*

<img src="../art/cards/core/wandrush_pilgrim.png" width="160" alt="Wandrush Pilgrim">

### COR 163/228 · Twinquill Runner

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/core/twinquill_runner.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Briar Onslaught** | 1 Raw | — | Flip 2 coins. This attack does 10 damage times the number of heads. | `flip_times` n=2, each=10 |

*Gatekeepers stamp a separate travel seal for every head.*

<img src="../art/cards/core/twinquill_runner.png" width="160" alt="Twinquill Runner">

### COR 164/228 · Triskelion Outrider

**Creature** · Native · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Twinquill Runner |
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/triskelion_outrider.png` |

**Ability: Light the Back Road** (Always on)

> As long as Triskelion Outrider is in your Reserve, pay 1 less Aether to withdraw your Vanguard.

Effect: `retreat_aid` n=1

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Reckon the Scars** | 3 Raw | 10 | Does 10 damage plus 10 more damage for each damage counter on Triskelion Outrider. | `per_damage` n=10 |

*Gatekeepers stamp a separate travel seal for every head.*

<img src="../art/cards/core/triskelion_outrider.png" width="160" alt="Triskelion Outrider">

### COR 165/228 · Ribbonjaw Familiar

**Creature** · Native · Base · **90 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/ribbonjaw_familiar.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ribbonjaw Snare** | 1 Raw | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Belfry Dissonance** | 2 Raw | — | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |

*It tastes the wax on a sealed letter to tell which court sent it.*

<img src="../art/cards/core/ribbonjaw_familiar.png" width="160" alt="Ribbonjaw Familiar">

### COR 166/228 · Salvebearer Sprite

**Creature** · Native · Base · **120 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/salvebearer_sprite.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Cradle Ward** | 2 Raw | — | Flip a coin. If heads, prevent all damage done to Salvebearer Sprite during your opponent's next turn. (Any other effects of attacks still happen.) | `shield` flip=heads |
| **Breach the Battlement** | 4 Raw | 80 | Salvebearer Sprite does 80 damage to itself. | `recoil` n=80 |

*Its satchel always holds one clean bandage more than the healer remembers packing.*

<img src="../art/cards/core/salvebearer_sprite.png" width="160" alt="Salvebearer Sprite">

### COR 167/228 · Cradleback Guardian

**Creature** · Native · Base · **90 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/cradleback_guardian.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Courier’s Errand** | 1 Raw | — | Draw a card. | `draw` n=1 |
| **Meteor Knuckles** | 4 Raw | — | Flip 4 coins. This attack does 20 damage times the number of heads. | `flip_times` n=4, each=20 |

*It keeps a cradle under its breastplate, safe behind the oldest ward it knows.*

<img src="../art/cards/core/cradleback_guardian.png" width="160" alt="Cradleback Guardian">

### COR 168/228 · Gilded Aurochs

**Creature** · Native · Base · **60 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/gilded_aurochs.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ring the Flagstones** | 2 Raw | 20 | Flip a coin. If heads, this attack does 20 damage plus 10 more damage; if tails, this attack does 20 damage. | `flip_bonus` n=10 |
| **Ruinous Procession** | 3 Raw | 20 | Does 20 damage plus 10 more damage for each damage counter on Gilded Aurochs. Flip a coin. If tails, Gilded Aurochs is now Confused (after doing damage). | `per_damage` n=10; `either` heads=[], tails=[{"op": "status", "s": "confused", "who": "self"}] |

*Three bell ropes trail from its harness, each tuned to a different gate.*

<img src="../art/cards/core/gilded_aurochs.png" width="160" alt="Gilded Aurochs">

### COR 169/228 · Mimic Droplet

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/mimic_droplet.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Bell Mallet** | 1 Raw | 10 | — | — |
| **Wear the Wax Mask** | 3 Raw | — | Remove all damage counters from Mimic Droplet. For the rest of the game, replace Mimic Droplet with a copy of a Base creature card (other than Mimic Droplet) chosen at random from your deck. Mimic Droplet is no longer Asleep, Confused, Paralyzed, Poisoned, or anything else that might be the result of an attack (just as if you had ascended it). | `replace_self` |

*Left in a seal press overnight, it wakes with someone else’s coat of arms.*

<img src="../art/cards/core/mimic_droplet.png" width="160" alt="Mimic Droplet">

### COR 170/228 · Prism Kit

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/prism_kit.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Sway the Tassel** | 1 Raw | — | Flip a coin. If heads, the opposing Vanguard can't attack Prism Kit during your opponent's next turn. (Moving either creature to the Reserve or ascending it ends this effect.) | `disarm` flip=heads |
| **Lanternflash Lunge** | 2 Raw | 10 | Flip a coin. If heads, this attack does 10 damage plus 20 more damage; if tails, this attack does 10 damage. | `flip_bonus` n=20 |

*Its clear collar takes on the color of the first crystal it chooses.*

<img src="../art/cards/core/prism_kit.png" width="160" alt="Prism Kit">

### COR 177/228 · Folded Vellum Imp

**Creature** · Native · Base · **30 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/folded_vellum_imp.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **First Vellum Fold** | 1 Raw | — | If the opposing Vanguard has a Weakness, you may change it to an element of your choice other than Stone. | `reweak` elem=choose |
| **Second Vellum Fold** | 2 Raw | — | Change Folded Vellum Imp's Resistance to an element of your choice other than Stone. | `reresist` elem=choose |

*A scrap of spell vellum folded itself into a creature and walked off the scribe’s desk.*

<img src="../art/cards/core/folded_vellum_imp.png" width="160" alt="Folded Vellum Imp">

### COR 178/228 · Hearthsleep Giantling

**Creature** · Native · Base · **90 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 4 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/hearthsleep_giantling.png` |

**Ability: Ironhide Blessing** (Always on)

> Hearthsleep Giantling can't become Asleep, Confused, Paralyzed, or Poisoned. This ability can't be used if Hearthsleep Giantling is already Asleep, Confused, or Paralyzed.

Effect: `immune`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Rampart Fall** | 4 Raw | 30 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*An innkeeper built a hearth around it rather than wake it for the winter.*

<img src="../art/cards/core/hearthsleep_giantling.png" width="160" alt="Hearthsleep Giantling">

### COR 179/228 · Bellcoil Wyrmling

**Creature** · Native · Base · **40 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/core/bellcoil_wyrmling.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Bell Mallet** | 1 Raw | 10 | — | — |

*When the valley bells fall silent, a single scale continues to ring.*

<img src="../art/cards/core/bellcoil_wyrmling.png" width="160" alt="Bellcoil Wyrmling">

### COR 180/228 · Chimescale Herald

**Creature** · Native · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Bellcoil Wyrmling |
| Weakness | None |
| Resistance | Void (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/chimescale_herald.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Great Bell Stroke** | 3 Raw | — | Flip 2 coins. This attack does 30 damage times the number of heads. | `flip_times` n=2, each=30 |
| **Horizon Lance** | 4 Raw | 20 | If the opposing Vanguard has any crystals bound to it, choose 1 of them and discard it. | `discard_foe` n=1 |

*When the valley bells fall silent, a single scale continues to ring.*

<img src="../art/cards/core/chimescale_herald.png" width="160" alt="Chimescale Herald">

### COR 181/228 · Wyrm of the Last Peal • Lv. 41

**Creature** · Native · Exalted · **100 HP**

| | |
|---|---|
| Ascends from | Chimescale Herald |
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/wyrm_of_the_last_peal.png` |

**Ability: Breeze from the Infirmary** (On summon)

> When you put Wyrm of the Last Peal into play, remove 2 damage counters from each of your creatures. If a creature has fewer damage counters than that, remove all of them from that creature.

Effect: `heal_all` n=20

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Great Bell Stroke** | 3 Raw | — | Flip 2 coins. This attack does 30 damage times the number of heads. | `flip_times` n=2, each=30 |

*When the valley bells fall silent, a single scale continues to ring.*

<img src="../art/cards/core/wyrm_of_the_last_peal.png" width="160" alt="Wyrm of the Last Peal • Lv. 41">

### COR 182/228 · Wyrm of the Last Peal • Lv. 45

**Creature** · Native · Exalted · **100 HP**

| | |
|---|---|
| Ascends from | Chimescale Herald |
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/core/wyrm_of_the_last_peal.png` |

**Ability: Take the Watch** (Once a turn)

> Once during your turn (before your attack), if Wyrm of the Last Peal is in your Reserve, you may switch it with your Vanguard.

Effect: `step_in`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Great Bell Stroke** | 4 Raw | — | Flip 2 coins. This attack does 40 damage times the number of heads. | `flip_times` n=2, each=40 |

*When the valley bells fall silent, a single scale continues to ring.*

<img src="../art/cards/core/wyrm_of_the_last_peal.png" width="160" alt="Wyrm of the Last Peal • Lv. 45">

### COR 183/228 · Amber Buckler Beetle

**Creature** · Native · Ascended · **30 HP**

| | |
|---|---|
| Ascends from | Sealed Amber Fossil |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/amber_buckler_beetle.png` |

**Ability: Amber Buckler** (Always on)

> Whenever an attack (even your own) does damage to Amber Buckler Beetle (after applying Weakness and Resistance), that attack only does half the damage to Amber Buckler Beetle (rounded down to the nearest 10). (Any other effects of attacks still happen.) This ability stops working while Amber Buckler Beetle is Asleep, Confused, or Paralyzed.

Effect: `halve`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Copperclaw** | 1 Raw | 10 | — | — |

*An amber seal split open in the armory; the blades inside were still sharp.*

<img src="../art/cards/core/amber_buckler_beetle.png" width="160" alt="Amber Buckler Beetle">

### COR 185/228 · Relicwing Predator

**Creature** · Native · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Sealed Amber Fossil |
| Weakness | Grove (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/relicwing_predator.png` |

**Ability: Edict of the Amber Age** (Always on)

> No more Ascension cards can be played. This ability stops working while Relicwing Predator is Asleep, Confused, or Paralyzed.

Effect: `stasis`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Mantle Sweep** | 3 Raw | 30 | — | — |

*Broken archways funnel the wind beneath its wings just as the ancient builders intended.*

<img src="../art/cards/core/relicwing_predator.png" width="160" alt="Relicwing Predator">

## Core Set — Tactics

### COR 188/228 · False Archivist

**Tactic**

| | |
|---|---|
| Effect | `foe_reshuffle` id=cor-188, n=7, art=core/false_archivist |
| Finishes | Common |
| Picture | `art/cards/core/false_archivist.png` |

> Your opponent shuffles their hand into their deck, then draws 7 cards.

<img src="../art/cards/core/false_archivist.png" width="160" alt="False Archivist">

### COR 189/228 · Mira the Copyist

**Tactic**

| | |
|---|---|
| Effect | `draw` id=cor-189, n=2, art=core/mira_the_copyist |
| Finishes | Common, Rare, Starfall |
| Picture | `art/cards/core/mira_the_copyist.png` |

> Draw 2 cards.

<img src="../art/cards/core/mira_the_copyist.png" width="160" alt="Mira the Copyist">

### COR 190/228 · Brother Sable

**Tactic**

| | |
|---|---|
| Effect | `scoop` id=cor-190, to=deck, aim=bench, art=core/brother_sable |
| Finishes | Common |
| Picture | `art/cards/core/brother_sable.png` |

> Choose a creature in your Reserve. Shuffle it and any cards bound to it into your deck.

<img src="../art/cards/core/brother_sable.png" width="160" alt="Brother Sable">

### COR 191/228 · Pell the Motley

**Tactic**

| | |
|---|---|
| Effect | `afflict` id=cor-191, s=confused, who=self, art=core/pell_the_motley |
| Finishes | Common |
| Picture | `art/cards/core/pell_the_motley.png` |

> Your Vanguard is now Confused. Pell the Motley wants you to play him as a Base creature, but you can't. A mysterious creature not listed in The Gilded Bestiary. He asks kids around the world, “Who is cuter: Spark Kit or me?”

<img src="../art/cards/core/pell_the_motley.png" width="160" alt="Pell the Motley">

### COR 192/228 · Bellstar Effigy

**Tactic**

| | |
|---|---|
| Effect | `token_summon` id=cor-192, art=core/bellstar_effigy |
| Finishes | Common |
| Picture | `art/cards/core/bellstar_effigy.png` |

> Play Bellstar Effigy as if it were a Base creature. While in play, Bellstar Effigy counts as a creature (instead of a Tactic). Bellstar Effigy has no attacks, can't withdraw, and can't be Asleep, Confused, Paralyzed, or Poisoned. If Bellstar Effigy is defeated, it doesn't count as a defeated creature. At any time during your turn before your attack, you may discard Bellstar Effigy. (Use its Ability to do this.)

<img src="../art/cards/core/bellstar_effigy.png" width="160" alt="Bellstar Effigy">

### COR 193/228 · Sealed Amber Fossil

**Tactic**

| | |
|---|---|
| Effect | `token_summon` id=cor-193, art=core/sealed_amber_fossil |
| Finishes | Common |
| Picture | `art/cards/core/sealed_amber_fossil.png` |

> Play Sealed Amber Fossil as if it were a Base creature. While in play, Sealed Amber Fossil counts as a creature (instead of a Tactic). Sealed Amber Fossil has no attacks, can't withdraw, and can't be Asleep, Confused, Paralyzed, or Poisoned. If Sealed Amber Fossil is defeated, it doesn't count as a defeated creature. (Discard it anyway.) At any time during your turn before your attack, you may discard Sealed Amber Fossil from play. (Use its Ability to do this.)

<img src="../art/cards/core/sealed_amber_fossil.png" width="160" alt="Sealed Amber Fossil">

### COR 194/228 · Crystal Dowsing

**Tactic**

| | |
|---|---|
| Extra cost | discard 1 other card from your hand |
| Effect | `recover` id=cor-194, what=energy, n=2, art=core/crystal_dowsing |
| Finishes | Common, Rare, Starfall |
| Picture | `art/cards/core/crystal_dowsing.png` |

> Trade 1 of the other cards in your hand for up to 2 basic Crystals from your Ashes.

<img src="../art/cards/core/crystal_dowsing.png" width="160" alt="Crystal Dowsing">

### COR 195/228 · Deep-Vein Dowsing

**Tactic**

| | |
|---|---|
| Extra cost | discard 2 other cards from your hand |
| Effect | `recover` id=cor-195, what=energy, n=4, art=core/deep-vein_dowsing |
| Finishes | Common, Rare, Starfall |
| Picture | `art/cards/core/deep-vein_dowsing.png` |

> Trade 2 of the other cards in your hand for up to 4 basic Crystals from your Ashes.

<img src="../art/cards/core/deep-vein_dowsing.png" width="160" alt="Deep-Vein Dowsing">

### COR 196/228 · Prospector’s Compass

**Tactic**

| | |
|---|---|
| Effect | `search` id=cor-196, what=energy, art=core/prospectors_compass |
| Finishes | Common, Uncommon |
| Picture | `art/cards/core/prospectors_compass.png` |

> Search your deck for a basic Crystal and put it into your hand. Shuffle your deck afterward.

<img src="../art/cards/core/prospectors_compass.png" width="160" alt="Prospector’s Compass">

### COR 197/228 · Sever the Facet

**Tactic**

| | |
|---|---|
| Effect | `strip` id=cor-197, n=1, art=core/sever_the_facet |
| Finishes | Common |
| Picture | `art/cards/core/sever_the_facet.png` |

> Choose 1 crystal bound to 1 of your opponent's creatures and discard it.

<img src="../art/cards/core/sever_the_facet.png" width="160" alt="Sever the Facet">

### COR 198/228 · Shatter the Geode

**Tactic**

| | |
|---|---|
| Extra cost | discard 1 crystal bound to 1 of your creatures |
| Effect | `strip` id=cor-198, n=2, art=core/shatter_the_geode |
| Finishes | Common |
| Picture | `art/cards/core/shatter_the_geode.png` |

> Discard 1 crystal bound to 1 of your own creatures in order to choose 1 of your opponent's creatures and up to 2 crystals bound to it. Discard those crystals.

<img src="../art/cards/core/shatter_the_geode.png" width="160" alt="Shatter the Geode">

### COR 199/228 · Exchange of Places

**Tactic**

| | |
|---|---|
| Effect | `switch` id=cor-199, art=core/exchange_of_places |
| Finishes | Common, Rare, Starfall |
| Picture | `art/cards/core/exchange_of_places.png` |

> Switch 1 of your Reserve creatures with your Vanguard.

<img src="../art/cards/core/exchange_of_places.png" width="160" alt="Exchange of Places">

### COR 200/228 · Sanctuary of the Blue Lamp

**Tactic**

| | |
|---|---|
| Effect | `center` id=cor-200, art=core/sanctuary_of_the_blue_lamp |
| Finishes | Common |
| Picture | `art/cards/core/sanctuary_of_the_blue_lamp.png` |

> Remove all damage counters from all of your own creatures with damage counters on them, then discard all crystals bound to those creatures.

<img src="../art/cards/core/sanctuary_of_the_blue_lamp.png" width="160" alt="Sanctuary of the Blue Lamp">

### COR 201/228 · Lantern of Calling

**Tactic**

| | |
|---|---|
| Effect | `search` id=cor-201, what=unit, flip=true, show=true, may=true, art=core/lantern_of_calling |
| Finishes | Common |
| Picture | `art/cards/core/lantern_of_calling.png` |

> Flip a coin. If heads, you may search your deck for any Base creature or Ascension card. Show that card to your opponent, then put it into your hand. Shuffle your deck afterward.

<img src="../art/cards/core/lantern_of_calling.png" width="160" alt="Lantern of Calling">

### COR 202/228 · Recall Ribbon

**Tactic**

| | |
|---|---|
| Effect | `scoop` id=cor-202, art=core/recall_ribbon |
| Finishes | Common |
| Picture | `art/cards/core/recall_ribbon.png` |

> Choose 1 of your creatures in play and return its Base creature card to your hand. (Discard all cards bound to that card.)

<img src="../art/cards/core/recall_ribbon.png" width="160" alt="Recall Ribbon">

### COR 203/228 · Index of the Endless Library

**Tactic**

| | |
|---|---|
| Extra cost | discard 2 other cards from your hand |
| Effect | `search` id=cor-203, what=any, art=core/index_of_the_endless_library |
| Finishes | Common, Rare, Starfall |
| Picture | `art/cards/core/index_of_the_endless_library.png` |

> Discard 2 of the other cards from your hand in order to search your deck for any card and put it into your hand. Shuffle your deck afterward.

<img src="../art/cards/core/index_of_the_endless_library.png" width="160" alt="Index of the Endless Library">

### COR 204/228 · The Gilded Bestiary

**Tactic**

| | |
|---|---|
| Effect | `scry` id=cor-204, n=5, art=core/the_gilded_bestiary |
| Finishes | Common |
| Picture | `art/cards/core/the_gilded_bestiary.png` |

> Look at up to 5 cards from the top of your deck and rearrange them as you like.

<img src="../art/cards/core/the_gilded_bestiary.png" width="160" alt="The Gilded Bestiary">

### COR 205/228 · Ruby Spur

**Tactic**

| | |
|---|---|
| Effect | `expiring_gear` id=cor-205, gear=dmg, n=10, expire=end_own, art=core/ruby_spur |
| Finishes | Common |
| Picture | `art/cards/core/ruby_spur.png` |

> Bind Ruby Spur to your Vanguard. At the end of your turn, discard Ruby Spur. If this creature's attack does damage to any Vanguard (after applying Weakness and Resistance), the attack does 10 more damage to that Vanguard.

<img src="../art/cards/core/ruby_spur.png" width="160" alt="Ruby Spur">

### COR 206/228 · Aegis Brooch

**Tactic**

| | |
|---|---|
| Effect | `expiring_gear` id=cor-206, gear=armor, n=20, expire=end_foe, art=core/aegis_brooch |
| Finishes | Common |
| Picture | `art/cards/core/aegis_brooch.png` |

> Bind Aegis Brooch to 1 of your creatures. At the end of your opponent's next turn, discard Aegis Brooch. Damage done to that creature by attacks is reduced by 20 (after applying Weakness and Resistance).

<img src="../art/cards/core/aegis_brooch.png" width="160" alt="Aegis Brooch">

### COR 207/228 · Relic Seeker’s Rod

**Tactic**

| | |
|---|---|
| Extra cost | discard 2 other cards from your hand |
| Effect | `recover` id=cor-207, what=tactic, n=1, art=core/relic_seekers_rod |
| Finishes | Common, Rare, Starfall |
| Picture | `art/cards/core/relic_seekers_rod.png` |

> Discard 2 of the other cards from your hand in order to put a Tactic from your Ashes into your hand.

<img src="../art/cards/core/relic_seekers_rod.png" width="160" alt="Relic Seeker’s Rod">

### COR 208/228 · Summon the West Wind

**Tactic**

| | |
|---|---|
| Effect | `gust` id=cor-208, art=core/summon_the_west_wind |
| Finishes | Common |
| Picture | `art/cards/core/summon_the_west_wind.png` |

> Choose 1 of your opponent's Reserve creatures and switch it with their Vanguard.

<img src="../art/cards/core/summon_the_west_wind.png" width="160" alt="Summon the West Wind">

### COR 209/228 · Rite of Unmaking

**Tactic**

| | |
|---|---|
| Effect | `devolve` id=cor-209, rank=choose, aim=evolved, to=grave, art=core/rite_of_unmaking |
| Finishes | Common |
| Picture | `art/cards/core/rite_of_unmaking.png` |

> Choose 1 of your own creatures in play and a stage (Ascended or Exalted). Discard all Ascension cards of that stage or higher bound to that creature. That creature is no longer Asleep, Confused, Paralyzed, Poisoned, or anything else that might be the result of an attack (just as if you had ascended it).

<img src="../art/cards/core/rite_of_unmaking.png" width="160" alt="Rite of Unmaking">

### COR 210/228 · Dewglass Phial

**Tactic**

| | |
|---|---|
| Effect | `heal` id=cor-210, n=20, art=core/dewglass_phial |
| Finishes | Common, Rare, Starfall |
| Picture | `art/cards/core/dewglass_phial.png` |

> Remove 2 damage counters from 1 of your creatures. If that creature has fewer damage counters than that, remove all of them.

<img src="../art/cards/core/dewglass_phial.png" width="160" alt="Dewglass Phial">

### COR 211/228 · Moonwell Elixir

**Tactic**

| | |
|---|---|
| Extra cost | discard 1 crystal bound to 1 of your creatures |
| Effect | `heal` id=cor-211, n=40, art=core/moonwell_elixir |
| Finishes | Common |
| Picture | `art/cards/core/moonwell_elixir.png` |

> Discard 1 crystal bound to 1 of your own creatures in order to remove 4 damage counters from that creature. If the creature has fewer damage counters than that, remove all of them.

<img src="../art/cards/core/moonwell_elixir.png" width="160" alt="Moonwell Elixir">

### COR 212/228 · Panacea Bell

**Tactic**

| | |
|---|---|
| Effect | `cure` id=cor-212, art=core/panacea_bell |
| Finishes | Common |
| Picture | `art/cards/core/panacea_bell.png` |

> Your Vanguard is no longer Asleep, Confused, Paralyzed, or Poisoned.

<img src="../art/cards/core/panacea_bell.png" width="160" alt="Panacea Bell">

### COR 213/228 · Rekindling Rite

**Tactic**

| | |
|---|---|
| Effect | `revive` id=cor-213, half=true, art=core/rekindling_rite |
| Finishes | Common |
| Picture | `art/cards/core/rekindling_rite.png` |

> Put 1 Base creature card from your Ashes into your Reserve. Put damage counters on that creature equal to half its HP (rounded down to the nearest 10). (You can't play Rekindling Rite if your Reserve is full.)

<img src="../art/cards/core/rekindling_rite.png" width="160" alt="Rekindling Rite">

### COR 214/228 · The Mender’s Bargain

**Tactic**

| | |
|---|---|
| Extra cost | shuffle 2 other cards from your hand into your deck |
| Effect | `draw` id=cor-214, n=1, art=core/the_menders_bargain |
| Finishes | Common |
| Picture | `art/cards/core/the_menders_bargain.png` |

> Shuffle 2 of the other cards from your hand into your deck in order to draw a card.

<img src="../art/cards/core/the_menders_bargain.png" width="160" alt="The Mender’s Bargain">

### COR 215/228 · Reed of Returning

**Tactic**

| | |
|---|---|
| Effect | `revive` id=cor-215, who=foe, art=core/reed_of_returning |
| Finishes | Common |
| Picture | `art/cards/core/reed_of_returning.png` |

> Choose 1 Base creature card from your opponent's Ashes and put it into their Reserve. (You can't play Reed of Returning if your opponent's Reserve is full.)

<img src="../art/cards/core/reed_of_returning.png" width="160" alt="Reed of Returning">

### COR 216/228 · The Dice Witch

**Tactic**

| | |
|---|---|
| Effect | `reshuffle` id=cor-216, n=8, tails=1, art=core/the_dice_witch |
| Finishes | Common |
| Picture | `art/cards/core/the_dice_witch.png` |

> Shuffle your hand into your deck. Flip a coin. If heads, draw 8 cards. If tails, draw 1 card.

<img src="../art/cards/core/the_dice_witch.png" width="160" alt="The Dice Witch">

### COR 217/228 · Wheel of Return

**Tactic**

| | |
|---|---|
| Effect | `topdeck` id=cor-217, what=any, flip=true, art=core/wheel_of_return |
| Finishes | Common |
| Picture | `art/cards/core/wheel_of_return.png` |

> Flip a coin. If heads, put a card in your Ashes on top of your deck.

<img src="../art/cards/core/wheel_of_return.png" width="160" alt="Wheel of Return">

## Core Set — Divine Tactics

### COR 218/228 · High Archivist Oriel

**Divine Tactic**

| | |
|---|---|
| Effect | `discard_draw` id=cor-218, n=7, art=core/high_archivist_oriel |
| Finishes | Common, Rare, Sigil |
| Picture | `art/cards/core/high_archivist_oriel.png` |

> Discard your hand, then draw 7 cards.

<img src="../art/cards/core/high_archivist_oriel.png" width="160" alt="High Archivist Oriel">

### COR 219/228 · Tollgate Witch

**Divine Tactic**

| | |
|---|---|
| Effect | `purge` id=cor-219, what=tactic, art=core/tollgate_witch |
| Finishes | Common, Rare, Sigil |
| Picture | `art/cards/core/tollgate_witch.png` |

> You and your opponent show each other your hands, then shuffle all the Tactics from your hands into your decks.

<img src="../art/cards/core/tollgate_witch.png" width="160" alt="Tollgate Witch">

### COR 220/228 · Familiar Broker

**Divine Tactic**

| | |
|---|---|
| Effect | `broker` id=cor-220, art=core/familiar_broker |
| Finishes | Common, Rare, Sigil |
| Picture | `art/cards/core/familiar_broker.png` |

> Trade 1 of the Base creature or Ascension cards in your hand for 1 of the Base creature or Ascension cards from your deck. Show both cards to your opponent. Shuffle your deck afterward.

<img src="../art/cards/core/familiar_broker.png" width="160" alt="Familiar Broker">

### COR 221/228 · Rite of Coronation

**Divine Tactic**

| | |
|---|---|
| Effect | `leap` id=cor-221, art=core/rite_of_coronation |
| Finishes | Common, Rare, Sigil |
| Picture | `art/cards/core/rite_of_coronation.png` |

> Put an Exalted card from your hand on the matching Base creature. You can only play this card when you would be allowed to ascend that creature anyway.

<img src="../art/cards/core/rite_of_coronation.png" width="160" alt="Rite of Coronation">

## Core Set — Energy

### COR 222/228 · Grove Crystal

**Energy** · Grove Crystal

| | |
|---|---|
| Provides | 1 Grove |
| Finishes | Common, Uncommon, Rare |
| Picture | `art/cards/core/grove_crystal.png` |

> Provides 1 Grove Aether.

<img src="../art/cards/core/grove_crystal.png" width="160" alt="Grove Crystal">

### COR 223/228 · Ember Crystal

**Energy** · Ember Crystal

| | |
|---|---|
| Provides | 1 Ember |
| Finishes | Common, Uncommon, Rare |
| Picture | `art/cards/core/ember_crystal.png` |

> Provides 1 Ember Aether.

<img src="../art/cards/core/ember_crystal.png" width="160" alt="Ember Crystal">

### COR 224/228 · Tide Crystal

**Energy** · Tide Crystal

| | |
|---|---|
| Provides | 1 Tide |
| Finishes | Common, Uncommon, Rare |
| Picture | `art/cards/core/tide_crystal.png` |

> Provides 1 Tide Aether.

<img src="../art/cards/core/tide_crystal.png" width="160" alt="Tide Crystal">

### COR 225/228 · Storm Crystal

**Energy** · Storm Crystal

| | |
|---|---|
| Provides | 1 Storm |
| Finishes | Common, Uncommon, Rare |
| Picture | `art/cards/core/storm_crystal.png` |

> Provides 1 Storm Aether.

<img src="../art/cards/core/storm_crystal.png" width="160" alt="Storm Crystal">

### COR 226/228 · Stone Crystal

**Energy** · Stone Crystal

| | |
|---|---|
| Provides | 1 Stone |
| Finishes | Common, Uncommon, Rare |
| Picture | `art/cards/core/stone_crystal.png` |

> Provides 1 Stone Aether.

<img src="../art/cards/core/stone_crystal.png" width="160" alt="Stone Crystal">

### COR 227/228 · Void Crystal

**Energy** · Void Crystal

| | |
|---|---|
| Provides | 1 Void |
| Finishes | Common, Uncommon, Rare |
| Picture | `art/cards/core/void_crystal.png` |

> Provides 1 Void Aether.

<img src="../art/cards/core/void_crystal.png" width="160" alt="Void Crystal">

### COR 228/228 · Twin Geode

**Energy** · Native Crystal

| | |
|---|---|
| Provides | 2 Raw |
| Finishes | Common, Uncommon, Rare |
| Picture | `art/cards/core/twin_geode.png` |

> Provides 2 Raw Aether.

<img src="../art/cards/core/twin_geode.png" width="160" alt="Twin Geode">

## Darkness Invasion — Ember creatures

### DIN 001/211 · Coalback Pup • Lv. 12

**Creature** · Ember · Base · **40 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/coalback_pup_lv_12.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Reckless Lunge** | 1 Raw | 20 | Flip a coin. If tails, this attack does nothing. | `flip_fail` |
| **Cast a Coal** | 1 Ember + 1 Raw | 30 | Discard an Ember Crystal bound to Coalback Pup or this attack does nothing. | — |

*It carries the village forge on its back. The brass lantern at its collar stays lit even in rain.*

<img src="../art/cards/din/coalback_pup_lv_12.png" width="160" alt="Coalback Pup • Lv. 12">

### DIN 002/211 · Slagmaw Hound • Lv. 35

**Creature** · Ember · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Coalback Pup |
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/slagmaw_hound_lv_35.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Topple the Standard** | 2 Ember + 1 Raw | 50 | Slagmaw Hound does 20 damage to itself. | `recoil` n=20 |

*It carries the village forge on its back. The brass lantern at its collar stays lit even in rain.*

<img src="../art/cards/din/slagmaw_hound_lv_35.png" width="160" alt="Slagmaw Hound • Lv. 35">

### DIN 003/211 · Crucible Imp • Lv. 18

**Creature** · Ember · Base · **50 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/crucible_imp_lv_18.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Furnace Gauntlet** | 1 Ember | 20 | — | — |
| **Sootfall** | 2 Ember | 20 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |

*Glassblowers trade scraps of ruby glass for a puff of its white-hot breath.*

<img src="../art/cards/din/crucible_imp_lv_18.png" width="160" alt="Crucible Imp • Lv. 18">

### DIN 004/211 · Kiln Newt • Lv. 12

**Creature** · Ember · Base · **50 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/kiln_newt_lv_12.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wardhound’s Warning** | 1 Raw | — | During your opponent's next turn, any damage done by attacks from the opposing Vanguard is reduced by 10 (before applying Weakness and Resistance). | `brace` n=10 |
| **Cinderlash** | 2 Ember | 30 | — | — |

*The first kiln was built around a sleeping egg. Its descendants still answer the potters’ bells.*

<img src="../art/cards/din/kiln_newt_lv_12.png" width="160" alt="Kiln Newt • Lv. 12">

### DIN 005/211 · Hearthwick Fox • Lv. 13

**Creature** · Ember · Base · **50 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/hearthwick_fox_lv_13.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Will-o'-Wick** | 2 Ember | 10 | Before doing damage, you may switch the opposing Vanguard with 1 of your opponent's Reserve creatures. | `pull` before=true, may=true |

*Each flame it tends marks a promise still kept by a household.*

<img src="../art/cards/din/hearthwick_fox_lv_13.png" width="160" alt="Hearthwick Fox • Lv. 13">

### DIN 006/211 · Candlehoof Foal • Lv. 8

**Creature** · Ember · Base · **40 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/candlehoof_foal_lv_8.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Shatterstep** | 1 Raw | 10 | — | — |
| **Festival Sparks** | 1 Ember | 20 | Flip a coin. If tails, discard 1 crystal bound to Candlehoof Foal. | `discard_self` n=1, flip=tails |

*Its hoofprints burn just long enough for a lost rider to follow them home.*

<img src="../art/cards/din/candlehoof_foal_lv_8.png" width="160" alt="Candlehoof Foal • Lv. 8">

### DIN 007/211 · Pyrecrest Courser • Lv. 30

**Creature** · Ember · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Candlehoof Foal |
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/pyrecrest_courser_lv_30.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pyre Gallop** | 1 Ember | 10 | You may discard up to 2 Ember Crystals bound to Pyrecrest Courser. If you do, this attack does 20 more damage for each Ember Crystal you discarded. | `discard_for_damage` elem=ember, max=2, each=20 |
| **Courser's Kick** | 2 Raw | 20 | Your opponent switches the opposing Vanguard with 1 of their Reserve creatures. | `switch_foe` |

*Its hoofprints burn just long enough for a lost rider to follow them home.*

<img src="../art/cards/din/pyrecrest_courser_lv_30.png" width="160" alt="Pyrecrest Courser • Lv. 30">

### DIN 008/211 · Crucible Imp • Lv. 27

**Creature** · Ember · Base · **60 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/crucible_imp_lv_27.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Feed the Crucible** | 1 Ember | 10 | When you use this attack, you may discard any number of Ember Crystals bound to your creatures in play. This attack does 10 damage plus 10 more damage for each Ember Crystal you discarded in this way. | `discard_for_damage` elem=ember, from=all, max=99, each=10 |
| **Molten Gauntlet** | 2 Ember + 1 Raw | 40 | — | — |

*Glassblowers trade scraps of ruby glass for a puff of its white-hot breath.*

<img src="../art/cards/din/crucible_imp_lv_27.png" width="160" alt="Crucible Imp • Lv. 27">

### DIN 009/211 · Kiln Newt • Lv. 9

**Creature** · Ember · Base · **40 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/kiln_newt_lv_9.png` |

**Ability: Gather the Coals** (Once a turn)

> Once during your turn (before your attack), you may take 1 Ember Crystal bound to 1 of your other creatures and bind it to Kiln Newt. This ability can't be used if Kiln Newt is Asleep, Confused, or Paralyzed.

Effect: `move_energy` elem=ember, to=self

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ember Tail** | 1 Ember | 20 | — | — |

*The first kiln was built around a sleeping egg. Its descendants still answer the potters’ bells.*

<img src="../art/cards/din/kiln_newt_lv_9.png" width="160" alt="Kiln Newt • Lv. 9">

### DIN 010/211 · Dark Cindercrest Drake • Lv. 23

**Creature** · Ember · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Kiln Newt |
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_cindercrest_drake_lv_23.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Cinder Lash** | 2 Raw | 20 | — | — |
| **Kiln Shot** | 3 Ember | 70 | Use this attack only if there are any Ember Crystals bound to Dark Cindercrest Drake. Flip a coin. If heads, discard 1 of those crystals. If tails, this attack does nothing (not even damage). | `only_if_energy` elem=ember; `either` heads=[{"op": "discard_self", "n": 1, "elem": "ember"}], tails=[{"op": "fail"}] |

*Fed on black coal, its tail-flame burns without light.*

<img src="../art/cards/din/dark_cindercrest_drake_lv_23.png" width="160" alt="Dark Cindercrest Drake • Lv. 23">

### DIN 011/211 · Dark Crownfire Wyrm • Lv. 38

**Creature** · Ember · Exalted · **80 HP**

| | |
|---|---|
| Ascends from | Dark Cindercrest Drake • Lv. 23 |
| Weakness | Tide (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/dark_crownfire_wyrm_lv_38.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Talon Flick** | 1 Raw | 10 | — | — |
| **Volley of the Black Kiln** | 2 Ember | — | Flip a number of coins equal to the number of Ember Crystals bound to Dark Crownfire Wyrm. This attack does 50 damage times the number of heads. Discard a number of Ember Crystals bound to Dark Crownfire Wyrm equal to the number of heads. | `flip_times` n=attached, elem=ember, each=50, discard=true |

*The kiln it was hatched in had its bells cut down. It answers no potter now.*

<img src="../art/cards/din/dark_crownfire_wyrm_lv_38.png" width="160" alt="Dark Crownfire Wyrm • Lv. 38">

### DIN 012/211 · Candlehoof Foal • Lv. 15

**Creature** · Ember · Base · **50 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/candlehoof_foal_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Cast a Coal** | 1 Ember + 1 Raw | 30 | Discard 1 Ember Crystal bound to Candlehoof Foal in order to use this attack. | — |

*Its hoofprints burn just long enough for a lost rider to follow them home.*

<img src="../art/cards/din/candlehoof_foal_lv_15.png" width="160" alt="Candlehoof Foal • Lv. 15">

### DIN 013/211 · Dark Pyrecrest Courser • Lv. 24

**Creature** · Ember · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Candlehoof Foal |
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_pyrecrest_courser_lv_24.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Hind Hoof** | 2 Raw | 20 | — | — |
| **Pillar of the Pyre** | 2 Ember | 30 | You may discard 1 Ember Crystal bound to Dark Pyrecrest Courser when you use this attack. If you do and if your opponent has any Reserve creatures, choose 1 of them and this attack does 10 damage to it. (Don't apply Weakness and Resistance for Reserve creatures.) | `discard_for_damage` elem=ember, max=1, each=10, to=bench |

*It gallops the old toll roads at night, trailing a pyre the wind cannot put out.*

<img src="../art/cards/din/dark_pyrecrest_courser_lv_24.png" width="160" alt="Dark Pyrecrest Courser • Lv. 24">

### DIN 014/211 · Dark Ember Prism Familiar • Lv. 23

**Creature** · Ember · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Prism Kit |
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_ember_prism_familiar_lv_23.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Reckon the Scars** | 1 Raw | 10 | Does 10 damage plus 10 more damage for each damage counter on Dark Ember Prism Familiar. | `per_damage` n=10 |
| **Toy with the Flame** | 2 Ember | 30 | Use this attack only if there are any Ember Crystals bound to Dark Ember Prism Familiar. Flip a coin. If heads, discard 1 of those crystals and this attack does 30 damage plus 20 more damage; if tails, this attack does 30 damage. | `only_if_energy` elem=ember; `either` heads=[{"op": "plus", "n": 20}, {"op": "discard_self", "n": 1, "elem": "ember"}] |

*It warms only those who carry a black lantern.*

<img src="../art/cards/din/dark_ember_prism_familiar_lv_23.png" width="160" alt="Dark Ember Prism Familiar • Lv. 23">

### DIN 015/211 · Dark Ninewick Vixen • Lv. 28

**Creature** · Ember · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Hearthwick Fox |
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_ninewick_vixen_lv_28.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Riddle of the Vixen** | 1 Ember | — | Your opponent flips a coin. If tails, your opponent doesn't draw a card at the beginning of their next turn. | `skip_draw` |
| **Nine Wicks Ablaze** | 2 Ember + 1 Raw | — | Flip 9 coins. This attack does 10 damage times the number of heads. | `flip_times` n=9, each=10 |

*Nine wicks, nine riddles, and never a household promise kept.*

<img src="../art/cards/din/dark_ninewick_vixen_lv_28.png" width="160" alt="Dark Ninewick Vixen • Lv. 28">

### DIN 016/211 · Coalback Pup • Lv. 16

**Creature** · Ember · Base · **50 HP**

| | |
|---|---|
| Weakness | Tide (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/coalback_pup_lv_16.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Fetch from the Market** | 2 Raw | — | Flip a coin. If heads, search your deck for a Tactic, reveal it, and put it into your hand. Shuffle your deck afterwards. | `fetch` what=tactic, flip=heads |
| **Cast a Coal** | 1 Ember + 1 Raw | 30 | Discard 1 Ember Crystal bound to Coalback Pup in order to use this attack. | — |

*It carries the village forge on its back. The brass lantern at its collar stays lit even in rain.*

<img src="../art/cards/din/coalback_pup_lv_16.png" width="160" alt="Coalback Pup • Lv. 16">

### DIN 017/211 · Crown of Ash Phoenix Prime • Lv. 40

**Creature** · Ember · Base · **80 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/crown_of_ash_phoenix_prime_lv_40.png` |
| Other data | prize=2 |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Parch the Wells** | 2 Ember | — | Choose 1 of your opponent's creatures and flip a coin until you get tails. For each heads, discard 1 Tide Crystal bound to that creature, if any. | `discard_foe` who=choose, n=until, elem=tide |
| **Wing of Ash** | 3 Ember + 1 Raw | 50 | — | — |

*Its crown outlasts each fiery passing, waiting in the ashes for another brow.*

<img src="../art/cards/din/crown_of_ash_phoenix_prime_lv_40.png" width="160" alt="Crown of Ash Phoenix Prime • Lv. 40">

## Darkness Invasion — Tide creatures

### DIN 018/211 · Brassbell Page • Lv. 14

**Creature** · Tide · Base · **50 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/brassbell_page_lv_14.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Runefang** | 1 Tide | 10 | — | — |
| **Helm Bash** | 1 Tide + 1 Raw | 20 | — | — |

*In the sunken quarter, divers signal through brass helmets. A third peal means the admiral has opened the floodgates.*

<img src="../art/cards/din/brassbell_page_lv_14.png" width="160" alt="Brassbell Page • Lv. 14">

### DIN 019/211 · Fathom Diver • Lv. 24

**Creature** · Tide · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Brassbell Page |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/fathom_diver_lv_24.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pearl Snare** | 1 Tide | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Ride the Ninth Wave** | 2 Tide | 30 | — | — |

*In the sunken quarter, divers signal through brass helmets. A third peal means the admiral has opened the floodgates.*

<img src="../art/cards/din/fathom_diver_lv_24.png" width="160" alt="Fathom Diver • Lv. 24">

### DIN 020/211 · Ferryback Familiar • Lv. 24

**Creature** · Tide · Base · **60 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/ferryback_familiar_lv_24.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Chapel Refrain** | 1 Raw | — | Flip a coin. If heads, the opposing Vanguard is now Asleep. | `status` s=asleep, flip=heads |
| **Ride the Ninth Wave** | 2 Tide | 30 | — | — |

*A brass lamp at its prow shows stranded travelers the safe channel.*

<img src="../art/cards/din/ferryback_familiar_lv_24.png" width="160" alt="Ferryback Familiar • Lv. 24">

### DIN 021/211 · Cistern Diviner • Lv. 28

**Creature** · Tide · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Wellwater Novice |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/cistern_diviner_lv_28.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Weight of the Unseen** | 1 Void + 1 Raw | 10 | Does 10 more damage for each crystal bound to the opposing Vanguard. | `per_foe_energy` n=10 |
| **Diviner's Wave** | 2 Tide + 1 Raw | 40 | — | — |

*The order listens for answers by lowering a silver cup into a sealed well.*

<img src="../art/cards/din/cistern_diviner_lv_28.png" width="160" alt="Cistern Diviner • Lv. 28">

### DIN 022/211 · Eddy Warden • Lv. 30

**Creature** · Tide · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Ripple Mote |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/eddy_warden_lv_30.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Eddy Swirl** | 2 Tide | — | Flip a coin. If heads, the opposing Vanguard is now Confused. If tails, the opposing Vanguard is now Asleep. | `status_either` heads=confused, tails=asleep |
| **Rampart Fall** | 1 Tide + 2 Raw | 20 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*A spiral appears in still water wherever the current court is about to convene.*

<img src="../art/cards/din/eddy_warden_lv_30.png" width="160" alt="Eddy Warden • Lv. 30">

### DIN 023/211 · Maelstrom Regent • Lv. 40

**Creature** · Tide · Exalted · **80 HP**

| | |
|---|---|
| Ascends from | Eddy Warden |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/maelstrom_regent_lv_40.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Titan’s Signet** | 2 Tide | 30 | — | — |
| **Open the Sluice** | 3 Tide | 40 | Does 10 more damage for each Tide Crystal bound to Maelstrom Regent but not used to pay for this attack's Aether cost. You can't add more than 20 damage in this way. | `extra_energy` n=10, elem=tide, max=2 |

*A spiral appears in still water wherever the current court is about to convene.*

<img src="../art/cards/din/maelstrom_regent_lv_40.png" width="160" alt="Maelstrom Regent • Lv. 40">

### DIN 024/211 · Pearl Latch • Lv. 16

**Creature** · Tide · Base · **50 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/pearl_latch_lv_16.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pearl Spout** | 1 Tide + 1 Raw | 20 | Does 10 more damage for each Tide Crystal bound to Pearl Latch but not used to pay for this attack's Aether cost. You can't add more than 20 damage in this way. | `extra_energy` n=10, elem=tide, max=2 |

*Pearl fishers know the click of a living gate closing on the tide.*

<img src="../art/cards/din/pearl_latch_lv_16.png" width="160" alt="Pearl Latch • Lv. 16">

### DIN 025/211 · Keyclaw Hatchling • Lv. 17

**Creature** · Tide · Base · **40 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/keyclaw_hatchling_lv_17.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pearl Snare** | 1 Tide | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Fall of the Portcullis** | 1 Tide + 2 Raw | 30 | — | — |

*A locksmith at the harbor pays handsomely for its discarded claws.*

<img src="../art/cards/din/keyclaw_hatchling_lv_17.png" width="160" alt="Keyclaw Hatchling • Lv. 17">

### DIN 026/211 · Lockbreaker Crab • Lv. 33

**Creature** · Tide · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Keyclaw Hatchling |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/lockbreaker_crab_lv_33.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Briny Hoard** | 1 Tide | — | Flip a coin. If heads, search your deck for up to 3 Tide Crystals and bind them to Lockbreaker Crab. | `attach_from_deck` elem=tide, n=3, to=self, flip=heads |
| **Two-Edged Claws** | 4 Tide | 80 | During your opponent's next turn, all damage done to Lockbreaker Crab is doubled. | `expose` |

*A locksmith at the harbor pays handsomely for its discarded claws.*

<img src="../art/cards/din/lockbreaker_crab_lv_33.png" width="160" alt="Lockbreaker Crab • Lv. 33">

### DIN 027/211 · Compass Shard • Lv. 17

**Creature** · Tide · Base · **50 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/compass_shard_lv_17.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wayfinder's Beam** | 1 Tide | 10 | During your opponent's next turn, your Tide creatures that have damage counters on them have no Weakness. | `shelter` elem=tide |
| **Compass Spin** | 1 Tide + 1 Raw | 20 | — | — |

*Its facets turn toward a star that appears on no sailor’s chart.*

<img src="../art/cards/din/compass_shard_lv_17.png" width="160" alt="Compass Shard • Lv. 17">

### DIN 028/211 · Brassbell Page • Lv. 15

**Creature** · Tide · Base · **50 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/brassbell_page_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gathered Tide** | 1 Tide | — | During your next turn, Brassbell Page's Bell Mallet attack's base damage is tripled. | `charge` mult=3 |
| **Bell Mallet** | 1 Raw | 10 | — | — |

*In the sunken quarter, divers signal through brass helmets. A third peal means the admiral has opened the floodgates.*

<img src="../art/cards/din/brassbell_page_lv_15.png" width="160" alt="Brassbell Page • Lv. 15">

### DIN 029/211 · Ripple Mote • Lv. 15

**Creature** · Tide · Base · **50 HP**

| | |
|---|---|
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/ripple_mote_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pearl Snare** | 1 Tide | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*A spiral appears in still water wherever the current court is about to convene.*

<img src="../art/cards/din/ripple_mote_lv_15.png" width="160" alt="Ripple Mote • Lv. 15">

### DIN 030/211 · Rimewhisker Pup • Lv. 10

**Creature** · Tide · Base · **50 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/rimewhisker_pup_lv_10.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wardhound’s Warning** | 1 Raw | — | During your opponent's next turn, any damage done to Rimewhisker Pup by attacks from the opposing Vanguard is reduced by 10 (before applying Weakness and Resistance). | `brace` n=10 |
| **Glacier Needle** | 2 Tide | 20 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*Under the ice its song follows the old roads swallowed by the sea.*

<img src="../art/cards/din/rimewhisker_pup_lv_10.png" width="160" alt="Rimewhisker Pup • Lv. 10">

### DIN 031/211 · Glacier Selkie • Lv. 24

**Creature** · Tide · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Rimewhisker Pup |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/glacier_selkie_lv_24.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Long Floe Sleep** | 2 Raw | — | Remove all damage counters from Glacier Selkie. Glacier Selkie is no longer Confused, Paralyzed, or Poisoned. Glacier Selkie is now Asleep. | `heal_self` all=true, cure=["poison", "confused", "paralyzed"]; `status` s=asleep, who=self |
| **Polar Tide** | 3 Tide | 30 | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |

*Under the ice its song follows the old roads swallowed by the sea.*

<img src="../art/cards/din/glacier_selkie_lv_24.png" width="160" alt="Glacier Selkie • Lv. 24">

### DIN 032/211 · Brinequill Fry • Lv. 20

**Creature** · Tide · Base · **40 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/brinequill_fry_lv_20.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Slip into the Reef** | 1 Raw | — | Flip a coin. If heads, prevent all effects of attacks, including damage, done to Brinequill Fry during your opponent's next turn. | `veil` flip=heads |
| **Sluice Bolt** | 1 Tide | 10 | Does 10 more damage for each Tide Crystal bound to Brinequill Fry but not used to pay for this attack's Aether cost. You can't add more than 20 damage in this way. | `extra_energy` n=10, elem=tide, max=2 |

*Its shed spines serve as pens for charts that must be written underwater.*

<img src="../art/cards/din/brinequill_fry_lv_20.png" width="160" alt="Brinequill Fry • Lv. 20">

### DIN 033/211 · Reef Quillwyrm • Lv. 26

**Creature** · Tide · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Brinequill Fry |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/reef_quillwyrm_lv_26.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Quill Depth Charge** | 2 Tide | 20 | Does 10 damage for each Tide Crystal bound to Reef Quillwyrm but not used to pay for this attack's Aether cost to your opponent's Reserve creatures in any way you like. You can't do more than 20 damage in this way. (Don't apply Weakness or Resistance for Reserve creatures.) | `extra_energy` n=10, elem=tide, max=2, to=bench |

*Its shed spines serve as pens for charts that must be written underwater.*

<img src="../art/cards/din/reef_quillwyrm_lv_26.png" width="160" alt="Reef Quillwyrm • Lv. 26">

### DIN 034/211 · Spiral Reliquary Snail • Lv. 22

**Creature** · Tide · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Sealed Amber Fossil |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/spiral_reliquary_snail_lv_22.png` |

**Ability: Lead to the Amber** (Once a turn)

> Once during your turn (before your attack), you may flip a coin. If heads, put 1 Sealed Amber Fossil from your Ashes into your hand. This ability can't be used if Spiral Reliquary Snail is Asleep, Confused, or Paralyzed.

Effect: `salvage` card=Sealed Amber Fossil, flip=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ride the Ninth Wave** | 2 Tide | 30 | — | — |

*The spiral in its shell records a tide older than the moon.*

<img src="../art/cards/din/spiral_reliquary_snail_lv_22.png" width="160" alt="Spiral Reliquary Snail • Lv. 22">

### DIN 035/211 · Brassbell Page • Lv. 16

**Creature** · Tide · Base · **50 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/brassbell_page_lv_16.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Brass Shell Bash** | 2 Raw | 20 | — | — |

*In the sunken quarter, divers signal through brass helmets. A third peal means the admiral has opened the floodgates.*

<img src="../art/cards/din/brassbell_page_lv_16.png" width="160" alt="Brassbell Page • Lv. 16">

### DIN 036/211 · Dark Fathom Diver • Lv. 21

**Creature** · Tide · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Brassbell Page |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_fathom_diver_lv_21.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Twofold Rebuke** | 1 Tide | — | Flip 2 coins. This attack does 10 damage times the number of heads. | `flip_times` n=2, each=10 |
| **Mirrored Shell** | 1 Tide + 1 Raw | — | If an attack does damage to Dark Fathom Diver during your opponent's next turn (even if Dark Fathom Diver is defeated), Dark Fathom Diver attacks the opposing Vanguard for an equal amount of damage. | `reflect` |

*Its brass shell has been polished into a mirror that turns every blow back.*

<img src="../art/cards/din/dark_fathom_diver_lv_21.png" width="160" alt="Dark Fathom Diver • Lv. 21">

### DIN 037/211 · Dark Admiral of the Drowned Bells • Lv. 28

**Creature** · Tide · Exalted · **70 HP**

| | |
|---|---|
| Ascends from | Dark Fathom Diver • Lv. 21 |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/dark_admiral_of_the_drowned_bells_lv_28.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Drowned Bell Cannonade** | 2 Tide | 30 | Does 30 damage plus 20 more damage for each Tide Crystal bound to Dark Admiral of the Drowned Bells but not used to pay for this attack. You can't add more than 40 damage in this way. | `extra_energy` n=20, elem=tide, max=2 |
| **Cannonade Ram** | 1 Tide + 2 Raw | 40 | Dark Admiral of the Drowned Bells does 10 damage to itself. Flip a coin. If heads, prevent all damage done to Dark Admiral of the Drowned Bells during your opponent's next turn. (Any other effects of attacks still happen.) | `recoil` n=10; `shield` flip=heads |

*The drowned bells in its cannons ring once, and the harbor walls give way.*

<img src="../art/cards/din/dark_admiral_of_the_drowned_bells_lv_28.png" width="160" alt="Dark Admiral of the Drowned Bells • Lv. 28">

### DIN 038/211 · Brinecurl Larva • Lv. 6

**Creature** · Tide · Base · **30 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/brinecurl_larva_lv_6.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Helpless Thrash** | 1 Raw | 10 | — | — |
| **Leap to the Ninth Wave** | 3 Tide | — | Search your deck for an Ascension card named Ninth Wave Kraken Prime or Dark Ninth Wave Kraken Prime and put it on Brinecurl Larva. (This counts as ascending Brinecurl Larva.) Shuffle your deck afterward. | `evolve_from_deck` names=["Ninth Wave Kraken Prime", "Dark Ninth Wave Kraken Prime"] |

*On the ninth wave the sea lights up from below, tracing turquoise runes across a mantle of midnight blue.*

<img src="../art/cards/din/brinecurl_larva_lv_6.png" width="160" alt="Brinecurl Larva • Lv. 6">

### DIN 039/211 · Dark Ninth Wave Kraken Prime • Lv. 31

**Creature** · Tide · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Brinecurl Larva |
| Weakness | Grove (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_ninth_wave_kraken_prime_lv_31.png` |
| Other data | prize=2 |

**Ability: Last Lighthouse Beam** (Always on)

> When Dark Ninth Wave Kraken Prime is defeated by an attack, flip a coin. If heads, this ability does 20 damage for each Tide Crystal bound to Dark Ninth Wave Kraken Prime to the creature that defeated Dark Ninth Wave Kraken Prime. Apply Weakness and Resistance. This ability doesn't work if Dark Ninth Wave Kraken Prime is Asleep, Confused, or Paralyzed.

Effect: `spite` n=20, per=tide, flip=true, weak=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Glacier Needle** | 3 Tide | 30 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*Even defeated, its last breath lights the lighthouse that wrecks the fleet.*

<img src="../art/cards/din/dark_ninth_wave_kraken_prime_lv_31.png" width="160" alt="Dark Ninth Wave Kraken Prime • Lv. 31">

### DIN 040/211 · Dark Tide Prism Familiar • Lv. 28

**Creature** · Tide · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Prism Kit |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_tide_prism_familiar_lv_28.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Runefang** | 3 Raw | 30 | — | — |
| **Drowned Stairwell** | 2 Tide + 1 Raw | 20 | If the opposing Vanguard has any crystals bound to it, choose 1 of them and discard it. | `discard_foe` n=1 |

*It dissolves into the canals and surfaces wherever the Society needs a drowning.*

<img src="../art/cards/din/dark_tide_prism_familiar_lv_28.png" width="160" alt="Dark Tide Prism Familiar • Lv. 28">

### DIN 041/211 · Spiral Reliquary Snail • Lv. 20

**Creature** · Tide · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Sealed Amber Fossil |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/spiral_reliquary_snail_lv_20.png` |

**Ability: Dream of the Amber Age** (Once a turn)

> Once during your turn (before your attack), you may flip a coin. If heads, for the rest of the turn, if an attack by 1 of your creatures that ascends from Sealed Amber Fossil damages the opposing Vanguard, that attack does 10 more damage to the opposing Vanguard. This ability can't be used if Spiral Reliquary Snail is Asleep, Confused, or Paralyzed.

Effect: `line_boost` from=Sealed Amber Fossil, n=10, flip=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Rolling Ram** | 2 Raw | 20 | — | — |

*The spiral in its shell records a tide older than the moon.*

<img src="../art/cards/din/spiral_reliquary_snail_lv_20.png" width="160" alt="Spiral Reliquary Snail • Lv. 20">

### DIN 042/211 · Wellwater Novice • Lv. 16

**Creature** · Tide · Base · **50 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/wellwater_novice_lv_16.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wellwater Reverie** | 1 Void | — | Draw a card. | `draw` n=1 |
| **Sluice Bolt** | 1 Tide + 1 Raw | 20 | Does 20 damage plus 10 more damage for each Tide Crystal bound to Wellwater Novice but not used to pay for this attack. You can't add more than 20 damage in this way. | `extra_energy` n=10, elem=tide, max=2 |

*The order listens for answers by lowering a silver cup into a sealed well.*

<img src="../art/cards/din/wellwater_novice_lv_16.png" width="160" alt="Wellwater Novice • Lv. 16">

### DIN 043/211 · Dark Cistern Diviner • Lv. 23

**Creature** · Tide · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Wellwater Novice |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_cistern_diviner_lv_23.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Open the Inner Lantern** | 1 Void | — | Discard 1 crystal bound to Dark Cistern Diviner in order to draw up to 3 cards. | `draw` n=3, may=true |
| **Grand Veil Invocation** | 2 Void + 1 Raw | 50 | — | — |

*Its third eye sees the Society's ledgers, never the wellspring.*

<img src="../art/cards/din/dark_cistern_diviner_lv_23.png" width="160" alt="Dark Cistern Diviner • Lv. 23">

### DIN 044/211 · Dark Astral Wayfinder • Lv. 27

**Creature** · Tide · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Compass Shard |
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_astral_wayfinder_lv_27.png` |

**Ability: Star Reborn** (As often as you like)

> As often as you like during your turn (before your attack), you may use this ability. If you don't have any Compass Shard in your deck, this ability does nothing. Discard Dark Astral Wayfinder and all cards bound to it. Then 1 random Compass Shard in your deck is chosen and put onto the same place. Shuffle your deck afterward. This ability can't be used if Dark Astral Wayfinder is Asleep, Confused, or Paralyzed.

Effect: `rebirth` card=Compass Shard, repeat=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Star-Shower Spin** | 2 Tide | — | Flip a coin. If heads, a number (1 or 2) of your opponent's creatures is chosen randomly, this attack does 20 damage to each of them. (Don't apply Weakness and Resistance.) 1 random crystal bound to each of them is discarded. | `random_hits` n=20, min=1, max=2, strip=1, flip=heads |

*When it falls, another star is drawn down from the deck to take its place.*

<img src="../art/cards/din/dark_astral_wayfinder_lv_27.png" width="160" alt="Dark Astral Wayfinder • Lv. 27">

### DIN 045/211 · Hoarfrost Swan Prime • Lv. 34

**Creature** · Tide · Base · **80 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/hoarfrost_swan_prime_lv_34.png` |
| Other data | prize=2 |

**Ability: Veil of the Northern Choir** (Always on)

> As long as Hoarfrost Swan Prime is your Vanguard, your Reserve creatures do not take damage from and are not affected by attacks. This ability cannot be used if Hoarfrost Swan Prime is affected by an affliction.

Effect: `guard` attacks_only=true, while_active=true, no_status=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Glacier Needle** | 2 Tide + 2 Raw | 30 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*Its pinions cast the stained-glass blue of a winter chapel over the lake.*

<img src="../art/cards/din/hoarfrost_swan_prime_lv_34.png" width="160" alt="Hoarfrost Swan Prime • Lv. 34">

### DIN 046/211 · Brinecurl Larva • Lv. 10

**Creature** · Tide · Base · **30 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/brinecurl_larva_lv_10.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Puddle Splash** | 1 Tide | — | Flip 2 coins. This attack does 10 damage times the number of heads. | `flip_times` n=2, each=10 |
| **Wyrm’s Grievance** | 2 Tide | 50 | Flip 2 coins. If either of them is tails, this attack does nothing. | `flip_fail` n=2 |

*On the ninth wave the sea lights up from below, tracing turquoise runes across a mantle of midnight blue.*

<img src="../art/cards/din/brinecurl_larva_lv_10.png" width="160" alt="Brinecurl Larva • Lv. 10">

### DIN 047/211 · First-Tide Oracle • Lv. 36

**Creature** · Tide · Exalted · **80 HP**

| | |
|---|---|
| Ascends from | Spiral Reliquary Snail |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/first-tide_oracle_lv_36.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Oracle's Grasp** | 1 Tide | — | Flip a number of coins equal to the number of Tide Crystal bound to First-Tide Oracle. For each heads, draw 2 cards. | `flip_draw` n=attached, elem=tide, each=2 |
| **Brine of Unmaking** | 3 Tide | 40 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. If tails, you can't use this attack during your next turn. | `either` heads=[{"op": "status", "s": "paralyzed"}], tails=[{"op": "cooldown"}] |

*The spiral in its shell records a tide older than the moon.*

<img src="../art/cards/din/first-tide_oracle_lv_36.png" width="160" alt="First-Tide Oracle • Lv. 36">

### DIN 048/211 · Brook Kit • Lv. 17

**Creature** · Tide · Base · **50 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/brook_kit_lv_17.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Sluice Bolt** | 2 Tide | 20 | Does 20 damage plus 10 more damage for each crystal bound to Brook Kit but not used to pay for this attack's Aether cost. You can't add more than 20 damage in this way. | `extra_energy` n=10, max=2 |

*It floats down the brooks of the Courts on its bubble-bell tail, ringing for rain.*

<img src="../art/cards/din/brook_kit_lv_17.png" width="160" alt="Brook Kit • Lv. 17">

## Darkness Invasion — Grove creatures

### DIN 049/211 · Acorn Fawn • Lv. 12

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/acorn_fawn_lv_12.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gatehouse Rush** | 1 Raw | 10 | — | — |
| **Leaves of Green Glass** | 2 Grove | 30 | — | — |

*A lantern hangs from each new tine. Foresters date the oldest roads by the rings of light beneath them.*

<img src="../art/cards/din/acorn_fawn_lv_12.png" width="160" alt="Acorn Fawn • Lv. 12">

### DIN 050/211 · Amberhart Guardian • Lv. 26

**Creature** · Grove · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Acorn Fawn |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/amberhart_guardian_lv_26.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Taproot Tithe** | 2 Grove | 20 | Unless all damage from this attack is prevented, you may remove one damage counter from Amberhart Guardian. | `heal_self` n=10, if_dealt=true, may=true |
| **Living Briar Lash** | 2 Grove + 1 Raw | 40 | — | — |

*A lantern hangs from each new tine. Foresters date the oldest roads by the rings of light beneath them.*

<img src="../art/cards/din/amberhart_guardian_lv_26.png" width="160" alt="Amberhart Guardian • Lv. 26">

### DIN 051/211 · Inkmoth • Lv. 15

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/inkmoth_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ink the Sigil Shut** | 1 Raw | — | Flip a coin. If heads, choose 1 of the opposing Vanguard's attacks. That creature can't use that attack during your opponent's next turn. | `seal` choose=true, flip=heads |
| **Violet Beam** | 2 Grove | 20 | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |

*Scribes leave their inkwells uncorked for the velvet wings that dust the margins purple.*

<img src="../art/cards/din/inkmoth_lv_15.png" width="160" alt="Inkmoth • Lv. 15">

### DIN 052/211 · Sporelight Mite • Lv. 15

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/sporelight_mite_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Copperclaw** | 1 Raw | 10 | — | — |
| **Scatter the Spores** | 1 Grove | — | Search your deck for a Base creature named Sporelight Mite and put it into your Reserve. Shuffle your deck afterward. (You can't use this attack if your Reserve is full.) | `call` names=["Sporelight Mite"] |

*The lanterns on its back share one root with every mushroom in the vault.*

<img src="../art/cards/din/sporelight_mite_lv_15.png" width="160" alt="Sporelight Mite • Lv. 15">

### DIN 053/211 · Mycelium Knight • Lv. 29

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Sporelight Mite |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/mycelium_knight_lv_29.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Blight Spores** | 2 Grove | 10 | The opposing Vanguard is now Poisoned. | `status` s=poison |
| **Crimson Tithe** | 2 Grove + 1 Raw | 20 | Heal from Mycelium Knight the same amount of damage you did to the opposing Vanguard. | `drain` |

*The lanterns on its back share one root with every mushroom in the vault.*

<img src="../art/cards/din/mycelium_knight_lv_29.png" width="160" alt="Mycelium Knight • Lv. 29">

### DIN 054/211 · Crescent Mantid • Lv. 23

**Creature** · Grove · Base · **60 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/crescent_mantid_lv_23.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Mantid's Reaping** | 2 Grove | 40 | Crescent Mantid can't use this attack during your next turn. (Moving to the Reserve or ascending Crescent Mantid ends this effect.) | `cooldown` |

*Gardeners hang silver crescents on the hedge to mark the paths it may prune.*

<img src="../art/cards/din/crescent_mantid_lv_23.png" width="160" alt="Crescent Mantid • Lv. 23">

### DIN 055/211 · Brocade Basilisk • Lv. 30

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Ribbon Asp |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/brocade_basilisk_lv_30.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Coil of Silk** | 1 Grove + 1 Raw | 20 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Deathcap Venom** | 3 Grove | 30 | The opposing Vanguard is now Poisoned. If the opposing Vanguard was already Poisoned, this attack does 10 more damage. | `if_status` s=poison, n=10; `status` s=poison |

*Its scales repeat the forbidden pattern on the last empress’s funeral robe.*

<img src="../art/cards/din/brocade_basilisk_lv_30.png" width="160" alt="Brocade Basilisk • Lv. 30">

### DIN 056/211 · Gloamwing Reaver • Lv. 25

**Creature** · Grove · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Belfry Pip |
| Weakness | Void (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/gloamwing_reaver_lv_25.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Crimson Tithe** | 2 Grove + 1 Raw | 20 | Heal from Gloamwing Reaver the same amount of damage you did to the opposing Vanguard. | `drain` |
| **Gloam Plunge** | 1 Grove + 3 Raw | 60 | Flip a coin. If tails, Gloamwing Reaver does 40 damage to itself. | `flip_recoil` n=40 |

*Under the bell tower, echoes cling to its wings like drops of rain.*

<img src="../art/cards/din/gloamwing_reaver_lv_25.png" width="160" alt="Gloamwing Reaver • Lv. 25">

### DIN 057/211 · Soot Bladder • Lv. 14

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/soot_bladder_lv_14.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Toxic Incense** | 1 Grove | 10 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |
| **Bewildering Incense** | 2 Grove | 20 | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |

*Chimney sweeps recognize its hiding place by the sweetness of the smoke.*

<img src="../art/cards/din/soot_bladder_lv_14.png" width="160" alt="Soot Bladder • Lv. 14">

### DIN 058/211 · Lantern Chrysalis • Lv. 20

**Creature** · Grove · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Silk Wick |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/lantern_chrysalis_lv_20.png` |

**Ability: Chrysalis Ward** (Always on)

> As long as Lantern Chrysalis is in play, ignore Weakness when any of your Grove creatures are damaged. This ability stops working while Lantern Chrysalis is Asleep, Confused, or Paralyzed.

Effect: `ward_weak` elem=grove

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lantern Dust** | 2 Grove | 20 | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |

*Silk spinners leave empty lanterns in the windows; by morning their wicks have woven wings.*

<img src="../art/cards/din/lantern_chrysalis_lv_20.png" width="160" alt="Lantern Chrysalis • Lv. 20">

### DIN 059/211 · Briar Grub • Lv. 15

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/briar_grub_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Quillprick** | 1 Raw | 10 | — | — |
| **Venom Spur** | 1 Grove | — | The opposing Vanguard is now Poisoned. | `status` s=poison |

*Pilgrims bind these thorn cases with gold thread. Nothing cuts the thread from the outside.*

<img src="../art/cards/din/briar_grub_lv_15.png" width="160" alt="Briar Grub • Lv. 15">

### DIN 060/211 · Thorn Reliquary • Lv. 20

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Briar Grub |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/thorn_reliquary_lv_20.png` |

**Ability: Reliquary Venom** (Always on)

> If Thorn Reliquary is damaged by an opponent's attack (even if Thorn Reliquary is defeated), the attacking creature is now Poisoned. This ability stops working while Thorn Reliquary is Asleep, Confused, or Paralyzed.

Effect: `venom` s=poison

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Roll Through the Hall** | 1 Raw | 10 | — | — |

*Pilgrims bind these thorn cases with gold thread. Nothing cuts the thread from the outside.*

<img src="../art/cards/din/thorn_reliquary_lv_20.png" width="160" alt="Thorn Reliquary • Lv. 20">

### DIN 061/211 · Rose Briarling • Lv. 12

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/rose_briarling_lv_12.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Flick of the Tail** | 1 Raw | — | Flip a coin. If heads, the opposing Vanguard can't attack Rose Briarling during your opponent's next turn. (Moving either creature to the Reserve ends this effect.) | `disarm` flip=heads |
| **Belladonna Thorn** | 1 Grove | 10 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |

*At the western gate the oath is sworn on a thorn that has never drawn blood.*

<img src="../art/cards/din/rose_briarling_lv_12.png" width="160" alt="Rose Briarling • Lv. 12">

### DIN 062/211 · Roseguard Duelist • Lv. 22

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Rose Briarling |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/roseguard_duelist_lv_22.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Strength of the Briar Court** | 2 Grove | 10 | Does 10 more damage for each of your Reserve Blackthorn Briarling, Rose Briarling, Blackthorn Cavalier, Roseguard Duelist, King of the Thorn March, and Queen of the Rose Gate. | `per_named` n=10, where=bench |
| **Silverclaw Flurry** | 2 Grove + 1 Raw | — | Flip 3 coins. This attack does 30 damage times the number of heads. | `flip_times` n=3, each=30 |

*At the western gate the oath is sworn on a thorn that has never drawn blood.*

<img src="../art/cards/din/roseguard_duelist_lv_22.png" width="160" alt="Roseguard Duelist • Lv. 22">

### DIN 063/211 · Blackthorn Briarling • Lv. 22

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/blackthorn_briarling_lv_22.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Center the Facet** | 1 Raw | — | During your next turn, Blackthorn Briarling's Blackthorn Charge attack's base damage is doubled. | `charge` mult=2 |
| **Blackthorn Charge** | 1 Grove + 1 Raw | 40 | Flip a coin. If tails, this attack does nothing. | `flip_fail` |

*The eastern gate opens only to a crown cut fresh from living blackthorn.*

<img src="../art/cards/din/blackthorn_briarling_lv_22.png" width="160" alt="Blackthorn Briarling • Lv. 22">

### DIN 064/211 · Blackthorn Cavalier • Lv. 23

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Blackthorn Briarling |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/blackthorn_cavalier_lv_23.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Cavalier's Lunge** | 2 Grove | 60 | Flip a coin. If tails, this attack does nothing and Blackthorn Cavalier does 20 damage to itself. | `either` tails=[{"op": "fail"}, {"op": "recoil", "n": 20, "always": true}] |

*The eastern gate opens only to a crown cut fresh from living blackthorn.*

<img src="../art/cards/din/blackthorn_cavalier_lv_23.png" width="160" alt="Blackthorn Cavalier • Lv. 23">

### DIN 065/211 · Quillwing Enchanter • Lv. 22

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Inkmoth |
| Weakness | Ember (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/quillwing_enchanter_lv_22.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Stir the Ink Winds** | 2 Grove | 20 | Your opponent switches the opposing Vanguard with 1 of their Reserve creatures. Then, switch your Vanguard with 1 of your Reserve creatures. (Do the damage before switching the creature.) | `switch_foe`; `switch_self` |
| **Iridescent Dust** | 2 Grove + 1 Raw | 20 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. If tails, the opposing Vanguard is now Poisoned. | `status_either` heads=paralyzed, tails=poison |

*Scribes leave their inkwells uncorked for the velvet wings that dust the margins purple.*

<img src="../art/cards/din/quillwing_enchanter_lv_22.png" width="160" alt="Quillwing Enchanter • Lv. 22">

### DIN 066/211 · Acorn Fawn • Lv. 15

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/acorn_fawn_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lamplighter’s Salve** | 1 Raw | — | Remove 1 damage counter from Acorn Fawn. | `heal_self` n=10 |
| **Bitter Acorn** | 1 Grove | — | The opposing Vanguard is now Poisoned. | `status` s=poison |

*A lantern hangs from each new tine. Foresters date the oldest roads by the rings of light beneath them.*

<img src="../art/cards/din/acorn_fawn_lv_15.png" width="160" alt="Acorn Fawn • Lv. 15">

### DIN 067/211 · Belfry Pip • Lv. 12

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/belfry_pip_lv_12.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Runefang** | 1 Raw | 10 | — | — |
| **Unsettling Peal** | 1 Grove + 1 Raw | 10 | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |

*Under the bell tower, echoes cling to its wings like drops of rain.*

<img src="../art/cards/din/belfry_pip_lv_12.png" width="160" alt="Belfry Pip • Lv. 12">

### DIN 068/211 · Pitcher Sprig • Lv. 10

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/pitcher_sprig_lv_10.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Bend in the Wind** | 1 Raw | — | Flip a coin. If heads, prevent all damage done to Pitcher Sprig during your opponent's next turn. | `shield` flip=heads |
| **Stilling Pollen** | 1 Grove | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*Golden cups grow along the abbey wall. Guests are warned never to drink from one that tilts toward them.*

<img src="../art/cards/din/pitcher_sprig_lv_10.png" width="160" alt="Pitcher Sprig • Lv. 10">

### DIN 069/211 · Goblet Creeper • Lv. 23

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Pitcher Sprig |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/goblet_creeper_lv_23.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Regrow the Goblet** | 1 Grove | — | Remove all damage counters from Goblet Creeper. Discard all Ascension cards and crystals bound to Goblet Creeper. | `heal_self` all=true; `devolve` who=self, all=true, to=grave; `discard_self` n=99 |
| **Digesting Draught** | 2 Grove | 20 | Flip a coin. If heads, discard 1 crystal bound to the opposing Vanguard. | `discard_foe` n=1, flip=heads |

*Golden cups grow along the abbey wall. Guests are warned never to drink from one that tilts toward them.*

<img src="../art/cards/din/goblet_creeper_lv_23.png" width="160" alt="Goblet Creeper • Lv. 23">

### DIN 070/211 · Twin Flue Fiend • Lv. 26

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Soot Bladder |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/twin_flue_fiend_lv_26.png` |

**Ability: Mist of the Twin Flue** (Once a turn)

> Once during your turn (before your attack), you may flip a coin. If heads, until the end of your next turn, all Poisoned creatures take 20 damage instead of 10 damage from Poison after each player's turn. This ability can't be used and stops working while Twin Flue Fiend is Asleep, Confused, or Paralyzed.

Effect: `poison_boost` n=20, flip=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Flue Detonation** | 3 Grove | 40 | Twin Flue Fiend does 30 damage to itself. If this attack defeats the opposing Vanguard and your opponent chooses a new Vanguard, your opponent's new Vanguard becomes Poisoned. | `recoil` n=30; `promote_status` s=poison |

*Chimney sweeps recognize its hiding place by the sweetness of the smoke.*

<img src="../art/cards/din/twin_flue_fiend_lv_26.png" width="160" alt="Twin Flue Fiend • Lv. 26">

### DIN 071/211 · Ribbon Asp • Lv. 15

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/ribbon_asp_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Runefang** | 1 Raw | 10 | — | — |
| **Belladonna Thorn** | 2 Grove | 20 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |

*Its scales repeat the forbidden pattern on the last empress’s funeral robe.*

<img src="../art/cards/din/ribbon_asp_lv_15.png" width="160" alt="Ribbon Asp • Lv. 15">

### DIN 072/211 · Dark Brocade Basilisk • Lv. 25

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Ribbon Asp |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_brocade_basilisk_lv_25.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Basilisk Stare** | 2 Grove | — | Choose 1 of your opponent's creatures. This attack does 10 damage to that creature. Don't apply Weakness and Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) If that creature has an Ability, that power stops working until the end of your opponent's next turn. | `snipe` n=10, who=any; `hush` target=true |
| **Basilisk Miasma** | 3 Grove | 10 | The opposing Vanguard is now Poisoned. This attack does 10 damage to each of your opponent's Reserve creatures. (Don't apply Weakness and Resistance for Reserve creatures.) | `status` s=poison; `bench` n=10, who=foe |

*Its brocade scales are woven with stolen thread; its stare pins whole courts in place.*

<img src="../art/cards/din/dark_brocade_basilisk_lv_25.png" width="160" alt="Dark Brocade Basilisk • Lv. 25">

### DIN 073/211 · Gutterwax Ooze • Lv. 10

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/gutterwax_ooze_lv_10.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Toxic Incense** | 1 Grove | — | The opposing Vanguard is now Asleep. | `status` s=asleep |
| **Tallow Grip** | 2 Grove | 10 | Flip a coin. If heads, this attack does 10 damage plus 20 more damage and the opposing Vanguard is now Paralyzed; if tails, this attack does 10 damage. | `either` heads=[{"op": "plus", "n": 20}, {"op": "status", "s": "paralyzed"}] |

*The wax beneath the chapel floor remembers every candle offered above it.*

<img src="../art/cards/din/gutterwax_ooze_lv_10.png" width="160" alt="Gutterwax Ooze • Lv. 10">

### DIN 074/211 · Dark Blackwax Abbot • Lv. 25

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Gutterwax Ooze |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_blackwax_abbot_lv_25.png` |

**Ability: Clinging Wax** (Always on)

> As long as Dark Blackwax Abbot is your Vanguard, your opponent pays more to withdraw their Vanguard. This ability stops working while Dark Blackwax Abbot is Asleep, Confused, or Paralyzed.

Effect: `foe_retreat` n=1

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wax-Pitch Fist** | 2 Grove | 20 | The opposing Vanguard is now Poisoned. | `status` s=poison |

*It seeps from the gutters beneath the Black Chapel and clings to whatever tries to leave.*

<img src="../art/cards/din/dark_blackwax_abbot_lv_25.png" width="160" alt="Dark Blackwax Abbot • Lv. 25">

### DIN 075/211 · Dark Amberhart Guardian • Lv. 16

**Creature** · Grove · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Acorn Fawn |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_amberhart_guardian_lv_16.png` |

**Ability: Briar Snare** (Always on)

> Once during your turn when Dark Amberhart Guardian withdraws, if your opponent has any Reserve creatures, they choose 1 of them and switch it with the opposing Vanguard. This ability can't be used if Dark Amberhart Guardian is Asleep, Confused, or Paralyzed.

Effect: `snare`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Thorn Markers** | 2 Grove | — | Your opponent puts 3 markers onto their creatures (divided as they choose). (More than 1 marker can be put on the same creature.) Then, this attack does 10 damage to each creature for each marker on it. Don't apply Weakness and Resistance. Remove the markers at the end of the turn. | `foe_markers` count=3, n=10 |

*Its bulb drinks lamp-oil instead of rain, and the briars on its back grow black.*

<img src="../art/cards/din/dark_amberhart_guardian_lv_16.png" width="160" alt="Dark Amberhart Guardian • Lv. 16">

### DIN 076/211 · Dark Thousand-Ring Stag Prime • Lv. 37

**Creature** · Grove · Exalted · **70 HP**

| | |
|---|---|
| Ascends from | Dark Amberhart Guardian • Lv. 16 |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/dark_thousand-ring_stag_prime_lv_37.png` |
| Other data | prize=2 |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Thousand-Ring Blight** | 3 Grove | 30 | Flip 2 coins. If 1 is heads, the opposing Vanguard is now Asleep and Poisoned. If both are heads, the opposing Vanguard is now Confused and Poisoned. If both are tails, the opposing Vanguard is now Paralyzed and Poisoned. | `flip_table` n=2, results={"0": [{"op": "status", "s": "paralyzed"}, {"op": "status", "s": "poison"}], "1": [{"op": "status", "s": "asleep"}, {"op": "status", "s": "poison"}], "2": [{"op": "status", "s": "confused"}, {"op": "status", "s": "poison"}]} |

*When the Black Lanterns are lit, its thousand rings bloom a pollen no ward can filter.*

<img src="../art/cards/din/dark_thousand-ring_stag_prime_lv_37.png" width="160" alt="Dark Thousand-Ring Stag Prime • Lv. 37">

### DIN 077/211 · Belfry Pip • Lv. 9

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/belfry_pip_lv_9.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Break the Gate** | 1 Raw | 10 | — | — |
| **Runefang** | 1 Grove + 1 Raw | 20 | — | — |

*Under the bell tower, echoes cling to its wings like drops of rain.*

<img src="../art/cards/din/belfry_pip_lv_9.png" width="160" alt="Belfry Pip • Lv. 9">

### DIN 078/211 · Dark Gloamwing Reaver • Lv. 25

**Creature** · Grove · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Belfry Pip |
| Weakness | Void (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_gloamwing_reaver_lv_25.png` |

**Ability: Ambush from the Belfry** (On summon)

> When you play Dark Gloamwing Reaver from your hand, you may choose 1 of your opponent's creatures. If you do, Dark Gloamwing Reaver does 10 damage to that creature. Apply Weakness and Resistance.

Effect: `ping` n=10, weak=true, may=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gloaming Flutter** | 2 Grove | — | Choose 1 of your opponent's creatures. This attack does 20 damage to that creature. Don't apply Weakness and Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) | `snipe` n=20, who=any |

*It nests in the belfries the Society has silenced, and strikes before the bell can ring.*

<img src="../art/cards/din/dark_gloamwing_reaver_lv_25.png" width="160" alt="Dark Gloamwing Reaver • Lv. 25">

### DIN 079/211 · Rose Ink Novice • Lv. 21

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/rose_ink_novice_lv_21.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Dust of Dreams** | 1 Grove | — | The opposing Vanguard is now Asleep. | `status` s=asleep |
| **Widow’s Pollen** | 1 Grove | — | The opposing Vanguard is now Poisoned. | `status` s=poison |

*In the garden school a spell is planted, never spoken. A master can make a dead cane flower.*

<img src="../art/cards/din/rose_ink_novice_lv_21.png" width="160" alt="Rose Ink Novice • Lv. 21">

### DIN 080/211 · Dark Thornweaver • Lv. 21

**Creature** · Grove · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Rose Ink Novice |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_thornweaver_lv_21.png` |

**Ability: Stench of the Thornweaver** (Once a turn)

> Once during your turn (before your attack), you may flip a coin. If heads, the opposing Vanguard is now Confused; if tails, your Vanguard is now Confused. This ability can't be used if Dark Thornweaver is Asleep, Confused, or Paralyzed.

Effect: `status` s=confused, either=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Widow’s Pollen** | 2 Grove | 10 | The opposing Vanguard is now Poisoned. | `status` s=poison |

*The garden it tends is grown from cuttings stolen out of the Rose Gate.*

<img src="../art/cards/din/dark_thornweaver_lv_21.png" width="160" alt="Dark Thornweaver • Lv. 21">

### DIN 081/211 · Dark Sylvara • Lv. 29

**Creature** · Grove · Exalted · **60 HP**

| | |
|---|---|
| Ascends from | Dark Thornweaver • Lv. 21 |
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/dark_sylvara_lv_29.png` |

**Ability: Pollen Interdict** (Always on)

> No Tactics can be played. This ability stops working while Dark Sylvara is Asleep, Confused, or Paralyzed.

Effect: `interdict`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Whirl of Black Petals** | 3 Grove | — | Flip 3 coins. This attack does 30 damage times the number of heads. If you get 2 or more heads, Dark Sylvara is now Confused (after doing damage). | `flip_times` n=3, each=30; `status` s=confused, who=self, if_heads=2 |

*While its petals are open, no charm or writ of the Courts will take hold.*

<img src="../art/cards/din/dark_sylvara_lv_29.png" width="160" alt="Dark Sylvara • Lv. 29">

### DIN 082/211 · Soot Bladder • Lv. 12

**Creature** · Grove · Base · **40 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/soot_bladder_lv_12.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gatehouse Rush** | 1 Raw | 10 | — | — |
| **Toxic Incense** | 1 Grove + 1 Raw | 20 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |

*Chimney sweeps recognize its hiding place by the sweetness of the smoke.*

<img src="../art/cards/din/soot_bladder_lv_12.png" width="160" alt="Soot Bladder • Lv. 12">

### DIN 083/211 · Dark Twin Flue Fiend • Lv. 24

**Creature** · Grove · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Soot Bladder |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_twin_flue_fiend_lv_24.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Chorus of Flues** | 1 Grove + 1 Raw | — | Does 20 damage times the total number of Soot Bladders, Twin Flue Fiends, and Dark Twin Flue Fiends in play (Apply Weakness and Resistance.). Then, this attack does 20 damage to each Soot Bladder, Twin Flue Fiend, and Dark Twin Flue Fiend (even your own). Don't apply Weakness and Resistance. | `per_named` n=20, who=all; `hit_named` n=20, names=["Soot Bladder", "Twin Flue Fiend", "Dark Twin Flue Fiend"] |
| **Stupefying Smoke** | 3 Grove | 20 | Flip a coin. If heads, the opposing Vanguard is now Poisoned; if tails, the opposing Vanguard is now Paralyzed. | `status_either` heads=poison, tails=paralyzed |

*Its twin flues breathe the smoke of every lantern the Society has snuffed.*

<img src="../art/cards/din/dark_twin_flue_fiend_lv_24.png" width="160" alt="Dark Twin Flue Fiend • Lv. 24">

### DIN 084/211 · Visehorn Scarab • Lv. 15

**Creature** · Grove · Base · **50 HP**

| | |
|---|---|
| Weakness | Ember (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/visehorn_scarab_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Vise Throw** | 1 Grove | 10 | Flip a coin. If heads, this attack does 10 more damage. | `flip_bonus` n=10 |
| **Crescent Cut** | 3 Raw | 30 | — | — |

*Its antlers close with the measured precision of a jeweler’s vise.*

<img src="../art/cards/din/visehorn_scarab_lv_15.png" width="160" alt="Visehorn Scarab • Lv. 15">

## Darkness Invasion — Storm creatures

### DIN 085/211 · Stormruff Sentinel • Lv. 33

**Creature** · Storm · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Spark Kit • Lv. 12 |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/stormruff_sentinel_lv_33.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lanternflash Lunge** | 2 Raw | 10 | Flip a coin. If heads, this attack does 10 damage plus 20 more damage. | `flip_bonus` n=20 |
| **Empty the Stormvault** | 3 Storm | 60 | Discard all crystals bound to Stormruff Sentinel. | `discard_self` n=99 |

*Couriers follow the blue sparks caught in its whiskers when fog hides the road.*

<img src="../art/cards/din/stormruff_sentinel_lv_33.png" width="160" alt="Stormruff Sentinel • Lv. 33">

### DIN 086/211 · Tesla Lynx Kit • Lv. 30

**Creature** · Storm · Base · **70 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/tesla_lynx_kit_lv_30.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lanternbolt** | 2 Storm + 1 Raw | 30 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*Gold fittings on its harness draw stray lightning away from the bell tower.*

<img src="../art/cards/din/tesla_lynx_kit_lv_30.png" width="160" alt="Tesla Lynx Kit • Lv. 30">

### DIN 087/211 · Orrery Swarm • Lv. 30

**Creature** · Storm · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Lodestone Mote • Lv. 13 |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/orrery_swarm_lv_30.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Orrery Pulse** | 2 Storm + 1 Raw | — | Does 20 damage to 1 of your opponent's creatures. Don't apply Weakness or Resistance. Then, flip a coin. If heads, discard 1 crystal bound to that creature. | `snipe` n=20, who=any; `discard_foe` n=1, target=true, flip=heads |

*When the observatory clock loses a minute, the motes gather to put it back.*

<img src="../art/cards/din/orrery_swarm_lv_30.png" width="160" alt="Orrery Swarm • Lv. 30">

### DIN 088/211 · Spark Kit • Lv. 5

**Creature** · Storm · Base · **30 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/spark_kit_lv_5.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lanternbolt** | 1 Storm | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Quicksilver Step** | 2 Storm | 20 | Flip a coin. If heads, during your opponent's next turn, prevent all effects of attacks, including damage, done to Spark Kit. | `veil` flip=heads |

*Couriers follow the blue sparks caught in its whiskers when fog hides the road.*

<img src="../art/cards/din/spark_kit_lv_5.png" width="160" alt="Spark Kit • Lv. 5">

### DIN 089/211 · Stormruff Sentinel • Lv. 32

**Creature** · Storm · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Spark Kit • Lv. 12 |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/stormruff_sentinel_lv_32.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Broken Stormglass** | 2 Storm | — | Choose 1 of your opponent's creatures. This attack does 10 damage to that creature times the number of Tide Crystals bound to it. Don't apply Weakness or Resistance. | `snipe` n=10, who=any, per=tide |
| **Stormstep Kick** | 2 Storm + 1 Raw | 30 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*Couriers follow the blue sparks caught in its whiskers when fog hides the road.*

<img src="../art/cards/din/stormruff_sentinel_lv_32.png" width="160" alt="Stormruff Sentinel • Lv. 32">

### DIN 090/211 · Lodestone Mote • Lv. 14

**Creature** · Storm · Base · **40 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/lodestone_mote_lv_14.png` |

**Ability: Draw the Lodestone** (Once a turn)

> Once during your turn (before your attack), you may flip a coin. If heads, search your deck for a Base creature named Lodestone Mote and put it into your Reserve. Shuffle your deck afterwards. This ability can't be used if your Reserve is full or if Lodestone Mote is Asleep, Confused, or Paralyzed.

Effect: `call` card=Lodestone Mote, flip=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lodestone Lance** | 1 Storm | — | Does 10 damage to 1 of your opponent's creatures. Don't apply Weakness or Resistance. | `snipe` n=10, who=any |

*When the observatory clock loses a minute, the motes gather to put it back.*

<img src="../art/cards/din/lodestone_mote_lv_14.png" width="160" alt="Lodestone Mote • Lv. 14">

### DIN 091/211 · Sparkglass Bead • Lv. 8

**Creature** · Storm · Base · **30 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/sparkglass_bead_lv_8.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lanternbolt** | 1 Storm | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Bead-String Spark** | 2 Storm | 20 | This attack does 10 more damage for each Sparkglass Bead in play. | `per_named` n=10, who=all |

*The storm abbey hangs its censers on silk; an iron chain would ring the bells too soon.*

<img src="../art/cards/din/sparkglass_bead_lv_8.png" width="160" alt="Sparkglass Bead • Lv. 8">

### DIN 092/211 · Lodestone Mote • Lv. 12

**Creature** · Storm · Base · **40 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/lodestone_mote_lv_12.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gatehouse Rush** | 2 Raw | 20 | — | — |
| **Lodestone Chorus** | 1 Storm + 1 Raw | 10 | Does 10 damage plus 10 more damage for each Lodestone Mote, Orrery Swarm, and Dark Orrery Swarm in your Reserve. | `per_named` n=10, where=bench |

*When the observatory clock loses a minute, the motes gather to put it back.*

<img src="../art/cards/din/lodestone_mote_lv_12.png" width="160" alt="Lodestone Mote • Lv. 12">

### DIN 093/211 · Dark Orrery Swarm • Lv. 26

**Creature** · Storm · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Lodestone Mote • Lv. 13 |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_orrery_swarm_lv_26.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Resonant Fracture** | 2 Raw | 20 | Don't apply Weakness and Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) | `pierce` |
| **Lines of the Orrery** | 2 Storm | 30 | If the opposing Vanguard has any basic Crystals bound to it, choose 1 of them. If your opponent has any Reserve creatures, choose 1 of them and bind that crystal to it. | `move_foe_energy` from=active |

*Its orrery spins backward, pulling crystals from one rival to another.*

<img src="../art/cards/din/dark_orrery_swarm_lv_26.png" width="160" alt="Dark Orrery Swarm • Lv. 26">

### DIN 094/211 · Sparkglass Bead • Lv. 13

**Creature** · Storm · Base · **40 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/sparkglass_bead_lv_13.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Rolling Bead** | 1 Storm | 20 | — | — |

*The storm abbey hangs its censers on silk; an iron chain would ring the bells too soon.*

<img src="../art/cards/din/sparkglass_bead_lv_13.png" width="160" alt="Sparkglass Bead • Lv. 13">

### DIN 095/211 · Dark Thunder Censer • Lv. 24

**Creature** · Storm · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Sparkglass Bead |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_thunder_censer_lv_24.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Rolling Ram** | 1 Raw | 10 | — | — |
| **Scatter the Censer Sparks** | 2 Storm | 30 | Take all crystals bound to Dark Thunder Censer and bind them to your Reserve creatures (in any way you choose). If you have no Reserve creatures, discard all crystals bound to Dark Thunder Censer. | `spread_energy` |

*When it bursts, it scatters its sparks to every Dark ally in reach.*

<img src="../art/cards/din/dark_thunder_censer_lv_24.png" width="160" alt="Dark Thunder Censer • Lv. 24">

### DIN 096/211 · Dark Storm Prism Familiar • Lv. 23

**Creature** · Storm · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Prism Kit |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_storm_prism_familiar_lv_23.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Blinding Arc** | 1 Storm | 20 | If the opposing Vanguard tries to attack during your opponent's next turn, your opponent flips a coin. If tails, that attack does nothing. | `blind` |
| **Prism Thunderclap** | 2 Storm + 1 Raw | 30 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. If tails, Dark Storm Prism Familiar does 10 damage to itself. | `either` heads=[{"op": "status", "s": "paralyzed"}], tails=[{"op": "recoil", "n": 10}] |

*Its flash blinds the eye that would judge it.*

<img src="../art/cards/din/dark_storm_prism_familiar_lv_23.png" width="160" alt="Dark Storm Prism Familiar • Lv. 23">

### DIN 097/211 · Dark Stormruff Sentinel • Lv. 31

**Creature** · Storm · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Spark Kit • Lv. 12 |
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_stormruff_sentinel_lv_31.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ambush of Thunder** | 3 Storm | 30 | Flip a coin. If heads, flip another coin. If the second coin is heads, this attack does 20 damage to each of your opponent's Reserve creatures. If the second coin is tails, this attack does 10 damage to each of your opponent's Reserve creatures. (Don't apply Weakness and Resistance for Reserve creatures.) | `either` heads=[{"op": "either", "heads": [{"op": "bench", "n": 20}], "tails": [{"op": "bench", "n": 10}]}] |

*It hides its storm in a sealed jar until the second coin falls.*

<img src="../art/cards/din/dark_stormruff_sentinel_lv_31.png" width="160" alt="Dark Stormruff Sentinel • Lv. 31">

### DIN 098/211 · Anvilcloud Roc Prime • Lv. 28

**Creature** · Storm · Base · **70 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/anvilcloud_roc_prime_lv_28.png` |
| Other data | prize=2 |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wild Anvil Strike** | 3 Storm | 50 | Flip a coin. If tails, this attack does 30 damage to 1 of your creatures. (Don't apply Weakness and Resistance.) | `snipe` n=30, who=own, flip=tails |
| **Anvil Crash** | 2 Storm + 2 Raw | 50 | Flip a coin. If heads, this attack does 20 more damage. If tails, Anvilcloud Roc Prime does 20 damage to itself. | `either` heads=[{"op": "plus", "n": 20}], tails=[{"op": "recoil", "n": 20}] |

*Lightning runs from its gold pauldrons into the lanterns hung beneath its wings.*

<img src="../art/cards/din/anvilcloud_roc_prime_lv_28.png" width="160" alt="Anvilcloud Roc Prime • Lv. 28">

### DIN 099/211 · Spark Kit • Lv. 13

**Creature** · Storm · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/spark_kit_lv_13.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Kindle the Spark** | 1 Storm | — | Search your deck for a Storm Crystal and bind it to Spark Kit. Shuffle your deck afterward. | `attach_from_deck` elem=storm, to=self |
| **Empty the Stormvault** | 3 Storm | 50 | Discard all crystals bound to Spark Kit in order to use this attack. | — |

*Couriers follow the blue sparks caught in its whiskers when fog hides the road.*

<img src="../art/cards/din/spark_kit_lv_13.png" width="160" alt="Spark Kit • Lv. 13">

## Darkness Invasion — Void creatures

### DIN 100/211 · Frost Masque Novice • Lv. 27

**Creature** · Void · Base · **70 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/frost_masque_novice_lv_27.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Bell Mallet** | 1 Raw | 10 | — | — |
| **Twofold Rebuke** | 1 Void + 1 Raw | — | Flip 2 coins. This attack does 20 damage times the number of heads. | `flip_times` n=2, each=20 |

*Each ribbon sewn to the masque holds a winter dance in its folds.*

<img src="../art/cards/din/frost_masque_novice_lv_27.png" width="160" alt="Frost Masque Novice • Lv. 27">

### DIN 101/211 · Exiled Mirror Scion • Lv. 54

**Creature** · Void · Base · **80 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/exiled_mirror_scion_lv_54.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Crushing Veil** | 1 Void | — | Does 10 damage times the total number of Void Crystals bound to all of your opponent's creatures. | `per_foe_energy` n=10, who=all, elem=void |
| **Grand Veil Invocation** | 2 Void + 1 Raw | 50 | — | — |

*The mirror court sealed every looking glass except the one from which its heir escaped.*

<img src="../art/cards/din/exiled_mirror_scion_lv_54.png" width="160" alt="Exiled Mirror Scion • Lv. 54">

### DIN 102/211 · Votive Wisp • Lv. 13

**Creature** · Void · Base · **40 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/votive_wisp_lv_13.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Haunt the Hand** | 1 Raw | — | Your opponent can't play Tactics from their hand during their next turn. | `ban_tactics` |
| **Snuff the Votive** | 1 Void + 1 Raw | 10 | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |

*In the empty theater its lantern guides the audience to seats that vanished years ago.*

<img src="../art/cards/din/votive_wisp_lv_13.png" width="160" alt="Votive Wisp • Lv. 13">

### DIN 103/211 · Shroud Usher • Lv. 26

**Creature** · Void · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Votive Wisp • Lv. 8 |
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/shroud_usher_lv_26.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Rattle the Hand** | 1 Void | — | Look at your opponent's hand. This attack does 10 damage times the number of Tactics your opponent has in their hand. | `per_foe_hand` n=10, what=tactic |
| **Haunted Slumber** | 2 Void | 20 | Flip a coin. If heads, the opposing Vanguard is now Asleep. If tails, the opposing Vanguard is now Confused. | `status_either` heads=asleep, tails=confused |

*In the empty theater its lantern guides the audience to seats that vanished years ago.*

<img src="../art/cards/din/shroud_usher_lv_26.png" width="160" alt="Shroud Usher • Lv. 26">

### DIN 104/211 · Pendulum Mesmerist • Lv. 30

**Creature** · Void · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Pillowshade Novice |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/pendulum_mesmerist_lv_30.png` |

**Ability: Strings of the Effigy** (Always on)

> If a Bellstar Effigy is your Vanguard, it may use any of Pendulum Mesmerist's attacks as long as Pendulum Mesmerist has enough crystals bound to it to pay for that attack's Aether cost. (The Bellstar Effigy can make that attack even if it does not have the appropriate number or type of crystals bound to it necessary to make the attack.)

Effect: `lend_attacks` to=Bellstar Effigy

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Shock of the Unseen** | 2 Void | 30 | This attack's damage isn't affected by Weakness or Resistance. | `pierce` |

*Its brass pendulum ticks only in the dreams of those who watch it.*

<img src="../art/cards/din/pendulum_mesmerist_lv_30.png" width="160" alt="Pendulum Mesmerist • Lv. 30">

### DIN 105/211 · Exiled Mirror Scion • Lv. 67

**Creature** · Void · Base · **80 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/exiled_mirror_scion_lv_67.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Mirror Made Whole** | 2 Void | — | Discard all crystals bound to Exiled Mirror Scion. Then, remove all damage counters and markers from Exiled Mirror Scion and Exiled Mirror Scion is no longer Poisoned or Confused. | `mend_self` discard=true, cure=["poison", "confused"] |
| **Mirror Burst** | 2 Void + 1 Raw | 30 | Flip a coin. If heads, discard 1 crystal bound to the opposing Vanguard. | `discard_foe` n=1, flip=heads |

*The mirror court sealed every looking glass except the one from which its heir escaped.*

<img src="../art/cards/din/exiled_mirror_scion_lv_67.png" width="160" alt="Exiled Mirror Scion • Lv. 67">

### DIN 106/211 · Violet Vesper Novice • Lv. 8

**Creature** · Void · Base · **30 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/violet_vesper_novice_lv_8.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Vesper Ray** | 1 Void | — | Does 10 damage to 1 of your opponent's creatures. Don't apply Weakness or Resistance. | `snipe` n=10, who=any |

*The choir rehearses in silence; only the lantern glass vibrates when a singer misses a note.*

<img src="../art/cards/din/violet_vesper_novice_lv_8.png" width="160" alt="Violet Vesper Novice • Lv. 8">

### DIN 107/211 · Hollow Cantor • Lv. 39

**Creature** · Void · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Violet Vesper Novice |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/hollow_cantor_lv_39.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Panic of the Choir** | 2 Void | 30 | If the opposing Vanguard is Void, this attack's base damage is doubled. | `elem_bonus` elem=void, mult=2 |
| **Vanish Between Breaths** | 3 Void | 30 | If an attack damages Hollow Cantor during your opponent's next turn, flip a coin. If heads, prevent that damage. (Any other effects of attacks still happen.) | `dodge_turn` |

*The choir rehearses in silence; only the lantern glass vibrates when a singer misses a note.*

<img src="../art/cards/din/hollow_cantor_lv_39.png" width="160" alt="Hollow Cantor • Lv. 39">

### DIN 108/211 · Dreamreef Anchorite • Lv. 35

**Creature** · Void · Ascended · **90 HP**

| | |
|---|---|
| Ascends from | Drowsy Tide Imp • Lv. 9 |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dreamreef_anchorite_lv_35.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Yawn of the Deep Reef** | 1 Void | — | Both the opposing Vanguard and Dreamreef Anchorite are now Asleep. | `status` s=asleep; `status` s=asleep, who=self |
| **Thunderous Snore** | 2 Void | 30 | You can only use this attack if Dreamreef Anchorite is Asleep. | `only_if` s=asleep, who=self |

*The reef keeps time by the bubbles rising from its long afternoon dream.*

<img src="../art/cards/din/dreamreef_anchorite_lv_35.png" width="160" alt="Dreamreef Anchorite • Lv. 35">

### DIN 109/211 · Shroud Usher • Lv. 25

**Creature** · Void · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Votive Wisp • Lv. 8 |
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/shroud_usher_lv_25.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Corpse-Candle Glow** | 1 Void | — | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |
| **Usher's Grudge** | 2 Void | 20 | Does 20 damage plus 10 more damage for each Sigil your opponent has taken. | `per_sigil` n=10 |

*In the empty theater its lantern guides the audience to seats that vanished years ago.*

<img src="../art/cards/din/shroud_usher_lv_25.png" width="160" alt="Shroud Usher • Lv. 25">

### DIN 110/211 · Violet Vesper Novice • Lv. 14

**Creature** · Void · Base · **40 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/violet_vesper_novice_lv_14.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Fade from the Vesper** | 1 Void | — | Shuffle Violet Vesper Novice into your deck. (Discard all cards bound to Violet Vesper Novice.) | `scoop` to=deck |
| **Violet Interdict** | 1 Void | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*The choir rehearses in silence; only the lantern glass vibrates when a singer misses a note.*

<img src="../art/cards/din/violet_vesper_novice_lv_14.png" width="160" alt="Violet Vesper Novice • Lv. 14">

### DIN 111/211 · Dark Hollow Cantor • Lv. 24

**Creature** · Void · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Violet Vesper Novice |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_hollow_cantor_lv_24.png` |

**Ability: Cantor's Exchange** (Once a turn)

> Once during your turn (before your attack), you may discard a card from your hand in order to draw a card. This ability can't be used if Dark Hollow Cantor is Asleep, Confused, or Paralyzed.

Effect: `exchange` n=1

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Shock of the Unseen** | 2 Void | 30 | Don't apply Weakness or Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) | `pierce` |

*It trades a thought from its hand for one drawn out of the dark.*

<img src="../art/cards/din/dark_hollow_cantor_lv_24.png" width="160" alt="Dark Hollow Cantor • Lv. 24">

### DIN 112/211 · Dark Grandmaster of the Silent Choir • Lv. 30

**Creature** · Void · Exalted · **60 HP**

| | |
|---|---|
| Ascends from | Dark Hollow Cantor • Lv. 24 |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/dark_grandmaster_of_the_silent_choir_lv_30.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Choir Blink-Strike** | 2 Void + 1 Raw | 30 | You may switch Dark Grandmaster of the Silent Choir with 1 of your Reserve creatures. (Do the damage before switching the creature.) | `switch_self` may=true |
| **Shock of the Unseen** | 3 Void | 40 | Don't apply Weakness and Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) | `pierce` |

*Its silent choir sings only the Society's hymns.*

<img src="../art/cards/din/dark_grandmaster_of_the_silent_choir_lv_30.png" width="160" alt="Dark Grandmaster of the Silent Choir • Lv. 30">

### DIN 113/211 · Glasswall Apprentice • Lv. 20

**Creature** · Void · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/glasswall_apprentice_lv_20.png` |

**Ability: Hush of the Glass Wall** (Always on)

> As long as Glasswall Apprentice is in your Reserve, creatures in play (both yours and your opponent's) have no Weakness or Resistance.

Effect: `clear_wr`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Glasswall Juggle** | 1 Void + 1 Raw | — | Flip 4 coins. This attack does 10 damage for each heads. | `flip_times` n=4, each=10 |

*A fingertip on empty air leaves a brief print of frost where its ward begins.*

<img src="../art/cards/din/glasswall_apprentice_lv_20.png" width="160" alt="Glasswall Apprentice • Lv. 20">

### DIN 114/211 · Frost Masque Novice • Lv. 18

**Creature** · Void · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/frost_masque_novice_lv_18.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Frost Knuckle** | 1 Tide | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Breath of the Ice Masque** | 2 Tide | 20 | Flip a coin. If heads, the opposing Vanguard is now Asleep. | `status` s=asleep, flip=heads |

*Each ribbon sewn to the masque holds a winter dance in its folds.*

<img src="../art/cards/din/frost_masque_novice_lv_18.png" width="160" alt="Frost Masque Novice • Lv. 18">

### DIN 115/211 · Drowsy Tide Imp • Lv. 16

**Creature** · Void · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/drowsy_tide_imp_lv_16.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Siesta at Low Tide** | 1 Raw | — | Search your deck for a Void Crystal and bind it to Drowsy Tide Imp. Shuffle your deck afterward. | `attach_from_deck` elem=void, to=self |
| **Battering Crown** | 1 Void | 10 | — | — |

*The reef keeps time by the bubbles rising from its long afternoon dream.*

<img src="../art/cards/din/drowsy_tide_imp_lv_16.png" width="160" alt="Drowsy Tide Imp • Lv. 16">

### DIN 116/211 · Dark Dreamreef Anchorite • Lv. 27

**Creature** · Void · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Drowsy Tide Imp • Lv. 9 |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_dreamreef_anchorite_lv_27.png` |

**Ability: Draw Up the Anchor** (On summon)

> When you play Dark Dreamreef Anchorite from your hand, choose up to 3 Base creatures and/or Ascension cards from your Ashes and put them into your hand.

Effect: `salvage` what=unit, n=3

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Tide-Minded Strike** | 2 Void | 40 | Flip a coin. If tails, this attack does nothing. | `flip_fail` |

*Its anchor drags back the fallen from the Ashes, whether they wish it or not.*

<img src="../art/cards/din/dark_dreamreef_anchorite_lv_27.png" width="160" alt="Dark Dreamreef Anchorite • Lv. 27">

### DIN 117/211 · Dark Shroud Usher • Lv. 23

**Creature** · Void · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Votive Wisp • Lv. 8 |
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_shroud_usher_lv_23.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pester the Hand** | 2 Void | 30 | Flip a coin. If heads, shuffle a randomly selected Tactic from your opponent's hand back into their deck. | `hand_to_deck` what=tactic, n=1, flip=heads |

*It reaches into a rival's hand and steals a writ before it can be read.*

<img src="../art/cards/din/dark_shroud_usher_lv_23.png" width="160" alt="Dark Shroud Usher • Lv. 23">

### DIN 118/211 · Dark King Behind the Veil • Lv. 33

**Creature** · Void · Exalted · **70 HP**

| | |
|---|---|
| Ascends from | Dark Shroud Usher • Lv. 23 |
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/dark_king_behind_the_veil_lv_33.png` |

**Ability: Trick of the Veiled King** (Once a turn)

> Once during your turn (before your attack), you may choose to have all damage counters on your opponent's creatures randomly rearranged (your opponent's creatures cannot be defeated in this way). This ability can't be used if Dark King Behind the Veil is Asleep, Confused, or Paralyzed.

Effect: `scramble`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Sweep from the Board** | 2 Void | — | Flip a coin. If heads, your opponent shuffles a random creature and all cards bound to it into their deck. | `foe_to_deck` which=random, flip=heads |

*The Veiled King plays tricks with the wounds of the living.*

<img src="../art/cards/din/dark_king_behind_the_veil_lv_33.png" width="160" alt="Dark King Behind the Veil • Lv. 33">

### DIN 119/211 · Pillowshade Novice • Lv. 10

**Creature** · Void · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/pillowshade_novice_lv_10.png` |

**Ability: Far-Swinging Pendulum** (Once a turn)

> Once during your turn (before your attack), you may flip a coin. If heads, the opposing Vanguard is now Asleep; if tails, your Vanguard is now Asleep. The ability can't be used if Pillowshade Novice is Asleep, Confused, or Paralyzed.

Effect: `status` s=asleep, either=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **The Unlit Stair** | 1 Void + 1 Raw | 10 | The opposing Vanguard is now Asleep. | `status` s=asleep |

*Its brass pendulum ticks only in the dreams of those who watch it.*

<img src="../art/cards/din/pillowshade_novice_lv_10.png" width="160" alt="Pillowshade Novice • Lv. 10">

### DIN 120/211 · Dark Pendulum Mesmerist • Lv. 26

**Creature** · Void · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Pillowshade Novice |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_pendulum_mesmerist_lv_26.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Mesmerist's Fist** | 1 Void | 20 | — | — |
| **Pendulum over the Reserve** | 2 Void + 1 Raw | — | Your opponent flips a number of coins equal to the number of creatures in their Reserve. This attack does 20 damage times the number of tails. Don't apply Weakness and Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) | `no_wr`; `flip_times` n=foe_bench, each=20, foe=true, count=tails |

*Its pendulum swings over the whole Reserve, counting the ones who will fall.*

<img src="../art/cards/din/dark_pendulum_mesmerist_lv_26.png" width="160" alt="Dark Pendulum Mesmerist • Lv. 26">

### DIN 121/211 · Grandmaster of the Silent Choir • Lv. 45

**Creature** · Void · Exalted · **90 HP**

| | |
|---|---|
| Ascends from | Hollow Cantor |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/grandmaster_of_the_silent_choir_lv_45.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Panic of the Choir** | 2 Void | 30 | If the opposing Vanguard is Void, this attack's base damage is doubled. | `elem_bonus` elem=void, mult=2 |
| **Return the Wounds** | 3 Void | — | Discard all crystals bound to Grandmaster of the Silent Choir. Move all damage counters from Grandmaster of the Silent Choir to the opposing Vanguard. | `move_wounds` discard=true |

*The choir rehearses in silence; only the lantern glass vibrates when a singer misses a note.*

<img src="../art/cards/din/grandmaster_of_the_silent_choir_lv_45.png" width="160" alt="Grandmaster of the Silent Choir • Lv. 45">

### DIN 122/211 · King Behind the Veil • Lv. 40

**Creature** · Void · Exalted · **80 HP**

| | |
|---|---|
| Ascends from | Shroud Usher • Lv. 17 |
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/king_behind_the_veil_lv_40.png` |

**Ability: Banish to the Hand** (On summon)

> When you play King Behind the Veil from your hand, you may flip a coin. If heads, choose 1 of your opponent's creatures. Your opponent returns that creature and all cards bound to it to their hand.

Effect: `bounce` flip=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Horror Behind the Veil** | 3 Void | 30 | Flip a coin. If heads, the opposing Vanguard is now Asleep. If tails, the opposing Vanguard is now Confused. | `status_either` heads=asleep, tails=confused |

*In the empty theater its lantern guides the audience to seats that vanished years ago.*

<img src="../art/cards/din/king_behind_the_veil_lv_40.png" width="160" alt="King Behind the Veil • Lv. 40">

### DIN 123/211 · Exiled Mirror Scion • Lv. 30

**Creature** · Void · Base · **60 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/exiled_mirror_scion_lv_30.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Rearrange the Facets** | 1 Void | — | Flip a coin. If heads, choose a basic Crystal bound to 1 of your opponent's creatures and bind it to another of your opponent's creatures of your choice. | `move_foe_energy` from=any, flip=heads |
| **Hand of the Unseen** | 3 Void | — | Choose 1 of your opponent's creatures. This attack does 30 damage to that creature. Don't apply Weakness and Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) | `snipe` n=30, who=any |

*The mirror court sealed every looking glass except the one from which its heir escaped.*

<img src="../art/cards/din/exiled_mirror_scion_lv_30.png" width="160" alt="Exiled Mirror Scion • Lv. 30">

### DIN 124/211 · Grey Reliquary Exiled Mirror Scion • Lv. 35

**Creature** · Void · Base · **70 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/grey_reliquary_exiled_mirror_scion_lv_35.png` |

**Ability: Grey Tide of Darkness** (Always on)

> Whenever 1 of your creatures with Dark in their names does damage to any creature with an attack, flip a coin. If heads, flip another coin. If the second coin is heads, that attack does 20 more damage. If the second coin is tails, that attack does 10 more damage. If you have more than 1 Grey Reliquary Exiled Mirror Scion in play, use only 1 Grey Tide of Darkness for an attack. This ability stops working while Grey Reliquary Exiled Mirror Scion is Asleep, Confused, or Paralyzed.

Effect: `double_coin` named=Dark, hi=20, lo=10

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Amplify the Dark Choir** | 2 Void | 20 | Flip a number of coins equal to the number of creatures with Dark in their names in your Reserve. This attack does 20 damage plus 20 damage times the number of heads. | `flip_times` n=dark_bench, each=20 |

*Recast by the Grey Reliquary, it amplifies every Dark creature that fights beside it.*

<img src="../art/cards/din/grey_reliquary_exiled_mirror_scion_lv_35.png" width="160" alt="Grey Reliquary Exiled Mirror Scion • Lv. 35">

## Darkness Invasion — Stone creatures

### DIN 125/211 · Cobblekin • Lv. 15

**Creature** · Stone · Base · **50 HP**

| | |
|---|---|
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/cobblekin_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gatehouse Rush** | 1 Raw | 10 | — | — |
| **Set the Enamel** | 1 Stone + 1 Raw | — | During your opponent's next turn, if Cobblekin would be damaged by an attack, prevent that attack's damage done to Cobblekin if that damage is 20 or less. | `harden` n=20 |

*The masons left one stone unchiseled in every wall, so the cathedral could find its feet.*

<img src="../art/cards/din/cobblekin_lv_15.png" width="160" alt="Cobblekin • Lv. 15">

### DIN 126/211 · Ossuary Page • Lv. 14

**Creature** · Stone · Base · **40 HP**

| | |
|---|---|
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/ossuary_page_lv_14.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Cast the Knucklebone** | 1 Stone | — | Flip a coin. If heads, this attack does 30 damage to the opposing Vanguard. If tails, this attack does 10 damage to 1 of your opponent's Reserve creatures. (Don't apply Weakness and Resistance for Reserve creatures.) | `either` heads=[{"op": "plus", "n": 30}], tails=[{"op": "snipe", "n": 10}] |

*The oathkeeper returns each borrowed bone to its niche before sunrise.*

<img src="../art/cards/din/ossuary_page_lv_14.png" width="160" alt="Ossuary Page • Lv. 14">

### DIN 127/211 · Ribbonstep Initiate • Lv. 23

**Creature** · Stone · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/ribbonstep_initiate_lv_23.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Twin Heel Sigil** | 2 Stone | — | Flip 2 coins. This attack does 30 damage times the number of heads. | `flip_times` n=2, each=30 |
| **Ribbon Wheel Kick** | 2 Stone + 1 Raw | 30 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*Its sash traces the arc of each kick in a script taught only at dawn.*

<img src="../art/cards/din/ribbonstep_initiate_lv_23.png" width="160" alt="Ribbonstep Initiate • Lv. 23">

### DIN 128/211 · Glyphwright Champion • Lv. 24

**Creature** · Stone · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Rune Mason’s Apprentice |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/glyphwright_champion_lv_24.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wicked Rune Jab** | 1 Stone + 1 Raw | 20 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Rune-Charged Blow** | 3 Raw | — | Flip a coin. If heads, this attack does 20 damage to 1 of your opponent's creatures. Apply Weakness and Resistance. | `snipe` n=20, who=any, weakness=true, flip=heads |

*The guild cuts its vows into keystones. Its grandmaster once held an arch in place barehanded until dawn.*

<img src="../art/cards/din/glyphwright_champion_lv_24.png" width="160" alt="Glyphwright Champion • Lv. 24">

### DIN 129/211 · Basalt Porter • Lv. 27

**Creature** · Stone · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Cobblekin |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/basalt_porter_lv_27.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Scatter the Cairn** | 2 Stone + 1 Raw | 30 | Flip 2 coins. For each heads, put 1 damage counter on 1 of your opponent's Reserve creatures. | `snipe` n=10, coins=2 |

*The masons left one stone unchiseled in every wall, so the cathedral could find its feet.*

<img src="../art/cards/din/basalt_porter_lv_27.png" width="160" alt="Basalt Porter • Lv. 27">

### DIN 130/211 · Bastion Lancer • Lv. 37

**Creature** · Stone · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Rampart Calf |
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/bastion_lancer_lv_37.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Quarry the Mountain** | 1 Stone | 10 | Discard the top 5 cards of your deck. If any of those cards are Stone Crystals, put them into your hand. | `dig` n=5, elem=neutral |
| **Lancer's Double Thrust** | 3 Stone | 30 | Flip a coin. If heads, this attack does 20 more damage. | `flip_bonus` n=20 |

*The stone clinging to its hide bears the mason’s mark of a long-fallen fort.*

<img src="../art/cards/din/bastion_lancer_lv_37.png" width="160" alt="Bastion Lancer • Lv. 37">

### DIN 131/211 · Dune Thimble • Lv. 15

**Creature** · Stone · Base · **40 HP**

| | |
|---|---|
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/dune_thimble_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Belladonna Thorn** | 1 Stone | 10 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |
| **Unerring Dune Star** | 1 Stone | 20 | This attack's damage isn't affected by Weakness, Resistance, Abilities, or any other effects on the opposing Vanguard. | `pierce` |

*The dune glows red where its claws have turned sand to glass.*

<img src="../art/cards/din/dune_thimble_lv_15.png" width="160" alt="Dune Thimble • Lv. 15">

### DIN 132/211 · Glassblade Burrower • Lv. 35

**Creature** · Stone · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Dune Thimble |
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/glassblade_burrower_lv_35.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Veil of Dune Dust** | 1 Stone | — | Flip a coin. If heads, prevent all damage done to Glassblade Burrower during your opponent's next turn. | `shield` flip=heads |
| **Glassblade Roll** | 3 Stone | 40 | Flip 3 coins. This attack does 10 more damage for each heads. Then, Glassblade Burrower does 10 damage times the number of heads to itself. | `flip_times` n=3, each=10, recoil=10 |

*The dune glows red where its claws have turned sand to glass.*

<img src="../art/cards/din/glassblade_burrower_lv_35.png" width="160" alt="Glassblade Burrower • Lv. 35">

### DIN 133/211 · Rune Mason’s Apprentice • Lv. 18

**Creature** · Stone · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/rune_masons_apprentice_lv_18.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Measure the Strike** | 1 Raw | — | Flip a coin. If heads, during your next turn, Rune Mason’s Apprentice's Spiral Chisel attack's base damage is doubled. If tails, Rune Mason’s Apprentice can't use Spiral Chisel during your next turn. | `either` heads=[{"op": "charge", "mult": 2, "name": "Spiral Chisel"}], tails=[{"op": "cooldown", "name": "Spiral Chisel"}] |
| **Spiral Chisel** | 1 Stone + 1 Raw | 30 | — | — |

*The guild cuts its vows into keystones. Its grandmaster once held an arch in place barehanded until dawn.*

<img src="../art/cards/din/rune_masons_apprentice_lv_18.png" width="160" alt="Rune Mason’s Apprentice • Lv. 18">

### DIN 134/211 · Glyphwright Champion • Lv. 28

**Creature** · Stone · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Rune Mason’s Apprentice |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/glyphwright_champion_lv_28.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Champion's Heel** | 2 Stone | 30 | — | — |
| **Measured Fist** | 3 Stone | 30 | Flip a coin. If heads, this attack does 20 more damage. | `flip_bonus` n=20 |

*The guild cuts its vows into keystones. Its grandmaster once held an arch in place barehanded until dawn.*

<img src="../art/cards/din/glyphwright_champion_lv_28.png" width="160" alt="Glyphwright Champion • Lv. 28">

### DIN 135/211 · Basalt Porter • Lv. 28

**Creature** · Stone · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Cobblekin |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/basalt_porter_lv_28.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Rolling Cairn** | 2 Stone | — | Flip a coin until you get tails. This attack does 20 damage times the number of heads. | `flip_until` each=20 |
| **Break the Keystone** | 3 Stone | 50 | Does 10 damage to each of your Reserve creatures. (Don't apply Weakness and Resistance for Reserve creatures.) | `bench` n=10, who=own |

*The masons left one stone unchiseled in every wall, so the cathedral could find its feet.*

<img src="../art/cards/din/basalt_porter_lv_28.png" width="160" alt="Basalt Porter • Lv. 28">

### DIN 136/211 · Sigilfist Initiate • Lv. 23

**Creature** · Stone · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/sigilfist_initiate_lv_23.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Swift Sigilfist** | 1 Stone | 20 | Flip a coin. If heads, this attack does 10 damage to 1 of your opponent's Reserve creatures. (Don't apply Weakness and Resistance for Reserve creatures.) | `snipe` n=10, flip=heads |

*Fresh warding ink shines across its knuckles before each bout.*

<img src="../art/cards/din/sigilfist_initiate_lv_23.png" width="160" alt="Sigilfist Initiate • Lv. 23">

### DIN 137/211 · Pebble Mole • Lv. 15

**Creature** · Stone · Base · **40 HP**

| | |
|---|---|
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/pebble_mole_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Tunnel Beneath the Court** | 1 Stone | — | Choose 1 of your opponent's creatures. This attack does 10 damage to that creature. Don't apply Weakness and Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) | `snipe` n=10, who=any |
| **Copperclaw** | 1 Stone + 1 Raw | 20 | — | — |

*A line of trembling flagstones marks the newest passage beneath the mint.*

<img src="../art/cards/din/pebble_mole_lv_15.png" width="160" alt="Pebble Mole • Lv. 15">

### DIN 138/211 · Dark Vaultbreaker Pack • Lv. 18

**Creature** · Stone · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Pebble Mole |
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_vaultbreaker_pack_lv_18.png` |

**Ability: Open the Sinkhole** (Always on)

> Whenever your opponent's Vanguard withdraws, your opponent flips a coin. If tails, this ability does 20 damage to that creature. (Don't apply Weakness and Resistance.) This ability stops working while Dark Vaultbreaker Pack is Asleep, Confused, or Paralyzed.

Effect: `withdraw_toll` n=20

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Topple the Vault** | 2 Stone | 20 | Your opponent flips a coin. If tails, this attack does 20 damage plus 20 more damage; if heads, this attack does 20 damage. | `either` tails=[{"op": "plus", "n": 20}], foe=true |

*Where it has tunneled, the road home falls away beneath fleeing feet.*

<img src="../art/cards/din/dark_vaultbreaker_pack_lv_18.png" width="160" alt="Dark Vaultbreaker Pack • Lv. 18">

### DIN 139/211 · Dark Brazen Bell Ogre • Lv. 23

**Creature** · Stone · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Clapper Imp |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_brazen_bell_ogre_lv_23.png` |

**Ability: Ogre's Madness** (Always on)

> If Dark Brazen Bell Ogre does any damage while it's Confused (even to itself), it does 30 more damage.

Effect: `madness` n=30, any_cond=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Brazen Frenzy** | 2 Stone | 40 | Dark Brazen Bell Ogre is now Confused (after doing damage). | `status` s=confused, who=self |

*The bell it carries is cracked; every peal drives it further into rage.*

<img src="../art/cards/din/dark_brazen_bell_ogre_lv_23.png" width="160" alt="Dark Brazen Bell Ogre • Lv. 23">

### DIN 140/211 · Rune Mason’s Apprentice • Lv. 24

**Creature** · Stone · Base · **50 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/rune_masons_apprentice_lv_24.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Apprentice's Fist** | 2 Raw | 20 | — | — |
| **Mason's Heel** | 1 Stone + 2 Raw | 30 | — | — |

*The guild cuts its vows into keystones. Its grandmaster once held an arch in place barehanded until dawn.*

<img src="../art/cards/din/rune_masons_apprentice_lv_24.png" width="160" alt="Rune Mason’s Apprentice • Lv. 24">

### DIN 141/211 · Dark Glyphwright Champion • Lv. 28

**Creature** · Stone · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Rune Mason’s Apprentice |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_glyphwright_champion_lv_28.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Haul from the Ranks** | 2 Stone + 1 Raw | 20 | Before doing damage, choose 1 of your opponent's Reserve creatures and switch it with the opposing Vanguard. Do the damage to the new opposing Vanguard. This attack can't be used if your opponent has no Reserve creatures. | `pull` before=true, needs_bench=true |
| **Shove from the Arch** | 2 Stone + 1 Raw | 30 | If your opponent has any Reserve creatures, they choose 1 of them and switch it with the opposing Vanguard. (Do the damage before switching the creature.) | `switch_foe` |

*It hauls rivals out of the ranks the way a mason hauls stone.*

<img src="../art/cards/din/dark_glyphwright_champion_lv_28.png" width="160" alt="Dark Glyphwright Champion • Lv. 28">

### DIN 142/211 · Dark Grandmaster of the Living Arch • Lv. 30

**Creature** · Stone · Exalted · **70 HP**

| | |
|---|---|
| Ascends from | Dark Glyphwright Champion • Lv. 28 |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/dark_grandmaster_of_the_living_arch_lv_30.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Titan’s Signet** | 2 Stone | 30 | — | — |
| **Hurl from the Arch** | 3 Stone + 1 Raw | — | Your opponent shuffles their Vanguard and all cards bound to it into their deck. This attack can't be used if your opponent has no Reserve creatures. | `foe_to_deck` needs_bench=true |

*Its arches carry no roof; they only cast the unworthy back into the deck.*

<img src="../art/cards/din/dark_grandmaster_of_the_living_arch_lv_30.png" width="160" alt="Dark Grandmaster of the Living Arch • Lv. 30">

### DIN 143/211 · Cairncoil Wyrmling • Lv. 25

**Creature** · Stone · Base · **70 HP**

| | |
|---|---|
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/cairncoil_wyrmling_lv_25.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gilded Fetters** | 1 Stone | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Seal with Stone** | 2 Stone | 20 | Flip a coin. If heads, the opposing Vanguard can't withdraw during your opponent's next turn. | `root` flip=heads |

*Travelers stack loose stones beside its trail, never realizing who collects them.*

<img src="../art/cards/din/cairncoil_wyrmling_lv_25.png" width="160" alt="Cairncoil Wyrmling • Lv. 25">

### DIN 144/211 · Dark Ivory Oathkeeper • Lv. 27

**Creature** · Stone · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Ossuary Page |
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_ivory_oathkeeper_lv_27.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Ossuary Ram** | 2 Stone | 20 | Does a randomly selected amount of damage (0, 10, or 20) to 1 of your opponent's Reserve creatures chosen at random. Then, the opposing Vanguard is switched with a Reserve creatures chosen at random. | `bench_random` max=20; `switch_foe` random=true |

*It carries the bones of the oath it broke and swings them at random.*

<img src="../art/cards/din/dark_ivory_oathkeeper_lv_27.png" width="160" alt="Dark Ivory Oathkeeper • Lv. 27">

### DIN 145/211 · Pebble Mole • Lv. 16

**Creature** · Stone · Base · **50 HP**

| | |
|---|---|
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/pebble_mole_lv_16.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Quillprick** | 1 Stone | 10 | — | — |
| **Stumble into Stone** | 1 Stone + 1 Raw | 20 | Flip a coin. If heads, this attack does 20 damage plus 10 more damage. | `flip_bonus` n=10 |

*A line of trembling flagstones marks the newest passage beneath the mint.*

<img src="../art/cards/din/pebble_mole_lv_16.png" width="160" alt="Pebble Mole • Lv. 16">

### DIN 146/211 · Vaultbreaker Pack • Lv. 40

**Creature** · Stone · Ascended · **80 HP**

| | |
|---|---|
| Ascends from | Pebble Mole |
| Weakness | Grove (×2 damage) |
| Resistance | Storm (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/vaultbreaker_pack_lv_40.png` |

**Ability: Descent to the Vault** (Always on)

> As long as Vaultbreaker Pack is in your Reserve, prevent all damage done to Vaultbreaker Pack by attacks (both yours and your opponent's).

Effect: `bench_ward`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Tremor Through the Vault** | 3 Stone | 30 | This attack does 10 damage to up to 2 of your opponent's Reserve creatures. (Don't apply Weakness or Resistance for Reserve creatures.) | `snipe` n=10, count=2 |

*A line of trembling flagstones marks the newest passage beneath the mint.*

<img src="../art/cards/din/vaultbreaker_pack_lv_40.png" width="160" alt="Vaultbreaker Pack • Lv. 40">

### DIN 147/211 · Grandmaster of the Living Arch • Lv. 54

**Creature** · Stone · Exalted · **90 HP**

| | |
|---|---|
| Ascends from | Glyphwright Champion |
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/grandmaster_of_the_living_arch_lv_54.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Seething Arch** | 2 Stone | 20 | Flip a number of coins equal to the number of damage counters on Grandmaster of the Living Arch. This attack does 20 damage plus 10 more damage for each heads. | `flip_times` n=counters, each=10 |
| **Hurl from the Arch** | 2 Stone + 2 Raw | 50 | If your opponent has any Reserve creatures, they choose 1 of them and switch it with the opposing Vanguard. (Do the damage before switching the creature.) | `switch_foe` |

*The guild cuts its vows into keystones. Its grandmaster once held an arch in place barehanded until dawn.*

<img src="../art/cards/din/grandmaster_of_the_living_arch_lv_54.png" width="160" alt="Grandmaster of the Living Arch • Lv. 54">

### DIN 148/211 · Cathedral Colossus • Lv. 37

**Creature** · Stone · Exalted · **80 HP**

| | |
|---|---|
| Ascends from | Basalt Porter |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/cathedral_colossus_lv_37.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Roll Through the Hall** | 2 Raw | 20 | — | — |
| **Cathedral Barrage** | 3 Stone | — | You may discard up to 5 Stone Crystals bound to Cathedral Colossus. For each Stone Crystal you discarded, choose 1 of your opponent's creatures and this attack does 20 damage to it. (You may choose the same creature more than once.) Don't apply Weakness or Resistance. | `discard_for_damage` max=5, elem=neutral, each=20, to=any |

*The masons left one stone unchiseled in every wall, so the cathedral could find its feet.*

<img src="../art/cards/din/cathedral_colossus_lv_37.png" width="160" alt="Cathedral Colossus • Lv. 37">

## Darkness Invasion — Native creatures

### DIN 149/211 · Silverglass Kitten • Lv. 17

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/silverglass_kitten_lv_17.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Runefang** | 1 Raw | 10 | — | — |
| **Silverclaw Flurry** | 2 Raw | — | Flip 3 coins. This attack does 10 damage times the number of heads. | `flip_times` n=3, each=10 |

*Its reflection wears a jeweled collar even when the cat slips free of its own.*

<img src="../art/cards/din/silverglass_kitten_lv_17.png" width="160" alt="Silverglass Kitten • Lv. 17">

### DIN 150/211 · Needle Rook • Lv. 9

**Creature** · Native · Base · **40 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/needle_rook_lv_9.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Quillprick** | 1 Raw | 10 | — | — |
| **Mantle Sweep** | 2 Raw | 20 | — | — |

*The iron weathercocks above the library all point away from the rookery.*

<img src="../art/cards/din/needle_rook_lv_9.png" width="160" alt="Needle Rook • Lv. 9">

### DIN 151/211 · Bellstar Sprite • Lv. 15

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/bellstar_sprite_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Follow the Bell** | 1 Raw | — | Switch the opposing Vanguard with 1 of your opponent's Reserve creatures. | `pull` |
| **Starlit Fingers** | 2 Raw | 10 | The opposing Vanguard is now Asleep. | `status` s=asleep |

*It reads the spaces between bell notes as easily as a scribe reads ink.*

<img src="../art/cards/din/bellstar_sprite_lv_15.png" width="160" alt="Bellstar Sprite • Lv. 15">

### DIN 152/211 · Relicwing Predator • Lv. 30

**Creature** · Native · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Sealed Amber Fossil |
| Weakness | Grove (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/relicwing_predator_lv_30.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Belfry Dissonance** | 1 Raw | — | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |
| **Relic Spiral Dive** | 3 Raw | 40 | Relicwing Predator does 10 damage to itself. Don't apply Weakness and Resistance. | `recoil` n=10 |

*Broken archways funnel the wind beneath its wings just as the ancient builders intended.*

<img src="../art/cards/din/relicwing_predator_lv_30.png" width="160" alt="Relicwing Predator • Lv. 30">

### DIN 153/211 · Ribbonjaw Familiar • Lv. 20

**Creature** · Native · Base · **60 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/ribbonjaw_familiar_lv_20.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Taste the Seal** | 1 Raw | — | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |
| **Ring the Flagstones** | 2 Raw | 20 | Flip a coin. If heads, this attack does 10 more damage. | `flip_bonus` n=10 |

*It tastes the wax on a sealed letter to tell which court sent it.*

<img src="../art/cards/din/ribbonjaw_familiar_lv_20.png" width="160" alt="Ribbonjaw Familiar • Lv. 20">

### DIN 154/211 · Gilded Aurochs • Lv. 35

**Creature** · Native · Base · **70 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/gilded_aurochs_lv_35.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Stamp the Flagstones** | 2 Raw | 20 | Flip a coin. If heads, this attack does 10 more damage. If tails, your opponent switches the opposing Vanguard with 1 of their Reserve creatures. | `either` heads=[{"op": "plus", "n": 10}], tails=[{"op": "switch_foe"}] |

*Three bell ropes trail from its harness, each tuned to a different gate.*

<img src="../art/cards/din/gilded_aurochs_lv_35.png" width="160" alt="Gilded Aurochs • Lv. 35">

### DIN 155/211 · Folded Vellum Imp • Lv. 18

**Creature** · Native · Base · **40 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/folded_vellum_imp_lv_18.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Folded Volley** | 1 Raw | — | Flip 3 coins. This attack does 10 damage times the number of heads. | `flip_times` n=3, each=10 |
| **Second Vellum Fold** | 2 Raw | — | Change Folded Vellum Imp's Resistance to an element of your choice other than Native. | `reresist` elem=choose |

*A scrap of spell vellum folded itself into a creature and walked off the scribe’s desk.*

<img src="../art/cards/din/folded_vellum_imp_lv_18.png" width="160" alt="Folded Vellum Imp • Lv. 18">

### DIN 156/211 · Pennant Falcon • Lv. 38

**Creature** · Native · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Giltwing Fledgling |
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/pennant_falcon_lv_38.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Pennant Twister** | 2 Raw | 20 | Unless this attack defeats the opposing Vanguard, flip a coin. If heads, return all Tactics and crystals bound to the opposing Vanguard to your opponent's hand. | `bounce_cards` coin=true |
| **Ride the High Draft** | 3 Raw | 30 | Flip a coin. If tails, this attack does nothing. If heads, prevent all effects of attacks, including damage, done to Pennant Falcon during your opponent's next turn. | `either` heads=[{"op": "veil"}], tails=[{"op": "fail"}] |

*Every pennant in the cliff city bears a feather freely given by the flock.*

<img src="../art/cards/din/pennant_falcon_lv_38.png" width="160" alt="Pennant Falcon • Lv. 38">

### DIN 157/211 · Needle Rook • Lv. 12

**Creature** · Native · Base · **40 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/needle_rook_lv_12.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Briar Onslaught** | 1 Raw | — | Flip 2 coins. This attack does 10 damage times the number of heads. | `flip_times` n=2, each=10 |
| **Rook's Gust** | 1 Raw | 10 | — | — |

*The iron weathercocks above the library all point away from the rookery.*

<img src="../art/cards/din/needle_rook_lv_12.png" width="160" alt="Needle Rook • Lv. 12">

### DIN 158/211 · Prism Kit • Lv. 5

**Creature** · Native · Base · **30 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/prism_kit_lv_5.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wicktooth Cut** | 1 Raw | 10 | — | — |
| **Reckless Lunge** | 1 Raw | 20 | Flip a coin. If tails, this attack does nothing. | `flip_fail` |

*Its clear collar takes on the color of the first crystal it chooses.*

<img src="../art/cards/din/prism_kit_lv_5.png" width="160" alt="Prism Kit • Lv. 5">

### DIN 159/211 · Giltwing Fledgling • Lv. 10

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/giltwing_fledgling_lv_10.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Rook's Gust** | 1 Raw | 10 | — | — |
| **Lanternflash Lunge** | 2 Raw | 10 | Flip a coin. If heads, this attack does 20 more damage. | `flip_bonus` n=20 |

*Every pennant in the cliff city bears a feather freely given by the flock.*

<img src="../art/cards/din/giltwing_fledgling_lv_10.png" width="160" alt="Giltwing Fledgling • Lv. 10">

### DIN 160/211 · Tallow Mouse • Lv. 15

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/tallow_mouse_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Copperclaw** | 1 Raw | 10 | — | — |
| **Flick of the Tail** | 1 Raw | — | Flip a coin. If heads, the opposing Vanguard can't attack during your opponent's next turn. | `disarm` flip=heads |

*Chandlers leave a saucer of wax out at night to keep little teeth from their best candles.*

<img src="../art/cards/din/tallow_mouse_lv_15.png" width="160" alt="Tallow Mouse • Lv. 15">

### DIN 161/211 · Spire Impaler • Lv. 24

**Creature** · Native · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Needle Rook |
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/spire_impaler_lv_24.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lanternflash Lunge** | 2 Raw | 10 | Flip a coin. If heads, this attack does 20 more damage. | `flip_bonus` n=20 |
| **Spiral Descent** | 3 Raw | 50 | Flip a coin. If tails, this attack does nothing. | `flip_fail` |

*The iron weathercocks above the library all point away from the rookery.*

<img src="../art/cards/din/spire_impaler_lv_24.png" width="160" alt="Spire Impaler • Lv. 24">

### DIN 162/211 · Velvet Chorister • Lv. 40

**Creature** · Native · Ascended · **90 HP**

| | |
|---|---|
| Ascends from | Hushbell Imp • Lv. 12 |
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/velvet_chorister_lv_40.png` |

**Ability: Chorister's Aid** (Once a turn)

> Once during your turn (before your attack), if Velvet Chorister is in your Reserve, you may flip a coin. If heads, remove 1 affliction from your Vanguard. This ability can't be used if Velvet Chorister is Asleep, Confused, or Paralyzed.

Effect: `cure_one` bench_only=true, flip=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Brocade Mantle** | 4 Raw | 20 | All damage done to Velvet Chorister by attacks during your opponent's next turn is reduced by 10 (after applying Weakness and Resistance.) | `brace` n=10, after=true |

*Caravan guards stuff their ears with wool when the little choir begins its evening round.*

<img src="../art/cards/din/velvet_chorister_lv_40.png" width="160" alt="Velvet Chorister • Lv. 40">

### DIN 163/211 · Twinquill Runner • Lv. 8

**Creature** · Native · Base · **40 HP**

| | |
|---|---|
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/twinquill_runner_lv_8.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wardhound’s Warning** | 1 Raw | — | During your opponent's next turn, any damage done by attacks from the opposing Vanguard is reduced by 10 (before applying Weakness and Resistance). | `brace` n=10 |
| **Quillprick** | 2 Raw | 20 | — | — |

*Gatekeepers stamp a separate travel seal for every head.*

<img src="../art/cards/din/twinquill_runner_lv_8.png" width="160" alt="Twinquill Runner • Lv. 8">

### DIN 164/211 · Triskelion Outrider • Lv. 25

**Creature** · Native · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Twinquill Runner |
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/triskelion_outrider_lv_25.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Shatterstep** | 1 Raw | 20 | — | — |
| **Triskelion Strike** | 3 Raw | — | Flip 3 coins. This attack does 20 damage times the number of heads. | `flip_times` n=3, each=20 |

*Gatekeepers stamp a separate travel seal for every head.*

<img src="../art/cards/din/triskelion_outrider_lv_25.png" width="160" alt="Triskelion Outrider • Lv. 25">

### DIN 165/211 · Hearthsleep Giantling • Lv. 35

**Creature** · Native · Base · **90 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 4 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/hearthsleep_giantling_lv_35.png` |

**Ability: Block the Hearth Door** (Always on)

> As long as Hearthsleep Giantling is your Vanguard, the opposing Vanguard can't withdraw. This ability stops working when Hearthsleep Giantling is affected by an affliction.

Effect: `block_retreat` no_status=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Turn in the Hearth** | 4 Raw | 30 | Hearthsleep Giantling is now Asleep. Flip a coin. If heads, the opposing Vanguard is now Asleep. | `status` s=asleep, who=self; `status` s=asleep, flip=heads |

*An innkeeper built a hearth around it rather than wake it for the winter.*

<img src="../art/cards/din/hearthsleep_giantling_lv_35.png" width="160" alt="Hearthsleep Giantling • Lv. 35">

### DIN 166/211 · Clapper Imp • Lv. 14

**Creature** · Native · Base · **40 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | None |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/clapper_imp_lv_14.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Shuffle the Pack** | 1 Raw | — | Shuffle your opponent's deck. | `shuffle_foe_deck` |
| **Clapper's Fury** | 1 Stone + 1 Raw | 20 | Flip a coin. If heads, this attack does 20 damage plus 20 more damage; if tails, this attack does 20 damage. | `flip_bonus` n=20 |

*Bell founders cool their molds before dusk; one cracked note will rouse the ogre.*

<img src="../art/cards/din/clapper_imp_lv_14.png" width="160" alt="Clapper Imp • Lv. 14">

### DIN 167/211 · Amber Buckler Beetle • Lv. 22

**Creature** · Native · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Sealed Amber Fossil |
| Weakness | Grove (×2 damage) |
| Resistance | None |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/amber_buckler_beetle_lv_22.png` |

**Ability: Return to Amber** (Once a turn)

> Once during your turn (before your attack), you may flip a coin. If heads, return all Ascension cards from 1 of your creatures in play that ascends from Sealed Amber Fossil to your hand. This ability can't be used if Amber Buckler Beetle is Asleep, Confused, or Paralyzed.

Effect: `unevolve` from=Sealed Amber Fossil, flip=true

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Amber Claws** | 2 Raw | 10 | Flip a coin. If heads, this attack does 30 more damage. | `flip_bonus` n=30 |

*An amber seal split open in the armory; the blades inside were still sharp.*

<img src="../art/cards/din/amber_buckler_beetle_lv_22.png" width="160" alt="Amber Buckler Beetle • Lv. 22">

### DIN 168/211 · Tallow Mouse • Lv. 12

**Creature** · Native · Base · **40 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/tallow_mouse_lv_12.png` |

**Ability: Swap the Oath** (Once a turn)

> Once during your turn (before your attack), you may switch 1 of your Sigils with the top card of your deck. This ability can't be used if Tallow Mouse is Asleep, Confused, or Paralyzed.

Effect: `swap_prize`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Lanternflash Lunge** | 1 Raw | 10 | Flip a coin. If heads, this attack does 10 damage plus 10 more damage; if tails, this attack does 10 damage. | `flip_bonus` n=10 |

*Chandlers leave a saucer of wax out at night to keep little teeth from their best candles.*

<img src="../art/cards/din/tallow_mouse_lv_12.png" width="160" alt="Tallow Mouse • Lv. 12">

### DIN 169/211 · Dark Wicktooth Prowler • Lv. 25

**Creature** · Native · Ascended · **50 HP**

| | |
|---|---|
| Ascends from | Tallow Mouse |
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_wicktooth_prowler_lv_25.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Wicktooth Cut** | 2 Raw | 20 | — | — |
| **Wicktooth Ravage** | 3 Raw | 50 | Flip a coin. If tails, this attack does nothing. | `flip_fail` |

*Its teeth gnaw through lantern wicks and leave whole streets in the dark.*

<img src="../art/cards/din/dark_wicktooth_prowler_lv_25.png" width="160" alt="Dark Wicktooth Prowler • Lv. 25">

### DIN 170/211 · Prism Kit • Lv. 9

**Creature** · Native · Base · **40 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/prism_kit_lv_9.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Gatehouse Rush** | 1 Raw | 10 | — | — |
| **Pocket of Dune Dust** | 2 Raw | 10 | If the opposing Vanguard tries to attack during your opponent's next turn, your opponent flips a coin. If tails, that attack does nothing. | `blind` |

*Its clear collar takes on the color of the first crystal it chooses.*

<img src="../art/cards/din/prism_kit_lv_9.png" width="160" alt="Prism Kit • Lv. 9">

### DIN 171/211 · Dark Spire Impaler • Lv. 25

**Creature** · Native · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Needle Rook |
| Weakness | Storm (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_spire_impaler_lv_25.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Climb the Spire** | 1 Raw | — | During your next turn, Dark Spire Impaler's Impaler's Plunge attack's base damage is doubled. | `charge` mult=2 |
| **Impaler's Plunge** | 2 Raw | 40 | During your next turn, Dark Spire Impaler can't attack or withdraw. | `disarm` who=self; `root` who=self |

*It climbs above the spires, then falls on its prey like a dropped spear.*

<img src="../art/cards/din/dark_spire_impaler_lv_25.png" width="160" alt="Dark Spire Impaler • Lv. 25">

### DIN 172/211 · Dark Carillon Oracle • Lv. 33

**Creature** · Native · Ascended · **70 HP**

| | |
|---|---|
| Ascends from | Bellstar Sprite |
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_carillon_oracle_lv_33.png` |

**Ability: Shroud of Darkness** (Always on)

> If your Dark creature is the Vanguard, all damage from attacks done to it during your opponent's turn is reduced by a random number (0, 10, 20). This ability stops working if Dark Carillon Oracle is Asleep, Confused, or Paralyzed.

Effect: `shroud` named=Dark, cuts=[0, 10, 20]

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Dark Carol** | 3 Raw | 20 | Flip a coin. If heads, the opposing Vanguard is now Asleep, and this attack also does 10 damage to each of your opponent's Reserve creatures that isn't a Dark creature. (Don't apply Weakness and Resistance for Reserve creatures.) | `either` heads=[{"op": "status", "s": "asleep"}, {"op": "bench", "n": 10, "not_dark": true}] |

*Its carol lulls the Courts to sleep while Dark creatures shelter in its shadow.*

<img src="../art/cards/din/dark_carillon_oracle_lv_33.png" width="160" alt="Dark Carillon Oracle • Lv. 33">

### DIN 173/211 · Silverglass Kitten • Lv. 10

**Creature** · Native · Base · **40 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/silverglass_kitten_lv_10.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Fling the Toll Coin** | 2 Raw | — | Choose 1 of your opponent's creatures and flip a coin. If heads, this attack does 20 damage to that creature. Don't apply Weakness and Resistance for this attack. (Any other effects that would happen after applying Weakness and Resistance still happen.) | `snipe` n=20, who=any, flip=heads |

*Its reflection wears a jeweled collar even when the cat slips free of its own.*

<img src="../art/cards/din/silverglass_kitten_lv_10.png" width="160" alt="Silverglass Kitten • Lv. 10">

### DIN 174/211 · Dark Mirror Cat • Lv. 28

**Creature** · Native · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Silverglass Kitten • Lv. 14 |
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_mirror_cat_lv_28.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Mesmerizing Gaze** | 1 Raw | — | Flip a coin. If heads, choose 1 of your opponent's Reserve creatures and switch it with the opposing Vanguard. This attack can't be used if your opponent has no Reserve creatures. | `pull` flip=heads, needs_bench=true |
| **Venomed Claws** | 2 Raw | 10 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |

*Its silver glass shows rivals what they want, then poisons the reflection.*

<img src="../art/cards/din/dark_mirror_cat_lv_28.png" width="160" alt="Dark Mirror Cat • Lv. 28">

### DIN 175/211 · Salvebearer Sprite • Lv. 40

**Creature** · Native · Base · **100 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/salvebearer_sprite_lv_40.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Chapel Refrain** | 1 Raw | — | Flip a coin. If heads, the opposing Vanguard is now Asleep. | `status` s=asleep, flip=heads |
| **Twofold Rebuke** | 3 Raw | — | Flip 2 coins. This attack does 20 damage times the number of heads. | `flip_times` n=2, each=20 |

*Its satchel always holds one clean bandage more than the healer remembers packing.*

<img src="../art/cards/din/salvebearer_sprite_lv_40.png" width="160" alt="Salvebearer Sprite • Lv. 40">

### DIN 176/211 · Cradleback Guardian • Lv. 36

**Creature** · Native · Base · **80 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/cradleback_guardian_lv_36.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Runefang** | 2 Raw | 20 | — | — |
| **Cradle Crush** | 3 Raw | 80 | Flip 2 coins. If either of them is tails, this attack does nothing. | `flip_fail` n=2 |

*It keeps a cradle under its breastplate, safe behind the oldest ward it knows.*

<img src="../art/cards/din/cradleback_guardian_lv_36.png" width="160" alt="Cradleback Guardian • Lv. 36">

### DIN 177/211 · Folded Vellum Imp • Lv. 20

**Creature** · Native · Base · **40 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common |
| Picture | `art/cards/din/folded_vellum_imp_lv_20.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **First Vellum Fold** | 1 Raw | — | If the opposing Vanguard has a Weakness, you may change it to an element of your choice other than Native. | `reweak` elem=choose |
| **Violet Beam** | 3 Raw | 20 | Flip a coin. If heads, the opposing Vanguard is now Confused. | `status` s=confused, flip=heads |

*A scrap of spell vellum folded itself into a creature and walked off the scribe’s desk.*

<img src="../art/cards/din/folded_vellum_imp_lv_20.png" width="160" alt="Folded Vellum Imp • Lv. 20">

### DIN 178/211 · Bellcoil Wyrmling • Lv. 12

**Creature** · Native · Base · **40 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/bellcoil_wyrmling_lv_12.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Coil of Silk** | 2 Raw | 10 | Flip a coin. If heads, the opposing Vanguard is now Paralyzed. | `status` s=paralyzed, flip=heads |

*When the valley bells fall silent, a single scale continues to ring.*

<img src="../art/cards/din/bellcoil_wyrmling_lv_12.png" width="160" alt="Bellcoil Wyrmling • Lv. 12">

### DIN 179/211 · Dark Chimescale Herald • Lv. 28

**Creature** · Native · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Bellcoil Wyrmling |
| Weakness | None |
| Resistance | Void (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_chimescale_herald_lv_28.png` |

**Ability: Light of Ascension** (Once a turn)

> Once during your turn (before your attack), you may search your deck for an Ascension card. Show it to your opponent and put it into your hand. Shuffle your deck afterward. This ability can't be used if Dark Chimescale Herald is Asleep, Confused, or Paralyzed.

Effect: `fetch` what=evolve

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Chime-Tail Strike** | 3 Raw | 20 | Flip a coin. If heads, this attack does 20 damage plus 20 more damage; if tails, this attack does 20 damage. | `flip_bonus` n=20 |

*Its chimes call the next ascension out of the deck.*

<img src="../art/cards/din/dark_chimescale_herald_lv_28.png" width="160" alt="Dark Chimescale Herald • Lv. 28">

### DIN 180/211 · Dark Wyrm of the Last Peal • Lv. 33

**Creature** · Native · Exalted · **70 HP**

| | |
|---|---|
| Ascends from | Dark Chimescale Herald • Lv. 28 |
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/dark_wyrm_of_the_last_peal_lv_33.png` |

**Ability: Summon the Retinue** (On summon)

> When you play Dark Wyrm of the Last Peal from your hand, search your deck for up to 2 Base creatures and put them into your Reserve. Shuffle your deck afterward.

Effect: `call` n=2

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Peal of the Great Tail** | 4 Raw | 70 | Flip a coin. If tails, this attack does nothing. | `flip_fail` |

*Its last peal summons the Society's retinue from hiding.*

<img src="../art/cards/din/dark_wyrm_of_the_last_peal_lv_33.png" width="160" alt="Dark Wyrm of the Last Peal • Lv. 33">

### DIN 181/211 · Silverglass Kitten • Invasion • Lv. 14

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/silverglass_kitten_invasion_lv_14.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Copperclaw** | 1 Raw | 10 | — | — |
| **Silver Windfall** | 1 Raw | — | Flip a coin until you get tails. For each heads, draw a card. | `flip_until` draw=1 |

*Its reflection wears a jeweled collar even when the cat slips free of its own.*

<img src="../art/cards/din/silverglass_kitten_invasion_lv_14.png" width="160" alt="Silverglass Kitten • Invasion • Lv. 14">

### DIN 182/211 · Dark Mirror Cat • Echo • Lv. 28

**Creature** · Native · Ascended · **60 HP**

| | |
|---|---|
| Ascends from | Silverglass Kitten • Lv. 14 |
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | Free |
| Finishes | Common, Uncommon |
| Picture | `art/cards/din/dark_mirror_cat_echo_lv_28.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Mesmerizing Gaze** | 1 Raw | — | Flip a coin. If heads, choose 1 of your opponent's Reserve creatures and switch it with the opposing Vanguard. This attack can't be used if your opponent has no Reserve creatures. | `pull` flip=heads, needs_bench=true |
| **Venomed Claws** | 2 Raw | 10 | Flip a coin. If heads, the opposing Vanguard is now Poisoned. | `status` s=poison, flip=heads |

*Its silver glass shows rivals what they want, then poisons the reflection.*

<img src="../art/cards/din/dark_mirror_cat_echo_lv_28.png" width="160" alt="Dark Mirror Cat • Echo • Lv. 28">

### DIN 183/211 · Cradleback Guardian • Lv. 38

**Creature** · Native · Base · **80 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 3 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/cradleback_guardian_lv_38.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Spinning Knuckles** | 1 Raw | — | Flip 2 coins. This attack does 10 damage times the number of heads. | `flip_times` n=2, each=10 |
| **Titan’s Signet** | 3 Raw | 30 | — | — |

*It keeps a cradle under its breastplate, safe behind the oldest ward it knows.*

<img src="../art/cards/din/cradleback_guardian_lv_38.png" width="160" alt="Cradleback Guardian • Lv. 38">

### DIN 184/211 · Dashing Folded Vellum Imp • Lv. 15

**Creature** · Native · Base · **50 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/dashing_folded_vellum_imp_lv_15.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Rewrite the Vellum** | 3 Raw | — | You may change Dashing Folded Vellum Imp's Resistance to an element of your choice other than Native. If the opposing Vanguard has a Weakness, you may change it to an element of your choice other than Native. (Moving either creature to the Reserve ends the effect on that creature.) | `reresist` elem=choose; `reweak` elem=choose |
| **Folded Volley** | 3 Raw | — | Flip 3 coins. This attack does 20 damage times the number of heads. | `flip_times` n=3, each=20 |

*A scrap of spell vellum folded itself into a creature and walked off the scribe’s desk.*

<img src="../art/cards/din/dashing_folded_vellum_imp_lv_15.png" width="160" alt="Dashing Folded Vellum Imp • Lv. 15">

### DIN 185/211 · Ravenous Hearthsleep Giantling • Lv. 50

**Creature** · Native · Base · **100 HP**

| | |
|---|---|
| Weakness | Stone (×2 damage) |
| Resistance | Void (−20 damage) |
| Withdraw cost | 4 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/ravenous_hearthsleep_giantling_lv_50.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Raid the Larder** | 1 Raw | — | Put 1 Larder counter on Ravenous Hearthsleep Giantling. You can't use this attack if Ravenous Hearthsleep Giantling already has 2 Larder counters on it. | `larder` do=add, max=2 |
| **Roll Through the Hall** | 3 Raw | 20 | You may remove any number of Larder counters from Ravenous Hearthsleep Giantling. If you do, this attack does 20 damage plus 30 damage for each Larder counter you removed. If you don't, this attack does 20 damage. | `larder` do=spend, n=30 |

*An innkeeper built a hearth around it rather than wake it for the winter.*

<img src="../art/cards/din/ravenous_hearthsleep_giantling_lv_50.png" width="160" alt="Ravenous Hearthsleep Giantling • Lv. 50">

### DIN 186/211 · Wyrm of the Last Peal • Lv. 43

**Creature** · Native · Exalted · **90 HP**

| | |
|---|---|
| Ascends from | Chimescale Herald |
| Weakness | None |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common, Rare, Relic, Gilt |
| Picture | `art/cards/din/wyrm_of_the_last_peal_lv_43.png` |

**Ability: Courier of the Last Peal** (Once a turn)

> Once during your turn (before your attack), you may draw a card. If you do, choose a card from your hand and put it on top of your deck. This ability can't be used if Wyrm of the Last Peal is Asleep, Confused, or Paralyzed.

Effect: `draw_topdeck`

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Flight Beyond the Bell** | 3 Raw | 60 | Flip a coin. If tails, this attack does nothing. | `flip_fail` |

*When the valley bells fall silent, a single scale continues to ring.*

<img src="../art/cards/din/wyrm_of_the_last_peal_lv_43.png" width="160" alt="Wyrm of the Last Peal • Lv. 43">

### DIN 187/211 · Eggshell Cherub • Lv. 8

**Creature** · Native · Base · **30 HP**

| | |
|---|---|
| Weakness | None |
| Resistance | Void (−20 damage) |
| Withdraw cost | 1 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/eggshell_cherub_lv_8.png` |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Petitioner’s Plea** | 1 Raw | — | If the opposing Vanguard attacks Eggshell Cherub during your opponent's next turn, any damage done to Eggshell Cherub is reduced by 20 (before applying Weakness and Resistance). (Moving either creature to the Reserve ends this effect.) | `brace` n=20, from=defender |
| **Borrowed Lullaby** | 2 Raw | — | Flip a coin. If heads, choose 1 of the opposing Vanguard's attacks. Borrowed Lullaby copies that attack except for its Aether cost. (You must still do anything else in order to use that attack.) (No matter what element the opposing Vanguard is, Eggshell Cherub's element is still Native.) Eggshell Cherub performs that attack. | `mimic` choose=true, coin=true |

*It hatched from an egg left on the chapel step, and it borrows whatever song it hears.*

<img src="../art/cards/din/eggshell_cherub_lv_8.png" width="160" alt="Eggshell Cherub • Lv. 8">

### DIN 188/211 · Undertow Seraph Prime • Lv. 55

**Creature** · Native · Base · **100 HP**

| | |
|---|---|
| Weakness | Void (×2 damage) |
| Resistance | Stone (−20 damage) |
| Withdraw cost | 2 Raw Aether |
| Finishes | Common |
| Picture | `art/cards/din/undertow_seraph_prime_lv_55.png` |
| Other data | prize=2 |

**Attacks**

| Attack | Cost | Damage | Text | Effect |
|---|---|---|---|---|
| **Undertow Gale** | 3 Raw | 20 | Flip 2 coins. This attack does 20 damage plus 20 more damage for each heads. | `flip_times` n=2, each=20 |

*It sleeps beneath the deepest bell of the sea. When it wakes, the undertow rises to meet the sky.*

<img src="../art/cards/din/undertow_seraph_prime_lv_55.png" width="160" alt="Undertow Seraph Prime • Lv. 55">

## Darkness Invasion — Tactics

### DIN 189/211 · Unearth the Amber

**Tactic**

| | |
|---|---|
| Effect | `search` id=din-189, what=any, find_name=Sealed Amber Fossil, or_ashes=true, may=true, art=din/unearth_the_amber |
| Finishes | Common |
| Picture | `art/cards/din/unearth_the_amber.png` |

> You may search your deck for a Sealed Amber Fossil or choose 1 Sealed Amber Fossil in your Ashes. Show that card to your opponent and put it into your hand. Either way, shuffle your deck afterward.

<img src="../art/cards/din/unearth_the_amber.png" width="160" alt="Unearth the Amber">

### DIN 190/211 · Shard of the Pale Moon

**Tactic**

| | |
|---|---|
| Effect | `search` id=din-190, what=evolve, of_elem=native, may=true, art=din/shard_of_the_pale_moon |
| Finishes | Common |
| Picture | `art/cards/din/shard_of_the_pale_moon.png` |

> You may search your deck for a Native Ascension card, show it to your opponent, and put it into your hand. Shuffle your deck afterward.

<img src="../art/cards/din/shard_of_the_pale_moon.png" width="160" alt="Shard of the Pale Moon">

### DIN 191/211 · Ascension from the Ashes

**Tactic**

| | |
|---|---|
| Effect | `topdeck` id=din-191, what=evolve, art=din/ascension_from_the_ashes |
| Finishes | Common |
| Picture | `art/cards/din/ascension_from_the_ashes.png` |

> Put an Ascension card from your Ashes on top of your deck.

<img src="../art/cards/din/ascension_from_the_ashes.png" width="160" alt="Ascension from the Ashes">

### DIN 194/211 · The Lantern Master’s Way

**Tactic**

| | |
|---|---|
| Effect | `search` id=din-194, what=evolve, dark=true, art=din/the_lantern_masters_way |
| Finishes | Common |
| Picture | `art/cards/din/the_lantern_masters_way.png` |

> Search your deck for a Dark Ascension card. Show it to your opponent and put it into your hand. Shuffle your deck afterward.

<img src="../art/cards/din/the_lantern_masters_way.png" width="160" alt="The Lantern Master’s Way">

### DIN 195/211 · Silver Recall Ribbon

**Tactic**

| | |
|---|---|
| Effect | `scoop` id=din-195, to=hand_all, flip=true, art=din/silver_recall_ribbon |
| Finishes | Common |
| Picture | `art/cards/din/silver_recall_ribbon.png` |

> Flip a coin. If heads, return 1 of your creatures and all cards bound to it to your hand.

<img src="../art/cards/din/silver_recall_ribbon.png" width="160" alt="Silver Recall Ribbon">

### DIN 198/211 · Hush!

**Tactic**

| | |
|---|---|
| Effect | `afflict` id=din-198, s=asleep, flip=true, art=din/hush |
| Finishes | Common |
| Picture | `art/cards/din/hush.png` |

> Flip a coin. If heads, the opposing Vanguard is now Asleep.

<img src="../art/cards/din/hush.png" width="160" alt="Hush!">

### DIN 199/211 · The Sexton’s Spade

**Tactic**

| | |
|---|---|
| Effect | `digger` id=din-199, n=10, art=din/the_sextons_spade |
| Finishes | Common |
| Picture | `art/cards/din/the_sextons_spade.png` |

> Flip a coin. If tails, do 10 damage to your Vanguard. If heads, your opponent flips a coin. If tails, your opponent does 10 damage to their Vanguard. If heads, you flip a coin. Keep doing this until a player gets tails.

<img src="../art/cards/din/the_sextons_spade.png" width="160" alt="The Sexton’s Spade">

### DIN 201/211 · Mira’s Wayward Door

**Tactic**

| | |
|---|---|
| Effect | `draw` id=din-201, n=4, flip=true, art=din/miras_wayward_door |
| Finishes | Common |
| Picture | `art/cards/din/miras_wayward_door.png` |

> Flip a coin. If heads, draw 4 cards.

<img src="../art/cards/din/miras_wayward_door.png" width="160" alt="Mira’s Wayward Door">

### DIN 202/211 · Midnight Scavenging

**Tactic**

| | |
|---|---|
| Effect | `recycle` id=din-202, what=["unit", "energy"], n=3, art=din/midnight_scavenging |
| Finishes | Common |
| Picture | `art/cards/din/midnight_scavenging.png` |

> Choose up to 3 Base creature cards, Ascension cards, and/or basic Crystals from your Ashes. Show them to your opponent and shuffle them into your deck.

<img src="../art/cards/din/midnight_scavenging.png" width="160" alt="Midnight Scavenging">

### DIN 206/211 · Mira’s Ledger

**Tactic**

| | |
|---|---|
| Effect | `draw` id=din-206, n=1, art=din/miras_ledger |
| Finishes | Common |
| Picture | `art/cards/din/miras_ledger.png` |

> This card is needed to exchange either a Spiral Reliquary Snail, Shroud Usher, Glyphwright Champion, Basalt Porter, or Hollow Cantor for its corresponding Ascension card.

<img src="../art/cards/din/miras_ledger.png" width="160" alt="Mira’s Ledger">

## Darkness Invasion — Divine Tactics

### DIN 192/211 · Grand Lantern of Calling

**Divine Tactic**

| | |
|---|---|
| Effect | `search` id=din-192, what=unit, look=7, may=true, art=din/grand_lantern_of_calling |
| Finishes | Common, Rare, Sigil |
| Picture | `art/cards/din/grand_lantern_of_calling.png` |

> Look at 7 cards from the top of your deck. You may choose a Base creature or Ascension card from those cards, show it to your opponent, then put it into your hand. Shuffle the rest into your deck.

<img src="../art/cards/din/grand_lantern_of_calling.png" width="160" alt="Grand Lantern of Calling">

### DIN 193/211 · Grand Rekindling Rite

**Divine Tactic**

| | |
|---|---|
| Extra cost | discard 2 other cards from your hand |
| Effect | `revive` id=din-193, art=din/grand_rekindling_rite |
| Finishes | Common, Rare, Sigil |
| Picture | `art/cards/din/grand_rekindling_rite.png` |

> Discard 2 crystals from your hand in order to put 1 Base creature from your Ashes into your Reserve. (You can't play Grand Rekindling Rite if your Reserve is full.)

<img src="../art/cards/din/grand_rekindling_rite.png" width="160" alt="Grand Rekindling Rite">

### DIN 196/211 · Gauntlet at the Gate!

**Divine Tactic**

| | |
|---|---|
| Effect | `challenge` id=din-196, draw=2, art=din/gauntlet_at_the_gate |
| Finishes | Common, Rare, Sigil |
| Picture | `art/cards/din/gauntlet_at_the_gate.png` |

> Ask your opponent if they accept your challenge. If your opponent declines (or if both Reserves are full), draw 2 cards. If your opponent accepts, each of you searches your decks for any number of Base creature cards and puts them face down onto your Reserves. (A player can't do this if their Reserve is full.) When you both have finished, shuffle your decks and turn those cards face up.

<img src="../art/cards/din/gauntlet_at_the_gate.png" width="160" alt="Gauntlet at the Gate!">

### DIN 197/211 · False Archivist’s Revenge

**Divine Tactic**

| | |
|---|---|
| Extra cost | discard 1 other card from your hand |
| Effect | `foe_reshuffle` id=din-197, n=4, art=din/false_archivists_revenge |
| Finishes | Common, Rare, Sigil |
| Picture | `art/cards/din/false_archivists_revenge.png` |

> Discard a card from your hand in order to play this card. Your opponent shuffles their hand into their deck, then draws 4 cards.

<img src="../art/cards/din/false_archivists_revenge.png" width="160" alt="False Archivist’s Revenge">

### DIN 200/211 · Smother the Lanterns

**Divine Tactic**

| | |
|---|---|
| Effect | `silence_all` id=din-200, art=din/smother_the_lanterns |
| Finishes | Common, Rare, Sigil |
| Picture | `art/cards/din/smother_the_lanterns.png` |

> All Abilities stop working until the end of your opponent's next turn.

<img src="../art/cards/din/smother_the_lanterns.png" width="160" alt="Smother the Lanterns">

### DIN 203/211 · Black Lantern Ambush

**Divine Tactic**

| | |
|---|---|
| Effect | `foe_hand_pick` id=din-203, what=tactic, art=din/black_lantern_ambush |
| Finishes | Common, Rare, Sigil |
| Picture | `art/cards/din/black_lantern_ambush.png` |

> Look at your opponent's hand. If they have any Tactics, choose 1 of them. Your opponent shuffles that card into their deck.

<img src="../art/cards/din/black_lantern_ambush.png" width="160" alt="Black Lantern Ambush">

### DIN 204/211 · The Black Lantern Snare

**Divine Tactic**

| | |
|---|---|
| Effect | `foe_hand_shuffle` id=din-204, n=3, flip=true, art=din/the_black_lantern_snare |
| Finishes | Common, Rare, Sigil |
| Picture | `art/cards/din/the_black_lantern_snare.png` |

> Flip a coin. If heads, choose up to 3 cards at random from your opponent's hand (don't look at them). Your opponent shuffles those cards into their deck.

<img src="../art/cards/din/the_black_lantern_snare.png" width="160" alt="The Black Lantern Snare">

### DIN 205/211 · Misprint in the Index

**Divine Tactic**

| | |
|---|---|
| Effect | `mutual_draw` id=din-205, n=5, end_turn=true, art=din/misprint_in_the_index |
| Finishes | Common, Rare, Sigil |
| Picture | `art/cards/din/misprint_in_the_index.png` |

> You may draw up to 5 cards, then your opponent may draw up to 5 cards. Your turn is over now (you don't get to attack).

<img src="../art/cards/din/misprint_in_the_index.png" width="160" alt="Misprint in the Index">

### DIN 207/211 · The Black Lanterns Arrive!

**Divine Tactic**

| | |
|---|---|
| Effect | `open_sigils` id=din-207, art=din/the_black_lanterns_arrive |
| Finishes | Common, Rare, Sigil |
| Picture | `art/cards/din/the_black_lanterns_arrive.png` |

> Each player plays with their Sigils face up for the rest of the game.

<img src="../art/cards/din/the_black_lanterns_arrive.png" width="160" alt="The Black Lanterns Arrive!">

## Darkness Invasion — Energy

### DIN 208/211 · Dewglass Geode

**Energy** · Native Crystal

| | |
|---|---|
| Provides | 1 Raw |
| Finishes | Common, Uncommon, Rare |
| Picture | `art/cards/din/dewglass_geode.png` |
| Other data | bind_fx=heal, n=10 |

> If you play this card from your hand, remove 1 damage counter from the creature you bind it to, if it has any. Dewglass Geode provides 1 Raw Aether. (Doesn't count as a basic Crystal.)

<img src="../art/cards/din/dewglass_geode.png" width="160" alt="Dewglass Geode">

### DIN 209/211 · Panacea Geode

**Energy** · Native Crystal

| | |
|---|---|
| Provides | 1 Raw |
| Finishes | Common, Uncommon, Rare |
| Picture | `art/cards/din/panacea_geode.png` |
| Other data | bind_fx=cure |

> If you play this card from your hand, the creature you bind it to is no longer Asleep, Confused, Paralyzed, or Poisoned. Panacea Geode provides 1 Raw Aether. (Doesn't count as a basic Crystal.)

<img src="../art/cards/din/panacea_geode.png" width="160" alt="Panacea Geode">

### DIN 210/211 · Sevenfold Geode

**Energy** · Native Crystal

| | |
|---|---|
| Provides | 1 wild |
| Finishes | Common, Uncommon, Rare |
| Picture | `art/cards/din/sevenfold_geode.png` |
| Other data | bind_fx=hurt, n=10 |

> Bind Sevenfold Geode to 1 of your creatures. While in play, Sevenfold Geode counts as every element of basic Crystal but only provides 1 Aether at a time. (Doesn't count as a basic Crystal when not in play.) When you bind this card from your hand to 1 of your creatures, it does 10 damage to that creature. (Don't apply Weakness and Resistance.)

<img src="../art/cards/din/sevenfold_geode.png" width="160" alt="Sevenfold Geode">

### DIN 211/211 · Returning Geode

**Energy** · Native Crystal

| | |
|---|---|
| Provides | 1 Raw |
| Finishes | Common, Uncommon, Rare |
| Picture | `art/cards/din/returning_geode.png` |
| Other data | returns=hand |

> Returning Geode provides 1 Raw Aether. (Doesn't count as a basic Crystal.) If this card is put into your Ashes from play, return it to your hand.

<img src="../art/cards/din/returning_geode.png" width="160" alt="Returning Geode">
