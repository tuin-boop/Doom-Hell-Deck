extends SceneTree
func _initialize() -> void: run.call_deferred()
func click(g,m,p: Vector2) -> void:
 var e:=InputEventMouseButton.new()
 e.pressed=true
 e.button_index=MOUSE_BUTTON_LEFT
 e.position=p
 m.handle(g,e)
func run() -> void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 AudioServer.set_bus_mute(0,true)
 var m=g.hell_meld
 m.start(g)
 g.modal="hell_meld"
 m.support.pending=false
 m.round_intro=false
 m.progression.active=false
 m.draw_flights.clear()
 m.banner_age=99
 m.hands[0]=[8,0,5,1,15]
 m.side=0
 m.sort_age=1
 click(g,m,m.SORT_BUTTON.get_center())
 assert(m.sort_mode=="value")
 assert(m.hand_center(0,10).x-77>290)
 assert(m.CENTER.position.x>290)
 m.sort_age=1
 click(g,m,m.SORT_BUTTON.get_center())
 assert(m.sort_mode=="type")
 click(g,m,Vector2(100,765))
 assert(m.progression.recap_open)
 m.progression.recap_open=false
 m.round_over=true
 m.banner_age=99
 click(g,m,Vector2(765,510))
 assert(m.round_number==2 and not m.round_over and not m.power_panel)
 m.support.pending=false
 m.progression.active=false
 m.round_intro=false
 g.modal="hell_meld"
 g.update_menu_blur()
 assert(not g.menu_blur_open)
 m.guide=true
 g.update_menu_blur()
 assert(g.menu_blur_open)
 m.guide=false
 g.update_menu_blur()
 assert(not g.menu_blur_open)
 print("PASS: new board hit boxes, sorting, run info, direct round continuation, menu blur lifecycle")
 m.run.enabled=false
 quit()
