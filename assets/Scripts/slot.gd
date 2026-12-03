extends Panel

@onready var icon: TextureRect = $Icon
@onready var count_label: Label = $Count

func set_item(data: ItemData, count: int) -> void:
	icon.texture = data.icon
	count_label.text = str(count) if count > 1 else ""

func clear() -> void:
	icon.texture = null
	count_label.text = ""
