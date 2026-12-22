class_name Cavern6
extends RoomBase
## Crystal Caverns 6: Star-Ride Prism Vault, the optional mastery room off Cavern 3
## (REQ-16, REQ-16-F1..F3, INV-1, INV-3, INV-4, INV-6). It teaches Star-Ride by force:
## 1) The way in: StarBlock1 sits on P1 and plugs the 24px-tall tunnel into a 1-tile shaft. Lily
##    cannot squeeze past it (PitLip) or pull it west (BlockStop1, block-only layer 9), so the only
##    way into the pit is to push the block in and drop 256px after it, landing on top of it.
## 2) The pit is a sealed dead end: no arch, no way to climb back up, only the emitter and Mirror M.
##    The beam starts going into the floor; a Unicorn Dash flips M to `\`, the beam lights the
##    ceiling crystal, and the crystal opens the SunDoor up by the entrance, past the lip.
## 3) The way out: standing on the block and pressing grounded ר Star-Rides Lily back onto P1. A ר
##    pressed in the pit off the block is refused, so the block never leaves her stranded below.
##    She climbs onto the lip and walks through the open door to the Rainbow Prism Trail chest.

signal return_arch_entered(arch_name: String)
## A ר pressed in the pit while Lily is off the block: refused so she is never stranded below.
signal pit_reset_refused

const RETURN_ROOM_ID := "cavern_3"
const RETURN_SPAWN_NAME := "from_cavern_6"
const ARCH_NAMES: Array[String] = ["EntryArch", "TreasureArch"]
const RETURN_PROMPT_KEY := "VAULT_RETURN_PROMPT"

## Room grid: 30 x 27 tiles (480 x 432 px). Every cell starts solid; these rects are carved open
## (Rect2i(col, row, width, height)).
const GRID_SIZE := Vector2i(30, 27)
const OPEN_RECTS: Array[Rect2i] = [
	Rect2i(1, 1, 10, 7), # Upper corridor (cols 1-10, rows 1-7), floor row 8 (y=128).
	Rect2i(11, 3, 1, 15), # Over the lip (rows 3-5), pit mouth (rows 6-7, under PitLip), shaft (rows 8-17).
	Rect2i(12, 3, 1, 3), # SunDoor cell (col 12, rows 3-5), floor row 6 (y=96).
	Rect2i(13, 1, 8, 5), # Treasure room (cols 13-20, rows 1-5), floor row 6 (y=96).
	Rect2i(8, 18, 9, 6), # Sealed pit (cols 8-16, rows 18-23), floor row 24 (y=384).
]

## The pit shaft is exactly as wide as a StarBlock. A CharacterBody2D pushed flat
## against the far wall stops one safe_margin short of it and would rest on a 0.08px sliver of the
## near floor (or snag on a wall-tile corner while falling). So a block that enters a shaft column is
## centred on it and drops on the block_stop layer only, onto the shaft's foot body (PitFloor,
## layer 9, flush with the pit floor), then gets its normal mask back.
const SHAFT_FALL_MASK := 256
const SHAFT_CAPTURE_TOLERANCE := 0.6
const SHAFT_TOP_Y := 128.0
const SHAFT_FOOT_Y := 384.0
const PIT_X := 184.0
## Lily is "in the pit" once she is below the upper corridor floor.
const PIT_TOP_Y := 136.0

var _arches: Array[Area2D] = []
var _arch_occupant: Dictionary = {}
## StarBlock -> [normal collision_mask, shaft x], while it is dropping down a shaft.
var _shaft_falls: Dictionary = {}

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var vault_sign: Signpost = $VaultSign
@onready var star_block_1: StarBlock = $StarBlock1
@onready var mirror_m: CrystalMirror = $MirrorM
@onready var prism_crystal: SunCrystal = $PrismCrystal
@onready var sun_door: SunDoor = $SunDoor
@onready var prism_chest: TreasureChest = $PrismChest


func _ready() -> void:
	_build_tile_layers()
	for arch_name in ARCH_NAMES:
		var arch := get_node_or_null(arch_name) as Area2D
		if arch == null:
			continue
		_arches.append(arch)
		Loc.configure_world_prompt(
			arch.get_node("PromptRoot") as Control,
			arch.get_node("PromptRoot/PromptPanel") as PanelContainer,
			arch.get_node("PromptRoot/PromptPanel/PromptLabel") as Label,
			RETURN_PROMPT_KEY,
			false,
		)
		arch.body_entered.connect(_on_arch_body_entered.bind(arch))
		arch.body_exited.connect(_on_arch_body_exited.bind(arch))
	for block in get_star_blocks():
		block.reset_performed.connect(_end_shaft_fall.bind(block))
		block.locked_on_button.connect(_end_shaft_fall.bind(block))


func on_room_entered(world: World, player: Player) -> void:
	super.on_room_entered(world, player)
	if vault_sign != null:
		vault_sign.bind_world(world)


func get_arch(arch_name: String) -> Area2D:
	return get_node_or_null(arch_name) as Area2D


## The return arch Lily is standing in and may use right now, or null.
func get_usable_arch() -> Area2D:
	for arch in _arches:
		var p := _arch_occupant.get(arch) as Player
		if _can_use_arch(p):
			return arch
	return null


func _can_use_arch(p: Player) -> bool:
	if p == null or not is_instance_valid(p) or not p.input_enabled or p.state != Player.State.IDLE_RUN:
		return false
	return not p.has_adjacent_star_block()


func _physics_process(_delta: float) -> void:
	if Player.is_frozen_in_tree(get_tree()):
		return
	for block in get_star_blocks():
		if _shaft_falls.has(block):
			# A dropping block cannot be pushed or pulled out of its shaft.
			block.global_position.x = float(_shaft_falls[block][1])
			_release_grab_on(block)
			if block.is_on_floor() and block.global_position.y >= SHAFT_FOOT_Y - 0.5:
				_end_shaft_fall(block)
		elif not block.is_locked_on_button:
			var shaft_x := _shaft_under(block)
			if not is_nan(shaft_x):
				_start_shaft_fall(block, shaft_x)


func is_block_in_shaft_fall(block: StarBlock) -> bool:
	return _shaft_falls.has(block)


## The shaft column x a block has entered and may now drop down, or NAN.
func _shaft_under(block: StarBlock) -> float:
	var pos := block.global_position
	if pos.y < SHAFT_TOP_Y - 1.0 or pos.y > SHAFT_FOOT_Y - 1.0:
		return NAN
	if absf(pos.x - PIT_X) <= SHAFT_CAPTURE_TOLERANCE:
		return PIT_X
	return NAN


func _start_shaft_fall(block: StarBlock, shaft_x: float) -> void:
	_shaft_falls[block] = [block.collision_mask, shaft_x]
	block.global_position.x = shaft_x
	block.collision_mask = SHAFT_FALL_MASK
	_release_grab_on(block)


func _end_shaft_fall(block: StarBlock) -> void:
	if _shaft_falls.has(block):
		block.collision_mask = int(_shaft_falls[block][0])
		_shaft_falls.erase(block)


func is_player_in_pit(p: Player) -> bool:
	return p != null and is_instance_valid(p) and p.global_position.y > PIT_TOP_Y


## In the pit, ר works only as a Star-Ride from on top of the block: the only way out is to ride it.
func reset_unpinned_blocks() -> int:
	var p := _get_active_player()
	if is_player_in_pit(p) and p.get_standing_star_block() != star_block_1:
		SfxPlayer.play("wall_shimmer", -6.0)
		pit_reset_refused.emit()
		return 0
	return super.reset_unpinned_blocks()


func _release_grab_on(block: StarBlock) -> void:
	var p := _get_active_player()
	if p != null and p.state == Player.State.PUSH_PULL and p._grabbed_block == block:
		p.release_grabbed_block()


func _process(_delta: float) -> void:
	for arch in _arches:
		var prompt := arch.get_node("PromptRoot") as Control
		prompt.visible = _can_use_arch(_arch_occupant.get(arch) as Player)


func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	if not event.is_action_pressed("interact") or event.is_echo():
		return
	var arch := get_usable_arch()
	if arch != null:
		get_viewport().set_input_as_handled()
		use_return_arch(arch.name)


## Leaves the vault through a return arch to Cavern 3's `from_cavern_6` spawn (REQ-16-F3).
func use_return_arch(arch_name: String = "EntryArch") -> bool:
	if _world == null:
		return false
	if _world.request_transition(RoomGraph.get_scene_path(RETURN_ROOM_ID), RETURN_SPAWN_NAME):
		SfxPlayer.play("teleport")
		return_arch_entered.emit(arch_name)
		return true
	return false


func read_vault_sign() -> void:
	if vault_sign != null:
		vault_sign.trigger_read()


func _on_arch_body_entered(body: Node2D, arch: Area2D) -> void:
	if body is Player:
		_arch_occupant[arch] = body


func _on_arch_body_exited(body: Node2D, arch: Area2D) -> void:
	if _arch_occupant.get(arch) == body:
		_arch_occupant.erase(arch)


func _build_tile_layers() -> void:
	TileKit.ensure_cavern_tilesets(solid_tiles, null)
	if not solid_tiles.get_used_cells().is_empty():
		return
	var open := {}
	for r in OPEN_RECTS:
		for x in range(r.position.x, r.end.x):
			for y in range(r.position.y, r.end.y):
				open[Vector2i(x, y)] = true
	for x in range(GRID_SIZE.x):
		for y in range(GRID_SIZE.y):
			var cell := Vector2i(x, y)
			if open.has(cell):
				continue
			# Grass-topped floors where an open cell sits directly above, dirt everywhere else.
			var atlas := TileKit.GRASS_MID if open.has(cell + Vector2i(0, -1)) else TileKit.DIRT_MID
			solid_tiles.set_cell(cell, 0, atlas)
