extends RefCounted
var voxels: Array = []
func _init() -> void:
	for color in [Color("e8bb57"),Color("5bcfae"),Color("aa80e8"),Color("ed786b"),Color("6db7df"),Color("d6d3ad")]:
		var points: Array=[]
		for z in range(-3,4):
			for x in range(-3,4):
				for y in range(-3,4):
					if abs(x)+abs(y)+abs(z)>4: continue
					var shade: Color=color*(0.65+0.35*(z+3)/6.0)
					points.append([x,y,z,shade.r*255,shade.g*255,shade.b*255])
		voxels.append(points)
func gain_shown(m) -> float:
	if m.announcement.is_empty(): return 0.0
	var a: Dictionary = m.announcement
	var value: float = (a.gain-a.get("support_bonus",0))*smoothstep(0,1,clampf((m.banner_age-0.97)/0.65,0,1))
	var events: Array = a.get("support_events",[])
	for i in events.size():
		var time: float = m.banner_age-1.7-i*m.JOKER_BEAT-m.JOKER_HIT
		if time<0: break
		var before: float = a.gain-a.get("support_bonus",0) if i==0 else events[i-1].get("total",value)
		value = lerpf(before,float(events[i].get("total",before)),smoothstep(0,1,clampf(time/0.38,0,1)))
	return value
func round_values(m) -> Array:
	var values: Array = [float(m.round_scores[0]),float(m.round_scores[1])]
	if not m.announcement.is_empty() and m.banner_age<m.reveal_duration():
		values[m.announcement.owner] -= m.announcement.gain-gain_shown(m)
	return values

func bar_share(values: Array, owner: int) -> float:
	# Both bars share the current round's combined score, so either player's
	# scoring changes both fills instead of pinning the leader near full.
	var total := maxf(0,float(values[0]))+maxf(0,float(values[1]))
	return maxf(0,float(values[owner]))/total if total>0 else 0.0

func draw(g,m) -> void:
	if m.announcement.is_empty(): return
	var a: Dictionary = m.announcement
	var t: float = m.banner_age-0.72
	if t<0 or m.banner_age>=m.reveal_duration(): return
	var strength := clampf(float(a.gain)/80,0.3,1.5)
	if a.gain>=100 and t<1.6:
		g.card_finish.effect(g,Rect2(515,220,570,380),10,(1-t/1.6)*0.7)
	var types: Array = []
	for id in a.get("ids",[]):
		var kind: String = m.card_data(id).type
		if not types.has(kind): types.append(kind)
	if t<1.5:
		var fade := 1-t/1.5
		if types.has("FIRE"):
			for scar in 8: g.draw_circle(Vector2(600+scar*34,460+sin(scar*2.3)*25),20,Color(0.12,0.025,0.01,fade*0.65))
		for i in int(18*strength):
			var angle := i*2.399
			var pos := Vector2(720,430)+Vector2(cos(angle)*1.7,sin(angle))*t*(130+i%5*35)
			if types.has("FIRE"):
				g.draw_circle(pos+Vector2(0,-t*80),3+i%4,Color(1,0.25+0.08*(i%5),0.02,fade))
			if types.has("ENERGY"):
				g.draw_polyline(PackedVector2Array([pos,pos+Vector2(12,-15),pos+Vector2(5,-23),pos+Vector2(24,-32)]),Color(0.3,0.8,1,fade),2)
			if not types.has("FIRE") and not types.has("ENERGY"): g.draw_rect(Rect2(pos,Vector2(4,4)),Color(1,0.7,0.2,fade))
		if types.has("ROCKET"): g.draw_arc(Vector2(720,430),40+t*230,0,TAU,64,Color(1,0.5,0.1,fade),5*fade)
		if a.kind=="team":
			for i in a.get("ids",[]).size():
				var pose: Dictionary = m.celebration_pose(i,a.ids.size())
				g.draw_arc(pose.center,95+sin(t*5)*8,0,TAU,40,Color(1,0.8,0.3,fade*0.5),2)
		if a.get("overtake",false):
			g.draw_arc(Vector2(720,430),60+t*160,0,TAU,48,Color(1,0.85,0.25,fade),4)
			m.centered_at(g,"LEAD TAKEN!",Vector2(720,705),24,Color(1,0.85,0.25,fade))
	if g.gibs_enabled and a.get("gibs",false) and t<1.9:
		for i in 6:
			var pos := Vector2(720,440)+Vector2((i-2.5)*90*t,-220*t+180*t*t)
			var angle := t*(i%3+2)
			var points: Array = voxels[i]
			for point in points:
				var px: float = point[0]*cos(angle)-point[1]*sin(angle)
				var py: float = point[2]+(point[0]*sin(angle)+point[1]*cos(angle))*0.35
				g.draw_rect(Rect2(pos+Vector2(px,py)*2,Vector2(2.5,2.5)),Color(point[3]/255.0,point[4]/255.0,point[5]/255.0,clampf((1.9-t)/0.4,0,1)))
func draw_tally(g,m) -> void:
	if m.round_award_owner<0: return
	var winner: int = m.round_award_owner
	var t: float = m.result_age
	var totals: Array = m.scores.duplicate()
	totals[winner] -= 30
	var added := roundi(30*smoothstep(0,1,clampf((t-0.65)/0.9,0,1)))
	totals[winner] += added
	m.centered_at(g,"ROUND POINTS   YOU %d  /  CPU %d" % m.round_scores,Vector2(975,450),18,g.INK)
	g.game_feel.stamp(g,"ROUND WIN +30",Vector2(975,275),t-1.6,Color("ffdf7b"),300)
	if t<1.6: m.centered_at(g,("YOU" if winner==0 else "CPU")+" +%d ROUND WIN" % added,Vector2(975,295),26+int(12*maxf(0,1-absf(t-1.55)/0.25)),Color("ffdb79"))
