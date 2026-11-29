extends SceneTree
const Catalog = preload("res://scripts/guide_catalog.gd")
const Guide = preload("res://scripts/field_guide.gd")
func _initialize() -> void: run.call_deferred()
func click(g,m,pos: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = pos
	m.handle(g,event)
func capture(g,name: String) -> void:
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://captures/"+name+".png")
func run() -> void:
	var g = load("res://scripts/main.gd").new()
	root.add_child(g)
	g.set_process(false)
	AudioServer.set_bus_mute(0,true)
	var m = g.hell_meld
	m.start(g)
	g.modal = "hell_meld"
	m.support.pending = false
	m.round_intro = false
	m.progression.active = false
	m.open_guide_contents()
	var pages: Array = m.guide_pages()
	var visited := []
	for chapter in Catalog.NAMES.size():
		var entries := Catalog.entries(pages,chapter)
		assert(not entries.is_empty())
		for index in entries:
			assert(not visited.has(index))
			visited.append(index)
	assert(visited.size()==pages.size(),"Every guide page belongs to one chapter")
	var before: Array = [m.hands.duplicate(true),m.scores.duplicate(),m.turns.duplicate()]
	if "--capture-guide" in OS.get_cmdline_user_args(): await capture(g,"guide-chapter-menu")
	for chapter in Catalog.NAMES.size():
		click(g,m,Catalog.tab_rect(chapter).get_center())
		assert(m.guide_index and m.guide_tab==chapter)
		var entries := Catalog.entries(pages,chapter)
		for offset in range(0,entries.size(),8):
			assert(m.guide_offset==offset)
			for slot in mini(8,entries.size()-offset):
				click(g,m,Catalog.row_rect(slot).get_center())
				assert(not m.guide_index and m.guide_page==entries[offset+slot])
				click(g,m,Vector2(1145,785))
				assert(m.guide_page==entries[(offset+slot+1)%entries.size()],"Next stays inside the chosen chapter")
				click(g,m,Vector2(295,785))
				assert(m.guide_page==entries[offset+slot])
				click(g,m,Catalog.tab_rect(chapter).get_center())
				m.guide_offset=offset
			if offset+8<entries.size(): click(g,m,Vector2(1145,785))
	# New stages are explained, including stages without a new combo unlock.
	for stage in [2,3,4,5,6]:
		var found := false
		for page in pages:
			if page.title!="STAGE %d / WHAT'S NEW" % stage: continue
			found = true
			assert(page.unlock==stage and page.sections.size()==3)
			for section in page.sections:
				assert(Guide.lines(g.font,section.body,1064,25).size()<=2,str(section))
		assert(found)
	click(g,m,Catalog.tab_rect(5).get_center())
	if "--capture-guide" in OS.get_cmdline_user_args(): await capture(g,"guide-stage-menu")
	click(g,m,Catalog.row_rect(1).get_center())
	if "--capture-guide" in OS.get_cmdline_user_args(): await capture(g,"guide-stage-two")
	for stage in [2,3,4,5,6]:
		Catalog.open_topic(m,pages,"STAGE %d / WHAT'S NEW" % stage)
		var page: Dictionary = pages[m.guide_page]
		assert(page.examples.size()==1)
		var example: Dictionary = page.examples[0]
		assert(Guide.lines(g.font,example.recipe,1090,22).size()<=2)
		for i in [1,2]: assert(Guide.lines(g.font,page.sections[i].body,511,19).size()<=3)
		if stage<6:
			m.run.enabled = true
			m.run.stage = stage
			var combo: Dictionary = m.card_pattern(0,example.ids,"")
			assert(combo.points==[45,90,55,45][stage-2],"Pictured recipe must match the actual rules")
		if "--capture-guide" in OS.get_cmdline_user_args(): await capture(g,"guide-stage-example-%d" % stage)
		click(g,m,Vector2(1150,728))
		assert(pages[m.guide_page].title==page.related,"Full example link must reach the right recipe")
	Catalog.open_topic(m,pages,"STAGE COMBO REWARDS")
	assert(pages[m.guide_page].examples.size()==3)
	if "--capture-guide" in OS.get_cmdline_user_args(): await capture(g,"guide-stage-illustrated-overview")
	for i in 3:
		Catalog.open_topic(m,pages,"STAGE COMBO REWARDS")
		click(g,m,Vector2(720,330+i*147))
		assert(pages[m.guide_page].title==["BALANCED CROSSFIRE","TWIN TRINITY","CHAOS MARCH"][i])
	# Guide navigation works while paused inside a shop too.
	m.progression.active = true
	click(g,m,Vector2(1242,49))
	assert(m.guide_index and m.guide_tab==-1)
	click(g,m,Catalog.tile_rect(2).get_center())
	assert(m.guide_tab==2)
	click(g,m,Vector2(720,785))
	assert(not m.guide and m.progression.active)
	assert(before==[m.hands,m.scores,m.turns],"Browsing cannot change the game")
	m.run.enabled = false
	print("PASS: chapter links, pagination, illustrated stage recipes match real scores, full-example links, overview links, layout and state preservation")
	quit()
