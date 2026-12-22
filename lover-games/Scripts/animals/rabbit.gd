extends Node2D
## Заготовка поведения зайца. Когда будут готовы спрайты, добавь в AnimatedSprite2D
## анимации "hop", "eat" и при желании "pet".

@export var dialogue_lines: Array[String] = [
	"Зайчик осторожно посмотрел на тебя.",
	"Кажется, ему понравилось поглаживание!"
]
@export var eat_duration: float = 3.5
@export var hop_duration: float = 1.1

@onready var visual: Node2D = $Visual
@onready var sprite: AnimatedSprite2D = $Visual/AnimatedSprite2D

var state: String = "eat"
var state_time: float = 0.0
var is_being_petted: bool = false


func _ready() -> void:
	_set_state("eat")


func _process(delta: float) -> void:
	if is_being_petted:
		visual.position.y = move_toward(visual.position.y, 0.0, delta * 20.0)
		return

	state_time += delta
	if state == "eat":
		visual.position.y = sin(Time.get_ticks_msec() * 0.004) * 0.6
		if state_time >= eat_duration:
			_set_state("hop")
	else:
		var progress := clampf(state_time / hop_duration, 0.0, 1.0)
		visual.position.y = -sin(progress * PI) * 7.0
		if state_time >= hop_duration:
			_set_state("eat")


func _set_state(next_state: String) -> void:
	state = next_state
	state_time = 0.0
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(next_state):
		sprite.play(next_state)


func interact() -> void:
	if is_being_petted:
		return
	is_being_petted = true
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation("pet"):
		sprite.play("pet")
	var manager := get_tree().get_first_node_in_group("park_interaction_manager")
	if manager != null:
		manager.show_dialogue(dialogue_lines, self)


func end_interaction() -> void:
	is_being_petted = false
	_set_state("eat")
