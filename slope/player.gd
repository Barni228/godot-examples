extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0

enum MoveType {
	MOVE_AND_SLIDE,
	VELOCITY_SLIDE,
	PURE_MOVE_AND_COLLIDE,
	CUSTOM_MOVE,
}

@export var debug_rect_up: ColorRect
@export var debug_rect_right: ColorRect
@export var debug_rect_down: ColorRect
@export var debug_rect_left: ColorRect

var in_air := false
var on_ceiling := false
var on_floor := false
var on_wall := false

# var move_type = MoveType.MOVE_AND_SLIDE
var move_type = MoveType.CUSTOM_MOVE

func _process(_delta: float) -> void:
	if on_floor_for_real():
		modulate = Color.WHITE
	else:
		modulate = Color.DARK_CYAN
	
	debug_rect_up.color = Color.TRANSPARENT
	debug_rect_right.color = Color.TRANSPARENT
	debug_rect_down.color = Color.TRANSPARENT
	debug_rect_left.color = Color.TRANSPARENT

	
	if on_wall:
		debug_rect_left.color = Color.WHITE
		debug_rect_right.color = Color.WHITE
	if on_floor:
		debug_rect_down.color = Color.WHITE
	if on_ceiling:
		debug_rect_up.color = Color.WHITE

func on_floor_for_real() -> bool:
	match move_type:
		MoveType.MOVE_AND_SLIDE:
			return is_on_floor()
		MoveType.VELOCITY_SLIDE:
			return false
		MoveType.PURE_MOVE_AND_COLLIDE:
			return false
		MoveType.CUSTOM_MOVE:
			return on_floor
		_:
			printerr('MoveType "{move_type}" is invalid')
			return false
	
func _ready():
	# floor_max_angle = deg_to_rad(70)
	pass

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed(&"next_move_type"):
		move_type = MoveType.values()[(move_type + 1) % MoveType.size()]
		print(MoveType.find_key(move_type))

	# when we are on the floor, we don't add gravity, so we don't continuously touch the floor
	if not on_floor_for_real():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed(&"jump") and on_floor_for_real():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis(&"left", &"right")
	velocity.x = direction * SPEED

	match move_type:
		MoveType.MOVE_AND_SLIDE:
			move_and_slide()
		MoveType.VELOCITY_SLIDE:
			velocity_slide(delta)
		MoveType.PURE_MOVE_AND_COLLIDE:
			move_and_collide(velocity * delta)
		MoveType.CUSTOM_MOVE:
			custom_move(delta)


func velocity_slide(delta: float) -> void:
	var slide_count = 0
	while (velocity.length_squared() > 0.001 and slide_count < max_slides):
		var collision = move_and_collide(velocity * delta)
		if collision == null:
			break

		# Slide along the collision normal
		var normal = collision.get_normal()
		# change direction of the velocity, so it goes up the slope
		velocity = velocity.slide(normal)
		slide_count += 1


func custom_move(delta: float) -> void:
	var was_on_floor = on_floor
	in_air = false
	on_ceiling = false
	on_floor = false
	on_wall = false

	var collision = move_and_collide(velocity * delta)

	# collision logic
	# TODO: finish this, because i hate slopes
	# TODO: use up_direction
	if collision:
		var normal = collision.get_normal()
		var is_floor = abs(normal.angle_to(up_direction)) - floor_max_angle < 0.01

		var is_slope = normal.round() != normal and is_floor
		# only do this if we are moving up the slope
		if is_slope and velocity.y <= 0:
			var slide = velocity.slide(normal)
			# make slide be as fast on x axis as velocity, because by default it will be slower
			if not is_zero_approx(slide.x):
				slide *= velocity.x / slide.x
			move_and_collide(slide * delta)

		# if we are not on the floor, then fall down
		elif not is_floor:
			# var down_movement = velocity * Vector2.DOWN
			var down_movement = velocity
			velocity = down_movement.slide(normal)
			move_and_collide(velocity * delta)
		# else:
		# 	velocity = slide
	# floor detection
	var floor_detection = move_and_collide(-up_direction, true)
	if floor_detection:
		var normal = floor_detection.get_normal()
		# basically angle <= floor_max_angle, but allow some imprecision
		# this is the same, but im now very good with .dot math so i will keep .angle_to
		# on_floor = normal.dot(up_direction) >= cos(floor_max_angle) - 0.01
		on_floor = abs(normal.angle_to(up_direction)) - floor_max_angle < 0.01
		# if not on_floor:
		# 	on_wall = true
	else:
		on_floor = false
	
	for i in [1, -1]:
		var move_direction = up_direction.rotated(PI / 2) * i
		var wall_detection = move_and_collide(move_direction, true)
		if wall_detection:
			# if floor angle is 45, then 90-45=45 so walls can be 45, but if floor is 70, then walls are only 20
			var wall_max_angle = PI / 2 - floor_max_angle
			var normal = wall_detection.get_normal()
			var wall_angle = abs(normal.angle_to(-move_direction))
			on_wall = wall_angle - wall_max_angle < 0.01
			# if player is on the floor and wall_angle is suspiciously close to the maximum allowed
			# then its probably a very steep slope and not a wall
			# because of margins of error, its possible that a steep slope is considered both a wall and a floor, so I fix it here
			if on_floor and abs(wall_angle - wall_max_angle) < 0.01:
				on_wall = false
	
	var ceiling_detection = move_and_collide(up_direction, true)
	if ceiling_detection:
		var normal = ceiling_detection.get_normal()
		on_ceiling = abs(normal.angle_to(-up_direction)) - floor_max_angle < 0.01
	
	# if player just landed on the ground, don't move down
	if not was_on_floor and on_floor:
		velocity.y = 0
	
	in_air = not on_floor and not on_wall

	
	# TODO: maybe use vector2.slide, so we slide downward?
	# don't do floor snapping if we are moving up, so we can jump
	if was_on_floor and in_air and velocity.y >= 0:
		## floor_snap_length but its a vector, pointing down
		var floor_snap_vec = floor_snap_length * -up_direction
		## determine how much down we expect the curve to be
		## if floor_max_angle is 45 degrees, and we move 4 pixels to the right, then curve should be maximum 4 pixels down
		var x_movement_down = (abs(velocity.x) * delta) * tan(floor_max_angle)
		# move one pixel down, so that the collision actually occurs instead of player being directly on top of the floor without touching it
		if move_and_collide(floor_snap_vec * x_movement_down - up_direction):
			# since we had downward velocity, next frame when we move the player it will hit the ground to make it no downward velocity
			velocity.y = 0
			on_floor = true

		# position += slide
		# move_and_collide(velocity * delta)
		# print(velocity)
		# var normal = collision.get_normal()
		# # on_floor = normal.angle_to(up_direction) <= floor_max_angle
		# var slope = normal.angle_to(up_direction) - floor_max_angle <= 0.01
# if you want, you could use ShapeCast2D like this:
	# # force the shape_cast to update, otherwise it will use the previous frame data
	# # this also means that since we always update it manually, you could just set `Enabled` to false
	# shape_cast.force_shapecast_update()
	# if shape_cast.is_colliding():
		# var normal = shape_cast.get_collision_normal(0)
		# # the rest it the same...
