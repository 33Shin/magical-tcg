shader_type spatial;
render_mode cull_disabled;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform bool use_tex = true;
uniform vec4 tint : source_color = vec4(1.0);
uniform sampler2D noise_tex : filter_linear, repeat_enable;

instance uniform float dissolve = 0.0;
instance uniform float dim = 0.0;
instance uniform vec4 flash = vec4(1.0, 1.0, 1.0, 0.0);
instance uniform vec3 burn = vec3(1.0, 0.45, 0.1);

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
	// Half lit, half self-lit: cards stay readable at any angle but still catch light.
	ALBEDO = c.rgb * 0.55 * k;
	EMISSION = c.rgb * 0.5 * k + emi + flash.rgb * flash.a * 0.6;
	// Matt: a glossy card held towards the camera mirrors the sun and washes out.
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
