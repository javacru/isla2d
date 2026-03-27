shader_type canvas_item;

void fragment() {
	vec2 uv = UV - vec2(0.5);
	float dist = length(uv);
	
	if (dist > 0.5) {
		discard;
	}
	
	// Border
	float border_width = 0.02;  // ← adjust thickness here
	if (dist > 0.5 - border_width) {
		COLOR = vec4(0.2, 0.2, 0.2, 1.0);  // ← change border color here
	} else {
		COLOR = texture(TEXTURE, UV);
	}
}