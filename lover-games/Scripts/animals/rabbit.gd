extends Node2D
## Заяц живёт своей жизнью: ест траву и периодически подпрыгивает.
## Нажатие E рядом с ним передаёт взаимодействие NPC — заяц не начинает
## собственный диалог и не меняет поведение.

@export var eat_duration: float = 3.5
@export var hop_duration: float = 1.1

@onready var visual: Node2D = $Visual
@onready var sprite: AnimatedSprite2D = $Visual/AnimatedSprite2D

var state: String = "eat"
var state_time: float = 0.0


func _ready() -> void:
	_set_state("eat")


func _process(delta: float) -> void:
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
	var npc := get_tree().get_first_node_in_group("park_npcs")
	if npc == null:
		push_warning("Заяц: NPC из группы park_npcs не найден.")
		return
	if npc.has_method("interact"):
		npc.interact()
