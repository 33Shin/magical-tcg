// A painted sprite on a battleground: a standing prop (it sways above its base), a
// flat decal on the floor, or a drifting light. `gain` above 1 makes it glow, `pulse`
// makes that glow breathe.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_prepass_alpha, shadows_disabled;

uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform vec4 tint : source_color = vec4(1.0);
uniform float gain = 1.0;
// Above 1 darkens the darks more than the lights: more contrast, deeper shading.
uniform float curve = 1.0;
uniform float pulse = 0.0;
uniform float sway = 0.0;
uniform float phase = 0.0;
uniform float size = 1.0;

void vertex() {
	float h = 1.0 - UV.y;
	VERTEX.x += (sin(TIME * 1.3 + phase) + 0.35 * sin(TIME * 2.7 + phase * 2.0)) * sway * h * h * size;
}

// Deeper darks with the colours kept: the curve bends the brightness only.
vec3 bend(vec3 c, float k) {
	float l = max(dot(c, vec3(0.2126, 0.7152, 0.0722)), 1e-4);
	return c * (pow(l, k) / l);
}

void fragment() {
	vec4 c = texture(tex, UV);
	c.rgb = bend(c.rgb, curve);
	c *= tint;
	float g = gain * (1.0 + pulse * sin(TIME * 1.6 + phase));
	ALBEDO = c.rgb * g;
	ALPHA = c.a;
}
