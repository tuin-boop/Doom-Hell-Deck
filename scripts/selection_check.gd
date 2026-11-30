extends RefCounted
const UI = preload("res://scripts/hellatro_ui.gd")
static func inspect(m) -> Dictionary:
	if m.selected.is_empty(): return {"title":"SELECT SOME CARDS FIRST","body":"Click the cards you want to check, then right-click.","detail":"This checks only your selection. It doesn't search your hand or play any cards."}
	var indices: Array=m.selected.duplicate()
	var ids: Array=[]
	for index in indices:
		if index<0 or index>=m.hands[0].size(): return {}
		ids.append(m.hands[0][index])
	var combo: Dictionary=m.evaluate(0,indices,-1)
	if not combo.is_empty():
		var extension: bool=not m.melds.is_empty()
		var text: String=("EXTENDS THE TABLE" if extension else "NEW COMBO")+" / "+m.FAMILY_NAMES[combo.kind]
		var detail: String="%d base" % combo.base_gain
		for part in [[combo.round_bonus,"round"],[combo.relic_bonus,"relic"],[combo.power_bonus,"powers"],[combo.run_bonus,"run"],[combo.support_bonus,"Jokers"]]:
			if part[0]>0: detail+=" + %d %s" % [part[0],part[1]]
		if combo.get("overcharge_bonus",0)>0: detail+=" + %d Overcharge" % combo.overcharge_bonus
		if combo.get("special_bonus",0)!=0: detail+=" / special cards %+d" % combo.special_bonus
		if not combo.get("special_notes",[]).is_empty(): text+=". "+"; ".join(combo.special_notes)
		if combo.card_bonus>0: detail+=" + %d card effects" % combo.card_bonus
		if combo.get("chips",0)>0: detail+=" / +%d SHOP CHIPS" % combo.chips
		if combo.curse_loss>0: detail+=" - %d curse" % combo.curse_loss
		if combo.get("opponent_gain",0)>0: detail+=". Opponent also earns +%d from card effects." % combo.opponent_gain
		text+=". Boss objectives need a new combo." if extension and m.boss>=0 else ""
		if not extension and not combo.get("boss_families",[]).is_empty():
			var goals: Array[String]=[]
			for family in combo.boss_families: goals.append(m.Rules.GOAL_NAMES[family])
			text+=" / BOSS: "+", ".join(goals)
		return {"title":combo.name,"body":text,"detail":detail,"gain":combo.gain,"valid":true}
	var warning: Dictionary=preload("res://scripts/play_warning.gd").describe(m,0,indices)
	var standalone: Dictionary=m.card_pattern(0,ids,"")
	var detail: String=warning.body
	if not standalone.is_empty() and not m.melds.is_empty():
		detail="On an empty table, these cards make "+standalone.name+" (%d base points). " % standalone.points+detail
	return {"title":"DOESN'T FIT THIS TABLE" if not m.melds.is_empty() else "NO COMBO YET","body":detail,"detail":warning.hint,"valid":false}
static func draw(g,m) -> void:
	if m.selection_check.is_empty(): return
	g.ui_help.reset()
	g.draw_rect(Rect2(0,0,1440,940),Color(0,0,0,0.65))
	var r := Rect2(360,255,880,400)
	var ink := Color("91eaff") if m.selection_check.get("valid",false) else Color("ffc08a")
	UI.panel(g,r,Color("15232c"),ink)
	UI.text(g,r.position+Vector2(26,38),"CHECK YOUR SELECTION",22,ink)
	UI.wrap_text(g,m.selection_check.title,r.position+Vector2(26,82),824,30,Color.WHITE)
	var y := 140.0
	if m.selection_check.has("gain"):
		UI.text(g,r.position+Vector2(26,137),"EXPECTED: +%d POINTS" % m.selection_check.gain,30,ink)
		y=181
	UI.wrap_text(g,m.selection_check.body,r.position+Vector2(26,y),824,23,Color.WHITE)
	UI.wrap_text(g,m.selection_check.detail,r.position+Vector2(26,y+92),824,20,Color("b7ccd4"))
	UI.text(g,r.position+Vector2(26,352),"Chance Jokers use averages. Final round bonuses and boss penalties settle later.",17,Color("a8b6c3"))
	UI.text(g,r.position+Vector2(26,380),"CLICK OR ESC TO CLOSE / NO CARDS PLAYED",18,ink)
