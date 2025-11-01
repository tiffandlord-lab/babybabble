# res://scripts/SkillData.gd
extends Resource
class_name SkillData

# Master list of all skills available in the game
enum SkillType { MIGHT, MAGIC, HEAL }
static var SKILLS = {
	"slash": {
		"name": "Slash",
		"type": SkillType.MIGHT,
		"power": 10,
		"target": "enemy"
	},
	"fireball": {
		"name": "Fireball",
		"type": SkillType.MAGIC,
		"power": 5,
		"target": "enemy",
		"status":"burn"
	},
	"heal": {
		"name": "Heal",
		"type": SkillType.HEAL,
		"power": 8,
		"target": "ally"
	}
}
