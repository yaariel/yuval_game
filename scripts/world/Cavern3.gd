class_name Cavern3
extends RoomBase
## Crystal Caverns 3: Star & Sun Crossing (REQ-07, REQ-09, REQ-10, REQ-10-F1, INV-4).
## Combines a StarBlock -> MoonButton light-clearing circuit (passing through a one-way ledge),
## and a MoonWall + CrystalMirror -> SunCrystal -> SunDoor gate that is R-proof by construction.
## East of the solved SunDoorC3, the optional VaultArch leads to Cavern 6, the Star-Ride Prism
## Vault (REQ-16-F3); it is only usable once Cavern 3's beam-clearing MoonButton is locked.

const SOLVED_BUTTON_KEY := "cavern_3:beam_clear_moon"
const VAULT_ROOM_ID := "cavern_6"
const VAULT_SPAWN_NAME := "from_cavern_3"

var vault_zone: InteractZone = null

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var vault_arch: Area2D = $VaultArch
@onready var vault_badge_root: Control = $VaultArch/OptionalBadgeRoot
@onready var vault_prompt_root: Control = $VaultArch/PromptRoot


func _ready() -> void:
	_build_tile_layers()
	Loc.configure_world_prompt(vault_badge_root, $VaultArch/OptionalBadgeRoot/OptionalBadgePanel,
		$VaultArch/OptionalBadgeRoot/OptionalBadgePanel/OptionalBadgeLabel, "SHRINE_OPTIONAL_BADGE", true)
	Loc.configure_world_prompt(vault_prompt_root, $VaultArch/PromptRoot/PromptPanel,
		$VaultArch/PromptRoot/PromptPanel/PromptLabel, "VAULT_ENTER_PROMPT", false)
	vault_zone = InteractZone.attach(self, vault_arch, vault_prompt_root, is_vault_open)
	vault_zone.used.connect(use_vault_arch)


func is_vault_open() -> bool:
	return GameState.is_moon_button_locked(SOLVED_BUTTON_KEY)


func _process(_delta: float) -> void:
	var p := _get_active_player()
	vault_badge_root.visible = is_vault_open() and (p == null or p.input_enabled)


## Enters Cavern 6 (the optional Star-Ride Prism Vault) at `from_cavern_3`. Refused until Cavern 3 is solved.
func use_vault_arch() -> bool:
	if not is_vault_open() or _world == null:
		return false
	if _world.request_transition(RoomGraph.get_scene_path(VAULT_ROOM_ID), VAULT_SPAWN_NAME):
		SfxPlayer.play("teleport")
		return true
	return false


func _build_tile_layers() -> void:
	TileKit.ensure_cavern_tilesets(solid_tiles, one_way_ledges)
	var one_way_was_empty := one_way_ledges.get_used_cells().is_empty()

	if solid_tiles.get_used_cells().is_empty():
		TileKit.place_cavern_shell(solid_tiles, 43, true, true)

		# Lintel above MoonWall (col 29, rows 1..10); rows 11..13 occupied by MoonWall.
		TileKit.fill_column(solid_tiles, 29, 1, 11)

		# SunDoorC3 divider wall at col 33 with always-open right-side one-way return ledges.
		TileKit.place_sun_door_return_wall(solid_tiles, one_way_ledges, 33, 35, 37, 34, 36)

	if one_way_was_empty:
		# Step-up ledge to reach the StarBlock / MoonButton one-way bridge (row 10 => y=160).
		TileKit.place_one_way_ledge(one_way_ledges, 7, 9, 12)
		# One-way bridge crossed vertically by CrossingEmitter (col 15): StarBlock blocks beam until pinned on MoonButton1!
		TileKit.place_one_way_ledge(one_way_ledges, 10, 22, 10)
