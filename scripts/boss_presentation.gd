extends RefCounted
const UI = preload("res://scripts/hellatro_ui.gd")
const Rules = preload("res://scripts/hellatro_rules.gd")
static func goal_rect(index: int) -> Rect2:
	return Rect2(1147,176+index*27,226,23)
static func open_goal_guide(g,m,pos: Vector2) -> bool:
	if m.boss<0 or m.round_over or m.guide or m.power_panel or m.support.pending or m.support.library: return false
	if not m.round_intro and m.tools_reveal>0.05: return false
	var goals: Array = Rules.BOSSES[m.boss].goals
	for i in goals.size():
		var rect: Rect2 = Rect2(540,298+i*110,690,94) if m.round_intro and m.round_intro_age<0 else goal_rect(i)
		if m.round_intro and m.round_intro_age>=0: continue
		if rect.has_point(pos): return m.open_family_guide(g,goals[i])
	return false
static func frame(g, rect: Rect2, fill: Color, edge: Color, radius := 14) -> void:
	var base := StyleBoxFlat.new()
	base.bg_color = fill.darkened(0.45)
	base.set_corner_radius_all(radius)
	base.shadow_color = Color(0,0,0,0.6)
	base.shadow_size = 6
	base.shadow_offset = Vector2(0,5)
	g.draw_style_box(base,Rect2(rect.position+Vector2(0,5),rect.size))
	var face := StyleBoxFlat.new()
	face.bg_color = fill
	face.border_color = edge
	face.set_border_width_all(3)
	face.set_corner_radius_all(radius)
	g.draw_style_box(face,rect)
	g.draw_line(rect.position+Vector2(radius,5),Vector2(rect.end.x-radius,rect.position.y+5),Color(1,1,1,0.13),2)
static func hud(g,m) -> void:
	if m.boss<0 or m.tools_reveal>0.05: return
	var safe: bool = m.Challenge.complete(m,0)
	var accent := Color("7de8b4") if safe else Color("e7ad51")
	var bounds := Rect2(1135,95,250,237)
	frame(g,bounds,Color("2c323c"),accent)
	frame(g,Rect2(1144,104,232,60),Color("36755c") if safe else Color("793a4a"),accent,10)
	g.frontend.draw_monster(g,["BOSS","CYBR","FATT"][m.boss],Rect2(1149,109+sin(g.clock*2)*2,43,45))
	UI.text(g,Vector2(1200,127),"BOSS BROKEN" if safe else "BOSS ARMOR",19,Color("fff3de"))
	UI.text(g,Vector2(1200,152),m.Challenge.summary(m,0)+" CLEARED",17,Color("ffe1a5"))
	var goals: Array = Rules.BOSSES[m.boss].goals
	for i in goals.size():
		var family: String = goals[i]
		var checked: bool = m.boss_progress[0].get(family,false)
		var rect := goal_rect(i)
		var hover: bool = rect.has_point(g.get_global_mouse_position())
		var color := Color("65c99f") if checked else Color("b95e6b")
		var fill := Color("254f43") if checked else Color("3a3039")
		frame(g,rect,fill.lightened(0.17) if hover else fill,color.lightened(0.25) if hover else color.darkened(0.35),5)
		g.draw_circle(rect.position+Vector2(12,11),6,color)
		UI.text(g,rect.position+Vector2(24,16),Rules.GOAL_NAMES[family],17,Color("f4efe3"))
		if hover: UI.text(g,rect.position+Vector2(202,16),"?",18,Color("fff4cb"))
		elif checked: UI.text(g,rect.position+Vector2(193,16),"OK",15,Color("94ffce"))
	var percent: int = m.Challenge.penalty_percent(m,0)
	frame(g,Rect2(1147,263,226,29),Color("34725b") if safe else Color("98523d"),accent.darkened(0.3),7)
	UI.text(g,Vector2(1158,284),"SCORE PROTECTED" if safe else "AT RISK: -%d%%" % percent,19,Color("fff3df"))
	UI.text(g,Vector2(1148,317),"CPU "+m.Challenge.summary(m,1)+" / -%d%%" % m.Challenge.penalty_percent(m,1),16,Color("cdb8ea"))
	for owner in 2:
		var latest: Array=m.boss_fx.filter(func(event):return event.owner==owner)
		if not latest.is_empty():
			var event: Dictionary=latest[-1]
			g.game_feel.stamp(g,("BOSS CLEARED" if event.finished else "GOAL COMPLETE") if owner==0 else "CPU GOAL COMPLETE",Vector2(1247,180) if owner==0 else Vector2(835,220),event.age-0.16,Color("b0f2c5") if owner==0 else Color("d5b2ef"),238)
	for event in m.boss_fx:
		if event.owner!=0: continue
		var fade: float = clampf(1-event.age/2.2,0,1)
		var glow := StyleBoxFlat.new()
		glow.bg_color = Color.TRANSPARENT
		glow.border_color = Color(accent,fade*0.6)
		glow.set_border_width_all(3)
		glow.set_corner_radius_all(17)
		g.draw_style_box(glow,bounds.grow(4+event.age*8))
		if event.finished:
			for star in 16:
				var point: Vector2 = bounds.get_center()+Vector2.from_angle(star*TAU/16+event.age)*Vector2(140,120)*(0.7+event.age*0.2)
				g.draw_rect(Rect2(point,Vector2(3,3)),Color("ffe795")*Color(1,1,1,fade))
	g.ui_help.offer(bounds,Rules.BOSSES[m.boss].name,Rules.BOSSES[m.boss].rule+" Starting a required combo breaks one armor segment. Your remaining penalty is shown below. Each player has separate progress. Start on a clear table; extensions earn points but do not complete objectives.")
	for i in goals.size():
		g.ui_help.offer(goal_rect(i),"CLICK TO VIEW / "+Rules.GOAL_NAMES[goals[i]],"Open the Field Guide at this combo's explanation and examples. You can return to the same turn afterward.")
static func outro(g,m) -> void:
	var age: float = m.boss_outro_age
	var safe: bool = m.Challenge.complete(m,0)
	var accent := Color("ffd078") if safe else Color("fa9a91")
	g.draw_menu_backdrop()
	frame(g,Rect2(120,95,1200,730),Color(0.12,0.15,0.19,0.9),accent)
	for ray in 26:
		var angle: float = ray*TAU/26+g.clock*0.09
		var origin := Vector2(720,330)
		g.draw_line(origin+Vector2.from_angle(angle)*95,origin+Vector2.from_angle(angle)*(160+sin(age*3+ray)*30),Color(accent,0.15),3)
	var bump: float = sin(minf(age/0.5,1)*PI)*0.07
	var key: String = ["BOSS","CYBR","FATT"][m.boss]
	if safe and age>0.6 and not g.art.textures.get(key,[]).is_empty():
		var texture: Texture2D = g.art.textures[key][0]
		var tex_size: Vector2 = texture.get_size()
		var dimensions: Vector2 = tex_size
		dimensions *= minf(170/dimensions.x,170/dimensions.y)
		var burst := clampf((age-0.6)/1.4,0,1)
		for y in 7:
			for x in 7:
				var direction := Vector2((x-3)/3.0,(y-3)/3.0)
				var pos: Vector2 = Vector2(720,315)-dimensions/2+Vector2(x,y)*dimensions/7+direction*burst*160+Vector2(0,burst*burst*80)
				var source := Rect2(Vector2(x,y)*tex_size/7.0,tex_size/7.0)
				g.draw_texture_rect_region(texture,Rect2(pos,dimensions/7.0),source,Color(1,1,1,1-burst))
		if burst>0.6:
			g.draw_arc(Vector2(720,315),60,0,TAU,64,Color("84e5b5"),4)
			g.draw_polyline(PackedVector2Array([Vector2(690,314),Vector2(712,335),Vector2(754,292)]),Color("a6ffcf"),7)
	else:
		g.frontend.draw_monster(g,key,Rect2(Vector2(635,230)-Vector2.ONE*85*bump,Vector2(170,170)*(1+bump)))
	for spark in 36:
		var progress: float = fposmod(age*0.25+spark*0.073,1)
		var point := Vector2(720,330)+Vector2.from_angle(spark*2.39996)*Vector2(580,160)*progress
		g.draw_rect(Rect2(point,Vector2(3+spark%3,4)),Color(accent,1-progress))
	m.centered_at(g,"BOSS DEFEATED" if safe else "THE BOSS STRIKES",Vector2(720,185),49,accent)
	m.centered_at(g,"ALL OBJECTIVES COMPLETE / YOUR SCORE IS PROTECTED" if safe else "EVERY COMPLETED OBJECTIVE REDUCED THE PENALTY",Vector2(720,443),24,Color("f6eee3"))
	for owner in 2:
		var box := Rect2(220+owner*520,485,480,157)
		var color := Color("58a4c2") if owner==0 else Color("a37ac7")
		frame(g,box,Color("2b3b48"),color)
		UI.text(g,box.position+Vector2(24,35),("YOU" if owner==0 else "CPU")+" / "+m.Challenge.summary(m,owner)+" OBJECTIVES",24,Color("f9f0df"))
		var before: int = m.round_scores[owner]+m.boss_losses[owner]
		var value := roundi(lerpf(before,m.round_scores[owner],smoothstep(0,1,clampf((age-0.9)/1.1,0,1))))
		UI.text(g,box.position+Vector2(24,93),str(value)+" POINTS",40,Color("ffe1a0"))
		UI.text(g,box.position+Vector2(24,130),"NO POINTS LOST" if m.boss_losses[owner]==0 else "-%d%% / %d POINTS LOST" % [m.Challenge.penalty_percent(m,owner),m.boss_losses[owner]],20,Color("9ce4c7") if m.boss_losses[owner]==0 else Color("ffb4ac"))
	m.centered_at(g,"YOU WON THE ROUND" if m.round_award_owner==0 else ("CPU WON THE ROUND" if m.round_award_owner==1 else "ROUND DRAW"),Vector2(720,704),30,Color("f7ead2"))
	g.button(Rect2(1030,748,240,49),"CONTINUE / ENTER")
