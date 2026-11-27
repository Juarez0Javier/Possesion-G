extends Node
class_name AssaultState

var maxHealth = 100.00
var maxStamina = 100.00

var health = 100.00
var stamina = 100.00

@onready var stTimer = $'StaminaTimer'
var stInterrupt = false

var healCast = 2

@onready var PC = $'../PC'
@onready var HUD = $'../HUD'
@onready var GOScreen = $'../GameOver'

func _ready() -> void:
	get_tree().paused = false

func _physics_process(_delta):
	
	if health <=0:
		GOScreen.visible = true
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	pass

func takeDamage(value:float):
	if getHealth() - value < 0:
		setHealth(0)
	else:
		setHealth(getHealth() - value)
	HUD.triggerBloodScreen()

func expendStamina(value:float) -> bool:
	if getStamina() - value < 0:
		print("Cant expend")
		return false
	else:
		setStamina(getStamina() - value)
		intr_stamina()
		stTimer.start()
		return true

func intr_stamina():
		stInterrupt = true
		await get_tree().create_timer(0.01).timeout
		stInterrupt = false

func heal(value:float):
	if getHealth() + value > maxHealth:
		setHealth(maxHealth)
	else:
		setHealth(getHealth() + value)

##Get & Set
func getStamina():
	return stamina
	
func setStamina(value:float):
	stamina = value

func getHealth():
	return health
	
func setHealth(value:float):
	health = value

func _on_stamina_timer_timeout() -> void:
	while (stamina < maxStamina && stInterrupt == false):
		await get_tree().create_timer(0.005).timeout
		setStamina(getStamina() + 0.50)
		
