extends SceneTree
func _initialize()->void: run.call_deferred()
func run()->void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 g.game_feel.set_process(false)
 AudioServer.set_bus_mute(0,true)
 var m=g.hell_meld
 m.start(g)
 g.modal="hell_meld"
 var s=m.support
 m.announcement.clear()
 m.age=180
 s.pulses=[{3:180.0},{2:179.8}]
 assert(is_equal_approx(s.scoring_pulse(m,0,3),1.0))
 m.age=180.4
 assert(is_equal_approx(s.scoring_pulse(m,0,3),0.5))
 m.age=0
 assert(s.scoring_pulse(m,0,3)==0 and s.scoring_pulse(m,1,2)==0,"Old timestamps must never enlarge cards after a timer reset")
 s.slots=[[3],[2]]
 m.next_round()
 assert(s.pulses==[{},{}],"Both seats clear transient scoring pulses every round")
 assert(s.slots==[[3],[2]],"Owned Jokers persist")
 s.pending=true
 s.offers=[4,3,2]
 s.draft_age=2.1
 m.progression.active=false
 m.round_intro=false
 if DisplayServer.get_name()!="headless":
  for frame in 12:
   g.queue_redraw()
   await process_frame
   await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://captures/joker-round-pulse-fixed.png")
 print("PASS: scoring pulse decay, stale timestamps rejected, both seats reset, owned Jokers preserved, post-round draft renders")
 quit()
