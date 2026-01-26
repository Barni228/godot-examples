@tool
class_name Circle extends Node2D

## Color of the circle
@export var color: Color = Color.RED:
	set(value):
		color = value
		queue_redraw()

## Radius of the circle
@export_range(0, 100, 0.1, "or_greater") var radius: float = 100:
	set(value):
		radius = value
		queue_redraw()

## Whether the circle is filled
@export var filled: bool = true:
	set(value):
		filled = value
		if filled:
			width = -1
			notify_property_list_changed()
		queue_redraw()

## Width of the circle, only applies if not filled
@export_range(0, 10, 0.01, "or_less", "or_greater") var width: float = -1.0:
	set(value):
		width = value
		queue_redraw()

## Whether the circle is antialiased (makes it look more smooth)
@export var antialiased: bool = false:
	set(value):
		antialiased = value
		queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color, filled, width, antialiased)
	# if filled:
	# 	draw_circle(Vector2.ZERO, radius, color, filled, width, antialiased)
	# else:
	# 	draw_circle(Vector2.ZERO, radius, color, width, antialiased, filled)
