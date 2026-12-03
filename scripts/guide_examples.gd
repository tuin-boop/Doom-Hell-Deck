extends RefCounted
const UI = preload("res://scripts/hellatro_ui.gd")
static func cards(g,m,example: Dictionary,center: Vector2,small := false) -> void:
	var size := Vector2(76,104) if small else Vector2(140,180)
	var spacing := 90.0 if small else 160.0
	if example.get("jokers",false):
		var choices := []
		var bases := []
		for id in m.support.VARIANT_TIER:
			if not m.support.is_active(id) or m.support.VARIANT_TIER[id]!=4 or bases.has(m.support.base_id(id)): continue
			choices.append(id)
			bases.append(m.support.base_id(id))
			if choices.size()==3: break
		for i in choices.size():
			var pos: Vector2 = center+Vector2((i-1)*220,0)
			m.support.card(g,m,choices[i],Rect2(pos-Vector2(70,95),Vector2(140,190)),-1,false)
		return
	var ids: Array = example.ids
	var ranks: Array = example.get("ranks",[])
	var count: int = ranks.size() if not ranks.is_empty() else ids.size()
	var member := 0
	for i in count:
		var pos: Vector2 = center+Vector2((i-(count-1)/2.0)*spacing,0)
		if not ranks.is_empty() and ranks[i]==example.get("skip",-1):
			UI.panel(g,Rect2(pos-size/2,size),Color("352b43"),Color("aa80ce"))
			UI.text(g,pos+Vector2(-12,0),str(ranks[i]),28 if small else 48,Color("b491d1"))
			UI.text(g,pos+Vector2(-29,29),"SKIP 3",14 if small else 20,Color("e0b9f5"))
		else:
			m.draw_card(g,ids[member],pos,size)
			member += 1
		if not ranks.is_empty(): UI.text(g,pos+Vector2(-5,size.y/2+14),str(ranks[i]),16 if small else 22,Color("e0b9f5"))
static func draw(g,m,page: Dictionary) -> void:
	UI.wrap_text(g,page.rule,Vector2(165,228),1090,23,Color("f5f1e6"))
	if page.examples.size()>1:
		for i in page.examples.size():
			var example: Dictionary = page.examples[i]
			var box := Rect2(165,267+i*147,1110,138)
			UI.panel(g,box,Color("293844"),Color(["80d6b4","ecb866","bb97e7"][i]))
			UI.text(g,box.position+Vector2(20,32),example.name,23,Color("f5d88f"))
			UI.wrap_text(g,example.recipe,box.position+Vector2(20,61),470,19,Color("f5f1e6"))
			cards(g,m,example,box.position+Vector2(802,64),true)
		return
	var example: Dictionary = page.examples[0]
	UI.panel(g,Rect2(165,263,1110,264),Color("24343e"),Color("79cfc8"))
	UI.text(g,Vector2(185,297),example.name,27,Color("f5d88f"))
	cards(g,m,example,Vector2(720,423))
	UI.wrap_text(g,example.recipe,Vector2(165,552),1090,22,Color("f5f1e6"))
	for i in 2:
		var entry: Dictionary = page.sections[i+1]
		var pos := Vector2(165+i*565,589)
		UI.panel(g,Rect2(pos,Vector2(545,112)),Color("293440"),Color(entry.color))
		UI.text(g,pos+Vector2(17,28),entry.title,21,Color(entry.color))
		UI.wrap_text(g,entry.body,pos+Vector2(17,54),511,19,Color("f5f1e6"))
	UI.action_button(g,Rect2(1030,709,240,38),"FULL EXAMPLE  >",Color("6b529c"))
