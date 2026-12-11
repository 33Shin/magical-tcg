class_name Net
extends Node
## The link between two copies of the game playing each other, over Godot's own
## networking (ENet, UDP). One player hosts on a port, the other joins by address; no
## outside server is involved. On a home network the host's local address is enough;
## across the internet the host forwards the UDP port on their router.
##
## Both copies play the same game from the same seed. Each sends the other everything
## its own player decides, in order: the cards played, attacks, and every choice an
## effect asks for. The other copy reads them back in the same order with take().
##
## This node must sit at the same path in both games (Game adds it as "Net").

## The other player's game answered (joiner) or a player came in (host).
signal linked
## A message is waiting in the inbox.
signal got
## The link is gone: `why` is a sentence for the player.
signal lost(why: String)
## The other player gave up.
signal quit
## The other player's time for the game ran out.
signal timed_out

const PORT := 24565
## Raised whenever the messages change, so that two different builds refuse each other.
const PROTO := 2

var peer: ENetMultiplayerPeer = null
var hosting := false
var inbox: Array = []
## Counts the links opened so far: a coroutine left waiting on a closed one sees the
## number has moved on and never wakes.
var gen := 0
## The other game has reached the end of the game too.
var peer_over := false
var verbose := false

signal never


func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer)
	multiplayer.peer_disconnected.connect(func(_id: int) -> void: _drop(tr("The opponent left the game.")))
	multiplayer.connected_to_server.connect(func() -> void: linked.emit())
	multiplayer.connection_failed.connect(func() -> void: _drop(tr("Could not reach the host.")))
	multiplayer.server_disconnected.connect(func() -> void: _drop(tr("The host left the game.")))


func _exit_tree() -> void:
	close()
	# A link dropped a moment ago may still be the engine's: it does not outlive this node.
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()


func is_open() -> bool:
	return peer != null


## Wait for one player on `port`.
func host(port: int) -> Error:
	close()
	var pr := ENetMultiplayerPeer.new()
	var err := pr.create_server(port, 1)
	if err != OK:
		return err
	peer = pr
	hosting = true
	multiplayer.multiplayer_peer = pr
	return OK


## Connect to the game hosted at `addr`.
func join(addr: String, port: int) -> Error:
	close()
	var pr := ENetMultiplayerPeer.new()
	var err := pr.create_client(addr, port)
	if err != OK:
		return err
	peer = pr
	hosting = false
	multiplayer.multiplayer_peer = pr
	return OK


func close() -> void:
	gen += 1
	inbox.clear()
	peer_over = false
	if peer != null:
		var old := peer
		peer = null
		_shut(old)


## Close the link `old` and take it away from the engine. Never from inside one of the
## link's own signals (see _drop).
func _shut(old: ENetMultiplayerPeer) -> void:
	old.close()
	if is_inside_tree() and multiplayer.multiplayer_peer == old:
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()


func _on_peer(_id: int) -> void:
	if hosting:
		# One opponent is enough: nobody else gets in.
		peer.refuse_new_connections = true
		linked.emit()


## The link went away by itself (the other game left, or never answered). This runs
## inside the link's own signal, while the engine is still reading from it: closing it
## and handing the engine another one here frees it under the engine's feet, and the
## game crashes (it did, when a match ended and the other player's game left first).
## So the link is only let go of here, and closed once the engine is done with it.
func _drop(why: String) -> void:
	if peer == null:
		return
	gen += 1
	inbox.clear()
	peer_over = false
	var old := peer
	peer = null
	_shut.call_deferred(old)
	lost.emit(why)


func send(m: Array) -> void:
	if peer == null:
		return
	if verbose:
		print("net > %s" % [m])
	_rx.rpc(m)


@rpc("any_peer", "call_remote", "reliable")
func _rx(m: Array) -> void:
	if peer == null or m.is_empty() or not m[0] is String:
		return
	if verbose:
		print("net < %s" % [m])
	match m[0]:
		"quit":
			quit.emit()
		"time":
			timed_out.emit()
		"over":
			peer_over = true
		_:
			inbox.append(m)
			got.emit()


## The next message from the other game, waiting for it if need be.
func take() -> Array:
	var g := gen
	while inbox.is_empty() or g != gen:
		if g != gen:
			await never
		await got
	return inbox.pop_front()


## "address" or "address:port" as [address, port].
static func parse(text: String) -> Array:
	var t := text.strip_edges()
	var port := PORT
	var at := t.rfind(":")
	# A bare IPv6 address has several colons and no port.
	if at >= 0 and t.count(":") == 1 and t.substr(at + 1).is_valid_int():
		port = clampi(int(t.substr(at + 1)), 1, 65535)
		t = t.substr(0, at)
	return [t, port]


## This computer's addresses on the local network, for the host to pass on.
static func local_addresses() -> Array:
	var out: Array = []
	for a: String in IP.get_local_addresses():
		if a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254.") and not out.has(a):
			out.append(a)
	return out


## A fingerprint of the card catalogue: both games must play with the same cards.
static func cards_id() -> String:
	return JSON.stringify(DB.CARDS, "", true).md5_text()
