// One of the markers beside the middle of the table that say whose turn it is: a pair
// of chevrons pointing at that player, with light running through them towards the
// player. The marker points along +V; it is turned round to point at the other player.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0);
uniform float strength = 0.0;

float chevron(vec2 p, float tip) {
	float d = abs(p.y - (tip - abs(p.x) * 0.75));
	return smoothstep(0.13, 0.05, d) * smoothstep(0.78, 0.62, abs(p.x));
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	// The chevron nearer the centre line lights first, then the one nearer the player.
	float back = chevron(p, 0.1) * (0.55 + 0.45 * sin(TIME * 2.6));
	float front = chevron(p, 0.72) * (0.55 + 0.45 * sin(TIME * 2.6 - 1.4));
	ALBEDO = color.rgb * 1.5;
	ALPHA = clamp((back * 0.7 + front) * strength, 0.0, 1.0);
}
