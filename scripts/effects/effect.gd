class_name Effect
extends RefCounted
## Base class of every card effect. One effect is one script in a subfolder here, named
## after the word cards use for it in db.gd:
##
##   attack/<op>.gd    a step of an attack          {"op": "recoil", "n": 20}
##   tactic/<fx>.gd    what a tactic card does      "fx": "draw"
##   ability/<op>.gd   an active or enter ability   "ability": {"kind": "active", "op": "heal"}
##   passive/<op>.gd   a passive ability or a Gear  "op": "armor"
##   field/<op>.gd     a Field card                 "op": "boost"
##
## A script overrides only the hooks it needs; everything about the effect (rules,
## animation, targeting, AI) lives in that one file. `g` is the running Game; the shared
## work is in its parts (g.rules, g.moves, g.status, g.combat, g.choices, ..., see the
## top of game.gd). To add an effect, add a script; nothing else has to change. Effects.check() reports any card
## that names an effect with no script.


# ── attack steps ─────────────────────────────────────────────────────────────
# `x` describes the attack: p (attacking player), a (attacker), d (defender), atk (the
# attack's data), base (damage before Weakness and the like), hit, and dmg (damage
# actually done, set once the blow has landed). `op` is the step's own data.
# Also in x: pierce (set it to ignore Weakness, Resistance and anything protecting the
# Defender) and ops (the steps being run; a step may append more).

## Whether the attack this step belongs to can be used at all by player `p`'s Active
## `a` (the menu greys it out otherwise).
func usable(_g: Game, _p: int, _a: Card, _op: Dictionary) -> bool:
	return true


## Before the blow: change x.base, or clear x.hit to make the attack fail.
func power(_g: Game, _x: Dictionary, _op: Dictionary) -> void:
	pass


## After the blow has landed.
func after(_g: Game, _x: Dictionary, _op: Dictionary) -> void:
	pass


## For the window an attack is chosen from: what this step makes of x.base before the
## blow. It must not wait and must change nothing but `x`. x.best says which way its
## coins fall: true is the best for the attacker, false the worst. Set x.coin if it
## flips coins before the blow, x.open if there is no most it can do, x.vary if chance
## other than a coin decides, and clear x.hit where the attack fails.
func preview(_g: Game, _x: Dictionary, _op: Dictionary) -> void:
	pass


## Whether this step flips a coin after the blow: one marked "flip" does, and so does a
## step that flips its own.
func flips_after(op: Dictionary) -> bool:
	return op.has("flip")


## AI: adjust the expected damage in x.base, or its chance to happen in x.mult.
func ai_power(_g: Game, _x: Dictionary, _op: Dictionary) -> void:
	pass


## AI: how much this step adds to an attack's appeal. x.est is the expected damage.
func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 0.0


# ── tactics ──────────────────────────────────────────────────────────────────
# `c` is the tactic card, `p` the player playing it.

## Which creatures the card is dropped on, or "" if it is not aimed. One of the kinds
## GameRules.aim_targets() knows: foe, hurt, sick, bench, foe_bench, own, foe_energy,
## evolved, foe_evolved, any_evolved.
func aim() -> String:
	return ""


## The aim for tactic card `c` in particular, for an effect whose cards differ in it.
func aim_for(_c: Card) -> String:
	return aim()


## Whether the aim is an attack on the opponent (the targeting arrow turns red).
func hostile() -> bool:
	return false


## Playable when the card is not aimed, or when something can be aimed at. The aim is
## the card's own (GameRules.tactic_aim), so an effect whose cards differ in it (Ruby
## Spur goes on the Active unaimed, Aegis Brooch is dropped on a creature) is judged
## by the card in hand.
func can_play(g: Game, p: int, c: Card) -> bool:
	return g.rules.tactic_aim(c) == "" or not g.rules.targets_for(p, c).is_empty()


## Do it. `target` is the creature chosen, or null for a tactic that is not aimed.
func run(_g: Game, _p: int, _c: Card, _target: Card) -> void:
	pass


## AI: whether playing the card now is worthwhile.
func ai_wants(_g: Game, _p: int, _c: Card) -> bool:
	return true


## AI: which of the legal targets to choose.
func ai_target(_g: Game, _p: int, _c: Card, opts: Array) -> Card:
	return opts[0]


## A Crystal can name a tactic effect as its "bind_fx": run() then happens to the
## creature it is bound to from the hand (c is the Crystal, target that creature).
## AI: how much that adds to binding Energy card `e` to creature `u`.
func ai_bind(_g: Game, _e: Card, _u: Card) -> float:
	return 0.0


# ── abilities ────────────────────────────────────────────────────────────────
# `c` is the creature, `ab` its ability data. Active abilities are used from the
# creature's menu once per turn; enter abilities run when the card is played.

func can_use(_g: Game, _c: Card, _ab: Dictionary) -> bool:
	return true


## AI: whether using the ability now is worthwhile.
func ai_use(_g: Game, _c: Card, _ab: Dictionary) -> bool:
	return true


## Whether the ability is pointed at a creature from targets().
func needs_target() -> bool:
	return false


func targets(_g: Game, _c: Card, _ab: Dictionary) -> Array:
	return []


## Whether a person using the ability makes all its choices inside use(), so no target
## is picked first (use() then gets null). The AI still picks one through targets().
func picks_itself(_g: Game, _c: Card, _ab: Dictionary) -> bool:
	return false


## AI (and the human when there is only one option): which target to take.
func ai_pick(_g: Game, _c: Card, _ab: Dictionary, opts: Array) -> Card:
	return opts[0]


func use(_g: Game, _c: Card, _ab: Dictionary, _target: Card) -> void:
	pass


# ── passives, Gear and Fields ────────────────────────────────────────────────
# These listen to events. Every passive in play hears every event and decides for
# itself whether it applies. `src` says where it comes from: host (the creature that
# has the ability or wears the Gear; null for a Field) and def (its data, with `n`).
# Questions change values in `x` and must not wait; the last two may animate.

## x: a (attacker), n (bonus damage so far).
func attack_bonus(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: a, d (defender), n (damage after Weakness and Resistance).
func damage_taken(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: p, a (that player's Active), n (retreat cost so far).
func retreat_cost(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: c (creature about to get status s), ok. Clear ok to prevent it.
func can_afflict(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: p, ok. Set ok if player p's Bench is protected from effects of attacks and tactics.
## Also in x: by ("attack", "tactic" or "" if not said) and c (the Benched creature it
## would hit, or null).
func guards_bench(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: p, e (an Energy card in p's hand), t (the creature it would go on), ok. Set ok if
## attaching it does not use up the turn's Energy attachment.
func free_energy(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: ok. Clear ok to stop Evolution cards being played.
func can_evolve(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: c (a creature), pool (the Energy symbols attached to it). Change pool in place.
func energy_pool(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## An attack is about to land. x is the attack; clear x.hit to make it miss. May wait
## (for a coin flip, say).
func before_hit(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## A Gear was put on `host`. `fresh` is false when it is carried over by evolving.
func equipped(_g: Game, _host: Card, _n: int, _fresh: bool) -> void:
	pass


## An attack has just damaged the Defender. x is the attack, as for attack steps.
func after_hit(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: p, ok. Set ok if player p must play with their hand face up.
func shows_hand(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## Player x.p's turn has ended.
func turn_end(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## An active ability that keeps working after it is used (for the rest of a turn, say)
## returns true: while its creature is in play and its ability works, it is also one of
## the passives in play and hears the events below and above, `src.def` being its data.
func listens() -> bool:
	return false


## Player x.p's Active x.c has just withdrawn; x.b took its place. x.cond is the
## condition (Asleep, Confused, Paralyzed or "") x.c had before it went to the Reserve.
## May wait. Its damage is knocked out afterwards.
func withdrew(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: p, a (that player's Active), ok. Clear ok to stop it withdrawing.
func can_retreat(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: p, c (a Tactic card in p's hand), ok. Clear ok to stop it being played.
func can_play_tactic(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: c (a creature), elem (its Weakness, "" for none). Change elem.
func weakness(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: c (a creature), elem (its Resistance, "" for none). Change elem.
func resistance(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: c (a Poisoned Active), n (the damage Poison does to it between turns).
func poison_dmg(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: a (a Confused attacker that failed its coin), n (the damage it does to itself).
func confused_hit(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass


## x: c (a creature), list (its attacks). To lend it attacks, set x.list to a new array
## with them added (never change the one given: it is the card's data): copies of attack
## data, each with "payer" (the creature whose Energy pays for it).
func lend_attacks(_g: Game, _src: Dictionary, _x: Dictionary) -> void:
	pass
