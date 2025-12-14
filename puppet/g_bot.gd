extends Node2D

enum Selecting {
    RIGHT,
    LEFT,
    NONE,
}

var selecting := Selecting.NONE
var current: Node2D = null

var prev_mouse_pos = Vector2.ZERO
@export var hint: Hint
@onready var arm_left: Node2D = $SkeletonTargets/ArmLeft
@onready var arm_right: Node2D = $SkeletonTargets/ArmRight
@onready var leg_left: Node2D = $SkeletonTargets/LegLeft
@onready var leg_right: Node2D = $SkeletonTargets/LegRight

func _process(_delta: float) -> void:
    var multiplier = 1
    if Input.is_action_pressed(&"precision"):
        multiplier = 0.2

    if current:
        current.global_position -= (prev_mouse_pos - get_global_mouse_position()) * multiplier

        # Clamp the position to stay within 700 pixels of character
        var character_pos = Vector2.ZERO
        if current.global_position.distance_to(character_pos) > 700:
            # take direction in which this point wanted to go, and move it by 700
            current.global_position = character_pos + (current.global_position - character_pos).normalized() * 700

        # show a circle where current thing is
        hint.hint_circle_temp(current.global_position)


    prev_mouse_pos = get_global_mouse_position()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed(&"cancel"):
        selecting = Selecting.NONE
        current = null
    
    elif event.is_action_pressed(&"flip"):
        scale.x *= -1
    
    if selecting == Selecting.RIGHT:
        if event.is_action_pressed(&"select_hand"):
            current = arm_right
            selecting = Selecting.NONE
        elif event.is_action_pressed(&"select_leg"):
            current = leg_right
            selecting = Selecting.NONE
    
    elif selecting == Selecting.LEFT:
        if event.is_action_pressed(&"select_hand"):
            current = arm_left
            selecting = Selecting.NONE
        elif event.is_action_pressed(&"select_leg"):
            current = leg_left
            selecting = Selecting.NONE
    
    else:
        if event.is_action_pressed(&"select_left"):
            selecting = Selecting.LEFT
        elif event.is_action_pressed(&"select_right"):
            selecting = Selecting.RIGHT