class_name Loc
extends RefCounted
## Static localization helper (REQ-01-F1): never shows a blank string for a missing key.


## Returns the translation for `key`, or the raw key text when it has no translation.
static func tr_safe(key: String) -> String:
	if key.is_empty():
		return key
	var text := String(TranslationServer.translate(key))
	if text.is_empty():
		return key
	return text


## Configures a world-space RTL Hebrew prompt/banner:
## keeps outer root LTR so world-space offsets stay anchored, sets inner panel LOCALE for RTL reading order,
## sets label text via tr_safe(key) when key is non-empty, and sets initial visibility.
static func configure_world_prompt(
	root: Control,
	panel: Control,
	label: Label,
	key: String,
	initially_visible: bool = true
) -> void:
	if root == null:
		return
	root.layout_direction = Control.LAYOUT_DIRECTION_LTR
	if panel != null:
		panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
	if label != null and not key.is_empty():
		label.text = tr_safe(key)
	root.visible = initially_visible
