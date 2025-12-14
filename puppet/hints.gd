class_name Hint extends Node2D

class Drawing extends RefCounted:
    pass

class Circle extends Drawing:
    var pos: Vector2
    var radius: int
    var color: Color

    func _init(d_pos: Vector2, d_radius: int = 10, d_color := Color.RED) -> void:
        pos = d_pos
        radius = d_radius
        color = d_color
    

var drawings: Array[Drawing] = []
var temp_drawings: Array[Drawing] = []

func hint_circle(pos: Vector2, radius: int = 10, color := Color.RED) -> void:
    drawings.append(Circle.new(pos, radius, color))
    queue_redraw()

func hint_circle_temp(pos: Vector2, radius: int = 10, color := Color.RED) -> void:
    temp_drawings.append(Circle.new(pos, radius, color))
    queue_redraw()

func _draw() -> void:
    for drawing in drawings:
        if drawing is Circle:
            draw_circle(drawing.pos, drawing.radius, drawing.color)
        else:
            push_error("unexpected drawing type: ", drawing)
    
    for i in temp_drawings.size():
        var drawing = temp_drawings[i]
        if drawing is Circle:
            draw_circle(drawing.pos, drawing.radius, drawing.color)
        else:
            push_error("unexpected drawing type: ", drawing)

        temp_drawings.remove_at(i)