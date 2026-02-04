extends StaticBody2D

@export var required_color: Color = Color(1, 1, 1)
@export var tolerance: float = 0.1

signal hit_success()

func _ready():
	add_to_group("Target")

func check_hit(beam_color: Color) -> bool:
	# simple color distance check
	var d = (beam_color.r - required_color.r)**2 + (beam_color.g - required_color.g)**2 + (beam_color.b - required_color.b)**2
	if d <= tolerance * tolerance:
		emit_signal("hit_success")
		return true
	return false
