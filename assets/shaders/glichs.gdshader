shader_type canvas_item;

uniform float intensidad : hint_range(0.0, 1.0) = 0.5;

uniform sampler2D screen_texture : hint_screen_texture,
	filter_linear_mipmap;

void fragment() {

	vec2 uv = SCREEN_UV;

	// Ruido por líneas
	float linea = floor(uv.y * 100.0);

	float ruido = fract(
		sin(linea * 12.9898 + TIME * 20.0)
		* 43758.5453
	);

	// Glitch horizontal
	if (ruido > 0.7) {
		uv.x += (ruido - 0.7) * intensidad * 0.15;
	}

	// Ondulación
	uv.x += sin(
		uv.y * 100.0 + TIME * 10.0
	) * intensidad * 0.005;

	// Color de pantalla
	COLOR = texture(
		screen_texture,
		uv
	);
}