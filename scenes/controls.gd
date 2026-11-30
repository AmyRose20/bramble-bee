extends CanvasLayer

# The screen height the controls were designed for
const DESIGN_HEIGHT := 1280.0


func _ready() -> void:
	# Re-position whenever the screen size changes (e.g. rotating, resizing)
	get_viewport().size_changed.connect(_pin_to_bottom)
	_pin_to_bottom()


func _pin_to_bottom() -> void:
	# On a taller screen, shift the controls down by the extra height,
	# so they always sit at the bottom
	var screen_height := get_viewport().get_visible_rect().size.y
	offset.y = screen_height - DESIGN_HEIGHT
