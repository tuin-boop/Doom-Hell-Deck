extends SceneTree
func _initialize() -> void: run.call_deferred()
func capture(g,name: String) -> void:
	g.screen_theme.update(g,10)
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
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
	m.draw_flights.clear()
	m.banner_age = 99
	m.side = 0
	m.boss = 2
	m.boss_progress = [{},{}]
	m.boss_fx.clear()
	var state: int = m.random.state
	m.Challenge.record(m,0,"set")
	m.Challenge.record(m,0,"set")
	assert(m.boss_fx.size()==1 and not m.boss_fx[0].finished)
	assert(m.Challenge.penalty_percent(m,0)==20)
	if "--visual-boss" in OS.get_cmdline_user_args(): await capture(g,"boss-tracker-new")
	m.Challenge.record(m,0,"pairs")
	m.Challenge.record(m,0,"type")
	assert(m.boss_fx.size()==3 and m.boss_fx[-1].finished)
	assert(m.Challenge.penalty_percent(m,0)==0)
	assert(m.random.state==state,"Presentation events must not change gameplay randomness")
	m.round_scores = [120,100]
	m.scores = [120,100]
	m.finish_round(0,"test")
	assert(m.boss_outro_active())
	var saved_scores: Array = m.scores.duplicate()
	m.tick(g,0.4)
	assert(m.result_age==0 and m.boss_outro_age>0)
	if "--visual-boss" in OS.get_cmdline_user_args():
		m.boss_outro_age = 2.4
		await capture(g,"boss-ending-cleared")
		m.boss_progress[0].erase("type")
		m.boss_losses[0] = 12
		m.round_scores[0] = 108
		await capture(g,"boss-ending-partial")
		m.boss_progress[0].type = true
		m.boss_losses[0] = 0
		m.round_scores[0] = 120
	var enter := InputEventKey.new()
	enter.pressed = true
	enter.keycode = KEY_ENTER
	m.handle(g,enter)
	assert(not m.boss_outro_active())
	m.tick(g,0.2)
	assert(m.result_age>0 and m.scores==saved_scores,"Ending must not change scores or repeat deductions")
	if "--visual-boss" in OS.get_cmdline_user_args():
		m.round_over = false
		m.round_intro = true
		m.round_intro_age = 10.5
		m.modifier = 0
		m.relic = 1
		await capture(g,"round-reveal-rounded")
	m.run.enabled = false
	print("PASS: boss milestone effects, duplicate suppression, unchanged RNG, skippable ending, paused normal results and unchanged scores")
	quit()
