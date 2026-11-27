extends CharacterBody3D

@onready var gameState = get_tree().get_first_node_in_group("GameState")
@onready var charActions: Node =  $PC
@export var playerCamera: Node


# Constants for movement speed and jump velocity
var SPEED = 2.25

# Get the gravity setting from the project settings
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

# Lock Flags
var LockInput = false
var comboWindow = false
var lockDamage = false

# HurtBox & HitBox & ParryBox
@onready var HurtBox:Area3D = $"PC/Armature/Skeleton3D/HurtAtt/HurtBox"
@onready var HitBoxWp:Area3D = $"PC/Armature/Skeleton3D/WpAtt/HitBox"
@onready var BlockBoxWp:Area3D = $"PC/Armature/Skeleton3D/WpAtt/BlockBox"


func _ready():
	#Set camera
	playerCamera.get_node("Camera3D").make_current()
	
	#Connect Hurt
	HurtBox.area_entered.connect(_on_HurtBox_entered)
	BlockBoxWp.area_entered.connect(_on_BlockBoxAxe_entered)
	
	# Disable Hit & Parry
	HitBoxWp.get_node("CollisionShape3D").disabled = true
	BlockBoxWp.get_node("CollisionShape3D").disabled = true

func _physics_process(_delta):

	# Toggle Mouse Mode
	if Input.is_action_just_pressed("ui_cancel"):
			if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			else:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	#Handle Movement
	if !LockInput:
		velocity = get_composite_velocity(playerCamera.playerTarget)
		if velocity != Vector3.ZERO:
			self.look_at(self.position + velocity)
			charActions.act_run()
			
	move_and_slide()
	
	#Handle Inputs (Attack/Dodge/Block/Heal)
	
	if comboWindow or !LockInput:
		if Input.is_action_just_pressed("Attack"):
			Attack()
	
	if !LockInput:
		if Input.is_action_just_pressed("Dive"):
			Dive()
		elif Input.is_action_just_pressed("Heal"):
			Heal()
	
	if Input.is_action_pressed("Block"):
			Block()
	if Input.is_action_just_released("Block"):
			LockInput = false

func get_composite_velocity(target: Node3D):
	velocity = Vector3.ZERO
	var groundedTarget = target.global_position
	groundedTarget.y = 0
	
	var fowardAxis = Input.get_axis("MoveBack", "MoveForward")
	var orbitAxis = Input.get_axis("MoveLeft","MoveRight")
	if playerCamera.cameraLock:
		fowardAxis *= -1
		orbitAxis *= -1
		
	if fowardAxis !=0:
		velocity -= self.global_position.direction_to(groundedTarget) * fowardAxis * SPEED
		velocity.y = 0
	
	if orbitAxis !=0:
		var d = orbitAxis * SPEED / 60
		var r1 = groundedTarget - self.global_position
		var a = - 2 * asin(d / (2 * r1.length()))
		var dVector = groundedTarget - r1.rotated(Vector3.UP,a) - self.global_position
		velocity += (dVector * 60)
	
	velocity = velocity.limit_length(SPEED)
	
	return velocity

#Handle Getting Hit
func _on_HurtBox_entered(area:Area3D):
	if area != HitBoxWp and area.name == "HitBox" and !lockDamage:
		gameState.takeDamage(area.damage)
		lockDamage = true
		await get_tree().create_timer(0.3).timeout
		lockDamage = false
		

## Commands
func Attack():
	velocity = Vector3.ZERO
	
	charActions.cycle_combo_step()
	comboWindow = false
	
	if charActions.comboStep == charActions.ComboSteps.B1 and gameState.expendStamina(5.5):
		HitBoxWp.damage = 5
		AttackStep1()
	elif charActions.comboStep == charActions.ComboSteps.B2 and gameState.expendStamina(8.0):
		HitBoxWp.damage = 10
		AttackStep2()
	elif charActions.comboStep == charActions.ComboSteps.B3 and gameState.expendStamina(4.0):
		HitBoxWp.damage = 7
		AttackStep3()
	else:
		LockInput = false
		charActions.reset_combo_step()
		##print("Can't attack. Not enough stamina")
	
	##print(charActions.comboStep)

func AttackStep1():
	charActions.act_attack()
	LockInput = true
	await get_tree().create_timer(0.2).timeout
	comboWindow = true
	await get_tree().create_timer(0.25).timeout
	comboWindow = false
	
	if charActions.comboStep == charActions.ComboSteps.B1:
		LockInput = false
		charActions.reset_combo_step()

func AttackStep2():
	charActions.act_attack()
	LockInput = true
	await get_tree().create_timer(0.9).timeout
	comboWindow = true
	await get_tree().create_timer(0.1).timeout
	comboWindow = false
	
	if charActions.comboStep == charActions.ComboSteps.B2:
		LockInput = false
		charActions.reset_combo_step()

func AttackStep3():
	charActions.act_attack()
	LockInput = true
	await get_tree().create_timer(0.9).timeout
	LockInput = false
	charActions.reset_combo_step()

func Dive():
	if gameState.expendStamina(20):
		charActions.act_dive()
		if !velocity:
			velocity = -self.global_transform.basis.z * SPEED * 1.5
		else:
			velocity *= 1.5
		LockInput = true
		await get_tree().create_timer(1.0).timeout
		LockInput = false
	else:
		##print("Can't dive. Not enough stamina")
		pass

func Block():
	velocity = Vector3.ZERO
	charActions.act_block()
	LockInput = true
		
func _on_BlockBoxAxe_entered(area:Area3D):
	if area != HitBoxWp and area.name == "HitBox" and !lockDamage:
		var halfDmg = area.damage / 2
		if gameState.expendStamina(halfDmg * 1.75):
			gameState.takeDamage(halfDmg)
			lockDamage = true
			await get_tree().create_timer(0.3).timeout
			lockDamage = false
		else:
			gameState.stamina = 0
			gameState.takeDamage(area.damage)
			

func Heal():
	velocity = Vector3.ZERO
	LockInput = true
	if gameState.healCast == 0:
		##print("Cant cast. Out of uses")
		pass
	elif gameState.getHealth() == gameState.maxHealth:
		##print("Cant cast. Max health")
		pass
	else:
		charActions.act_cast()
		await get_tree().create_timer(0.5).timeout
		gameState.heal(50)
		gameState.healCast -= 1
	await get_tree().create_timer(0.7).timeout
	LockInput = false
