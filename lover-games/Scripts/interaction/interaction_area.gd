extends Area2D
## Универсальная зона взаимодействия. Добавляется дочерним узлом к объекту,
## который реализует метод interact().

@export var prompt_text: String = "Взаимодействовать"
@export var interaction_enabled: bool = true

var player_inside: bool = false


func _ready() -> void:
	add_to_group("interaction_areas")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Players"):
		player_inside = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Players"):
		player_inside = false


func interact() -> void:
	if not interaction_enabled or not player_inside:
		return

	var target := get_parent()
	if target != null and target.has_method("interact"):
		target.interact()
