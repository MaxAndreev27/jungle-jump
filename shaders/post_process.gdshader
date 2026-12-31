shader_type canvas_item;

// Full-screen colour grade. Sits on its own CanvasLayer below the HUD.
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform float saturation : hint_range(0.0, 2.0) = 1.07;
uniform float contrast : hint_range(0.5, 2.0) = 1.045;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.2;
uniform float vignette_start : hint_range(0.0, 1.5) = 0.68;
uniform float vignette_end : hint_range(0.0, 2.0) = 1.38;

void fragment() {
	vec3 c = texture(screen_texture, SCREEN_UV).rgb;

	float luma = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(luma), c, saturation);
	c = (c - 0.5) * contrast + 0.5;

	vec2 centered = SCREEN_UV * 2.0 - 1.0;
	float radius = length(centered * vec2(0.88, 1.0));
	float vignette = smoothstep(vignette_start, vignette_end, radius);
	c *= 1.0 - vignette * vignette_strength;

	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
