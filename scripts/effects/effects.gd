class_name Effects
## Finds the script for an effect by the folder it is in and its name, and keeps one
## instance of each.

static var _cache := {}


static func of(cat: String, name: String) -> Effect:
	var key := cat + "/" + name
	if not _cache.has(key):
		var path := "res://scripts/effects/%s.gd" % key
		if ResourceLoader.exists(path):
			_cache[key] = (load(path) as GDScript).new()
		else:
			push_error("No effect script %s" % path)
			_cache[key] = Effect.new()
	return _cache[key]


## Every effect each card in the catalogue names, as "folder/name".
static func used() -> Dictionary:
	var out := {}
	for d: Dictionary in DB.CARDS:
		match d.type:
			"unit":
				for atk: Dictionary in d.attacks:
					for op: Dictionary in atk.get("fx", []):
						out["attack/" + op.op] = d.name
						# The steps on either side of an `either` coin.
						for side: String in ["heads", "tails"]:
							if op.get(side) is Array:
								for sub: Dictionary in op[side]:
									out["attack/" + sub.op] = d.name
				if d.has("ability"):
					out[("passive/" if d.ability.kind == "passive" else "ability/") + d.ability.op] = d.name
			"tactic":
				out["tactic/" + d.fx] = d.name
			"energy":
				# What a Crystal does when it is bound from the hand (GameMoves.play_card).
				if d.has("bind_fx"):
					out["tactic/" + d.bind_fx] = d.name
			"gear":
				out["passive/" + d.op] = d.name
			"field":
				out["field/" + d.op] = d.name
	return out


## Report cards that name an effect with no script. Returns how many are missing.
static func check() -> int:
	var bad := 0
	var all := used()
	for key: String in all:
		if not ResourceLoader.exists("res://scripts/effects/%s.gd" % key):
			push_error("Card %s uses effect %s, which has no script" % [all[key], key])
			bad += 1
	return bad
