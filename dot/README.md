# Dot Product

dot product tells how much in the same direction 2 vectors are:
1 = same direction
0 = perpendicular (90 degrees away)
-1 = opposite (180 degrees away)

## Formulas

Formula for dot product:
`a · b = ax * bx + ay * by (+ az * bz)`

For normalized vectors (because `?.length() == 1`, so can be ignored):
`a · b = cos(θ)`
(`θ = a.angle_to(b)`)

For not normalized vectors:
`a · b = |a| * |b| * cos(θ)`
(`|a| = a.length()`)

## Here are some use cases:

### Find out if something is in front

```python
var dir_to_target = (target.global_position - global_position).normalized()
var forward = transform.x  # or -transform.y for 2D

if forward.dot(dir_to_target) > 0:
	print("Target is in front")
```

### Distance along a direction

How far forward is something, ignoring sideways distance?

```python
var forward_dist = (target_pos - pos).dot(forward)
```

### Find out if moving into a wall

Are we moving into or away from a wall?

```python
if velocity.dot(collision_normal) < 0:
	print("Moving into wall")
```

### Reflection

bounce something from a wall

```python
var reflected = velocity - 2 * velocity.dot(normal) * normal
```

### Field of View

Here is how to make enemy see in a direction

```python
var to_target = (target_pos - global_position).normalized()
var facing = Vector2.from_angle(rotation)
if facing.dot(to_target) > cos(fov / 2):
    print("player in fov")
```
