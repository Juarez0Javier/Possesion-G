extends CameraState
class_name FreeStateCamera

func update():
	
	move_focus()
	move_mount()
	move_camera()

func input_mouse_movement(x,y):
		
		#Handle X Rotation
		offsetVector = offsetVector.rotated(Vector3.UP,(-x) * sensHorizontal / 1000)
		
		#Handle Y Rotation
		var axis = offsetVector.cross(Vector3.UP).normalized()
		var angle = y * sensVertical / 1000
		var newOffsetVec = offsetVector.rotated(axis,angle)
		var newOffsetAngle = newOffsetVec.angle_to(Vector3.UP)
		if newOffsetAngle < yMaxLimit and newOffsetAngle > yMinLimit:
			offsetVector = offsetVector.rotated(axis,angle)

func move_focus():
	if not focusPoint.global_position.is_equal_approx(playerCamera.lookAt.global_position):
		var newFocus = lerp(focusPoint.global_position, playerCamera.lookAt.global_position, 0.05)
		rotate_offset(newFocus)
		focusPoint.global_position = newFocus
	pass
	
func move_mount():
	cameraMount.global_position = lerp(cameraMount.global_position,playerCamera.player.get_node("CameraFocus").global_position,0.05)
	cameraNest.global_position = cameraMount.global_position + offsetVector
	pass

func move_camera():
	if not camera.position.is_equal_approx(cameraNest.position):
		camera.position = cameraNest.position
	camera.look_at(focusPoint.global_position)
	pass
	
func rotate_offset(newFocus):
	var newFocusProjected = newFocus
	newFocusProjected.y = 0
	var oldOffsetProjected = -offsetVector
	oldOffsetProjected.y = 0
	var centerProjected = focusPoint.global_position + offsetVector
	centerProjected.y = 0
	
	var newDir = newFocusProjected - centerProjected
	var a = newDir.angle_to(oldOffsetProjected)
	var det = newDir.cross(oldOffsetProjected)
	
	if det.y <0:
		offsetVector = offsetVector.rotated(Vector3.UP,a)
	else:
		offsetVector = offsetVector.rotated(Vector3.UP,-a)
		
func target_lock():
	var target = find_target()
	if target: 
		target.toggleTargetMarker()
		playerCamera.lookAt = target
		playerCamera.playerTarget = target
		playerCamera.cameraLock = true
		playerCamera.cameraState = playerCamera.cameraStates["LockState"]		
	pass

func find_target() -> Node3D:
	var targets = get_tree().get_nodes_in_group("Target")
	for target in targets:
		if not playerCamera.get_node("Camera3D").is_position_in_frustum(target.global_position):
			targets.erase(target)
			print("Dead. Not in Camera. " + target.get_parent().name)
		if playerCamera.player.get_node("CameraFocus").global_position.distance_squared_to(target.global_position) >= 100:
			targets.erase(target)
			print("Dead. Far away. " + target.get_parent().name)
	if not targets.is_empty():
		for target in targets:
			print("Left. "  + target.get_parent().name)
		print("############")
		return targets[0]
	return null
