// ground_light.gdshader for light that falls on whatever lies on the table too (sun through
// leaves on the cards). It lies on the table but is drawn as if it floated `reach` above it:
// it covers the cards lying flat, and anything higher covers it (a deck, a card picked up or
// shown large, the hand). It leaves the two decks out altogether (`holes`).
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;

uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform float gain = 1.0;
uniform float pulse = 0.0;
uniform float blink = 0.0;
uniform float phase = 0.0;
// How far the picture wanders, slowly (UV units, x and y): light through moving leaves.
uniform vec2 drift = vec2(0.0);
// How high above the table the light still falls on things (world units).
uniform float reach = 0.08;
// Places it stays out of, in the world: x, z of the middle, half the width, half the depth.
uniform vec4 holes[2];

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 c = texture(tex, UV + drift * vec2(sin(TIME * 0.37 + phase), sin(TIME * 0.29 + phase * 1.7)));
	float g = gain * (1.0 + pulse * sin(TIME * 1.1 + phase));
	g *= mix(1.0, smoothstep(-0.2, 0.7, sin(TIME * 0.9 + phase * 3.0)), blink);
	for (int i = 0; i < 2; i++) {
		vec2 d = abs(wpos.xz - holes[i].xy) - holes[i].zw;
		g *= holes[i].z > 0.0 ? smoothstep(0.0, 0.18, max(d.x, d.y)) : 1.0;
	}
	ALBEDO = c.rgb * tint.rgb * g * c.a * tint.a;
	// its depth, as if it lay `reach` higher
	vec4 up = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wpos + vec3(0.0, reach, 0.0), 1.0));
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	DEPTH = up.z / up.w * 0.5 + 0.5;
#else
	DEPTH = up.z / up.w;
#endif
}
