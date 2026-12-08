extends CharacterBody2D

@export var speed: float = 100.0
@export var sprint_multiplier: float = 1.6

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var pickup_area: Area2D = $PickupArea

const MAX_COMBO := 3
var combo_step := 0
var combo_queued := false

var facing := "forward"   # direction that the player is facing "forward", "back" or "side"
var is_attacking := false



func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pickup"):
		_try_pickup()

func _try_pickup() -> void:
	var nearest: WorldItem = null
	var best_dist := INF
	for area in pickup_area.get_overlapping_areas():
		if area is WorldItem:
			var d := global_position.distance_to(area.global_position)
			if d < best_dist:
				best_dist = d
				nearest = area
	if nearest:
		nearest.collect()
		
	## Approaching the items for inventory pickups, seeing a popup label
func _ready() -> void:
	animated_sprite_2d.animation_finished.connect(_on_animation_finished)
	
	pickup_area.area_entered.connect(_on_pickup_area_entered)
	pickup_area.area_exited.connect(_on_pickup_area_exited)

## Promt is the F label that hovers over the items
func _on_pickup_area_entered(area: Area2D) -> void:
	if area is WorldItem:
		area.set_prompt(true)

#after pickup, the label also disappears
func _on_pickup_area_exited(area: Area2D) -> void:
	if area is WorldItem:
		area.set_prompt(false)
	
func _physics_process(_delta: float) -> void:
	# attack moves, switching between the slash style and direction
	if Input.is_action_just_pressed("double_slash") and not is_attacking:
		combo_step = 0
		attack("double_slash")
	elif Input.is_action_just_pressed("attack"):
		if not is_attacking:
			combo_step = 1
			attack("slash_1")
		elif combo_step < MAX_COMBO:
			combo_queued = true

	# Pickup (need to re-write, this script didn't work with my pickups)
	#if Input.is_action_just_pressed("pickup"):
		#try_pickup()

	# Basic movements around the game, NO GRAVITY, use vector
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var current_speed := speed
	if Input.is_action_pressed("sprint"):
		current_speed *= sprint_multiplier
	velocity = direction * current_speed
	move_and_slide()

	# flipping the player sprite when changing directions
	if direction != Vector2.ZERO:
		if abs(direction.x) >= abs(direction.y):
			facing = "side"
		elif direction.y < 0:
			facing = "back"
		else:
			facing = "forward"

		if direction.x != 0:
			animated_sprite_2d.flip_h = direction.x < 0
		else:
			animated_sprite_2d.flip_h = false

	# --- Idle / run ---
	if direction == Vector2.ZERO:
		if facing == "back":
			animated_sprite_2d.play("idle_backward")
		else:
			animated_sprite_2d.play("idle_forward")
	else:
		match facing:
			"side":
				animated_sprite_2d.play("running_side")
			"back":
				animated_sprite_2d.play("running_back")
			_:
				animated_sprite_2d.play("running_forward")

func attack(anim_name: String) -> void:
	if not animated_sprite_2d.sprite_frames.has_animation(anim_name):
		push_warning("Missing animation: " + anim_name)
		return
	is_attacking = true
	animated_sprite_2d.play(anim_name)

func _on_animation_finished() -> void:
	var next := "slash_%d" % (combo_step + 1)
	if combo_queued and combo_step < MAX_COMBO \
			and animated_sprite_2d.sprite_frames.has_animation(next):
		combo_queued = false
		combo_step += 1
		attack(next)
	else:
		combo_step = 0
		combo_queued = false
		is_attacking = false

#func try_pickup() -> void:
	#var nearest: PickupItem = null
	#var best := INF
	#for area in pickup_area.get_overlapping_areas():
		#if area is PickupItem:
			#var d := global_position.distance_squared_to(area.global_position)
			#if d < best:
				#best = d
				#nearest = area
	#if nearest:
		#nearest.collect()
