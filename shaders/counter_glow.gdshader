shader_type spatial;
// The golden glow round a damage counter that can be picked up and dragged (Pass the
// Wound), on a quad behind the counter's painted burst (Card.make_counter). It hugs the
// burst's jagged outline and pulses very slightly.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// How far each point is outside the burst's outline: 0 on the burst, 1 at the glow's
// furthest reach (art/ui/damage_counter_glow.png, by tools/make_damage_counter.py; the reach is 0.2 of
// a card's width, and the numbers below are in shares of it).
uniform sampler2D away : repeat_disable, filter_linear;

// 0 to 1: can be picked up now (or, held, is over a creature it can be put on).
instance uniform float live = 0.0;
// 0 to 1: held on the mouse: the glow reaches a little further.
instance uniform float held = 0.0;

void fragment() {
	float o = texture(away, UV).r;
	float pulse = 0.93 + 0.07 * sin(TIME * 2.4);
	// A bright band along the outline melting into a softer glow.
	float band = exp(-pow(o / 0.12, 2.0));
	float soft = exp(-o * mix(4.8, 3.7, held));
	float a = clamp(band * 0.95 + soft * 0.75, 0.0, 1.0) * pulse * max(live, held * 0.9);
	ALBEDO = mix(vec3(1.0, 0.62, 0.12), vec3(1.0, 0.84, 0.36), band);
	ALPHA = a * (1.0 - smoothstep(0.8, 1.0, o));
}
