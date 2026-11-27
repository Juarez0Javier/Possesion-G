extends CanvasLayer

@onready var titulo_miedo: Label = $Control/VBoxContainer/TituloMiedo
@onready var barra_miedo: ProgressBar = $Control/VBoxContainer/BarraMiedo
@onready var estado_miedo: Label = $Control/VBoxContainer/EstadoMiedo
@onready var distorsion: ColorRect = $Control/Distorsion

var sistema_miedo: Node
var material_distorsion: ShaderMaterial

var intensidad_actual: float = 0.0
@export var velocidad_distorsion: float = 1.5

var color_miedo_alto = Color("#C8A2E8")
var color_miedo_bajo = Color("#32143F")


func _ready():
	barra_miedo.min_value = 0
	barra_miedo.max_value = 100
	barra_miedo.show_percentage = false

	sistema_miedo = get_tree().get_first_node_in_group("sistema_miedo")

	if sistema_miedo == null:
		push_error("No se encontró SistemaMiedo")
		return

	material_distorsion = distorsion.material as ShaderMaterial

	if material_distorsion == null:
		push_error("Distorsion no tiene un ShaderMaterial asignado")
		return

	material_distorsion.set_shader_parameter("intensidad", 0.0)

	actualizar_hud()


func _process(delta):
	if sistema_miedo == null:
		return

	actualizar_hud()
	actualizar_distorsion(delta)


func actualizar_hud():
	var valor = sistema_miedo.miedo
	var maximo = sistema_miedo.miedo_maximo

	barra_miedo.max_value = maximo
	barra_miedo.value = valor

	titulo_miedo.text = "MIEDO: %d / %d" % [
		int(valor),
		int(maximo)
	]

	# Cambiar color de la barra
	var porcentaje = valor / maximo if maximo > 0 else 0.0

	var color_actual = color_miedo_bajo.lerp(
		color_miedo_alto,
		porcentaje
	)

	var estilo = StyleBoxFlat.new()
	estilo.bg_color = color_actual
	estilo.corner_radius_top_left = 5
	estilo.corner_radius_top_right = 5
	estilo.corner_radius_bottom_left = 5
	estilo.corner_radius_bottom_right = 5

	barra_miedo.add_theme_stylebox_override("fill", estilo)

	# Estado del miedo
	if valor <= 0:
		estado_miedo.text = "MIEDO AGOTADO"
	elif valor <= 25:
		estado_miedo.text = "PELIGRO"
	elif sistema_miedo.zonas_seguras > 0:
		estado_miedo.text = "RECUPERANDO..."
	else:
		estado_miedo.text = "DISMINUYENDO..."


func actualizar_distorsion(delta):
	var valor = sistema_miedo.miedo
	var maximo = sistema_miedo.miedo_maximo

	# La distorsión comienza debajo del 50%
	var intensidad_objetivo: float = 0.0

	if valor < maximo * 0.5:
		intensidad_objetivo = 1.0 - (valor / (maximo * 0.5))

	intensidad_objetivo = clampf(intensidad_objetivo, 0.0, 1.0)

	# Transición progresiva
	intensidad_actual = move_toward(
		intensidad_actual,
		intensidad_objetivo,
		velocidad_distorsion * delta
	)

	material_distorsion.set_shader_parameter(
		"intensidad",
		intensidad_actual
	)
