extends CameraState
class_name LockedStateCamera

func update():	
	move_focus()
	move_mount()
	move_camera()
	
	if !playerCamera.lookAt.is_in_group("Target") or playerCamera.player.get_node("CameraFocus").global_position.distance_squared_to(playerCamera.lookAt.global_position) >= 100:
		target_lock()
		pass
	
func move_focus():
	var newFocus = lerp(focusPoint.global_position, playerCamera.lookAt.global_position, 0.05)
	rotate_offset(newFocus)
	focusPoint.global_position = newFocus
	pass
	
func move_mount():
	cameraMount.global_position = lerp(cameraMount.global_position,playerCamera.player.get_node("CameraFocus").global_position,0.05)
	cameraNest.global_position = lerp(cameraNest.global_position,cameraMount.global_position + offsetVector,0.05)

func move_camera():
	if not camera.position.is_equal_approx(cameraNest.position):
		camera.position = cameraNest.position
	camera.look_at(focusPoint.global_position)
	
func rotate_offset(newFocus):
	var newFocusProjected = newFocus
	newFocusProjected.y = 0
	var centerProjected = playerCamera.player.get_node("CameraFocus").global_position
	centerProjected.y = 0
	var offsetXYZLength = sqrt(offsetVector.x * offsetVector.x + offsetVector.z * offsetVector.z)
	var newOffset = (centerProjected - newFocusProjected).normalized() * offsetXYZLength
	newOffset.y = offsetVector.y
	offsetVector = newOffset

func target_lock():
	playerCamera.lookAt.toggleTargetMarker()
	playerCamera.lookAt = playerCamera.player.get_node("CameraFocus")
	playerCamera.playerTarget = playerCamera.get_node("Camera3D")
	playerCamera.cameraLock = false
	playerCamera.playerTarget = camera
	playerCamera.cameraState = playerCamera.cameraStates["FreeState"]
	pass

func target_shift_left():
	var target = shift_target()
	if target: 
		playerCamera.lookAt.toggleTargetMarker()
		target.toggleTargetMarker()
		playerCamera.lookAt = target
		playerCamera.playerTarget = target
	pass

func target_shift_right():
	var target = shift_target()
	if target: 
		playerCamera.lookAt.toggleTargetMarker()
		target.toggleTargetMarker()
		playerCamera.lookAt = target
		playerCamera.playerTarget = target
	pass
	
func shift_target():
	var targets = get_tree().get_nodes_in_group("Target")
	var validTargets = []
	for target in targets:
		if playerCamera.get_node("Camera3D").is_position_in_frustum(target.global_position) and playerCamera.player.get_node("CameraFocus").global_position.distance_squared_to(target.global_position) <= 100:
			if playerCamera.lookAt != target:
				validTargets.append(target)
	if !validTargets.is_empty():
		return validTargets[0]
	return null
	pass
