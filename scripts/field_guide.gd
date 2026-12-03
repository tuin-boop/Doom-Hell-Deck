extends RefCounted
const UI = preload("res://scripts/hellatro_ui.gd")
const INK := Color("f5f1e6")
const MUTED := Color("b6c9ca")
const GOLD := Color("ffd477")
const FAMILY_LABELS := {"set":"MONSTER SET","pairs":"ARMY","type":"TYPE COMBO","run":"MARCH","rainbow":"ALLIANCE","team":"NAMED TEAM"}
static func display_title(page: Dictionary) -> String:
	var category: String = page.get("family_label",FAMILY_LABELS.get(page.get("family",""),""))
	return page.title+(" ("+category+")" if not category.is_empty() else "")

static func lines(font: Font, value: String, width: float, size: int) -> Array[String]:
	value=preload("res://scripts/monster_families.gd").display_text(value)
	var result: Array[String] = []
	for paragraph in value.split("\n"):
		var line := ""
		for word in paragraph.split(" "):
			var candidate: String = word if line.is_empty() else line+" "+word
			if not line.is_empty() and font.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:
				result.append(line)
				line = word
			else: line = candidate
		result.append(line)
	return result

static func paragraph(g, value: String, pos: Vector2, width: float, size: int, color: Color) -> void:
	var rows := lines(g.font,value,width,size)
	for i in rows.size(): UI.text(g,pos+Vector2(0,i*(size+7)),rows[i],size,color)

static func section(g, rect: Rect2, heading: String, body: String, accent: Color, size := 25) -> void:
	UI.panel(g,rect,Color("1c2930"),Color(accent,0.6))
	UI.text(g,rect.position+Vector2(23,33),heading,23,accent)
	paragraph(g,body,rect.position+Vector2(23,70),rect.size.x-46,size,INK)

static func draw(g, m, page: Dictionary, count: int) -> void:
	g.draw_menu_backdrop()
	g.draw_rect(Rect2(0,0,1440,940),Color(0,0,0,0.62))
	g.ui_help.reset()
	preload("res://scripts/guide_catalog.gd").tabs(g,m)
	g.menu_frame(Rect2(120,90,1200,745))
	var catalog = preload("res://scripts/guide_catalog.gd")
	var chapter: int = catalog.category(page)
	var topics: Array = catalog.entries(m.guide_pages(),chapter)
	UI.text(g,Vector2(165,132),catalog.NAMES[chapter]+" / TOPIC %d OF %d" % [topics.find(m.guide_page)+1,topics.size()],22,Color(catalog.COLORS[chapter]))
	var heading := display_title(page)
	var title_size := 36
	while g.font.get_string_size(heading,HORIZONTAL_ALIGNMENT_LEFT,-1,title_size).x>1100: title_size -= 1
	UI.text(g,Vector2(165,184),heading,title_size,GOLD)
	if page.has("classification"):
		var badge := Rect2(165,201,1110,41)
		var tint := UI.family_color(page.family)
		UI.panel(g,badge,Color("26363c"),tint)
		var size := 22
		while g.font.get_string_size(page.classification,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>920: size-=1
		UI.text(g,Vector2(180,229),page.classification,size,tint.lightened(0.2))
		UI.text(g,Vector2(1125,229),"VIEW GROUP >",18,tint)
		g.ui_help.offer(badge,"OPEN COMBO GROUP","Open the Field Guide chapter for this combo's group.")
	if page.has("unlock"):
		var locked: bool = m.run.enabled and m.run.stage<int(page.unlock)
		var label: String = ("LOCKED / " if locked else "")+"STAGE %d" % page.unlock
		var badge := Rect2(1050,103,225,41)
		UI.panel(g,badge,Color("45364f") if locked else Color("21423e"),Color("c493ea") if locked else Color("7be2c2"))
		UI.text(g,badge.position+Vector2(15,28),label,21,INK)
	if page.has("examples"):
		preload("res://scripts/guide_examples.gd").draw(g,m,page)
	elif page.has("sections"):
		paragraph(g,page.rule,Vector2(165,228),1090,25,INK)
		for i in page.sections.size():
			var entry: Dictionary = page.sections[i]
			section(g,Rect2(165,275+i*143,1110,128),entry.title,entry.body,Color(entry.get("color","83d9dd")))
	elif page.ids.is_empty():
		section(g,Rect2(165,222,1110,152),"HOW IT WORKS",page.rule,Color("8bdfd4"))
		section(g,Rect2(165,388,1110,152),"THE DETAILS",page.path,GOLD,24)
		section(g,Rect2(165,554,1110,152),"GOOD TO KNOW",page.tip,Color("cda4f1"),24)
	else:
		paragraph(g,page.rule,Vector2(165,266 if page.has("classification") else 231),1100,25,INK)
		if page.has("rank_row"):
			var index := 0
			for i in page.rank_row.size():
				var x: float = 360+i*180
				if int(page.rank_row[i])==int(page.get("missing_rank",-1)):
					var ghost := Rect2(x-72,323,144,196)
					UI.panel(g,ghost,Color("292435"),Color("8d719c"))
					UI.text(g,Vector2(x-15,416),str(page.missing_rank),55,Color("8d719c"))
					UI.text(g,Vector2(x-48,478),"SKIP THIS",19,Color("d9b1ef"))
				else:
					m.draw_card(g,page.ids[index],Vector2(x,421),Vector2(144,196))
					index += 1
				UI.text(g,Vector2(x-5,550),str(page.rank_row[i]),24,Color("bd97dd") if page.rank_row[i]==page.get("missing_rank",-1) else INK)
				if i<page.rank_row.size()-1: UI.text(g,Vector2(x+80,431),">",23,MUTED)
		else:
			var spacing: float = minf(178,1040.0/maxi(1,page.ids.size()))
			for i in page.ids.size():
				m.draw_card(g,page.ids[i],Vector2(720+(i-(page.ids.size()-1)/2.0)*spacing,421),Vector2(minf(155,spacing-12),205),0)
		UI.panel(g,Rect2(165,579,1110,68),Color("3d3425"),Color("a88951"))
		paragraph(g,page.path,Vector2(185,607),1070,22,GOLD)
		paragraph(g,page.tip,Vector2(165,680),1090,22,INK)
	if page.title=="BOSS ROUNDS":
		UI.text(g,Vector2(165,744),"Each missing goal costs 10% (3 goals) or 15% (2 goals). Max 30%, settled before the winner.",18,MUTED)
	elif not page.ids.is_empty():
		UI.text(g,Vector2(165,744),"Full combo values shown. Extensions earn half the base increase; bonuses stay full.",18,MUTED)
	g.button(Rect2(190,760,210,50),"PREVIOUS")
	g.button(Rect2(600,760,240,50),"BACK TO TABLE")
	g.button(Rect2(1040,760,210,50),"NEXT")
