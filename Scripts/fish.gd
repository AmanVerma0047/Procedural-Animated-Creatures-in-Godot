extends Node2D
#307299
@export var radius: float = 50.0
@onready var line_2d: Line2D = $Body
@onready var limb_right: Line2D = $limb_right
@onready var limb_left: Line2D = $limb_left
@export var limb_angle :float = 0.8
@onready var fin: Line2D = $Fin
var dragging_index: int = -1
@export var fin_pos = 8
var is_reached = false
var target_pos


func _ready():
	#creating body using a set of packed array of vec2 points
	for i in range(0,line_2d.points.size()):
		line_2d.points[i] = Vector2(i*2,200.0)

	#creating points for the limbs
	for i in range(1,limb_left.points.size()):
		limb_left.points[i] = Vector2(i*2,-200.0)
		
	for i in range(1,limb_left.points.size()):
		limb_left.points[i] = Vector2(i*2,400.0)

	#creating points for fins
	for i in range(1,fin.points.size()):
		fin.points[i] = Vector2(i*2,400.0)
	
	#attaching the limbs and fin to the body
	limb_left.points[0] = line_2d.points[1]
	limb_right.points[0] = line_2d.points[1]
	fin.points[0] = line_2d.points[fin_pos]
	
	##select a new target pos
	_destination()
	
func _process(delta):
	var pts = line_2d.points 
	var lb_lf_pts = limb_left.points
	var lb_rf_pts = limb_right.points
	var fin_pts = fin.points
	
	var move = Vector2(
		Input.get_action_strength("right") - Input.get_action_strength("left"),
		Input.get_action_strength("down") - Input.get_action_strength("up")
	)
	
	##picking up a random destination and moving the fisht towards it.
	if pts.size()>0:
		pts[0] = pts[0].move_toward(target_pos, 200 * delta) # smooth move
	
	if pts[0].distance_to(target_pos)<10:
		_destination()
	
	lb_lf_pts[0] = lb_lf_pts[0].move_toward(pts[1],200*delta)
	lb_rf_pts[0] = lb_rf_pts[0].move_toward(pts[1],200*delta)
	fin_pts[0] = fin_pts[0].move_toward(pts[fin_pos],200*delta)
	
	
	#moving the anchor head point
	if move != Vector2.ZERO and pts.size() > 0:
		pts[0] += move * 400 * delta
		#attaching the left and right lb to the second point in the array
		lb_lf_pts[0] = pts[1]
		lb_rf_pts[0] = pts[1]
		#attaching the fin at the last point of the array
		fin_pts[0] = pts[fin_pos]
		

	if dragging_index >= 0 and dragging_index < pts.size():
		pts[dragging_index] = get_global_mouse_position()

	#distance constraint to the body
	for i in range(1, pts.size()):
		pts[i] = pts[i - 1] + (pts[i] - pts[i - 1]).limit_length(radius)
	line_2d.points = pts
	
	# Constrain left limb with fixed angular offset
	for i in range(1, lb_lf_pts.size()):
		var body_dir = (pts[i] - pts[i - 1]).normalized()
		var offset_dir = body_dir.rotated(-limb_angle)  # fixed offset
		lb_lf_pts[i] = lb_lf_pts[i - 1] + offset_dir * radius
	limb_left.points = lb_lf_pts

	# Constrain right limb with fixed angular offset
	for i in range(1, lb_rf_pts.size()):
		var body_dir = (pts[i] - pts[i - 1]).normalized()
		var offset_dir = body_dir.rotated(limb_angle)  # fixed offset
		lb_rf_pts[i] = lb_rf_pts[i - 1] + offset_dir * radius
	limb_right.points = lb_rf_pts

	#constrain the fin to the right end of the array
	for i in range(1, fin_pts.size()):
		fin_pts[i] = fin_pts[i - 1] + (fin_pts[i] - fin_pts[i - 1]).limit_length(radius)
	fin.points = fin_pts

	


func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var pts = line_2d.points
			for i in range(pts.size()):
				if pts[i].distance_to(event.position) < 15:
					dragging_index = i
					break
		else:
			dragging_index = -1


func _destination():
	var viewport_size = get_viewport_rect().size
	target_pos =  Vector2(
		randf_range(50, viewport_size.x - 50),
		randf_range(50, viewport_size.y - 50))
