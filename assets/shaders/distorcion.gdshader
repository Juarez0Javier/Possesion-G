shader_type canvas_item;

render_mode blend_mix;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform float intensidad : hint_range(0.0, 1.0) = 0.0;

uniform float amplitude_x : hint_range(0.0, 0.1) = 0.04;
uniform float amplitude_y : hint_range(0.0, 0.1) = 0.008;
uniform float frequency : hint_range(1.0, 100.0) = 40.0;
uniform float speed : hint_range(0.0, 10.0) = 3.0;


void fragment() {

	vec2 uv = SCREEN_UV;

	// Líneas horizontales
	float linea = floor(uv.y / SCREEN_PIXEL_SIZE.y) + 0.5;
	float y = linea * SCREEN_PIXEL_SIZE.y;

	// Onda animada
	float onda = sin(
		y * frequency +
		TIME * speed
	);

	// Distorsión
	uv.x += onda * amplitude_x * intensidad;
	uv.y += onda * amplitude_y * intensidad;

	// Evita salir de la pantalla
	uv = clamp(uv, vec2(0.001), vec2(0.999));

	COLOR = texture(screen_texture, uv);
}