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
	m.round_over = false
	m.round_intro = false
	m.boss = -1
	m.seen_reminders.clear()
	m.prepare_reminders()
	assert(m.intro_cards==["match"])
	m.start_round_intro()
	assert(m.intro_cards.is_empty() and m.round_intro_age==6.6)
	m.run.stage = 2
	m.prepare_reminders()
	assert(m.intro_cards==["rare"])
	m.prepare_reminders()
	assert(m.intro_cards.is_empty())
	var restored = load("res://scripts/hell_meld.gd").new()
	m.run.restore(restored,m.run.snapshot(m,m.run.MELD_KEYS),m.run.MELD_KEYS)
	assert(restored.seen_reminders==m.seen_reminders)
	var rng_state: int = m.random.state
	m.round_intro = false
	m.support.pending = true
	g.screen_theme.update(g,10)
	var first: int = g.screen_theme.palette
	assert(g.screen_theme.key.begins_with("joker/"))
	g.update_menu_blur()
	assert(not g.menu_blur_open,"Joker intermission must keep the live background")
	m.support.pending = false
	m.progression.active = true
	g.screen_theme.update(g,10)
	assert(first!=g.screen_theme.palette)
	m.progression.active = false
	m.round_intro = true
	m.round_intro_age = 9
	g.screen_theme.update(g,10)
	assert(g.screen_theme.key.begins_with("reveal/"))
	m.round_intro = false
	g.screen_theme.update(g,10)
	assert(g.screen_theme.key=="play")
	assert(g.screen_theme.colors[0].is_equal_approx(g.screen_theme.GREEN[0]))
	assert(m.random.state==rng_state,"Visual colors must not change game randomness")
	m.run.enabled = false
	print("PASS: reminders only on new bonus / first stage 2, saved reminder flags, rotating intermission colors, live background, green play and independent RNG")
	quit()
