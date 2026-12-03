extends RefCounted
## A permanent printed seal; it inherits the card's tilt, flips and shader effects.
const ART=preload("res://assets/presentation/heavy-skull-stamp.png")
const MIN_RANK := 6
const ANGLE := -0.19

static func qualifies(rank: int) -> bool:
	return rank>=MIN_RANK

static func draw(g,card: Rect2,rank: int) -> void:
	if not qualifies(rank): return
	var width:=clampf(card.size.x*0.25,24,52)
	var center:=Vector2(card.end.x-width*0.63-6,card.position.y+35+width*0.5)
	var points:=PackedVector2Array()
	for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
		points.append(center+(corner*width*0.5).rotated(ANGLE))
	g.draw_polygon(points,PackedColorArray([Color(1,1,1,0.94)]),PackedVector2Array([Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]),ART)
