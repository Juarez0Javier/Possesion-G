extends Node3D

#Transition Properties
@export var run: bool = false
@export var block: bool = false

@export var input: inputMap
enum inputMap {NONE, ATK, DIVE, CAST}

@export var comboStep:ComboSteps = ComboSteps.N
enum ComboSteps {N, B1, B2, B3}

	
func act_run():
	run = false
	run = true
	await get_tree().create_timer(0.1).timeout
	run = false

func act_attack():
	input = inputMap.ATK
	await get_tree().create_timer(0.5).timeout
	input = inputMap.NONE
	
func cycle_combo_step():
	@warning_ignore("int_as_enum_without_cast")
	comboStep += 1
	if comboStep > ComboSteps.values().size():
		reset_combo_step()
		
func reset_combo_step():
	comboStep = ComboSteps.N
	
func act_cast():
	input = inputMap.NONE
	input = inputMap.CAST
	await get_tree().create_timer(0.1).timeout
	input = inputMap.NONE

func act_dive():
	##input = inputMap.NONE
	input = inputMap.DIVE
	await get_tree().create_timer(0.1).timeout
	input = inputMap.NONE

func act_block():
	block = true
	await get_tree().create_timer(0.1).timeout
	block = false
