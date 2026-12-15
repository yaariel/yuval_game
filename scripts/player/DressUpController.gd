class_name DressUpController
extends Node
## Applies GameState.equipped_outfit to Lily's 3-layer Dress-Up rig (AD-4, seam contract 5):
## Layer 1 palette_swap.gdshader uniforms, Layer 2 HeadSocket/BackSocket sprites,
## Layer 3 SparkleTrail GPUParticles2D preset. Runs on _ready() and on GameState.outfit_changed.

## Target colors per palette ID (hair ramp + tunic ramp).
const PALETTES := {
	"palette_pink": {
		"hair_main": Color("ff9ecb"), "hair_shadow": Color("d6689e"),
		"tunic_main": Color("3e9ada"), "tunic_shadow": Color("4665c8"),
	},
	"palette_lavender": {
		"hair_main": Color("d9b8ff"), "hair_shadow": Color("a783e0"),
		"tunic_main": Color("9a7be0"), "tunic_shadow": Color("6e52b8"),
	},
	"palette_gold": {
		"hair_main": Color("ffe07a"), "hair_shadow": Color("d9a93a"),
		"tunic_main": Color("f5b83d"), "tunic_shadow": Color("c2862a"),
	},
	"palette_turquoise": {
		"hair_main": Color("8ff0e3"), "hair_shadow": Color("45bfb1"),
		"tunic_main": Color("2ec4b6"), "tunic_shadow": Color("1d8c84"),
	},
}
const DEFAULT_PALETTE := "palette_pink"

## Head accessory textures (null = nothing shown).
const HEAD_TEXTURES := {
	"head_none": null,
	"crown_gold": preload("res://assets/sprites/crown_gold.png"),
	"outfit_sunflower": preload("res://assets/sprites/sunflower_wreath.png"),
}
## Per-item vertical/horizontal offsets relative to HeadSocket.
const HEAD_OFFSETS := {
	"head_none": Vector2.ZERO,
	"crown_gold": Vector2.ZERO,
	"outfit_sunflower": Vector2(0, 2),
}
## Back accessory textures (null = nothing shown).
const BACK_TEXTURES := {
	"back_none": null,
	"wings_fairy": preload("res://assets/sprites/wings_fairy.png"),
}

const GLADE_TILES := preload("res://assets/sprites/glade_tiles.png")
const STAR_REGION := Rect2(136, 115, 7, 7)

## Sparkle trail presets; an empty preset turns the trail off.
const TRAILS := {
	"trail_none": {},
	"trail_stars": {
		"amount": 14,
		"lifetime": 0.7,
		"color": Color(1.0, 1.0, 1.0, 1.0),
	},
}

@export var sprite_path: NodePath = ^"../Sprite2D"
@export var head_socket_path: NodePath = ^"../HeadSocket"
@export var back_socket_path: NodePath = ^"../BackSocket"
@export var trail_path: NodePath = ^"../SparkleTrail"

var current_trail_id := ""

@onready var _sprite: Sprite2D = get_node(sprite_path)
@onready var _head_sprite: Sprite2D = get_node(head_socket_path).get_node("Accessory")
@onready var _back_sprite: Sprite2D = get_node(back_socket_path).get_node("Accessory")
@onready var _trail: GPUParticles2D = get_node(trail_path)


func _ready() -> void:
	GameState.outfit_changed.connect(apply_outfit)
	apply_outfit(GameState.equipped_outfit)


func apply_outfit(equipped: Dictionary) -> void:
	_apply_palette(String(equipped.get("palette_id", DEFAULT_PALETTE)))
	_apply_socket(_head_sprite, HEAD_TEXTURES, String(equipped.get("head_id", "head_none")), HEAD_OFFSETS)
	_apply_socket(_back_sprite, BACK_TEXTURES, String(equipped.get("back_id", "back_none")))
	_apply_trail(String(equipped.get("trail_id", "trail_none")))


func _apply_palette(palette_id: String) -> void:
	var palette: Dictionary = PALETTES.get(palette_id, PALETTES[DEFAULT_PALETTE])
	var mat := _sprite.material as ShaderMaterial
	if mat == null:
		return
	for param in ["hair_main", "hair_shadow", "tunic_main", "tunic_shadow"]:
		var c: Color = palette[param]
		mat.set_shader_parameter(param, Vector3(c.r, c.g, c.b))


func _apply_socket(target: Sprite2D, table: Dictionary, id: String, offsets: Dictionary = {}) -> void:
	var tex: Texture2D = table.get(id, null)
	target.texture = tex
	target.offset = offsets.get(id, Vector2.ZERO)
	target.visible = tex != null


func _apply_trail(trail_id: String) -> void:
	var preset: Dictionary = TRAILS.get(trail_id, {})
	var should_emit := not preset.is_empty()
	if trail_id == current_trail_id and _trail.emitting == should_emit:
		return
	current_trail_id = trail_id
	if not should_emit:
		_trail.emitting = false
		_trail.visible = false
		return
	var star := AtlasTexture.new()
	star.atlas = GLADE_TILES
	star.region = STAR_REGION
	_trail.texture = star
	_trail.amount = int(preset["amount"])
	_trail.lifetime = float(preset["lifetime"])
	_trail.modulate = preset["color"]
	_trail.process_material = _make_star_material()
	_trail.visible = true
	_trail.emitting = true


func _make_star_material() -> ParticleProcessMaterial:
	var m := ParticleProcessMaterial.new()
	m.particle_flag_disable_z = true
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(5, 7, 0)
	m.direction = Vector3(0, -1, 0)
	m.spread = 60.0
	m.initial_velocity_min = 6.0
	m.initial_velocity_max = 14.0
	m.gravity = Vector3(0, 10, 0)
	m.scale_min = 0.6
	m.scale_max = 1.0
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	m.color_ramp = ramp
	return m
