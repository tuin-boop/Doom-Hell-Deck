extends SceneTree
func _initialize() -> void: run.call_deferred()
func shot(g, name: String) -> void:
	g.screen_theme.update(g,10)
	g.update_menu_blur()
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://captures/between-"+name+".png")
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
	m.banner_age = 99
	m.draw_flights.clear()
	m.round_scores = [115,92]
	m.finish_round(0,"won the round")
	m.result_age = 4
	await shot(g,"1-results")
	# Processing is paused for deterministic captures; clear the result overlay
	# that the normal game tick hides when the next-round screen opens.
	if is_instance_valid(m.result_sprite): m.result_sprite.visible = false
	m.continue_round()
	m.support.draft_age = 5
	await shot(g,"2-free-joker")
	m.support.chosen = m.support.offers[0]
	m.support.finish_pick(m)
	m.progression.pack_age = 5
	await shot(g,"3-shop")
	m.progression.finish(m)
	m.round_intro_age = 5.8
	await shot(g,"4-powers")
	m.round_intro_age = 10.6
	await shot(g,"5-bonus-relic")
	m.run.stage = 2
	m.prepare_reminders()
	m.round_intro_age = 3.3
	await shot(g,"7-first-rare-reminder")
	m.boss = 2
	m.round_number = 3
	m.round_intro_age = -2.5
	await shot(g,"6-boss")
	m.round_intro = false
	m.boss_progress[0].set = true
	await shot(g,"8-boss-checklist")
	m.run.enabled = false
	print("Captured current result, free Joker, shop, power reminders, round bonus/relic and boss announcement screens")
	quit()
