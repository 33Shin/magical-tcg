// The shadow a standing prop casts on the floor: its own silhouette lying on the ground,
// leaning away from the light. Sharp and dark at the foot, softer and fainter where it
// reaches out, like a shadow from a large soft light.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D tex : filter_linear_mipmap;
uniform vec4 color : source_color = vec4(0.02, 0.02, 0.05, 1.0);
uniform float strength = 0.55;
// Mip level at the far end: how blurred the tip of the shadow is.
uniform float blur = 3.5;
uniform bool flip = false;

void fragment() {
	vec2 uv = vec2(flip ? 1.0 - UV.x : UV.x, UV.y);
	// 0 at the prop's foot (the picture's bottom), 1 at the tip (its top).
	float far = 1.0 - UV.y;
	float a = textureLod(tex, uv, mix(1.0, blur, far)).a;
	ALBEDO = color.rgb;
	ALPHA = a * strength * mix(1.0, 0.45, far);
}
