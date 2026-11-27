shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec2 quad_size = vec2(2.0, 2.5);
uniform vec2 card_size = vec2(1.26, 1.76);
uniform float radius = 0.08;

instance uniform vec4 color = vec4(0.2, 0.8, 1.0, 1.0);
instance uniform float strength = 0.0;
// 0 = resting highlight, 1 = the card is held over a spot where it can be played.
instance uniform float hot = 0.0;

void fragment() {
	vec2 p = (UV - 0.5) * quad_size;
	vec2 q = abs(p) - card_size * 0.5 + radius;
	float sd = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
	float d = max(sd, 0.0);
	// Nothing over the card itself: the quad sits behind the face, so on a card seen
	// from the back it would otherwise flood the whole card with light.
	float hollow = smoothstep(-0.035, -0.005, sd);
	// A strong, crisp outline hugging the card's edge.
	float line = exp(-d * 60.0);
	// Resting: a small, light halo that slowly breathes in and out.
	float breathe = 0.5 + 0.5 * sin(TIME * 1.5);
	float calm = exp(-d * 26.0) * (0.14 + 0.12 * breathe);
	// Ready to play: the halo spreads wide and pulses.
	float pulse = 0.5 + 0.5 * sin(TIME * 7.0);
	float wide = exp(-d * (17.0 - 5.0 * pulse)) * (0.22 + 0.16 * pulse);
	// Fade out before the quad's own edge so the wide halo never shows a cut-off.
	float fade = smoothstep(0.36, 0.18, d);
	float halo = mix(calm, wide, hot) * fade;
	float a = (line + halo) * strength * hollow;
	// Only the outline itself is bright enough to bloom; the halo stays soft.
	ALBEDO = color.rgb * mix(1.5, 3.4, line / (line + halo + 0.0001));
	ALPHA = clamp(a, 0.0, 1.0);
}
