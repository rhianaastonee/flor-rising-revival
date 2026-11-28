extends CharacterBody2D

@export var speed: float = 100.0
@export var sprint_multiplier: float = 1.6

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var facing_forward := true   # true = facing the camera, false = facing away
var is_attacking := false

func _ready() -> void:
	animated_sprite_2d.animation_finished.connect(_on_animation_finished)

func _physics_process(_delta: float) -> void:
	# --- Attacks (checked first; the first match wins) ---
	if not is_attacking:
		if Input.is_action_just_pressed("double_slash"):
			attack("double_slash")
		elif Input.is_action_just_pressed("slash_2"):
			attack("slash_2")
		elif Input.is_action_just_pressed("slash_1"):
			attack("slash_1")

	# Stand still while an attack plays
	if is_attacking:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# --- Movement ---
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var current_speed := speed
	if Input.is_action_pressed("sprint"):
		current_speed *= sprint_multiplier
	velocity = direction * current_speed
	move_and_slide()

	# --- Facing ---
	if direction.x != 0:
		animated_sprite_2d.flip_h = direction.x < 0
	if direction.y < 0:
		facing_forward = false
	elif direction.y > 0:
		facing_forward = true

	# --- Idle / run ---
	if direction == Vector2.ZERO:
		if facing_forward:
			animated_sprite_2d.play("idle_forward")
		else:
			animated_sprite_2d.play("idle_backward")
	else:
		animated_sprite_2d.play("running_forward")

func attack(anim_name: String) -> void:
	is_attacking = true
	animated_sprite_2d.play(anim_name)

func _on_animation_finished() -> void:
	is_attacking = false
