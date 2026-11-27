shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// The Prize selection window, in the interface's own style (see scripts/ui.gd): a
// sheet of ink cut a little out of square, a flat vermilion copy of it behind as its
// shadow, and slanted bars setting off its title and button strips. It hangs in front
// of the camera behind the row of Prize cards. It does not fade in: `fade` sweeps it
// across from the left, the shadow a step behind the sheet.

uniform vec2 quad_size = vec2(8.3, 3.7);
uniform vec2 panel_size = vec2(7.5, 2.95);
// How far out of square the sheet is.
uniform float lean = 0.16;
uniform float head = 0.62;
uniform float foot = 0.74;
uniform vec2 shadow_off = vec2(0.13, -0.13);

instance uniform float fade = 0.0;

// The interface's colours (UI.INK and so on), in linear light.
const vec3 INK = vec3(0.012, 0.016, 0.051);
const vec3 ACCENT = vec3(0.807, 0.056, 0.027);
const vec3 GOLD = vec3(0.745, 0.381, 0.042);
const vec3 TEAL = vec3(0.009, 0.397, 0.333);

// How far `p` is to the right of the line from `a` to `b`.
float side(vec2 p, vec2 a, vec2 b) {
	vec2 e = b - a;
	return dot(p - a, vec2(e.y, -e.x)) / length(e);
}

// Distance from `p` to the nearest edge of the crooked sheet; positive inside it.
float sheet(vec2 p, vec2 hp) {
	vec2 a = vec2(-hp.x + lean, hp.y - lean * 0.5);
	vec2 b = vec2(hp.x, hp.y);
	vec2 c = vec2(hp.x - lean * 0.8, -hp.y + lean * 0.4);
	vec2 d = vec2(-hp.x, -hp.y + lean);
	return min(min(side(p, a, b), side(p, b, c)), min(side(p, c, d), side(p, d, a)));
}

// 1 where something that sweeps in from the left has arrived, for `t` from 0 to 1.
// Its leading edge leans the way everything here leans.
float swept(vec2 p, float t) {
	float u = (p.x + p.y * 0.35) / quad_size.x + 0.5;
	return step(u, t * 1.2 - 0.1);
}

void fragment() {
	vec2 p = (UV - 0.5) * quad_size;
	p.y = -p.y;
	vec2 hp = panel_size * 0.5;
	float aa = 0.012;
	float front = smoothstep(0.0, aa, sheet(p, hp)) * swept(p, fade);
	// The shadow sheet runs a step behind.
	float back = smoothstep(0.0, aa, sheet(p - shadow_off, hp)) * swept(p, fade * 1.25 - 0.25);

	vec3 col = INK;
	// The strips holding the title and the button are a shade lighter.
	float strip = step(hp.y - head, p.y) + step(p.y, -hp.y + foot);
	col += vec3(0.01, 0.012, 0.03) * strip;
	// Under the title: a gold bar leaning uphill, a thin teal one riding below it.
	float tilt = p.x * 0.012;
	float y1 = p.y - (hp.y - head) - tilt;
	col = mix(col, GOLD, smoothstep(0.03, 0.022, abs(y1)));
	col = mix(col, TEAL, smoothstep(0.012, 0.006, abs(y1 + 0.07)) * step(p.x, hp.x * 0.3));
	// Above the button: the accent's bar.
	float y2 = p.y + hp.y - foot - tilt;
	col = mix(col, ACCENT, smoothstep(0.03, 0.022, abs(y2)));
	// A gold edge down the left side, as on the interface's captions.
	col = mix(col, GOLD, step(side(p, vec2(-hp.x, -hp.y + lean), vec2(-hp.x + lean, hp.y - lean * 0.5)), 0.07));

	ALBEDO = mix(ACCENT, col, front);
	ALPHA = max(front * 0.97, back);
}
