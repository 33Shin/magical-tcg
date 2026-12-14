shader_type spatial;

uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform bool has_tex = false;
uniform vec2 world_size = vec2(34.0, 22.0);
// Where the middle of the board is in the picture (the art need not be centred).
uniform vec2 center = vec2(0.5, 0.5);
// Strength of the glowing line between the two sides.
uniform float mid_glow = 1.0;
uniform vec3 mid_color : source_color = vec3(0.25, 0.55, 1.0);
// How much the edges darken (1 full, 0 none: a picture that brings its own light).
uniform float vignette = 1.0;
// Brightness of a picture before the scene's light falls on it.
uniform float gain = 1.25;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = (UV - center) * world_size;
	vec3 base;
	if (has_tex) {
		base = texture(tex, UV).rgb;
	} else {
		float n = vnoise(p * 1.3) * 0.5 + vnoise(p * 4.0) * 0.3 + vnoise(p * 11.0) * 0.2;
		vec3 warm = vec3(0.16, 0.12, 0.10);
		vec3 cool = vec3(0.09, 0.11, 0.16);
		base = mix(cool, warm, smoothstep(-1.5, 1.5, p.y)) * (0.7 + 0.6 * n);
	}
	float vig = smoothstep(17.0, 6.0, length(p * vec2(1.0, 1.55)));
	base *= mix(1.0, mix(0.3, 1.0, vig), vignette);
	float mid = exp(-abs(p.y) * (has_tex ? 14.0 : 7.0)) * smoothstep(9.0, 5.5, abs(p.x));
	float pulse = 0.75 + 0.25 * sin(TIME * 1.3);
	ALBEDO = base * (has_tex ? gain : 1.0);
	EMISSION = mid_color * mid * mid_glow * (has_tex ? 0.3 * pulse : 0.55);
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
}
