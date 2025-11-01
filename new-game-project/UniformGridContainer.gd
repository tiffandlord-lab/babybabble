# res://ui/UniformGridContainer.gd
extends GridContainer

func _notification(what):
	if what == NOTIFICATION_SORT_CHILDREN:
		var total = get_child_count()
		var cols  = columns
		if total == 0 or cols <= 0:
			return

		# How many rows we need
		var rows = int(ceil(float(total) / cols))

		# Read the theme constants correctly
		var hsep = get_theme_constant("h_separation")
		var vsep = get_theme_constant("v_separation")

		# Use `size` (Godot 4) for our own rect
		var avail = size

		# Compute each cell’s width/height so they exactly fill the area
		var cell_w = (avail.x - hsep * (cols - 1)) / cols
		var cell_h = (avail.y - vsep * (rows - 1)) / rows
		var cell_size = Vector2(cell_w, cell_h)

		# Force every Control‐child down to that exact size
		for child in get_children():
			if child is Control:
				child.custom_minimum_size = cell_size
