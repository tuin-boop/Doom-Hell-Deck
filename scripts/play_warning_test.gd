extends SceneTree
const Warning = preload("res://scripts/play_warning.gd")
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
	m.draw_flights.clear()
	m.banner_age = 99
	m.side = 0
	m.boss = -1
	m.modifier = -1
	m.relic = -1
	m.hands[0] = [6,19,7,2,6]
	m.melds = [{"ids":[15,2],"name":"COVERING FIRE","kind":"team","points":10}]
	assert(m.evaluate(0,[2,4]).name=="WALKING ARSENAL","Allow stronger cross-family combos")
	assert(m.pattern([15,2,7,6]).name=="WALKING ARSENAL")
	var before: Array = [m.hands.duplicate(true),m.melds.duplicate(true),m.round_scores.duplicate(),m.turns.duplicate()]
	m.selected = [0]
	m.drag_cards = [0]
	m.pressed_card = 0
	m.dragging = true
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = m.CENTER.get_center()
	m.handle(g,release)
	assert(m.play_warning.title=="THE WHOLE TABLE MUST MAKE A COMBO")
	assert("COVERING FIRE" in m.play_warning.body)
	assert(not m.dragging and m.play_warning_age==0)
	assert(before==[m.hands,m.melds,m.round_scores,m.turns],"Failed drag must not consume cards, score or turns")
	assert(Warning.describe(m,0,[3]).title=="THE WHOLE TABLE MUST MAKE A COMBO")
	m.melds = [{"ids":[1,2,5],"kind":"run","name":"DEMON MARCH","points":20}]
	m.hands[0] = [0,0]
	assert(m.evaluate(0,[0]).name=="WALKING ARSENAL")
	m.melds.clear()
	assert(Warning.describe(m,0,[]).title=="SELECT SOME CARDS FIRST")
	assert(Warning.describe(m,0,[0]).title=="ONE CARD NEEDS COMPANY")
	m.hands[0] = [2,8]
	assert(Warning.describe(m,0,[0,1]).title=="THESE CARDS DON'T MAKE A COMBO YET")
	m.hands[0] = [0,0]
	assert(m.play(0,[0,1],-1))
	assert(m.play_warning.is_empty(),"A successful play clears the warning")
	assert(not g.art.textures.get("SOUL",[]).is_empty() and not g.art.textures.get("PSTR",[]).is_empty(),"Use the actual DOOM relic pickup artwork")
	if "--visual-warning" in OS.get_cmdline_user_args():
		m.hands[0] = [6,19,7,2,6]
		m.melds = [{"ids":[15,2],"name":"COVERING FIRE","kind":"team","points":10}]
		m.flights.clear()
		m.banner_age = 99
		m.reject_play(g,[2,4])
		m.play_warning_age = 0.4
		m.selected.clear()
		m.lifts = [0,0,0,0,0]
		g.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://captures/family-lock-warning.png")
		m.play_warning.clear()
		m.round_intro = true
		m.round_intro_age = 10
		m.modifier = 7
		m.relic = 2
		g.screen_theme.update(g,10)
		g.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://captures/doom-bonus-relic-reveal.png")
	m.run.enabled = false
	print("PASS: screenshot hand, universal evolution, rejected drag feedback and state isolation, other rejection reasons, clear on success and genuine relic art")
	quit()
