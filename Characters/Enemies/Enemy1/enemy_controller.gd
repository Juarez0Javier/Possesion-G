extends Node

var Player
var Enemy

var HitTH = 1.5

var lockAct = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Player = get_tree().get_first_node_in_group("Player")
	Enemy = get_parent()
	pass # Replace with function body.

func _physics_process(_delta: float) -> void:
	
	Enemy.velocity.x = 0
	Enemy.velocity.z = 0
	
	if !Enemy.LockInput and Enemy.global_position.distance_squared_to(Player.global_position) < 75:
		
		Enemy.Move((Player.position-Enemy.position).normalized())
		if Enemy.velocity.x == 0 and Enemy.velocity.z == 0:
			Enemy.look_at(Enemy.global_transform.basis.z)
		else:
			Enemy.look_at(Player.position)
		
		if !lockAct:
			Act()

func Act():
	if Enemy.position.distance_to(Player.position) <= HitTH:
		match (randi_range(0,3)):
			0,1,2:
				##print("Light")
				Enemy.LightAttack()
			3:
				##print("HeavyAttack")
				Enemy.HeavyAttack()
		
		lockAct = true
		await get_tree().create_timer(randf_range(1,3)).timeout
		lockAct = false
