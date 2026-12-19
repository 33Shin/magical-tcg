// The soft shadow of a thing lying on a battleground's floor: its own outline, blurred,
// drawn dark just under it and a little to the side the light falls.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D tex : filter_linear_mipmap, repeat_disable;
uniform vec4 color : source_color = vec4(0.01, 0.02, 0.04, 1.0);
uniform float strength = 0.5;
// How blurred: the mip level read (0 sharp, 3 soft).
uniform float blur = 2.0;
uniform bool flip = false;
// A film sheet: the first frame's outline is the shadow.
uniform vec2 grid = vec2(1.0);

void fragment() {
	vec2 uv = vec2(flip ? 1.0 - UV.x : UV.x, UV.y) / grid;
	ALBEDO = color.rgb;
	ALPHA = textureLod(tex, uv, blur).a * strength;
}
