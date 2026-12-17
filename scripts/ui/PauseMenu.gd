class_name PauseMenu
extends CanvasLayer
## Esc / locket_map (M/Tab) Pause Menu housing the 3-slot Memory Locket,
## color-coded visited-room World Map (zero chest icons until Phase 3),
## and manual Save/Load controls (REQ-03, REQ-03-F1, INV-3).

signal closed
signal load_slot_requested(slot_name: String)

const LOCKET_SLOTS := [
	{
		"clue_id": "clue_sunflower_necklace",
		"label_key": "LOCKET_CLUE_1_SHORT",
		"texture": preload("res://assets/sprites/sunflower_necklace.png"),
	},
	{
		"clue_id": "clue_straw_hat",
		"label_key": "LOCKET_CLUE_2_SHORT",
		"texture": preload("res://assets/sprites/straw_hat_clue.png"),
	},
	{
		"clue_id": "clue_star_bow",
		"label_key": "LOCKET_CLUE_3_SHORT",
		"texture": null,
	},
]

const SLOT_TITLE_KEYS := {
	"autosave": "SAVE_SLOT_AUTOSAVE",
	"slot_1": "SAVE_SLOT_1",
	"slot_2": "SAVE_SLOT_2",
}

var _locket_states: Array[Dictionary] = []
var _displayed_map_rooms: Array[String] = []
var _displayed_chest_icons: int = 0
var _save_buttons: Dictionary = {}
var _load_buttons: Dictionary = {}

@onready var root: Control = $Root
@onready var panel: PanelContainer = $Root/Center/Panel
@onready var title_label: Label = $Root/Center/Panel/Margin/VBox/Header/TitleLabel
@onready var hint_label: Label = $Root/Center/Panel/Margin/VBox/Header/HintLabel
@onready var resume_button: Button = $Root/Center/Panel/Margin/VBox/Header/ResumeButton
@onready var locket_header: Label = $Root/Center/Panel/Margin/VBox/Columns/LeftCol/LocketHeader
@onready var locket_row: HBoxContainer = $Root/Center/Panel/Margin/VBox/Columns/LeftCol/LocketRow
@onready var saves_header: Label = $Root/Center/Panel/Margin/VBox/Columns/LeftCol/SavesHeader
@onready var saves_list: VBoxContainer = $Root/Center/Panel/Margin/VBox/Columns/LeftCol/SavesList
@onready var map_header: Label = $Root/Center/Panel/Margin/VBox/Columns/RightCol/MapHeader
@onready var map_canvas: Control = $Root/Center/Panel/Margin/VBox/Columns/RightCol/MapFrame/MapCanvas
@onready var map_current_label: Label = $Root/Center/Panel/Margin/VBox/Columns/RightCol/MapCurrentLabel
@onready var notice_label: Label = $Root/Center/Panel/Margin/VBox/NoticeLabel


func _ready() -> void:
	root.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
	panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
	map_canvas.layout_direction = Control.LAYOUT_DIRECTION_LTR
	root.visible = false
	notice_label.visible = false
	set_process_input(false)
	resume_button.pressed.connect(close)
	map_canvas.draw.connect(_on_map_canvas_draw)


func is_open() -> bool:
	return root.visible


func open() -> void:
	clear_notice()
	refresh()
	root.visible = true
	set_process_input(true)
	resume_button.grab_focus()


func close() -> void:
	if not is_open():
		return
	root.visible = false
	set_process_input(false)
	closed.emit()


func refresh() -> void:
	title_label.text = Loc.tr_safe("PAUSE_TITLE")
	hint_label.text = Loc.tr_safe("PAUSE_HINT")
	resume_button.text = Loc.tr_safe("PAUSE_RESUME")
	locket_header.text = Loc.tr_safe("PAUSE_TAB_LOCKET")
	saves_header.text = Loc.tr_safe("PAUSE_TAB_SAVES")
	map_header.text = Loc.tr_safe("PAUSE_TAB_MAP")
	_rebuild_locket()
	_rebuild_map()
	_rebuild_saves()


func show_notice(key: String, is_error: bool = false) -> void:
	if key.is_empty():
		clear_notice()
		return
	notice_label.text = Loc.tr_safe(key)
	notice_label.add_theme_color_override("font_color", Color(1.0, 0.62, 0.62, 1.0) if is_error else Color(0.74, 1.0, 0.78, 1.0))
	notice_label.visible = true


func clear_notice() -> void:
	notice_label.text = ""
	notice_label.visible = false


func get_locket_slot_states() -> Array[Dictionary]:
	return _locket_states.duplicate(true)


func get_displayed_map_rooms() -> Array[String]:
	return _displayed_map_rooms.duplicate()


func get_displayed_chest_icon_count() -> int:
	return _displayed_chest_icons


func save_to_slot(slot_name: String) -> bool:
	if SaveManager.save_slot(slot_name):
		SfxPlayer.play("chime")
		_rebuild_saves()
		var btn := _save_buttons.get(slot_name, null) as Button
		if btn != null:
			btn.grab_focus()
		else:
			resume_button.grab_focus()
		show_notice("SAVE_SUCCESS_NOTICE", false)
		return true
	show_notice("SAVE_ERR_WRITE", true)
	return false


func request_load_slot(slot_name: String) -> void:
	load_slot_requested.emit(slot_name)


func _rebuild_locket() -> void:
	for child in locket_row.get_children():
		locket_row.remove_child(child)
		child.queue_free()
	_locket_states.clear()

	for slot_def in LOCKET_SLOTS:
		var clue_id := String(slot_def["clue_id"])
		var collected := GameState.has_clue(clue_id)
		var tex: Texture2D = slot_def["texture"] as Texture2D if collected else null
		var label_text := Loc.tr_safe(String(slot_def["label_key"])) if collected else Loc.tr_safe("LOCKET_EMPTY_SLOT")

		_locket_states.append({
			"clue_id": clue_id,
			"collected": collected,
			"label_text": label_text,
			"has_texture": tex != null,
		})

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.24, 0.17, 0.38, 0.95) if collected else Color(0.11, 0.08, 0.2, 0.85)
		style.border_color = Color(1.0, 0.86, 0.36, 1.0) if collected else Color(0.45, 0.38, 0.62, 0.8)
		style.set_border_width_all(1)
		style.set_corner_radius_all(6)
		style.content_margin_left = 4.0
		style.content_margin_right = 4.0
		style.content_margin_top = 4.0
		style.content_margin_bottom = 4.0
		card.add_theme_stylebox_override("panel", style)

		var vbox := VBoxContainer.new()
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.add_theme_constant_override("separation", 2)
		card.add_child(vbox)

		var icon_center := CenterContainer.new()
		icon_center.custom_minimum_size = Vector2(24, 24)
		vbox.add_child(icon_center)

		if tex != null:
			var icon := TextureRect.new()
			icon.texture = tex
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon.custom_minimum_size = Vector2(22, 22)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon_center.add_child(icon)
		else:
			var placeholder := Label.new()
			placeholder.text = "★" if collected else "?"
			placeholder.add_theme_font_size_override("font_size", 14)
			placeholder.add_theme_color_override("font_color", Color(1.0, 0.88, 0.4, 1.0) if collected else Color(0.55, 0.5, 0.72, 1.0))
			icon_center.add_child(placeholder)

		var lbl := Label.new()
		lbl.text = label_text
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 8)
		lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84, 1.0) if collected else Color(0.7, 0.66, 0.82, 1.0))
		vbox.add_child(lbl)

		locket_row.add_child(card)


func _rebuild_map() -> void:
	_displayed_map_rooms.clear()
	_displayed_chest_icons = 0 # Chest markers stay 0 while GameState.has_treasure_compass == false (REQ-03).

	for room_id in RoomGraph.get_all_room_ids():
		if GameState.has_visited_room(room_id):
			_displayed_map_rooms.append(room_id)

	var current_info := RoomGraph.get_room(GameState.current_room_id)
	if not current_info.is_empty():
		var room_name := Loc.tr_safe(String(current_info.get("title_key", GameState.current_room_id)))
		var biome_key := RoomGraph.get_biome_title_key(String(current_info.get("biome", "")))
		var biome_name := Loc.tr_safe(biome_key) if not biome_key.is_empty() else ""
		if not biome_name.is_empty() and biome_name != room_name:
			map_current_label.text = "%s: %s — %s" % [Loc.tr_safe("MAP_CURRENT_MARKER"), biome_name, room_name]
		else:
			map_current_label.text = "%s: %s" % [Loc.tr_safe("MAP_CURRENT_MARKER"), room_name]
	else:
		map_current_label.text = ""

	map_canvas.queue_redraw()


func _on_map_canvas_draw() -> void:
	var canvas_size := map_canvas.size
	if canvas_size.x <= 4.0 or canvas_size.y <= 4.0:
		return

	var min_x := INF
	var max_x := -INF
	var min_y := INF
	var max_y := -INF
	for room_id in _displayed_map_rooms:
		var rinfo := RoomGraph.get_room(room_id)
		var gp: Vector2 = rinfo.get("map_pos", Vector2.ZERO) as Vector2
		min_x = minf(min_x, gp.x)
		max_x = maxf(max_x, gp.x)
		min_y = minf(min_y, gp.y)
		max_y = maxf(max_y, gp.y)
	if min_x == INF:
		return
	var avail_w := maxf(canvas_size.x - 16.0, 1.0)
	var avail_h := maxf(canvas_size.y - 28.0, 1.0)
	var cell_w := clampf(avail_w / maxf(max_x - min_x + 1.0, 1.0), 12.0, 34.0)
	var cell_h := clampf(avail_h / maxf(max_y - min_y + 1.0, 1.0), 12.0, 36.0)
	var node_w := clampf(cell_w * 0.7, 10.0, 24.0)
	var node_h := clampf(cell_h * 0.55, 8.0, 16.0)
	var content_w := (max_x - min_x) * cell_w
	var content_h := (max_y - min_y) * cell_h
	var grid_origin := Vector2(
		(canvas_size.x - content_w) * 0.5 - min_x * cell_w,
		(canvas_size.y - content_h) * 0.5 - min_y * cell_h - 4.0
	)

	# Draw connections between visited rooms first.
	var drawn_edges: Dictionary = {}
	for room_id in _displayed_map_rooms:
		var info := RoomGraph.get_room(room_id)
		var pos_a := _room_map_center(info, grid_origin, cell_w, cell_h)
		var conns: Array = info.get("connections", [])
		for target_id_var in conns:
			var target_id := String(target_id_var)
			if not _displayed_map_rooms.has(target_id):
				continue
			var edge_key := "%s-%s" % [room_id, target_id] if room_id < target_id else "%s-%s" % [target_id, room_id]
			if drawn_edges.has(edge_key):
				continue
			drawn_edges[edge_key] = true
			var target_info := RoomGraph.get_room(target_id)
			var pos_b := _room_map_center(target_info, grid_origin, cell_w, cell_h)
			var is_shortcut := (room_id == "room_5" and target_id == "room_1") or (room_id == "room_1" and target_id == "room_5")
			if is_shortcut:
				if not GameState.fairy_arch_unlocked:
					continue
				# Draw fairy arch arc beneath the main glade row.
				var mid_a := Vector2(pos_a.x, pos_a.y + 20.0)
				var mid_b := Vector2(pos_b.x, pos_b.y + 20.0)
				map_canvas.draw_line(pos_a, mid_a, Color(1.0, 0.88, 0.45, 0.7), 1.5)
				map_canvas.draw_line(mid_a, mid_b, Color(1.0, 0.88, 0.45, 0.7), 1.5)
				map_canvas.draw_line(mid_b, pos_b, Color(1.0, 0.88, 0.45, 0.7), 1.5)
			else:
				map_canvas.draw_line(pos_a, pos_b, Color(0.86, 0.82, 0.98, 0.85), 2.0)

	# Draw color-coded room nodes for visited rooms only.
	for room_id in _displayed_map_rooms:
		var info := RoomGraph.get_room(room_id)
		var center := _room_map_center(info, grid_origin, cell_w, cell_h)
		var rect := Rect2(center - Vector2(node_w * 0.5, node_h * 0.5), Vector2(node_w, node_h))
		var fill := RoomGraph.get_biome_color(String(info.get("biome", "glade")))
		var is_current := (room_id == GameState.current_room_id)
		map_canvas.draw_rect(rect, fill, true)
		map_canvas.draw_rect(rect, Color(1.0, 0.92, 0.35, 1.0) if is_current else Color(0.18, 0.14, 0.3, 1.0), false, 2.0 if is_current else 1.0)
		if is_current:
			# Bright Lily indicator dot in the current room.
			map_canvas.draw_circle(center, 3.5, Color(1.0, 0.96, 0.55, 1.0))
			map_canvas.draw_circle(center, 2.0, Color(1.0, 0.45, 0.75, 1.0))


func _room_map_center(info: Dictionary, origin: Vector2, cell_w: float, cell_h: float) -> Vector2:
	var gp: Vector2 = info.get("map_pos", Vector2.ZERO) as Vector2
	return origin + Vector2(gp.x * cell_w, gp.y * cell_h)


func _rebuild_saves() -> void:
	for child in saves_list.get_children():
		saves_list.remove_child(child)
		child.queue_free()
	_save_buttons.clear()
	_load_buttons.clear()

	for meta in SaveManager.list_slots_metadata():
		var slot_name := String(meta.get("slot", ""))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		saves_list.add_child(row)

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.clip_text = true
		lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		lbl.add_theme_font_size_override("font_size", 10)
		var slot_title := Loc.tr_safe(String(SLOT_TITLE_KEYS.get(slot_name, slot_name)))
		if bool(meta.get("valid", false)):
			var rid := String(meta.get("room_id", ""))
			var rinfo := RoomGraph.get_room(rid)
			var rtitle := Loc.tr_safe(String(rinfo.get("title_key", rid))) if not rinfo.is_empty() else rid
			lbl.text = "%s (%s)" % [slot_title, rtitle]
		elif bool(meta.get("corrupt", false)):
			var err_key := String(meta.get("error_key", "SAVE_ERR_CORRUPT"))
			lbl.text = "%s (%s)" % [slot_title, Loc.tr_safe(err_key)]
		else:
			lbl.text = "%s (%s)" % [slot_title, Loc.tr_safe("SAVE_EMPTY")]
		row.add_child(lbl)

		if slot_name != SaveManager.SLOT_AUTOSAVE:
			var save_btn := Button.new()
			save_btn.text = Loc.tr_safe("SAVE_BTN_SAVE")
			save_btn.add_theme_font_size_override("font_size", 10)
			save_btn.pressed.connect(save_to_slot.bind(slot_name))
			row.add_child(save_btn)
			_save_buttons[slot_name] = save_btn

		var load_btn := Button.new()
		load_btn.text = Loc.tr_safe("SAVE_BTN_LOAD")
		load_btn.add_theme_font_size_override("font_size", 10)
		load_btn.disabled = not bool(meta.get("valid", false))
		load_btn.pressed.connect(request_load_slot.bind(slot_name))
		row.add_child(load_btn)
		_load_buttons[slot_name] = load_btn


func _input(event: InputEvent) -> void:
	if not is_open():
		return
	if (event.is_action_pressed("ui_cancel") or event.is_action_pressed("locket_map")) and not event.is_echo():
		get_viewport().set_input_as_handled()
		close()
