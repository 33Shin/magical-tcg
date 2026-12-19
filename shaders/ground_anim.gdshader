// A battleground sprite that plays a short film: its picture is a sheet of frames
// (`grid` columns by rows, read left to right, top to bottom), shown one after another at
// `fps`, each melting into the next so a slow film stays smooth, and round again.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_prepass_alpha, shadows_disabled;

uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float gain = 1.0;
uniform float curve = 1.0;
uniform float phase = 0.0;
uniform vec2 grid = vec2(4.0, 4.0);
uniform float count = 16.0;
uniform float fps = 10.0;
uniform bool flip = false;

vec3 bend(vec3 c, float k) {
	float l = max(dot(c, vec3(0.2126, 0.7152, 0.0722)), 1e-4);
	return c * (pow(l, k) / l);
}

vec4 frame(float i, vec2 uv) {
	i = mod(i, count);
	vec2 cell = vec2(mod(i, grid.x), floor(i / grid.x));
	// Half a texel in from each side, so a frame never shows a sliver of its neighbour.
	vec2 px = 0.5 / vec2(textureSize(tex, 0));
	vec2 f = clamp(uv, px * grid, 1.0 - px * grid);
	return texture(tex, (cell + f) / grid);
}

void fragment() {
	vec2 uv = vec2(flip ? 1.0 - UV.x : UV.x, UV.y);
	float at = TIME * fps + phase * 7.0;
	float i = floor(at);
	vec4 a = frame(i, uv);
	vec4 b = frame(i + 1.0, uv);
	// Premultiplied, so a frame's see-through edge does not bleed dark into the other.
	float k = fract(at);
	float alpha = mix(a.a, b.a, k);
	vec3 rgb = mix(a.rgb * a.a, b.rgb * b.a, k) / max(alpha, 1e-4);
	rgb = bend(rgb, curve) * tint.rgb * gain;
	ALBEDO = rgb;
	ALPHA = alpha * tint.a;
}
