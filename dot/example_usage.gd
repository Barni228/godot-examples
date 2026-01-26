@tool
extends Node2D

## Field of View or this 
@export_range(0, 180, 0.1, "radians_as_degrees") var fov: float = PI / 2:
	set(value):
		fov = value
		queue_redraw()

@export var fov_color: Color = Color(0, 1, 1, 0.4):
	set(value):
		fov_color = value
		queue_redraw()

@export_range(0, 1000, 1, "or_greater") var fov_range: float = 600.0:
	set(value):
		fov_range = value
		queue_redraw()

@export var rotating: bool = true:
	set(value):
		rotating = value
		rotation = 0


func _process(delta: float) -> void:
	if rotating:
		# rotate 20% of full circle every second
		rotation += TAU * 0.2 * delta

	var target_pos = get_global_mouse_position()
	var to_target = (target_pos - global_position).normalized()

	var facing = Vector2.from_angle(rotation)

	# this is how it would work without dot
	# var angle = facing.angle_to(to_player)
	# if -fov / 2 < angle && angle < fov / 2:

	# if we are looking at the player enough, change color
	if facing.dot(to_target) > cos(fov / 2):
		modulate = Color.RED
	else:
		modulate = Color.WHITE

func _draw() -> void:
	# draw fov, using arc with very big width
	# fov_range / 2 + 64 is center of the arc line, but 64px away from the character to make it slightly nicer
	draw_arc(Vector2.ZERO, fov_range / 2 + 64, -fov / 2, fov / 2, 32, fov_color, fov_range)
