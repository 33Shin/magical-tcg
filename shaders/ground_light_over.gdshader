// ground_light.gdshader for light that falls on whatever lies on the table too (sun through
// leaves on the cards): the same, but drawn over everything, whatever its depth. Keep the two
// files alike below this line.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, depth_test_disabled, shadows_disabled;

uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform float gain = 1.0;
uniform float pulse = 0.0;
uniform float blink = 0.0;
uniform float phase = 0.0;
// How far the picture wanders, slowly (UV units, x and y): light through moving leaves.
uniform vec2 drift = vec2(0.0);

void fragment() {
	vec4 c = texture(tex, UV + drift * vec2(sin(TIME * 0.37 + phase), sin(TIME * 0.29 + phase * 1.7)));
	float g = gain * (1.0 + pulse * sin(TIME * 1.1 + phase));
	g *= mix(1.0, smoothstep(-0.2, 0.7, sin(TIME * 0.9 + phase * 3.0)), blink);
	ALBEDO = c.rgb * tint.rgb * g * c.a * tint.a;
}
