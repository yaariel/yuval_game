class_name ClueCatalog
extends RefCounted
## Single source of truth for the parent memory clues, one per rescued creature, in locket order.
## Used by CluePopup, PauseMenu's Memory Locket and the "x/total" progress line.
## To finish a clue, fill in its entry here and add its texts to localization/strings.csv.

const CLUES := {
	"clue_sunflower_necklace": {
		"title_key": "CLUE_SUNFLOWER_TITLE",
		"desc_key": "CLUE_SUNFLOWER_DESC",
		"short_key": "LOCKET_CLUE_1_SHORT",
		"texture": preload("res://assets/sprites/sunflower_necklace.png"),
	},
	"clue_straw_hat": {
		"title_key": "CLUE_STRAW_HAT_TITLE",
		"desc_key": "CLUE_STRAW_HAT_DESC",
		"short_key": "LOCKET_CLUE_2_SHORT",
		"texture": preload("res://assets/sprites/straw_hat_clue.png"),
	},
	## Phase 3 (Mermaid): its popup texts and picture do not exist yet, so the popup shows the short name.
	"clue_star_bow": {
		"title_key": "LOCKET_CLUE_3_SHORT",
		"desc_key": "",
		"short_key": "LOCKET_CLUE_3_SHORT",
		"texture": null,
	},
}


static func get_clue(clue_id: String) -> Dictionary:
	return CLUES.get(clue_id, {})


static func get_total() -> int:
	return CLUES.size()
