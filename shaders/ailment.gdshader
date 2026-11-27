shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// Laid over a creature while it is under Special Conditions, one look for each; they are
// drawn together when it has several. The quad is larger than the card so that flames,
// Zs and stars can leave its edges.
//   Poisoned   a sickly murk over the face with bubbles rising through it
//   Burned     flames climbing from the foot of the card, embers along its edge
//   Asleep     the card goes dark and Zs drift off its corner
//   Paralyzed  a faint charge on its edge; every few seconds arcs of electricity snap across it
//   Confused   stars circling over its head and a slow whirl on its face

uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform vec2 quad_size = vec2(2.3, 3.0);
uniform vec2 card_size = vec2(1.26, 1.76);
uniform float radius = 0.085;

// How strongly each condition shows, 0..1: poison, burn, asleep, paralyzed.
instance uniform vec4 ail = vec4(0.0);
instance uniform float confused = 0.0;
// Sets this card's animation apart from its neighbours'.
instance uniform float seed = 0.0;

float hash(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

float hash2(vec2 v) {
	return fract(sin(dot(v, vec2(127.1, 311.7))) * 43758.5453);
}

float seg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}

// Lay colour `lc` with opacity `la` over what has been drawn so far.
void over(inout vec3 c, inout float a, vec3 lc, float la) {
	la = clamp(la, 0.0, 1.0);
	float na = la + a * (1.0 - la);
	c = (c * a * (1.0 - la) + lc * la) / max(na, 0.0001);
	a = na;
}

// One sheet of bubbles rising at `speed`; `cell` is their spacing.
float bubbles(vec2 p, float cell, float speed, float s) {
	vec2 g = vec2(p.x, p.y - TIME * speed) / cell;
	vec2 id = floor(g);
	// Every column runs at its own height, so the bubbles do not rise in rows.
	g.y += hash(id.x + s) * 7.0;
	id = floor(g);
	vec2 f = fract(g) - 0.5;
	float h = hash2(id + s);
	if (h < 0.45) {
		return 0.0;
	}
	vec2 c = (vec2(hash2(id + s + 3.1), hash2(id + s + 7.7)) - 0.5) * 0.45;
	c.x += sin(TIME * 2.0 + h * 40.0) * 0.06;
	float rad = mix(0.12, 0.26, hash2(id + s + 1.3));
	float r = length(f - c);
	float ring = smoothstep(0.05, 0.0, abs(r - rad));
	float fill = smoothstep(rad, rad - 0.05, r) * 0.25;
	float shine = smoothstep(rad * 0.35, 0.0, length(f - c - vec2(-rad, rad) * 0.42));
	return ring * 0.8 + fill + shine * 0.9;
}

void fragment() {
	vec2 p = (UV - 0.5) * quad_size;
	p.y = -p.y;
	vec2 hc = card_size * 0.5;
	vec2 q = abs(p) - hc + radius;
	float sd = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
	float mask = smoothstep(0.0, -0.012, sd);
	float t = TIME + seed;
	vec3 col = vec3(0.0);
	float a = 0.0;

	// ── Asleep: first, so everything else is drawn over the darkened card.
	if (ail.z > 0.001) {
		float k = ail.z;
		float breathe = 0.5 + 0.5 * sin(t * 1.3);
		over(col, a, vec3(0.02, 0.04, 0.14), mask * k * (0.42 + 0.1 * breathe));
		over(col, a, vec3(0.5, 0.65, 1.0) * 1.3, exp(-abs(sd) * 30.0) * k * (0.25 + 0.2 * breathe));
		for (int i = 0; i < 3; i++) {
			float ph = fract(t * 0.3 + float(i) / 3.0);
			vec2 c = vec2(0.42, 0.62) + vec2(0.36, 0.72) * ph + vec2(sin(ph * 9.0 + float(i)) * 0.05, 0.0);
			float s = mix(0.045, 0.13, ph);
			vec2 z = p - c;
			float d = min(min(seg(z, vec2(-s, s), vec2(s, s)), seg(z, vec2(s, s), vec2(-s, -s))), seg(z, vec2(-s, -s), vec2(s, -s)));
			float th = s * 0.26;
			float show = smoothstep(0.0, 0.15, ph) * smoothstep(1.0, 0.7, ph) * k;
			over(col, a, vec3(0.03, 0.05, 0.2), smoothstep(th * 2.3, th * 1.5, d) * show);
			over(col, a, vec3(0.8, 0.9, 1.0) * 1.5, smoothstep(th, th * 0.7, d) * show);
		}
	}

	// ── Poisoned
	if (ail.x > 0.001) {
		float k = ail.x;
		float murk = texture(noise_tex, vec2(p.x * 0.3 + sin(t * 0.4) * 0.1, p.y * 0.3 - t * 0.07)).r;
		float murk2 = texture(noise_tex, vec2(p.x * 0.55 + 0.37, p.y * 0.55 - t * 0.12)).r;
		float m = smoothstep(0.25, 0.8, murk * 0.6 + murk2 * 0.4);
		vec3 pc = mix(vec3(0.3, 0.05, 0.45), vec3(0.6, 0.2, 0.85), m);
		over(col, a, pc, mask * k * (0.16 + 0.26 * m));
		over(col, a, vec3(0.75, 0.35, 1.0) * 1.5, exp(-abs(sd) * 26.0) * k * (0.35 + 0.2 * sin(t * 2.2)));
		// Bubbles come up through the card and pop a little way above it.
		float b = bubbles(p, 0.2, 0.34, seed) + bubbles(p + 0.53, 0.13, 0.5, seed + 9.0) * 0.8;
		float reach = smoothstep(hc.x + 0.06, hc.x - 0.02, abs(p.x)) * smoothstep(-hc.y - 0.02, -hc.y + 0.25, p.y) * smoothstep(hc.y + 0.3, hc.y - 0.1, p.y);
		over(col, a, vec3(0.85, 0.6, 1.0) * 1.7, b * reach * k);
	}

	// ── Burned
	if (ail.y > 0.001) {
		float k = ail.y;
		// Height above the foot of the card, in flame lengths.
		float h = (p.y + hc.y + 0.1) / 1.25;
		float n1 = texture(noise_tex, vec2(p.x * 0.42, p.y * 0.3 - t * 0.55)).r;
		float n2 = texture(noise_tex, vec2(p.x * 0.9 + 0.5, p.y * 0.6 - t * 0.95)).r;
		float n = n1 * 0.6 + n2 * 0.4;
		// Flames lean in towards the middle as they climb and stay within the card's width.
		float side = smoothstep(hc.x + 0.16, hc.x - 0.25 - h * 0.25, abs(p.x));
		float f = clamp((n * 1.9 - 0.35 - h * 1.25) * side, 0.0, 1.0) * smoothstep(-0.08, 0.05, h);
		vec3 fc = mix(vec3(0.9, 0.12, 0.02), vec3(1.0, 0.55, 0.08), smoothstep(0.05, 0.4, f));
		fc = mix(fc, vec3(1.0, 0.92, 0.5), smoothstep(0.4, 0.85, f));
		over(col, a, fc * (1.3 + f * 1.3), smoothstep(0.0, 0.22, f) * k * 0.92);
		// Embers glowing along the edge.
		float em = texture(noise_tex, vec2(p.x * 0.8 - t * 0.1, p.y * 0.8 - t * 0.3)).r;
		over(col, a, vec3(1.0, 0.45, 0.1) * 1.8, exp(-abs(sd) * 24.0) * k * smoothstep(0.3, 0.75, em) * 0.8);
		// Sparks flying up.
		vec2 g = vec2(p.x, p.y - t * 0.7) / 0.17;
		vec2 id = floor(g);
		g.y += hash(id.x + seed) * 5.0;
		id = floor(g);
		vec2 sp = fract(g) - 0.5 - (vec2(hash2(id), hash2(id + 4.2)) - 0.5) * 0.6;
		float spark = smoothstep(0.1, 0.0, length(sp)) * step(0.72, hash2(id + 1.7));
		over(col, a, vec3(1.0, 0.8, 0.35) * 2.2, spark * side * smoothstep(1.15, 0.2, h) * smoothstep(0.0, 0.2, h) * k);
	}

	// ── Paralyzed
	if (ail.w > 0.001) {
		float k = ail.w;
		// A short crackle, then a long rest before the next one.
		float every = 2.8;
		float ph = fract(t / every) * every;
		float burst = step(ph, 0.38) * smoothstep(0.38, 0.22, ph);
		// Within a crackle the arcs jump a few times.
		float tick = floor(t / every) * 7.0 + floor(ph * 13.0);
		float near = smoothstep(0.1, 0.0, sd);
		float bolts = 0.0;
		for (int i = 0; i < 3; i++) {
			float s = tick + float(i) * 17.0;
			if (burst <= 0.0 || hash(s + 0.5) < 0.2) {
				continue;
			}
			float ang = hash(s) * 3.14159;
			vec2 r = vec2(cos(ang) * p.x + sin(ang) * p.y, -sin(ang) * p.x + cos(ang) * p.y);
			float off = (hash(s + 2.0) - 0.5) * 0.9;
			float jag = (texture(noise_tex, vec2(r.x * 0.5 + hash(s + 3.0), hash(s + 4.0))).r - 0.5) * 0.55;
			jag += (texture(noise_tex, vec2(r.x * 1.7 + hash(s + 5.0), hash(s + 6.0))).r - 0.5) * 0.16;
			float d = abs(r.y - off - jag);
			bolts += 0.0035 / (d + 0.0035);
		}
		bolts = clamp(bolts, 0.0, 1.3) * near * burst;
		float flick = hash(tick + 9.0) * burst;
		over(col, a, vec3(1.0, 0.9, 0.25), mask * k * (0.05 + 0.12 * flick));
		over(col, a, vec3(1.0, 0.92, 0.4) * 1.6, exp(-abs(sd) * 28.0) * k * (0.28 + 0.06 * sin(t * 1.4) + 0.5 * flick));
		over(col, a, mix(vec3(1.0, 0.85, 0.2), vec3(1.0, 1.0, 0.9), clamp(bolts - 0.4, 0.0, 1.0)) * 2.4, bolts * k);
	}

	// ── Confused
	if (confused > 0.001) {
		float k = confused;
		// A slow whirl on the face.
		float r = length(p * vec2(1.0, 0.8));
		float ang = atan(p.y, p.x);
		float arms = pow(0.5 + 0.5 * sin(ang * 2.0 + r * 9.0 - t * 2.6), 3.0);
		over(col, a, vec3(1.0, 0.45, 0.8) * 1.3, arms * mask * k * 0.5 * smoothstep(0.02, 0.3, r));
		over(col, a, vec3(1.0, 0.55, 0.85) * 1.5, exp(-abs(sd) * 28.0) * k * 0.4);
		// Stars going round over the card's head: the far side of the ring first, then
		// the near side, so the near stars lap in front.
		vec2 c0 = vec2(0.0, hc.y + 0.12);
		for (int lap = 0; lap < 2; lap++) {
			for (int i = 0; i < 4; i++) {
				float th = t * 2.3 + float(i) * 1.5708;
				float depth = sin(th);
				if ((depth > 0.0) != (lap == 0)) {
					continue;
				}
				vec2 z = p - c0 - vec2(cos(th) * 0.56, depth * 0.17);
				float s = 0.15 * (1.0 - depth * 0.28);
				float l = length(z);
				float spin = t * 1.5 + float(i);
				vec2 zr = vec2(cos(spin) * z.x - sin(spin) * z.y, sin(spin) * z.x + cos(spin) * z.y);
				float star = exp(-abs(zr.x * zr.y) / (s * s) * 55.0) * smoothstep(s * 1.5, 0.0, l) + exp(-l * l / (s * s * 0.07));
				vec3 sc = (i % 2 == 0) ? vec3(1.0, 0.9, 0.35) : vec3(1.0, 0.55, 0.9);
				over(col, a, mix(sc, vec3(1.0), clamp(star - 0.6, 0.0, 1.0)) * 2.0, star * k * (1.0 - depth * 0.25));
			}
		}
	}

	// Never show the quad's own edge.
	vec2 e = quad_size * 0.5 - abs(p);
	a *= smoothstep(0.0, 0.12, min(e.x, e.y));
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 1.0);
}
