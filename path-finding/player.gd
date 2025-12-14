extends CharacterBody2D

var wait_to_update := false
# weather we need to fully update the path
var points: Array[Node2D] = []
var point_image := preload("res://icon.svg")
# array with line points for [player to first points], [all middle points], [last point to cursor]
var path_line_points: Array[PackedVector2Array] = [[], [], []]
# cache so we dont recalculate path to same points over and over
var point_cache := {}
@export var speed: int = 700
@export var path_line: Line2D
@export var points_parent: Node2D

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D

func _ready() -> void:
    # wait for path finding map to load
    await get_tree().create_timer(0.1).timeout
    nav_agent.target_position = get_global_mouse_position()

# FIXME: if point is close to a wall, our player will get stuck
func _physics_process(_delta: float) -> void:
    if wait_to_update:
        return
    # if we came to the first point
    if nav_agent.is_navigation_finished() and !points.is_empty():
        # wait for navigation agent to update
        wait_to_update = true
        # delete the point to which we came
        var point: Node2D = points.pop_front()
        point_cache.erase(point.global_position)
        point.queue_free()
        # update the path because we removed a point
    if not nav_agent.is_target_reachable():
        return
    
    # go the way navigation agent tells us
    # if we hit a wall, the sprite will slide on it with our set speed
    # because we set `motion_mode` to floating, and `wall_min_slide_angle` to 0
    var direction := global_position.direction_to(nav_agent.get_next_path_position())
    velocity = direction * speed
    move_and_slide()

func _on_update_path_timer_timeout() -> void:
    # update path line FIRST because it will screw up nav agent target pos
    update_full_path(nav_agent)
    # if there are no reachable points, then we will go to cursor position
    if not select_reachable():
        nav_agent.target_position = get_global_mouse_position()
    # tell program to no longer wait
    wait_to_update = false

func select_reachable() -> bool:
    if points.is_empty():
        return false
    # get current point
    nav_agent.target_position = points[0].global_position
    # if it is unreachable, remove it but it will still be visible in game
    # and then try to select another point
    if not nav_agent.is_target_reachable():
        points.remove_at(0)
        return select_reachable()
    else:
        return true

func _input(event: InputEvent) -> void:
    if event.is_action_pressed(&"add point"):
        var point := Sprite2D.new()
        points_parent.add_child(point)
        point.texture = point_image
        point.global_position = get_global_mouse_position()
        points.append(point)
    elif event is InputEventKey and event.keycode == KEY_ENTER:
        print_debug()
        print("points: ", points)
        print("path_line.points: ", path_line.points)
        print("nav agent path: ", nav_agent.get_current_navigation_path())

# this will screw up your nav_agent target position, so set it back after calling this
# we cache points with their Sprite2D reference and not their position (as ChatGPT said)
# because if we would cache them by their position, and we had two points at the same position
# then first point would cache its good path (some zigzag)
# then second point would override that cache to move from current pos to current pos
# and on next path frame, the first one would use the "move from here to here" cache
# which would result in a straight line from previous position to current position without path finding
# TODO: but why would second point override the first cache? why it does not use it
func update_full_path(navigation_agent: NavigationAgent2D) -> void:
    # remove all current points and reset the points array
    path_line.clear_points()

    # current point position, will be changed every iteration
    var previous_pos := global_position
    # all points including cursor position
    var _points: PackedVector2Array = (
        points.map(func(s: Node2D) -> Vector2: return s.global_position) +
        [get_global_mouse_position()]
    )

    var last: int = _points.size() - 1
    for i in _points.size():
        # get the position of current point
        var pos: Vector2 = _points[i]
        # if point is cursor, it will be null, otherwise it is the point sprite
        # if cursor was just a moving sprite then we wouldn't need to do this
        # but cursor would still need special attention, because it is moving
        var point: Node2D = null
        if i != last:
            point = points[i]
        
        # the points for the line
        var nav_path: PackedVector2Array
        # if we have the point in cache, get path for it
        # we cannot cache player (first iteration) or cursor (last iteration)
        # because those are always moving
        if point_cache.has(point) and i != 0 and i != last:
            nav_path = point_cache[point]
        else:
            # check if point is reachable
            navigation_agent.target_position = pos
            # if point is unreachable, we try to remove it and skip to next iteration
            # so we would not have any line added for that point
            if not navigation_agent.is_target_reachable():
                if i != last:
                    points.remove_at(i)
                continue

            # get path to the current point from the previous point
            nav_path = NavigationServer2D.map_get_path(
                navigation_agent.get_navigation_map(), previous_pos, pos, true
            )
            # cache it, if it is player or cursor then we just will not look for this cache
            point_cache[point] = nav_path

        # apply the points to the line2D
        for p: Vector2 in nav_path:
            path_line.add_point(p)

        previous_pos = pos
    

# func update_path(navigation_agent: NavigationAgent2D) -> void:
#     update_full_path(navigation_agent)
# #     if line_full_update:
# #         update_full_path(navigation_agent)
# #         line_full_update = false
# #         return
# #     # if there are no points, then full path abroach is not slow
# #     if path_line.points.is_empty() or points.is_empty():
# #         update_full_path(navigation_agent)
# #         return

# #     # regenerate path from player to first point
# #     var first_point_path := NavigationServer2D.map_get_path(
# #         navigation_agent.get_navigation_map(), global_position, points[0].global_position, true
# #     )
# #     if first_point_path.size() > 0:
# #         path_line_points[0] = first_point_path

# #     # regenerate path from last point to cursor
# #     var last_point_path := NavigationServer2D.map_get_path(
# #         navigation_agent.get_navigation_map(), points[-1].global_position, get_global_mouse_position(), true
# #     )
# #     if last_point_path.size() > 0:
# #         path_line_points[2] = last_point_path

# #     # update the points
# #     path_line.clear_points()
# #     for arr: PackedVector2Array in path_line_points:
# #         for point: Vector2 in arr:
# #             path_line.add_point(point)
