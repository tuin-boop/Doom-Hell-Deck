extends Node2D
# A separate viewport keeps the real 3D model above the 2D table.
var game
var clock: float:
	get: return game.clock if game!=null else 0.0
var view: SubViewport
var pivot: Node3D
var age := 0.0
var wait_time := 14.0
var showing := false
var tip_index := 0
var tip := ""
var flyby := false
var selection_visit := false
var pack_visit := false
var cosmetic_rng := RandomNumberGenerator.new()
var tip_order: Array = []
var coach_age := 0.0
var coach_nod_age := 99.0
var coach_step := ""
var speech=preload("res://scripts/ogre_speech.gd").new()
var visit_serial := 0
const Defeat=preload("res://scripts/poker_defeat.gd")
var defeat_showing := false
const TIPS := ["Four different monsters of one rank make Equal Footing: 30 base points.", "Add a third Medusa to Stone Guard for Gorgon Court: 50 base points.", "Last Draw keeps your final turn open so you can play one last combo.", "Two Dryads and one Purple Worm form Roots and Ruin.", "Select unwanted cards and use Discard to replace them without ending your turn.", "You and CPU each get two discard actions per round.", "Extensions earn half the base increase, with all bonuses at full strength.", "Your boss checklist and the CPU checklist are separate.", "Boss objectives need new combos on a clear table. Extensions only earn points.", "Each missing boss goal costs part of your round score, up to 30%.", "Two Purple Worms and a Dryad form Deep Roots.", "A Golden card adds 4 points when played.", "Amethyst cards reward starting a fresh combo.", "Prismatic cards can help complete a Flush.", "Hover a special card: its effect only changes that copy.", "A cursed card only loses part of the base score, not your Joker bonus.", "Leech-marked cards give your opponent 4 points when played.", "Special cards stay rare, even deep into a run.", "Sort by value to spot Marches.", "Sort by monster family to spot Flushes.", "Keep all table cards and add cards to make any stronger combo, even a different category.", "Draw/Pass refills to three when your hand is low.", "Hover a Joker to read its exact effect.", "Save chips for a pack or an upgrade.", "Check the table before starting a new combo.", "A small extension can keep your options open.", "The Field Guide shows combination examples.", "A good Joker can reward a modest play.", "Check the boss advice before you commit.", "Complete every boss objective before round end to protect your score.", "Try Value, Suit and Monster sorting when a hand looks awkward.", "Matching monster families can reveal a Flush.", "Consecutive values can reveal a March.", "Look for duplicate monsters as well as values.", "Named teams use particular monsters. Check the guide.", "Chips and scoring points are separate.", "Unused shop chips carry over.", "Rerolling gets more expensive within the same shop.", "Full Joker slots? A Joker pack can offer a trade.", "Trading a Joker loses its old progress.", "Repeat an edition to strengthen it up to level four.", "Repeat edition upgrades have diminishing returns.", "A different edition replaces the old one at level one.", "Preview a Joker upgrade before confirming it.", "Your Joker keeps its normal ability when upgraded.", "The CPU can strengthen its Jokers too.", "Hold Space to see your Jokers and hammer. Click the hammer to clear the table.", "Hover the CPU Jokers tab to inspect its build.", "Drawing clears the table for the next player.", "You may Draw/Pass even when you have a legal play.", "Draw/Pass still draws one card if you already have three.", "The refill can only draw cards left in the deck.", "An extra-draw Joker adds to the normal refill.", "Choose upgrades that fit the combos you play often.", "A versatile hand gives you more ways to extend.", "Sometimes a cheap combo is the right play.", "Watch the round score as well as your run score.", "Your last turn is marked in the sidebar.", "The shop has separate Jokers and Packs tabs.", "Each pack type can be purchased once per shop.", "Skipping a pack does not refund its price.", "You can return to pack choices before making a trade.", "Sort your cards before deciding the hand is hopeless.", "An extension only needs the cards you add to be legal together with the table.", "You do not need to match the opponent's exact monsters for every combo.", "Read your Joker's trigger: having it equipped is only the start.", "Balatro music plays automatically while you play.", "Soundtrack volume is separate from Master Volume."]

func _ready() -> void:
	name="TipHead"
	cosmetic_rng.randomize()
	add_child(speech)
	z_index=95
	view=SubViewport.new()
	view.size=Vector2i(192,192)
	view.transparent_bg=true
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(view)
	pivot=Node3D.new()
	view.add_child(pivot)
	var model=load("res://assets/models/ogre-guide.glb").instantiate()
	pivot.add_child(model)
	# Fit the portrait around the rotation pivot so every entrance and nod stays centered.
	var bounds:=model_bounds(model,Transform3D.IDENTITY)
	var fit: float=3.0/maxf(bounds.size.x,maxf(bounds.size.y,bounds.size.z))
	model.scale=Vector3.ONE*fit
	model.position=-bounds.get_center()*fit
	prepare_materials(model)
	var camera:=Camera3D.new()
	camera.position=Vector3(0,0,7)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=3.8
	view.add_child(camera)
	var light:=DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-25,-30,0)
	light.light_energy=1.8
	view.add_child(light)
	var environment:=WorldEnvironment.new()
	environment.environment=Environment.new()
	environment.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color=Color.WHITE
	environment.environment.ambient_light_energy=0.65
	view.add_child(environment)

func allowed() -> bool:
	if game.modal=="home": return game.frontend.hub=="monster" and not game.frontend.scores_open and not game.frontend.restart_confirm
	if game.modal!="hell_meld": return false
	var m=game.hell_meld
	if m.progression.active:
		return pack_visit and m.progression.preview_pack>=0 and m.progression.pack_kind<0 and not m.guide
	return not (m.progression.active or m.round_intro or m.round_over or m.power_panel or m.guide or not m.selection_check.is_empty() or m.support.pending or m.support.library or m.dragging or m.tools_visible())

func remind_selection() -> bool:
	# Reuse this head and its entrance, never stack visits or restart one already flying.
	if showing or not allowed(): return false
	showing=true
	age=0
	flyby=false
	selection_visit=true
	pack_visit=false
	tip="Right-click to check your selected cards and see their points."
	visit_serial+=1
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	queue_redraw()
	return true

func remind_packs() -> void:
	showing=true
	age=0
	flyby=false
	selection_visit=false
	pack_visit=true
	tip="Pick a tier above: Standard, Rare or Legendary. Then Buy & Open."
	visit_serial+=1
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	queue_redraw()

func _process(delta: float) -> void:
	speech.set_muted(current_voice_muted())
	if game.modal=="poker":
		if Defeat.visible(game,game.poker):
			if not defeat_showing:
				defeat_showing=true
				visit_serial+=1
				coach_age=0
				game.audio.play("FX_victory" if Defeat.won(game.poker) else "FX_heavy_impact",-14)
			coach_age+=delta
			speech.present("defeat:"+str(visit_serial),Defeat.remark(game.poker),delta,0.65)
			var talking=speech.visible>0 and speech.visible<speech.text.length()
			pivot.rotation=Vector3(0.13+sin(coach_age*2)*0.04,sin(coach_age*1.8)*0.22,sin(coach_age*(22 if talking else 2))*0.025)
			view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		elif game.poker.guide_allowed():
			var info=game.poker.guide_info()
			speech.present("poker:"+info.key,info.text,delta,0.0 if info.key.begins_with("selection:") else 0.25)
			coach_age+=delta
			pivot.rotation=Vector3(0.18+sin(coach_age*1.4)*0.025,sin(coach_age*0.8)*0.18,sin(coach_age*1.2)*0.025)
			view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		else:
			speech.suspend()
			view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		if game.poker.phase!="game_over" and not Defeat.won(game.poker):defeat_showing=false
		queue_redraw()
		return
	defeat_showing=false
	if pack_visit and (game.modal!="hell_meld" or not game.hell_meld.progression.active or game.hell_meld.progression.preview_pack<0):
		pack_visit=false
		showing=false
		wait_time=14.0
	if game.modal=="guided_tutorial":
		coach_age+=delta
		coach_nod_age+=delta
		var course=game.guided_tutorial
		var message: String=course.feedback if course.feedback!="" else course.LESSONS[course.index].body
		speech.present(tutorial_key(course),message,delta,0.12)
		var step: String=str([course.index,course.done])
		if step!=coach_step:
			coach_step=step
			if course.done and course.LESSONS[course.index].kind!="info": coach_nod_age=0
		var nod: float=sin(coach_nod_age*TAU*2)*0.10*maxf(0,1-coach_nod_age/0.8)
		pivot.rotation=Vector3(0.18+sin(coach_age*1.4)*0.025+nod,sin(coach_age*0.8)*0.18,sin(coach_age*1.2)*0.025)
		view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		queue_redraw()
		return
	if not allowed():
		speech.suspend()
		view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		queue_redraw()
		return
	if not showing:
		wait_time-=delta
		if wait_time<=0:
			showing=true
			selection_visit=false
			pack_visit=false
			age=0
			flyby=cosmetic_rng.randf()<0.35
			if not flyby:
				visit_serial+=1
				if tip_order.is_empty():
					tip_order=range(TIPS.size())
					for i in range(tip_order.size()-1,0,-1):
						var j:=cosmetic_rng.randi_range(0,i)
						var saved=tip_order[i]; tip_order[i]=tip_order[j]; tip_order[j]=saved
				tip=TIPS[tip_order.pop_back()]
				tip_index+=1
			view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	else:
		view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		age+=delta
		pivot.rotation=Vector3(sin(age*2)*0.15,sin(age*1.5)*0.55,sin(age*2.2)*0.24) if flyby else Vector3(0.22+sin(age*1.4)*0.04,sin(age*0.9)*0.24,cos(age*1.1)*0.04)
		if age>(5.0 if flyby else 8.0):
			showing=false
			wait_time=cosmetic_rng.randf_range(28,44)
			view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	if showing and not flyby:
		speech.present("tip:"+str(visit_serial),tip,delta,0.65 if selection_visit else 0.35,selection_visit)
	else: speech.suspend()
	queue_redraw()

func tutorial_key(course) -> String:
	return "lesson:"+str(course.speech_revision)+("/feedback:"+course.feedback if course.feedback!="" else "/body")

func draw_tutorial_text(g, value: String, position: Vector2, width: float, size: int, color: Color, feedback := false) -> void:
	var course=game.guided_tutorial
	var active_feedback: bool=course.feedback!=""
	var count: int=speech.count_for(tutorial_key(course),value) if feedback==active_feedback else speech.canonical(value).length()
	var lines: Array=speech.wrapped_lines(g.font,value,width,size)
	for row in lines.size():
		var line: Dictionary=lines[row]
		preload("res://scripts/hellatro_ui.gd").text(g,position+Vector2(0,row*(size+6)),str(line.text).left(maxi(0,count-int(line.start))),size,color)

func _draw() -> void:
	if game.modal=="poker":
		if Defeat.visible(game,game.poker):draw_poker_defeat()
		elif game.poker.guide_allowed():draw_poker_guide()
		return
	if game.modal=="guided_tutorial":
		var center:=Vector2(1080,44+sin(coach_age*1.5)*2)
		draw_texture_rect(view.get_texture(),Rect2(center-Vector2(47,47),Vector2(94,94)),false)
		draw_string(game.font,Vector2(919,53),"YOUR GUIDE",HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color("f5f2e9"))
		return
	if not showing or not allowed(): return
	var home: bool=game.modal=="home"
	if flyby:
		var t: float=clampf(age/5.0,0,1)
		var center:=Vector2(lerpf(-90,1530,t),(210 if home else 350)+sin(t*TAU)*55)
		var scale: float=0.85+sin(t*PI)*0.18
		draw_texture_rect(view.get_texture(),Rect2(center-Vector2(56,56)*scale,Vector2(112,112)*scale),false)
		return
	var fade: float=minf(clampf(age/0.6,0,1),clampf((8-age)/0.6,0,1))
	var center:=Vector2(1335,465) if pack_visit and not home else Vector2(1340,615) if not home else Vector2(1200,210)
	center+=Vector2(sin(age*1.2)*14,cos(age*1.6)*17)
	if selection_visit and not home:
		var progress: float=clampf(age/0.85,0,1)
		var eased: float=1-pow(1-progress,3)
		center=Vector2(1570,390).lerp(Vector2(1335,655),eased)+Vector2(0,-sin(progress*PI)*60)
		center+=Vector2(sin(age*1.2)*7,cos(age*1.6)*7)*eased
		if age>7.4: center.x+=120*(1-fade)
	else: center.x+=120*(1-fade)
	draw_texture_rect(view.get_texture(),Rect2(center-Vector2(62,62),Vector2(124,124)),false,Color(1,1,1,fade))
	# Borderless white captions float directly beneath the head.
	var width: float=160.0 if not home else 260.0
	var font_size: int=game.readable_size(18)
	var lines: Array=speech.wrapped_lines(game.font,tip,width,font_size)
	var visible: int=speech.count_for("tip:"+str(visit_serial),tip)
	var text_center: float=clampf(center.x,width/2+12,1440-width/2-12)
	for row in lines.size():
		var full: String=lines[row].text
		var revealed: String=full.left(maxi(0,visible-int(lines[row].start)))
		var x: float=text_center-game.font.get_string_size(full,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x/2
		var origin:=Vector2(x,center.y+67+row*(font_size+4))
		draw_string(game.font,origin+Vector2(1,2),revealed,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color(0,0,0,fade*0.7))
		draw_string(game.font,origin,revealed,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color(1,1,1,fade))

func voice_button() -> Rect2:
	var box=game.poker.View.guide_box(game.poker)
	return Rect2(box.position+Vector2(box.size.x-35,12),Vector2(26,26))

func current_voice_muted() -> bool:
	return false if Defeat.visible(game,game.poker) else game.ogre_voice_muted

func _input(event: InputEvent) -> void:
	if game.modal!="poker" or not game.poker.guide_allowed():return
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if voice_button().has_point(game.make_input_local(event).position):
			game.ogre_voice_muted=not game.ogre_voice_muted
			speech.set_muted(current_voice_muted())
			game.save_view_setting()
			game.audio.play("BL_button",-24)
			get_viewport().set_input_as_handled()
			queue_redraw()

func draw_poker_defeat() -> void:
	var enter=smoothstep(0,0.7,coach_age)
	var center=Vector2(220,650).lerp(Vector2(525,650),enter)
	draw_texture_rect(view.get_texture(),Rect2(center-Vector2(105,105),Vector2(210,210)),false,Color(1,1,1,enter))
	var value=Defeat.remark(game.poker)
	var rows=speech.wrapped_lines(game.font,value,640,26)
	var count=speech.count_for("defeat:"+str(visit_serial),value)
	for row in rows.size():
		var line=rows[row]
		var point=Vector2(680,601+row*34)
		draw_string(game.font,point,str(line.text).left(maxi(0,count-int(line.start))),HORIZONTAL_ALIGNMENT_LEFT,-1,26,Color("f1eddf"))

func draw_poker_guide() -> void:
	var p=game.poker
	var box=p.View.guide_box(p)
	var shop=p.phase=="shop"
	preload("res://scripts/hellatro_ui.gd").panel(self,box,Color("172e2d"),Color("668775"))
	var compact=box.size.x<280
	var head_size=72.0 if shop and not compact else 48.0
	var head=Rect2(box.position+Vector2(12,5),Vector2.ONE*head_size)
	draw_texture_rect(view.get_texture(),head,false)
	draw_string(game.font,box.position+Vector2(head_size+20,39),"OGRE'S ADVICE" if shop and not compact else "OGRE TIPS",HORIZONTAL_ALIGNMENT_LEFT,-1,18 if shop and not compact else 15,Color("edcc88"))
	var button=voice_button()
	var color=Color("ef977e") if game.ogre_voice_muted else Color("6cdbec")
	draw_rect(button,Color("243f3d"))
	draw_rect(button,color,false,1)
	var at=button.position+Vector2(5,8)
	draw_rect(Rect2(at,Vector2(5,9)),color)
	draw_colored_polygon(PackedVector2Array([at+Vector2(4,1),at+Vector2(10,-3),at+Vector2(10,12),at+Vector2(4,8)]),color)
	if game.ogre_voice_muted:draw_line(button.position+Vector2(4,22),button.position+Vector2(22,4),color,2)
	else:draw_arc(at+Vector2(9,4),7,-1,1,10,color,1.5)
	game.ui_help.offer(button,"UNMUTE OGRE VOICE" if game.ogre_voice_muted else "MUTE OGRE VOICE","Toggle only the Ogre's gibberish voice. Written tips, music and scoring sounds stay on. This choice is remembered.")
	var info=p.guide_info()
	var size=17 if shop and not compact else 16
	var width=box.size.x-28
	var rows=speech.wrapped_lines(game.font,info.text,width,size)
	var count=speech.count_for("poker:"+info.key,info.text)
	for row in rows.size():
		var line=rows[row]
		var point=box.position+Vector2(14,head_size+24+row*(size+5))
		draw_string(game.font,point,str(line.text).left(maxi(0,count-int(line.start))),HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("f1eddf"))

func prepare_materials(node: Node) -> void:
	if node is MeshInstance3D:
		for surface in node.mesh.get_surface_count():
			var source: Material=node.get_active_material(surface)
			if source is BaseMaterial3D:
				var material: BaseMaterial3D=source.duplicate()
				# The source portrait already contains its shading. Preserve it at every angle.
				material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
				material.metallic=0.0
				node.set_surface_override_material(surface,material)
	for child in node.get_children(): prepare_materials(child)

func model_bounds(node: Node, parent_transform: Transform3D) -> AABB:
	var transform: Transform3D=parent_transform*node.transform if node is Node3D else parent_transform
	var bounds:=AABB()
	if node is MeshInstance3D: bounds=transform*node.get_aabb()
	for child in node.get_children():
		var child_bounds:=model_bounds(child,transform)
		if child_bounds.size!=Vector3.ZERO:
			bounds=child_bounds if bounds.size==Vector3.ZERO else bounds.merge(child_bounds)
	return bounds
