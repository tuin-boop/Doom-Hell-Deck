extends SceneTree
const Guide = preload("res://scripts/field_guide.gd")
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var g = load("res://scripts/main.gd").new()
	root.add_child(g)
	g.set_process(false)
	AudioServer.set_bus_mute(0,true)
	var m = g.hell_meld
	g.modal = "hell_meld"
	m.guide = true
	m.support.pending = false
	m.progression.active = false
	m.round_intro = false
	m.run.enabled = true
	m.run.stage = 2
	var pages: Array = m.guide_pages()
	assert(m.GUIDE_PAGES==pages.size())
	var titles := {}
	for i in pages.size():
		var page: Dictionary = pages[i]
		assert(not titles.has(page.title),"Guide topics should have distinct names")
		titles[page.title] = i
		assert(Guide.lines(g.font,page.rule,1090,25).size()<=3,page.title+": rule spills into example")
		if page.has("sections"):
			assert(page.sections.size()==3)
			assert(Guide.lines(g.font,page.rule,1090,25).size()<=2)
			for item in page.sections:
				assert(g.font.get_string_size(item.title,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x<=1064)
				assert(Guide.lines(g.font,item.body,1064,25).size()<=2,page.title+": section overflows")
		elif page.ids.is_empty():
			assert(Guide.lines(g.font,page.rule,1064,25).size()<=3,page.title)
			assert(Guide.lines(g.font,page.path,1064,24).size()<=3,page.title)
			assert(Guide.lines(g.font,page.tip,1064,24).size()<=3,page.title)
		else:
			assert(Guide.lines(g.font,page.path,1070,22).size()<=2,page.title+": scoring text too long")
			assert(Guide.lines(g.font,page.tip,1090,22).size()<=2,page.title+": tip too long")
	assert(not titles.has("BOSSES & RULE BREAKERS"))
	assert(pages[titles["CHAOS MARCH"]].unlock==4)
	assert(pages[titles["TWIN TRINITY"]].unlock==3)
	var chaos: Array = pages[titles["CHAOS MARCH"]].ids
	m.run.stage = 3
	assert(m.card_pattern(0,chaos,"").is_empty())
	m.run.stage = 4
	assert(m.card_pattern(0,chaos,"").name=="CHAOS MARCH")
	m.run.stage = 2
	assert(m.card_pattern(0,pages[titles["TWIN TRINITY"]].ids,"").points==65)
	m.run.stage = 3
	assert(m.card_pattern(0,pages[titles["TWIN TRINITY"]].ids,"").points==90)
	var crossfire: Array = pages[titles["BALANCED CROSSFIRE"]].ids
	m.run.stage = 1
	assert(m.card_pattern(0,crossfire,"").points==40)
	m.run.stage = 2
	assert(m.card_pattern(0,crossfire,"").points==45)
	if "--visual-guide" in OS.get_cmdline_user_args():
		for i in pages.size():
			m.guide_page = i
			g.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			if pages[i].title in ["BOSS ROUNDS","RULE-BREAKING JOKERS","STAGE COMBO REWARDS","CHAOS MARCH","JOKER EDITIONS"]:
				root.get_texture().get_image().save_png("res://captures/guide-"+pages[i].title.to_lower().replace(" ","-")+".png")
	m.run.enabled = false
	print("PASS: all ",pages.size()," guide pages fit; navigation count, topic separation, and stage examples match actual rules")
	quit()
