extends Node

@export var sprite: AnimatedSprite2D
@export var walk_animation: StringName = &"walk"
@export var speed: float = 20.0
@export var distance: float = 48.0
@export var faces_right_by_default: bool = true

var direction := 1
var start_x: float
@onready var body: Node2D = get_parent()

func _ready() -> void:
	start_x = body.position.x
	sprite.play(walk_animation)

func _process(delta: float) -> void:
	body.position.x += speed * direction * delta
	if body.position.x > start_x + distance:
		direction = -1
	elif body.position.x < start_x - distance:
		direction = 1
	sprite.flip_h = (direction < 0) if faces_right_by_default else (direction > 0)
