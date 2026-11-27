extends Node
class_name CameraState

@onready var playerCamera =$"../../PlayerCamera"

@onready var cameraMount:Node3D = $"../CameraMount"
@onready var cameraNest:Node3D = $"../CameraNest"
@onready var focusPoint:Node3D = $"../FocusPoint"
@onready var camera = $"../Camera3D"

var offsetVector = Vector3(0,1,-1.5)

# Mouse sensitivity
@export var sensHorizontal:float = 1.5
@export var sensVertical:float = 1.5

# Minimum and maximum Y for Camera
@export var yMinLimit:float = 1.0
@export var yMaxLimit:float = 1.5

func update():
	pass

func input_mouse_movement(_x,_y):
	pass

func target_lock():
	pass
	
func target_shift_left():
	pass

func target_shift_right():
	pass
