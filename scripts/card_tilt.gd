extends RefCounted

# Cursor-driven skew. Resting cards no longer rock or orbit on a timer.
static func pose(center: Vector2, pointer_x: float, hovered: bool, resting_angle := 0.0, time := 0.0, seed := 0.0, pointer_y := 0.0) -> Transform2D:
	if not hovered: return Transform2D(resting_angle,center)
	var x:=clampf(pointer_x,-0.5,0.5)
	var y:=clampf(pointer_y,-0.5,0.5)
	return Transform2D(resting_angle-x*0.045,center)*Transform2D(Vector2(1-absf(x)*0.055,y*x*0.08),Vector2(x*y*0.055,1-absf(y)*0.04),Vector2.ZERO)

static func project(point: Vector2,size: Vector2,pointer: Vector2,resting_angle:=0.0) -> Vector2:
	var hover:=pointer.clamp(Vector2(-0.5,-0.5),Vector2(0.5,0.5))
	var depth:=1.0+(point.x/maxf(1,size.x)*hover.x+point.y/maxf(1,size.y)*hover.y)*0.28
	var warped:=Vector2(point.x*cos(hover.x*0.48),point.y*cos(hover.y*0.40))/depth
	warped.y+=sin(point.x/maxf(1,size.x)*PI)*hover.y*4.0
	return warped.rotated(resting_angle-hover.x*0.045)
