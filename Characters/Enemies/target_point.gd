extends Node3D

@onready var targetMarker = $"../Enemy/Armature/Skeleton3D/TargetAtt/Label3D"

func _ready():
	targetMarker.visible = false
	pass
	
func toggleTargetMarker():
	targetMarker.visible = !targetMarker.visible
	pass
