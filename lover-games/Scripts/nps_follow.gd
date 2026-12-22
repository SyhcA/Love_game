
extends CharacterBody2D

@export_group("Movement")
@export var speed: float = 65.0
@export var follow_distance: float = 35.0
@export var turn_delay: float = 0.18

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var player: CharacterBody2D
var last_direction: String = "down"

var move_direction: Vector2 = Vector2.ZERO
var pending_direction: Vector2 = Vector2.ZERO
var pending_time: float = 0.0
var is_talking: bool = false


func _ready() -> void:
	player = get_tree().get_first_node_in_group("Players") as CharacterBody2D

	if player == null:
		push_warning("NPC: Игрок из группы Players не найден!")
		return

	add_collision_exception_with(player)
	play_idle()


func _physics_process(delta: float) -> void:
	if is_talking:
		velocity = Vector2.ZERO
		play_idle()
		move_and_slide()
		return
	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		play_idle()
		move_and_slide()
		return

	var difference = player.global_position - global_position
	var distance = difference.length()

	if distance <= follow_distance:
		velocity = Vector2.ZERO
		move_direction = Vector2.ZERO
		pending_direction = Vector2.ZERO
		pending_time = 0.0
		play_idle()
		move_and_slide()
		return

	var desired_direction := Vector2.ZERO

	if abs(difference.x) > abs(difference.y):
		desired_direction.x = sign(difference.x)
	else:
		desired_direction.y = sign(difference.y)

	# Если направление изменилось — начинаем отсчёт задержки
	if desired_direction != move_direction:

		if move_direction == Vector2.ZERO:
			move_direction = desired_direction

		else:
			if pending_direction != desired_direction:
				pending_direction = desired_direction
				pending_time = 0.0

			pending_time += delta

			if pending_time >= turn_delay:
				move_direction = desired_direction
				pending_direction = Vector2.ZERO
				pending_time = 0.0

	else:
		pending_direction = Vector2.ZERO
		pending_time = 0.0

	# Определяем направление анимации
	if move_direction.x > 0:
		last_direction = "right"
	elif move_direction.x < 0:
		last_direction = "left"
	elif move_direction.y > 0:
		last_direction = "down"
	elif move_direction.y < 0:
		last_direction = "up"

	velocity = move_direction * speed

	play_walk()
	move_and_slide()


func play_walk() -> void:
	var animation = "walk_" + last_direction

	if sprite.animation != animation:
		sprite.play(animation)


func play_idle() -> void:
	var animation = "idle_" + last_direction

	if sprite.animation != animation:
		sprite.play(animation)


func interact() -> void:
	if is_talking:
		return
	is_talking = true
	velocity = Vector2.ZERO
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation("lover_right"):
		sprite.play("lover_right")
	else:
		if sprite.sprite_frames != null and sprite.sprite_frames.has_animation("idle_right"):
			sprite.play("idle_right")
	var manager := get_tree().get_first_node_in_group("park_interaction_manager")
	if manager != null:
		manager.show_dialogue(["Здесь позже появится твой текст диалога."], self)


func end_interaction() -> void:
	is_talking = false
	play_idle()
