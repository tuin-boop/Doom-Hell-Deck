extends SceneTree
const BossUI = preload("res://scripts/boss_presentation.gd")
func _initialize() -> void: run.call_deferred()
func click(g,m,pos: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.pressed = true
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = pos
	m.handle(g,event)
func run() -> void:
	var g = load("res://scripts/main.gd").new()
	root.add_child(g)
	g.set_process(false)
	AudioServer.set_bus_mute(0,true)
	var m = g.hell_meld
	m.start(g)
	g.modal = "hell_meld"
	m.support.pending = false
	m.support.library = false
	m.progression.active = false
	m.round_intro = false
	m.power_panel = false
	m.round_over = false
	m.tools_reveal = 0
	m.draw_flights.clear()
	m.banner_age = 99
	var titles := {"set":"IDENTICAL MONSTERS","pairs":"TWO ARMIES","type":"DAMAGE TYPE FLUSHES","run":"THE MONSTER MARCH","team":"NAMED TEAMS"}
	for boss in 3:
		m.boss = boss
		for i in m.Rules.BOSSES[boss].goals.size():
			var family: String = m.Rules.BOSSES[boss].goals[i]
			m.boss_progress[0][family] = i%2==0
			var before: Array = [m.hands.duplicate(true),m.turns.duplicate(),m.scores.duplicate(),m.boss_progress.duplicate(true),m.cpu_wait]
			click(g,m,BossUI.goal_rect(i).get_center())
			assert(m.guide and m.guide_pages()[m.guide_page].title==titles[family])
			m.tick(g,0.4)
			assert(before==[m.hands,m.turns,m.scores,m.boss_progress,m.cpu_wait],"Inspecting a goal must pause play and preserve progress")
			click(g,m,Vector2(720,785))
			assert(not m.guide)
	# The introduction's large objective cards work too, and the guide stays navigable.
	m.boss = 1
	m.round_intro = true
	m.round_intro_age = -3.0
	click(g,m,Vector2(700,445))
	assert(m.guide and m.guide_pages()[m.guide_page].title=="NAMED TEAMS")
	var page: int = m.guide_page
	click(g,m,Vector2(1145,785))
	assert(m.guide_page==page+1 and m.guide)
	click(g,m,Vector2(720,785))
	assert(not m.guide and m.round_intro and m.round_intro_age==-3.0)
	m.round_intro = false
	m.tools_reveal = 0.8
	assert(not BossUI.open_goal_guide(g,m,BossUI.goal_rect(0).get_center()),"Hidden objective rows must not intercept Tools clicks")
	m.run.enabled = false
	print("PASS: every boss objective links to the correct guide page, completed rows, state-preserving pause/return, intro links and navigation, hidden-row protection")
	quit()
