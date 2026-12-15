class_name DialogueBox
extends CanvasLayer
## RTL Hebrew Nikud dialogue box (REQ-01, REQ-01-F1, AD-3, INV-3).
## Displays a sequence of localization keys via Loc.tr_safe() and advances on `interact`.

signal dialogue_finished

const DEFAULT_TEXT_COLOR := Color(1.0, 0.98, 0.94, 1.0)
const CLUE_TEXT_COLOR := Color(1.0, 0.86, 0.30, 1.0)

var _keys: Array[String] = []
var _index: int = -1

@onready var root: Control = $Root
@onready var text_label: Label = $Root/Panel/Margin/VBox/TextLabel
@onready var hint_label: Label = $Root/Panel/Margin/VBox/HintLabel


func _ready() -> void:
	root.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
	root.visible = false
	set_process_unhandled_input(false)


func is_open() -> bool:
	return root.visible


func get_current_text() -> String:
	return text_label.text


func show_lines(keys: Array[String]) -> void:
	if keys.is_empty():
		close()
		return
	_keys = keys.duplicate()
	_index = 0
	root.visible = true
	set_process_unhandled_input(true)
	_render_current()


func advance() -> void:
	if not is_open():
		return
	_index += 1
	if _index >= _keys.size():
		close()
	else:
		_render_current()


func close() -> void:
	if not is_open():
		return
	_keys.clear()
	_index = -1
	root.visible = false
	set_process_unhandled_input(false)
	dialogue_finished.emit()


func _render_current() -> void:
	var key := _keys[_index]
	text_label.text = Loc.tr_safe(key)
	var is_clue_line := key.contains("_CLUE_") or key.begins_with("CLUE_")
	text_label.add_theme_color_override("font_color", CLUE_TEXT_COLOR if is_clue_line else DEFAULT_TEXT_COLOR)
	if is_clue_line:
		SfxPlayer.play("chime")
	var is_last := _index >= _keys.size() - 1
	hint_label.text = Loc.tr_safe("UI_DONE" if is_last else "UI_CONTINUE")


func _unhandled_input(event: InputEvent) -> void:
	if not is_open():
		return
	if (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")) and not event.is_echo():
		get_viewport().set_input_as_handled()
		advance()
