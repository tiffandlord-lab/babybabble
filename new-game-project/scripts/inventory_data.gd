extends Resource
class_name InventoryData

# master definitions
static var ITEMS = {
	"potion": {
		 "name":        "Health Potion",
		"type":        "consumable",
		"effect":      {"heal": 20},
		"icon":        "res://assets/potion.png"
	},
	"fire_scroll": {
		"name":    "Scroll of Fireball",
		"type":    "consumable",
		"skill_id":"fireball",            # <-- tie this to your SkillData.SKILLS["fireball"]
		"icon":    "res://assets/scroll_fire.png"
	},
	"amulet": {
		"name":        "Silver Amulet",
		"type":        "trinket",
		"effect":      {"attack_bonus": 2},
		"icon":        "res://assets/amulet.png"
	},
	# …add more…
}

# player’s carried counts
static var inventory := {
	"potion": 3,
	"fire_scroll":  1,
	"amulet": 1,
}
