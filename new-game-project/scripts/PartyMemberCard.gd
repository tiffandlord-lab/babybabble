extends Button

@export var index: int = 0   # index in the party array
@export var member_name: String = "Name"
@export var hp: int = 0
@export var max_hp: int = 0
@export var mp: int = 0
@export var max_mp: int = 0

# cache your sub-controls
@onready var name_label = $PanelContainer/VBoxContainer/HBoxContainer/NameLabel
@onready var hp_label   = $PanelContainer/VBoxContainer/HBoxContainer2/VBoxContainer/HPValue
@onready var mp_label   = $PanelContainer/VBoxContainer/HBoxContainer2/VBoxContainer2/MPValue

func _ready():
	focus_mode = Control.FOCUS_NONE

	# Make the Button fill whatever space the parent gives it:
	anchors_preset      = Control.PRESET_FULL_RECT
	offset_left         = 0
	offset_top          = 0
	offset_right        = 0
	offset_bottom       = 0
	size_flags_horizontal = Control.SIZE_FILL | Control.SIZE_EXPAND
	size_flags_vertical   = Control.SIZE_FILL | Control.SIZE_EXPAND
	custom_minimum_size   = Vector2.ZERO

	# Prevent any child from eating the click:
	for child in get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Now, if you have a container inside your card (e.g. a VBoxContainer
	# that holds the icon and HP label), tell *that* to shrink to fit:
	if has_node("ContentContainer"):
		var contents = $ContentContainer
		contents.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		contents.size_flags_vertical   = Control.SIZE_SHRINK_CENTER
		contents.custom_minimum_size   = Vector2.ZERO

func _refresh():
	# update labels
	name_label.text = member_name
	hp_label.text   = "%d / %d" % [hp, max_hp]
	mp_label.text   = "%d / %d" % [mp, max_mp]

# highlight/unhighlight this card
func set_selected(on: bool):
	modulate = Color.WHITE if on else Color(0.8, 0.8, 0.8)
