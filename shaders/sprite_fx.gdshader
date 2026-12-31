shader_type canvas_item;

// One reusable material for pickups, enemies, doors and the player.
// Values are animated from code with set_shader_parameter().
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 0.96, 0.86, 1.0);

uniform float dissolve : hint_range(0.0, 1.0) = 0.0;
uniform float edge_width : hint_range(0.0, 0.5) = 0.14;
uniform vec4 edge_color : source_color = vec4(1.0, 0.8, 0.38, 1.0);
uniform float noise_scale = 5.0;

uniform float shimmer : hint_range(0.0, 1.0) = 0.0;
uniform float shimmer_speed = 2.2;
uniform float shimmer_scale = 6.0;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	// COLOR already contains texture * modulate in a canvas_item fragment shader.
	vec4 c = COLOR;

	if (dissolve > 0.001) {
		float n = value_noise(UV * noise_scale) * 0.7
			+ value_noise(UV * noise_scale * 2.3 + 4.0) * 0.3;
		if (n < dissolve) {
			discard;
		}
		float edge = smoothstep(dissolve, dissolve + edge_width, n);
		c.rgb = mix(edge_color.rgb, c.rgb, edge);
	}

	if (shimmer > 0.001) {
		float sweep = sin((UV.x + UV.y) * shimmer_scale * 3.14159 - TIME * shimmer_speed * 2.0);
		float band = smoothstep(0.82, 1.0, sweep);
		c.rgb += vec3(1.0, 0.86, 0.55) * band * shimmer;
	}

	c.rgb = mix(c.rgb, flash_color.rgb, clamp(flash, 0.0, 1.0));
	COLOR = c;
}
