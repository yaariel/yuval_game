class_name LightEmitter
extends Node2D
## Axis-aligned pass-through rainbow light-beam emitter (REQ-07, REQ-07-F1, AD-8).
## Traces up to MAX_BOUNCES (5) mirror reflections per physics frame using collision_mask = 165
## (world | star_block | cracked_wall | light_device), passing harmlessly through Player (layer 2)
## and one_way ledges (layer 7).

const MAX_BOUNCES: int = 5
const MAX_RAY_LENGTH: float = 960.0
## 1 (world) | 4 (star_block) | 32 (cracked_wall) | 128 (light_device) = 165.
const BEAM_COLLISION_MASK: int = 165

@export var direction: Vector2i = Vector2i.RIGHT
@export var active: bool = true:
	set(value):
		active = value
		_sync_emitter_visual()

var beam_points: PackedVector2Array = PackedVector2Array()
var bounce_count: int = 0
var _lit_crystals: Array[SunCrystal] = []
var _shimmering_player: Player = null
var _has_traced_once: bool = false

@onready var beam_glow: Line2D = $BeamGlow
@onready var beam_core: Line2D = $BeamCore
@onready var emitter_gem: Polygon2D = $EmitterGem


func _ready() -> void:
	add_to_group("light_emitter")
	_sync_emitter_visual()
	call_deferred("_initial_trace_if_needed")


func _initial_trace_if_needed() -> void:
	if is_inside_tree() and not _has_traced_once:
		trace_beam()


func _exit_tree() -> void:
	_clear_lit_crystals()
	_clear_player_shimmer()


func _physics_process(_delta: float) -> void:
	if _has_traced_once and World.is_paused_in_tree(get_tree()):
		return
	trace_beam()


func get_segment_count() -> int:
	return maxi(beam_points.size() - 1, 0)


## Traces the rainbow beam from this emitter, updating Line2D visuals, SunCrystals, and Player shimmer.
func trace_beam() -> void:
	beam_points = PackedVector2Array()
	bounce_count = 0

	if not active or not is_inside_tree():
		_clear_lit_crystals()
		_clear_player_shimmer()
		_update_lines()
		return

	var space_state := get_world_2d().direct_space_state
	if space_state == null:
		_clear_lit_crystals()
		_clear_player_shimmer()
		_update_lines()
		return

	var dir := _normalize_cardinal(direction)
	var origin := global_position
	beam_points.append(origin)
	var exclude_rids: Array[RID] = []
	var newly_lit: Array[SunCrystal] = []

	for _seg in range(MAX_BOUNCES + 1):
		var to_pos := origin + Vector2(dir) * MAX_RAY_LENGTH
		var query := PhysicsRayQueryParameters2D.create(origin, to_pos, BEAM_COLLISION_MASK, exclude_rids)
		query.collide_with_bodies = true
		query.collide_with_areas = true
		query.hit_from_inside = true
		var hit := space_state.intersect_ray(query)
		if hit.is_empty():
			beam_points.append(to_pos)
			break

		var hit_pos: Vector2 = hit["position"]
		var collider = hit["collider"]
		if collider is CrystalMirror:
			var mirror := collider as CrystalMirror
			var reflect_pt := Vector2(mirror.global_position.x, origin.y) if dir.x != 0 else Vector2(origin.x, mirror.global_position.y)
			beam_points.append(reflect_pt)
			if bounce_count >= MAX_BOUNCES:
				break
			bounce_count += 1
			dir = mirror.reflect(dir)
			origin = reflect_pt
			exclude_rids = [mirror.get_rid()]
			continue
		elif collider is SunCrystal:
			var crystal := collider as SunCrystal
			beam_points.append(crystal.global_position)
			if not newly_lit.has(crystal):
				newly_lit.append(crystal)
			break
		else:
			beam_points.append(hit_pos)
			break

	var my_id := get_instance_id()
	var silent_initial := not _has_traced_once
	_has_traced_once = true
	for crystal in newly_lit:
		crystal.set_lit_by(my_id, true, silent_initial)
	for prev in _lit_crystals:
		if is_instance_valid(prev) and not newly_lit.has(prev):
			prev.set_lit_by(my_id, false)
	_lit_crystals = newly_lit

	_update_lines()
	_update_player_shimmer()


func _clear_lit_crystals() -> void:
	var my_id := get_instance_id()
	for prev in _lit_crystals:
		if is_instance_valid(prev):
			prev.set_lit_by(my_id, false)
	_lit_crystals.clear()


func _clear_player_shimmer() -> void:
	if _shimmering_player != null and is_instance_valid(_shimmering_player):
		_shimmering_player.set_beam_shimmer_source(get_instance_id(), false)
	_shimmering_player = null


func _update_player_shimmer() -> void:
	var tree := get_tree()
	if tree == null:
		return
	var players := tree.get_nodes_in_group("player")
	if players.is_empty() or not (players[0] is Player):
		_clear_player_shimmer()
		return
	var p := players[0] as Player
	if _shimmering_player != null and _shimmering_player != p:
		_clear_player_shimmer()
	var p_rect := p.get_world_bounds()
	var overlaps := false
	for i in range(beam_points.size() - 1):
		if _segment_intersects_rect(beam_points[i], beam_points[i + 1], p_rect):
			overlaps = true
			break
	if overlaps:
		_shimmering_player = p
		p.set_beam_shimmer_source(get_instance_id(), true)
	else:
		_clear_player_shimmer()


func _segment_intersects_rect(a: Vector2, b: Vector2, rect: Rect2) -> bool:
	var inflated := rect.grow(2.0)
	if is_equal_approx(a.x, b.x) or is_equal_approx(a.y, b.y):
		var min_x := minf(a.x, b.x)
		var max_x := maxf(a.x, b.x)
		var min_y := minf(a.y, b.y)
		var max_y := maxf(a.y, b.y)
		var seg_rect := Rect2(Vector2(min_x, min_y), Vector2(maxf(max_x - min_x, 0.01), maxf(max_y - min_y, 0.01)))
		return seg_rect.intersects(inflated)
	if inflated.has_point(a) or inflated.has_point(b):
		return true
	var tl := inflated.position
	var tr := Vector2(inflated.end.x, inflated.position.y)
	var br := inflated.end
	var bl := Vector2(inflated.position.x, inflated.end.y)
	return (
		Geometry2D.segment_intersects_segment(a, b, tl, tr) != null
		or Geometry2D.segment_intersects_segment(a, b, tr, br) != null
		or Geometry2D.segment_intersects_segment(a, b, br, bl) != null
		or Geometry2D.segment_intersects_segment(a, b, bl, tl) != null
	)


func _update_lines() -> void:
	var local_pts := PackedVector2Array()
	for pt in beam_points:
		local_pts.append(to_local(pt))
	if beam_glow != null:
		beam_glow.points = local_pts
		beam_glow.visible = local_pts.size() >= 2
	if beam_core != null:
		beam_core.points = local_pts
		beam_core.visible = local_pts.size() >= 2


func _sync_emitter_visual() -> void:
	if emitter_gem != null:
		emitter_gem.color = Color(1.0, 0.94, 0.62, 1.0) if active else Color(0.5, 0.5, 0.65, 1.0)


static func _normalize_cardinal(dir: Vector2i) -> Vector2i:
	if absi(dir.x) >= absi(dir.y):
		return Vector2i(-1, 0) if dir.x < 0 else Vector2i(1, 0)
	return Vector2i(0, -1) if dir.y < 0 else Vector2i(0, 1)
