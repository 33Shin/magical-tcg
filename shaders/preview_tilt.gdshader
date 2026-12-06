shader_type canvas_item;
// The hover preview's picture laid over a four-cornered shape on screen, in perspective:
// h0..h2 map a screen point to a point in the picture (`base` its size).

uniform sampler2D tex : filter_linear, repeat_disable;
uniform vec3 h0;
uniform vec3 h1;
uniform vec3 h2;
uniform vec2 screen;
uniform vec2 base;

void fragment() {
	vec3 p = vec3(UV * screen, 1.0);
	vec3 q = vec3(dot(h0, p), dot(h1, p), dot(h2, p));
	vec2 v = q.xy / q.z / base;
	if (v.x < 0.0 || v.y < 0.0 || v.x > 1.0 || v.y > 1.0) {
		discard;
	}
	COLOR = texture(tex, v);
}
