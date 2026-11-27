
extends CharacterBody3D

@export var speed := 4.0
@export var duck_speed := 2.5
@export var jump_velocity := 5.0
@export var gravity := 12.0

@export var mouse_sensitivity := 0.003

@export var camera_normal_height := 0.7
@export var camera_duck_height := 0.3
@export var duck_transition_speed := 8.0

@onready var camera: Camera3D = $Camera3D
@onready var linterna: SpotLight3D = $Camera3D/SpotLight3D


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:

	# MOVIMIENTO DE CÁMARA
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)

		camera.rotation.x -= event.relative.y * mouse_sensitivity

		camera.rotation.x = clamp(
			camera.rotation.x,
			deg_to_rad(-80),
			deg_to_rad(80)
		)

	# LINTERNA
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F:
			linterna.visible = !linterna.visible


func _physics_process(delta: float) -> void:

	# GRAVEDAD
	if not is_on_floor():
		velocity.y -= gravity * delta

	# AGACHARSE
	var is_ducking := Input.is_action_pressed("duck")

	var current_speed := speed

	if is_ducking:
		current_speed = duck_speed

	# MOVIMIENTO HORIZONTAL
	var input_x := 0.0
	var input_z := 0.0

	# IZQUIERDA Y DERECHA
	if Input.is_action_pressed("MoveLeft") or Input.is_physical_key_pressed(KEY_A):
		input_x -= 1.0

	if Input.is_action_pressed("MoveRight") or Input.is_physical_key_pressed(KEY_D):
		input_x += 1.0

	# ADELANTE Y ATRÁS
	if Input.is_action_pressed("MoveForward") or Input.is_physical_key_pressed(KEY_W):
		input_z += 1.0

	if Input.is_action_pressed("MoveBack") or Input.is_physical_key_pressed(KEY_S):
		input_z -= 1.0

	var input_direction := Vector2(input_x, input_z).normalized()

	# DIRECCIÓN DE LA CÁMARA
	var forward := -camera.global_basis.z
	var right := camera.global_basis.x

	forward.y = 0
	right.y = 0

	forward = forward.normalized()
	right = right.normalized()

	# MOVIMIENTO RELATIVO A LA CÁMARA
	var direction := right * input_direction.x + forward * input_direction.y
	direction = direction.normalized()

	# APLICAR VELOCIDAD
	if direction.length() > 0:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	# SALTO CON ESPACIO
	if Input.is_physical_key_pressed(KEY_SPACE) and is_on_floor() and not is_ducking:
		velocity.y = jump_velocity

	# ALTURA DE CÁMARA
	var target_height := camera_normal_height

	if is_ducking:
		target_height = camera_duck_height

	camera.position.y = lerp(
		camera.position.y,
		target_height,
		duck_transition_speed * delta
	)

	# MOVIMIENTO FINAL
	move_and_slide()
