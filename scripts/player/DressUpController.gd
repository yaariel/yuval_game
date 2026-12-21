class_name DressUpController
extends Node
## Applies GameState.equipped_outfit to Lily's 3-layer Dress-Up rig (AD-4, seam contract 5):
## Layer 1 palette_swap.gdshader uniforms, Layer 2 HeadSocket/BackSocket sprites,
## Layer 3 SparkleTrail GPUParticles2D preset. Reads all outfit data from OutfitCatalog.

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
	_apply_palette(String(equipped.get("palette_id", OutfitCatalog.DEFAULT_PALETTE)))
	_apply_socket(_head_sprite, String(equipped.get("head_id", "head_none")))
	_apply_socket(_back_sprite, String(equipped.get("back_id", "back_none")))
	_apply_trail(String(equipped.get("trail_id", "trail_none")))


func _apply_palette(palette_id: String) -> void:
	var palette: Dictionary = OutfitCatalog.get_palette(palette_id)
	var mat := _sprite.material as ShaderMaterial
	if mat == null:
		return
	for param in ["hair_main", "hair_shadow", "tunic_main", "tunic_shadow"]:
		var c: Color = palette[param]
		mat.set_shader_parameter(param, Vector3(c.r, c.g, c.b))


func _apply_socket(target: Sprite2D, id: String) -> void:
	var item: Dictionary = OutfitCatalog.get_item(id)
	var tex: Texture2D = item.get("texture", null) as Texture2D
	target.texture = tex
	target.offset = item.get("offset", Vector2.ZERO) as Vector2
	target.visible = tex != null


func _apply_trail(trail_id: String) -> void:
	var preset: Dictionary = OutfitCatalog.get_item(trail_id).get("trail", {})
	var should_emit := not preset.is_empty()
	if trail_id == current_trail_id and _trail.emitting == should_emit:
		return
	current_trail_id = trail_id
	if not should_emit:
		_trail.emitting = false
		_trail.visible = false
		return
	_trail.texture = OutfitCatalog.make_star_atlas_texture()
	_trail.amount = int(preset["amount"])
	_trail.lifetime = float(preset["lifetime"])
	_trail.modulate = preset["color"]
	_trail.process_material = _make_star_material(bool(preset.get("rainbow", false)))
	_trail.visible = true
	_trail.emitting = true


func _make_star_material(rainbow: bool = false) -> ParticleProcessMaterial:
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
	if rainbow:
		m.color_ramp = OutfitCatalog.make_rainbow_ramp()
	else:
		m.color_ramp = OutfitCatalog.make_fade_ramp(Color(1, 1, 1, 1), Color(1, 1, 1, 0))
	return m
