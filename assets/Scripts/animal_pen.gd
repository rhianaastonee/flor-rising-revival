extends Node2D

signal pig_returned(total: int)
signal all_pigs_returned

@export var pig_item_id: StringName = &"escaped_pig"  # must match the escaped pig's ItemData Id
@export var returned_pig_scene: PackedScene           # your piggy scene
@export var total_needed: int = 10

@onready var drop_zone: Area2D = $DropZone
@onready var prompt: Label = $Prompt
@onready var spots: Array = $AnimalSpots.get_children()

var returned := 0
var player_inside := false

func _ready() -> void:
	prompt.visible = false
	drop_zone.body_entered.connect(_on_body_entered)
	drop_zone.body_exited.connect(_on_body_exited)
	Inventory.changed.connect(_update_prompt)

func _on_body_entered(body: Node2D) -> void:
	print("entered: ", body.name)
	if body.name == "Player":
		player_inside = true
		print("pigs in bag: ", Inventory.get_count(pig_item_id))
		_update_prompt()

func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		player_inside = false
		prompt.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if player_inside and event.is_action_pressed("pickup"):
		_return_pig()

func _update_prompt() -> void:
	prompt.visible = player_inside and Inventory.get_count(pig_item_id) > 0

func _return_pig() -> void:
	if returned >= spots.size():
		return
	if not Inventory.remove_item(pig_item_id, 1):
		return  # player isn't carrying a pig
	var pig = returned_pig_scene.instantiate()
	add_child(pig)
	pig.global_position = spots[returned].global_position
	returned += 1
	pig_returned.emit(returned)
	_update_prompt()
	if returned >= total_needed:
		all_pigs_returned.emit()
