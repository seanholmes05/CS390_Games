extends Node2D

@export var color: Color = Color(1, 0.2, 0.2)
@export var direction: Vector2 = Vector2.RIGHT
@export var enabled: bool = true

signal request_trace(origin: Vector2, dir: Vector2, color: Color)

func _ready():
	direction = direction.normalized()
	await get_tree().process_frame
	emit_beam()

func emit_beam():
	if not enabled:
		return
	emit_signal("request_trace", global_position, direction.normalized(), color)

# optional: rotate emitter in editor or via input
func set_direction_from_angle(deg: float):
	direction = Vector2.RIGHT.rotated(deg * deg_to_rad(1))
	
