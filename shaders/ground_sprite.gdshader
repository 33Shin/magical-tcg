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
// A thing lying in moving water (a kelp frond): it ripples, more the further from where it
// is held (`anchor`, in the picture, 0..1), by up to `wave` of the picture's size.
uniform float wave = 0.0;
uniform vec2 anchor = vec2(0.5, 1.0);
uniform float wave_speed = 1.0;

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
	vec2 uv = UV;
	if (wave > 0.0) {
		// A slow swell runs out along it from the anchor; its tip swings the widest.
		vec2 d = UV - anchor;
		float far = length(d);
		vec2 side = far > 0.0001 ? vec2(-d.y, d.x) / far : vec2(1.0, 0.0);
		float t = TIME * wave_speed;
		float swing = sin(t * 0.9 - far * 4.5 + phase) + 0.4 * sin(t * 1.7 - far * 8.0 + phase * 1.7);
		uv -= side * swing * wave * far * far * 1.6;
	}
	vec4 c = texture(tex, uv);
	// (a ripple may reach past the picture's edge: nothing is there)
	c.a *= step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
	c.rgb = bend(c.rgb, curve);
	c *= tint;
	float g = gain * (1.0 + pulse * sin(TIME * 1.6 + phase));
	ALBEDO = c.rgb * g;
	ALPHA = c.a;
}
