shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

// Laid over a card's face when it receives Energy: crests of light roll out from the
// centre to the card's edges, leaving a glow that fades behind them.

uniform vec2 card_size = vec2(1.26, 1.76);
uniform float radius = 0.085;

instance uniform vec4 color : source_color = vec4(0.2, 0.8, 1.0, 1.0);
instance uniform float progress = 0.0;

void fragment() {
	vec2 p = (UV - 0.5) * card_size;
	float r = length(p);
	float reach = length(card_size) * 0.5 + 0.3;
	float front = progress * reach;
	// Three crests, each weaker than the one ahead of it.
	float crest = 0.0;
	for (int i = 0; i < 3; i++) {
		float fr = front - float(i) * 0.24;
		float x = (r - fr) / 0.055;
		crest += exp(-x * x) * (1.0 - float(i) * 0.3) * step(0.0, fr);
	}
	// Light left behind the leading crest, brightest at the centre early on.
	float wake = smoothstep(front, front - 0.6, r) * 0.3;
	float core = exp(-r * 5.0) * (1.0 - smoothstep(0.0, 0.5, progress)) * 0.55;
	float fade = 1.0 - smoothstep(0.5, 1.0, progress);
	// Keep it inside the card's rounded outline.
	vec2 q = abs(p) - card_size * 0.5 + radius;
	float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
	float mask = smoothstep(0.0, -0.012, d);
	ALBEDO = mix(color.rgb, vec3(1.0), clamp(crest * 0.4 + core * 0.5, 0.0, 1.0)) * 2.3;
	ALPHA = clamp((crest * 0.85 + wake + core) * fade * mask, 0.0, 1.0);
}
