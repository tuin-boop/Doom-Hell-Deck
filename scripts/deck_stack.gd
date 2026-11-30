extends RefCounted
# One shared pose keeps the card edges aligned into a solid stack.
static func draw(g,m,owner := 0) -> void:
	if m.draw_pile(owner).is_empty(): return
	var center: Vector2=m.DRAW_PILE if owner==0 else m.CPU_DRAW_PILE
	var size:=Vector2(100,144) if owner==0 else Vector2(64,92)
	var scale: float=size.x/100.0
	var hovered: bool=owner==0 and Rect2(center-Vector2(55,80),Vector2(115,170)).has_point(g.get_global_mouse_position())
	var depth: float=clampf(m.draw_pile(owner).size()*0.27,1.5,18)*scale
	var layers: int=maxi(2,ceili(depth))
	var local: Vector2=(g.get_global_mouse_position()-center)/size
	var pose:=preload("res://scripts/card_tilt.gd").pose(center+Vector2(0,-3 if hovered else 0),local.x,hovered,-0.025,g.clock,0,local.y)
	pose=pose*Transform2D(Vector2(0.99,-0.018),Vector2(0.035,0.985),Vector2.ZERO)
	# Soft contact shadow, offset in the same direction as the paper depth.
	for ring in range(7,0,-1):
		g.draw_set_transform(center+Vector2(-5*scale,size.y*0.53+depth*0.6),-0.025,Vector2(1,0.28))
		g.draw_circle(Vector2.ZERO,(50+ring*3)*scale,Color(0,0,0,0.035))
	g.draw_set_transform_matrix(pose)
	var paper:=StyleBoxFlat.new()
	paper.set_corner_radius_all(5)
	paper.set_border_width_all(1)
	for layer in range(layers,0,-1):
		var amount: float=layer/float(layers)
		var offset:=Vector2(-depth*amount,depth*0.78*amount)
		var r:=Rect2(-size/2+offset,size)
		paper.bg_color=Color("8c9696").lerp(Color("deded0"),1-amount*0.65)
		paper.border_color=Color("536568") if layer%2==0 else Color("b0b7aa")
		g.draw_style_box(paper,r)
		# Fine visible seams on the left and bottom edges.
		g.draw_line(r.position+Vector2(3,10),r.position+Vector2(3,size.y-7),Color(0.16,0.23,0.24,0.3),1)
	var face:=Rect2(-size/2,size)
	paper.bg_color=Color("e8e4d6")
	paper.border_color=Color("fff3d6")
	paper.set_border_width_all(2)
	g.draw_style_box(paper,face)
	m.profile.draw_back(g,face.grow(-3),m.cpu_card_back if owner==1 else "")
	# Light catches the top rim; the lower rim stays shaded.
	g.draw_line(face.position+Vector2(5,1),face.position+Vector2(size.x-5,1),Color(1,0.98,0.86,0.9),2)
	g.draw_line(Vector2(face.position.x+5,face.end.y-1),face.end-Vector2(5,1),Color(0.35,0.41,0.4,0.65),1)
	if hovered: g.draw_style_box(highlight(),face.grow(2))
	g.draw_set_transform(Vector2.ZERO)
	if owner==1:
		g.ui_help.offer(Rect2(center-size/2-Vector2(12,0),size+Vector2(12,12)),m.cpu_mugshot.display_name(m)+" / DRAW STACK","Your opponent draws from their own deck. Stage-shop purchases belong to their buyer.")
	else:
		var final_play = preload("res://scripts/final_play.gd")
		g.ui_help.offer(Rect2(center-Vector2(55,80),Vector2(115,170)),final_play.label(m,0),"%d cards left. %d discarded. " % [m.draw_pile(owner).size(),m.discarded.size()]+final_play.help(m,0)+" Right-click to view the card back artwork.")
static func highlight() -> StyleBoxFlat:
	var style:=StyleBoxFlat.new()
	style.bg_color=Color.TRANSPARENT
	style.border_color=Color("ffdb87")
	style.set_border_width_all(2)
	style.set_corner_radius_all(5)
	return style
