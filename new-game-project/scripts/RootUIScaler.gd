extends Control

# The resolution you designed your UI for:
const DESIGN_RES = Vector2(1280, 720)

func _ready():
	# initial scale
	_adjust_scale()
	# whenever the window resizes, _notification will fire
	connect("resized", Callable(self, "_adjust_scale"))

func _notification(what):
	if what == NOTIFICATION_RESIZED:
		_adjust_scale()

func _adjust_scale():
	var win = get_viewport_rect().size
	# compute a uniform scale factor
	var sx = win.x / DESIGN_RES.x
	var sy = win.y / DESIGN_RES.y
	# pick the smaller if you want to preserve aspect without stretching
	var s  = min(sx, sy)
	scale = Vector2(s, s)
