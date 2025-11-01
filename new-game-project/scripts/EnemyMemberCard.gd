extends Button

@export var index := 0
@export var enemy_name := "Enemy"
@export var hp := 0
@export var max_hp := 0

@onready var name_label = $PanelContainer/VBoxContainer/HBoxContainer/NameLabel
@onready var hp_label   = $PanelContainer/VBoxContainer/HBoxContainer2/VBoxContainer/HPValue

func _ready():
	focus_mode = Control.FOCUS_NONE
	# shrink to fit your content instead of filling parent
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical   = Control.SIZE_SHRINK_CENTER
	custom_minimum_size   = Vector2.ZERO

	# prevent children from intercepting mouse clicks
	for child in get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# populate immediately
	_refresh()
	
func _refresh():
	if name_label:
		name_label.text = enemy_name
	if hp_label:
		hp_label.text = "%d / %d" % [hp, max_hp]

func set_enemy(data: Dictionary) -> void:
	enemy_name = data.get("name", enemy_name)
	hp         = data.get("hp", hp)
	max_hp     = data.get("max_hp", max_hp)
	_refresh()
