extends RefCounted
const UI = preload("res://scripts/hellatro_ui.gd")
const NAMES := ["BASICS","COMBOS","NAMED TEAMS","JOKERS & SHOP","ROUND RULES","STAGE UNLOCKS"]
const COLORS := ["64c9dc","ad8be3","ec8c9f","e8b65e","80d6b4","de9b63"]
const DESCRIPTIONS := ["Turns, drawing, discards and extensions.","Monster sets, armies, Flushes and Marches.","Find the monsters for every special team.","Wild cards, rule breakers, packs and editions.","Boss objectives, round bonuses and relics.","See what's new at each stage of your run."]
static func stage_pages() -> Array:
	var pages := []
	var rewards := [
		[2,"STRONGER CROSSFIRE","Balanced Crossfire rises from 40 to 45 base points: four different monsters, two of each of two damage types.","RARE FINDS","Rare packs unlock. Rare Joker variants can appear. Each personal deck gets 3 or 4 temporary traits. Bought special cards are added separately."],
		[3,"TWIN TRINITY","Three copies of one monster + three of another now earn 90 base points, instead of Twin Legions' 65.","EPIC JOKER VARIANTS","Epic variants can now appear. Rare packs and special card copies remain available."],
		[4,"CHAOS MARCH","Four or more different ranks with exactly one missing rank: 55 base points, then +20 per extra card. Example: 1 > 2 > 4 > 5.","LEGENDARY FINDS","Legendary packs unlock. Legendary Joker variants can now appear alongside earlier rarities."],
		[5,"BUILD ON WHAT YOU HAVE","No new combo or pack tier unlocks at stage 5. All earlier stage rewards stay available; keep improving your build.","SAVE FOR YOUR NEXT UPGRADE","Your Jokers, credits and combo upgrades carry over. Each deck still gets only 3 or 4 temporary traits per round, plus any permanent special-card purchases."],
		[6,"MYTHIC JOKER VARIANTS","Mythic variants can now appear. They are rare finds, not a guaranteed reward for reaching this stage.","STAGE 6 AND BEYOND","All earlier combos and pack tiers stay available. There are no further stage-gated combo unlocks at present."]
	]
	for reward in rewards:
		var stage: int = reward[0]
		var page := {"title":"STAGE %d / WHAT'S NEW" % stage,"unlock":stage,"ids":[],"rule":"Available from stage %d in endless runs. Earlier unlocks stay available; rare finds are not guaranteed." % stage,"sections":[
			{"title":reward[1],"body":reward[2],"color":"8ce2d4"},
			{"title":reward[3],"body":reward[4],"color":"d0abef"},
			{"title":"THE PRESSURE RISES","body":"CPU pressure: +%d per scoring play. Both sides: +%d on extensions or plays of 4+ cards. These bonuses keep growing each stage." % [(stage-1)*3,(stage-1)*2],"color":"ffbf7b"}
		]}
		page.examples = [stage_example(stage)]
		page.related = ["BALANCED CROSSFIRE","TWIN TRINITY","CHAOS MARCH","FULL HOUSE","NAMED JOKER VARIANTS"][stage-2]
		pages.append(page)
	return pages
static func stage_example(stage: int) -> Dictionary:
	match stage:
		2: return {"name":"BALANCED CROSSFIRE / 45 BASE","ids":[1,3,0,7],"recipe":"Zombieman + Shotgun Guy + Imp + Arch-Vile: 2 Bullet + 2 Fire. All four monsters are different."}
		3: return {"name":"TWIN TRINITY / 90 BASE","ids":[0,0,0,2,2,2],"recipe":"3 Imps + 3 Pinkies. Three copies of each of two monsters; six cards altogether."}
		4: return {"name":"CHAOS MARCH / 55 BASE","ids":[0,2,7,18],"ranks":[1,2,3,4,5],"skip":3,"recipe":"Imp (1) > Pinky (2) > skip 3 > Arch-Vile (4) > Mancubus (5). Exactly one gap."}
		5: return {"name":"EARLIER COMBOS STILL WORK / FULL HOUSE","ids":[0,0,0,2,2],"recipe":"No new combo or pack tier at stage 5. Earlier example: 3 Imps + 2 Pinkies = Full House, 45 base."}
	return {"name":"MYTHIC JOKERS / EXAMPLE FINDS","ids":[],"jokers":true,"recipe":"Examples of Mythic variants you might find. Choose a Joker to suit your build; these three are not a combo."}
static func category(page: Dictionary) -> int:
	if page.title.begins_with("SPECIAL CARD /") or page.title=="PERSONAL DECKS & STAGE CARD SHOP": return 3
	if page.title.begins_with("STAGE "): return 5
	if page.get("family","")=="team" or page.title=="NAMED TEAMS": return 2
	if page.has("family") or page.title=="TRIPLE THREAT / DOUBLE MARCH": return 1
	if page.title in ["DEMON SHOP & PACKS","JOKER EDITIONS","NAMED JOKER VARIANTS","RULE-BREAKING JOKERS","JOHN ROMERO / THE JOKER"]: return 3
	if page.title in ["BOSS ROUNDS","OVERLAPPING BOSS OBJECTIVES","ROUND MODIFIERS","ROUND BONUSES","TEMPORARY DOOM RELICS"]: return 4
	return 0
static func entries(pages: Array, chapter: int) -> Array:
	var result := []
	for i in pages.size():
		if category(pages[i])==chapter: result.append(i)
	return result
static func tab_rect(i: int) -> Rect2: return Rect2(126+i*171,27,161,44)
static func tile_rect(i: int) -> Rect2: return Rect2(165+(i%3)*377,260+int(i/3)*213,354,187)
static func row_rect(i: int) -> Rect2: return Rect2(165+(i%2)*565,255+int(i/2)*101,545,85)
static func tabs(g,m) -> void:
	UI.action_button(g,Rect2(1170,27,144,44),"CONTENTS",Color("548fa8"),m.guide_index and m.guide_tab<0)
	for i in NAMES.size(): UI.action_button(g,tab_rect(i),NAMES[i],Color(COLORS[i]).darkened(0.25),m.guide_tab==i)
static func draw(g,m,pages: Array) -> void:
	g.draw_menu_backdrop()
	g.draw_rect(Rect2(0,0,1440,940),Color(0,0,0,0.4))
	g.ui_help.reset()
	g.menu_frame(Rect2(120,90,1200,745))
	tabs(g,m)
	var home: bool = m.guide_tab<0
	var accent := Color("f1d17f") if home else Color(COLORS[m.guide_tab])
	UI.text(g,Vector2(165,146),"FIELD GUIDE / YOUR TABLE COMPANION",22,Color("b6c9ca"))
	UI.text(g,Vector2(165,197),"PICK A CHAPTER" if home else NAMES[m.guide_tab],39,accent)
	UI.text(g,Vector2(165,230),"Find a combo, learn a rule, or see what your next stage brings." if home else DESCRIPTIONS[m.guide_tab],23,Color("f5f1e6"))
	if home:
		for i in NAMES.size():
			var rect := tile_rect(i)
			var tint := Color(COLORS[i])
			UI.panel(g,rect,Color("304352") if rect.has_point(g.get_global_mouse_position()) else Color("26333e"),tint)
			g.draw_rect(Rect2(rect.position+Vector2(2,15),Vector2(5,155)),tint)
			UI.text(g,rect.position+Vector2(23,38),"0%d / %d TOPICS" % [i+1,entries(pages,i).size()],20,tint)
			UI.text(g,rect.position+Vector2(23,78),NAMES[i],29,tint)
			UI.wrap_text(g,DESCRIPTIONS[i],rect.position+Vector2(23,114),305,22,Color("f5f1e6"))
			UI.text(g,rect.position+Vector2(23,168),"BROWSE  >",18,tint)
	else:
		var topics := entries(pages,m.guide_tab)
		m.guide_offset = clampi(m.guide_offset,0,maxi(0,int((topics.size()-1)/8)*8))
		for slot in mini(8,topics.size()-m.guide_offset):
			var page: Dictionary = pages[topics[m.guide_offset+slot]]
			var rect := row_rect(slot)
			UI.panel(g,rect,Color("304352") if rect.has_point(g.get_global_mouse_position()) else Color("26333e"),accent.darkened(0.2))
			var title: String = page.title
			var size := 25
			while g.font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>500: size-=1
			UI.text(g,rect.position+Vector2(19,34),title,size,Color("f5f1e6"))
			var caption: String = "OPEN TOPIC  >"
			if page.has("unlock"): caption = "STAGE %d / " % page.unlock+("AHEAD" if m.run.stage<int(page.unlock) else "AVAILABLE")
			UI.text(g,rect.position+Vector2(19,64),caption,19,accent)
		UI.text(g,Vector2(165,704),"%d - %d OF %d TOPICS" % [m.guide_offset+1,mini(topics.size(),m.guide_offset+8),topics.size()],21,accent)
		if topics.size()>8:
			UI.action_button(g,Rect2(190,760,210,50),"PREVIOUS",accent.darkened(0.3))
			UI.action_button(g,Rect2(1040,760,210,50),"NEXT",accent.darkened(0.3))
	UI.action_button(g,Rect2(600,760,240,50),"BACK TO TABLE",Color("b78532"))
static func handle(g,m,event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE: m.guide = false
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT): return
	var pos: Vector2 = event.position
	if Rect2(600,760,240,50).has_point(pos):
		m.guide = false
		return
	if Rect2(1170,27,144,44).has_point(pos):
		m.guide_index = true
		m.guide_tab = -1
		m.guide_offset = 0
		return
	for i in NAMES.size():
		if tab_rect(i).has_point(pos):
			m.guide_tab = i
			m.guide_index = true
			m.guide_offset = 0
			g.audio.play("BL_button",-20)
			return
	var pages: Array = m.guide_pages()
	if not m.guide_index:
		if pages[m.guide_page].has("classification") and Rect2(165,201,1110,41).has_point(pos):
			m.open_family_guide(g,pages[m.guide_page].family)
			return
		if pages[m.guide_page].has("examples"):
			var current_page: Dictionary = pages[m.guide_page]
			if current_page.has("related") and Rect2(1030,709,240,38).has_point(pos):
				open_topic(m,pages,current_page.related)
				return
			if current_page.examples.size()>1:
				for i in current_page.examples.size():
					if Rect2(165,267+i*147,1110,138).has_point(pos):
						open_topic(m,pages,["BALANCED CROSSFIRE","TWIN TRINITY","CHAOS MARCH"][i])
						return
		var chapter_topics := entries(pages,category(pages[m.guide_page]))
		var current := chapter_topics.find(m.guide_page)
		if Rect2(190,760,210,50).has_point(pos): m.guide_page = chapter_topics[posmod(current-1,chapter_topics.size())]
		elif Rect2(1040,760,210,50).has_point(pos): m.guide_page = chapter_topics[(current+1)%chapter_topics.size()]
		m.guide_tab = category(pages[m.guide_page])
		return
	if m.guide_tab<0:
		for i in NAMES.size():
			if tile_rect(i).has_point(pos):
				m.guide_tab = i
				m.guide_offset = 0
		return
	var topics := entries(pages,m.guide_tab)
	for slot in mini(8,topics.size()-m.guide_offset):
		if row_rect(slot).has_point(pos):
			m.guide_page = topics[m.guide_offset+slot]
			m.guide_index = false
			g.audio.play("BL_button",-20)
			return
	if topics.size()>8:
		if Rect2(190,760,210,50).has_point(pos): m.guide_offset = maxi(0,m.guide_offset-8)
		elif Rect2(1040,760,210,50).has_point(pos): m.guide_offset = mini(int((topics.size()-1)/8)*8,m.guide_offset+8)
static func open_topic(m,pages: Array,title: String) -> void:
	for i in pages.size():
		if pages[i].title==title:
			m.guide_page = i
			m.guide_tab = category(pages[i])
			m.guide_index = false
			return
