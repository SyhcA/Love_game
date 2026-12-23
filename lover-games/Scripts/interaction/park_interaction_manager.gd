extends CanvasLayer
## Общий менеджер взаимодействий и интерфейса первой локации.
## E запускает ближайшее взаимодействие, продвигает диалог или закрывает записку.

var current_area: Area2D
var active_dialogue_source: Node
var dialogue_lines: Array[String] = []
var dialogue_index: int = 0
var overlay_mode: String = ""

var prompt_label: Label
var panel: PanelContainer
var title_label: Label
var body_label: RichTextLabel
var photo: TextureRect
var photo_placeholder: Label
var hint_label: Label
var dialogue_panel_style: StyleBoxFlat
var note_panel_style: StyleBoxFlat


func _ready() -> void:
	add_to_group("park_interaction_manager")
	_build_interface()


func _process(_delta: float) -> void:
	if overlay_mode != "":
		prompt_label.hide()
		return

	current_area = _find_nearest_available_area()
	if current_area == null:
		prompt_label.hide()
	else:
		prompt_label.text = "E — " + current_area.prompt_text
		prompt_label.show()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo or key_event.keycode != KEY_E:
		return

	if overlay_mode == "dialogue":
		_advance_dialogue()
		get_viewport().set_input_as_handled()
	elif overlay_mode == "item":
		_close_overlay()
		get_viewport().set_input_as_handled()
	elif is_instance_valid(current_area):
		current_area.interact()
		get_viewport().set_input_as_handled()


func _find_nearest_available_area() -> Area2D:
	var nearest: Area2D
	var nearest_distance := INF
	var player := get_tree().get_first_node_in_group("Players") as Node2D
	if player == null:
		return null

	for node in get_tree().get_nodes_in_group("interaction_areas"):
		var area := node as Area2D
		if not is_instance_valid(area):
			continue
		if not area.player_inside or not area.interaction_enabled:
			continue
		var distance := player.global_position.distance_squared_to(area.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = area
	return nearest


func show_dialogue(lines: Array[String], source: Node = null) -> void:
	if lines.is_empty():
		lines = ["Здесь позже появится текст диалога."]
	dialogue_lines = lines
	dialogue_index = 0
	active_dialogue_source = source
	overlay_mode = "dialogue"

	_set_dialogue_layout()
	photo.hide()
	photo_placeholder.hide()
	title_label.text = "Диалог"
	title_label.add_theme_color_override("font_color", Color("#ffd6e6"))
	body_label.text = dialogue_lines[dialogue_index]
	body_label.add_theme_color_override("default_color", Color("#fff8ee"))
	hint_label.text = "E — продолжить"
	hint_label.add_theme_color_override("font_color", Color("#e8bfd0"))
	panel.show()
	prompt_label.hide()


func show_item_card(item_title: String, description: String, item_photo: Texture2D = null) -> void:
	overlay_mode = "item"
	_set_note_layout()

	title_label.text = "Записка"
	title_label.add_theme_color_override("font_color", Color("#684b39"))
	body_label.text = item_title + "\n\n" + description
	body_label.add_theme_color_override("default_color", Color("#49392e"))

	if item_photo == null:
		photo.hide()
		photo_placeholder.show()
	else:
		photo.texture = item_photo
		photo.show()
		photo_placeholder.hide()

	hint_label.text = "E — закрыть записку"
	hint_label.add_theme_color_override("font_color", Color("#8a6b55"))
	panel.show()
	prompt_label.hide()


func _set_dialogue_layout() -> void:
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 24
	panel.offset_top = -132
	panel.offset_right = -24
	panel.offset_bottom = -16
	panel.add_theme_stylebox_override("panel", dialogue_panel_style)


func _set_note_layout() -> void:
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -190
	panel.offset_top = -155
	panel.offset_right = 190
	panel.offset_bottom = 155
	panel.add_theme_stylebox_override("panel", note_panel_style)


func _advance_dialogue() -> void:
	dialogue_index += 1
	if dialogue_index >= dialogue_lines.size():
		_close_overlay()
	else:
		body_label.text = dialogue_lines[dialogue_index]


func _close_overlay() -> void:
	panel.hide()
	overlay_mode = ""
	dialogue_lines.clear()
	if is_instance_valid(active_dialogue_source) and active_dialogue_source.has_method("end_interaction"):
		active_dialogue_source.end_interaction()
	active_dialogue_source = null
	_set_dialogue_layout()


func _build_interface() -> void:
	prompt_label = Label.new()
	prompt_label.position = Vector2(12, 318)
	prompt_label.size = Vector2(616, 28)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 16)
	prompt_label.add_theme_color_override("font_color", Color("#fff4d8"))
	prompt_label.add_theme_color_override("font_shadow_color", Color("#443044"))
	prompt_label.add_theme_constant_override("shadow_offset_x", 2)
	prompt_label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(prompt_label)
	prompt_label.hide()

	panel = PanelContainer.new()

	dialogue_panel_style = StyleBoxFlat.new()
	dialogue_panel_style.bg_color = Color(0.16, 0.12, 0.19, 0.96)
	dialogue_panel_style.border_color = Color("#f2c5d8")
	dialogue_panel_style.set_border_width_all(3)
	dialogue_panel_style.set_corner_radius_all(8)

	note_panel_style = StyleBoxFlat.new()
	note_panel_style.bg_color = Color("#fff1d2")
	note_panel_style.border_color = Color("#b9855c")
	note_panel_style.set_border_width_all(3)
	note_panel_style.set_corner_radius_all(4)
	note_panel_style.shadow_color = Color(0, 0, 0, 0.28)
	note_panel_style.shadow_size = 8
	note_panel_style.set_content_margin_all(14)

	_set_dialogue_layout()
	panel.add_theme_stylebox_override("panel", dialogue_panel_style)
	add_child(panel)
	panel.hide()

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	panel.add_child(content)

	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 20)
	title_label.add_theme_color_override("font_color", Color("#ffd6e6"))
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title_label)

	photo = TextureRect.new()
	photo.custom_minimum_size = Vector2(300, 120)
	photo.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	content.add_child(photo)
	photo.hide()

	photo_placeholder = Label.new()
	photo_placeholder.text = "МЕСТО ДЛЯ ФОТОГРАФИИ"
	photo_placeholder.custom_minimum_size = Vector2(300, 120)
	photo_placeholder.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	photo_placeholder.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	photo_placeholder.add_theme_color_override("font_color", Color("#9b8067"))
	photo_placeholder.add_theme_font_size_override("font_size", 12)
	content.add_child(photo_placeholder)
	photo_placeholder.hide()

	body_label = RichTextLabel.new()
	body_label.fit_content = true
	body_label.scroll_active = false
	body_label.custom_minimum_size = Vector2(0, 42)
	body_label.add_theme_font_size_override("normal_font_size", 15)
	body_label.add_theme_color_override("default_color", Color("#fff8ee"))
	content.add_child(body_label)

	hint_label = Label.new()
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint_label.add_theme_font_size_override("font_size", 12)
	hint_label.add_theme_color_override("font_color", Color("#e8bfd0"))
	content.add_child(hint_label)
