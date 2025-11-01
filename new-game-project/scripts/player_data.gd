# player_data.gd
extends Resource
class_name PlayerData

# Define each party member with their allowed skill types
static var PARTY = {
	"hero": {
		"name":   "Hero",
		"hp":     30,
		"max_hp": 30,
		"attack": 5,
		"speed":  10,
		"sprite": "res://assets/hero.png",
		"skill_types": [SkillData.SkillType.MIGHT]
	},
	"mage": {
		"name":   "Mage",
		"hp":     20,
		"max_hp": 20,
		"attack": 8,
		"speed":  7,
		"sprite": "res://assets/mage.png",
		"skill_types": [SkillData.SkillType.MAGIC]
	},
	"cleric": {
		"name":   "Cleric",
		"hp":     25,
		"max_hp": 25,
		"attack": 4,
		"speed":  6,
		"sprite": "res://assets/cleric.png",
		"skill_types": [SkillData.SkillType.HEAL]
		},
	"theif": {
		"name":   "Thief",
		"hp":     10,
		"max_hp": 20,
		"attack": 8,
		"speed":  10,
		"sprite": "res://assets/theif.png",
		"skill_types": [SkillData.SkillType.MIGHT]
	}
}
