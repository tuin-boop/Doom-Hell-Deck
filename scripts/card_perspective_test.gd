extends SceneTree
const Tilt=preload("res://scripts/card_tilt.gd")
func _initialize() -> void:
	var center:=Vector2(600,400)
	assert(Tilt.pose(center,0,false,0.1,0,0)==Tilt.pose(center,0,false,0.1,99,100),"Resting cards must not orbit or rock")
	for x in [-0.5,0.0,0.5]:
		for y in [-0.5,0.0,0.5]:
			var previous:=Vector2.ZERO
			for corner in [Vector2(-90,-130),Vector2(90,-130),Vector2(90,130),Vector2(-90,130)]:
				var point:=Tilt.project(corner,Vector2(180,260),Vector2(x,y))
				assert(is_finite(point.x) and is_finite(point.y))
				assert(point.length()<190)
				previous=point
	var top_left:=Tilt.project(Vector2(-90,-130),Vector2(180,260),Vector2(0.5,0.3))
	var top_right:=Tilt.project(Vector2(90,-130),Vector2(180,260),Vector2(0.5,0.3))
	var bottom_left:=Tilt.project(Vector2(-90,130),Vector2(180,260),Vector2(0.5,0.3))
	var bottom_right:=Tilt.project(Vector2(90,130),Vector2(180,260),Vector2(0.5,0.3))
	assert(not is_equal_approx(top_left.distance_to(top_right),bottom_left.distance_to(bottom_right)),"Hover must project different near/far widths, rather than an affine lean")
	print("PASS: stable resting cards, cursor-driven non-affine perspective, safe projection at every corner")
	quit()
