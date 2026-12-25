class_name FlyLayer
extends CanvasLayer
## Cards drawn over the HUD: a card flying into a window that is already showing would
## pass under it, since the HUD lies over the 3D table. A card lifted here is drawn a
## second time, by a camera that follows the game's and sees only these cards, into a
## picture laid over the HUD (under the menu and the banners). The picture is only
## rendered while a card is lifted.

## The render layer the lifted cards are put on, beside their own.
const VIS := 1 << 19

var g: Game
var _vp: SubViewport
var _cam: Camera3D
var _rect: TextureRect
var _cards: Array[Card] = []


func _init(game: Game) -> void:
	g = game
	layer = 10


func _ready() -> void:
	_vp = SubViewport.new()
	_vp.transparent_bg = true
	_vp.world_3d = g.get_viewport().find_world_3d()
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_vp.msaa_3d = g.get_viewport().msaa_3d
	_vp.screen_space_aa = g.get_viewport().screen_space_aa
	add_child(_vp)
	_cam = Camera3D.new()
	_cam.cull_mask = VIS
	_vp.add_child(_cam)
	_rect = TextureRect.new()
	_rect.texture = _vp.get_texture()
	_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.visible = false
	add_child(_rect)
	RenderingServer.frame_pre_draw.connect(_pre_draw)


func _exit_tree() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_pre_draw):
		RenderingServer.frame_pre_draw.disconnect(_pre_draw)


## Draw `c` over the HUD until drop().
func lift(c: Card) -> void:
	if _cards.has(c):
		return
	if _cards.is_empty():
		# The table's light and tone, with nothing behind the cards.
		var env: Environment = g.table._env.duplicate()
		env.background_mode = Environment.BG_CLEAR_COLOR
		_cam.environment = env
		_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		_rect.visible = true
		_follow()
	_cards.append(c)
	_mark(c, true)


## Back to being drawn on the table only.
func drop(c: Card) -> void:
	if not _cards.has(c):
		return
	_cards.erase(c)
	if is_instance_valid(c):
		_mark(c, false)
	if _cards.is_empty():
		_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_rect.visible = false


func _mark(n: Node, on: bool) -> void:
	if n is VisualInstance3D:
		var v := n as VisualInstance3D
		v.layers = (v.layers | VIS) if on else (v.layers & ~VIS)
	for ch in n.get_children():
		_mark(ch, on)


## Cards being played (watch()): each is drawn here whenever it is over a hand on
## screen, so a played card is never hidden under a hand, and on the table the rest of
## the time, so it still goes under its creature as it tucks in.
var _watched: Array[Card] = []


## Keep `c`, a card leaving the hand to be played, over the hands until unwatch().
func watch(c: Card) -> void:
	if not _watched.has(c):
		_watched.append(c)
	_check(c)


func unwatch(c: Card) -> void:
	_watched.erase(c)
	drop(c)


## Lift `c` while it overlaps a card in either hand, drop it once it is clear.
func _check(c: Card) -> void:
	var r := _screen_rect(c)
	var over := false
	for p in g.P.size():
		for h: Card in g.P[p].hand:
			if h != c and h.visible and r.intersects(_screen_rect(h)):
				over = true
				break
		if over:
			break
	if over:
		lift(c)
	else:
		drop(c)


## Where card `c` is on screen: the box round its four corners.
func _screen_rect(c: Card) -> Rect2:
	var xf := c.global_transform
	var r := Rect2(g.cam.unproject_position(xf.origin), Vector2.ZERO)
	for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		r = r.expand(g.cam.unproject_position(xf * Vector3(k.x * CardMesh.W * 0.5, k.y * CardMesh.H * 0.5, 0.0)))
	return r


## Checked just before the frame is drawn, after the tweens have moved the cards this
## frame (in _process it would lag a frame behind them).
func _pre_draw() -> void:
	if _watched.is_empty():
		return
	_watched = _watched.filter(func(c: Card) -> bool: return is_instance_valid(c))
	for c: Card in _watched:
		_check(c)


func _process(_dt: float) -> void:
	if not _cards.is_empty():
		_cards = _cards.filter(func(c: Card) -> bool: return is_instance_valid(c))
		_follow()


## The camera and the picture match the game's: same view, same pixels. The game's
## picture is not always the whole window: on a screen of another shape it keeps its own
## (black bars beside it), and a picture of the window's shape laid over it would show
## each lifted card stretched, beside the card itself.
func _follow() -> void:
	var vis := g.get_viewport().get_visible_rect().size
	var win := Vector2(g.get_window().size)
	var want := Vector2i((vis * minf(win.x / maxf(vis.x, 1.0), win.y / maxf(vis.y, 1.0))).round())
	if _vp.size != want:
		_vp.size = want
	var src := g.cam
	_cam.global_transform = src.global_transform
	_cam.projection = src.projection
	_cam.fov = src.fov
	_cam.size = src.size
	_cam.near = src.near
	_cam.far = src.far
	_cam.frustum_offset = src.frustum_offset
	_cam.h_offset = src.h_offset
	_cam.v_offset = src.v_offset
	_cam.keep_aspect = src.keep_aspect
