shader_type canvas_item;
render_mode unshaded;

// Draws the 640x360 title backdrop centred at its native pixel scale and mirrors
// the edges on wider/taller viewports, so the screen fills without stretching art.
uniform vec2 view_size = vec2(640.0, 360.0);
uniform vec2 tex_size = vec2(640.0, 360.0);

void fragment() {
	vec2 p = floor(FRAGCOORD.xy);
	vec2 start = floor((view_size - tex_size) * 0.5);
	vec2 period = tex_size * 2.0;
	vec2 local = mod(p - start, period);
	if (local.x < 0.0) {
		local.x += period.x;
	}
	if (local.y < 0.0) {
		local.y += period.y;
	}
	vec2 s = vec2(
		local.x < tex_size.x ? local.x : period.x - 1.0 - local.x,
		local.y < tex_size.y ? local.y : period.y - 1.0 - local.y
	);
	COLOR = texture(TEXTURE, (s + 0.5) / tex_size);
}
