class_name DressUpPanel
extends CanvasLayer
## Dress-Up Mirror UI panel (REQ-11, INV-3, AD-3, AD-4).
## Lists unlocked options per GameState slot and updates Lily live via GameState.set_equipped().

signal closed

const SLOT_LABEL_KEYS := {
	"palette_id": "DRESSUP_SLOT_PALETTE",
	"head_id": "DRESSUP_SLOT_HEAD",
	"back_id": "DRESSUP_SLOT_BACK",
	"trail_id": "DRESSUP_SLOT_TRAIL",
}

var _option_buttons: Dictionary = {} # slot -> Array[Button]

@onready var root: Control = $Root
@onready var panel: PanelContainer = $Root/Panel
@onready var title_label: Label = $Root/Panel/Margin/VBox/TitleLabel
@onready var preview_stage: Control = $Root/Panel/Margin/VBox/PreviewFrame/PreviewStage
@onready var preview_rig: Node2D = $Root/Panel/Margin/VBox/PreviewFrame/PreviewStage/PreviewRig
@onready var preview_controller: DressUpController = $Root/Panel/Margin/VBox/PreviewFrame/PreviewStage/PreviewRig/DressUpController
@onready var slots_container: VBoxContainer = $Root/Panel/Margin/VBox/SlotsScroll/SlotsContainer
@onready var done_button: Button = $Root/Panel/Margin/VBox/DoneButton


func _ready() -> void:
	# Keep Root LTR so Panel stays docked on the right (leaving Lily visible at the mirror),
	# while Panel itself uses LAYOUT_DIRECTION_LOCALE for Hebrew RTL layout (REQ-01, INV-3).
	root.layout_direction = Control.LAYOUT_DIRECTION_LTR
	panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
	root.visible = false
	set_process_unhandled_input(false)
	done_button.pressed.connect(close)
	if preview_stage != null:
		preview_stage.resized.connect(_center_preview_rig)
	GameState.outfit_changed.connect(_on_outfit_changed)


func is_open() -> bool:
	return root.visible


func open() -> void:
	title_label.text = Loc.tr_safe("DRESSUP_TITLE")
	done_button.text = Loc.tr_safe("UI_DONE")
	_rebuild_options()
	if preview_controller != null:
		preview_controller.apply_outfit(GameState.equipped_outfit)
	root.visible = true
	call_deferred("_center_preview_rig")
	set_process_unhandled_input(true)
	_focus_first_option()


func _center_preview_rig() -> void:
	if preview_stage == null or preview_rig == null:
		return
	var stage_size := preview_stage.size
	if stage_size.x > 0.0 and stage_size.y > 0.0:
		preview_rig.position = Vector2(stage_size.x * 0.5, stage_size.y - 8.0)


func close() -> void:
	if not is_open():
		return
	root.visible = false
	set_process_unhandled_input(false)
	closed.emit()


func _rebuild_options() -> void:
	for child in slots_container.get_children():
		slots_container.remove_child(child)
		child.queue_free()
	_option_buttons.clear()

	for slot in GameState.SLOT_ORDER:
		var unlocked: Array[String] = GameState.get_unlocked_for_slot(slot)
		if unlocked.size() <= 1:
			continue

		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 2)
		slots_container.add_child(row)

		var header := Label.new()
		header.text = Loc.tr_safe(SLOT_LABEL_KEYS.get(slot, slot))
		header.add_theme_font_size_override("font_size", 13)
		header.add_theme_color_override("font_color", Color(1.0, 0.88, 0.55, 1.0))
		row.add_child(header)

		var btn_flow := HFlowContainer.new()
		btn_flow.add_theme_constant_override("h_separation", 4)
		btn_flow.add_theme_constant_override("v_separation", 4)
		row.add_child(btn_flow)

		var buttons: Array[Button] = []
		var equipped_id := String(GameState.equipped_outfit.get(slot, ""))
		for id in unlocked:
			var btn := Button.new()
			btn.text = Loc.tr_safe("OUTFIT_" + id.to_upper())
			btn.toggle_mode = true
			btn.button_pressed = (id == equipped_id)
			btn.set_meta("outfit_id", id)
			btn.add_theme_font_size_override("font_size", 12)
			btn.pressed.connect(_on_option_pressed.bind(slot, id))
			btn_flow.add_child(btn)
			buttons.append(btn)
		_option_buttons[slot] = buttons


func _focus_first_option() -> void:
	for slot in GameState.SLOT_ORDER:
		var buttons: Array = _option_buttons.get(slot, [])
		if not buttons.is_empty():
			(buttons[0] as Button).grab_focus()
			return
	done_button.grab_focus()


func _on_option_pressed(slot: String, id: String) -> void:
	if GameState.set_equipped(slot, id):
		SfxPlayer.play("chime")
	_sync_button_states()


func _on_outfit_changed(_equipped: Dictionary) -> void:
	if is_open():
		_sync_button_states()


func _sync_button_states() -> void:
	for slot in _option_buttons.keys():
		var equipped_id := String(GameState.equipped_outfit.get(slot, ""))
		for btn in _option_buttons[slot]:
			var b := btn as Button
			b.set_pressed_no_signal(String(b.get_meta("outfit_id", "")) == equipped_id)


func _unhandled_input(event: InputEvent) -> void:
	if not is_open():
		return
	if (event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel")) and not event.is_echo():
		get_viewport().set_input_as_handled()
		close()
