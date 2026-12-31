shader_type canvas_item;
// Recolours the smith's own clothes for worn gear, so it follows every pose.
// Armour dyes the pale shirt; the headgear slot dyes the blue scarf and sash.

uniform vec3 armor_color : source_color = vec3(1.0);
uniform vec3 accent_color : source_color = vec3(1.0);
uniform float armor_on = 0.0;
uniform float accent_on = 0.0;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float hi = max(c.r, max(c.g, c.b));
	float lo = min(c.r, min(c.g, c.b));
	float sat = hi > 0.0 ? (hi - lo) / hi : 0.0;
	float shirt = step(0.42, hi) * (1.0 - step(0.34, sat));
	float blue = step(c.r * 1.25, c.b) * step(0.12, c.b);
	c.rgb = mix(c.rgb, armor_color * hi * 1.25, shirt * armor_on * 0.9);
	c.rgb = mix(c.rgb, accent_color * hi * 1.35, blue * accent_on * 0.9);
	COLOR = c * tint;
}
