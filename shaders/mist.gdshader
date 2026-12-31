shader_type canvas_item;
render_mode unshaded;

// Low-alpha drifting mist, designed to sit behind the playable world.
uniform vec4 fog_color : source_color = vec4(0.78, 0.93, 0.9, 1.0);
uniform float density : hint_range(0.0, 1.0) = 0.2;
uniform float speed = 0.018;
uniform float scale = 2.6;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

float fbm(vec2 p) {
	float value = 0.0;
	float amplitude = 0.5;
	for (int i = 0; i < 4; i++) {
		value += value_noise(p) * amplitude;
		p = p * 2.03 + vec2(11.3, 7.1);
		amplitude *= 0.5;
	}
	return value;
}

void fragment() {
	vec2 uv = UV * vec2(scale * 2.0, scale);
	float f1 = fbm(uv + vec2(TIME * speed * 3.0, 0.0));
	float f2 = fbm(uv * 1.7 + vec2(-TIME * speed * 2.1, 2.4));
	float m = smoothstep(0.42, 0.82, f1 * 0.65 + f2 * 0.35);
	float edge = smoothstep(0.0, 0.3, UV.y) * (1.0 - smoothstep(0.55, 1.0, UV.y));
	COLOR = vec4(fog_color.rgb, m * edge * density);
}
