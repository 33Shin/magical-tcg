shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// Laid over a creature to show what attacks and tactics have left on it: its shield and
// its marks (Game.mark()). Like ailment.gdshader, one look for each, drawn together when
// there are several, on a quad larger than the card.
//   shield   a barrier of glowing hexagons with a sheen passing over it
//   veil     silver mist: the creature cannot be reached
//   armour   steel brackets on the card's corners (it takes less damage)
//   power    a warm gold halo breathing round it, motes drifting up its sides (it hits harder)
//   weaken   the card greys and grey streaks sink down it (it hits softer)
//   blind    black smoke over the picture
//   disarm   two red chains crossed over the card (it cannot attack)
//   seal     one chain and a lock across its attacks (an attack is sealed)
//   spent    a grey wash and a dial sweeping round (an attack is recovering)
//   root     vines grown up from the foot of the card (it cannot retreat)
//   bond     crimson rings beating out from its heart
//   attune   a rainbow running round its edge

uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform vec2 quad_size = vec2(2.3, 3.0);
uniform vec2 card_size = vec2(1.26, 1.76);
uniform float radius = 0.085;

// How strongly each look shows, 0..1.
instance uniform vec4 g1 = vec4(0.0); // shield, veil, armour, power
instance uniform vec4 g2 = vec4(0.0); // weaken, blind, disarm, seal
instance uniform vec4 g3 = vec4(0.0); // spent, root, bond, attune
instance uniform float seed = 0.0;

float hash(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

void over(inout vec3 c, inout float a, vec3 lc, float la) {
	la = clamp(la, 0.0, 1.0);
	float na = la + a * (1.0 - la);
	c = (c * a * (1.0 - la) + lc * la) / max(na, 0.0001);
	a = na;
}

// Distance to the nearest edge of a hexagon grid, 0 on the lines, 0.5 at a cell's centre.
float hex_edge(vec2 p) {
	vec2 r = vec2(1.0, 1.7320508);
	vec2 h = r * 0.5;
	vec2 a = mod(p, r) - h;
	vec2 b = mod(p - h, r) - h;
	vec2 g = dot(a, a) < dot(b, b) ? a : b;
	g = abs(g);
	return 0.5 - max(dot(g, normalize(r)), g.x);
}

// Streaks running along +y in columns `w` wide; 1 at a streak's head, fading behind it.
float streaks(vec2 p, float w, float speed, float t, float s) {
	float id = floor(p.x / w);
	float h = hash(id + s);
	float f = fract(p.y * (0.5 + h * 0.5) - t * speed * (0.6 + h) + h * 9.0);
	float across = 1.0 - abs(fract(p.x / w) - 0.5) * 2.0;
	return pow(f, 5.0) * smoothstep(0.25, 0.8, across) * step(0.35, hash(id + s + 5.0));
}

// Soft motes of light drifting up at `speed`; `cell` is their spacing.
float motes(vec2 p, float cell, float speed, float t, float s) {
	vec2 g = vec2(p.x, p.y - t * speed) / cell;
	float col = floor(g.x);
	// Every column runs at its own height, so the motes do not rise in rows.
	g.y += hash(col + s) * 7.0;
	vec2 id = floor(g);
	vec2 f = fract(g) - 0.5;
	float h = hash(id.x * 13.1 + id.y * 7.7 + s);
	if (h < 0.62) {
		return 0.0;
	}
	vec2 c = vec2(hash(h * 31.0) - 0.5, hash(h * 57.0) - 0.5) * 0.5;
	c.x += sin(t * 1.1 + h * 40.0) * 0.08;
	vec2 d = f - c;
	float twinkle = 0.65 + 0.35 * sin(t * 2.0 + h * 50.0);
	return exp(-dot(d, d) / 0.011) * twinkle;
}

// A chain lying along the x axis: links as beads on a bar. Returns (body, outline).
vec2 chain(vec2 r, float t) {
	float w = 0.04;
	float bead = 0.75 + 0.25 * cos((r.x - t * 0.05) / 0.115 * 6.28318);
	float d = abs(r.y) - w * bead;
	return vec2(smoothstep(0.006, -0.006, d), smoothstep(0.03, 0.006, d));
}

void fragment() {
	vec2 p = (UV - 0.5) * quad_size;
	p.y = -p.y;
	vec2 hc = card_size * 0.5;
	vec2 q = abs(p) - hc + radius;
	float sd = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
	float mask = smoothstep(0.0, -0.012, sd);
	float rim = exp(-abs(sd) * 26.0);
	float t = TIME + seed;
	vec3 col = vec3(0.0);
	float a = 0.0;

	// ── weaken: first, it greys the card under everything else.
	if (g2.x > 0.001) {
		float k = g2.x;
		over(col, a, vec3(0.3, 0.28, 0.36), mask * k * 0.38);
		float s = streaks(vec2(p.x, -p.y), 0.085, 0.45, t, seed);
		over(col, a, vec3(0.6, 0.55, 0.8) * 1.2, s * mask * k * 0.85);
		over(col, a, vec3(0.5, 0.45, 0.7), rim * k * 0.5);
	}

	// ── spent
	if (g3.x > 0.001) {
		float k = g3.x;
		over(col, a, vec3(0.16, 0.19, 0.24), mask * k * 0.4);
		float r = length(p);
		float ang = atan(p.x, p.y);
		float sweep = fract((ang / 6.28318) - t * 0.25);
		float ring = smoothstep(0.03, 0.0, abs(r - 0.34));
		float dial = smoothstep(0.34, 0.3, r) * pow(sweep, 3.0) * 0.6;
		over(col, a, vec3(0.75, 0.85, 1.0) * 1.3, (ring * (0.35 + 0.65 * sweep) + dial) * k);
		over(col, a, vec3(0.6, 0.7, 0.85), rim * k * 0.4);
	}

	// ── blind
	if (g2.y > 0.001) {
		float k = g2.y;
		float n = texture(noise_tex, vec2(p.x * 0.4 + t * 0.06, p.y * 0.4 - t * 0.03)).r;
		float n2 = texture(noise_tex, vec2(p.x * 0.8 - t * 0.09, p.y * 0.8 + 0.4)).r;
		float smoke = smoothstep(0.25, 0.7, n * 0.6 + n2 * 0.4);
		// Thickest over the picture.
		float where = smoothstep(0.85, 0.15, length((p - vec2(0.0, 0.3)) * vec2(1.0, 1.25)));
		over(col, a, vec3(0.01, 0.0, 0.03), mask * k * 0.38);
		over(col, a, mix(vec3(0.02, 0.01, 0.05), vec3(0.14, 0.1, 0.2), smoke), clamp(where * 1.3 * (0.75 + smoke * 0.4), 0.0, 0.95) * smoothstep(0.1, -0.02, sd) * k);
	}

	// ── veil
	if (g1.y > 0.001) {
		float k = g1.y;
		float n = texture(noise_tex, vec2(p.x * 0.3 + t * 0.09, p.y * 0.3)).r;
		float n2 = texture(noise_tex, vec2(p.x * 0.6 - t * 0.13, p.y * 0.6 + t * 0.04)).r;
		float mist = smoothstep(0.2, 0.75, n * 0.55 + n2 * 0.45);
		over(col, a, mix(vec3(0.7, 0.78, 0.95), vec3(1.0), mist) * 0.92, smoothstep(0.14, -0.06, sd) * k * (0.1 + 0.4 * mist));
		over(col, a, vec3(0.9, 0.95, 1.0) * 1.2, rim * k * 0.4);
	}

	// ── root
	if (g3.y > 0.001) {
		float k = g3.y;
		for (int i = 0; i < 5; i++) {
			float fi = float(i);
			float x0 = (fi - 2.0) * 0.27 + (hash(fi + seed) - 0.5) * 0.1;
			float top = mix(0.55, 1.25, hash(fi + seed + 3.0));
			// Height up the vine, 0 at the foot of the card.
			float h = p.y + hc.y + 0.06;
			float bend = sin(h * 5.5 + fi * 2.1) * 0.075 * smoothstep(0.0, 0.3, h) + sin(t * 1.3 + fi) * 0.012 * h;
			float d = abs(p.x - x0 - bend);
			float w = 0.034 * smoothstep(top, top * 0.2, h) + 0.004;
			float live = step(0.0, h) * step(h, top);
			// A leaf every so often, to either side.
			float lh = fract(h / 0.24 + fi * 0.37) - 0.5;
			float sidev = (mod(floor(h / 0.24 + fi * 0.37), 2.0) * 2.0 - 1.0);
			vec2 lp = vec2((p.x - x0 - bend) * sidev - 0.055, lh * 0.24);
			float leaf = smoothstep(0.0, -0.008, length(lp * vec2(1.0, 1.9)) - 0.04) * step(0.1, h) * step(h, top - 0.05);
			over(col, a, vec3(0.03, 0.12, 0.04), smoothstep(w + 0.02, w + 0.006, d) * live * k);
			over(col, a, mix(vec3(0.2, 0.5, 0.15), vec3(0.5, 0.95, 0.35), smoothstep(w, 0.0, d)) * 1.2, smoothstep(w, w - 0.008, d) * live * k);
			over(col, a, vec3(0.45, 0.9, 0.3) * 1.25, leaf * k);
		}
		over(col, a, vec3(0.4, 0.9, 0.3) * 1.3, rim * k * 0.45 * smoothstep(0.2, -0.6, p.y));
	}

	// ── armour
	if (g1.z > 0.001) {
		float k = g1.z;
		vec2 c = hc - abs(p);
		// An L on each corner: a band along the edge that stops short of the middle.
		float band = smoothstep(0.035, 0.02, sd) * smoothstep(-0.085, -0.07, sd);
		float corner = smoothstep(0.42, 0.38, max(c.x, c.y));
		float sheen = 0.5 + 0.5 * sin((p.x + p.y) * 6.0 - t * 3.0);
		vec3 steel = mix(vec3(0.42, 0.5, 0.66), vec3(0.95, 0.98, 1.0), pow(sheen, 4.0));
		over(col, a, vec3(0.05, 0.07, 0.12), smoothstep(0.06, 0.035, sd) * smoothstep(-0.11, -0.085, sd) * corner * k);
		over(col, a, steel * 1.3, band * corner * k);
		over(col, a, vec3(0.7, 0.82, 1.0) * 1.3, rim * k * (0.3 + 0.15 * sin(t * 2.0)));
	}

	// ── shield
	if (g1.x > 0.001) {
		float k = g1.x;
		float e = hex_edge(p / 0.17);
		float lines = smoothstep(0.07, 0.0, e);
		float sheen = smoothstep(0.35, 0.0, abs(fract((p.x + p.y) * 0.3 - t * 0.35) - 0.5) - 0.02);
		float dome = smoothstep(0.07, 0.0, sd);
		float edge = exp(-abs(sd - 0.05) * 30.0);
		vec3 sc = vec3(0.4, 0.82, 1.0);
		over(col, a, sc * 0.9, dome * k * 0.12);
		over(col, a, mix(sc, vec3(1.0), sheen * 0.7) * 1.7, dome * k * lines * (0.3 + 0.6 * sheen));
		over(col, a, mix(sc, vec3(1.0), 0.4) * 1.9, edge * k * (0.75 + 0.2 * sin(t * 2.4)));
	}

	// ── bond
	if (g3.z > 0.001) {
		float k = g3.z;
		float r = length(p * vec2(1.0, 0.8));
		// Two beats close together, then a rest.
		float ph = fract(t * 0.75);
		float beat = max(exp(-ph * 9.0), exp(-abs(ph - 0.22) * 12.0) * 0.7);
		float rings = 0.0;
		for (int i = 0; i < 2; i++) {
			float fr = fract(t * 0.75 - float(i) * 0.22) * 1.0;
			rings += smoothstep(0.05, 0.0, abs(r - fr)) * (1.0 - fr);
		}
		vec3 bc = vec3(0.95, 0.08, 0.22);
		over(col, a, bc * 0.8, mask * k * (0.1 + 0.16 * beat));
		over(col, a, bc * 1.8, rings * mask * k * 0.8);
		over(col, a, mix(bc, vec3(1.0, 0.5, 0.6), beat) * 1.8, rim * k * (0.45 + 0.5 * beat));
	}

	// ── attune
	if (g3.w > 0.001) {
		float k = g3.w;
		float hue = fract(atan(p.y, p.x) / 6.28318 + t * 0.22);
		vec3 rb = clamp(abs(mod(hue * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
		float glint = smoothstep(0.3, 0.0, abs(fract((p.x - p.y) * 0.35 + t * 0.3) - 0.5));
		over(col, a, mix(rb, vec3(1.0), 0.25) * 1.2, mask * k * glint * 0.2);
		over(col, a, mix(rb, vec3(1.0), 0.2) * 1.9, exp(-abs(sd) * 17.0) * k * 0.9);
	}

	// ── power
	if (g1.w > 0.001) {
		float k = g1.w;
		vec3 pc = vec3(1.0, 0.72, 0.2);
		float breathe = 0.5 + 0.5 * sin(t * 1.6);
		// A halo outside the card that swells and settles slowly.
		float halo = exp(-max(sd, 0.0) * 10.0) * smoothstep(-0.03, 0.0, sd);
		over(col, a, pc * 1.5, halo * k * (0.25 + 0.2 * breathe));
		over(col, a, mix(pc, vec3(1.0, 0.95, 0.7), 0.35 * breathe) * 1.8, exp(-abs(sd) * 22.0) * k * (0.6 + 0.2 * breathe));
		// A few motes drifting up along the edge and just outside it.
		float where = smoothstep(-0.2, -0.02, sd) * smoothstep(0.3, 0.06, sd);
		float m = motes(p, 0.2, 0.16, t, seed) + motes(p + 0.37, 0.14, 0.24, t, seed + 4.0) * 0.7;
		over(col, a, vec3(1.0, 0.93, 0.6) * 2.0, m * where * k);
	}

	// ── seal: one chain across the attacks, a lock in its middle.
	if (g2.w > 0.001) {
		float k = g2.w;
		vec2 r = p - vec2(0.0, -0.36);
		vec2 ch = chain(r, t);
		float span = smoothstep(hc.x + 0.03, hc.x - 0.01, abs(p.x));
		over(col, a, vec3(0.12, 0.0, 0.0), ch.y * span * k);
		over(col, a, vec3(1.0, 0.25, 0.18) * 1.5, ch.x * span * k);
		vec2 b = abs(r - vec2(0.0, -0.02)) - vec2(0.085, 0.07);
		float body = length(max(b, 0.0)) + min(max(b.x, b.y), 0.0) - 0.02;
		float shackle = abs(length((r - vec2(0.0, 0.07)) * vec2(1.0, 0.85)) - 0.065) - 0.018;
		shackle = max(shackle, -(r.y - 0.05));
		float lock = min(body, shackle);
		over(col, a, vec3(0.12, 0.0, 0.0), smoothstep(0.03, 0.012, lock) * k);
		over(col, a, vec3(1.0, 0.75, 0.3) * 1.5, smoothstep(0.006, -0.006, lock) * k);
		over(col, a, vec3(0.2, 0.05, 0.0), smoothstep(0.022, 0.014, length(r - vec2(0.0, -0.02))) * k);
		over(col, a, vec3(1.0, 0.2, 0.15) * 1.5, rim * k * 0.4);
	}

	// ── disarm: two chains crossed corner to corner.
	if (g2.z > 0.001) {
		float k = g2.z;
		float ang = atan(card_size.y, card_size.x);
		for (int i = 0; i < 2; i++) {
			float s = i == 0 ? 1.0 : -1.0;
			vec2 r = vec2(cos(ang) * p.x + s * sin(ang) * p.y, -s * sin(ang) * p.x + cos(ang) * p.y);
			vec2 ch = chain(r, t * s);
			float span = smoothstep(0.03, -0.01, sd);
			over(col, a, vec3(0.12, 0.0, 0.0), ch.y * span * k);
			over(col, a, vec3(1.0, 0.25, 0.18) * 1.5, ch.x * span * k);
		}
		over(col, a, vec3(1.0, 0.2, 0.15) * 1.6, rim * k * (0.5 + 0.2 * sin(t * 3.0)));
	}

	vec2 e = quad_size * 0.5 - abs(p);
	a *= smoothstep(0.0, 0.12, min(e.x, e.y));
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 1.0);
}
