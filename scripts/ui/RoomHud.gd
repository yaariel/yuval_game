class_name RoomHud
extends CanvasLayer
## Shared screen-space top banner HUD (REQ-05, INV-3).
## Keeps vocalized Hebrew room hints/titles pinned inside the 480x270 viewport
## and hides automatically while modal overlays or dialogues are open.

var _banner_key: String = ""
var _modal_hidden: bool = false

@onready var root: Control = $Root
@onready var banner_panel: PanelContainer = $Root/TopCenter/BannerPanel
@onready var banner_label: Label = $Root/TopCenter/BannerPanel/BannerLabel


func _ready() -> void:
	root.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
	banner_panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
	_refresh()


func set_banner_key(key: String) -> void:
	_banner_key = key
	if _banner_key.is_empty():
		banner_label.text = ""
	else:
		banner_label.text = Loc.tr_safe(_banner_key)
	_refresh()


func set_modal_hidden(hidden: bool) -> void:
	_modal_hidden = hidden
	_refresh()


func get_banner_key() -> String:
	return _banner_key


func get_banner_text() -> String:
	return banner_label.text


func is_banner_visible() -> bool:
	return root.visible and banner_panel.visible


func get_banner_rect() -> Rect2:
	return banner_panel.get_global_rect()


func _refresh() -> void:
	var should_show := (not _banner_key.is_empty()) and (not _modal_hidden)
	banner_panel.visible = should_show
	root.visible = should_show
