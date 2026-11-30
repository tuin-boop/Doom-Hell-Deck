extends SceneTree

func _initialize() -> void: run.call_deferred()

func click(g, point: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = point
	g.guided_tutorial.handle(g, event)
	event.pressed = false
	g.guided_tutorial.handle(g, event)

func run() -> void:
	var g = load("res://scripts/main.gd").new()
	root.add_child(g)
	g.set_process(false)
	AudioServer.set_bus_mute(0, true)
	var course = g.guided_tutorial
	course.progress_path = "user://tutorial-navigation-audit.cfg"
	g.frontend.open_tutorial(g, 1, false)
	course.jump(0)
	course.tick(30)
	assert(course.index == 0, "Reading pages must never advance automatically")
	click(g, course.NEXT.get_center())
	assert(course.index == 1 and course.completed.has(0))
	course.tick(1)
	click(g, course.NEXT.get_center())
	assert(course.index == 1, "Incomplete exercise must block Next")
	click(g, Vector2(735, 874)) # Skip exercise without marking it completed.
	assert(course.index == 2 and not course.completed.has(1))
	click(g, course.NEXT.get_center())
	assert(course.index == 2)
	course.tick(1)
	click(g, course.HINT.get_center())
	click(g, course.ACTION.get_center())
	assert(course.done)
	click(g, course.NEXT.get_center())
	assert(course.index == 2, "Scoring animation must finish before Next")
	course.tick(2)
	click(g, course.NEXT.get_center())
	assert(course.index == 3 and course.completed.has(2))
	click(g, Vector2(420, 874)) # Back.
	assert(course.index == 2)
	click(g, Vector2(570, 874)) # Try Again.
	assert(not course.done and course.selected.is_empty())
	click(g, Vector2(215, 812)) # Later chapters.
	assert(course.nav_first >= 8)
	click(g, Vector2(95, 812)) # Earlier chapters.
	assert(course.nav_first == 0)
	for lesson in ["gate", "tax", "glutton"]:
		var chapter: int = course.LESSONS.find(course.LESSONS.filter(func(item): return item.id == lesson)[0])
		course.jump(chapter)
		course.tick(1)
		click(g, course.HINT.get_center())
		click(g, course.ACTION.get_center())
		assert(course.done)
		var expected := "type" if lesson == "gate" else "run" if lesson == "tax" else "set"
		assert(course.sandbox.boss_progress[0].get(expected, false), "Boss checklist must actually update")
	course.jump(5)
	var escape := InputEventKey.new()
	escape.pressed = true
	escape.keycode = KEY_ESCAPE
	course.handle(g, escape)
	assert(g.modal == "home")
	g.frontend.open_tutorial(g, 1, false)
	assert(course.index == 5 and course.completed.has(2))
	click(g, Vector2(1290, 48))
	assert(g.modal == "home")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(course.progress_path))
	print("PASS: manual reading pace, disabled Next, skip/back/retry, animation gating, chapter navigation, actual boss checklists, Escape/menu and resume")
	quit()
