shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// An Energy card held over the table turns into this: a glass orb of its element with
// light churning inside and a soft halo. `swirl` adds the spiral
// arms of the vortex the card is drawn through while it changes.

uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;

instance uniform vec4 color : source_color = vec4(1.0, 0.5, 0.1, 1.0);
instance uniform float appear = 0.0;
instance uniform float swirl = 0.0;
// A Crystal that counts as every element (Sevenfold Aetherite): its colour turns round the
// orb through every hue and drifts slowly, inside and in the halo.
instance uniform float rainbow = 0.0;

vec3 hue(float h) {
	return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
}

const float R = 0.36;

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	p.y = -p.y;
	float r = length(p);
	float ang = atan(p.y, p.x);
	vec3 base = mix(color.rgb, mix(vec3(1.0), hue(fract(ang / 6.28318 + TIME * 0.12)), 0.8), rainbow);

	// The orb: a sphere lit from the upper left.
	float inside = smoothstep(R, R - 0.012, r);
	float z = sqrt(max(R * R - r * r, 0.0)) / R;
	// Its interior: noise wound into a spiral that turns slowly.
	float wind = ang + (1.0 - r / R) * 3.2 + TIME * 0.9;
	float cloud = texture(noise_tex, vec2(wind / 6.28318, r / R * 0.7 - TIME * 0.12)).r;
	float cloud2 = texture(noise_tex, vec2(-wind / 6.28318 * 2.0, r / R * 1.3 + TIME * 0.08)).r;
	float churn = smoothstep(0.3, 0.75, cloud * 0.65 + cloud2 * 0.35);
	vec3 body = mix(base * 0.1, base * 1.15, churn * 0.85 + z * 0.15);
	body += base * pow(z, 3.0) * 0.4;
	body += vec3(1.0, 0.98, 0.94) * pow(z, 16.0) * 0.22;
	// A four-pointed glint at the heart of it.
	float glint = exp(-abs(p.x * p.y) / (R * R) * 70.0) * smoothstep(R * 0.75, 0.0, r);
	body += mix(base, vec3(1.0), 0.7) * glint * (0.5 + 0.2 * sin(TIME * 2.4));
	// Glass rim and a highlight.
	float rim = pow(1.0 - z, 2.6);
	body += mix(base, vec3(1.0), 0.55) * rim * 1.3;
	float spec = smoothstep(0.2, 0.0, length(p / R - vec2(-0.4, 0.44)));
	body += vec3(1.0) * spec * 0.85;
	float spec2 = smoothstep(0.1, 0.0, length(p / R - vec2(0.46, -0.5)));
	body += mix(base, vec3(1.0), 0.4) * spec2 * 0.35;

	// Around it: a breathing halo.
	float d = max(r - R, 0.0);
	float halo = exp(-d * 8.5) * (0.5 + 0.1 * sin(TIME * 2.0));
	// The vortex: spiral arms sweeping inwards while the card changes.
	float arms = pow(0.5 + 0.5 * sin(ang * 3.0 + r * 13.0 + TIME * 13.0), 2.5);
	arms *= smoothstep(1.0, 0.45, r) * smoothstep(R * 0.7, R * 1.25, r);

	float outer = clamp(halo + arms * swirl * 0.9, 0.0, 1.0) * (1.0 - inside);
	vec3 col = mix(base * 2.4, body, inside);
	// Fade before the quad's edge.
	outer *= smoothstep(1.0, 0.8, r);
	ALBEDO = col;
	ALPHA = clamp(max(inside, outer) * appear, 0.0, 1.0);
}
