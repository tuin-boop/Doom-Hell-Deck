extends SceneTree
const Check = preload("res://scripts/selection_check.gd")
const Warning = preload("res://scripts/play_warning.gd")
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var g=load("res://scripts/main.gd").new()
	root.add_child(g)
	g.set_process(false)
	AudioServer.set_bus_mute(0,true)
	var m=g.hell_meld
	m.start(g)
	g.modal="hell_meld"
	m.support.pending=false
	m.progression.active=false
	m.round_intro=false
	m.round_over=false
	m.support.slots=[[],[]]
	m.modifier=-1
	m.relic=-1
	m.boss=-1
	m.side=0
	m.banner_age=99
	m.break_age=99
	m.power_fx_age=99
	m.draw_flights.clear()
	m.melds=[]
	m.hands[0]=[0,0,0]
	m.selected=[0,1,2]
	var before: Dictionary=m.run.snapshot(m,m.run.MELD_KEYS)
	var rng_before: int=m.random.state
	var preview: Dictionary=Check.inspect(m)
	assert(preview.valid and preview.gain==m.evaluate(0,m.selected).gain)
	assert(m.run.snapshot(m,m.run.MELD_KEYS)==before and m.random.state==rng_before,"Inspection must not alter live game state or random outcomes")
	var event:=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_RIGHT
	event.pressed=true
	m.handle(g,event)
	assert(not m.selection_check.is_empty())
	var wait: float=m.cpu_wait
	m.tick(g,30)
	assert(m.cpu_wait==wait and m.selected==[0,1,2],"Inspection pauses play and keeps the selection")
	var esc:=InputEventKey.new()
	esc.keycode=KEY_ESCAPE
	esc.pressed=true
	m.handle(g,esc)
	assert(m.selection_check.is_empty() and g.modal=="hell_meld")
	m.melds=[{"ids":[3,1,4,14],"kind":"crossfire","name":"BALANCED CROSSFIRE","points":40}]
	m.hands[0]=[0,0,6,19,7]
	m.selected=[0,1]
	var warning: Dictionary=Warning.describe(m,0,m.selected)
	assert("DIFFERENT" in warning.body and "Fire" in warning.body)
	preview=Check.inspect(m)
	assert(not preview.valid and "different" in preview.body.to_lower())
	m.selected=[2,3]
	preview=Check.inspect(m)
	assert(preview.valid and preview.gain==m.evaluate(0,m.selected).gain and "EXTENDS" in preview.body)
	m.selected=[0,4]
	assert(Check.inspect(m).valid,"Two different Fire monsters extend the same Crossfire")
	var head=g.get_node("TipHead")
	head.set_process(false)
	head.showing=false
	m.selected.clear()
	m.pressed_card=0
	m.finish_drag(g,m.hand_center(0,m.hands[0].size()))
	assert(head.showing and "Right-click" in head.tip and not head.flyby,"Selecting a card brings in the head with the check reminder")
	head.age=3
	m.pressed_card=1
	m.finish_drag(g,m.hand_center(1,m.hands[0].size()))
	assert(head.age==3,"Another selection never restarts an existing visit")
	head.showing=false
	m.pressed_card=2
	m.finish_drag(g,m.hand_center(2,m.hands[0].size()))
	assert(head.showing and head.age==0,"After the guide leaves, a later selection triggers a fresh entrance")
	if "--capture" in OS.get_cmdline_user_args():
		m.selection_check=preview
		g.queue_redraw()
		for frame in 2:
			await process_frame
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://captures/selection-check.png")
	m.run.enabled=false
	print("PASS: selection-only scoring, no mutation/RNG changes, right-click/Esc, pause, duplicate Fire explanation, valid Energy and distinct Fire extensions")
	quit()
