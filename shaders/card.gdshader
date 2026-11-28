shader_type spatial;
render_mode cull_disabled;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform bool use_tex = true;
uniform vec4 tint : source_color = vec4(1.0);
uniform sampler2D noise_tex : filter_linear, repeat_enable;

// The "Battlefield light on cards" setting (Card.set_lit). Off: a card is self-lit and
// shows its printed colours on every battleground. On: the battleground's sun and
// ambient light colour it, and shadows fall on it.
global uniform bool card_lit;

instance uniform float dissolve = 0.0;
instance uniform float dim = 0.0;
instance uniform vec4 flash = vec4(1.0, 1.0, 1.0, 0.0);
instance uniform vec3 burn = vec3(1.0, 0.45, 0.1);

// The scene is tone mapped (filmic, white 1.0: see Game's Environment), which lifts
// every colour: mid grey comes out a quarter brighter. This is that curve backwards, so
// a card's colours reach the screen as they were printed.
vec3 untone(vec3 y) {
	const float FA = 0.22, FB = 0.30, FC = 0.10, FD = 0.20, FE = 0.01, FF = 0.30;
	float top = ((2.0 * (FA * 2.0 + FC * FB) + FD * FE) / (2.0 * (FA * 2.0 + FB) + FD * FF)) - FE / FF;
	vec3 t = clamp(y, 0.0, 1.0) * top + FE / FF;
	vec3 qa = FA * (1.0 - t);
	vec3 qb = FC * FB - t * FB;
	vec3 qc = FD * FE - t * FD * FF;
	return (-qb + sqrt(max(qb * qb - 4.0 * qa * qc, 0.0))) / (2.0 * qa) * 0.5;
}

void fragment() {
	vec4 c = tint;
	if (use_tex) {
		c *= texture(albedo_tex, UV);
	}
	vec3 emi = vec3(0.0);
	if (dissolve > 0.001) {
		float n = texture(noise_tex, UV * 0.9).r;
		float d = n - dissolve * 1.2 + 0.1;
		if (d < 0.0) {
			discard;
		}
		float edge = smoothstep(0.09, 0.0, d);
		emi += burn * edge * 5.0;
		c.rgb = mix(c.rgb, vec3(0.03), edge * 0.7);
	}
	float k = 1.0 - dim * 0.45;
	c.rgb = mix(c.rgb, flash.rgb, flash.a * 0.75);
	vec3 base = untone(c.rgb * k);
	vec3 glow = emi + flash.rgb * flash.a * 0.6;
	if (card_lit) {
		// Part lit, part self-lit, sized so that white light gives the printed colours.
		ALBEDO = base * 0.4;
		EMISSION = base * 0.42 + glow;
	} else {
		ALBEDO = vec3(0.0);
		EMISSION = base + glow;
	}
	// Matt: a glossy card held towards the camera mirrors the sun and washes out.
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}


// A lit card takes the same light whichever way it faces (as much as one lying flat
// under the sun), so a card in the hand, which faces the sun more squarely, is no
// brighter than the same card on the table.
void light() {
	DIFFUSE_LIGHT += 0.85 * ATTENUATION * LIGHT_COLOR / PI;
}
