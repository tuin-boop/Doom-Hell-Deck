extends SceneTree
const Hammer = preload("res://scripts/table_hammer.gd")
func _initialize() -> void: run.call_deferred()
func click(g,m,pos: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = pos
	m.handle(g,event)
func space(g,m,pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_SPACE
	event.pressed = pressed
	m.handle(g,event)
func use_hammer(g,m) -> void:
	space(g,m,true)
	m.tick(g,0.3)
	click(g,m,Hammer.power_rect(m).get_center())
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
	m.progression.active = false
	m.round_intro = false
	m.round_over = false
	m.draw_flights.clear()
	m.banner_age = 99
	m.break_age = 99
	m.side = 0
	m.round_scores = [20,15]
	m.scores = [20,15]
	m.melds = [{"ids":[0,0],"kind":"set","name":"IMP MISCHIEF","points":10}]
	var stock: Array = m.stock.duplicate()
	var turns: Array = m.turns.duplicate()
	use_hammer(g,m)
	assert(m.break_used[0] and m.melds.is_empty() and m.round_scores[0]==10)
	assert(m.turns==turns and m.side==0 and m.stock==stock,"Hammer keeps the turn and draws no cards")
	use_hammer(g,m)
	assert(m.round_scores[0]==10,"Hammer can only be used once per round")
	m.break_age = 99
	m.support.slots = [[2,12,3],[]]
	m.cpu_wait = 10
	m.side = 1
	space(g,m,true)
	assert(m.support.player_drawer_open)
	var wait: float = m.cpu_wait
	m.tick(g,1)
	assert(m.turns==turns and m.cpu_wait==wait,"Space pauses gameplay while inspecting powers and Jokers")
	space(g,m,false)
	assert(not m.support.player_drawer_open)
	m.tick(g,0.1)
	assert(m.cpu_wait<wait,"Releasing Space resumes the CPU")
	m.side = 0
	space(g,m,true)
	g._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(not m.support.player_drawer_open,"Focus loss must not leave a stuck pause")
	m.side = 1
	m.break_used[0] = false
	m.melds = [{"ids":[0,0],"kind":"set","name":"IMP MISCHIEF","points":10}]
	use_hammer(g,m)
	assert(not m.break_used[0] and not m.melds.is_empty(),"Hammer is disabled on the CPU turn")
	m.side = 0
	m.round_scores[0] = 6
	use_hammer(g,m)
	assert(m.round_scores[0]==0,"Hammer charges only remaining points when below 10")
	m.break_used[0] = false
	m.break_age = 99
	m.melds = [{"ids":[0,0],"kind":"set","name":"IMP MISCHIEF","points":10}]
	m.hands[0] = [1,3,14,19]
	m.clearing.clear()
	m.support.drawer = [0.0,0.0]
	m.upgrades[0] = {"type":2,"team":1}
	if "--capture-hammer" in OS.get_cmdline_user_args():
		await capture(g,"hammer-toolbar")
		space(g,m,true)
		m.tick(g,0.3)
		await capture(g,"space-jokers-and-powers")
		click(g,m,Hammer.power_rect(m).get_center())
		assert(not m.support.player_drawer_open,"Using the hammer closes the tray to show the hit")
		assert(m.clearing.all(func(card): return card.get("hammer",false) and card.age<0),"Table cards stay visible until the hammer lands")
		assert(m.clearing.all(func(card): return is_equal_approx(card.age,-m.HammerTiming.CLEAR_AT)))
		assert(m.sound_cues.any(func(cue): return cue.key=="FX_heavy_impact" and is_equal_approx(cue.delay,m.HammerTiming.HIT_AT)))
		m.break_age = 0.1
		g.hammer_fx._process(0)
		var ready_face: Vector2 = g.hammer_fx.striking_face_screen_position()
		var grip: Vector2 = g.hammer_fx.grip_screen_position()
		var ready_head: Vector2 = g.hammer_fx.head_center_screen_position()
		m.break_age = 0.25
		g.hammer_fx._process(0)
		assert(g.hammer_fx.striking_face_screen_position().distance_to(ready_face)<0.1,"Hold the ready pose before winding up")
		m.break_age = m.HammerTiming.BACKSWING_END
		g.hammer_fx._process(0)
		assert(g.hammer_fx.striking_face_screen_position().y<ready_face.y-50,"Pull the head back before striking")
		assert(g.hammer_fx.head_center_screen_position().y<ready_head.y-60,"The whole metal head must visibly lift above the ready pose")
		assert(g.hammer_fx.grip_screen_position().y<grip.y-100,"The arm lifts during the backswing")
		await capture(g,"hammer-backswing")
		var previous_y := -INF
		for swing_time in [m.HammerTiming.WINDUP,1.1,1.3,m.HammerTiming.HIT_AT]:
			m.break_age = swing_time
			g.hammer_fx._process(0)
			var face: Vector2 = g.hammer_fx.striking_face_screen_position()
			assert(g.hammer_fx.body.to_global(g.hammer_fx.GRIP_POINT).distance_to(g.hammer_fx.rig.global_position)<0.001,"The hammer rotates about its grip throughout the swing")
			assert(face.y>=previous_y)
			previous_y = face.y
		assert((g.hammer_fx.rig.global_basis*Vector3.LEFT).normalized().z< -0.85,"The flat end strikes into the card plane")
		m.break_age = m.HammerTiming.HIT_AT-0.12
		await capture(g,"hammer-3d-player")
		for contact_time in [m.HammerTiming.HIT_AT,m.HammerTiming.HIT_AT+0.08]:
			m.break_age = contact_time
			g.hammer_fx._process(0)
			assert(g.hammer_fx.striking_face_screen_position().distance_to(m.CENTER.get_center())<0.1,"The metal end cap must touch the cards, not the handle")
		await capture(g,"hammer-3d-contact")
		m.break_age = 99
		m.side = 1
		m.melds = [{"ids":[15,15],"kind":"set","name":"CHAINGUNNER DUO","points":10}]
		assert(m.break_table(1) and m.hammer_owner==1)
		m.break_age = m.HammerTiming.HIT_AT+0.05
		g.hammer_fx._process(0)
		assert(g.hammer_fx.striking_face_screen_position().distance_to(m.CENTER.get_center())<0.1,"CPU impact must align too")
		await capture(g,"hammer-3d-cpu")
	space(g,m,false)
	m.run.enabled = false
	print("PASS: Space reveals Jokers and hammer, hammer cost/once-per-round/turn rules, CPU pause/resume, focus recovery and player/CPU 3D hits")
	quit()
