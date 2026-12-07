shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// The Prize selection window: a dark glass panel with a gilded double border, corner
// studs and hairlines setting off its title and button strips. It hangs in front of
// the camera behind the row of Prize cards.

uniform vec2 quad_size = vec2(8.3, 3.7);
uniform vec2 panel_size = vec2(7.5, 2.95);
uniform float corner = 0.2;
uniform float head = 0.62;
uniform float foot = 0.74;
// The spots the Prize cards are held on, in a row: how many, how far apart, their size
// and how high they sit from the panel's centre.
uniform int spots = 0;
uniform float spot_gap = 1.185;
uniform vec2 spot_size = vec2(0.9, 1.22);
uniform float spot_y = 0.2;

instance uniform float fade = 0.0;

float rbox(vec2 p, vec2 half, float r) {
	vec2 q = abs(p) - half + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {
	vec2 p = (UV - 0.5) * quad_size;
	p.y = -p.y;
	vec2 hp = panel_size * 0.5;
	float sd = rbox(p, hp, corner);
	float inside = smoothstep(0.0, -0.012, sd);
	vec3 gold = vec3(1.0, 0.8, 0.4);

	// Glass: deep navy, lighter towards the top, with a soft bloom behind the title.
	float v = clamp(p.y / hp.y * 0.5 + 0.5, 0.0, 1.0);
	vec3 fill = mix(vec3(0.004, 0.006, 0.014), vec3(0.012, 0.02, 0.05), v);
	fill += vec3(0.1, 0.16, 0.36) * exp(-length((p - vec2(0.0, hp.y - 0.2)) * vec2(0.3, 1.3)) * 1.4) * 0.1;
	// The strips holding the title and the button are a shade darker.
	float strip = step(hp.y - head, p.y) + step(p.y, -hp.y + foot);
	fill *= 1.0 - 0.28 * strip;

	// Gilded outer border with a slow sheen running along it, and a thin inner line.
	float sheen = 0.72 + 0.28 * sin((p.x - p.y) * 1.6 - TIME * 1.3);
	float outer = smoothstep(0.03, 0.006, abs(sd + 0.032));
	float inner = smoothstep(0.012, 0.0, abs(sd + 0.115));
	vec3 col = fill;
	col = mix(col, gold * 0.4, inner * 0.7);
	col = mix(col, gold * 0.85 * sheen, outer);

	// Hairlines under the title and above the button, fading out towards the sides.
	float lines = smoothstep(0.009, 0.0, abs(p.y - (hp.y - head))) + smoothstep(0.009, 0.0, abs(p.y + hp.y - foot));
	lines *= smoothstep(hp.x - 0.25, hp.x - 1.7, abs(p.x));
	col = mix(col, gold * 0.6, clamp(lines, 0.0, 1.0) * 0.75 * inside);
	// A small diamond at the middle of each hairline.
	float gem = smoothstep(0.075, 0.055, abs(p.x) + abs(p.y - (hp.y - head)));
	gem += smoothstep(0.075, 0.055, abs(p.x) + abs(p.y + hp.y - foot));
	col = mix(col, gold * 0.9, clamp(gem, 0.0, 1.0));

	// The spots: each a shade lighter than the glass, edged in dim gold.
	if (spots > 0) {
		float last = float(spots - 1);
		float i = clamp(round(p.x / spot_gap + last * 0.5), 0.0, last);
		float ss = rbox(p - vec2((i - last * 0.5) * spot_gap, spot_y), spot_size * 0.5, 0.07);
		col += vec3(0.02, 0.03, 0.06) * smoothstep(0.0, -0.012, ss);
		col = mix(col, gold * 0.55, smoothstep(0.014, 0.002, abs(ss)) * 0.85);
	}

	// Studs on the four corners.
	vec2 c = abs(p) - (hp - vec2(0.2));
	float stud = smoothstep(0.1, 0.08, abs(c.x) + abs(c.y));
	col = mix(col, gold * 0.9, stud * inside);

	// Soft shadow thrown on whatever is behind the window.
	float shadow = exp(-max(sd, 0.0) * 7.0) * 0.6 * (1.0 - inside);
	ALBEDO = col * inside;
	ALPHA = clamp(max(inside * 0.97, shadow), 0.0, 1.0) * fade;
}
