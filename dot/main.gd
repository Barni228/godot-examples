extends Control

@export_range(0, 10, 0.01, "or_greater") var line_width: float = 3

var panning: bool = false
var normalize_length: bool = false

## the currently selected moving point
var moving_point: Node2D


@onready var default_position_scale = %OuterLayer.radius

@onready var position_scale = default_position_scale:
	set(value):
		position_scale = value
		%OuterLayer.radius = position_scale

func _ready() -> void:
	update()

# with gui_input, points will not move when clicking outline checkbox
# but they will not work outside of this control (so when u zoom out)
func _input(event: InputEvent) -> void:
# func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"zoom_in"):
		%Camera2D.zoom *= 1.25

	elif event.is_action_pressed(&"zoom_out"):
		%Camera2D.zoom /= 1.25
	
	elif event.is_action_pressed(&"zoom_reset"):
		%Camera2D.zoom = Vector2.ONE
	
	elif event.is_action_pressed(&"increase_scale"):
		position_scale *= 1.25
		update()

	elif event.is_action_pressed(&"decrease_scale"):
		position_scale /= 1.25
		update()
	
	elif event.is_action_pressed(&"reset_scale"):
		position_scale = default_position_scale
		update()
	
	elif event.is_action_pressed(&"pan_reset"):
		%Camera2D.offset = Vector2.ZERO

	elif event.is_action(&"pan"):
		panning = event.is_pressed()
		# this cursor logic is only for Control nodes, for Node2D use Input.set_default_cursor_shape(Input.CURSOR_DRAG)
		if panning:
			set_default_cursor_shape(CURSOR_DRAG)
		else:
			set_default_cursor_shape(CURSOR_ARROW)
	
	elif event.is_action(&"move_point"):
		if event.is_pressed():
			moving_point = find_nearest_point(get_global_mouse_position())
			update()
		else:
			moving_point = null
	
	elif event.is_action(&"normalize_length"):
		normalize_length = event.is_pressed()
		update()

	if event is InputEventMouseMotion:
		if panning:
			# respect the zoom setting when panning, because event.relative is relative to screen, not camera
			%Camera2D.offset -= event.relative / %Camera2D.zoom

		elif moving_point:
			update()


func update() -> void:
	if moving_point:
		moving_point.global_position = get_global_mouse_position()
		if normalize_length:
			moving_point.position = moving_point.position.normalized() * position_scale

	var p1: Vector2 = %MovingPoint1.position / position_scale
	var p2: Vector2 = %MovingPoint2.position / position_scale

	var dot: float = p1.dot(p2)

	%DotLabel.text = "%.2f" % dot
	%Point1Len.text = "%.2f" % p1.length()
	%Point2Len.text = "%.2f" % p2.length()
	queue_redraw()
	

func _draw() -> void:
	var center = %CenterPoint.global_position
	
	# Draw lines from center to each point using their color
	draw_line(center, %MovingPoint1.global_position, %MovingPoint1.color, line_width)
	draw_line(center, %MovingPoint2.global_position, %MovingPoint2.color, line_width)
	
	# # Draw projection of p1 onto p2 as dashed green
	# var vec2 = %MovingPoint2.global_position - center
	# var vec1 = %MovingPoint1.global_position - center
	# var proj_length = vec1.dot(vec2.normalized())
	# var proj_point = center + vec2.normalized() * proj_length
	# draw_circle(proj_point, 5, Color(0, 1, 0))
	
	# # Dashed effect
	# var segments = 10
	# var seg_vec = (proj_point - center) / segments
	# for i in range(segments):
	# 	if i % 2 == 0:
	# 		draw_line(center + seg_vec * i, center + seg_vec * (i + 1), Color(0, 1, 0), 2)

func find_nearest_point(pos: Vector2) -> Node2D:
	var nodes := get_tree().get_nodes_in_group("point")
	if nodes.is_empty():
		return null

	var nearest: Node2D = nodes[0]
	var min_dist := nearest.global_position.distance_to(pos)

	for i in nodes:
		var dist = i.global_position.distance_to(pos)
		if dist < min_dist:
			min_dist = dist
			nearest = i

	return nearest

func _toggle_outline(toggle_on: bool) -> void:
	%OuterLayer.visible = toggle_on
