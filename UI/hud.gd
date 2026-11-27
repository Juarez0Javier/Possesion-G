extends Control

@onready var gameState = get_tree().get_first_node_in_group("GameState")

@onready var healthBar = $'HealthBar'
@onready var staminaBar = $'StaminaBar'

@onready var bloodScreen = $'BloodScreen'
	
func _physics_process(_delta: float) -> void:
	healthBar.value = gameState.getHealth()
	staminaBar.value = gameState.getStamina()
	
func triggerBloodScreen():
	bloodScreen.visible = true
	await get_tree().create_timer(0.45).timeout
	bloodScreen.visible = false
	
	
