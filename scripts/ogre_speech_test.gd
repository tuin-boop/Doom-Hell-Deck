extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var g=load("res://scripts/main.gd").new()
	root.add_child(g)
	g.set_process(false)
	AudioServer.set_bus_mute(0,true)
	var h=g.get_node("TipHead")
	h.set_process(false)
	var s=h.speech
	var m=g.hell_meld
	m.start(g)
	var before: Array=[m.hands.duplicate(true),m.scores.duplicate(),m.turns.duplicate(),m.random.state]
	assert(s.VOICES.size()==11)
	for stream in s.VOICES: assert(stream.get_length()>0 and not stream.loop)
	var long_text: String="These monsters make a named team. ".repeat(25)
	s.present("shuffle-1",long_text,0.12,0,true)
	assert(s.visible>0 and s.visible<s.text.length() and s.player.playing)
	var order: Array=[s.last_voice]
	for i in 10:
		s.continue_chatter()
		assert(not order.has(s.last_voice))
		order.append(s.last_voice)
	var previous: int=s.last_voice
	s.continue_chatter()
	assert(s.last_voice!=previous and order.size()==11)
	assert(s.CHATTER_COOLDOWN_MSEC==180000)
	assert(s.next_voice_at_msec-Time.get_ticks_msec()>179000)
	var clips: int=s.clips_started
	s.present("cooldown-message",long_text,0.2,0,true)
	assert(s.visible>0 and not s.player.playing and s.clips_started==clips)
	var silent_visible: int=s.visible
	s.advance(0.5)
	s.continue_chatter()
	assert(s.visible>silent_visible and not s.player.playing and s.clips_started==clips,"Cooldown must silence chatter, not the typewriter")
	s.next_voice_at_msec=Time.get_ticks_msec()-1
	s.present("cooldown-message",long_text,0.1,0,true)
	assert(not s.player.playing,"Expiry must not start talking halfway through a silent sentence")
	s.present("shuffle-2",long_text,0.12,0,true)
	assert(s.player.playing,"A new message after three minutes can chatter again")
	var second: Array=[s.last_voice]
	for i in 10: s.continue_chatter(); second.append(s.last_voice)
	assert(order!=second,"Each message gets a fresh shuffle")
	assert(s.player.pitch_scale>=1.35 and s.player.pitch_scale<=1.65)
	var visible: int=s.visible
	s.present("shuffle-2",long_text,0,0,true)
	assert(s.visible==visible,"Repainting the same message must not restart it")
	var lines: Array=s.wrapped_lines(g.font,s.text,160,20)
	for line in lines: assert(s.text.substr(line.start,line.text.length())==line.text,"Wrap positions must be based on the complete message")
	# Capture a real continuous sequence, before the muted Master bus.
	var bus:=AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus,"OgreVoiceTest")
	var capture:=AudioEffectCapture.new()
	AudioServer.add_bus_effect(bus,capture)
	s.player.bus="OgreVoiceTest"
	var started: int=s.clips_started
	await create_timer(0.8).timeout
	var frames=capture.get_buffer(capture.get_frames_available())
	var peak:=0.0
	for frame in frames: peak=maxf(peak,maxf(absf(frame.x),absf(frame.y)))
	print("Ogre chatter: clips=",s.clips_started-started," frames=",frames.size()," peak=",peak," driver=",AudioServer.get_driver_name())
	if AudioServer.get_driver_name()!="Dummy":
		assert(s.clips_started>started+1 and peak>0.001,"Finished clips must chain into audible chatter while text remains")
	s.advance(100)
	assert(s.visible==s.text.length() and not s.player.playing)
	s.continue_chatter()
	assert(not s.player.playing,"No chatter after the final character")
	# Ordinary dialogue neither obeys nor consumes the reminder-only cooldown.
	var reminder_deadline: int=s.next_voice_at_msec
	for message_key in ["normal-one","normal-two"]:
		s.present(message_key,long_text,0.2)
		assert(s.player.playing and s.next_voice_at_msec==reminder_deadline)
	s.suspend()
	s.player.bus="Master"
	AudioServer.remove_bus(bus)
	g.modal="home"
	s.next_voice_at_msec=0
	h.showing=true
	h.flyby=false
	h.age=1
	h.visit_serial+=1
	h.tip=long_text
	h._process(0.5)
	assert(s.player.playing and s.visible<s.text.length())
	g.modal="options"
	h._process(0.1)
	assert(not s.active and not s.player.playing)
	g.modal="home"
	h.flyby=true
	h._process(0.1)
	assert(not s.player.playing,"Silent fly-bys have no voice")
	h.flyby=false
	h.showing=false
	s.next_voice_at_msec=0
	assert(h.remind_selection())
	h._process(0.8)
	assert(s.key.begins_with("tip:") and s.visible>0)
	assert(s.message_uses_cooldown and s.player.playing)
	assert(not h.remind_selection(),"Existing selection visit must not restart its sentence")
	reminder_deadline=s.next_voice_at_msec
	h.showing=false
	assert(h.remind_selection())
	h._process(0.8)
	assert(s.visible>0 and not s.player.playing and s.next_voice_at_msec==reminder_deadline)
	h.showing=false
	h.selection_visit=false
	h.wait_time=0
	h.cosmetic_rng.seed=1
	# Force an ordinary random-tip visit while the reminder cooldown is active.
	h.showing=true
	h.flyby=false
	h.tip=h.TIPS[0]
	h.visit_serial+=1
	h._process(0.5)
	assert(s.player.playing and not s.message_uses_cooldown)
	assert(s.next_voice_at_msec==reminder_deadline)
	g.modal="hell_meld"
	m.progression.active=true
	m.progression.preview_pack=0
	m.progression.pack_kind=-1
	h.remind_packs()
	h._process(0.5)
	assert(s.text.contains("Standard, Rare or Legendary") and s.player.playing and s.next_voice_at_msec==reminder_deadline)
	m.guide=true
	h._process(0.1)
	assert(not s.player.playing)
	m.guide=false
	m.progression.active=false
	g.guided_tutorial.progress_path="user://ogre-speech-training.cfg"
	g.guided_tutorial.open(g)
	h._process(0.3)
	var old_key: String=s.key
	assert(old_key.begins_with("lesson:") and s.visible>0)
	assert(s.player.playing and s.next_voice_at_msec==reminder_deadline,"Tutorial messages ignore the reminder cooldown")
	g.guided_tutorial.setup()
	h._process(0.3)
	assert(s.key!=old_key,"Retrying the same chapter restarts its narration")
	g.guided_tutorial.feedback="That's it!"
	h._process(0.3)
	assert(s.key.contains("/feedback:") and s.text=="That's it!")
	g.modal="learning"
	h._process(0.1)
	assert(not s.player.playing)
	assert(before==[m.hands,m.scores,m.turns,m.random.state],"Guide speech must never alter gameplay or gameplay RNG")
	print("PASS: three-minute voice cooldown only for selection reminders; random tips, packs and tutorials speak freely without consuming it; silent typing, no mid-sentence expiry, eleven-clip shuffle, uninterrupted chatter and gameplay isolation")
	g.free()
	quit()
