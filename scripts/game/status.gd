class_name GameStatus
extends RefCounted
## Damage, healing, Special Conditions and the marks effects leave on creatures.

var g: Game

const COL_HURT := Color(1.0, 0.2, 0.15)
## What a creature's short-lived marks are called on the table: shown as
## tr(MARK_NAME[m]).
const MARK_NAME := {
	"brace":
		"Braced", #i18n
	"harden":
		"Hardened", #i18n
	"veil":
		"Untouchable", #i18n
	"weaken":
		"Weakened", #i18n
	"blind":
		"Blinded", #i18n
	"disarm":
		"Cannot attack", #i18n
	"seal":
		"Attack locked", #i18n
	"root":
		"Cannot withdraw", #i18n
	"bond":
		"Bond", #i18n
	"charge":
		"Empowered", #i18n
	"spent":
		"Recovering", #i18n
	"halve":
		"Half damage", #i18n
	"attune":
		"Attuned", #i18n
	"focus":
		"Focused", #i18n
	"spur":
		"Bonus damage", #i18n
	"dodge":
		"Elusive", #i18n
	"plea":
		"Pleading", #i18n
	"pleaded":
		"Pleaded with", #i18n
	"hush":
		"Ability sealed", #i18n
	"exposed":
		"Exposed", #i18n
	"reflect":
		"Mirrored", #i18n
}
## The look each mark has on the card (Card.AURAS, shaders/aura.gdshader). Marks that do
## much the same share one.
const MARK_LOOK := {
	"brace": "armour", "harden": "armour", "halve": "armour", "veil": "veil",
	"charge": "power", "focus": "power", "weaken": "weaken", "blind": "blind",
	"disarm": "disarm", "seal": "seal", "spent": "spent", "root": "root",
	"bond": "bond", "attune": "attune", "spur": "power",
	"dodge": "veil", "plea": "armour", "pleaded": "weaken",
	"hush": "seal", "exposed": "weaken", "reflect": "bond",
}
## Counters a creature keeps for as long as it stays in play (meta "counters" on the
## card, {name: count}; the `larder` attack step): shown as "tr(COUNTER_NAME[k]) ×n".
const COUNTER_NAME := {
	"larder":
		"Larder", #i18n
}


func _init(game: Game) -> void:
	g = game


## The Special Conditions on a creature, e.g. ["poison", "asleep"].
func status_list(c: Card) -> Array:
	var out: Array = []
	if c.poison:
		out.append("poison")
	if c.burn:
		out.append("burn")
	if c.cond != "":
		out.append(c.cond)
	return out


func status_text(c: Card) -> String:
	var parts: Array = []
	if c.shield:
		parts.append(tr("Shielded"))
	for m: String in c.marks:
		parts.append(tr(MARK_NAME.get(m, m)))
	var counts: Dictionary = c.get_meta("counters", {})
	for k: String in counts:
		if int(counts[k]) > 0:
			parts.append("%s ×%d" % [tr(COUNTER_NAME.get(k, k)), int(counts[k])])
	for m: String in _charm_marks(c):
		if not c.marks.has(m):
			parts.append(tr(MARK_NAME[m]))
	for s: String in status_list(c):
		parts.append(tr(DB.STATUS_NAME[s]))
	return "  ·  ".join(parts)


## What each Special Condition on creature `c` does and how it ends, for the frame beside
## the card preview: [{"id": "poison", "name": "Poisoned", "text": ..., "cure": ...}], in
## status_list's order. Empty when it has none. Going to the Bench (GameCombat.swap_active),
## Ascending and the cards that cure end every one of them.
func explain(c: Card) -> Array:
	var out: Array = []
	for s: String in status_list(c):
		var text := ""
		var cure := ""
		match s:
			"poison":
				text = tr("Takes %d damage between turns.") % c.poison_n
				cure = tr("Moving to the Reserve, Ascending or a curing card ends it.")
			"burn":
				text = tr("Takes 20 damage between turns, then flips a coin.")
				cure = tr("Heads on that flip heals it. Moving to the Reserve, Ascending or a curing card also ends it.")
			"asleep":
				text = tr("Cannot attack or Withdraw. Flips a coin between turns.")
				cure = tr("Heads on that flip wakes it. Moving to the Reserve, Ascending or a curing card also ends it.")
			"paralyzed":
				text = tr("Cannot attack or Withdraw.")
				cure = tr("Wears off at the end of its owner's next turn. Moving to the Reserve, Ascending or a curing card also ends it.")
			"confused":
				text = tr("Flips a coin before each attack: on Tails the attack fails and it takes 30 damage.")
				cure = tr("Moving to the Reserve, Ascending or a curing card ends it.")
		out.append({"id": s, "name": tr(DB.STATUS_NAME[s]), "text": text, "cure": cure})
	return out


## Redraw what a creature is under, as effects on the card (nothing is written out; the
## card preview names them): its Special Conditions, its shield and its marks.
func update_status(c: Card) -> void:
	var list := status_list(c)
	var looks: Array = ["shield"] if c.shield else []
	for m: String in c.marks:
		looks.append(MARK_LOOK.get(m, m))
	for m: String in _charm_marks(c):
		if not looks.has(MARK_LOOK[m]):
			looks.append(MARK_LOOK[m])
	if not g.show_status.is_empty() and c.zone == "active":
		list = g.show_status
		looks = g.show_status
	c.set_ailments(list)
	c.set_auras(looks)


func deal(c: Card, n: int, big := false) -> void:
	if n <= 0:
		return
	c.hp -= n
	g.journal.log_hurt(c)
	c.refresh_stats()
	c.flash(COL_HURT, 0.45)
	c.hit_shake(0.13 if big else 0.09)
	g.fx.number(c.position + Vector3(0, 0.7, 0), "-%d" % n, Color(1.0, 0.35, 0.3), big)


## Give the Active creature `c` a Special Condition. Asleep, Paralyzed and Confused
## replace one another; Poisoned and Burned stack with everything.
## `n` is the damage Poison does between turns.
func afflict(c: Card, s: String, n := 10) -> void:
	if c == null or c.hp <= 0 or c.zone != "active":
		return
	if c.marks.has("veil") or c.data.get("token", false) or not g.rules.ask("can_afflict", {"c": c, "s": s, "ok": true}).ok:
		Sfx.play("immune")
		g.fx.number(c.position + Vector3(0, 0.6, 0), tr("Immune"), Color(0.8, 0.9, 1.0))
		return
	match s:
		"poison":
			c.poison = true
			c.poison_n = maxi(n, 10)
		"burn":
			c.burn = true
		_:
			c.cond = s
	g.journal.note(tr("%s is now %s") % [c.data.name, tr(DB.STATUS_NAME[s])], c)
	var col: Color = DB.STATUS_COL[s]
	c.flash(col, 0.6)
	Sfx.play("status_" + s)
	g.fx.number(c.position + Vector3(0, 0.45, 0), tr(DB.STATUS_NAME[s]), col)
	g.fx.burst(c.position + Vector3(0, 0.15, 0), col, 20, 3.0, true, 0.6, 0.16)
	g.fx.shockwave(c.position, col, 1.2, 0.45)
	update_status(c)


## Remove every Special Condition.
func cure(c: Card) -> void:
	c.poison = false
	c.poison_n = 10
	c.burn = false
	c.cond = ""
	update_status(c)


## Heal up to `n` damage. Returns how much was healed.
func heal(c: Card, n: int) -> int:
	if c == null or c.hp <= 0:
		return 0
	var before := c.hp
	c.hp = mini(c.hp + n, c.max_hp)
	c.refresh_stats()
	var got := c.hp - before
	if got > 0:
		Sfx.play("heal")
		var col := Color(0.5, 1.0, 0.6)
		c.flash(col, 0.5)
		g.fx.number(c.position + Vector3(0, 0.6, 0), "+%d" % got, col)
	return got


## Whether a passive ability protects player `p`'s Bench from damage.
## `by` says what the damage comes from ("attack", "tactic" or "" if not said) and `c`
## which Benched creature it would hit, if known.
func guarded(p: int, by := "", c: Card = null) -> bool:
	return g.rules.ask("guards_bench", {"p": p, "ok": false, "by": by, "c": c}).ok


## Damage to a Benched creature: no Weakness or Resistance applies. `by` is what does
## it: an attack unless said otherwise.
func bench_hit(u: Card, n: int, by := "attack") -> void:
	if guarded(u.owner_id, by, u):
		Sfx.play("guarded")
		g.fx.number(u.position + Vector3(0, 0.6, 0), tr("Guarded"), Color(0.8, 0.9, 1.0))
		return
	g.fx.impact(u.position, Color(1.0, 0.6, 0.4), 0.7)
	deal(u, n)


## Put a short-lived mark on a creature. It lasts until the end of player `ends`'s turn
## (by default the opponent of whoever's turn it is, i.e. through their next turn);
## with `skip` it first survives that many of those turn ends. Marks go when the
## creature leaves the Active spot. What each one does:
##   brace n     attacks do n less damage to it          harden n  damage of n or less is prevented
##   veil        no damage or effects of attacks reach it
##   weaken n    its attacks do n less damage            charge n  its attacks do n more
##   blind       it must flip a coin to attack           disarm    it cannot attack
##   seal i      it cannot use attack number i           spent i   the same, put on itself
##   root        it cannot retreat                       bond      if an attack knocks it out, the attacker goes too
##   halve       attacks do half damage to it            attune    its Energy all counts as one element
##   focus n     one named attack of its does n times its base damage
##   spur n      its attacks do n more, added after Weakness and Resistance
func mark(c: Card, mname: String, n := 1, ends := -1, skip := 0) -> void:
	if c == null or c.hp <= 0:
		return
	c.marks[mname] = {"n": n, "ends": (1 - g.turn_p) if ends < 0 else ends, "skip": skip}
	Sfx.play("mark_" + mname)
	update_status(c)


## The number a mark carries, or 0 if the creature does not have it.
func marked(c: Card, mname: String) -> int:
	if c == null or not c.marks.has(mname):
		return 0
	return int(c.marks[mname].n)


## What the short-lived Tactic cards bound to a creature add up to, for `gear` "dmg"
## (more damage done by its attacks) or "armor" (less damage taken). They stack.
func charm(c: Card, gear: String) -> int:
	var n := 0
	if c != null:
		for t: Card in c.charms:
			if t.data.get("gear", "armor") == gear:
				n += int(t.data.n)
	return n


## The marks the bound Tactic cards of a creature count as, for its looks and its text.
func _charm_marks(c: Card) -> Array:
	var out: Array = []
	for t: Card in c.charms:
		var m := "spur" if t.data.get("gear", "armor") == "dmg" else "brace"
		if not out.has(m):
			out.append(m)
	return out


func expire_marks(p: int) -> void:
	# Abilities switched off until the end of this player's turn (tactic/silence_all)
	# work again, and a turn a Tactic ended early (tactic/mutual_draw) is over.
	g.P[p].erase("smother")
	g.P[p].erase("turn_over")
	for u: Card in g.rules.creatures(p):
		u.last_hit = 0
		u.last_fx = []
	for q: int in g.seats():
		var dropped := false
		for u: Card in g.rules.creatures(q):
			# Bound Tactic cards whose time is up are discarded.
			var done: Array = u.charms.filter(func(t: Card) -> bool: return int(t.get_meta("ends", -1)) == p)
			for t: Card in done:
				Sfx.play("charm_expire")
				u.charms.erase(t)
				g.journal.note(tr("%s is discarded from %s") % [t.data.name, u.data.name], u, t)
				g.moves.to_grave(t)
			if not done.is_empty():
				dropped = true
				update_status(u)
			var gone := false
			for m: String in u.marks.keys():
				var k: Dictionary = u.marks[m]
				if int(k.ends) != p:
					continue
				if int(k.skip) > 0:
					k.skip = int(k.skip) - 1
				else:
					u.marks.erase(m)
					gone = true
			if gone:
				Sfx.play("marks_fade")
				update_status(u)
				g.table.reface(u)
		if dropped:
			g.table.layout_field(q, 0.3)


func weak_of(c: Card) -> String:
	# The `shelter` step: the player's hurt creatures of one element have no Weakness.
	if c.hp < c.max_hp and String(g.P[c.owner_id].get("shelter", "")) == c.data.elem:
		return ""
	var w: String = c.weak_as if c.weak_as != "" else DB.weak_of(c.data)
	# Passives may take it away (or change it).
	return String(g.rules.ask("weakness", {"c": c, "elem": w}).elem)


func resist_of(c: Card) -> String:
	var r: String = c.resist_as if c.resist_as != "" else DB.resist_of(c.data)
	return String(g.rules.ask("resistance", {"c": c, "elem": r}).elem)


## Whether another creature's ability is switching this creature's ability off.
func silenced(c: Card) -> bool:
	# A creature marked "hush" (the `hush` step) has its own ability switched off.
	if c.marks.has("hush"):
		return true
	# Every ability is off for a while (tactic/silence_all).
	if g.P[0].get("smother", false) or g.P[1].get("smother", false):
		return true
	for p in 2:
		for u: Card in g.rules.creatures(p):
			if u != c and u.cond == "" and not u.marks.has("hush") and u.data.get("ability", {}).get("op", "") == "silence":
				return true
	return false
