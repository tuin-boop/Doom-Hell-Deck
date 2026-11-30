extends RefCounted
const UI = preload("res://scripts/hellatro_ui.gd")
const INK := Color("f8eee0")
static func title(g, value: String, center: Vector2, width: float, height := 35.0) -> void:
	var size := int(height)
	while g.font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width: size -= 1
	var x: float = center.x-g.font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2
	UI.text(g,Vector2(x,center.y),value,size,Color("ffe3b0"))
static func shell(g, box: Rect2, tint: Color) -> void:
	# Chunky raised panels with a bright pill header, matching the table controls.
	preload("res://scripts/boss_presentation.gd").frame(g,box.grow(6),Color("20272e"),tint.darkened(0.2),18)
	preload("res://scripts/boss_presentation.gd").frame(g,box,Color("3b414a"),Color("667782"),15)
	preload("res://scripts/boss_presentation.gd").frame(g,Rect2(box.position+Vector2(13,13),Vector2(box.size.x-26,54)),tint.darkened(0.37),tint,11)
static func draw(g,m) -> void:
	for column in 2:
		var elapsed: float = m.round_intro_age-6.6-column*0.65
		var enter := smoothstep(0,0.45,maxf(0,elapsed))
		var x: float = 410+column*620
		var box := Rect2(x-270,255+(1-enter)*20,540,493)
		var tint := Color("f5ac35") if column==0 else Color("54b3d0")
		shell(g,box,tint)
		if column==1: g.card_finish.effect(g,box.grow(-12),9,0.25)
		m.centered_at(g,"ROUND BONUS" if column==0 else "DOOM RELIC",Vector2(x,box.position.y+49),28,INK)
		if elapsed<0: continue
		var index: int = m.modifier if column==0 else m.relic
		if index<0: continue
		var data: Dictionary = m.MODIFIERS[index] if column==0 else m.RELICS[index]
		var center := Vector2(x,box.position.y+169)
		g.draw_circle(center,75,Color(tint,0.12))
		g.draw_arc(center,82,g.clock*0.2,g.clock*0.2+TAU*0.87,48,Color(tint,0.45),3)
		if column==0:
			var monsters: Array = [["TROO","VILE"],["SKEL","SKEL"],["POSS","SPOS","CPOS"],["HEAD","BOSS"],["CYBR","SKEL"],["TROO","TROO"],["SARG","CPOS"],["TROO","SARG","HEAD","BOSS"]][index]
			for i in monsters.size():
				var pos := center+Vector2((i-(monsters.size()-1)/2.0)*73,sin(g.clock*2+i)*4)
				g.frontend.draw_monster(g,monsters[i],Rect2(pos-Vector2(40,67),Vector2(80,122)))
		else:
			if index==0:
				g.frontend.draw_monster(g,"PSTR",Rect2(center-Vector2(60,62),Vector2(120,124)))
			elif index==1:
				for ring in 3: g.draw_circle(center,60+ring*8,Color(tint,0.06))
				g.frontend.draw_monster(g,"SOUL",Rect2(center-Vector2(48,50),Vector2(96,100)))
			else:
				for i in 3:
					var pos := center+Vector2((i-1)*46,sin(g.clock*2+i)*5)
					UI.panel(g,Rect2(pos-Vector2(16,40),Vector2(32,80)),Color("87352c"),Color("d5ad72"))
					g.draw_rect(Rect2(pos-Vector2(13,38),Vector2(26,17)),Color("dec176"))
		var amount: String = ["+5 / FIRE","+8","+10","+10","+4 TO +20","+8","+8","+12"][index] if column==0 else ["+15","+12","+10"][index]
		var badge := Rect2(x-150,box.position.y+225,300,58)
		preload("res://scripts/boss_presentation.gd").frame(g,badge,Color("26303a"),tint.darkened(0.3),11)
		m.centered_at(g,amount,Vector2(x,box.position.y+266),43,tint)
		title(g,data.name,Vector2(x,box.position.y+316),470,32)
		var body: String = ["Every Fire card you play earns +5.","Add to the table: earn +8 extra.","Play a Named Team: earn +10 extra.","Change your previous combo family: +10.","Each extension grows the bonus, up to +20.","Start a new combo: earn +8 extra.","Play exactly 2 cards: earn +8 extra.","Play 4 or more cards together: +12 extra."][index] if column==0 else ["Your first extension this round earns +15.","Your first play of 3+ cards earns +12.","Draw first. Your next scoring play earns +10."][index]
		preload("res://scripts/boss_presentation.gd").frame(g,Rect2(box.position+Vector2(15,332),Vector2(510,65)),Color("272e36"),Color("4b5863"),10)
		UI.wrap_text(g,body,Vector2(box.position.x+29,box.position.y+358),482,23,INK)
		if column==1:
			for owner in 2: m.draw_relic_status(g,owner,Rect2(box.position.x+20+owner*254,box.position.y+402,246,32))
		m.centered_at(g,"EVERY MATCHING PLAY / THIS ROUND" if column==0 else "ONE USE EACH / YOU AND CPU",Vector2(x,box.position.y+462),18,tint)
	g.button(Rect2(1120,810,180,45),"START ROUND")
	m.centered_at(g,"Same bonuses for you and CPU. No cards or upgrades to choose.",Vector2(650,820),20,INK)
