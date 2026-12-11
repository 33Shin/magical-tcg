class_name GameOnline
extends RefCounted
## Online play. Two games linked through `net` play the same match. Each plays its own
## player as player 0 and the other as player 1, and both run the whole game from one
## seed, so they only have to tell each other what their player decides: the cards
## played, the attacks, and every choice an effect asks for, in the order they are
## made.

var g: Game

signal _lobby_done(ok: bool)


func _init(game: Game) -> void:
	g = game


## Open the link for an online game and agree on the match with the other player.
## `mode` is "host" or "join", `addr` the host's address (the host may give ":port")
## and `deck_id` the deck this player brings. False if the player backed out.
func open(mode: String, addr: String, deck_id: String) -> bool:
	var d := Decks.find(deck_id)
	if d.is_empty() or not Decks.legal(d):
		var legal: Array = Decks.all().filter(func(x: Dictionary) -> bool: return Decks.legal(x))
		d = legal.pick_random()
	# The deck goes over with the card back this player chose and its foil copies, for the
	# other game to show.
	# So do the avatar and the name they are known by.
	var deck := {"name": d.name, "cards": d.cards, "foils": d.get("foils", {}), "back": Hud.card_back(),
		"avatar": Avatars.chosen(), "player": Game.player_name(Settings.get_v("player/name"))}
	var at := Net.parse(addr)
	var host_addr: String = at[0] if at[0] != "" else "127.0.0.1"
	var port: int = at[1]
	var lobby := NetLobby.new()
	g.add_child(lobby)
	var say := func(title: String, text: String, button: String) -> void:
		lobby.say(title, text, button)
		if g.bot:
			print("NET LOBBY: %s %s" % [title, text.replace("\n", " ")])
			if button == tr("Back"):
				g.get_tree().quit()
	var err := g.net.host(port) if mode == "host" else g.net.join(host_addr, port)
	if err != OK:
		if mode == "host":
			say.call(tr("Cannot host"), tr("Port %d could not be opened. Another game may already be hosting on it.") % port, tr("Back"))
		else:
			say.call(tr("Cannot join"), tr("%s is not an address this game can connect to.") % host_addr, tr("Back"))
	elif mode == "host":
		var where: Array = Net.local_addresses().map(func(a: String) -> String: return a if port == Net.PORT else "%s:%d" % [a, port])
		var text := tr("Waiting for your opponent to join.") + "\n\n"
		if where.is_empty():
			text += tr("This computer has no network address yet.")
		else:
			text += tr("On the same network they join at\n%s") % ("   " + tr("or") + "   ").join(where)
		text += "\n\n" + tr("Over the internet they need your public address, and your router must forward UDP port %d to this computer.") % port
		say.call(tr("Hosting  ·  %s") % d.name, text, tr("Cancel"))
	else:
		say.call(tr("Joining  ·  %s") % d.name, tr("Connecting to %s ...") % (host_addr if port == Net.PORT else "%s:%d" % [host_addr, port]), tr("Cancel"))
	var fail := func(why: String) -> void:
		if not g.online:
			say.call(tr("No game"), why, tr("Back"))
	g.net.lost.connect(fail)
	lobby.cancelled.connect(func() -> void: _lobby_done.emit(false))
	if err == OK:
		shake(mode, deck, say)
	var ok: bool = await _lobby_done
	g.net.lost.disconnect(fail)
	lobby.queue_free()
	if not ok:
		g.net.close()
	return ok


## Whether `d`, a deck as it came over the link, can be played here.
func deck_ok(d: Variant) -> bool:
	if not d is Dictionary or not d.get("name") is String or not d.get("cards") is Dictionary:
		return false
	for k: Variant in d.cards:
		if not k is String or not d.cards[k] is int:
			return false
	return Decks.legal(d)


## The two games agree on the match: the joiner shows its cards' fingerprint and its
## deck, and the host answers with the seed, its own deck and the battleground.
func shake(mode: String, deck: Dictionary, say: Callable) -> void:
	var gen := g.net.gen
	var id := Net.cards_id()
	if mode == "host":
		var m: Array = await g.net.take()
		var why := ""
		if m.size() != 4 or m[0] != "hello":
			why = "The other game did not introduce itself properly." #i18n
		elif not m[1] is int or m[1] != Net.PROTO or not m[2] is String or m[2] != id:
			why = "The two games are not the same version, or do not have the same cards." #i18n
		elif not deck_ok(m[3]):
			why = "The opponent's deck cannot be played in this game." #i18n
		if why != "":
			# Sent in English: each game shows it in its own language.
			g.net.send(["no", why])
			say.call(tr("No game"), tr(why), tr("Back"))
			return
		var sd := randi()
		g.net.send(["start", sd, deck, g.ground_id])
		# The loading screen covers the lobby while the match is set up.
		Sfx.play("match_found")
		await g.cover()
		begin(0, sd, [deck, m[3]])
	else:
		await g.net.linked
		if gen != g.net.gen:
			return
		say.call(tr("Joining  ·  %s") % deck.name, tr("Connected. Waiting for the host to start the game ..."), tr("Cancel"))
		g.net.send(["hello", Net.PROTO, id, deck])
		var m: Array = await g.net.take()
		if m.size() == 4 and m[0] == "start" and m[1] is int and m[3] is String and deck_ok(m[2]):
			# The loading screen covers the lobby while the host's battleground is loaded.
			Sfx.play("match_found")
			await g.cover()
			g.table.set_ground(m[3])
			begin(1, m[1], [m[2], deck])
		else:
			say.call(tr("No game"), tr(String(m[1])) if m.size() == 2 and m[0] == "no" and m[1] is String else tr("The host did not start the game properly."), tr("Back"))
			return
	_lobby_done.emit(true)


## Start an online match in seat `s` from seed `sd`. `decks` are the two decks, the
## host's first. Everything here is rolled alike in both games.
func begin(s: int, sd: int, decks: Array) -> void:
	g.online = true
	g.seat = s
	g.auto = false
	g.rng.seed = sd
	g.net_decks = []
	for d: Dictionary in decks:
		# Foils only change how cards look: what does not make sense here is left plain.
		var own := Decks.read({"id": "net", "name": d.name, "cards": d.cards, "foils": d.get("foils")})
		g.net_decks.append({"name": String(d.name), "cards": Decks.build(own, g.rng)})
	# The opponent's cards wear the back they chose, if this game has that picture.
	var theirs: Variant = (decks[s ^ 1] as Dictionary).get("back")
	g.opp_back_tex = null
	if theirs is String and theirs in Card.back_ids():
		g.opp_back_tex = Card.load_back(theirs)
	# Their avatar, if this game has it, and their name.
	var face: Variant = (decks[s ^ 1] as Dictionary).get("avatar")
	g.foe_avatar = String(face) if face is String else ""
	g.foe_name = Game.player_name((decks[s ^ 1] as Dictionary).get("player"))


## The card numbered `id` in both games (null if there is none).
func net_card(id: Variant) -> Card:
	if not id is String or not g.net_cards.has(id) or not is_instance_valid(g.net_cards[id]):
		return null
	return g.net_cards[id]


## The next thing the opponent decided, which must be of `kind`.
func take(kind: String) -> Array:
	if not g.over:
		g.hud.set_hint(tr("Waiting for the opponent"))
	var m: Array = await g.net.take()
	if not g.over:
		g.hud.set_hint("")
	if m.size() < 2 or m[0] != kind:
		broken("expected %s, got %s" % [kind, m])
		await g.net.never
	return m


## The two games no longer agree; there is no way to go on.
func broken(what: String) -> void:
	push_warning("Online game out of step: %s" % what)
	if g.bot:
		print("NET BROKEN: %s" % what)
	g.end_game(0, tr("The two games fell out of step with each other."), tr("GAME ENDED"))


## Play out the opponent's turn (or their setup) as their game reports it.
func remote_turn() -> void:
	while not g.over:
		# During set-up this runs beside the player's own: leave their hints alone.
		if not g.setup:
			g.hud.set_hint("")
		var m: Array = await g.net.take()
		if g.over:
			return
		var c: Card = net_card(m[1]) if m.size() > 1 else null
		var ok := false
		match m[0]:
			"play":
				if c != null and g.P[1].hand.has(c) and m.size() == 3:
					ok = true
					await g.moves.play_card(1, c, net_card(m[2]))
			"abil":
				if c != null and c.owner_id == 1 and not g.setup:
					ok = true
					await g.combat.use_ability(c)
			"atk":
				if m.size() == 2 and m[1] is int and g.P[1].active != null and not g.setup and m[1] >= 0 and m[1] < g.rules.attacks_of(g.P[1].active).size():
					ok = true
					await g.combat.attack(1, m[1])
			"retreat":
				if c != null and g.P[1].bench.has(c) and not g.setup:
					ok = true
					await g.combat.retreat(1, c)
			"toss":
				if c != null and g.rules.creatures(1).has(c) and not g.setup:
					ok = true
					await g.moves.discard_token(c)
			"end":
				if m.size() == 2 and (g.setup or m[1] == state_id()):
					if not g.setup or g.me_set:
						g.hud.set_hint("")
					return
				if g.bot:
					print("NET STATE here %s there %s" % [state_id(), m[1]])
		if not ok and not g.over:
			broken("could not follow %s" % [m])
			return


## A fingerprint of the whole table, the same in both games as long as they agree.
func state_id() -> String:
	var ids := func(list: Array) -> Array: return list.map(func(c: Card) -> String: return c.net_id)
	var unit := func(c: Card) -> Array:
		if c == null:
			return []
		var marks: Array = c.marks.keys()
		marks.sort()
		return [c.net_id, c.data.name, c.hp, c.max_hp, c.poison, c.burn, c.cond, c.shield, marks, ids.call(c.attached), ids.call(c.under), c.tool.net_id if c.tool != null else "", ids.call(c.charms)]
	var all: Array = [str(g.rng.state), g.field.net_id if g.field != null else ""]
	for p: int in g.seats():
		var pl: Dictionary = g.P[p]
		all.append([
			pl.deck.map(func(d: Dictionary) -> String: return d.name), ids.call(pl.hand), ids.call(pl.prizes),
			ids.call(pl.grave), unit.call(pl.active), pl.bench.map(unit), pl.turns,
		])
	return JSON.stringify(all).md5_text()
