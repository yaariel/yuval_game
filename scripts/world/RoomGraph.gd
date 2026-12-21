class_name RoomGraph
extends RefCounted
## Static world-map metadata for PauseMenu's visited-room map (REQ-03).
## Defines biome color-coding, map coordinates, connections, and title keys for Sunlit Glade (rooms 1-6)
## and scales cleanly to Crystal Caverns in Stories 2-4.

const BIOME_COLORS := {
	"glade": Color(0.46, 0.84, 0.56, 1.0),
	"shrine": Color(0.76, 0.64, 1.0, 1.0),
	"caverns": Color(0.48, 0.8, 1.0, 1.0),
}

const BIOME_TITLE_KEYS := {
	"glade": "MAP_BIOME_GLADE",
	"shrine": "MAP_BIOME_SHRINE",
	"caverns": "MAP_BIOME_CAVERNS",
}

const ROOM_ORDER: Array[String] = [
	"room_1",
	"room_2",
	"room_3",
	"room_6",
	"room_4",
	"room_5",
	"cavern_1",
	"cavern_2",
	"cavern_3",
	"cavern_6",
	"cavern_4",
	"cavern_5",
]

const ROOMS := {
	"room_1": {
		"room_id": "room_1",
		"scene_path": "res://scenes/world/Room1.tscn",
		"biome": "glade",
		"title_key": "MAP_ROOM_1",
		"map_pos": Vector2(0, 1),
		"connections": ["room_2"],
	},
	"room_2": {
		"room_id": "room_2",
		"scene_path": "res://scenes/world/Room2.tscn",
		"biome": "glade",
		"title_key": "MAP_ROOM_2",
		"map_pos": Vector2(1, 1),
		"connections": ["room_1", "room_3"],
	},
	"room_3": {
		"room_id": "room_3",
		"scene_path": "res://scenes/world/Room3.tscn",
		"biome": "glade",
		"title_key": "MAP_ROOM_3",
		"map_pos": Vector2(2, 1),
		"connections": ["room_2", "room_4", "room_6"],
	},
	"room_6": {
		"room_id": "room_6",
		"scene_path": "res://scenes/world/Room6.tscn",
		"biome": "shrine",
		"title_key": "MAP_ROOM_6",
		"map_pos": Vector2(2, 0),
		"connections": ["room_3"],
	},
	"room_4": {
		"room_id": "room_4",
		"scene_path": "res://scenes/world/Room4.tscn",
		"biome": "glade",
		"title_key": "MAP_ROOM_4",
		"map_pos": Vector2(3, 1),
		"connections": ["room_3", "room_5"],
	},
	"room_5": {
		"room_id": "room_5",
		"scene_path": "res://scenes/world/Room5.tscn",
		"biome": "glade",
		"title_key": "MAP_ROOM_5",
		"map_pos": Vector2(4, 1),
		"connections": ["room_4", "room_1", "cavern_1", "cavern_5"],
	},
	"cavern_1": {
		"room_id": "cavern_1",
		"scene_path": "res://scenes/world/Cavern1.tscn",
		"biome": "caverns",
		"title_key": "MAP_ROOM_CAVERN_1",
		"map_pos": Vector2(5, 1),
		"connections": ["room_5", "cavern_2"],
	},
	"cavern_2": {
		"room_id": "cavern_2",
		"scene_path": "res://scenes/world/Cavern2.tscn",
		"biome": "caverns",
		"title_key": "MAP_ROOM_CAVERN_2",
		"map_pos": Vector2(6, 1),
		"connections": ["cavern_1", "cavern_3"],
	},
	"cavern_3": {
		"room_id": "cavern_3",
		"scene_path": "res://scenes/world/Cavern3.tscn",
		"biome": "caverns",
		"title_key": "MAP_ROOM_CAVERN_3",
		"map_pos": Vector2(7, 1),
		"connections": ["cavern_2", "cavern_4", "cavern_6"],
	},
	"cavern_6": {
		"room_id": "cavern_6",
		"scene_path": "res://scenes/world/Cavern6.tscn",
		"biome": "caverns",
		"title_key": "MAP_ROOM_CAVERN_6",
		"map_pos": Vector2(7, 2),
		"connections": ["cavern_3"],
	},
	"cavern_4": {
		"room_id": "cavern_4",
		"scene_path": "res://scenes/world/Cavern4.tscn",
		"biome": "caverns",
		"title_key": "MAP_ROOM_CAVERN_4",
		"map_pos": Vector2(8, 1),
		"connections": ["cavern_3", "cavern_5"],
	},
	"cavern_5": {
		"room_id": "cavern_5",
		"scene_path": "res://scenes/world/Cavern5.tscn",
		"biome": "caverns",
		"title_key": "MAP_ROOM_CAVERN_5",
		"map_pos": Vector2(8, 0),
		"connections": ["cavern_4", "room_5"],
	},
}


static func get_room(room_id: String) -> Dictionary:
	return ROOMS.get(room_id, {})


## Scene path for a room ID, or "" (with an error) if the ID is unknown.
static func get_scene_path(room_id: String) -> String:
	var path := String(get_room(room_id).get("scene_path", ""))
	if path.is_empty():
		push_error("RoomGraph: unknown room_id '%s'" % room_id)
	return path


static func get_room_by_path(scene_path: String) -> Dictionary:
	for room_id in ROOM_ORDER:
		var info: Dictionary = ROOMS[room_id]
		if String(info.get("scene_path", "")) == scene_path:
			return info
	return {}


static func get_all_room_ids() -> Array[String]:
	return ROOM_ORDER.duplicate()


static func get_biome_color(biome: String) -> Color:
	return BIOME_COLORS.get(biome, Color(0.8, 0.8, 0.9, 1.0)) as Color


static func get_biome_title_key(biome: String) -> String:
	return String(BIOME_TITLE_KEYS.get(biome, ""))
