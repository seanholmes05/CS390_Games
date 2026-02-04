extends Node2D


@export var max_bounces: int = 8
@export var max_branches: int = 64
@onready var beam_line: Line2D = $Visualizer/BeamLine

var debug_show_all = true

func _ready():
	# connect emitters
	for emitter in $Emitters.get_children():
		emitter.connect("request_trace", Callable(self, "on_request_trace"))

func on_request_trace(origin: Vector2, dir: Vector2, color: Color):
	print("Emmiters found: ", $Emitters.get_children())
	print("Level received trace ")
	var traces = trace_beam(origin, dir.normalized(), color)
	draw_traces(traces)

# trace_beam returns array of traces; each trace is dict {points: PoolVector2Array, color: Color}
func trace_beam(start_pos: Vector2, start_dir: Vector2, color: Color):
	var queue = [
		{ "pos": start_pos, "dir": start_dir.normalized(), "color": color, "bounces": 0 }]

	var traces = []

	while queue.size() > 0:
		var beam = queue.pop_front()
		var pos = beam.pos
		var dir = beam.dir
		var current_color = beam.color
		var bounces = beam.bounces

		var points = [pos]

		for i in range(max_bounces):
			var space = get_world_2d().direct_space_state
			var to = pos + dir * 2000
			var query = PhysicsRayQueryParameters2D.create(pos, to)
			var res = space.intersect_ray(query)
			
			if not res:
				# No hit → draw straight line and stop this beam
				points.append(to)
				break

			var hit_pos = res.position
			var collider = res.collider
			var normal = res.normal

			points.append(hit_pos)

			# --- MIRROR ---
			if collider.is_in_group("Mirror"):
				dir = dir.bounce(normal).normalized()
				pos = hit_pos + dir * 0.1
				continue

			# --- SPLITTER ---
			elif collider.is_in_group("Splitter"):
				var new_dirs = collider.call("on_hit", dir, normal)

				for nd in new_dirs:
					queue.append({
						"pos": hit_pos + nd * 0.1,
						"dir": nd.normalized(),
						"color": current_color,
						"bounces": bounces + 1})

				break  # stop THIS beam, but allow queue to continue

			# --- WALL / DEFAULT ---
			else:
				break  # stop this beam entirely

		traces.append({ "points": points, "color": current_color })

	return traces


func draw_traces(traces: Array):
	# For prototype: draw only first trace on Line2D; extend to multiple Line2D nodes for branches
	beam_line.clear_points()
	if traces.size() == 0:
		return
	# flatten first trace
	var p = traces[0]["points"]
	beam_line.width = 6
	beam_line.default_color = traces[0]["color"]
	for pt in p:
		print("Emmiter fired from ", global_position)
		beam_line.add_point(pt)
	# optional: spawn additional Line2D nodes for other traces

func reflect(direction: Vector2, normal: Vector2) -> Vector2:
	return (direction - 2 * direction.dot(normal) * normal).normalized()

func color_mix(a: Color, b: Color) -> Color:
	return Color(min(a.r + b.r, 1.0), min(a.g + b.g, 1.0), min(a.b + b.b, 1.0), 1.0)
