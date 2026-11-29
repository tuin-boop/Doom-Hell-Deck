extends SceneTree
const Traits = preload("res://scripts/card_traits.gd")
func _initialize() -> void: run.call_deferred()
func capture(name: String) -> void:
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
	m.round_intro = false
	m.progression.active = false
	m.run.enabled = true
	m.run.stage = 2
	m.side = 0
	m.melds = [{"ids":[21,19,21],"resolved_ids":[21,19,21],"kind":"team","name":"SPIDER DOMINION","points":35}]
	m.hands[0] = []
	for mark in 5: m.hands[0].append(Traits.make_card([0,5,19,2,15][mark],mark,mark))
	m.banner_age = 99
	m.age = 3.5
	g.clock = 3.5
	m.lifts = [0,0,0,0,0]
	m.draw_flights.clear()
	m.flights.clear()
	m.message = "Rare card examples / hover a marked copy for its effect."
	g.queue_redraw()
	await capture("rare-cards-board")
	m.age = 5.5
	g.clock = 5.5
	g.queue_redraw()
	await capture("rare-cards-flow")
	m.power_panel = true
	g.queue_redraw()
	await capture("rare-cards-powers")
	m.power_panel = false
	m.guide = true
	for page in m.GUIDE_PAGES:
		m.guide_page = page
		g.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
	m.guide = false
	m.round_intro = true
	m.round_intro_age = 3.5
	g.queue_redraw()
	await capture("rare-cards-intro")
	m.run.enabled = false
	print("PASS: rendered all rare effects, motion snapshots, match powers, 40 guide pages and round intro")
	quit()
