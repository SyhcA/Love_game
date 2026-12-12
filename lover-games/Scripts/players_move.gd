
extends CharacterBody2D

@export var speed: float = 150.0

func _physics_process(_delta):
	var direction = Vector2.ZERO

	direction.x = Input.get_axis("move_left", "move_right")
	direction.y = Input.get_axis("move_up", "move_down")

	direction = direction.normalized()

	velocity = direction * speed
	move_and_slide()
# Git test: проверка сохранения изменений
