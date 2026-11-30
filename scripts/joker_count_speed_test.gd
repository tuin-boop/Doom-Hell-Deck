extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var g=load("res://scripts/main.gd").new()
	root.add_child(g)
	g.hide()
	g.set_process(false)
	AudioServer.set_bus_mute(0,true)
	var m=g.hell_meld
	m.start(g)
	m.run.enabled=false
	m.support.pending=false
	m.progression.active=false
	m.announcement={"support_events":[{"total":20},{"total":30}],"gain":30}
	m.banner_age=2.0
	assert(is_equal_approx(m.joker_count_delta(0.1,true),0.275))
	assert(is_equal_approx(m.joker_count_delta(0.1,false),0.1))
	m.banner_age=1.0
	assert(is_equal_approx(m.joker_count_delta(0.1,true),0.1))
	m.banner_age=1.6
	assert(is_equal_approx(m.joker_count_delta(0.2,true),0.375))
	m.banner_age=1.7+2*m.JOKER_BEAT-0.1
	assert(is_equal_approx(m.joker_count_delta(0.2,true),0.2+0.1*(1-1/2.75)))
	m.banner_age=6.0
	assert(is_equal_approx(m.joker_count_delta(0.1,true),0.1))
	m.banner_age=2.0
	m.guide=true
	assert(is_equal_approx(m.joker_count_delta(0.1,true),0.1))
	m.guide=false
	m.round_intro=false
	m.round_over=false
	m.side=0
	m.hands=[[0,0],[2,2]]
	m.stock=[0,1,2]
	m.cpu_stock=[0,1,2]
	m.cheat_hints=false
	m.draw_flights.clear()
	m.sound_cues=[{"key":"BL_coin1","delay":1.0,"volume":-22}]
	g.modal="hell_meld"
	var press:=InputEventMouseButton.new()
	press.button_index=MOUSE_BUTTON_LEFT
	press.pressed=true
	press.button_mask=MOUSE_BUTTON_MASK_LEFT
	press.position=m.DRAW_BUTTON.get_center()
	m.handle(g,press)
	assert(m.selected.is_empty() and m.turns==[0,0])
	Input.parse_input_event(press)
	Input.flush_buffered_events()
	var before_age: float=m.age
	m.tick(g,0.1)
	assert(is_equal_approx(m.banner_age,2.275))
	assert(is_equal_approx(float(m.sound_cues[0].delay),0.725),"Sound and count must stay synchronized")
	assert(is_equal_approx(m.age-before_age,0.1),"Other animations keep their normal speed")
	var release: InputEventMouseButton=press.duplicate()
	release.pressed=false
	release.button_mask=0
	Input.parse_input_event(release)
	Input.flush_buffered_events()
	m.tick(g,0.1)
	assert(is_equal_approx(m.banner_age,2.375),"Releasing immediately restores normal speed")
	assert(m.turns==[0,0] and m.hands==[[0,0],[2,2]])
	m.announcement.clear()
	m.banner_age=99
	var select:=InputEventMouseButton.new()
	select.pressed=true
	select.button_index=MOUSE_BUTTON_LEFT
	select.position=m.hand_center(0,2)
	m.handle(g,select)
	var select_release: InputEventMouseButton=select.duplicate()
	select_release.pressed=false
	m.handle(g,select_release)
	assert(m.selected.has(0),"Normal card selection works after counting")
	print("PASS: 2.75x Joker counting, exact phase boundaries, synchronized cues, release, blocked overlays and no accidental card action")
	quit()
