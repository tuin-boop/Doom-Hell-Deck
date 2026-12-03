extends RefCounted
const LIGHT := Color("ffffff")
const DARK := Color("000000")

static func contrast(a: Color,b: Color) -> float:
	var first:=a.srgb_to_linear().get_luminance()
	var second:=b.srgb_to_linear().get_luminance()
	return (maxf(first,second)+0.05)/(minf(first,second)+0.05)

static func ink(background: Color) -> Color:
	return LIGHT if contrast(LIGHT,background)>contrast(DARK,background) else DARK

static func tint(color: Color,background: Color) -> Color:
	if contrast(color,background)>=4.5: return color
	var target:=ink(background)
	for step in range(1,11):
		var adjusted:=color.lerp(target,step/10.0)
		if contrast(adjusted,background)>=4.5: return adjusted
	return target

static func text(g,point: Vector2,value: String,size: int,color: Color,outlined := true,typeface: Font=null) -> void:
	value=preload("res://scripts/monster_families.gd").display_text(value)
	if typeface==null: typeface=g.font
	var outline:=Color("08110f") if color.get_luminance()>0.45 else Color("f3ead5")
	if outlined: g.draw_string_outline(typeface,point,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,2 if size>=12 else 1,outline)
	g.draw_string(typeface,point,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

static func shade(g,rect: Rect2,background: Color,top:=true) -> void:
	# A transparent fade keeps the pattern visible right through the lettering.
	var strength:=0.38 if ink(background)==LIGHT else 0.12
	for row in 10:
		var phase:=row/9.0 if top else 1-row/9.0
		g.draw_rect(Rect2(rect.position+Vector2(0,row*rect.size.y/10),Vector2(rect.size.x,rect.size.y/10+0.2)),Color(0.015,0.025,0.03,(1-phase)*strength))

static func wild_surface(g,rect: Rect2,time: float) -> void:
	var area:=rect.grow(-4)
	g.draw_rect(area,Color("342151"))
	g.card_finish.surface(g,area,2,0.56)
	g.card_finish.effect(g,area,10,0.32)
	for row in 8:
		for column in 5:
			var type: String=preload("res://scripts/card_suits.gd").ORDER[(row+column)%5]
			var point:=area.position+Vector2((column+0.5)/5.0,(row+0.5)/8.0)*area.size
			var color:=Color.from_hsv(fposmod((row+column)*0.11+time*0.035,1),0.45,1,0.16)
			preload("res://scripts/card_suits.gd").draw(g,type,point,minf(13,area.size.x/12),color)


