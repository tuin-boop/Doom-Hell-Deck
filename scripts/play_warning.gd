extends RefCounted
const UI = preload("res://scripts/hellatro_ui.gd")
const CLEAR_HINT := "Draw / Pass clears the table and ends your turn. Break the Table clears it and keeps your turn."
static func note(title: String, body: String, hint := CLEAR_HINT) -> Dictionary:
	return {"title":title,"body":body,"hint":hint}
static func describe(m, owner: int, indices: Array) -> Dictionary:
	if indices.is_empty(): return note("SELECT SOME CARDS FIRST","Click the cards you want to play, then drag them onto the table.","Selected cards rise up. Click again to deselect.")
	var ids: Array = []
	for index in indices: ids.append(m.hands[owner][index])
	if not m.melds.is_empty():
		var old: Dictionary = m.melds[0]
		var resolved: Array = old.get("resolved_ids",m.base_ids(old.ids))
		var candidate: Dictionary = m.card_pattern(owner,old.ids+ids,"",resolved+m.base_ids(ids),old.get("prism_type",""))
		var hint := "Keep every table card. Any combo category is allowed if its base value increases."
		if candidate.is_empty() and (old.name.begins_with("TWIN ALLIANCE") or old.name.begins_with("TRIPLE ALLIANCE")):
			var types := {}
			for id in resolved+m.base_ids(ids):
				var damage: String=m.card_data(id).type
				if not types.has(damage): types[damage]=[]
				types[damage].append(id)
			if types.size()==3 and types.values().all(func(cards): return cards.size()==2):
				for damage in types:
					if types[damage][0]==types[damage][1]:
						return note("ALLIANCES NEED DIFFERENT MONSTERS","You have two "+str(m.card_data(types[damage][0]).name).capitalize()+" cards. Triple Alliance needs two DIFFERENT "+str(damage).capitalize()+" monsters, not two copies of the same monster.","Six different monsters total: two of each of three damage types. For Wildlings, try Goblin + Cyclops, for example.")
		if not candidate.is_empty():
			return note("THE NEW COMBO MUST BE WORTH MORE",candidate.name+" is worth %d base points. The table is already worth %d; you need more than that." % [candidate.points,old.points],hint)
		var options: Array[String] = []
		for monster in m.POOL:
			var extension: Dictionary = m.card_pattern(owner,old.ids+[monster],"",resolved+[monster],old.get("prism_type",""))
			if extension.get("points",0)>old.points: options.append(str(m.card_data(monster).name).capitalize())
		var body: String = "These cards together with "+old.name+" don't make a valid stronger combo."
		if not options.is_empty(): body += " Try adding "+", ".join(options.slice(0,3))+"."
		else: body += " You may need to add several cards at once, or clear the table for a fresh start."
		return note("THE WHOLE TABLE MUST MAKE A COMBO",body,hint)
	if ids.size()==1: return note("ONE CARD NEEDS COMPANY","A single card can't start a combo. Select at least one matching partner.","A single card can still be added to a matching combo already on the table.")
	return note("THESE CARDS DON'T MAKE A COMBO YET","Try two matching monsters, three cards with one damage type, or three ranks in order, like 1 > 2 > 3.","Try selecting fewer cards, check a named team in the Field Guide, or Draw / Pass for more cards.")
static func draw(g,m) -> void:
	if m.play_warning.is_empty() or m.play_warning_age>6 or m.guide or m.power_panel or m.round_over: return
	var age: float = m.play_warning_age
	var pop := 1.0-pow(1.0-clampf(age/0.18,0,1),3)
	var rect := Rect2(405,300+(1-pop)*20,790,205)
	var color := Color("ffad79")
	for ring in 3: g.draw_rect(rect.grow(3+ring*4),Color(color,(0.11+0.07*sin(age*9))/(ring+1)),false,2)
	UI.panel(g,rect,Color("30242c"),color)
	var size := 28
	while g.font.get_string_size(m.play_warning.title,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>735: size -= 1
	UI.text(g,rect.position+Vector2(23,39),m.play_warning.title,size,color)
	UI.wrap_text(g,m.play_warning.body,rect.position+Vector2(23,80),742,23,Color("fff2e7"))
	UI.wrap_text(g,m.play_warning.hint,rect.position+Vector2(23,153),742,20,Color("b9e6dd"))
