
extends CharacterBody2D

@export_group("Movement")
@export var speed: float = 65.0
@export var follow_distance: float = 35.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var player: CharacterBody2D
var last_direction: String = "down"


func _ready() -> void:
	# Находим игрока по группе
	player = get_tree().get_first_node_in_group("Players")

	if player == null:
		push_warning("NPC: Игрок из группы Players не найден!")
		return

	# Разрешаем проходить сквозь игрока
	add_collision_exception_with(player)

	play_idle()


func _physics_process(_delta: float) -> void:

	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		play_idle()
		return

	# Расстояние до игрока
	var distance = global_position.distance_to(player.global_position)

	# Если подошли достаточно близко — останавливаемся
	if distance <= follow_distance:
		velocity = Vector2.ZERO
		play_idle()
		move_and_slide()
		return

	# Направление к игроку
	var difference = player.global_position - global_position
	var direction := Vector2.ZERO

	# Движение строго по одной оси
	if abs(difference.x) > abs(difference.y):
		direction.x = sign(difference.x)
	else:
		direction.y = sign(difference.y)

	# Запоминаем направление
	if direction.x > 0:
		last_direction = "right"
	elif direction.x < 0:
		last_direction = "left"
	elif direction.y > 0:
		last_direction = "down"
	elif direction.y < 0:
		last_direction = "up"

	velocity = direction * speed

	play_walk()

	# Столкновения с окружающим миром
	move_and_slide()


func play_walk() -> void:
	var animation = "walk_" + last_direction

	if sprite.animation != animation:
		sprite.play(animation)


func play_idle() -> void:
	var animation = "idle_" + last_direction

	if sprite.animation != animation:
		sprite.play(animation)
