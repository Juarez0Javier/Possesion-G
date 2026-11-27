extends Node

@export var velocidad_cambio: float = 12.0

var sistema_miedo: Node

var luces: Array[OmniLight3D] = []
var intensidades_originales: Array[float] = []
var objetivos: Array[float] = []
var temporizadores: Array[float] = []

var luces_apagadas: bool = false


func _ready() -> void:
	randomize()

	sistema_miedo = get_tree().get_first_node_in_group("sistema_miedo")

	if sistema_miedo == null:
		push_error("No se encontró el grupo sistema_miedo")
		return

	luces = []

	for nodo in get_tree().get_nodes_in_group("luces_miedo"):
		if nodo is OmniLight3D:
			luces.append(nodo)
			intensidades_originales.append(nodo.light_energy)
			objetivos.append(1.0)
			temporizadores.append(randf_range(0.05, 0.5))

	if luces.is_empty():
		push_warning("No se encontraron OmniLight3D en el grupo luces_miedo")


func _process(delta: float) -> void:
	if sistema_miedo == null:
		return

	# CORRECCIÓN: la variable se llama "miedo".
	var miedo: float = sistema_miedo.miedo
	var maximo: float = sistema_miedo.miedo_maximo

	if maximo <= 0.0:
		return

	var porcentaje: float = (miedo / maximo) * 100.0

	# MENOS DEL 25%: TODAS LAS LUCES APAGADAS
	if porcentaje <= 25.0:
		apagar_todas_las_luces()
		return

	# Si el miedo se recupera, las luces vuelven a funcionar.
	if luces_apagadas:
		luces_apagadas = false
		restaurar_luces()

	# MÁS DEL 50%: ILUMINACIÓN NORMAL
	if porcentaje > 50.0:
		iluminacion_normal(delta)
		return

	# ENTRE 25% Y 50%: PARPADEOS Y FALLAS
	parpadeo_luces(delta)


func apagar_todas_las_luces() -> void:
	if luces_apagadas:
		return

	luces_apagadas = true

	for luz in luces:
		if is_instance_valid(luz):
			luz.light_energy = 0.0


func restaurar_luces() -> void:
	for i in range(luces.size()):
		if is_instance_valid(luces[i]):
			luces[i].light_energy = intensidades_originales[i]
			objetivos[i] = 1.0
			temporizadores[i] = randf_range(0.05, 0.5)


func iluminacion_normal(delta: float) -> void:
	for i in range(luces.size()):
		var luz = luces[i]

		if not is_instance_valid(luz):
			continue

		luz.light_energy = move_toward(
			luz.light_energy,
			intensidades_originales[i],
			velocidad_cambio * delta
		)


func parpadeo_luces(delta: float) -> void:
	for i in range(luces.size()):
		var luz = luces[i]

		if not is_instance_valid(luz):
			continue

		temporizadores[i] -= delta

		if temporizadores[i] <= 0.0:
			temporizadores[i] = randf_range(0.08, 0.65)

			var comportamiento = randi_range(0, 4)

			match comportamiento:
				0:
					objetivos[i] = 0.0
				1:
					objetivos[i] = 0.15
				2:
					objetivos[i] = 0.5
				3:
					objetivos[i] = 1.0
				4:
					objetivos[i] = randf_range(2.0, 3.5)

		var intensidad_objetivo = (
			intensidades_originales[i] * objetivos[i]
		)

		luz.light_energy = move_toward(
			luz.light_energy,
			intensidad_objetivo,
			velocidad_cambio * delta
		)
