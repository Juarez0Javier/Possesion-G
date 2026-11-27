extends Node

signal miedo_actualizado(valor: float)
signal miedo_agotado

@export_group("Configuración del miedo")
@export var miedo_maximo: float = 100.0
@export var miedo_inicial: float = 100.0

@export_group("Velocidades")
@export var perdida_por_segundo: float = 5.0
@export var recuperacion_por_segundo: float = 3.0

@export_group("Game Over")
@export_file("*.tscn") var escena_game_over: String = "res://Menus/MenuPrincipal/MenuPerder.tscn"
@export var tiempo_game_over: float = 3.0

var miedo: float = 100.0
var zonas_seguras: int = 0
var evento_activado: bool = false

var distorsion: ColorRect


func _ready() -> void:
	miedo = clampf(miedo_inicial, 0.0, miedo_maximo)

	distorsion = get_tree().get_first_node_in_group("distorsion_miedo") as ColorRect

	if distorsion == null:
		push_warning("No se encontró el grupo distorsion_miedo")

	miedo_actualizado.emit(miedo)

	print("Sistema de miedo iniciado: ", miedo)


func _process(delta: float) -> void:
	if evento_activado:
		return

	if zonas_seguras > 0:
		miedo += recuperacion_por_segundo * delta
	else:
		miedo -= perdida_por_segundo * delta

	miedo = clampf(miedo, 0.0, miedo_maximo)

	miedo_actualizado.emit(miedo)

	if miedo <= 0.0:
		activar_evento()


func entrar_zona_segura() -> void:
	zonas_seguras += 1
	print("Entró en zona segura. Zonas activas: ", zonas_seguras)


func salir_zona_segura() -> void:
	zonas_seguras = maxi(0, zonas_seguras - 1)
	print("Salió de zona segura. Zonas activas: ", zonas_seguras)


func activar_evento() -> void:
	if evento_activado:
		return

	evento_activado = true

	print("¡MIEDO AGOTADO! GAME OVER")

	if is_instance_valid(distorsion):
		distorsion.visible = true

		var material := distorsion.material as ShaderMaterial

		if material != null:
			material.set_shader_parameter("intensidad", 1.0)
			material.set_shader_parameter("amplitude_x", 0.2)
			material.set_shader_parameter("amplitude_y", 0.2)
			material.set_shader_parameter("frequency", 35.0)
			material.set_shader_parameter("speed", 25.0)

	miedo_agotado.emit()

	await get_tree().create_timer(tiempo_game_over).timeout

	if ResourceLoader.exists(escena_game_over):
		get_tree().change_scene_to_file(escena_game_over)
	else:
		push_error("No se encontró la escena: " + escena_game_over)
