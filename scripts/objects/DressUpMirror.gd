class_name DressUpMirror
extends Area2D
## Interactive Dress-Up Mirror in Room 1 (REQ-11, arch seam contract 4).
## Detects Player on layer 2 and emits mirror_interacted on `interact` tap.

signal mirror_interacted

var interact_zone: InteractZone = null

@onready var prompt_root: Control = $PromptRoot
@onready var prompt_panel: PanelContainer = $PromptRoot/PromptPanel
@onready var prompt_label: Label = $PromptRoot/PromptPanel/PromptLabel


func _ready() -> void:
	Loc.configure_world_prompt(prompt_root, prompt_panel, prompt_label, "MIRROR_PROMPT", false)
	interact_zone = InteractZone.attach(self, self, prompt_root)
	interact_zone.used.connect(mirror_interacted.emit)
