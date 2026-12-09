// TCG foil finishes over a card face: the looks shared by the concept lab's 3D card
// (tools/concept_lab/foil.gdshader) and the interface's flat cards (shaders/foil_ui.gdshader).
// Everything moves with the angle the card is seen from, worked out in the card's own
// space. A finish is built from layers, as printed cards are: a foil pattern laid on part
// of the face (mask), a foil name, a raised (embossed) surface and a watermark in the text
// box; moving light only a digital card can have; and magic crests.
//
// foil_shade(uv, mpos, cam_m, time): the colour at `uv` on the face; `mpos` is that point
// on the card (card units, centred, y up) and `cam_m` the eye in the same space. What is
// brighter than white is left over 1, for a bloom.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
// 0 none, 1 rainbow holo, 2 cosmos, 3 gold etch, 4 glitter, 5 cracked ice, 6 prism lines,
// 7 sheen, 8 starlight, 9 tinsel, 10 crosshatch, 11 surge, 12 halo, 13 ghost, 14 mosaic,
// 15 prismatic.
uniform int foil = 1;
// 0 whole card, 1 art only, 2 everything but the art (reverse holo), 3 bright parts,
// 4 everything but the text box, 5 cold foil (only the lines and edges of the frame),
// 6 the frame alone (neither the art nor the text box).
uniform int mask = 1;
// Parts of the face, in UV: position, size. A text box of size 0 means the card has none.
uniform vec4 art_rect = vec4(0.047, 0.103, 0.906, 0.573);
uniform vec4 name_rect = vec4(0.23, 0.025, 0.53, 0.067);
uniform vec4 text_rect = vec4(0.0);
// The picture of the creature an Ascended one ascends from, laid over the art's top left:
// part of the frame, in front of the art window, so the art's depth leaves it be. Size 0: none.
uniform vec4 inset_rect = vec4(0.0);
// 0 none, 1 silver, 2 gold, 3 rainbow.
uniform int name_foil = 0;
// The name is dark ink on a pale plate (a Tactic), not pale on dark.
uniform bool dark_ink = false;
// How strongly the print stands up off the card, and where: 0 the art, 1 the whole card.
uniform float emboss : hint_range(0.0, 1.0) = 0.0;
uniform int emboss_where = 0;
uniform bool watermark = false;
// Real foil under thin ink: the print turns into a mirror, dull off the light and flaring
// when the card meets it.
uniform float foil_metal : hint_range(0.0, 1.0) = 0.0;
// How far the art sits behind the card, seen through the frame as through a window.
uniform float depth : hint_range(0.0, 1.0) = 0.0;
// Moving looks only a digital card can have.
uniform bool sweep = false;
uniform bool sparkle = false;
uniform bool aurora = false;
uniform bool live_frame = false;
uniform bool rim = false;
// The card's element colour, for the living frame.
uniform vec3 elem_col : source_color = vec3(1.0, 0.5, 0.2);
// Magic crests: a magic circle behind the creature (or a hidden sigil, seen only when the
// card is tilted), the element's crest stamped in the text box, runes engraved round the
// frame and runes floating up through the art.
uniform bool circle = false;
uniform bool circle_hidden = false;
uniform bool elem_crest = false;
uniform bool rune_band = false;
uniform bool rune_float = false;
// The crests turn and the runes run (a digital card).
uniform bool crest_spin = false;
uniform vec3 crest_col : source_color = vec3(1.0, 0.8, 0.4);
uniform bool crest_rainbow = false;
// The circle's star: how many points, and how many points each line skips.
uniform int crest_points = 6;
uniform int crest_step = 2;
// The element's emblem, whose outline is the crest.
uniform sampler2D crest_tex : filter_linear_mipmap, repeat_disable;
uniform float strength : hint_range(0.0, 2.0) = 1.0;
uniform float glare : hint_range(0.0, 2.0) = 0.6;
uniform float scale : hint_range(0.25, 4.0) = 1.0;
// Drawn flat, with no bloom to soften it (the interface): the living frame glows evenly
// instead of breaking into bright flames.
uniform bool flat_view = false;

const vec2 CARD = vec2(1.26, 1.76);
const vec2 TEXEL = vec2(1.0 / 512.0, 1.0 / 716.0);

vec3 hue(float h) {
	return clamp(abs(fract(h + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

vec2 hash2(vec2 p) {
	return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453);
}

float lum(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

vec3 screen(vec3 a, vec3 b) {
	return 1.0 - (1.0 - a) * (1.0 - clamp(b, 0.0, 1.0));
}

float in_rect(vec2 uv, vec4 r) {
	return step(r.x, uv.x) * step(r.y, uv.y) * step(uv.x, r.x + r.z) * step(uv.y, r.y + r.w);
}

// Fine lines (w counts them) that fade to an even shimmer where they are finer than the
// screen can show, instead of breaking into moiré.
float lines(float w, float sharp) {
	float l = pow(0.5 + 0.5 * cos(w * TAU), sharp);
	return mix(l, 0.4, smoothstep(0.2, 0.5, fwidth(w)));
}

// The print's brightness slope, which the raised surface and the cold foil read.
vec2 slope(vec2 uv) {
	vec2 o = TEXEL * 2.5;
	float hl = lum(texture(albedo_tex, uv - vec2(o.x, 0.0)).rgb);
	float hr = lum(texture(albedo_tex, uv + vec2(o.x, 0.0)).rgb);
	float hu = lum(texture(albedo_tex, uv - vec2(0.0, o.y)).rgb);
	float hd = lum(texture(albedo_tex, uv + vec2(0.0, o.y)).rgb);
	return vec2(hr - hl, hd - hu);
}

// Each tile or shard of a faceted finish faces its own way (fn) and lights up when the card
// is turned to meet it.
float facet(vec2 t, vec2 fn) {
	return clamp(1.0 - length(t * 2.6 - fn) * 0.75, 0.0, 1.0);
}

float seg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}

// How far f (0 to 1 across the glyph's cell) is from the strokes of rune number `seed`.
// A rune is a few strokes between the points of a 3 by 4 grid, most with an upright spine.
float rune(vec2 f, float seed) {
	vec2 g = (f - vec2(0.2, 0.12)) / vec2(0.6, 0.76);
	float d = 9.0;
	if (hash(vec2(seed, 9.1)) > 0.35) {
		float x = floor(hash(vec2(seed, 4.4)) * 3.0) * 0.5;
		d = seg(g, vec2(x, 0.0), vec2(x, 1.0));
	}
	for (int i = 0; i < 3; i++) {
		vec2 a = floor(hash2(vec2(seed, float(i) * 3.7)) * vec2(3.0, 4.0)) / vec2(2.0, 3.0);
		vec2 b = clamp(a + (floor(hash2(vec2(seed * 1.31, float(i) * 5.1)) * 3.0) - 1.0) / vec2(2.0, 3.0), 0.0, 1.0);
		if (distance(a, b) > 0.01) {
			d = min(d, seg(g, a, b));
		}
	}
	return d * 0.65;
}

// A thin glowing line where `d` is near 0: its core and a soft halo round it.
vec2 glow_line(float d, float w) {
	float aa = max(fwidth(d), 0.0005);
	return vec2(smoothstep(w + aa, w - aa, d), smoothstep(w * 7.0, 0.0, d));
}

// A magic circle of radius R round the point d away from its centre: a double outer ring
// with ticks, a band of runes, a star of crest_points points with a small ring at each
// point, and an inner ring. Returns the line (x) and its halo (y).
vec2 magic_circle(vec2 d, float R, float rot) {
	float r = length(d);
	if (r > R * 1.15) {
		return vec2(0.0);
	}
	float w = R * 0.008;
	float dist = min(abs(r - R), abs(r - R * 0.95));
	dist = min(dist, min(abs(r - R * 0.74), abs(r - R * 0.69)));
	dist = min(dist, abs(r - R * 0.22));
	// Ticks between the outer rings.
	float a = atan(d.y, d.x) + rot;
	float ta = fract(a / TAU * 72.0);
	if (r < R * 0.995 && r > R * 0.955) {
		dist = min(dist, abs(ta - 0.5) / 72.0 * TAU * r);
	}
	// The runes, in their band.
	float u = (a / TAU + 0.5) * 28.0;
	float v = (r - R * 0.75) / (R * 0.19);
	if (v > 0.0 && v < 1.0) {
		dist = min(dist, rune(vec2(fract(u), 1.0 - v), floor(u) + 13.0) * R * 0.19);
	}
	// The star, turning the other way, with a ring at each point.
	float sr = R * 0.69;
	for (int k = 0; k < crest_points; k++) {
		float t0 = float(k) * TAU / float(crest_points) + rot * 0.6;
		float t1 = float(k + crest_step) * TAU / float(crest_points) + rot * 0.6;
		vec2 va = sr * vec2(sin(t0), cos(t0));
		vec2 vb = sr * vec2(sin(t1), cos(t1));
		dist = min(dist, seg(d, va, vb));
		dist = min(dist, abs(length(d - va) - R * 0.05));
	}
	return glow_line(dist, w);
}

vec3 pattern(vec3 base, vec2 p, vec2 t, vec2 uv, float k) {
	float l = lum(base);
	// Foil shows less through dark ink, as a printed holo does.
	float ink = 0.3 + 0.7 * l;
	vec3 col = base;
	if (foil == 1) {
		// Rainbow holo: soft rainbow bands sweep across as the card turns.
		float h = (p.x + p.y) * 2.4 * scale + t.x * 3.0 - t.y * 2.2;
		vec3 rb = mix(hue(h), vec3(1.0), 0.3);
		col = screen(base, rb * 0.5 * k * ink);
		col *= mix(vec3(1.0), rb * 1.25, 0.18 * k);
	} else if (foil == 2) {
		// Cosmos: a nebula that shifts colour and two layers of twinkling stars.
		float n = texture(noise_tex, p * 0.9 * scale + t * 0.12).r;
		vec3 neb = hue(n * 1.6 + t.x * 1.4 + t.y * 0.9) * smoothstep(0.3, 0.8, n);
		col = screen(base, neb * 0.75 * k * ink);
		for (int layer = 0; layer < 2; layer++) {
			float g = layer == 0 ? 38.0 : 15.0;
			vec2 q = p * g * scale;
			vec2 id = floor(q) + float(layer) * 17.0;
			float r = hash(id);
			if (r > 0.8) {
				vec2 d = fract(q) - (0.2 + 0.6 * hash2(id));
				float tw = pow(0.5 + 0.5 * sin(r * 90.0 + t.x * 28.0 + t.y * 21.0), 5.0);
				float dot_ = smoothstep(0.14, 0.0, length(d));
				float cross_ = layer == 1 ? smoothstep(0.04, 0.0, min(abs(d.x), abs(d.y))) * smoothstep(0.45, 0.0, length(d)) : 0.0;
				col += vec3(0.9, 0.95, 1.2) * (dot_ + cross_ * 0.8) * tw * k * (r - 0.8) * 6.0;
			}
		}
	} else if (foil == 3) {
		// Gold etch: the print turns to gold leaf, brushed, with a sheen that rolls across.
		vec3 gold = vec3(1.0, 0.77, 0.36);
		float brush = 0.92 + 0.08 * hash(vec2(floor(p.y * 700.0), 3.0));
		vec3 metal = gold * (0.22 + 1.05 * l) * brush;
		float band = p.x * 0.8 + p.y * 0.55 + t.x * 3.2 - t.y * 2.2;
		float sh = pow(0.5 + 0.5 * cos(band * TAU * 0.7 * scale), 14.0);
		col = mix(base, metal, clamp(0.7 * k, 0.0, 1.0)) + gold * sh * 0.75 * k;
	} else if (foil == 4) {
		// Glitter: each flake has its own tilt and flashes when the card meets it.
		vec2 q = p * 70.0 * scale;
		vec2 id = floor(q);
		vec2 o = 0.3 + 0.4 * hash2(id);
		vec2 fn = hash2(id + 7.3) * 2.0 - 1.0;
		float flake = 0.12 + smoothstep(0.5, 1.0, 1.0 - length(t * 3.2 - fn)) * 1.6;
		float shape = smoothstep(0.38, 0.05, length(fract(q) - o));
		vec3 fc = mix(vec3(1.0), hue(hash(id + 3.1) + t.x), 0.6);
		col = screen(base, vec3(0.05) * k);
		col += fc * flake * shape * 1.6 * k;
	} else if (foil == 5) {
		// Cracked ice: shards that each catch the light at their own angle.
		vec2 q = p * 7.0 * scale;
		vec2 cell = floor(q);
		float d1 = 9.0, d2 = 9.0;
		vec2 best = vec2(0.0);
		for (int y = -1; y <= 1; y++) {
			for (int x = -1; x <= 1; x++) {
				vec2 c = cell + vec2(float(x), float(y));
				float d = length(q - c - hash2(c));
				if (d < d1) {
					d2 = d1;
					d1 = d;
					best = c;
				} else if (d < d2) {
					d2 = d;
				}
			}
		}
		float b = facet(t, hash2(best + 5.7) * 2.0 - 1.0);
		vec3 c = mix(hue(hash(best) + t.x + t.y * 0.7), vec3(1.0), 0.25) * (0.1 + b);
		col = base * mix(1.0, 0.8 + 0.35 * b, clamp(k, 0.0, 1.0));
		col = screen(col, c * 0.65 * k * ink);
		col += vec3(0.85, 0.93, 1.0) * smoothstep(0.06, 0.0, d2 - d1) * (0.25 + 0.7 * b) * k;
	} else if (foil == 6) {
		// Prism lines: fine diagonal lines that split the light into a rainbow.
		float s = p.x - p.y * 0.35;
		vec3 c = hue(p.y * 1.4 + s * 0.8 + t.x * 3.0 + t.y * 1.2);
		col = screen(base, c * lines(s * 170.0 * scale, 2.0) * 0.55 * k * ink);
	} else if (foil == 7) {
		// Sheen: a smooth mirror shine, one broad pale band gliding across.
		float band = p.x * 0.9 + p.y * 0.5 - (t.x * 1.8 - t.y * 1.4) - 0.6;
		float s = exp(-band * band * 14.0 / (scale * scale));
		vec3 c = mix(vec3(1.0), hue(band * 1.5 + 0.3), 0.45);
		col = screen(base, vec3(0.06) * k);
		col = screen(col, c * s * 0.8 * k);
	} else if (foil == 8) {
		// Starlight: starbursts of every size over a faint rainbow haze.
		col = screen(base, hue((p.x + p.y) * 1.2 + t.x * 2.0) * 0.12 * k * ink);
		vec2 q = p * 11.0 * scale;
		vec2 id = floor(q);
		float r = hash(id);
		vec2 d = fract(q) - (0.3 + 0.4 * hash2(id));
		float sz = 0.1 + 0.2 * r;
		float a = atan(d.y, d.x);
		float rays = pow(abs(cos(a * 2.0 + r * 6.0)), 24.0) + 0.5 * pow(abs(cos(a * 2.0 + r * 6.0 + 0.785)), 40.0);
		float burst = rays * smoothstep(sz, 0.0, length(d)) + smoothstep(sz * 0.3, 0.0, length(d));
		float tw = 0.3 + 0.7 * pow(0.5 + 0.5 * sin(r * 40.0 + t.x * 14.0 - t.y * 11.0), 3.0);
		vec3 c = mix(vec3(1.0), hue(r + t.x * 2.0 + p.y), 0.55);
		col = screen(col, c * burst * tw * 1.1 * k);
	} else if (foil == 9) {
		// Tinsel: wavy streaks, each flashing a colour at its own angle.
		float w = p.x * 26.0 * scale + sin(p.y * 16.0 * scale + p.x * 7.0) * 1.3;
		float id = floor(w);
		float streak = pow(smoothstep(0.5, 0.0, abs(fract(w) - 0.5)), 2.0);
		float facing = 0.25 + 0.75 * pow(0.5 + 0.5 * sin(hash(vec2(id, 1.0)) * 30.0 + t.x * 9.0 + t.y * 6.0), 2.0);
		vec3 c = hue(p.y * 0.8 + id * 0.07 + t.x * 2.5 + t.y * 1.5);
		col = screen(base, c * streak * facing * 0.9 * k * ink);
	} else if (foil == 10) {
		// Crosshatch: two sets of diagonal lines in a rainbow that slides as the card turns.
		float g = max(lines((p.x + p.y) * 55.0 * scale, 4.0), lines((p.x - p.y) * 55.0 * scale, 4.0));
		vec3 c = mix(hue((p.x + p.y) * 1.5 + t.x * 3.0 - t.y * 2.0), vec3(1.0), 0.2);
		col = screen(base, c * g * 0.55 * k * ink);
	} else if (foil == 11) {
		// Surge: waves of energy rolling across the card.
		float y = p.y * 4.0 * scale + sin(p.x * 5.0 * scale + t.x * 4.0) * 0.35 + sin(p.x * 13.0 * scale - t.y * 3.0) * 0.12;
		float f = fract(y + t.y * 1.5 - t.x * 0.8);
		float wave = pow(smoothstep(0.0, 0.85, f) * smoothstep(1.0, 0.88, f), 3.0);
		vec3 c = mix(hue(y * 0.25 + t.x), vec3(1.0), 0.2);
		col = screen(base, c * wave * 1.1 * k * ink);
	} else if (foil == 12) {
		// Halo: rings that swirl out from the middle of the card.
		vec2 d = p - vec2(0.358, 0.4);
		float r = length(d);
		float n = texture(noise_tex, p * 0.6).r;
		float sw = r * 34.0 * scale - atan(d.y, d.x) * 2.0 + n * 5.0 + t.x * 6.0 + t.y * 4.0;
		float g = lines(sw / TAU, 6.0);
		vec3 c = mix(vec3(1.0, 0.95, 0.85), hue(r * 2.0 + t.x), 0.4);
		float ring = exp(-pow((r - 0.3 - t.y * 0.3) * 6.0, 2.0));
		col = screen(base, c * (g * 0.8 + ring * 0.5) * k * ink);
	} else if (foil == 13) {
		// Ghost: the picture turns pale silver, its outlines glowing like a hologram.
		vec3 silver = vec3(0.82, 0.86, 0.93) * (0.35 + 0.75 * l);
		float edge = clamp(length(slope(uv)) * 4.0, 0.0, 1.0);
		vec3 holo = mix(hue(l * 1.5 + t.x * 2.0 + t.y * 1.5), vec3(1.0), 0.3);
		col = mix(base, silver, clamp(0.75 * k, 0.0, 1.0));
		col = screen(col, holo * (0.15 + edge * 0.8) * k);
	} else if (foil == 14) {
		// Mosaic: square tiles, each lit at its own angle, with dark seams.
		vec2 q = p * 18.0 * scale;
		vec2 id = floor(q);
		vec2 f = fract(q);
		float b = facet(t, hash2(id) * 2.0 - 1.0);
		vec3 c = mix(hue(hash(id) * 0.3 + t.x + p.y), vec3(1.0), 0.3) * (0.1 + b);
		col = base * mix(1.0, 0.85 + 0.3 * b, clamp(k, 0.0, 1.0));
		col = screen(col, c * 0.55 * k * ink);
		float seam = smoothstep(0.06, 0.0, min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)));
		col = mix(col, col * 0.7, seam * clamp(k, 0.0, 1.0) * 0.6);
	} else if (foil == 15) {
		// Prismatic: a vivid, fully saturated rainbow flooding the print, with fine glints.
		float n = texture(noise_tex, p * 0.5).r;
		float h = (p.x * 1.2 + p.y * 0.8) * 3.0 * scale + t.x * 4.0 - t.y * 3.0 + n * 1.5;
		vec3 rb = hue(h);
		col = mix(base, base * (0.5 + rb * 1.6), clamp(0.6 * k, 0.0, 1.0) * ink);
		col = screen(col, rb * 0.3 * k * ink);
		vec2 q = floor(p * 120.0 * scale);
		float g = step(0.93, hash(q)) * pow(0.5 + 0.5 * sin(hash(q + 1.0) * 50.0 + t.x * 30.0 + t.y * 25.0), 8.0);
		col += vec3(1.2) * g * k;
	}
	return col;
}

vec3 foil_shade(vec2 uv_in, vec3 mpos, vec3 cam_m, float time) {
	vec2 uv = uv_in;
	// Which way the card is seen from: (0, 0) head on; about 0.4 at a strong tilt.
	vec3 v = normalize(cam_m - mpos);
	vec2 t = v.xy;
	// The face in units of its height, so patterns are not stretched.
	const float ASPECT = CARD.x / CARD.y;
	vec2 p = vec2(uv.x * ASPECT, uv.y);
	float in_art = in_rect(uv, art_rect);
	float in_text = text_rect.z > 0.0 ? in_rect(uv, text_rect) : 0.0;
	// On the ascend-from picture (its backing has 9px corners on the 716px face).
	float in_inset = 0.0;
	if (inset_rect.z > 0.0) {
		vec2 ih = vec2(inset_rect.z * ASPECT, inset_rect.w) * 0.5;
		vec2 iq = abs(p - vec2(inset_rect.x * ASPECT, inset_rect.y) - ih) - (ih - 9.0 / 716.0);
		in_inset = step(length(max(iq, 0.0)) + min(max(iq.x, iq.y), 0.0) - 9.0 / 716.0, 0.0);
	}
	// The art window, less that picture: what lies back in depth.
	float in_win = in_art * (1.0 - in_inset);
	// The art seen through the frame as through a window: drawn a little larger, and
	// shifted by the angle as a picture further back would be. The foil pattern floats
	// at its own depth in front of it, so the two slide apart.
	vec2 suv = uv;
	vec2 pp = p;
	if (depth > 0.0 && in_win > 0.0) {
		float z = 1.0 + 0.14 * depth;
		vec2 ac = art_rect.xy + art_rect.zw * 0.5;
		vec2 room = art_rect.zw * (1.0 - 1.0 / z) * 0.5;
		vec2 off = clamp(vec2(-t.x, t.y) / max(v.z, 0.5) * room * 2.2, -room, room);
		suv = ac + (uv - ac) / z + off;
		// The art behind the picture was never printed: where the shifted art would show
		// the picture, show the art mirrored past its nearer edge instead.
		if (inset_rect.z > 0.0 && in_rect(suv, inset_rect) > 0.0) {
			vec2 past = inset_rect.xy + inset_rect.zw - suv;
			if (past.x * ASPECT < past.y) {
				suv.x += 2.0 * past.x;
			} else {
				suv.y += 2.0 * past.y;
			}
		}
		pp = p + vec2(t.x, -t.y) * 0.12 * depth;
	}
	vec3 base = texture(albedo_tex, suv).rgb;
	float l = lum(base);
	vec2 sl = slope(suv);
	// How far inside the card's rounded edge, and how far from the art window's edge.
	vec2 hc = vec2(ASPECT, 1.0) * 0.5;
	vec2 eq = abs(p - hc) - (hc - 0.048);
	float edge_d = -(length(max(eq, 0.0)) + min(max(eq.x, eq.y), 0.0) - 0.048);
	vec2 ah = vec2(art_rect.z * ASPECT, art_rect.w) * 0.5;
	vec2 aq = abs(p - vec2(art_rect.x * ASPECT, art_rect.y) - ah) - ah;
	float art_d = abs(length(max(aq, 0.0)) + min(max(aq.x, aq.y), 0.0));

	// The foil pattern, on its part of the card.
	vec3 col = pattern(base, pp, t, suv, strength);
	float m = 1.0;
	if (mask == 1) {
		m = in_art;
	} else if (mask == 2) {
		m = 1.0 - in_art;
	} else if (mask == 3) {
		m = smoothstep(0.35, 0.75, l);
	} else if (mask == 4) {
		m = 1.0 - in_text;
	} else if (mask == 5) {
		m = (1.0 - in_art) * (1.0 - in_text) * smoothstep(0.06, 0.2, length(sl));
	} else if (mask == 6) {
		m = (1.0 - in_art) * (1.0 - in_text);
	}
	col = mix(base, col, m);

	// Foil under the ink: flaring past white when the card meets the light (the bloom picks
	// that up). The light is a broad studio strip above the camera. Off the light the print
	// keeps its printed colours, never dulled: a card held up in the hand misses the strip
	// and would go dark. Never on the art (nor the ascend-from picture) either.
	if (foil_metal > 0.0) {
		vec3 r = vec3(-v.x, -v.y, v.z);
		// A strip of light high above the camera and a smaller one off to the side: head
		// on, only the top of the card catches it; tilted, it sweeps over the face.
		float strip = exp(-pow((r.y - 0.22 + r.x * 0.35) * 8.0, 2.0)) + 0.5 * exp(-pow((r.x - 0.3) * 9.0, 2.0));
		vec3 hue_tint = mix(vec3(1.0), hue(p.x * 1.5 + p.y + r.x * 3.0 - r.y * 2.0), 0.35);
		vec3 shone = col * (1.0 + 1.1 * strip * hue_tint * (0.85 + 0.15 * l));
		col = mix(col, shone, foil_metal * m * (1.0 - max(in_art, in_inset)));
	}

	// The name in foil: silver, gold or rainbow, with a shine rolling along it.
	if (name_foil > 0) {
		// Only on the plate, rim and all, inside its rounded corners (CardFace: 12px on the
		// 716px face), so the corners of name_rect, out on the frame, stay as printed.
		const float PX = 1.0 / 716.0;
		vec2 nh = vec2(name_rect.z * ASPECT, name_rect.w) * 0.5;
		vec2 nq = abs(p - vec2(name_rect.x * ASPECT, name_rect.y) - nh) - (nh - 12.0 * PX);
		float plate_d = length(max(nq, 0.0)) + min(max(nq.x, nq.y), 0.0) - 11.0 * PX;
		float in_plate = smoothstep(PX, -PX, plate_d);
		float letters = in_plate * (dark_ink ? smoothstep(0.5, 0.25, l) : smoothstep(0.45, 0.75, l));
		float band = pow(0.5 + 0.5 * cos((p.x * 2.5 + t.x * 4.0 - t.y * 3.0) * TAU * 0.5), 6.0);
		vec3 metal = vec3(0.86, 0.89, 0.96);
		if (name_foil == 2) {
			metal = vec3(1.0, 0.78, 0.36);
		} else if (name_foil == 3) {
			metal = mix(hue(p.x * 3.0 + t.x * 3.0 - t.y * 2.0), vec3(1.0), 0.3);
		}
		vec3 shade = metal * (dark_ink ? 0.35 + 0.5 * band : 0.55 + 1.0 * band);
		col = mix(col, shade, letters);
	}

	// A watermark in the text box that only shows as foil: a ring round a four-pointed star.
	if (watermark && in_text > 0.0) {
		vec2 c = vec2((text_rect.x + text_rect.z * 0.5) * CARD.x / CARD.y, text_rect.y + text_rect.w * 0.5);
		vec2 d = p - c;
		float R = min(text_rect.z * CARD.x / CARD.y, text_rect.w) * 0.42;
		float r = length(d);
		float a = atan(d.y, d.x);
		float ring = smoothstep(0.008, 0.0, abs(r - R)) + smoothstep(0.004, 0.0, abs(r - R * 0.88));
		float star = smoothstep(0.004, -0.004, r - R * 0.8 * (0.22 + 0.78 * pow(abs(cos(a * 2.0)), 10.0)));
		float wm = clamp(ring + star * 0.7, 0.0, 1.0);
		float shim = 0.2 + 0.8 * pow(0.5 + 0.5 * sin(t.x * 8.0 + t.y * 6.0 + r * 20.0), 2.0);
		vec3 wc = mix(vec3(1.0, 0.85, 0.5), hue(r * 6.0 + t.x * 2.0), 0.5);
		col = mix(col, col * 0.93, wm);
		col = screen(col, wc * wm * shim * 0.7 * strength);
	}

	// The raised print: lit from a light that moves with the card, with a shine on its tops.
	if (emboss > 0.0) {
		float where = emboss_where == 0 ? in_art : 1.0 - in_text * 0.7;
		vec3 n = normalize(vec3(-sl.x * 2.5, sl.y * 2.5, 1.0));
		vec3 L = normalize(vec3(-0.35 - t.x * 2.0, 0.55 - t.y * 2.0, 0.8));
		// Light and shade on the slopes only: flat print keeps its colour.
		float shade = clamp(dot(n, L) - dot(vec3(0.0, 0.0, 1.0), L), -0.35, 0.35);
		float spec = pow(max(dot(reflect(-L, n), v), 0.0), 24.0);
		float e = emboss * where;
		col *= 1.0 + shade * 1.4 * e;
		col += vec3(1.0, 0.97, 0.9) * spec * 0.25 * e * smoothstep(0.08, 0.3, length(sl));
	}

	// Magic crests.
	float spin = crest_spin ? time : 0.0;
	if (circle && in_win > 0.0) {
		vec2 ah2 = vec2(art_rect.z * ASPECT, art_rect.w) * 0.5;
		vec2 cc = vec2(art_rect.x * ASPECT, art_rect.y) + ah2;
		vec2 d = pp - cc;
		// Small enough that, glow and all, it stays inside the art window however far the
		// card is tilted (the art's depth slides it up to 0.06 * depth across).
		float R = max(min(ah2.x, ah2.y) * 0.82 - 0.06 * depth, 0.04);
		vec2 g = magic_circle(d, R, spin * 0.12);
		vec3 cc_col = crest_rainbow ? mix(hue(atan(d.y, d.x) / TAU + length(d) * 3.0 + t.x * 2.0 - t.y), vec3(1.0), 0.15) : crest_col;
		// Breathing, and brighter where the light catches it.
		float vis = 0.75 + 0.25 * sin(time * (crest_spin ? 1.6 : 0.0)) + 0.4 * pow(max(0.0, 1.0 - length(t - vec2(0.15, -0.2)) * 2.5), 2.0);
		if (circle_hidden) {
			// Printed in ink that only shows at an angle, as a secret mark.
			vis *= smoothstep(0.12, 0.32, length(t));
		}
		col = screen(col, cc_col * g.y * 0.35 * vis);
		col += cc_col * g.x * 1.3 * vis;
	}
	if (elem_crest && in_text > 0.0) {
		// The emblem's outline stamped into the text box: pressed in, catching the light
		// on one side of its edges, with a foil shimmer over it.
		vec2 th = vec2(text_rect.z * ASPECT, text_rect.w) * 0.5;
		vec2 tc = vec2(text_rect.x * ASPECT, text_rect.y) + th;
		float S = min(th.x, th.y) * 1.7;
		vec2 cuv = (p - tc) / S + 0.5;
		if (cuv.x > 0.0 && cuv.y > 0.0 && cuv.x < 1.0 && cuv.y < 1.0) {
			float a = texture(crest_tex, cuv).a;
			float o = 0.012;
			vec2 ds = vec2(texture(crest_tex, cuv + vec2(o, 0.0)).a - texture(crest_tex, cuv - vec2(o, 0.0)).a,
					texture(crest_tex, cuv + vec2(0.0, o)).a - texture(crest_tex, cuv - vec2(0.0, o)).a);
			float lit = dot(ds, normalize(vec2(-0.5 - t.x * 2.0, -0.6 + t.y * 2.0)));
			vec3 ec = crest_rainbow ? hue(cuv.x + cuv.y + t.x * 2.0 - t.y * 1.5) : crest_col;
			float shim = 0.3 + 0.7 * pow(0.5 + 0.5 * sin((cuv.x + cuv.y) * 4.0 + t.x * 9.0 - t.y * 7.0), 3.0);
			col = mix(col, col * mix(vec3(1.0), ec, 0.25) * 0.88, a * 0.7);
			col = screen(col, ec * a * shim * 0.4);
			// The pressed edge: bright where it faces the light, shadowed where it faces away.
			col += vec3(1.0, 0.96, 0.88) * max(lit, 0.0) * 0.8 - vec3(0.25) * max(-lit, 0.0);
		}
	}
	if (rune_band) {
		// Runes engraved in the frame's border, glowing in a slow running pulse.
		float across = (edge_d - 0.0125) / 0.0135;
		if (across > 0.0 && across < 1.0) {
			bool side = min(p.x, ASPECT - p.x) < min(p.y, 1.0 - p.y);
			float along = (side ? p.y : p.x) / 0.0115 + spin * 0.8;
			float dr = rune(vec2(fract(along), across), floor(along) + (side ? 50.0 : 90.0));
			vec2 g = glow_line(dr, 0.07);
			float pulse = 0.45 + 0.55 * pow(0.5 + 0.5 * sin((side ? p.y : p.x) * 9.0 - time * (crest_spin ? 2.0 : 0.0) + t.x * 6.0), 2.0);
			vec3 rc = crest_rainbow ? hue((side ? p.y : p.x) * 2.0 + t.x * 2.0) : crest_col;
			col = mix(col, col * 0.55, g.x * 0.6);
			col += rc * g.x * 1.2 * pulse;
		}
	}
	if (rune_float && in_win > 0.0) {
		// Runes drifting up through the art, fading in and out.
		vec2 q = pp * vec2(11.0, 8.0) + vec2(0.0, spin * 0.25 + time * 0.0);
		vec2 id = floor(q);
		float rr = hash(id + 0.7);
		if (rr > 0.8) {
			float fade = pow(0.5 + 0.5 * sin(time * 1.5 + rr * 40.0), 2.0);
			vec2 g = glow_line(rune(fract(q), rr * 97.0), 0.05);
			vec3 fc = crest_rainbow ? hue(rr * 4.0 + t.x) : crest_col;
			col = screen(col, fc * g.y * 0.25 * fade);
			col += fc * g.x * 1.1 * fade;
		}
	}

	// Moving looks, for a digital card.
	if (aurora) {
		// Ribbons of coloured light drifting over the art.
		float n1 = texture(noise_tex, pp * 0.7 + vec2(time * 0.03, -time * 0.05)).r;
		float n2 = texture(noise_tex, pp * 1.3 - vec2(time * 0.04, time * 0.02)).r;
		float rib = smoothstep(0.09, 0.0, abs(n1 - 0.5 + (n2 - 0.5) * 0.6));
		vec3 ac = mix(hue(n2 * 1.5 + time * 0.05 + t.x), vec3(1.0), 0.2);
		col = screen(col, ac * rib * 0.85 * in_win);
	}
	if (sparkle) {
		// Motes of light rising through the art, swaying and twinkling.
		vec2 q = pp * vec2(16.0, 12.0) + vec2(0.0, time * 0.35);
		vec2 id = floor(q);
		float r = hash(id + 0.5);
		if (r > 0.72) {
			vec2 o = 0.3 + 0.4 * hash2(id + 2.0);
			o.x += sin(time * 1.3 + r * 20.0) * 0.12;
			vec2 d = fract(q) - o;
			float tw = pow(0.5 + 0.5 * sin(time * 5.0 + r * 60.0), 4.0);
			float s = smoothstep(0.08, 0.0, length(d)) + smoothstep(0.025, 0.0, min(abs(d.x), abs(d.y))) * smoothstep(0.3, 0.0, length(d)) * 0.7;
			col += mix(vec3(1.0), hue(r * 3.0), 0.4) * s * tw * 2.4 * in_win;
		}
	}
	if (live_frame) {
		// The element's energy rising round the card's border and the art window.
		float n = texture(noise_tex, vec2(p.x * 2.5, p.y * 1.5 + time * 0.25)).r * texture(noise_tex, p * 4.0 + vec2(time * 0.1, time * 0.45)).r;
		float band = smoothstep(0.045, 0.005, edge_d) + smoothstep(0.014, 0.0, art_d) * 0.8;
		float flame = flat_view ? 0.35 + 0.65 * smoothstep(0.0, 0.5, n) : smoothstep(0.15, 0.45, n);
		col += elem_col * flame * band * (flat_view ? 1.1 : 2.2);
	}
	if (rim) {
		// A rainbow light running round the edge.
		float rr = smoothstep(0.022, 0.0, edge_d);
		col += mix(hue(uv.x + uv.y * 0.6 + t.x * 2.0 - t.y + time * 0.15), vec3(1.0), 0.25) * rr * 1.5;
	}
	if (sweep) {
		// Every few seconds a bright shine passes over the card.
		float ph = fract(time / 3.5) * 2.6 - 0.8;
		float b = p.x * 0.8 + p.y * 0.55 - ph * 1.4;
		col += vec3(1.0, 0.97, 0.9) * exp(-b * b * 90.0) * (0.4 + 0.6 * l) * 1.3;
	}

	// A soft glare where a light just above the camera is mirrored in the card.
	if (foil > 0 || name_foil > 0 || emboss > 0.0 || foil_metal > 0.0) {
		vec2 g = cam_m.xy * 0.55 + vec2(0.0, 0.3);
		vec2 d = (mpos.xy - g) * vec2(1.0, 0.8);
		col += vec3(1.0, 0.98, 0.94) * exp(-dot(d, d) * 3.5) * glare * (0.25 + 0.75 * l) * (0.5 + 0.3 * foil_metal * (1.0 - max(in_art, in_inset))) * max(m, 0.3);
	}

	return max(col, 0.0);
}
