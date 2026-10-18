extends RefCounted

var at_home := false
var started := false
var return_modal := ""

func open(g) -> void:
	if g.busy: return
	return_modal = g.modal
	g.cancel_drag()
	g.hero_power.armed = false
	g.selected = -1
	at_home = true
	g.modal = "home"

func resume(g) -> void:
	at_home = false
	g.modal = return_modal

func start(g) -> void:
	if not g.commander_selected:
		g.initial_commander_choice = true
		g.open_commanders()
	else:
		g.new_battle()

func handle(g,event: InputEvent) -> bool:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		if g.modal in ["options","new_match"]:
			g.modal = "home"
			return true
		if g.modal=="home":
			if started: resume(g)
			return true
		if g.modal in ["","reward","defeat","draw"]:
			open(g)
			return true
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if g.modal in ["","reward","defeat","draw","mulligan"] and g.MENU_BUTTON.has_point(event.position):
			open(g)
			return true
	return false

func draw(g) -> void:
	g.draw_rect(Rect2(0,0,1440,940),Color(0.01,0.005,0.008,0.62))
	g.label_at(Vector2(130,180),"DOOM",92,g.ORANGE)
	g.label_at(Vector2(138,233),"HELL DECK",42,g.INK)
	g.label_at(Vector2(140,272),"BUILD YOUR LEGION. CLAIM THE TABLE.",20,g.MUTED)
	if g.modal=="options":
		g.label_at(Vector2(140,355),"OPTIONS",34,g.ORANGE)
		g.label_at(Vector2(140,425),"MASTER VOLUME   %d%%" % roundi(g.master_volume*100),24,g.INK)
		g.button(Rect2(500,387,65,52),"-")
		g.button(Rect2(580,387,65,52),"+")
		g.button(Rect2(140,465,505,60),"BATTLE VIEW: "+("ON" if g.cinematic_enabled else "OFF"))
		g.button(Rect2(140,545,505,60),"FULLSCREEN: "+("ON" if g.fullscreen else "OFF"))
		g.label_at(Vector2(140,654),"Settings save automatically.",20,g.MUTED)
		g.button(Rect2(140,705,505,60),"BACK")
	elif g.modal=="new_match":
		g.label_at(Vector2(140,370),"START A NEW MATCH?",30,g.ORANGE)
		g.label_at(Vector2(140,425),"Your current match will end without a reward.",22,g.INK)
		g.button(Rect2(140,480,505,60),"START NEW MATCH")
		g.button(Rect2(140,560,505,60),"KEEP CURRENT MATCH")
	else:
		var labels := ["RESUME MATCH" if started else "PLAY", "DECK BUILDER", "CHOOSE CHARACTER", "OPTIONS", "NEW MATCH" if started else "QUIT"]
		for i in labels.size():
			g.button(Rect2(140,325+i*82,505,62),labels[i])
		if started: g.button(Rect2(140,750,505,45),"QUIT")
	g.draw_commander_portrait(Rect2(870,310,320,320),g.chosen_commander,g.ORANGE)
	g.label_at(Vector2(870,675),g.Commanders.entry(g.chosen_commander).name,26,g.INK)
	g.label_at(Vector2(870,725),"ACTIVE DECK",18,g.ORANGE)
	g.label_at(Vector2(870,760),str(g.deck_book.entries[g.deck_book.active].name).left(24),24,g.INK)
	g.label_at(Vector2(140,875),"20 CARDS  /  FOUR LANES  /  ONE SURVIVOR",18,g.MUTED)
	if started:
		g.label_at(Vector2(870,810),"Current match stays in memory.",18,g.MUTED)
		g.label_at(Vector2(870,835),"Quitting ends it; decks stay saved.",18,g.MUTED)

func click(g,pos: Vector2) -> void:
	if g.modal=="options":
		if Rect2(500,387,65,52).has_point(pos): g.master_volume = maxf(0,g.master_volume-0.1)
		elif Rect2(580,387,65,52).has_point(pos): g.master_volume = minf(1,g.master_volume+0.1)
		elif Rect2(140,465,505,60).has_point(pos): g.cinematic_enabled = not g.cinematic_enabled
		elif Rect2(140,545,505,60).has_point(pos): g.fullscreen = not g.fullscreen
		elif Rect2(140,705,505,60).has_point(pos): g.modal = "home"
		else: return
		g.apply_options()
		g.save_view_setting()
		g.audio.play("DSSWTCHN",-20)
		return
	if g.modal=="new_match":
		if Rect2(140,480,505,60).has_point(pos): start(g)
		elif Rect2(140,560,505,60).has_point(pos): g.modal = "home"
		return
	for i in 5:
		if not Rect2(140,325+i*82,505,62).has_point(pos): continue
		g.audio.play("DSSWTCHN",-20)
		match i:
			0:
				if started: resume(g)
				else: start(g)
			1:
				g.modal = "decks"
				g.deleting_deck = -1
				g.deck_message = ""
			2: g.open_commanders()
			3: g.modal = "options"
			4:
				if started: g.modal = "new_match"
				else: g.get_tree().quit()
	if started and Rect2(140,750,505,45).has_point(pos): g.get_tree().quit()
