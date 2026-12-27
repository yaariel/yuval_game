class_name InteractZone
extends Node
## The one "stand here and press `interact`" behaviour, shared by arches, signs, chests, mirrors and
## creatures. It tracks Lily inside `area`, shows `prompt_root` only while `interact` would work, and
## emits `used` when she presses it.
##
## Attach it from the host's `_ready()`:
##   arch_zone = InteractZone.attach(self, arch_area, arch_prompt_root, _is_arch_open)
##   arch_zone.used.connect(use_arch)

signal used

var area: Area2D = null
var prompt_root: Control = null
## Extra host condition (chest still closed, arch unlocked...). An unset Callable means "always".
var can_use: Callable = Callable()
## When true, a StarBlock beside Lily wins: `interact` grabs the block and the prompt hides.
var yields_to_star_blocks: bool = false

var _occupant: Player = null


static func attach(host: Node, trigger_area: Area2D, prompt: Control, condition: Callable = Callable()) -> InteractZone:
	var zone := InteractZone.new()
	zone._setup(host, trigger_area, prompt, condition)
	return zone


func _setup(host: Node, trigger_area: Area2D, prompt: Control, condition: Callable) -> void:
	area = trigger_area
	prompt_root = prompt
	can_use = condition
	if area != null:
		area.body_entered.connect(enter)
		area.body_exited.connect(exit)
	host.add_child(self)
	refresh()


## Lily standing in the area, or null.
func get_occupant() -> Player:
	if not is_instance_valid(_occupant):
		_occupant = null
	return _occupant


## True while pressing `interact` would use this zone.
func is_ready_to_use() -> bool:
	var p := get_occupant()
	if p == null or not p.input_enabled or p.state != Player.State.IDLE_RUN:
		return false
	if can_use.is_valid() and not can_use.call():
		return false
	if yields_to_star_blocks and p.has_adjacent_star_block():
		return false
	return not World.is_paused_in_tree(get_tree())


## Syncs the prompt now instead of on the next frame.
func refresh() -> void:
	if prompt_root != null:
		prompt_root.visible = is_ready_to_use()


func enter(body: Node2D) -> void:
	if body is Player:
		_occupant = body as Player
		refresh()


func exit(body: Node2D) -> void:
	if body == _occupant:
		_occupant = null
		refresh()


func _process(_delta: float) -> void:
	refresh()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact") or event.is_echo() or not is_ready_to_use():
		return
	get_viewport().set_input_as_handled()
	used.emit()
