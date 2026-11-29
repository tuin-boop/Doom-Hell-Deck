extends SceneTree
func _initialize() -> void: run.call_deferred()
func click(g,m) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = Vector2(765,510)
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
	m.round_intro = false
	m.upgrades = [{"run":2},{"type":1}]
	for round_index in 4:
		var before: Array = m.upgrades.duplicate(true)
		m.finish_round(round_index%2,"test")
		assert(not m.finished)
		assert(m.upgrades==before,"Finishing a round must not grant free upgrades")
		m.banner_age = 99
		if m.boss_outro_active():
			var enter := InputEventKey.new()
			enter.pressed = true
			enter.keycode = KEY_ENTER
			m.handle(g,enter)
		click(g,m)
		assert(m.round_number==round_index+2 and not m.round_over)
		assert(not m.power_panel,"Next round must not open a route choice")
		assert(m.hands[0].size()==5 and m.hands[1].size()==5)
		assert(m.boss>=0 if m.round_number in [3,5] else m.boss==-1)
		if m.support.pending:
			m.support.chosen = m.support.offers[0]
			m.support.finish_pick(m)
		assert(m.progression.active,"Continue must reach the normal shop")
		assert(m.progression.funded_round==m.round_number)
		m.progression.active = false
		m.support.pending = false
		m.round_intro = false
	# A pre-removal save on the picker returns to the round result, keeping earned bonuses.
	m.round_over = true
	m.power_panel = true
	m.finished = false
	var snapshot: Dictionary = m.run.snapshot(m,m.run.MELD_KEYS)
	snapshot.upgrade_pending = true
	snapshot.upgrade_offers = ["set","run","team"]
	snapshot.next_route = {"modifier":0,"relic":0}
	var cfg := ConfigFile.new()
	cfg.set_value("run","state",{"version":1,"stage":1,"banked":0,"rng":m.random.state,"meld":snapshot,"support":m.run.snapshot(m.support,m.run.SUPPORT_KEYS),"shop":m.run.snapshot(m.progression,m.run.SHOP_KEYS)})
	m.run.path = "user://removed_routes_test.cfg"
	assert(cfg.save(m.run.path)==OK)
	var restored = load("res://scripts/hell_meld.gd").new()
	restored.run.path = m.run.path
	assert(restored.run.resume(g,restored))
	assert(restored.round_over and not restored.power_panel)
	assert(restored.upgrades==m.upgrades,"Keep bonuses already earned in an existing save")
	assert(not restored.has_method("choose_upgrade") and not restored.has_method("make_routes"))
	assert(not m.guide_pages().any(func(page): return page.title=="ROUTES & MUTATIONS"))
	m.run.enabled = false
	restored.run.enabled = false
	print("PASS: four result-to-shop transitions, no free round upgrades, boss schedule and old route-save recovery")
	quit()
