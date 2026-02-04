
extends StaticBody2D

@export var split_angle_deg: float = 30.0
@export var split_ratio: float = 0.5 # for color/energy if used

func _ready():
	add_to_group("Splitter")

# Called by Level when hit; returns array of new directions
func on_hit(incoming: Vector2, normal: Vector2) -> Array:
	var primary = incoming - 2 * incoming.dot(normal) * normal
	var angle = split_angle_deg * deg_to_rad(1)
	var left = primary.rotated(angle).normalized()
	var right = primary.rotated(-angle).normalized()
	return [left, right]
