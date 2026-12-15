class_name TitleOverlay
extends CanvasLayer
## Vocalized Hebrew entry overlay: Continue, Load Slot, and New Game with overwrite guard (REQ-02, REQ-02-F1, INV-3).

signal continue_requested(slot_name: String)
signal load_slot_requested(slot_name: String)
signal new_game_requested

const SLOT_TITLE_KEYS := {
	"autosave": "SAVE_SLOT_AUTOSAVE",
	"slot_1": "SAVE_SLOT_1",
	"slot_2": "SAVE_SLOT_2",
}

var _slot_buttons: Dictionary = {}

@onready var root: Control = $Root
@onready var panel: PanelContainer = $Root/Center/Panel
@onready var title_label: Label = $Root/Center/Panel/Margin/VBox/TitleLabel
@onready var subtitle_label: Label = $Root/Center/Panel/Margin/VBox/SubtitleLabel
@onready var main_box: VBoxContainer = $Root/Center/Panel/Margin/VBox/MainBox
@onready var continue_button: Button = $Root/Center/Panel/Margin/VBox/MainBox/TopButtons/ContinueButton
@onready var new_game_button: Button = $Root/Center/Panel/Margin/VBox/MainBox/TopButtons/NewGameButton
@onready var slots_header: Label = $Root/Center/Panel/Margin/VBox/MainBox/SlotsHeader
@onready var slots_list: VBoxContainer = $Root/Center/Panel/Margin/VBox/MainBox/SlotsList
@onready var confirm_box: VBoxContainer = $Root/Center/Panel/Margin/VBox/ConfirmBox
@onready var confirm_title_label: Label = $Root/Center/Panel/Margin/VBox/ConfirmBox/ConfirmTitleLabel
@onready var confirm_body_label: Label = $Root/Center/Panel/Margin/VBox/ConfirmBox/ConfirmBodyLabel
@onready var confirm_yes_button: Button = $Root/Center/Panel/Margin/VBox/ConfirmBox/ConfirmButtons/ConfirmYesButton
@onready var confirm_cancel_button: Button = $Root/Center/Panel/Margin/VBox/ConfirmBox/ConfirmButtons/ConfirmCancelButton
@onready var notice_label: Label = $Root/Center/Panel/Margin/VBox/NoticeLabel


func _ready() -> void:
	root.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
	panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
	root.visible = false
	confirm_box.visible = false
	notice_label.visible = false
	set_process_input(false)
	continue_button.pressed.connect(press_continue)
	new_game_button.pressed.connect(press_new_game)
	confirm_yes_button.pressed.connect(confirm_new_game)
	confirm_cancel_button.pressed.connect(cancel_new_game)


func is_open() -> bool:
	return root.visible


func is_confirm_open() -> bool:
	return confirm_box.visible


func open() -> void:
	confirm_box.visible = false
	main_box.visible = true
	clear_notice()
	refresh()
	root.visible = true
	set_process_input(true)
	if not continue_button.disabled:
		continue_button.grab_focus()
	else:
		new_game_button.grab_focus()


func close() -> void:
	if not is_open():
		return
	confirm_box.visible = false
	main_box.visible = true
	root.visible = false
	set_process_input(false)


func refresh() -> void:
	title_label.text = Loc.tr_safe("GAME_TITLE")
	subtitle_label.text = Loc.tr_safe("TITLE_SUBTITLE")
	continue_button.text = Loc.tr_safe("TITLE_CONTINUE")
	new_game_button.text = Loc.tr_safe("TITLE_NEW_GAME")
	slots_header.text = Loc.tr_safe("TITLE_LOAD_SLOTS")
	confirm_title_label.text = Loc.tr_safe("TITLE_NEW_GAME_CONFIRM_TITLE")
	confirm_body_label.text = Loc.tr_safe("TITLE_NEW_GAME_CONFIRM_BODY")
	confirm_yes_button.text = Loc.tr_safe("TITLE_CONFIRM_YES")
	confirm_cancel_button.text = Loc.tr_safe("TITLE_CONFIRM_CANCEL")

	var newest_slot := SaveManager.get_newest_valid_slot()
	continue_button.disabled = newest_slot.is_empty()

	for child in slots_list.get_children():
		slots_list.remove_child(child)
		child.queue_free()
	_slot_buttons.clear()

	for meta in SaveManager.list_slots_metadata():
		var slot_name := String(meta.get("slot", ""))
		var btn := Button.new()
		btn.clip_text = true
		btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		btn.add_theme_font_size_override("font_size", 11)
		var slot_label := Loc.tr_safe(String(SLOT_TITLE_KEYS.get(slot_name, slot_name)))
		if bool(meta.get("valid", false)):
			var room_id := String(meta.get("room_id", ""))
			var room_info := RoomGraph.get_room(room_id)
			var room_title := Loc.tr_safe(String(room_info.get("title_key", room_id))) if not room_info.is_empty() else room_id
			btn.text = "%s — %s" % [slot_label, room_title]
			btn.disabled = false
		elif bool(meta.get("corrupt", false)):
			var err_key := String(meta.get("error_key", "SAVE_ERR_CORRUPT"))
			btn.text = "%s — %s" % [slot_label, Loc.tr_safe(err_key)]
			btn.disabled = true
		else:
			btn.text = "%s — %s" % [slot_label, Loc.tr_safe("SAVE_EMPTY")]
			btn.disabled = true
		btn.pressed.connect(press_load_slot.bind(slot_name))
		slots_list.add_child(btn)
		_slot_buttons[slot_name] = btn


func get_slot_button(slot_name: String) -> Button:
	return _slot_buttons.get(slot_name, null) as Button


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


func press_continue() -> void:
	var newest := SaveManager.get_newest_valid_slot()
	if newest.is_empty():
		show_notice("SAVE_ERR_MISSING", true)
		return
	continue_requested.emit(newest)


func press_load_slot(slot_name: String) -> void:
	load_slot_requested.emit(slot_name)


func press_new_game() -> void:
	clear_notice()
	if SaveManager.has_valid_save(SaveManager.SLOT_AUTOSAVE):
		main_box.visible = false
		confirm_box.visible = true
		confirm_cancel_button.grab_focus()
		return
	new_game_requested.emit()


func confirm_new_game() -> void:
	confirm_box.visible = false
	main_box.visible = true
	new_game_requested.emit()


func cancel_new_game() -> void:
	confirm_box.visible = false
	main_box.visible = true
	new_game_button.grab_focus()


func _input(event: InputEvent) -> void:
	if is_open() and is_confirm_open() and event.is_action_pressed("ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		cancel_new_game()
