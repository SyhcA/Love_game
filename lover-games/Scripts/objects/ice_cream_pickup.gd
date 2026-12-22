extends Node2D
## Подбираемый предмет. Для каждого стаканчика создаётся отдельный экземпляр сцены.

@export var item_title: String = "Мороженое"
@export_multiline var item_description: String = "Здесь позже появится описание и фотографии."
@export var item_photo: Texture2D

@onready var interaction_area: Area2D = $InteractionArea
@onready var visual: Node2D = $Visual

var is_picked_up: bool = false


func interact() -> void:
	if is_picked_up:
		return
	is_picked_up = true
	interaction_area.interaction_enabled = false
	interaction_area.set_deferred("monitoring", false)
	visual.hide()

	var manager := get_tree().get_first_node_in_group("park_interaction_manager")
	if manager != null:
		manager.show_item_card(item_title, item_description, item_photo)


func restore_item() -> void:
	is_picked_up = false
	visual.show()
	interaction_area.interaction_enabled = true
	interaction_area.set_deferred("monitoring", true)
