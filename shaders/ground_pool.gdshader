// Shallow water lying on a battleground: a tide pool, a channel, a puddle. The picture is
// the painted water with whatever lies under it; the shader makes it move: the bed
// wobbles as if seen through ripples, a net of sunlight drifts over it and small glints
// flash on the surface. Where `mask` is dark (the rock round a pool) nothing moves.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_prepass_alpha, shadows_disabled;

uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
// White where the picture is water. Without one, all of it is.
uniform sampler2D mask : filter_linear_mipmap, repeat_disable;
uniform bool has_mask = false;
uniform vec4 tint : source_color = vec4(1.0);
uniform float gain = 1.0;
uniform float phase = 0.0;
// The picture repeated this many times along x and y (a channel is one picture many times over).
uniform vec2 reps = vec2(1.0);
// The piece's size in table units: the waves keep their size whatever the picture's.
uniform vec2 size = vec2(1.0);
// How far the bed wobbles (table units), how big a wave is (table units) and how fast.
uniform float wobble = 0.03;
uniform float wave_len = 0.9;
uniform float speed = 1.0;
// The water slides this way (table units a second): a current.
uniform vec2 flow = vec2(0.0);
// The net of light on the bed: how bright, its colour, the size of a mesh (table units).
uniform float caustics = 0.35;
uniform vec3 light_color : source_color = vec3(0.85, 1.0, 0.95);
uniform float mesh = 1.6;
// Glints on the surface.
uniform float sparkle = 0.5;
// A channel cut into stone: its far lip throws this much shadow on the water, its near
// lip catches this much light; both as deep as `lip_w` of the piece's height.
uniform float lip = 0.0;
uniform float lip_w = 0.12;
// The ends fade out over this share of the length (a channel running under a rim: 0).
uniform float end_fade = 0.0;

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

// The net of light that ripples throw on a shallow bed (it repeats every 1 in p).
float net(vec2 p, float t) {
	p = mod(p * TAU, TAU) - 250.0;
	vec2 i = p;
	float c = 1.0;
	const float k = 0.005;
	for (int n = 0; n < 4; n++) {
		float tt = t * (1.0 - 3.5 / float(n + 1));
		i = p + vec2(cos(tt - i.x) + sin(tt + i.y), sin(tt - i.y) + cos(tt + i.x));
		c += 1.0 / length(vec2(p.x / (sin(i.x + tt) / k), p.y / (cos(i.y + tt) / k)));
	}
	c /= 4.0;
	c = 1.17 - pow(c, 1.4);
	return pow(abs(c), 8.0);
}

void fragment() {
	float t = TIME * speed + phase;
	// Where this point is on the piece, in table units.
	vec2 w = UV * size + flow * TIME;
	float m = has_mask ? texture(mask, UV).r : 1.0;
	// The bed seen through the ripples: pushed about by two layers of slow waves.
	vec2 q = w / wave_len;
	vec2 push = vec2(noise(q + vec2(t * 0.31, t * 0.17)) - 0.5, noise(q * 1.3 + vec2(-t * 0.23, t * 0.29) + 7.1) - 0.5);
	push += 0.5 * vec2(noise(q * 2.7 + vec2(t * 0.5, -t * 0.4)) - 0.5, noise(q * 2.9 + vec2(t * 0.45, t * 0.52) + 3.3) - 0.5);
	vec2 uv = UV * reps + push * (wobble * 2.0) * m / size * reps;
	vec4 c = texture(tex, uv);
	// A pool's own outline never moves: only what is inside it does.
	float a = has_mask ? texture(tex, UV * reps).a : c.a;
	vec3 col = c.rgb * tint.rgb * gain;
	// Sunlight netted on the bed, two meshes sliding over each other.
	float n1 = net(w / mesh + push * 0.08, t * 0.55);
	float n2 = net(w / (mesh * 0.61) + vec2(0.37, 0.11) - push * 0.06, t * 0.4 + 2.0);
	col += light_color * (n1 * 0.7 + n2 * 0.45) * caustics * m;
	// Glints: the brightest points of a fine noise, coming and going.
	float g = noise(w * 9.0 + vec2(t * 0.7, -t * 0.5)) * noise(w * 13.0 - vec2(t * 0.6, t * 0.8) + 5.0);
	col += vec3(1.0, 0.98, 0.9) * smoothstep(0.62, 0.82, g) * sparkle * m;
	if (lip > 0.0) {
		col *= 1.0 - lip * (1.0 - smoothstep(0.0, lip_w * 2.2, UV.y));
		col += vec3(0.6, 0.75, 0.85) * lip * 0.35 * smoothstep(1.0 - lip_w, 1.0, UV.y);
	}
	if (end_fade > 0.0) {
		a *= smoothstep(0.0, end_fade, UV.x) * smoothstep(0.0, end_fade, 1.0 - UV.x);
	}
	ALBEDO = col;
	ALPHA = a * tint.a;
}
