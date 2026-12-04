// The divider between the two sides of a battleground: a painted strip lying across the
// table, its picture repeated end to end `reps` times along its length.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_prepass_alpha, shadows_disabled;

uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float reps = 1.0;
uniform vec4 tint : source_color = vec4(1.0);
uniform float gain = 1.0;
// How much the glowing parts of the picture breathe.
uniform float pulse = 0.0;
// Fade out over this fraction of the strip's length at each end.
uniform float fade = 0.04;

void fragment() {
	vec4 c = texture(tex, vec2(UV.x * reps, UV.y)) * tint;
	float lum = max(c.r, max(c.g, c.b));
	float breathe = 1.0 + pulse * smoothstep(0.55, 1.0, lum) * sin(TIME * 1.6 + UV.x * 9.0);
	ALBEDO = c.rgb * gain * breathe;
	ALPHA = c.a * smoothstep(0.0, fade, UV.x) * smoothstep(0.0, fade, 1.0 - UV.x);
}
