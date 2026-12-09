shader_type spatial;
render_mode cull_disabled;
// A foil card's face on the table: shaders/card.gdshader with the face drawn through a
// foil finish (shaders/foil.gdshaderinc; Foils sets the look up). Everything card.gdshader
// does (battlefield light, dimming, flashes, burning away) works the same; what the foil
// makes brighter than white glows.

#include "res://shaders/foil.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0);

global uniform bool card_lit;

instance uniform float dissolve = 0.0;
instance uniform float dim = 0.0;
instance uniform vec4 flash = vec4(1.0, 1.0, 1.0, 0.0);
instance uniform vec3 burn = vec3(1.0, 0.45, 0.1);
// A card lying still on the table still lives: the eye drifts round it on a slow loop,
// as if the card were breathing, so the finish keeps moving. How far (about 0.4 is a
// strong tilt) and how fast (radians a second: 0.25 goes round in about 25 seconds).
uniform float drift = 0.12;
uniform float drift_speed = 0.25;
// A card waiting on the stack is shown off like the hover preview (hud.gd): 1 swings the
// eye round it exactly as the preview's `look` swings, so the two finishes move alike.
instance uniform float sway = 0.0;

varying vec3 mpos;
varying vec3 cam_m;

void vertex() {
	mpos = VERTEX;
	cam_m = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	// Each card on its own beat, from where it lies, so a row of foils does not move as one.
	vec3 at = MODEL_MATRIX[3].xyz;
	float ph = at.x * 1.7 + at.z * 2.3;
	float s = TIME * drift_speed;
	cam_m.xy += vec2(sin(s + ph), sin(s * 0.77 + ph * 1.3 + 1.0)) * drift * length(cam_m);
	if (sway > 0.0) {
		vec2 look = vec2(sin(TIME * 0.8) * 0.25, 0.08 + sin(TIME * 0.57) * 0.22);
		cam_m = mix(cam_m, normalize(vec3(look, 1.0)) * length(cam_m), sway);
	}
}

// The scene's tone curve backwards, as in card.gdshader.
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
	vec3 o = foil_shade(UV, mpos, cam_m, TIME);
	vec4 c = tint * vec4(min(o, vec3(1.0)), 1.0);
	vec3 over = max(o - 1.0, 0.0) * tint.rgb;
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
		over *= 1.0 - edge;
	}
	float k = 1.0 - dim * 0.45;
	c.rgb = mix(c.rgb, flash.rgb, flash.a * 0.75);
	vec3 base = untone(c.rgb * k);
	vec3 glow = emi + flash.rgb * flash.a * 0.6 + over * k;
	if (card_lit) {
		ALBEDO = base * 0.4;
		EMISSION = base * 0.42 + glow;
	} else {
		ALBEDO = vec3(0.0);
		EMISSION = base + glow;
	}
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	DIFFUSE_LIGHT += 0.85 * ATTENUATION * LIGHT_COLOR / PI;
}
