shader_type canvas_item;
render_mode unshaded;

// Mirrors the title foreground horizontally on wide viewports and adds wind sway.
// Vertically the foreground stays inside the centred 640x360 title stage.
uniform vec2 view_size = vec2(640.0, 360.0);
uniform vec2 tex_size = vec2(640.0, 360.0);
uniform float strength : hint_range(0.0, 6.0) = 1.8;
uniform float speed : hint_range(0.0, 5.0) = 1.2;
uniform float mouse_shift = 0.0;

global uniform vec2 wind;

void fragment() {
	vec2 p = floor(FRAGCOORD.xy);
	vec2 start = floor((view_size - tex_size) * 0.5);
	float sy = p.y - start.y;
	if (sy < 0.0 || sy >= tex_size.y) {
		COLOR = vec4(0.0);
	} else {
		float period = tex_size.x * 2.0;
		float shift = floor(mouse_shift + 0.5);
		float lx = mod(p.x - start.x - shift, period);
		if (lx < 0.0) {
			lx += period;
		}
		float sx = lx < tex_size.x ? lx : period - 1.0 - lx;

		float u = sx / tex_size.x;
		float v = sy / tex_size.y;
		float phase = u * 5.0 + v * 3.0;
		float gust = sin(TIME * speed + phase) + 0.35 * sin(TIME * speed * 2.3 + phase * 1.7 + 1.3);
		float amp = strength * (0.35 + 0.65 * clamp(abs(wind.x), 0.0, 1.0));
		float weight = 0.35 + 0.65 * v;
		float sway = gust * amp * weight;
		float sample_x = clamp(sx + sway, 0.0, tex_size.x - 1.0);
		vec2 uv = (vec2(sample_x, sy) + 0.5) / tex_size;
		COLOR = texture(TEXTURE, uv);
	}
}
