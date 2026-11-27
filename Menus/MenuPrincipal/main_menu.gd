extends Control

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_ass_bttn_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file","res://Levels/Assault/AssaultDemo.tscn")


func _on_slth_bttn_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file","res://Levels/Horror/HorrorDemo.tscn")
	pass


func _on_exit_bttn_pressed() -> void:
	get_tree().quit()
