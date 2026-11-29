extends SceneTree
func _initialize() -> void: run.call_deferred()
func click(g,m) -> void:
	var event := InputEventMouseButton.new()
	event.pressed = true
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = Vector2(1210,832)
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
	m.progression.active = false
	m.round_intro = true
	m.intro_cards = ["match","rare"]
	m.round_intro_age = 0
	m.boss = -1
	m.side = 1
	m.cpu_wait = 0
	m.tick(g,60)
	assert(m.round_intro and m.round_intro_age<3.3 and m.turns==[0,0])
	click(g,m)
	assert(m.round_intro_age==3.3)
	m.tick(g,60)
	assert(m.round_intro and m.round_intro_age<6.6 and m.turns==[0,0],"Stage 2 rare-card page stays until Next")
	var key := InputEventKey.new()
	key.pressed = true
	for code in [KEY_ESCAPE,KEY_ENTER]:
		key.keycode = code
		m.handle(g,key)
		assert(m.round_intro and m.round_intro_age<6.6,"Only clicking Next advances the reminder")
	click(g,m)
	assert(m.round_intro_age==6.6)
	m.tick(g,60)
	assert(m.round_intro and m.turns==[0,0],"Bonus/relic page also waits for the player")
	click(g,m)
	assert(not m.round_intro)
	m.round_intro = true
	m.boss = 0
	m.round_intro_age = -5.5
	m.tick(g,60)
	assert(m.round_intro_age<0 and m.round_intro)
	click(g,m)
	assert(m.round_intro_age==0,"Boss page advances to reminders rather than skipping all pages")
	var music = g.music
	assert(music.tracks.size()==6 and music.pool().size()==5)
	for track in music.tracks:
		assert(track.get("menu_only",false) or track.album=="Balatro Soundtrack")
		assert(ResourceLoader.exists(track.file))
	g.frontend.at_home = true
	music.update_context(g)
	music.next_track()
	assert(music.current==music.menu_index)
	g.frontend.at_home = false
	music.update_context(g)
	for i in 12:
		assert(music.current!=music.menu_index and music.tracks[music.current].album=="Balatro Soundtrack")
		music.next_track()
	g.frontend.at_home = true
	music.update_context(g)
	assert(music.current==music.menu_index)
	music.set_volume(0.35)
	assert(is_equal_approx(music.volume,0.35))
	m.run.enabled = false
	print("PASS: manual-only intro pages, stage 2 hold, CPU pause, no keyboard skip, boss navigation, five Balatro tracks, preserved menu theme and volume")
	quit()
