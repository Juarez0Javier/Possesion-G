extends Area3D

var sistema_miedo


func _ready():
	sistema_miedo = get_tree().get_first_node_in_group("sistema_miedo")

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body):
	if body is CharacterBody3D:
		if sistema_miedo:
			sistema_miedo.entrar_zona_segura()

		print("ENTRÓ EN ZONA SEGURA")


func _on_body_exited(body):
	if body is CharacterBody3D:
		if sistema_miedo:
			sistema_miedo.salir_zona_segura()

		print("SALIÓ DE ZONA SEGURA")
