// A card picture being painted: left of the paint front it is in full colour, right of it
// still a pencil sketch on paper (the loading screen's card, art/ui/loading).
// `reveal` 0..1 moves the front from the left edge to the right edge.
shader_type canvas_item;

uniform float reveal : hint_range(0.0, 1.0) = 0.6;
// Half the width of the soft band where paint meets pencil, as a share of the picture.
uniform float soft = 0.018;
uniform vec4 paper : source_color = vec4(0.95, 0.93, 0.895, 1.0);
uniform vec4 lead : source_color = vec4(0.47, 0.44, 0.42, 1.0);
// How far apart, in the picture's own pixels, the edge finder looks.
uniform float reach = 1.6;

float lum(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

float at(sampler2D tex, vec2 uv) {
	return lum(texture(tex, uv).rgb);
}

// The node's modulate (its own and its parents'), so the picture fades with its screen.
// Taken here because in fragment() COLOR is already multiplied by the picture itself.
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 d = TEXTURE_PIXEL_SIZE * reach;
	float tl = at(TEXTURE, UV + vec2(-d.x, -d.y));
	float t = at(TEXTURE, UV + vec2(0.0, -d.y));
	float tr = at(TEXTURE, UV + vec2(d.x, -d.y));
	float l = at(TEXTURE, UV + vec2(-d.x, 0.0));
	float r = at(TEXTURE, UV + vec2(d.x, 0.0));
	float bl = at(TEXTURE, UV + vec2(-d.x, d.y));
	float b = at(TEXTURE, UV + vec2(0.0, d.y));
	float br = at(TEXTURE, UV + vec2(d.x, d.y));
	float gx = (tr + 2.0 * r + br) - (tl + 2.0 * l + bl);
	float gy = (bl + 2.0 * b + br) - (tl + 2.0 * t + tr);
	float line = smoothstep(0.16, 0.75, length(vec2(gx, gy)));
	// A faint wash of the picture's light and dark under the lines.
	float tone = mix(1.0, 0.7 + 0.3 * lum(c.rgb), 0.45);
	vec3 sketch = mix(paper.rgb * tone, lead.rgb, line * 0.7);
	// The paint front wavers a little, like a brush stroke's edge; it does not move.
	float wob = (sin(UV.y * 23.0) * 0.6 + sin(UV.y * 61.0 + 1.3) * 0.4) * 0.006;
	float front = mix(-2.0 * soft, 1.0 + 2.0 * soft, reveal);
	float k = smoothstep(front - soft, front + soft, UV.x + wob);
	COLOR = vec4(mix(c.rgb, sketch, k), c.a) * tint;
}
