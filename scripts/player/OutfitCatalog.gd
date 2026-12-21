class_name OutfitCatalog
extends RefCounted
## Single source of truth for all outfit/accessory metadata (Open/Closed for Phase 2+).
## Adding a new outfit only requires adding one entry to ITEMS and its localization key.

const DEFAULT_PALETTE := "palette_pink"
const GLADE_TILES := preload("res://assets/sprites/glade_tiles.png")
const STAR_REGION := Rect2(136, 115, 7, 7)

const ITEMS := {
	"palette_pink": {
		"slot": "palette_id",
		"palette": {
			"hair_main": Color("ff9ecb"), "hair_shadow": Color("d6689e"),
			"tunic_main": Color("3e9ada"), "tunic_shadow": Color("4665c8"),
		},
	},
	"palette_lavender": {
		"slot": "palette_id",
		"palette": {
			"hair_main": Color("d9b8ff"), "hair_shadow": Color("a783e0"),
			"tunic_main": Color("9a7be0"), "tunic_shadow": Color("6e52b8"),
		},
	},
	"palette_gold": {
		"slot": "palette_id",
		"palette": {
			"hair_main": Color("ffe07a"), "hair_shadow": Color("d9a93a"),
			"tunic_main": Color("f5b83d"), "tunic_shadow": Color("c2862a"),
		},
	},
	"palette_turquoise": {
		"slot": "palette_id",
		"palette": {
			"hair_main": Color("8ff0e3"), "hair_shadow": Color("45bfb1"),
			"tunic_main": Color("2ec4b6"), "tunic_shadow": Color("1d8c84"),
		},
	},
	"palette_crystal": {
		"slot": "palette_id",
		"palette": {
			"hair_main": Color("b8e6ff"), "hair_shadow": Color("6ba8e5"),
			"tunic_main": Color("6b7cff"), "tunic_shadow": Color("4849b8"),
		},
	},
	"palette_aurora": {
		"slot": "palette_id",
		"palette": {
			"hair_main": Color("ffd4f2"), "hair_shadow": Color("d485cf"),
			"tunic_main": Color("7ce8d0"), "tunic_shadow": Color("47a8b8"),
		},
	},
	"head_none": {
		"slot": "head_id",
		"texture": null,
		"offset": Vector2.ZERO,
	},
	"crown_gold": {
		"slot": "head_id",
		"texture": preload("res://assets/sprites/crown_gold.png"),
		"offset": Vector2.ZERO,
	},
	"outfit_sunflower": {
		"slot": "head_id",
		"texture": preload("res://assets/sprites/sunflower_wreath.png"),
		"offset": Vector2(0, 2),
	},
	"cloud_bow": {
		"slot": "head_id",
		"texture": preload("res://assets/sprites/cloud_bow.png"),
		"offset": Vector2(0, 2),
	},
	"back_none": {
		"slot": "back_id",
		"texture": null,
		"offset": Vector2.ZERO,
	},
	"wings_fairy": {
		"slot": "back_id",
		"texture": preload("res://assets/sprites/wings_fairy.png"),
		"offset": Vector2.ZERO,
	},
	"wings_pegasus": {
		"slot": "back_id",
		"texture": preload("res://assets/sprites/wings_pegasus.png"),
		"offset": Vector2.ZERO,
	},
	"trail_none": {
		"slot": "trail_id",
		"trail": {},
	},
	"trail_stars": {
		"slot": "trail_id",
		"trail": {
			"amount": 14,
			"lifetime": 0.7,
			"color": Color(1.0, 1.0, 1.0, 1.0),
		},
	},
	## Rainbow Prism Trail (Cavern 6 Star-Ride Prism Vault reward): the star particles cycle through
	## the rainbow over their lifetime.
	"trail_prism": {
		"slot": "trail_id",
		"trail": {
			"amount": 18,
			"lifetime": 0.8,
			"color": Color(1.0, 1.0, 1.0, 1.0),
			"rainbow": true,
		},
	},
}

## Rainbow stops (red, orange, yellow, green, blue, violet) for "rainbow" trails.
const RAINBOW_COLORS: Array[Color] = [
	Color(1.0, 0.42, 0.5, 1.0),
	Color(1.0, 0.7, 0.32, 1.0),
	Color(1.0, 0.95, 0.4, 1.0),
	Color(0.48, 0.96, 0.6, 1.0),
	Color(0.48, 0.74, 1.0, 1.0),
	Color(0.8, 0.56, 1.0, 1.0),
]


static func build_slot_map() -> Dictionary:
	var slots: Dictionary = {}
	for id: String in ITEMS.keys():
		slots[id] = String(ITEMS[id]["slot"])
	return slots


static func get_item(id: String) -> Dictionary:
	return ITEMS.get(id, {})


static func get_palette(id: String) -> Dictionary:
	var item: Dictionary = ITEMS.get(id, ITEMS[DEFAULT_PALETTE])
	return item.get("palette", ITEMS[DEFAULT_PALETTE]["palette"])


static func make_star_atlas_texture() -> AtlasTexture:
	var star := AtlasTexture.new()
	star.atlas = GLADE_TILES
	star.region = STAR_REGION
	return star


## Rainbow colour ramp across a particle's lifetime, fading out at the end.
static func make_rainbow_ramp() -> GradientTexture1D:
	var g := Gradient.new()
	var offsets := PackedFloat32Array()
	var colors := PackedColorArray()
	var n := RAINBOW_COLORS.size()
	for i in range(n):
		offsets.append(float(i) / float(n))
		colors.append(RAINBOW_COLORS[i])
	var last := RAINBOW_COLORS[n - 1]
	offsets.append(1.0)
	colors.append(Color(last.r, last.g, last.b, 0.0))
	g.offsets = offsets
	g.colors = colors
	var ramp := GradientTexture1D.new()
	ramp.gradient = g
	return ramp


static func make_fade_ramp(start_color: Color, end_color: Color) -> GradientTexture1D:
	var fade := Gradient.new()
	fade.set_color(0, start_color)
	fade.set_color(1, end_color)
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	return ramp
