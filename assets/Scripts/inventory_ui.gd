extends Control

@onready var slots: Array = $NinePatchRect/GridContainer.get_children()



func _ready() -> void:
	Inventory.changed.connect(refresh)
	refresh()
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		visible = not visible
		
func refresh() -> void:
	for slot in slots:
		slot.clear()
	for id in Inventory.items:
		var entry = Inventory.items[id]
		var idx: int = entry.data.slot_index
		if idx >= 0 and idx < slots.size():
			slots[idx].set_item(entry.data, entry.count)

func toggle() -> void:
	visible = not visible





func _on_bag_button_pressed() -> void:
	pass # Replace with function body.
