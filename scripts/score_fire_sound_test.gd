extends SceneTree
func _initialize()->void:run.call_deferred()
func run()->void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.hide()
 g.set_process(false)
 g.game_feel.set_process(false)
 AudioServer.set_bus_mute(0,true)
 var m=g.hell_meld
 m.start(g)
 g.modal="hell_meld"
 m.guide=false
 m.round_intro=false
 m.support.pending=false
 m.support.library=false
 m.progression.active=false
 var fx=g.game_feel
 var audio=g.audio
 assert(audio.fire_voices.size()==3)
 for name in ["ambientFire1","ambientFire2","ambientFire3"]:
  var stream:AudioStreamOggVorbis=audio.sounds["BL_"+name]
  assert(stream.loop and stream.get_length()>0)
 var rng=m.random.state
 var before:Dictionary=m.run.snapshot(m,m.run.MELD_KEYS)
 m.announcement={"owner":0,"gain":20,"support_events":[]}
 m.banner_age=1.6
 fx.tick(g,0.2)
 assert(audio.fire_voices.all(func(v):return not v.playing))
 # The first visible flame level gets crackle; the roar joins stronger scores.
 m.announcement.gain=75
 fx.tick(g,0.2)
 assert(audio.fire_voices[1].playing and not audio.fire_voices[0].playing)
 for owner in 2:
  m.announcement={"owner":owner,"gain":250,"support_events":[{"id":0,"amount":40,"total":250}]}
  m.banner_age=1.7+m.JOKER_HIT
  fx.tick(g,0.2)
  assert(audio.fire_voices.all(func(v):return v.playing))
  assert(audio.fire_voices.all(func(v):return v.volume_db>-35))
 # Capture actual decoded audio on a dedicated test bus, before the muted master.
 var bus_index=AudioServer.bus_count
 AudioServer.add_bus()
 AudioServer.set_bus_name(bus_index,"FireTest")
 var capture:=AudioEffectCapture.new()
 AudioServer.add_bus_effect(bus_index,capture)
 for voice in audio.fire_voices:voice.bus="FireTest"
 await create_timer(0.2).timeout
 var frames=capture.get_buffer(capture.get_frames_available())
 var peak:=0.0
 for frame in frames:peak=maxf(peak,maxf(absf(frame.x),absf(frame.y)))
 print("Fire capture: frames=",frames.size()," peak=",peak," driver=",AudioServer.get_driver_name())
 if AudioServer.get_driver_name()!="Dummy":
  assert(frames.size()>0 and peak>0.001,"Fire must produce real non-silent audio")
 else:print("Dummy driver: waveform check is covered by the native WASAPI run")
 # Card/scoring voices cannot steal the continuous fire layers.
 for voice in audio.voices:
  voice.stream=audio.sounds.BL_multhit1
  voice.play()
 assert(audio.fire_voices.all(func(v):return v.playing))
 for modal in ["home","learning","unlock_shop"]:
  g.modal=modal
  fx.tick(g,0.2)
  assert(audio.fire_voices.all(func(v):return not v.playing))
  g.modal="hell_meld"
  fx.tick(g,0.2)
  assert(audio.fire_voices[1].playing)
 m.guide=true
 fx.tick(g,0.2)
 assert(audio.fire_voices.all(func(v):return not v.playing))
 m.guide=false
 fx.tick(g,0.2)
 m.banner_age=m.reveal_duration()+1.1
 fx.tick(g,0.2)
 assert(audio.fire_voices.all(func(v):return not v.playing))
 m.announcement.clear()
 fx.tick(g,0.2)
 assert(audio.fire_voices.all(func(v):return not v.playing))
 for voice in audio.fire_voices:voice.bus="Master"
 AudioServer.remove_bus(bus_index)
 assert(m.random.state==rng)
 for key in ["scores","round_scores","turns","hands","stock","cpu_stock"]:assert(m.get(key)==before[key])
 print("PASS: fire audio driver=",AudioServer.get_driver_name()," peak=",peak,"; three looping layers, flame intensity, both players, independent voices, menus/guide/end cleanup and unchanged gameplay/RNG")
 quit()
