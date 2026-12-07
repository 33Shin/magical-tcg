class_name TitleCrystal
extends Control
## The great crystal of title scene 29: six facets, one per realm, each its own picture cut
## from the design, so it can live. It comes together from a little apart, then hovers:
## it rises and sinks, its facets drift a breath apart and back, a band of light sweeps
## across it now and then, and its shadow on the page shrinks as it rises.
## Lay it over the whole stage (0, 0 to 1600, 900): the facets sit where the design has them.

## Where each piece sits on the stage (from the design, art/sheets/ui_title29).
const PIECES := {
	"fire": Rect2(623.0, 28.7, 175.1, 268.9),
	"water": Rect2(795.2, 28.7, 175.1, 269.9),
	"grove": Rect2(615.3, 220.1, 177.0, 213.4),
	"light": Rect2(805.7, 201.9, 172.2, 230.6),
	"void": Rect2(672.7, 314.8, 129.2, 255.5),
	"frost": Rect2(796.2, 315.8, 129.2, 253.6),
}
const SHADOW := Rect2(639.2, 554.1, 315.8, 31.6)
## The crystal's heart, where the facets meet: they part away from it.
const HEART := Vector2(798, 302)
## How far it rises and sinks (pixels) and in how many seconds.
const BOB := 7.0
const BOB_T := 5.2
## How far the facets drift apart at most (parts of their distance from the heart), in how
## many seconds, and how far apart they start before coming together.
const BREATHE := 0.035
const BREATHE_T := 7.0
const GATHER := 0.45
const GATHER_T := 1.3
## Seconds between sweeps of light, and how long one takes.
const SHINE_EVERY := 6.5
const SHINE_T := 1.4

var _facets: Array[TextureRect] = []
var _shadow: TextureRect
var _shine: Shader
var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shadow = _piece("title/t29_shadow", SHADOW)
	_shadow.pivot_offset = SHADOW.size / 2.0
	_shine = _shine_shader()
	for name: String in PIECES:
		var at: Rect2 = PIECES[name]
		var f := _piece("title/t29_" + name, at)
		var mat := ShaderMaterial.new()
		mat.shader = _shine
		mat.set_shader_parameter("home", at)
		f.material = mat
		_facets.append(f)
	modulate.a = 0.0
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 1.0, 0.6).set_delay(0.3)


func _piece(pic: String, at: Rect2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = UiKit.tex(pic)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.position = at.position
	t.size = at.size
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.set_meta("home", at.position)
	add_child(t)
	return t


## A soft diagonal band of light, laid on the facets' own colours only.
func _shine_shader() -> Shader:
	var s := Shader.new()
	s.code = """
shader_type canvas_item;
uniform float sweep = -10000.0;
// Where the facet sits on the stage, so the band lies the same across all six.
uniform vec4 home;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 stage = home.xy + UV * home.zw;
	// Along the diagonal, rising to the right; `sweep` is where the band's middle is.
	float d = (stage.x * 0.8 - stage.y) - sweep;
	float band = exp(-d * d / 1800.0) * 0.55 + exp(-d * d / 20000.0) * 0.12;
	COLOR = vec4(mix(c.rgb, vec3(1.0, 0.99, 0.96), band), c.a);
}
"""
	return s


func _process(delta: float) -> void:
	_t += delta
	var lift := sin(_t * TAU / BOB_T)
	var rise := Vector2(0, -lift * BOB)
	# Coming together at first, eased out; then breathing.
	var k := clampf(_t / GATHER_T, 0.0, 1.0)
	var gather := GATHER * pow(1.0 - k, 3.0)
	var apart := gather + BREATHE * (0.5 - 0.5 * cos(_t * TAU / BREATHE_T)) * k
	for f in _facets:
		var home: Vector2 = f.get_meta("home")
		var mid := home + f.size / 2.0
		f.position = home + (mid - HEART) * apart + rise
	# The shadow tightens and darkens as the crystal sinks towards it.
	_shadow.scale = Vector2.ONE * (1.0 - 0.06 * lift)
	_shadow.modulate.a = 0.9 - 0.1 * lift
	# A band of light crosses now and then (from the lower left to the upper right).
	var when := fmod(_t + SHINE_EVERY - 2.0, SHINE_EVERY)
	# The crystal spans about -80 to 750 along the band's axis (x * 0.8 - y); the band
	# starts and ends clear of it.
	var span := Vector2(-200.0, 880.0)
	var sweep := lerpf(span.x, span.y, when / SHINE_T) if when < SHINE_T else -10000.0
	for f in _facets:
		(f.material as ShaderMaterial).set_shader_parameter("sweep", sweep)
