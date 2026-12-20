
extends CharacterBody2D

@export var speed: float = 150.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var last_direction: String = "down"


func _physics_process(_delta: float) -> void:

	var direction := Vector2.ZERO

	if Input.is_action_pressed("move_up"):
		direction = Vector2.UP
		last_direction = "up"

	elif Input.is_action_pressed("move_down"):
		direction = Vector2.DOWN
		last_direction = "down"

	elif Input.is_action_pressed("move_left"):
		direction = Vector2.LEFT
		last_direction = "left"

	elif Input.is_action_pressed("move_right"):
		direction = Vector2.RIGHT
		last_direction = "right"

	velocity = direction * speed

	if direction != Vector2.ZERO:
		sprite.play("walk_" + last_direction)
	else:
		sprite.play("idle_" + last_direction)

	move_and_slide()
