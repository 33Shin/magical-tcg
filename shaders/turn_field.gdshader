// The wave of light that rolls across a player's half of the table, from the centre line
// to their edge, when their turn begins.
// UV.y runs from the centre line (0) to the player's edge of the table (1).
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(0.4, 0.8, 1.0, 1.0);
// Where the wave is, in UV.y; past 1.3 it has gone.
uniform float sweep = 2.0;

void fragment() {
	// Fade out towards the sides, so no border shows.
	float sides = smoothstep(0.0, 0.38, UV.x) * smoothstep(1.0, 0.62, UV.x);
	// A bright crest with a short tail behind it.
	float crest = smoothstep(0.07, 0.0, abs(UV.y - sweep));
	float tail = smoothstep(sweep - 0.35, sweep, UV.y) * step(UV.y, sweep) * 0.35;
	float gone = smoothstep(1.3, 0.9, sweep);
	ALBEDO = color.rgb;
	ALPHA = clamp(sides * (crest + tail) * gone * 0.3, 0.0, 1.0);
}
