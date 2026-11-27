// The floor of a painted battleground: two ground textures mixed by noise, slowly
// drifting dappled light, and (optionally) a stream flowing along the line between the
// two players, widening into pools at both ends.
shader_type spatial;

uniform sampler2D base_tex : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D blend_tex : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D bank_tex : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D water_tex : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform float stream = 1.0;
// How much of the second ground texture shows through, 0 to 1.
uniform float blend = 0.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 water_tint : source_color = vec3(0.55, 0.9, 0.95);
uniform vec3 deep : source_color = vec3(0.02, 0.12, 0.22);
uniform vec3 foam : source_color = vec3(0.8, 1.0, 0.98);
uniform float gain = 1.0;
uniform float flow = 1.0;
// Ponds the stream opens into on both sides: distance from the middle, half-length
// along the stream, extra half-width. A zero width means none.
uniform vec3 pond = vec3(4.2, 1.0, 0.0);
// How dark the far edges of the ground get.
uniform float edge_dark = 0.22;

varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// The stream's centre line and half-width at world x. It runs straight and narrow
// between the two Active spots and wanders and widens towards the edges.
float stream_z(float x) {
	float k = smoothstep(1.6, 4.5, abs(x));
	return k * (0.34 * sin(x * 0.5 + 0.6) + 0.14 * sin(x * 1.27 + 2.0));
}

// A brook between the two ponds; each pond is an ellipse centred pond.x from the
// middle. Past the ponds there is no water, so it never runs under the cards at the sides.
float stream_w(float x) {
	float k = (abs(x) - pond.x) / pond.y;
	float lake = pond.z * sqrt(max(1.0 - k * k, 0.0));
	float brook = 0.2 * (1.0 - step(pond.x, abs(x)));
	return max(lake, brook);
}

// Two differently turned copies of a tiling texture, swapped by noise, so the eye
// cannot find the repeat.
vec3 antitile(sampler2D t, vec2 uv, float k) {
	vec3 a = texture(t, uv).rgb;
	vec2 uv2 = mat2(vec2(0.8, -0.6), vec2(0.6, 0.8)) * uv * 0.77 + vec2(0.37, 0.11);
	vec3 b = texture(t, uv2).rgb;
	return mix(a, b, smoothstep(0.38, 0.62, k));
}

void fragment() {
	vec2 p = wp.xz;
	float n = texture(noise_tex, p * 0.03).r;
	float n2 = texture(noise_tex, p * 0.11 + 0.37).r;
	float n3 = texture(noise_tex, p * 0.15 + vec2(0.13, 0.71)).r;
	vec3 c0 = antitile(base_tex, p / 3.7, n);
	vec3 c1 = antitile(blend_tex, p / 3.3, 1.0 - n);
	// Height blend: each layer wins outright where it stands tallest, so patches of
	// the second texture keep crisp, brush-like edges instead of smearing into the first.
	float patch = texture(noise_tex, p * 0.045 + 0.61).r;
	float h0 = 0.62 + n2 * 0.25 + dot(c0, vec3(0.33)) * 0.35;
	float h1 = (blend - 1.0) * 2.0 + patch * 1.25 + n3 * 0.3 + dot(c1, vec3(0.33)) * 0.35;
	float mx = max(h0, h1);
	float b0 = max(h0 - (mx - 0.07), 0.0);
	float b1 = max(h1 - (mx - 0.07), 0.0);
	vec3 col = (c0 * b0 + c1 * b1) / (b0 + b1);
	col *= tint * mix(0.9, 1.1, n);
	// Light through the leaves: soft warm pools that drift very slowly.
	float dap = texture(noise_tex, p * 0.04 + vec2(TIME * 0.005, TIME * 0.003)).r;
	float pool = smoothstep(0.5, 0.78, dap);
	col = col * mix(0.88, 1.1, pool) + vec3(0.05, 0.05, 0.01) * pool * 0.4;

	vec3 glow = vec3(0.0);
	if (stream > 0.5) {
		float off = p.y - stream_z(p.x);
		float d = abs(off);
		float w0 = stream_w(p.x);
		float w = w0 + (n2 - 0.5) * 0.1;
		col = mix(col, col * vec3(0.72, 0.86, 1.05), smoothstep(w + 1.1, w + 0.2, d) * 0.5 * smoothstep(0.0, 0.1, w0));
		float open = smoothstep(0.0, 0.1, w0);
		float bank = smoothstep(w + 0.3, w + 0.04, d) * open;
		col = mix(col, texture(bank_tex, p * 0.5).rgb * 0.85, bank * 0.9);
		float wet = smoothstep(w, w - 0.05, d) * open;
		vec2 q = vec2(p.x, off);
		vec3 a = texture(water_tex, q * vec2(0.2, 0.3) - vec2(TIME * 0.09 * flow, 0.0)).rgb;
		vec3 b = texture(water_tex, q * vec2(0.15, 0.23) + vec2(0.41, 0.23) - vec2(TIME * 0.055 * flow, 0.0)).rgb;
		vec3 wc = (a + b) * 0.5;
		wc += (max(a, b) - wc) * 0.85;
		wc *= water_tint;
		float across = clamp(d / max(w, 0.01), 0.0, 1.0);
		wc = mix(wc, wc * 0.55 + deep * 0.45, (1.0 - across) * 0.55);
		float fn = texture(noise_tex, vec2(p.x * 0.22 - TIME * 0.13 * flow, off * 0.7)).r;
		wc = mix(wc, foam, smoothstep(0.72, 1.0, across + (fn - 0.5) * 0.35) * 0.55);
		// Glints riding the current.
		float sp = texture(noise_tex, vec2(p.x * 0.6 - TIME * 0.3 * flow, off * 1.7 + 0.2)).r;
		wc += foam * smoothstep(0.78, 0.9, sp) * 0.35;
		col = mix(col, wc, wet);
		glow = wc * wet * 0.22;
	}
	float vig = smoothstep(17.5, 7.5, length(p * vec2(1.0, 1.5)));
	ALBEDO = col * gain * mix(edge_dark, 1.0, vig);
	EMISSION = glow * vig;
	ROUGHNESS = 0.95;
	SPECULAR = 0.1;
}
