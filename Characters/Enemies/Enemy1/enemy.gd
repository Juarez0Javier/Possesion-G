extends CharacterBody3D

const SPEED = 0.75

var LockInput = false

# Health
var health = 100
@onready var HealthBar = $'Sprite3D/SubViewport/ProgressBar'

# HurtBox & HitBox
@onready var HurtBox = $"Enemy/Armature/Skeleton3D/HurtAtt/HurtBox"
@onready var HitBoxLeft = $"Enemy/Armature/Skeleton3D/LeftArmHitAtt/HitBox"
@onready var HitBoxRight = $"Enemy/Armature/Skeleton3D/RightArmHitAtt/HitBox"

func _ready() -> void:
	
	# Connect Hurt
	HurtBox.area_entered.connect(_on_HurtBox_entered)
	
	# Siseabli Hit Boxes
	HitBoxLeft.get_node("CollisionShape3D").disabled = true
	HitBoxRight.get_node("CollisionShape3D").disabled = true

func _physics_process(delta: float) -> void:
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	move_and_slide()
		
	# Handle HealthBar
	HealthBar.value = health
	
	if !LockInput:
		if velocity.x != 0 && velocity.z != 0:
			$"Enemy/AnimationPlayer".play("Walk")
		else:
			$"Enemy/AnimationPlayer".play("Idle")
	

#Test Inputs
func _unhandled_input(event):
	if event is InputEventKey:
		if event.pressed and event.keycode == KEY_1:
			LightAttack()
		elif event.pressed and event.keycode == KEY_2:
			HeavyAttack()

func Move(direction):
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	
func LightAttack():
	
	LockInput = true
	$"Enemy/AnimationPlayer".play("Light Attack")
	$"Enemy/AnimationPlayer".seek(0.5,true)
	
	# Enable HitBox = 1.0 Seconds
	await get_tree().create_timer(0.5).timeout
	HitBoxRight.get_node("CollisionShape3D").disabled = false
	
	# Disable HitBox = 1.21 Seconds
	await get_tree().create_timer(0.2).timeout
	HitBoxRight.get_node("CollisionShape3D").disabled = true
	
	# Earliest Cancel = 1.75 Seconds
	await get_tree().create_timer(0.54).timeout
	LockInput = false
	
func HeavyAttack():
	LockInput = true
	$"Enemy/AnimationPlayer".play("Heavy Attack")
	$"Enemy/AnimationPlayer".seek(0.55,true)
	
	#Time Scale x0.5 = 0.55 Seconds
	$"Enemy/AnimationPlayer".speed_scale = 0.5
	
	#Time Scale x0.25 = 0.75 Seconds
	await get_tree().create_timer(0.25 * 2).timeout
	$"Enemy/AnimationPlayer".speed_scale = 0.25
	
	#Time Scale x1 = 1 Seconds
	await get_tree().create_timer(0.25 * 4).timeout
	$"Enemy/AnimationPlayer".speed_scale = 1
	
	#Enable HitBox = 1.32 Seconds
	await get_tree().create_timer(0.32).timeout
	HitBoxLeft.get_node("CollisionShape3D").disabled = false
	
	#Disable HitBox = 1.42 Seconds
	await get_tree().create_timer(0.10).timeout
	HitBoxLeft.get_node("CollisionShape3D").disabled = true
	
	# Earliest Cancel = 2.42 Seconds
	await get_tree().create_timer(1.0).timeout
	LockInput = false
	
func Stall(secs:float):
	$"Enemy/AnimationPlayer".play("Idle")
	LockInput = true
	await get_tree().create_timer(secs).timeout
	LockInput = false
	
func _on_HurtBox_entered(area:Area3D):
	if area != HitBoxLeft and area != HitBoxRight and area.name == "HitBox":
		if area.damageTo == area.DamageTarget.ENEMY:
			health -= area.damage
			if health <= 0:
				visible = false
				set_deferred("process_mode",Node.PROCESS_MODE_DISABLED)
				$TargetPoint.remove_from_group("Target")
