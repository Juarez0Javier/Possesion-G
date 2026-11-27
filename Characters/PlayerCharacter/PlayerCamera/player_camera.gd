extends Node

@export var player: Node3D
@export var lookAt: Node3D

@onready var cameraState : CameraState = $FreeState
@onready var cameraStates = {"FreeState": get_node("FreeState"), "LockState": get_node("LockedState")}
@onready var playerTarget : Node3D = $Camera3D
var cameraLock = false

func _ready() -> void:
	#Set mouse mode to captured (locked and invisible)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
func _input(event):
	# Handle camera movement based on mouse motion only if the mouse is captured
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			cameraState.input_mouse_movement(event.relative.x,event.relative.y)
			pass
func _physics_process(_delta: float) -> void:
	cameraState.update()
	
	if Input.is_action_just_pressed("LockOn"):
		cameraState.target_lock()
		
	if Input.is_action_just_pressed("LockShiftLeft"):
		cameraState.target_shift_left()
	
	if Input.is_action_just_pressed("LockShiftRight"):
		cameraState.target_shift_right()
