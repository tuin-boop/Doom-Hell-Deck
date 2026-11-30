extends RefCounted
const UI = preload("res://scripts/hellatro_ui.gd")
const RECT := Rect2(34,733,240,56)
static func remember(m,combo: Dictionary,owner: int,added: Array,previous_points: int) -> void:
	m.last_play = {"name":combo.name,"kind":combo.kind,"ids":combo.ids.duplicate(),"resolved_ids":combo.get("resolved_ids",m.base_ids(combo.ids)).duplicate(),"added":added.duplicate(),"owner":owner,"gain":combo.gain,"points":combo.points,"base_gain":combo.base_gain,"previous_points":previous_points,"extension":combo.ids.size()>added.size()}
	m.last_play.special_bonus=combo.get("special_bonus",0)
	m.last_play.special_notes=combo.get("special_notes",[]).duplicate()
	m.last_play.overcharge_bonus=combo.get("overcharge_bonus",0)
static func page(m) -> Dictionary:
	var play: Dictionary = m.last_play
	var actor: String = "You" if play.owner==0 else "CPU"
	var action: String = "extended the table" if play.extension else "started a new combo"
	var detail: String = "TABLE BASE %d > %d / BASE EARNED +%d" % [play.previous_points,play.points,play.base_gain] if play.extension else "TABLE BASE %d / BASE EARNED +%d" % [play.points,play.base_gain]
	detail += " / FINAL SCORE +%d" % play.gain
	if play.get("special_bonus",0)!=0: detail+=" / SPECIAL CARDS %+d" % play.special_bonus
	if play.get("overcharge_bonus",0)>0: detail += " / OVERCHARGE +%d" % play.overcharge_bonus
	var names: Array[String] = []
	for id in play.added: names.append(m.card_data(id).name)
	var tip: String = "Cards added: "+", ".join(names)+"."
	if play.ids.has(m.JOKER):
		var index: int = play.ids.find(m.JOKER)
		tip += " Romero played as "+m.card_data(play.resolved_ids[index]).name+"."
	return {"title":"LAST PLAY / "+play.name,"family":play.kind,"classification":"COMBO TYPE: "+play.name+" / GROUP: "+m.FAMILY_NAMES[play.kind],"ids":play.ids.duplicate(),"rule":actor+" "+action+" with "+play.name+", earning %d points. These are the actual cards from that play." % play.gain,"path":detail,"tip":tip}
static func open(g,m) -> bool:
	if m.last_play.is_empty(): return false
	m.cancel_drag()
	m.support.set_player_drawer(g,false)
	var pages: Array = m.guide_pages()
	preload("res://scripts/guide_catalog.gd").open_topic(m,pages,"LAST PLAY / "+m.last_play.name)
	m.guide = true
	g.ui_help.reset()
	g.audio.play("BL_button",-20)
	return true
static func draw(g,m,offset:=Vector2.ZERO) -> void:
	if m.last_play.is_empty(): return
	var play: Dictionary=m.last_play
	var rect:=Rect2(RECT.position+offset,RECT.size)
	var accent:=Color("76d9e5") if play.owner==0 else Color("ffb375")
	UI.panel(g,rect,Color("21323b"),accent.darkened(0.2))
	UI.text(g,rect.position+Vector2(10,20),"LAST / "+("YOU" if play.owner==0 else "CPU")+" / +%d" % play.gain,16,accent)
	var size:=20
	while size>12 and g.font.get_string_size(play.name,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>212: size-=1
	UI.text(g,rect.position+Vector2(10,43),play.name,size,Color("fff3df"))
	if UI.sidebar_details_visible(m): g.ui_help.offer(rect,"INSPECT LAST COMBO",m.message+" Click to see its cards, combo type and points.")
