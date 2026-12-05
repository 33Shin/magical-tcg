// The dark contact shade where a standing prop meets the floor: the lower part of its own
// silhouette, a little blurred, drawn just behind it and a touch lower on screen, so a thin
// dark rim shows along its foot and it sits on the floor instead of hovering.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D tex : filter_linear_mipmap;
uniform vec4 color : source_color = vec4(0.0, 0.0, 0.02, 1.0);
uniform float strength = 0.8;
uniform float blur = 2.2;
// From how far up the picture (0 the top, 1 the foot) the silhouette touches the floor.
uniform float from = 0.6;
// Over how much of the picture it fades in above `from`.
uniform float fade = 0.25;
uniform bool flip = false;

void fragment() {
	vec2 uv = vec2(flip ? 1.0 - UV.x : UV.x, UV.y);
	float a = textureLod(tex, uv, blur).a;
	ALBEDO = color.rgb;
	ALPHA = a * strength * smoothstep(from, min(from + fade, 1.0), UV.y);
}
