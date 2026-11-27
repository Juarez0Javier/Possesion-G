extends Control

@onready var gameState:AssaultState = get_tree().get_first_node_in_group("GameState")

@onready var healthBar = $'HealthBar'
@onready var staminaBar = $'StaminaBar'

@onready var healLabel = $'HealCountLabel'
@onready var healIcon = $'HealIcon/HealRoyal2'
var greyScaleMat = load("res://Shaders/M_greyscale_shader.tres")

@onready var bloodScreen = $'BloodScreen'
	
func _physics_process(_delta: float) -> void:
	healthBar.value = gameState.getHealth()
	staminaBar.value = gameState.getStamina()
	healLabel.text = str(gameState.healCast)
	if gameState.healCast == 0:
		healIcon.material = greyScaleMat
	
func triggerBloodScreen():
	bloodScreen.visible = true
	await get_tree().create_timer(0.45).timeout
	bloodScreen.visible = false
	
	
