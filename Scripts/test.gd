extends Node2D

@export var radius: float = 50.0
@export var Points: PackedVector2Array = [Vector2(200, 200), Vector2(300, 200)]
@export var Size: PackedInt32Array
@export var Line_Size : int = 5
var dragging_index: int = -1

func _process(delta):
	# Example: move the first point with arrow keys (anchor)
	var move = Vector2(
		Input.get_action_strength("right") - Input.get_action_strength("left"),
		Input.get_action_strength("down") - Input.get_action_strength("up")
	)
	if move != Vector2.ZERO and Points.size() > 0:
		Points[0] += move * 200 * delta

	# If dragging, update that point
	if dragging_index >= 0:
		Points[dragging_index] = get_global_mouse_position()

	# Apply radius constraint:
	# make every point after index 0 constrained relative to the previous one
	for i in range(1, Points.size()):
		Points[i] = Points[i - 1] + (Points[i] - Points[i - 1]).limit_length(radius)

	queue_redraw()

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			# Check if clicking near any point
			for i in range(Points.size()):
				if Points[i].distance_to(event.position) < 15:
					dragging_index = i
					break
		else:
			dragging_index = -1

func _draw():
	for i in range(Points.size()):
		draw_circle(Points[i], Size[i], Color.WHITE)
		if i > 0:
			draw_line(Points[i - 1], Points[i], Color.WHITE, Line_Size)
