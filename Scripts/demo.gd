extends Node2D

var anchor :Vector2 = Vector2(200.0 , 200.0)
var point :Vector2 = Vector2(400.0, 200.0)
var point2 :Vector2 = Vector2(600.0,200.0)
var radius : int = 50
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
@onready var body: Line2D = $body
var is_onfl :bool = false

func _ready() -> void:
	
	for i in range(0,body.points.size()):
		body.points[i] = Vector2(i*2,200.0)
		

func _process(delta: float) -> void:
	
	var body_pts = body.points
	
	var move = Vector2(
		Input.get_action_strength("right") - Input.get_action_strength("left"),
		Input.get_action_strength("down") - Input.get_action_strength("up")
	)
	if move != Vector2.ZERO:
		body_pts[0] += move * 200 * delta

	#point = anchor + (point-anchor).limit_length(radius)
	#point2 = point + (point2-point).limit_length(radius)
	
	for i in range(1, body_pts.size()):
		body_pts[i] = body_pts[i - 1] + (body_pts[i] - body_pts[i - 1]).limit_length(radius)
		body.points = body_pts
