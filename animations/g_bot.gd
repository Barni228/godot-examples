extends Node2D

enum Selecting {
    Right,
    Left,
}
var selecting = null

var prev_mouse_pos = Vector2.ZERO
@onready var arm_left = $SkeletonTargets/ArmLeft
@onready var arm_right = $SkeletonTargets/ArmRight
@onready var leg_left = $SkeletonTargets/LegLeft
@onready var leg_right = $SkeletonTargets/LegRight
@onready var current = null

func _process(_delta: float) -> void:
    var multiplier = 1
    if Input.is_action_pressed(&"precision"):
        multiplier = 0.2

    if current:
        current.global_position -= (prev_mouse_pos - get_global_mouse_position()) * multiplier

    prev_mouse_pos = get_global_mouse_position()
    

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed(&"cancel"):
        selecting = null
        current = null
    
    if selecting == Selecting.Right:
        if event.is_action_pressed(&"select_hand"):
            current = arm_right
        elif event.is_action_pressed(&"select_leg"):
            current = leg_right
    
    elif selecting == Selecting.Left:
        if event.is_action_pressed(&"select_hand"):
            current = arm_left
        elif event.is_action_pressed(&"select_leg"):
            current = leg_left
    
    else:
        if event.is_action_pressed(&"select_left"):
            selecting = Selecting.Left
        elif event.is_action_pressed(&"select_right"):
            selecting = Selecting.Right