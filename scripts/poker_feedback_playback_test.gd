extends SceneTree
class RecordedAudio extends "res://scripts/game_audio.gd":
    var calls=[]
    func play(key: String,volume: float=-10.0,pitch: float=1.0,distinct: bool=false) -> bool:
        var ok=super.play(key,volume,pitch,distinct)
        calls.append({"key":key,"ok":ok,"distinct":distinct,"volume":volume})
        return ok
func _initialize():run.call_deferred()
func peak(capture):
    var value=0.0
    for frame in capture.get_buffer(capture.get_frames_available()):value=maxf(value,maxf(absf(frame.x),absf(frame.y)))
    return value
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false)
    AudioServer.set_bus_mute(0,true)
    g.music.player.stop()
    var old=g.audio;g.remove_child(old);old.queue_free()
    var sound=RecordedAudio.new();g.add_child(sound);g.audio=sound;sound.load_presentation_sounds()
    var bus=AudioServer.bus_count;AudioServer.add_bus();AudioServer.set_bus_name(bus,"PokerFeedbackPlayback")
    var capture=AudioEffectCapture.new();capture.buffer_length=2.0;AudioServer.add_bus_effect(bus,capture)
    for voice in sound.voices:voice.bus="PokerFeedbackPlayback"
    capture.clear_buffer();sound.play("BL_card1",-19,1,true)
    await create_timer(0.25).timeout
    var quiet=peak(capture)
    capture.clear_buffer();sound.play("BL_card1",-9,1,true)
    await create_timer(0.25).timeout
    var loud=peak(capture)
    assert(quiet>0.001 and loud>quiet*2.7)
    var p=g.poker
    p.path="user://native-feedback.cfg";p.profile_path="user://native-feedback-record.cfg"
    p.enter(g,true,8);p.help_open=false
    for count in [2,5]:
        p.start_round();p.side=0;p.sound_cues.clear();sound.calls.clear();capture.clear_buffer()
        var indices=[]
        for i in count:indices.append(i)
        assert(p.play(0,indices))
        for i in 80:
            p.tick(g,0.01)
            await create_timer(0.01).timeout
        var drops=sound.calls.filter(func(c):return c.key=="BL_card1")
        assert(drops.size()==count)
        assert(drops.all(func(c):return c.ok and c.distinct))
        var mix_peak=peak(capture)
        assert(mix_peak>0.01 and mix_peak<0.98,str(mix_peak))
        print("Native card landing count=",count," decoded peak=",mix_peak)
    p.scores=[300,200];p.used=[[],[]];p.boss_id=-1;p.wins=[0,0];p.settle_round()
    p.shuffle_age=0.75;g.queue_redraw()
    await process_frame;await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://captures/poker-riffle-shuffle.png")
    sound.calls.clear()
    # Finish the shuffle and let the reward count-up emit its coin hits.
    for i in 280:
        p.tick(g,0.01)
        await create_timer(0.001).timeout
    assert(sound.calls.any(func(c):return c.key.begins_with("BL_coin") and c.ok))
    p.advance(g);p.leave_shop();p.side=0;p.hand_motion.sync(p,false,true);g.queue_redraw()
    await process_frame;await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://captures/poker-four-counters.png")
    print("PASS: native Balatro card/coin playback, 2 and 5 distinct landing sounds, audible unclipped mix, stronger card gain ratio=",loud/quiet,"; shuffle and counter captures")
    quit()
