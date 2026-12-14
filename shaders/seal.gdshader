shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// A card that goes onto a creature (other than a Crystal) held over the table turns into
// this, a sister of the Crystal orb (orb.gdshader): a floating bubble with the card's art
// inside, a rainbow film tinted with the card's colour sliding over its skin. A soft halo
// around it, and `swirl` adds the spiral arms of the vortex the card is drawn through while
// it changes. (Concept 3, "Soap bubble", of the Seal concepts page.) An Ascending creature's
// bubble also wears `aurora`: patches of aurora light of its colour drifting round it
// (concept 9, "Aurora veil"). A bound card's (Gear, Ruby Spur ...) is instead a `gem`: the
// art clear in an eight-sided stone with a fine bevelled border, its facets flashing now
// and then, and a star twinkling on the crown (Gem variants 3 with the border of 5).

uniform sampler2D art_tex : source_color, filter_linear_mipmap;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform bool has_art = true;
// The art's width over its height: the middle square of it is shown.
uniform float art_aspect = 1.0;
// 1 for the aurora round an Ascending creature's bubble.
uniform float aurora = 0.0;
// True for a bound card's cut gem in place of the bubble.
uniform bool gem = false;
// True for a Crystal's icon beside a creature (Card.set_bound_icons): a round glass
// marble with the art inside, a glossy highlight and a rim of the card's colour; it
// does not glow and nothing on it moves.
uniform bool marble = false;
// 0 takes away the halo around it (a bound card's icon beside a creature does not glow).
uniform float halo_k = 1.0;

instance uniform vec4 color : source_color = vec4(1.0, 0.8, 0.45, 1.0);
instance uniform float appear = 0.0;
instance uniform float swirl = 0.0;

// The bubble's radius in -1..1 across the quad.
const float R = 0.405;

vec3 art_at(vec2 q, vec3 base) {
	q = clamp(q, -1.0, 1.0);
	vec2 uv = vec2(q.x * 0.49 / max(art_aspect, 1.0), -q.y * 0.49 * min(art_aspect, 1.0)) + 0.5;
	return has_art ? texture(art_tex, uv).rgb : base * 0.5;
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	p.y = -p.y;
	float r = length(p);
	float ang = atan(p.y, p.x);
	vec3 base = color.rgb;
	float t = TIME;
	vec2 q = p / R;
	float k = r / R;

	float inside;
	vec3 c;
	if (marble) {
		// The marble fills the quad, its edge just inside it.
		const float M = 0.96;
		float km = r / M;
		inside = smoothstep(1.0, 0.985, km);
		float z = sqrt(max(1.0 - km * km, 0.0));
		// The art seen through the glass: magnified in the middle, bent in at the edge.
		vec2 qm = p / M;
		c = art_at(qm * (0.62 + 0.3 * z), base);
		// Shading of a lit ball: darker toward the rim and the lower right, a tint of its
		// colour in the glass at the edge, a ring of light on the rim.
		vec3 nrm = vec3(qm, z);
		float lit = clamp(dot(nrm, normalize(vec3(-0.45, 0.55, 0.7))), 0.0, 1.0);
		c *= 0.55 + 0.55 * lit;
		c = mix(c, base * 0.75, pow(1.0 - z, 2.2) * 0.85);
		c += mix(base, vec3(1.0), 0.5) * exp(-pow((km - 0.965) / 0.025, 2.0)) * 0.45;
		// The gloss: a soft window highlight up and to the left, a small sharp spot in it,
		// and a faint bounce of light low on the far side.
		float hl = smoothstep(0.42, 0.0, length(qm - vec2(-0.36, 0.42)));
		c += vec3(1.0) * pow(hl, 1.8) * 0.55;
		c += vec3(1.0) * smoothstep(0.13, 0.0, length(qm - vec2(-0.4, 0.46))) * 0.7;
		c += mix(base, vec3(1.0), 0.6) * smoothstep(0.35, 0.0, length(qm - vec2(0.42, -0.5))) * 0.18;
		ALBEDO = c;
		ALPHA = inside * appear;
	} else {
	if (gem) {
		// The gem: the art lies clear and whole in an eight-sided stone with a fine bevelled
		// border. Its facets stay hidden until light catches one in a brief flash, and a star
		// twinkles on the crown. (Gem variants 3, "Glint facets", with the border of 5.)
		const float SEC = TAU / 8.0;
		float a2 = mod(ang + SEC * 0.5, SEC) - SEC * 0.5;
		float rr = r * cos(a2) / cos(SEC * 0.5);
		inside = smoothstep(R, R - 0.006, rr);
		float kk = rr / R;
		float sector = floor((ang + SEC * 0.5) / SEC);
		float ca = sector * SEC;
		vec2 dir = vec2(cos(ca), sin(ca));
		float edl = min(abs(a2), SEC * 0.5 - abs(a2)) * r;
		float edge_line = exp(-pow(edl / 0.003, 2.0));
		vec3 lt = mix(base, vec3(1.0), 0.6);
		// The border: a narrow bevel whose faces each bend the art outward a little.
		float bev = smoothstep(0.895, 0.905, kk);
		c = art_at(q * 0.8 - dir * bev * (kk - 0.9) * 0.4, base);
		float h0 = fract(sin(sector * 12.9898) * 43758.5453);
		c = mix(c, c * (0.8 + 0.35 * h0) + base * 0.15, bev);
		c += lt * (exp(-pow((kk - 0.9) / 0.007, 2.0)) * 0.5 + edge_line * bev * 0.4);
		// The hidden facets inside, each flashing now and then.
		bool tab = kk < 0.56;
		float side = a2 > 0.0 ? 1.0 : 0.0;
		float h = fract(sin((sector * 2.0 + side + (tab ? 17.0 : 0.0)) * 12.9898) * 43758.5453);
		float fl = pow(max(0.0, sin(t * 1.3 + h * 40.0)), 40.0);
		float face = 1.0 - bev;
		c += mix(base, vec3(1.0), 0.75) * fl * (tab ? 0.25 : 0.55) * face;
		c += lt * ((tab ? 0.0 : edge_line) + exp(-pow((kk - 0.56) / 0.01, 2.0))) * 0.12 * face;
		// A star on the crown, moving from corner to corner of the table.
		float si = floor(mod(t * 0.8, 8.0));
		vec2 dd = q - vec2(cos(si * SEC), sin(si * SEC)) * 0.56;
		float tw = pow(sin(fract(t * 0.8) * PI), 2.0);
		c += vec3(1.0) * exp(-abs(dd.x * dd.y) * 900.0) * exp(-length(dd) * 7.0) * tw * 1.5;
		c += mix(base, vec3(1.0), 0.5) * exp(-pow((kk - 0.99) / 0.02, 2.0)) * 0.8;
	} else {
		// The art inside, swelling a little in the middle as seen through the curved skin.
		inside = smoothstep(R, R - 0.006, r);
		float z = sqrt(max(R * R - r * r, 0.0)) / R;
		c = art_at(q * 0.95 * (0.86 + 0.14 * z), base) * mix(1.0, 0.72, pow(1.0 - z, 2.0));

		// The film: rainbow bands by its thickness, which drifts, leaning to the card's colour.
		float th = z * 1.3 + texture(noise_tex, vec2(ang / TAU + t * 0.03, k * 0.5 - t * 0.05)).r * 1.7 + t * 0.07;
		vec3 rainbow = 0.5 + 0.5 * cos(TAU * (th + vec3(0.0, 0.33, 0.67)));
		vec3 film = pow(mix(rainbow, sqrt(base), 0.35), vec3(2.2));
		float fs = pow(1.0 - z, 1.3) * 0.75 + 0.07;
		c = mix(c, film * 1.15, fs * 0.55) + film * fs * 0.2;

		// Window reflections: a curved streak and a bright spot, and a thin bright rim.
		float arc = exp(-pow((length(q - vec2(0.1, -0.1)) - 0.8) / 0.05, 2.0)) * smoothstep(0.1, 0.8, -q.x * 0.7 + q.y * 0.7);
		c += vec3(1.0) * arc * 0.6 + vec3(1.0) * smoothstep(0.12, 0.0, length(q - vec2(-0.46, 0.5))) * 0.9;
		c += vec3(1.0) * pow(1.0 - z, 7.0) * 0.6;
	}

	// Around it, as around the orb: a breathing halo and the vortex's arms.
	float halo = exp(-max(r - R, 0.0) * 9.0) * (0.5 + 0.1 * sin(t * 2.0));
	float arms = pow(0.5 + 0.5 * sin(ang * 3.0 + r * 13.0 + t * 13.0), 2.5);
	arms *= smoothstep(1.0, 0.45, r) * smoothstep(R * 0.7, R * 1.25, r);
	float outer = clamp(halo + arms * swirl * 0.9, 0.0, 1.0) * (1.0 - inside) * smoothstep(1.0, 0.8, r) * halo_k;

	// The aurora: patchy curtains of light that drift, brighten and fade round the bubble.
	float pz = smoothstep(0.3, 0.75, texture(noise_tex, vec2(ang / TAU * 2.0 + t * 0.05, t * 0.03)).r);
	float streak = pow(texture(noise_tex, vec2(ang / TAU * 10.0 + t * 0.03, r * 0.8 - t * 0.15)).r, 1.5);
	float reach = 0.07 + 0.08 * texture(noise_tex, vec2(ang / TAU * 3.0 - t * 0.04, 0.5)).r;
	float cur = aurora * pz * (0.35 + 0.9 * streak) * exp(-max(r - R * 0.95, 0.0) / reach) * smoothstep(R * 0.8, R * 0.98, r);
	cur = clamp(cur, 0.0, 1.0) * (1.0 - inside);
	vec3 ac = base * 1.5 + mix(base, vec3(1.0), 0.4) * 0.35 * streak;

	ALBEDO = mix(mix(base * 2.4, ac, clamp(cur * 1.4, 0.0, 1.0)), c, inside);
	ALPHA = clamp(max(inside, max(outer * 0.75, cur)) * appear, 0.0, 1.0);
	}
}
