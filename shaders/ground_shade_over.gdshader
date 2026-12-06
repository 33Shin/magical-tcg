// The shadows of leaves on a battleground's table, multiplied over it and over the cards lying
// on it (`mul` with `over` in the ground file). The picture holds how much light gets through
// (white: all). Like ground_light_over.gdshader it lies on the table but is drawn as if it
// floated `reach` above it, so a deck, a card picked up and the hand cover it, and it leaves the
// two decks out (`holes`). It drifts exactly as the light does (same `drift`, same `phase`), so
// light and shadow move together, as leaves stirring.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mul, depth_draw_never, shadows_disabled;

uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform float gain = 1.0;
uniform float pulse = 0.0;
uniform float blink = 0.0;
uniform float phase = 0.0;
uniform vec2 drift = vec2(0.0);
uniform float reach = 0.08;
uniform vec4 holes[2];

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 c = texture(tex, UV + drift * vec2(sin(TIME * 0.37 + phase), sin(TIME * 0.29 + phase * 1.7)));
	float g = gain;
	for (int i = 0; i < 2; i++) {
		vec2 d = abs(wpos.xz - holes[i].xy) - holes[i].zw;
		g *= holes[i].z > 0.0 ? smoothstep(0.0, 0.18, max(d.x, d.y)) : 1.0;
	}
	ALBEDO = mix(vec3(1.0), c.rgb, g * c.a);
	vec4 up = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wpos + vec3(0.0, reach, 0.0), 1.0));
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	DEPTH = up.z / up.w * 0.5 + 0.5;
#else
	DEPTH = up.z / up.w;
#endif
}
