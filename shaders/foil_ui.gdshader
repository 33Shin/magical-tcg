shader_type canvas_item;
// A foil finish on a flat card in the interface (the deck editor's cards and preview).
// The card does not turn: `look` says where the eye is instead, as if it had (x right,
// y up; about 0.4 is a strong tilt). The looks are shaders/foil.gdshaderinc; Foils sets
// them up. albedo_tex is the card's face, the same picture the item draws.

#include "res://shaders/foil.gdshaderinc"

uniform vec2 look = vec2(0.0);

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	// The point on the card and the eye, in the 3D card's units, so the looks match it.
	vec3 mpos = vec3((UV.x - 0.5) * CARD.x, (0.5 - UV.y) * CARD.y, 0.0);
	vec3 cam_m = normalize(vec3(look, 1.0)) * 3.2;
	vec3 o = foil_shade(UV, mpos, cam_m, TIME);
	// No bloom here: what goes past white rolls off into it instead of clipping flat.
	vec3 c = mix(o, 0.8 + 0.2 * (1.0 - exp(-(o - 0.8) * 5.0)), step(0.8, o));
	COLOR = vec4(c, texture(TEXTURE, UV).a) * tint;
}
