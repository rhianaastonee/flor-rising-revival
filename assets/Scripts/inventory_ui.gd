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
	var i := 0
	for id in Inventory.items:
		if i >= slots.size():
			break
		var slot_data = Inventory.items[id]
		slots[i].set_item(slot_data.data, slot_data.count)
		i += 1
	while i < slots.size():
		slots[i].clear()
		i += 1
