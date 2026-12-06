// The ripples of light that water throws on a table: a picture of them, added to what
// lies under it, bending and parting as the water moves. Two copies of the picture, each
// pushed about by its own slow waves, half and half; with no `warp` it is the picture.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;

uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform float gain = 1.0;
uniform float pulse = 0.0;
uniform float phase = 0.0;
// How far the ripples are pushed (UV units, x and y), and how many waves cross the picture.
uniform vec2 warp = vec2(0.0);
uniform vec2 waves = vec2(6.0, 4.0);
uniform float speed = 1.0;
// How much the light swells and fades as the waves pass (0: steady).
uniform float shimmer = 0.15;

vec2 push(vec2 p, float t, float k) {
	return vec2(
		sin(p.y + t * 0.9 + k) + 0.5 * sin((p.x + p.y) * 1.7 - t * 1.3 + k * 2.0),
		cos(p.x + t * 0.7 + k * 1.3) + 0.5 * sin((p.x - p.y) * 2.3 + t * 1.1 + k));
}

void fragment() {
	vec2 p = UV * waves * TAU;
	float t = TIME * speed;
	vec4 a = texture(tex, UV + warp * push(p, t, phase));
	vec4 b = texture(tex, UV + warp * push(p.yx * 1.31 + vec2(2.0), -t * 0.83, phase + 1.9));
	float g = gain * (1.0 + pulse * sin(TIME * 1.1 + phase));
	g *= 1.0 + shimmer * sin(p.x * 0.37 + p.y * 0.53 + t * 0.8 + phase);
	ALBEDO = 0.5 * (a.rgb * a.a + b.rgb * b.a) * tint.rgb * tint.a * g;
}
