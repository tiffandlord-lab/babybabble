# res://scripts/status_data.gd
extends Resource
class_name StatusData

enum StatusType { FIRE, WATER, AIR, EARTH }

static var STATUSES = {
	"burn": {
		"name":        "Burn",
		"type":        StatusType.FIRE,
		"tick_damage": 5,        # damage each turn
		"icon":        "res://assets/icons/burn.png"
	},
	"wet": {
		"name":        "Wet",
		"type":        StatusType.WATER,
		"tick_damage": 0,
		"icon":        "res://assets/icons/wet.png"
	},
	"gust": {
		"name":        "Gust",
		"type":        StatusType.AIR,
		"tick_damage": 0,
		"icon":        "res://assets/icons/gust.png"
	},
	"quake": {
		"name":        "Quake",
		"type":        StatusType.EARTH,
		"tick_damage": 0,
		"icon":        "res://assets/icons/quake.png"
	},
}
