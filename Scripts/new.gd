extends Node2D
#subscribe to my channel
@onready var body: Line2D = $body
@export var radius :int = 50
@onready var limb_left: Line2D = $limb_left
@onready var limb_right: Line2D = $limb_right
@onready var fin: Line2D = $fin #tail of the fish
@export var fin_pos :int = 8
@export var limb_angle :float = 0.8
@export var limb_pos : int = 1

func _ready() -> void:
	for i in range(0,body.points.size()):
		body.points[i] = Vector2(i*2,200.0)
		
	#creating points for the limbs
	for i in range(1,limb_left.points.size()):
		limb_left.points[i] = Vector2(i*2,-200.0)
		
	for i in range(1,limb_left.points.size()):
		limb_left.points[i] = Vector2(i*2,400.0)
		
		#creating points for fins (tail)
	for i in range(1,fin.points.size()):
		fin.points[i] = Vector2(i*2,400.0)
		
	#attaching the limbs and fin to the body
	limb_left.points[0] = body.points[limb_pos]
	limb_right.points[0] = body.points[limb_pos]
	fin.points[0] = body.points[fin_pos]
		
func _process(delta: float) -> void:
	var body_pts = body.points
	var lb_lf_pts = limb_left.points 
	var lb_rf_pts = limb_right.points
	var fin_pts = fin.points
	
	var move = Vector2(
		Input.get_action_strength("right") - Input.get_action_strength("left"),
		Input.get_action_strength("down") - Input.get_action_strength("up")
	)
	if move != Vector2.ZERO:
		body_pts[0] += move * 200 * delta
	
	
	for i in range(1, body_pts.size()):
		body_pts[i] = body_pts[i - 1] + (body_pts[i] - body_pts[i - 1]).limit_length(radius)
		body.points = body_pts
		
		#moving the anchor head point
	if move != Vector2.ZERO and body_pts.size() > 0:
		body_pts[0] += move * 400 * delta
		#attaching the fin at the last point of the array
		
		
	lb_lf_pts[0] = lb_lf_pts[0].move_toward(body_pts[limb_pos],200*delta)
	lb_rf_pts[0] = lb_rf_pts[0].move_toward(body_pts[limb_pos],200*delta)
	fin_pts[0] = fin_pts[0].move_toward(body_pts[fin_pos],200*delta)
	
	
	#moving the anchor head point
	if move != Vector2.ZERO and body_pts.size() > 0:
		body_pts[0] += move * 400 * delta
		#attaching the left and right lb to the second point in the array
		lb_lf_pts[0] = body_pts[1]
		lb_rf_pts[0] = body_pts[1]
		#attaching the fin at the last point of the array
		fin_pts[0] = body_pts[fin_pos]
		
		# Constrain left limb with fixed angular offset
	for i in range(1, lb_lf_pts.size()):
		var body_dir = (body_pts[i] - body_pts[i - 1]).normalized()
		var offset_dir = body_dir.rotated(-limb_angle)  # fixed offset
		lb_lf_pts[i] = lb_lf_pts[i - 1] + offset_dir * radius
	limb_left.points = lb_lf_pts

	# Constrain right limb with fixed angular offset
	for i in range(1, lb_rf_pts.size()):
		var body_dir = (body_pts[i] - body_pts[i - 1]).normalized()
		var offset_dir = body_dir.rotated(limb_angle)  # fixed offset
		lb_rf_pts[i] = lb_rf_pts[i - 1] + offset_dir * radius
	limb_right.points = lb_rf_pts

	#constrain the fin to the right end of the array
	for i in range(1, fin_pts.size()):
		fin_pts[i] = fin_pts[i - 1] + (fin_pts[i] - fin_pts[i - 1]).limit_length(radius)
	fin.points = fin_pts
