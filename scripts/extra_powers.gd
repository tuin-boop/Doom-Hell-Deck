extends RefCounted
const UI = preload("res://scripts/hellatro_ui.gd")
const BOLT = preload("res://assets/presentation/arcane-charge.svg")
const RELOAD = preload("res://assets/presentation/renew-hand.svg")
static func charged(m,owner: int,slot: int) -> bool:
	return m.overcharge_ready[owner] and slot>=0 and slot<m.overcharge_cards[owner].size() and m.overcharge_cards[owner][slot]
static func sync(m,owner: int) -> void:
	while m.overcharge_cards[owner].size()<m.hands[owner].size(): m.overcharge_cards[owner].append(false)
	m.overcharge_cards[owner].resize(m.hands[owner].size())
static func remove(m,owner: int,slot: int) -> void:
	sync(m,owner)
	m.overcharge_cards[owner].remove_at(slot)
static func rect(m, which: int) -> Rect2:
	var anchor: Rect2 = preload("res://scripts/table_hammer.gd").power_rect(m)
	return Rect2(anchor.position+Vector2((which-2)*217,0),anchor.size)
static func ready(m,owner: int,which: int) -> bool:
	return m.side==owner and not m.round_over and not m.round_intro and not m.specials.active() and not m.progression.active and not m.support.pending and m.draw_flights.is_empty() and m.banner_age>=m.reveal_duration() and m.break_age>=2.4 and m.power_fx_age>=1.4 and m.round_scores[owner]>=8 and not (m.overcharge_used[owner] if which==0 else m.reload_used[owner]) and (which==0 or m.draw_pile(owner).size()>=2)
static func activate(m,owner: int,which: int) -> bool:
	if not ready(m,owner,which): return false
	m.round_scores[owner]-=8
	m.scores[owner]-=8
	if which==0:
		m.overcharge_used[owner]=true
		m.overcharge_ready[owner]=true
		m.overcharge_cards[owner]=[]
		for card in m.hands[owner]: m.overcharge_cards[owner].append(true)
		m.cue("FX_arcane_burst",0,-10)
	else:
		m.reload_used[owner]=true
		sync(m,owner)
		for i in 2:
			m.hands[owner].append(m.draw_pile(owner).pop_back())
			m.specials.dealt(m,owner,m.hands[owner][-1])
			m.overcharge_cards[owner].append(false)
			m.draw_flights.append({"owner":owner,"slot":m.hands[owner].size()-1,"id":m.hands[owner][-1],"age":-i*0.15})
			m.cue("BL_card1" if i==0 else "BL_card3",0.70+i*0.15,1.0)
		m.cue("BL_cardSlide1",0,-4)
	m.power_fx_age=0
	m.power_fx_owner=owner
	m.power_fx_kind=which
	m.support.player_drawer_open=false
	m.cancel_drag()
	m.selected.clear()
	m.hint_signature=""
	m.cpu_wait=1.6
	m.message=("YOU" if owner==0 else "CPU")+(": OVERCHARGED! Only these cards glow; new draws stay ordinary." if which==0 else ": RELOADED! Two cards drawn. Same turn, same table.")
	return true
static func draw(g,m) -> void:
	if m.support.player_drawer_open and m.support.drawer[0]>0.01:
		UI.text(g,rect(m,0).position+Vector2(4,-9),"YOUR / POWERS",17,Color("91eaff"))
		for which in 2:
			var r := rect(m,which)
			var used: bool = m.overcharge_used[0] if which==0 else m.reload_used[0]
			g.button(r,"",ready(m,0,which))
			if used: UI.panel(g,r,Color("10161d"),Color("39434d"))
			var ink := Color("7c8792") if used else Color.WHITE
			var icon: Texture2D=BOLT if which==0 else RELOAD
			if used: icon=g.card_finish.portrait(icon,true)
			g.draw_texture_rect(icon,Rect2(r.position+Vector2(8,10),Vector2(34,40)),false)
			UI.text(g,r.position+Vector2(45,32),"OVERCHARGE" if which==0 else "RELOAD",18,ink)
			UI.text(g,r.position+Vector2(12,59),"ARMED / USED" if which==0 and m.overcharge_ready[0] else "USED THIS ROUND" if used else "8 POINTS",17,Color("91eaff") if which==0 and m.overcharge_ready[0] else ink if used else Color("91eaff"))
			UI.text(g,r.position+Vector2(12,77),"+50% CHARGED CARDS" if which==0 else "+2 CARDS",15,ink)
			if which==0: UI.text(g,r.position+Vector2(12,97),"NEW COMBOS ONLY",16,Color("ec737b"))
			g.ui_help.offer(r,"OVERCHARGE" if which==0 else "RELOAD",("Charges only the cards currently in your hand. On your next new combo, each charged card adds 50% of its share of the base score, rounded down once. New draws and replacements are uncharged. No cap; extensions get no boost." if which==0 else "Draw two cards. Keep your turn and the current table. Needs two cards in the stock.")+" Costs 8 round points. Once per round for each player.")
	if m.power_fx_age<1.4:
		var fade: float = clampf((1.4-m.power_fx_age)*2,0,1)
		UI.text(g,Vector2(650,300-m.power_fx_age*22),("OVERCHARGED!" if m.power_fx_kind==0 else "RELOADED! +2 CARDS"),34,Color(0.7,0.95,1,fade))
		if m.power_fx_kind==0:
			var center := Vector2(835,730) if m.power_fx_owner==0 else Vector2(720,145)
			# A single violent strike, then the charge spreads out through the hand.
			if m.power_fx_age<0.38:
				var flash: float = clampf((0.38-m.power_fx_age)*7,0,1)
				strike(g,center,flash)
			if m.power_fx_age>=0.16 and m.power_fx_age<0.65:
				var spread: float = clampf((m.power_fx_age-0.16)/0.30,0,1)
				for i in m.hands[m.power_fx_owner].size():
					var end: Vector2 = m.hand_center(i,m.hands[0].size()) if m.power_fx_owner==0 else m.cpu_card(i)
					bolt(g,center,center.lerp(end,spread),m.age+i,fade*0.8)
		else:
			var center := Vector2(835,730) if m.power_fx_owner==0 else Vector2(720,145)
			for ring in 3:
				var radius: float = 45+m.power_fx_age*95+ring*18
				g.draw_arc(center,radius,m.power_fx_age*5+ring,m.power_fx_age*5+ring+4.5,48,Color(0.4,0.85,1,fade*(1-ring*0.22)),3,true)
static func bolt(g,from: Vector2,to: Vector2,time: float,alpha: float) -> void:
	var points := PackedVector2Array()
	var normal := (to-from).normalized().orthogonal()
	for i in 13:
		var p := from.lerp(to,i/12.0)
		if i>0 and i<12: p+=normal*sin(i*7.71+floorf(time*18)*2.31)*minf(12,from.distance_to(to)*0.08)
		points.append(p)
	g.draw_polyline(points,Color(0.1,0.45,1,alpha*0.35),9,true)
	g.draw_polyline(points,Color(0.5,0.85,1,alpha),3,true)
	g.draw_polyline(points,Color(1,1,1,alpha),1,true)
static func strike(g,center: Vector2,alpha: float) -> void:
	var points := PackedVector2Array([center+Vector2(-65,-690),center+Vector2(-100,-550),center+Vector2(-28,-572),center+Vector2(-82,-398),center+Vector2(-3,-427),center+Vector2(-45,-245),center+Vector2(24,-272),center+Vector2(-15,-96),center])
	g.draw_polyline(points,Color(0.1,0.35,1,alpha*0.16),27,true)
	g.draw_polyline(points,Color(0.15,0.55,1,alpha*0.5),13,true)
	g.draw_polyline(points,Color(0.55,0.9,1,alpha),6,true)
	g.draw_polyline(points,Color(1,1,1,alpha),2.5,true)
	for branch in [3,5]:
		var p: Vector2=points[branch]
		var fork := PackedVector2Array([p,p+Vector2(70,37),p+Vector2(52,61),p+Vector2(126,120)])
		g.draw_polyline(fork,Color(0.2,0.6,1,alpha*0.5),7,true)
		g.draw_polyline(fork,Color(0.85,0.97,1,alpha),2,true)
	g.draw_circle(center,30,Color(0.3,0.7,1,alpha*0.22))
	g.draw_circle(center,11,Color(0.85,0.98,1,alpha*0.8))
static func border(g,r: Rect2,time: float) -> void:
	for edge in 4:
		var corners := [r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)]
		g.draw_line(corners[edge],corners[(edge+1)%4],Color(0.25,0.65,1,0.28),5,true)
		# Short, broken arcs skitter along the perimeter instead of enclosing it in wires.
		var progress := fposmod(time*1.3+edge*0.23,0.72)
		bolt(g,corners[edge].lerp(corners[(edge+1)%4],progress),corners[edge].lerp(corners[(edge+1)%4],minf(1,progress+0.22)),time+edge,0.9)
