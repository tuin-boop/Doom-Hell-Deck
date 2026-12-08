extends RefCounted
var name_text := ""
var poker_board := false
const MONSTER_TAB=Rect2(465,65,245,35)
const POKER_TAB=Rect2(730,65,245,35)
func profile_for(g):return g.poker if poker_board else g.hell_meld.profile
func set_board(g,poker: bool) -> void:
	poker_board=poker
	g.frontend.hub="poker" if poker else "monster"
	if poker:g.poker.load_profile()
	else:g.hell_meld.profile.ensure_loaded()
	name_text=profile_for(g).score_name
var art := {}
var portraits: Array = []
var visual_rng := RandomNumberGenerator.new()
func randomize_portraits(g) -> void:
	var choices: Array = []
	for id in g.hell_meld.support.BASE_IDS:
		var art_id: int = {47:6,48:14,49:16}.get(id,id)
		var path: String = "res://assets/jokers/"+g.hell_meld.support.DATA[art_id][0]+(".tres" if art_id==57 else ".png")
		if ResourceLoader.exists(path) and not choices.has(path): choices.append(path)
	visual_rng.randomize()
	portraits.clear()
	while portraits.size()<8 and not choices.is_empty():
		var index := visual_rng.randi_range(0,choices.size()-1)
		portraits.append(choices[index])
		choices.remove_at(index)
const UI = preload("res://scripts/hellatro_ui.gd")
static func points(value: int) -> String:
	var digits := str(value)
	var result := ""
	for i in digits.length():
		if i>0 and (digits.length()-i)%3==0 and digits[i-1]!="-": result+=","
		result+=digits[i]
	return result
static func right_text(g,value: String,right: Vector2,size: int,color: Color,width := 240.0) -> void:
	while size>14 and g.font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width: size-=1
	UI.text(g,right-Vector2(g.font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x,0),value,size,color)
func draw(g) -> void:
	var profile = profile_for(g)
	g.draw_menu_backdrop()
	g.draw_rect(Rect2(0,0,1440,940),Color(0.035,0.015,0.075,0.68))
	for i in 60:
		var p := Vector2(fposmod(i*173.0+sin(g.clock*0.4+i)*25,1440),940-fposmod(g.clock*(14+i%5*3)+i*61,940))
		var tint := Color("f4cf73") if i%3==0 else Color("ad8ee7")
		g.draw_circle(p,1.2+i%2,Color(tint,0.15+maxf(0,sin(g.clock*2+i))*0.25))
	# A fresh set of eight Jokers floats beside the board on every visit.
	for i in portraits.size():
		var path: String=portraits[i]
		if not art.has(path): art[path]=load(path)
		var tex: Texture2D=art[path]
		if tex==null: continue
		var center:=Vector2(112 if i<4 else 1328,180+(i%4)*183+sin(g.clock*1.2+i)*10)
		var tint := Color(["a18bdf","67c9db","e1bd6e","de849d"][i%4])
		g.draw_set_transform(center,sin(g.clock*0.9+i)*0.06+(-0.055 if i<4 else 0.055))
		for glow in 4: g.draw_circle(Vector2(0,8),64+glow*8,Color(tint,0.025))
		UI.panel(g,Rect2(-82,-78,164,164),Color(0.04,0.06,0.10,0.7),Color(tint,0.5))
		var size: Vector2=tex.get_size()
		size*=minf(145/size.x,145/size.y)
		g.draw_texture_rect(tex,Rect2(-size/2,size),false)
		g.draw_set_transform(Vector2.ZERO)
	var panel:=Rect2(235,45,970,845)
	for glow in 4: UI.panel(g,panel.grow(glow*3),Color(0.04,0.045,0.085,0.13),Color(0.65,0.45,0.9,0.06))
	UI.panel(g,panel,Color("111b2b"),Color("8e73bc"))
	UI.action_button(g,MONSTER_TAB,"MONSTER COMBOS",Color("6e548f") if not poker_board else Color("344451"))
	UI.action_button(g,POKER_TAB,"POKER",Color("b78935") if poker_board else Color("344451"))
	g.ui_help.offer(MONSTER_TAB,"MONSTER COMBOS RECORDS","Show the local Monster Combos leaderboard. Poker records stay separate.")
	g.ui_help.offer(POKER_TAB,"POKER RECORDS","Show the local Poker leaderboard and any Poker run waiting for a name.")
	var title := "POKER LEGENDS" if poker_board else "HALL OF LEGENDS"
	var title_width: float=g.font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,49).x
	UI.text(g,Vector2(720-title_width/2,150),title,49,Color("ffe5a1"))
	for side in [-1,1]:
		var origin:=Vector2(720+side*(title_width/2+35),132)
		g.draw_colored_polygon(PackedVector2Array([origin+Vector2(-7,0),origin+Vector2(0,-10),origin+Vector2(7,0),origin+Vector2(0,10)]),Color("ddb76b"))
	var hero:=Rect2(275,179,890,108)
	if not profile.high_scores.is_empty():
		var champion: Dictionary=profile.high_scores[0]
		UI.panel(g,hero,Color("443627"),Color("e1b75d"))
		for spark in 14:
			var x: float=hero.position.x+12+fposmod(spark*71+g.clock*22,hero.size.x-24)
			g.draw_rect(Rect2(x,hero.position.y-2,3,3),Color(1,0.86,0.45,0.3+0.4*maxf(0,sin(g.clock*3+spark))))
		# Pixel crown above the first-place badge.
		var crown:=Vector2(313,201)
		g.draw_colored_polygon(PackedVector2Array([crown+Vector2(-15,-8),crown+Vector2(-8,-1),crown+Vector2(0,-13),crown+Vector2(8,-1),crown+Vector2(15,-8),crown+Vector2(12,8),crown+Vector2(-12,8)]),Color("ffe39a"))
		UI.text(g,Vector2(295,254),"01",37,Color("ffe39a"))
		UI.text(g,Vector2(366,210),"THE REIGNING LEGEND",16,Color("e4c98f"))
		UI.text(g,Vector2(365,251),str(champion.name),34,Color.from_hsv(0.115,0.38+sin(g.clock*2)*0.12,1))
		right_text(g,points(champion.score),Vector2(1135,235),42,Color("ffe39a"),260)
		right_text(g,"STAGE %d" % champion.stage,Vector2(1135,269),19,Color("e4c98f"))
	else:
		UI.panel(g,hero,Color("2c2741"),Color("a68bd3"))
		g.hell_meld.centered_at(g,"YOUR LEGEND STARTS HERE",Vector2(720,227),32,Color("ffe5a1"))
		g.hell_meld.centered_at(g,"Finish a run and claim the throne.",Vector2(720,262),21,Color("d0cae1"))
	UI.text(g,Vector2(290,320),"RANK",17,Color("9aaec3"))
	UI.text(g,Vector2(388,320),"PLAYER",17,Color("9aaec3"))
	right_text(g,"RUN SCORE",Vector2(1005,320),17,Color("9aaec3"))
	right_text(g,"STAGE",Vector2(1140,320),17,Color("9aaec3"))
	for i in range(1,10):
		var y: float=355+(i-1)*30
		var tint:=Color("cbdbe9") if i==1 else Color("d8ab83") if i==2 else Color("b6accb")
		var filled: bool=i<profile.high_scores.size()
		UI.panel(g,Rect2(275,y-22,890,28),Color("263247") if i<3 else Color("182438") if i%2==0 else Color("1d293d"),Color(tint,0.25 if i<3 else 0.06))
		UI.text(g,Vector2(295,y),"%02d" % (i+1),22,tint)
		if filled:
			var row: Dictionary=profile.high_scores[i]
			UI.text(g,Vector2(388,y),str(row.name),23,tint if i<3 else Color("f2eff8"))
			right_text(g,points(row.score),Vector2(1005,y),24,tint)
			right_text(g,str(row.stage),Vector2(1135,y),22,tint)
		else:
			UI.text(g,Vector2(388,y),"WAITING FOR A LEGEND",17,Color("64738b"))
	if not profile.pending_score.is_empty():
		var pending: Dictionary=profile.pending_score
		UI.panel(g,Rect2(275,630,890,135),Color("233c49"),Color("65cbda"))
		UI.text(g,Vector2(290,660),"YOUR RUN / %s POINTS / STAGE %d" % [points(pending.score),pending.stage],22,Color("9ae8ef"))
		UI.text(g,Vector2(290,687),"TYPE YOUR NAME AND CLAIM YOUR PLACE",17,Color("d3e4e9"))
		UI.panel(g,Rect2(290,700,560,55),Color("111e30"),Color("d2b575"))
		UI.text(g,Vector2(308,737),name_text+("_" if int(g.clock*2)%2==0 else ""),27,Color.WHITE)
		UI.action_button(g,Rect2(875,700,270,55),"SAVE SCORE",Color("b78935"),false,true,true)
	else:
		UI.panel(g,Rect2(275,645,890,105),Color("242a42"),Color("5d658c"))
		g.hell_meld.centered_at(g,"THERE'S ALWAYS A HIGHER SCORE",Vector2(720,690),28,Color("dfd1f8"))
		g.hell_meld.centered_at(g,"TOP 10 / LOCAL RECORDS / ENDLESS POSSIBILITIES",Vector2(720,725),18,Color("a9b4cc"))
	UI.action_button(g,Rect2(290,795,350,55),"BACK TO POKER" if poker_board else "BACK TO MONSTERS",Color("b77332"))
	if profile.pending_score.is_empty(): UI.action_button(g,Rect2(795,795,350,55),"NEW RUN",Color("9857ba"),false,true,true)
func handle(g,event: InputEvent) -> void:
	var profile = profile_for(g)
	if event is InputEventKey and event.pressed:
		if event.keycode==KEY_ESCAPE:
			g.frontend.scores_open = false
		elif not profile.pending_score.is_empty():
			if event.keycode==KEY_ENTER or event.keycode==KEY_KP_ENTER: profile.submit_score(name_text)
			elif event.keycode==KEY_BACKSPACE: name_text = name_text.left(maxi(0,name_text.length()-1))
			elif event.unicode>=32 and event.unicode!=127 and name_text.length()<16: name_text += String.chr(event.unicode)
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if MONSTER_TAB.has_point(event.position):set_board(g,false)
		elif POKER_TAB.has_point(event.position):set_board(g,true)
		elif Rect2(875,700,270,55).has_point(event.position): profile.submit_score(name_text)
		elif Rect2(290,795,350,55).has_point(event.position): g.frontend.scores_open = false
		elif profile.pending_score.is_empty() and Rect2(795,795,350,55).has_point(event.position):
			g.frontend.scores_open = false
			if poker_board:
				if g.poker.available():g.frontend.poker_restart_confirm=true
				else:g.poker.enter(g,true)
			elif g.hell_meld.run.available(): g.frontend.restart_confirm = true
			else: g.hell_meld.start(g)
