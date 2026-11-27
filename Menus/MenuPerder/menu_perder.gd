extends Control




func _on_volv_bttn_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file","res://Menus/MenuPrincipal/MainMenu.tscn")
	pass # Replace with function body.
