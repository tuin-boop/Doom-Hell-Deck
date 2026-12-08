extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 g.game_feel.set_process(false)
 AudioServer.set_bus_mute(0,true)
 var index=AudioServer.bus_count
 AudioServer.add_bus()
 AudioServer.set_bus_name(index,"OriginalEffectsTest")
 var capture=AudioEffectCapture.new()
 AudioServer.add_bus_effect(index,capture)
 for voice in g.audio.voices:voice.bus="OriginalEffectsTest"
 var peaks=[]
 for key in ["FX_impact","FX_heavy_impact","FX_arcane_burst","FX_victory","FX_rustle","FX_stone"]:
  for voice in g.audio.voices:voice.stop()
  capture.clear_buffer()
  assert(g.audio.play(key,-12))
  await create_timer(0.13).timeout
  var frames=capture.get_buffer(capture.get_frames_available())
  var peak=0.0
  for value in frames:peak=maxf(peak,maxf(absf(value.x),absf(value.y)))
  assert(peak>0.005,key+" must produce decoded audio")
  peaks.append(peak)
 var m=g.hell_meld
 m.start(g)
 g.frontend.at_home=false
 g.modal="hell_meld"
 m.support.pending=false
 m.support.slots=[[],[]]
 m.progression.active=false
 m.round_intro=false
 m.draw_flights.clear()
 m.flights.clear()
 m.melds.clear()
 m.hands[0]=[0,1,2,5,8]
 m.side=0
 m.modifier=-1
 m.relic=-1
 m.passive_joker=[-1,-1]
 assert(m.play(0,[0,1,2,3,4],-1))
 m.flights.clear()
 m.banner_age=1.5
 m.announcement.gibs=true
 m.cpu_wait=999
 m.sort_age=10
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://captures/original-runes-gems.png")
 m.run.enabled=false
 print("PASS: six original cues produce decoded native audio; original rune and gemstone scoring effects render; peaks="+str(peaks))
 quit()
