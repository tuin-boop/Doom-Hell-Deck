extends SceneTree
const Game = preload("res://scripts/main.gd")
func _initialize() -> void:
	assert("--balance-test" in OS.get_cmdline_user_args())
	run.call_deferred()
func run() -> void:
	var g = Game.new()
	root.add_child(g)
	root.warp_mouse(Vector2(1420,920))
	g.frontend.started = false
	g.frontend.at_home = true
	g.modal = "home"
	await process_frame
	if "--visual-test" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://captures/main-menu.png")
	g.modal_click(Vector2(200,430))
	assert(g.modal=="decks")
	g.deck_manager_click(Vector2(700,170))
	assert(g.modal=="collection")
	g.close_collection()
	assert(g.modal=="decks")
	g.deck_manager_click(Vector2(1150,800))
	assert(g.modal=="home")
	g.modal_click(Vector2(200,510))
	assert(g.modal=="commanders")
	g.modal_click(Vector2(700,680))
	assert(g.modal=="home" and g.commander_selected)
	g.modal_click(Vector2(200,595))
	assert(g.modal=="options")
	g.modal_click(Vector2(530,410))
	assert(is_equal_approx(g.master_volume,0.7))
	g.modal_click(Vector2(610,410))
	assert(is_equal_approx(g.master_volume,0.8))
	var old_view: bool = g.cinematic_enabled
	g.modal_click(Vector2(200,490))
	assert(g.cinematic_enabled!=old_view)
	await process_frame
	if "--visual-test" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://captures/options-menu.png")
	g.modal_click(Vector2(200,730))
	g.modal_click(Vector2(200,350))
	assert(g.frontend.started and not g.frontend.at_home)
	g.battle_tools.pending = true
	g.modal = "mulligan"
	g.frontend.open(g)
	g.modal_click(Vector2(200,350))
	assert(g.modal=="mulligan")
	g.battle_tools.pending = false
	g.modal = ""
	g.player_hp = 17
	var saved_hand: Array = g.hand.duplicate()
	g.frontend.open(g)
	g.modal_click(Vector2(200,350))
	assert(g.player_hp==17 and g.hand==saved_hand and g.modal=="")
	g.frontend.open(g)
	g.modal_click(Vector2(200,680))
	assert(g.modal=="new_match")
	g.modal_click(Vector2(200,585))
	assert(g.modal=="home" and g.player_hp==17)
	g.modal_click(Vector2(200,680))
	g.modal_click(Vector2(200,500))
	assert(g.player_hp==30 and not g.frontend.at_home)
	g.modal = "reward"
	g.frontend.open(g)
	g.frontend.resume(g)
	assert(g.modal=="reward")
	g.busy = true
	g.frontend.open(g)
	assert(g.modal=="reward")
	print("PASS: menu navigation, deck/character routes, options, resume, mulligan/results preservation, new-match confirmation and animation lock")
	g.queue_free()
	await process_frame
	quit()
