extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 AudioServer.set_bus_mute(0,true)
 var m=g.hell_meld
 m.start(g)
 g.modal="hell_meld"
 m.support.pending=false
 m.progression.active=false
 m.round_intro=false
 m.banner_age=99
 m.draw_flights.clear()
 m.profile.selected="hellatro"
 var before=[m.hands.duplicate(true),m.stock.duplicate(),m.turns.duplicate(),m.scores.duplicate(),m.side,m.random.state,m.cpu_wait]
 var click:=InputEventMouseButton.new()
 click.button_index=MOUSE_BUTTON_RIGHT
 click.pressed=true
 click.position=m.DRAW_PILE
 m.handle(g,click)
 assert(m.deck_art=="hellatro" and m.selection_check.is_empty())
 m.tick(g,1.0)
 assert(before==[m.hands,m.stock,m.turns,m.scores,m.side,m.random.state,m.cpu_wait],"Art inspection pauses gameplay and does not draw a card")
 if "--art-capture" in OS.get_cmdline_user_args():
  g.queue_redraw()
  await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://captures/deck-art-ogre.png")
 var key:=InputEventKey.new()
 key.keycode=KEY_ESCAPE
 key.pressed=true
 m.handle(g,key)
 assert(m.deck_art=="")
 m.run.enabled=false
 print("PASS: right-click selected card back, paused gameplay, no card draw or RNG change, Escape close")
 quit()
