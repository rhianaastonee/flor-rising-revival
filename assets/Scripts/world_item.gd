class_name WorldItem
extends Area2D

#Made an ItemDate custom new resource to use for all pickup items
@export var item_data: ItemData
@export var amount: int = 1

func collect() -> void:
	if Inventory.add_item(item_data, amount):
		queue_free()
	else:
		print("Inventory full!")
		
	
#When the player is near a pickup item, a label pops up with F, signaling to press F to pick

var prompt: Label

func _ready() -> void:
	prompt = Label.new()
	prompt.text = "F"
	prompt.visible = false
	prompt.z_index = 10
	prompt.position = Vector2(-4, -22)  # how high above sprite the label sits
	prompt.add_theme_font_size_override("font_size", 12)
	add_child(prompt)

func set_prompt(on: bool) -> void:
	prompt.visible = on
