extends Control   # match your root node's type

@onready var label: Label = $DialogueText

func _ready() -> void:
	visible = false

# paste show_dialogue() and _wait_for_advance() here

func show_dialogue(lines: Array[String]) -> void:
	print("lines received: ", lines.size(), " -> ", lines)
	visible = true
	for line in lines:
		label.text = line
		label.visible_ratio = 0.0
		var tween := create_tween()
		tween.tween_property(label, "visible_ratio", 1.0, line.length() / 30.0)
		await tween.finished
		await _wait_for_advance()
	visible = false

func _wait_for_advance() -> void:
	while true:
		await get_tree().process_frame
		if Input.is_action_just_pressed("advance_dialogue"):
			return
