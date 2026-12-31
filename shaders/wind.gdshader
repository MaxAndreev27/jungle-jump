shader_type canvas_item;

// Gentle foliage sway. The `wind` global is defined in Project Settings > Shader Globals.
uniform float strength : hint_range(0.0, 6.0) = 1.1;
uniform float speed : hint_range(0.0, 5.0) = 1.35;

global uniform vec2 wind;

void vertex() {
	float phase = UV.x * 5.0 + UV.y * 3.0;
	float gust = sin(TIME * speed + phase) + 0.35 * sin(TIME * speed * 2.3 + phase * 1.7 + 1.3);
	float amp = strength * (0.35 + 0.65 * clamp(abs(wind.x), 0.0, 1.0));
	// Leaves hanging lower (larger UV.y) move more than the branches at the top.
	float weight = 0.35 + 0.65 * UV.y;
	VERTEX.x += gust * amp * weight;
	VERTEX.y += sin(TIME * speed * 0.7 + phase * 0.8) * amp * 0.22 * weight;
}
