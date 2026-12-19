// One half of a battleground's floor, or the table top lying on it (Ground._floor_half,
// Ground._table_top): a painted picture on the table in the camera's perspective, lit by
// the table's light so cards cast their shadows onto it. The floor darkens into the table's
// shadow around `tab_rect`.
shader_type spatial;

uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
// Table units one copy of a tileable picture covers (0: the picture is stretched, see uv_scale).
uniform float tile = 0.0;
// The plane's UV (0..1) to the picture's: uv * uv_scale + uv_offset (a "cover" crop).
uniform vec2 uv_scale = vec2(1.0);
uniform vec2 uv_offset = vec2(0.0);
uniform vec3 tint : source_color = vec3(1.0);
uniform float gain = 1.0;
// Above 1 darkens the darks more than the lights: deeper veins and shading.
uniform float curve = 1.0;
// The light along the line between the two sides, and its colour.
uniform float mid_glow = 0.0;
uniform vec3 mid_color : source_color = vec3(1.0, 0.55, 0.25);
// How much darker the floor grows towards the outer edges of the view.
uniform float edge_dark = 0.35;
// Cut away the picture's see-through parts (a table top lying over the floor).
uniform bool cut = false;
// A table top lying on this floor: its middle (x, z) and half size, in table units; how
// dark its shadow is and how far (table units) it fades out.
uniform vec4 tab_rect = vec4(0.0);
uniform float tab_shadow = 0.0;
uniform float tab_blur = 0.5;
// Which way it falls, and how far (table units): x, z.
uniform vec2 tab_off = vec2(0.08, 0.14);
// A wet surface: soft patches of sky light drift slowly over it, this bright (0: dry), and
// fine glints come and go where they pass. `sheen_len` is the size of a patch in table units.
uniform float sheen = 0.0;
uniform vec3 sheen_color : source_color = vec3(0.75, 0.86, 1.0);
uniform float sheen_len = 3.2;
uniform float glint = 0.0;
// A tiled floor: how much its brightness wanders from place to place (0: none), so the
// eye does not find the tile repeating. `macro_len` is the size of a patch in table units.
uniform float macro = 0.0;
uniform float macro_len = 7.0;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// Deeper darks with the colours kept: the curve bends the brightness only.
vec3 bend(vec3 c, float k) {
	float l = max(dot(c, vec3(0.2126, 0.7152, 0.0722)), 1e-4);
	return c * (pow(l, k) / l);
}

// (whole-number arithmetic: the same lattice point gives exactly the same value from
// every cell that touches it; a hash built on fract() steps at the cell borders)
float hash(vec2 p) {
	uvec2 q = uvec2(ivec2(p)) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334673u;
	return float(n >> 8u) * (1.0 / 16777215.0);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 uv = tile > 0.0 ? world.xz / tile : UV * uv_scale + uv_offset;
	vec4 t = texture(tex, uv);
	vec3 c = bend(t.rgb, curve) * tint * gain;
	if (macro > 0.0) {
		float v = noise(world.xz / macro_len + 3.7) * 0.65 + noise(world.xz / (macro_len * 0.37) + 9.1) * 0.35;
		c *= 1.0 + (v - 0.5) * 2.0 * macro;
	}
	if (tab_shadow > 0.0) {
		// The table's shadow, falling `tab_off` away (a little towards the viewer and to the right).
		vec2 d = max(abs(world.xz - tab_rect.xy - tab_off) - tab_rect.zw, 0.0);
		c *= 1.0 - tab_shadow * (1.0 - smoothstep(0.0, tab_blur, length(d)));
	}
	if (sheen > 0.0) {
		// Two layers of soft patches sliding past each other; light shows where both are bright.
		vec2 p = world.xz / sheen_len;
		float a = noise(p + vec2(TIME * 0.035, TIME * 0.02));
		float b = noise(p * 1.9 + vec2(-TIME * 0.05, TIME * 0.03) + 11.3);
		float wet = smoothstep(0.42, 0.9, a * 0.65 + b * 0.35);
		c += sheen_color * wet * sheen * (0.35 + 0.65 * dot(t.rgb, vec3(0.333)) * 3.0);
		if (glint > 0.0) {
			float g = noise(world.xz * 22.0 + vec2(TIME * 0.6, -TIME * 0.45)) * noise(world.xz * 31.0 - vec2(TIME * 0.5, TIME * 0.7) + 5.0);
			c += vec3(1.0, 0.97, 0.9) * smoothstep(0.66, 0.86, g) * wet * glint;
		}
	}
	// Darker towards the edges of the view, so the eye stays on the cards.
	float r = length(world.xz * vec2(1.0 / 11.0, 1.0 / 7.5));
	c *= mix(1.0, 1.0 - edge_dark, smoothstep(0.55, 1.25, r));
	float mid = exp(-abs(world.z) * 3.2) * smoothstep(11.0, 5.0, abs(world.x));
	float pulse = 0.8 + 0.2 * sin(TIME * 1.3);
	ALBEDO = c;
	EMISSION = mid_color * mid * mid_glow * pulse;
	ALPHA = cut ? t.a : 1.0;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 0.9;
	SPECULAR = 0.15;
}
