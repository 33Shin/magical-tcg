// The targeting arrow: one continuous beam of light. It leaves its card as a hairline,
// swells into a blade and flows straight into its own head, with a white-hot centre and
// a soft glow of the colour all round it.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.75, 0.2, 1.0);

void fragment() {
	// UV.x = distance along the arrow, UV.y = distance from its centre line (signed, in
	// world units, so it stays exact where the width changes fast). UV2.x = half-width
	// of the solid beam here, UV2.y = half-width of the whole strip (beam + glow), both
	// in world units. COLOR.g = 0..1 from source to tip, COLOR.a fades the two ends.
	float w = UV2.x;
	float g = max(UV2.y - w, 0.001);
	// The glow breathes: slowly, and only a little.
	float pulse = 0.5 + 0.5 * sin(TIME * 2.4);
	float dist = abs(UV.y);
	// (Its soft edge is never wider than the beam, so where the head closes to its point
	// the beam closes too, instead of running on past it as a hairline.)
	float beam = 1.0 - smoothstep(w * 0.72, w + min(0.012, w * 0.5), dist);
	beam *= smoothstep(0.0, 0.025, w);
	float out_d = max(dist - w * 0.8, 0.0) / g;
	float glow = exp(-out_d * mix(3.9, 2.5, pulse)) * (1.0 - smoothstep(0.75, 1.0, out_d));
	float heart = 1.0 - smoothstep(0.0, w + 0.02, dist);
	float along = COLOR.g;
	vec3 hot = mix(color.rgb, vec3(1.0, 0.98, 0.88), 0.82);
	vec3 deep = color.rgb * mix(vec3(1.0, 0.7, 0.6), vec3(1.0), along);
	vec3 lit = mix(deep * 1.5, hot * 1.9, heart * heart * (0.55 + 0.45 * along));
	lit *= 0.94 + 0.14 * pulse;
	ALBEDO = mix(color.rgb * 1.6, lit, beam);
	ALPHA = max(beam, glow * mix(0.62, 0.9, pulse)) * COLOR.a;
}
