extends Node

signal changed

const MAX_SLOTS := 15

# id -> { "data": ItemData, "count": int }
var items: Dictionary = {}

func add_item(data: ItemData, amount: int = 1) -> bool:
	if items.has(data.id):
		var slot = items[data.id]
		if slot.count + amount > data.max_stack:
			return false  # stack full
		slot.count += amount
	else:
		if items.size() >= MAX_SLOTS:
			return false  # inventory full
		items[data.id] = {"data": data, "count": amount}
	changed.emit()
	return true

func remove_item(id: StringName, amount: int = 1) -> bool:
	if not items.has(id) or items[id].count < amount:
		return false
	items[id].count -= amount
	if items[id].count <= 0:
		items.erase(id)
	changed.emit()
	return true

func get_count(id: StringName) -> int:
	return items[id].count if items.has(id) else 0
