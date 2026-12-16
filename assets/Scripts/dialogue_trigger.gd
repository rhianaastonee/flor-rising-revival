extends Area2D
class_name DialogueTrigger

@export_multiline var lines: Array[String] = ["Hello there!"]
@export var one_shot: bool = true

var triggered := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if triggered and one_shot:
		return
	if body.name != "Player":   # change if your player node is named differently
		return
	triggered = true
	var box = get_tree().get_first_node_in_group("dialogue_box")
	if box:
		box.show_dialogue(lines)
	else:
		print("No dialogue box found")
