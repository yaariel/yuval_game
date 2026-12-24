class_name CluePopup
extends CanvasLayer
## One-shot RTL Hebrew Nikud illustrated popup for creature-granted parent clues (REQ-10, INV-3).
## Shown once when GameState.clue_collected fires. Its menu hint line names the pause-menu key (REQ-34).

signal closed

const CLUE_DATA := {
	"clue_sunflower_necklace": {
		"title_key": "CLUE_SUNFLOWER_TITLE",
		"desc_key": "CLUE_SUNFLOWER_DESC",
		"texture": preload("res://assets/sprites/sunflower_necklace.png"),
	},
	"clue_straw_hat": {
		"title_key": "CLUE_STRAW_HAT_TITLE",
		"desc_key": "CLUE_STRAW_HAT_DESC",
		"texture": preload("res://assets/sprites/straw_hat_clue.png"),
	},
}

var current_clue_id: String = ""

@onready var root: Control = $Root
@onready var progress_label: Label = $Root/Center/Panel/Margin/VBox/ProgressLabel
@onready var clue_icon: TextureRect = $Root/Center/Panel/Margin/VBox/IconCenter/ClueIcon
@onready var title_label: Label = $Root/Center/Panel/Margin/VBox/TitleLabel
@onready var desc_label: Label = $Root/Center/Panel/Margin/VBox/DescLabel
@onready var menu_hint_label: Label = $Root/Center/Panel/Margin/VBox/MenuHintLabel
@onready var hint_label: Label = $Root/Center/Panel/Margin/VBox/HintLabel


func _ready() -> void:
	root.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
	root.visible = false
	set_process_unhandled_input(false)


func is_open() -> bool:
	return root.visible


func show_clue(clue_id: String) -> void:
	current_clue_id = clue_id
	var info: Dictionary = CLUE_DATA.get(clue_id, {})
	var count := GameState.collected_clues.size()
	var total := GameState.TOTAL_CLUES
	var progress_fmt := Loc.tr_safe("CLUE_PROGRESS")
	if progress_fmt.contains("%d"):
		progress_label.text = progress_fmt % [count, total]
	else:
		progress_label.text = "%s %d/%d" % [progress_fmt, count, total]
	title_label.text = Loc.tr_safe(String(info.get("title_key", clue_id)))
	desc_label.text = Loc.tr_safe(String(info.get("desc_key", "")))
	clue_icon.texture = info.get("texture", null) as Texture2D
	menu_hint_label.text = Loc.tr_safe("CLUE_MENU_HINT")
	hint_label.text = Loc.tr_safe("UI_DONE")
	root.visible = true
	set_process_unhandled_input(true)
	SfxPlayer.play("chime")


func close() -> void:
	if not is_open():
		return
	root.visible = false
	set_process_unhandled_input(false)
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not is_open():
		return
	if (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel")) and not event.is_echo():
		get_viewport().set_input_as_handled()
		close()
