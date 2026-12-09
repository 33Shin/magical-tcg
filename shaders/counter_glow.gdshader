shader_type spatial;
// The golden glow round a damage counter that can be picked up and dragged (Pass the
// Wound), on a quad behind the counter's disc (Card.make_counter), whose dark rim is
// hidden meanwhile. It hugs the red face and pulses very slightly.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// The red face's edge as a share of the quad's half-width (0.128 of 0.4).
uniform float edge = 0.32;

// 0 to 1: can be picked up now (or, held, is over a creature it can be put on).
instance uniform float live = 0.0;
// 0 to 1: held on the mouse: the glow reaches a little further.
instance uniform float held = 0.0;

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	// 0 at the face's edge, 1 at the quad's.
	float o = max(d - edge, 0.0) / (1.0 - edge);
	float pulse = 0.93 + 0.07 * sin(TIME * 2.4);
	// A bright band at the edge (where the rim was) melting into a softer glow.
	float band = exp(-pow(o / 0.09, 2.0));
	float soft = exp(-o * mix(6.5, 5.0, held));
	float a = clamp(band * 0.95 + soft * 0.75, 0.0, 1.0) * pulse * max(live, held * 0.9);
	ALBEDO = mix(vec3(1.0, 0.62, 0.12), vec3(1.0, 0.84, 0.36), band);
	ALPHA = a * (1.0 - smoothstep(0.8, 1.0, o));
}
