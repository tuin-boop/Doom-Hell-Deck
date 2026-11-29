extends SceneTree
func _initialize() -> void: run.call_deferred()
func begin(m, indices: Array) -> void:
	m.selected = indices.duplicate()
	m.pressed_card = indices[0]
	m.drag_cards = indices.duplicate()
	m.dragging = true
func release(m,g,pos: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = false
	event.position = pos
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
	m.boss = -1
	m.side = 0
	m.banner_age = 99
	m.draw_flights.clear()
	m.hands[0] = [4,1,4,20,16]
	var original: Array = m.hands[0].duplicate()
	begin(m,[2])
	m.reconcile_drag(true,true)
	assert(m.dragging,"Do not interrupt a held drag")
	release(m,g,Vector2(1380,780))
	assert(not m.dragging and m.pressed_card==-1 and m.hands[0]==original and m.turns[0]==0)
	begin(m,[2])
	m.reconcile_drag(true,false)
	assert(not m.dragging and m.hands[0]==original,"Missing release must safely return the card")
	begin(m,[2])
	g._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(not m.dragging and m.pressed_card==-1 and m.hands[0]==original)
	begin(m,[2])
	m.reconcile_drag(false,true)
	assert(not m.dragging,"Changing menus cancels the drag")
	begin(m,[2])
	m.guide = true
	release(m,g,m.CENTER.get_center())
	assert(not m.dragging and m.turns[0]==0 and m.hands[0]==original)
	m.guide = false
	# A rejected in-table drop also clears the drag and preserves all cards.
	begin(m,[3,4])
	release(m,g,m.CENTER.get_center())
	assert(not m.dragging and m.hands[0]==original and m.turns[0]==0)
	# The new three-card team goes through the real early release handler exactly once.
	begin(m,[0,1,2])
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = false
	event.position = g.get_global_transform_with_canvas()*m.CENTER.get_center()
	g._input(event)
	assert(not m.dragging and m.pressed_card==-1)
	assert(m.melds[0].name=="DEAD MAN'S ESCORT" and m.melds[0].points==35)
	assert(m.hands[0]==[20,16] and m.turns[0]==1)
	g._input(event)
	assert(m.turns[0]==1,"Duplicate releases must not play twice")
	assert(m.flights.all(func(flight): return flight.from.x>=m.CENTER.position.x))
	# Match the screenshot: extend a Lost Soul + Zombieman already on the table.
	m.side = 0
	m.turns = [0,0]
	m.hands[0] = [4,20,16]
	m.melds = [{"ids":[4,1],"kind":"team","name":"COVERING FIRE","points":10}]
	begin(m,[0])
	release(m,g,m.CENTER.get_center())
	assert(not m.dragging and m.melds[0].name=="DEAD MAN'S ESCORT")
	assert(m.melds[0].points==35 and m.announcement.base==12)
	assert(m.hands[0]==[20,16] and m.turns[0]==1)
	m.run.enabled = false
	print("PASS: outside drops, lost releases, focus loss, changed menus, rejected drops, early release delivery and Dead Man's Escort exactly-once play")
	quit()
