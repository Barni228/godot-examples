extends CharacterBody2D

@export var player_mass: float = 40.0

func _physics_process(_delta) -> void:
	var input_dir := Input.get_vector(&"left", &"right", &"up", &"down")
	velocity = input_dir * 300

	# move_and_slide(); return
	# max_slides is 4, and move_and_slide is using it
	var slide_count = 0
	while (velocity.length_squared() > 0.001 and slide_count < max_slides):
		var collision = move_and_collide(velocity * _delta)
		if collision == null:
			break

		# Slide along the collision normal
		var normal = collision.get_normal()
		# change direction of the velocity, so it goes up the slope
		velocity = velocity.slide(normal)
		slide_count += 1
	
	
# max_slides is 4, move_and_slide uses it
# var slide_count = 0
# while (velocity.length_squared() > 0.001 and slide_count < max_slides):
# 	var collision = move_and_collide(velocity * _delta)
# 	if collision == null:
# 		break

# 	# Slide along the collision normal
# 	var normal = collision.get_normal()
# 	# Check slope steepness against up direction
# 	var up := Vector2.UP
# 	var slope_angle := acos(normal.dot(up)) # radians

# 	if slope_angle > floor_max_angle:
# 		# Too steep: stop sliding up the surface
# 		velocity = Vector2.ZERO
# 		# print("too steep")
# 		break
# 	velocity = velocity.slide(normal)
# 	slide_count += 1