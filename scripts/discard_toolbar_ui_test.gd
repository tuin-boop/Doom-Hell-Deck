extends SceneTree
func _initialize() -> void: run.call_deferred()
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
	m.round_intro = false
	m.boss = -1
	m.side = 0
	m.banner_age = 99
	m.draw_flights.clear()
	m.hands[0] = [7,17,19,2]
	m.stock = [0,1,8,5]
	m.selected = [0,1]
	m.lifts = [32,32,0,0]
	var buttons: Array = [m.PLAY_BUTTON,m.DRAW_BUTTON,m.DISCARD_BUTTON,m.SORT_BUTTON,m.GUIDE_BUTTON,m.CLEAR_BUTTON,m.RADIO_BUTTON]
	for i in range(1,buttons.size()): assert(buttons[i-1].end.x<buttons[i].position.x,"Toolbar buttons must not overlap")
	assert(buttons[0].position.x>290 and buttons[-1].end.x<1440)
	if "--visual-discard" in OS.get_cmdline_user_args():
		g.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://captures/discard-toolbar.png")
	var click := InputEventMouseButton.new()
	click.pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = m.DISCARD_BUTTON.get_center()
	m.handle(g,click)
	assert(m.discard_uses[0]==1 and m.hands[0]==[19,2,5,8])
	assert(m.turns[0]==0 and m.side==0 and m.selected.is_empty())
	m.run.enabled = false
	print("PASS: compact nonoverlapping toolbar and click-to-discard exact replacements with same turn")
	quit()
