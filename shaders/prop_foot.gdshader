// The shadow under the foot of a standing prop: a soft round patch on the floor as wide as
// its base, dark in the middle and fading out, so the prop sits on the floor. It does not
// follow the prop's shape (a plant's leaves cast nothing).
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(0.02, 0.02, 0.05, 1.0);
uniform float strength = 0.75;
// Where the fading starts, 0 the middle to 1 the edge.
uniform float core = 0.5;

void fragment() {
	float r = length(UV - 0.5) * 2.0;
	ALBEDO = color.rgb;
	ALPHA = strength * (1.0 - smoothstep(core, 1.0, r));
}
