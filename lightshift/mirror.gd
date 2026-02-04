extends StaticBody2D

@export var snap_degrees: float = 15.0
@export var one_use: bool = false
var used: bool = false

func _ready():
	add_to_group("Mirror")

# Called by Level when a ray hits this mirror; returns new direction
func on_hit(incoming: Vector2, hit_normal: Vector2) -> Vector2:
	if one_use and used:
		return incoming # no reflection; pass through or absorb
	var out_dir = incoming - 2 * incoming.dot(hit_normal) * hit_normal
	if one_use:
		used = true
		# optional: change sprite or disable collision
	return out_dir.normalized()

# Input handling for rotating mirror in editor/play
func _input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton and event.pressed:
		# start drag or rotate
		pass

func rotate_by_snap(delta_deg: float):
	rotation_degrees += delta_deg
	rotation_degrees = round(rotation_degrees / snap_degrees) * snap_degrees
