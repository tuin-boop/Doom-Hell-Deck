extends RefCounted
const Rules = preload("res://scripts/hellatro_rules.gd")
const UI = preload("res://scripts/hellatro_ui.gd")
static func complete(m, owner: int) -> bool:
	return m.boss<0 or Rules.BOSSES[m.boss].goals.all(func(family): return m.boss_progress[owner].get(family,false))
static func needed(m, owner: int, family: String) -> bool:
	return m.boss>=0 and family in Rules.BOSSES[m.boss].goals and not m.boss_progress[owner].get(family,false)
static func matching(m,owner: int,ids: Array,combo: Dictionary) -> Array:
	var result: Array=[]
	if m.boss<0: return result
	for family in Rules.BOSSES[m.boss].goals:
		# Keep the actual played Romero identity; don't reinterpret a wild separately per goal.
		if not m.card_pattern(owner,ids,family,combo.get("resolved_ids",m.base_ids(ids))).is_empty(): result.append(family)
	return result
static func record(m, owner: int, family: String, extension := false) -> void:
	if extension or not needed(m,owner,family): return
	m.boss_progress[owner][family] = true
	var finished := complete(m,owner)
	m.boss_fx.append({"owner":owner,"family":family,"finished":finished,"age":0.0})
	m.cue("BL_timpani" if finished else "BL_multhit2",0.4,-19)
	if finished: m.cue("FX_heavy_impact",0.55,-23)
static func penalty_percent(m, owner: int) -> int:
	if m.boss<0: return 0
	var goals: Array = Rules.BOSSES[m.boss].goals
	var missing := 0
	for family in goals:
		if not m.boss_progress[owner].get(family,false): missing += 1
	return int(30*missing/goals.size())
static func settle(m) -> void:
	if m.boss<0 or m.boss_settled: return
	m.boss_settled = true
	for owner in 2:
		if complete(m,owner): continue
		var loss := floori(maxi(0,m.round_scores[owner])*penalty_percent(m,owner)/100.0)
		m.boss_losses[owner] = loss
		m.round_scores[owner] -= loss
		m.scores[owner] -= loss
static func summary(m, owner: int) -> String:
	if m.boss<0: return ""
	var done := 0
	for family in Rules.BOSSES[m.boss].goals:
		if m.boss_progress[owner].get(family,false): done += 1
	return "%d / %d" % [done,Rules.BOSSES[m.boss].goals.size()]
static func hud(g,m) -> void:
	preload("res://scripts/boss_presentation.gd").hud(g,m)
static func intro(g,m) -> void:
	g.draw_menu_backdrop()
	g.menu_frame(Rect2(100,75,1240,800))
	UI.text(g,Vector2(160,135),"BOSS ROUND %d / COMBO CHALLENGE" % m.round_number,29,Color("ffcf77"))
	UI.text(g,Vector2(160,205),Rules.BOSSES[m.boss].name,40,Color("ffd9a3"))
	UI.text(g,Vector2(160,247),"Start the required combos on a clear table. You and CPU each have your own checklist.",23,Color("f0ece5"))
	preload("res://scripts/presentation_fx.gd").vortex(g,Vector2(330,452),190,g.clock,Color("db8be8"),1.0)
	g.card_finish.effect(g,Rect2(125,260,420,400),10,0.85)
	g.card_finish.effect(g,Rect2(95,240,460,430),11,0.45)
	var entrance: float=m.round_intro_age+6.0
	if entrance>=0 and entrance<0.4: g.card_finish.effect(g,Rect2(100,220,470,470),12,(1-entrance/0.4)*0.7)
	g.frontend.draw_monster(g,["BOSS","CYBR","FATT"][m.boss],Rect2(215,325,240,260))
	for i in Rules.BOSSES[m.boss].goals.size():
		var family: String = Rules.BOSSES[m.boss].goals[i]
		var rect := Rect2(540,298+i*110,690,94)
		UI.panel(g,rect,Color("26363f"),Color("ac8ed0"))
		UI.text(g,rect.position+Vector2(22,38),"%d. SCORE %s %s" % [i+1,"AN" if family=="pairs" else "A",Rules.GOAL_NAMES[family]],28,Color("ffe0a0"))
		var examples := {"set":"Example: two Goblins together.","run":"Example: ranks 1, 2 and 3.","type":"Example: three Energy cards / a Flush.","team":"Example: ROOT AND SAND or ROYAL ESCORT.","pairs":"Example: two Goblins + two Medusas / two pairs."}
		UI.text(g,rect.position+Vector2(22,72),examples[family],21,Color("eceee8"))
	UI.panel(g,Rect2(160,666,1070,93),Color("492936"),Color("ee8894"))
	UI.text(g,Vector2(184,703),"EACH MISSING OBJECTIVE = -%d%% ROUND SCORE / MAX -30%%" % int(30/Rules.BOSSES[m.boss].goals.size()),27,Color("ffacb3"))
	UI.text(g,Vector2(184,737),"Start new combos to complete objectives. Extensions earn points, but don't complete objectives.",21,Color("f3ebe8"))
	g.button(Rect2(1120,810,180,45),"NEXT")
