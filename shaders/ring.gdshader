shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

instance uniform vec4 color = vec4(1.0);
instance uniform float progress = 0.0;

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float w = 0.16 * (1.0 - progress) + 0.03;
	float ring = smoothstep(w, 0.0, abs(d - progress * 0.95));
	float fill = smoothstep(progress * 0.95, 0.0, d) * 0.25;
	float a = (ring + fill) * (1.0 - progress) * (1.0 - progress);
	ALBEDO = color.rgb * 2.0;
	ALPHA = clamp(a, 0.0, 1.0);
}
