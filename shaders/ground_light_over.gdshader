// ground_light.gdshader for light that falls on whatever lies on the table too (sun through
// leaves on the cards). It lies on the table but is drawn as if it floated `reach` above it:
// it covers the cards lying flat, and anything higher covers it (a deck, a card picked up or
// shown large, the hand). It leaves the two decks out altogether (`holes`).
// The picture holds the light as painted on the table. Where it falls on something of another
// colour (a navy card back), adding that warm colour would read as a brown stain, so there it
// brightens what lies below in its own colour instead, by as much light as the picture holds.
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
uniform sampler2D screen : hint_screen_texture, filter_linear;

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
	vec3 add = c.rgb * tint.rgb * g * c.a * tint.a;
	const vec3 LUM = vec3(0.2126, 0.7152, 0.0722);
	vec3 below = texture(screen, SCREEN_UV).rgb;
	float la = dot(add, LUM), lb = dot(below, LUM);
	vec3 lit = below * (la / max(lb, 0.12));
	// how far the colour below is from the light's own (the table's) colour
	float off = length(add / max(la, 1e-4) - below / max(lb, 1e-4));
	ALBEDO = mix(add, lit, smoothstep(0.25, 0.6, off));
	// its depth, as if it lay `reach` higher
	vec4 up = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wpos + vec3(0.0, reach, 0.0), 1.0));
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	DEPTH = up.z / up.w * 0.5 + 0.5;
#else
	DEPTH = up.z / up.w;
#endif
}
