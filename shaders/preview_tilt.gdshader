shader_type canvas_item;
// The hover preview's picture laid over a four-cornered shape on screen, in perspective:
// h0..h2 map a screen point to a point in the picture (`base` its size).

uniform sampler2D tex : filter_linear, repeat_disable;
uniform vec3 h0;
uniform vec3 h1;
uniform vec3 h2;
uniform vec2 screen;
uniform vec2 base;
// The card inside the picture (position, size) and its corners' radius, in picture units:
// cut round like the card on the table, whose printed face fills a square-cornered picture.
uniform vec4 card;
uniform float radius;

void fragment() {
	vec3 p = vec3(UV * screen, 1.0);
	vec3 q = vec3(dot(h0, p), dot(h1, p), dot(h2, p));
	vec2 b = q.xy / q.z;
	vec2 v = b / base;
	if (v.x < 0.0 || v.y < 0.0 || v.x > 1.0 || v.y > 1.0) {
		discard;
	}
	COLOR = texture(tex, v);
	vec2 half_size = card.zw * 0.5;
	vec2 rel = abs(b - card.xy - half_size);
	// How far outside the card's rounded shape (negative: inside it).
	vec2 past = rel - (half_size - vec2(radius));
	float d = length(max(past, vec2(0.0))) + min(max(past.x, past.y), 0.0) - radius;
	// The cut takes in a thin margin round the card as well: the picture's edge is soft
	// (the card's border fades out over a texel just past it), and left alone that
	// drew the square corners as faint lines outside the round ones. The note under
	// the card starts beyond the margin.
	if (rel.x <= half_size.x + 3.0 && rel.y <= half_size.y + 3.0) {
		float aa = max(fwidth(d), 0.001);
		COLOR.a *= 1.0 - smoothstep(-aa, aa, d);
	}
}
