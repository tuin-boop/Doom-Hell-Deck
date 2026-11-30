extends SceneTree
const Last = preload("res://scripts/last_combo.gd")
func _initialize() -> void: run.call_deferred()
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
	m.support.slots = [[],[]]
	m.progression.active = false
	m.round_intro = false
	m.boss = -1
	m.modifier = -1
	m.relic = -1
	m.passive_joker = [-1,-1]
	m.enhancements.clear()
	assert(m.last_play.is_empty() and not Last.open(g,m))
	for owner in 2:
		m.side = owner
		m.hands[owner] = [19,19]
		m.melds.clear()
		assert(m.play(owner,[0,1],-1))
		assert(m.last_play.owner==owner and m.last_play.ids==[19,19])
		var before: Dictionary = m.last_play.duplicate(true)
		m.hands[1-owner] = [21]
		assert(not m.evaluate(1-owner,[0]).is_empty())
		assert(m.last_play==before,"Previews do not replace the last committed play")
		assert(m.play(1-owner,[0],0))
		assert(m.last_play.name=="MOTHER'S BROOD" and m.last_play.extension)
		assert(m.last_play.ids==[19,19,21] and m.last_play.added==[21])
		assert(m.last_play.previous_points==10 and m.last_play.points==35 and m.last_play.base_gain==12)
		before = m.last_play.duplicate(true)
		m.melds[0].ids.append(0)
		assert(m.last_play==before,"Snapshot must not share live table arrays")
		m.banner_age = 99
		m.side = owner
		m.draw_one(owner)
		assert(m.last_play==before and m.melds.is_empty(),"Draw/Pass keeps the last combo visible")
		var state: Array = [m.hands.duplicate(true),m.turns.duplicate(),m.round_scores.duplicate(),m.side,m.cpu_wait]
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = true
		event.position = Last.RECT.get_center()
		m.support.player_drawer_open=false
		m.support.drawer[0]=0
		m.handle(g,event)
		assert(not m.guide,"Hidden last-combo control cannot open the guide")
		m.support.player_drawer_open=true
		m.support.drawer[0]=1
		m.handle(g,event)
		assert(m.guide and not m.guide_index)
		var page: Dictionary = m.guide_pages()[m.guide_page]
		assert(page.title=="LAST PLAY / MOTHER'S BROOD" and page.ids==[19,19,21])
		assert("COMBO TYPE: MOTHER'S BROOD" in page.classification and "GROUP: NAMED TEAMS" in page.classification)
		assert(("CPU" if 1-owner==1 else "You") in page.rule)
		assert("+12" in page.path and "10 > 35" in page.path)
		m.tick(g,1.0)
		assert(state==[m.hands,m.turns,m.round_scores,m.side,m.cpu_wait],"Inspecting either player's combo pauses play")
		event.position = Vector2(720,220)
		m.handle(g,event)
		assert(m.guide_pages()[m.guide_page].title=="NAMED TEAMS","Classification links to the combo's group")
		event.position = Vector2(720,785)
		m.handle(g,event)
		assert(not m.guide)
		var snapshot: Dictionary = m.run.snapshot(m,m.run.MELD_KEYS)
		m.last_play.clear()
		m.run.restore(m,snapshot,m.run.MELD_KEYS)
		assert(m.last_play==before,"Save/resume preserves the last play")
		m.next_round()
		m.round_intro = false
		assert(m.last_play==before,"Keep the last play across a round transition")
	# Capture an actual CPU play and its inspection page.
	m.support.pending = false
	m.banner_age = 99
	m.round_over = false
	m.finished = false
	m.hands = [[0,2,5],[15,3,15]]
	m.melds.clear()
	m.side = 1
	assert(m.play(1,[0,1,2],-1))
	m.banner_age = 99
	m.flights.clear()
	m.draw_flights.clear()
	if "--capture-last-combo" in OS.get_cmdline_user_args():
		await capture(g,"last-combo-cpu-hud")
		Last.open(g,m)
		await capture(g,"last-combo-cpu-inspect")
	m.run.enabled = false
	print("PASS: both-player last plays, extension snapshot/base/gain, previews isolated, survives clear/round/save, clickable inspection and paused CPU")
	quit()
