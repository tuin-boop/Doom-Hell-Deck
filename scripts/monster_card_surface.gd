extends RefCounted
const PAPER := Color("f2ede2")
const INK := Color("202824")
const TYPE_INK = preload("res://scripts/card_suits.gd").INKS

static func draw(g,rect: Rect2,damage_type: String,chosen: bool) -> void:
	var accent: Color=TYPE_INK.get(damage_type,INK)
	var style:=StyleBoxFlat.new()
	style.bg_color=PAPER
	style.border_color=Color("e3ae3d") if chosen else Color("303b35")
	style.set_border_width_all(3 if chosen else 2)
	style.set_corner_radius_all(7)
	style.shadow_color=Color(0,0,0,0.5)
	style.shadow_size=6
	style.shadow_offset=Vector2(3,5)
	g.draw_style_box(style,rect)
	var art:=Rect2(rect.position+Vector2(7,35),rect.size-Vector2(14,73))
	g.draw_rect(art,Color("eee9dd"))
	# The same suit appears as corner pips and a pale printed watermark.
	for row in 6:
		for col in 5:
			var point:=art.position+Vector2((col+0.5)/5.0,(row+0.5)/6.0)*art.size
			g.draw_rect(Rect2(point,Vector2.ONE),Color(accent,0.11))
	var center:=art.get_center()
	var radius:=minf(art.size.x*0.40,art.size.y*0.40)
	g.draw_circle(center,radius,Color(accent,0.065))
	g.draw_arc(center,radius,0,TAU,32,Color(accent,0.12),1)
	preload("res://scripts/card_suits.gd").draw(g,damage_type,center,radius*1.55,Color(accent,0.13))
	g.draw_line(rect.position+Vector2(8,29),rect.position+Vector2(rect.size.x-8,29),Color(accent,0.3),1)
	g.draw_line(Vector2(rect.position.x+8,rect.end.y-31),rect.end-Vector2(8,31),Color(accent,0.25),1)
