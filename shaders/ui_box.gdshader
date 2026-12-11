shader_type canvas_item;
// One rounded box of the menu screens: a button, a deck's top card, a card of the
// stack under it. Filled with a top-to-bottom gradient or a picture cropped to fit,
// with a thin rim, a soft glow around it and a streak of light that crosses it.
// UiKit.box() makes the rect and keeps `size` up to date.

// The whole rect, in pixels, and the room kept free around the box for its glow.
uniform vec2 size = vec2(100.0, 40.0);
uniform float pad = 0.0;
uniform float radius = 10.0;
uniform vec4 top : source_color = vec4(0.12, 0.15, 0.24, 1.0);
uniform vec4 bottom : source_color = vec4(0.07, 0.09, 0.15, 1.0);
uniform vec4 rim : source_color = vec4(1.0, 1.0, 1.0, 0.18);
uniform float rim_w = 1.5;
// A bright spot that runs round the rim: how strong.
uniform float spin = 0.0;
// Two lights with tails that chase each other round the rim, and light the glow about
// them, which also breathes: how strong (a player's panel while it is their turn).
uniform float chase = 0.0;
// The glow around the box: its colour, alpha is its strength, and how far it reaches.
uniform vec4 glow : source_color = vec4(0.0);
uniform float glow_r = 8.0;
// 0..1 while the mouse is over it.
uniform float lit = 0.0;
// The streak of light: its strength, and how many seconds between two passes.
uniform float sheen = 0.0;
uniform float sheen_every = 3.5;
uniform float sheen_at = 0.0;
// A picture instead of the gradient, cropped to cover the box.
uniform bool use_tex = false;
uniform sampler2D tex : filter_linear_mipmap, repeat_disable;
uniform float tex_aspect = 1.0;
uniform vec2 tex_shift = vec2(0.0);
uniform float tex_zoom = 1.0;
// Darkens the foot of the box, for text over a picture.
uniform vec4 shade : source_color = vec4(0.0);
uniform float shade_from = 0.5;
// 0..1: greyed out.
uniform float dull = 0.0;

void fragment() {
	vec2 p = UV * size;
	vec2 box = size - 2.0 * pad;
	float r = min(radius, min(box.x, box.y) * 0.5);
	vec2 q = abs(p - size * 0.5) - box * 0.5 + r;
	float d = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r;
	float inside = 1.0 - smoothstep(-0.75, 0.75, d);
	vec2 buv = (p - pad) / box;

	vec4 col = mix(top, bottom, clamp(buv.y, 0.0, 1.0));
	if (use_tex) {
		vec2 uv = buv - 0.5;
		float ba = box.x / box.y;
		if (ba > tex_aspect) {
			uv.y *= tex_aspect / ba;
		} else {
			uv.x *= ba / tex_aspect;
		}
		uv = uv / tex_zoom + 0.5 + tex_shift;
		col = vec4(texture(tex, clamp(uv, vec2(0.0), vec2(1.0))).rgb, 1.0);
	}
	col.rgb = mix(col.rgb, shade.rgb, shade.a * smoothstep(shade_from, 1.0, buv.y));
	float grey = dot(col.rgb, vec3(0.3, 0.59, 0.11));
	col.rgb = mix(col.rgb, vec3(grey) * 0.6, dull);
	col.rgb += lit * 0.1 * (1.0 - buv.y * 0.6);

	// The streak: a slanted band that crosses left to right, then waits.
	float t = fract(TIME / sheen_every + sheen_at) * sheen_every / 0.9;
	float at = t * 1.8 - 0.4;
	float band = 1.0 - smoothstep(0.0, 0.16, abs(buv.x + (buv.y - 0.5) * 0.35 * box.y / box.x - at));
	col.rgb += sheen * band * band * 0.45;

	// The rim, with the spot that runs round it.
	float edge = smoothstep(-rim_w - 0.75, -rim_w + 0.75, d);
	vec4 rc = rim;
	vec2 c = (p - size * 0.5) / box;
	float ang = atan(c.y, c.x);
	float spot = pow(max(cos(ang - TIME * 1.6), 0.0), 6.0) + 0.6 * pow(max(cos(ang - TIME * 1.6 + 3.14159), 0.0), 6.0);
	rc.rgb += spin * spot * 0.8;
	rc.a = clamp(rc.a + spin * spot * 0.4, 0.0, 1.0);
	// The chasing lights: each bright at its head, fading along the tail behind it.
	float ph = fract((ang - TIME * 1.15) / 6.28318);
	float ph2 = fract(ph + 0.5);
	float comet = pow(ph, 5.0) * smoothstep(1.0, 0.965, ph) + pow(ph2, 5.0) * smoothstep(1.0, 0.965, ph2);
	comet *= chase;
	rc.rgb = mix(rc.rgb, vec3(1.0, 0.97, 0.86), clamp(comet * 1.3, 0.0, 1.0));
	rc.a = clamp(rc.a + comet, 0.0, 1.0);
	col.rgb = mix(col.rgb, rc.rgb, edge * rc.a);
	col.a = max(col.a, edge * rc.a);

	float g = glow.a * exp(-max(d, 0.0) / max(glow_r, 0.01) * 2.2);
	g = clamp(g * (1.0 + comet * 2.2 + chase * 0.16 * sin(TIME * 2.3)), 0.0, 1.0);
	vec3 rgb = mix(glow.rgb, col.rgb, inside);
	float a = mix(g, max(col.a, g * (1.0 - col.a)), inside);
	COLOR = vec4(rgb, a) * COLOR;
}
