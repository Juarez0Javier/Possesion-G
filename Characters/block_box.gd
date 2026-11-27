extends Area3D

@export var Parry:bool = false

var debugCol = {"Block": Color(0.79, 0.484, 0.198, 1.0), "Parry": Color(0.116, 0.18, 0.89, 1.0)}


func _process(_delta: float) -> void:
	if Parry:
		$CollisionShape3D.debug_color = debugCol["Parry"]
	else:
		$CollisionShape3D.debug_color = debugCol["Block"]
	pass
