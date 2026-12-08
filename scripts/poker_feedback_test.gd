extends SceneTree
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false)
    AudioServer.set_bus_mute(0,true)
    var p=g.poker
    p.path="user://feedback-test.cfg";p.profile_path="user://feedback-record.cfg"
    p.enter(g,true,8);p.help_open=false;p.leave_shop()
    assert(p.plays==[0,0] and p.discards==[4,4])
    assert(p.plays_left(0)==4 and p.discards_left(0)==4)
    p.side=0
    for action in 4:
        assert(p.discard(0,[0]))
        assert(p.plays==[0,0] and p.discards_left(0)==3-action)
    assert(not p.discard(0,[0]))
    p.jokers[1]=[20];p.start_round();assert(p.discards==[4,5])
    # Each table landing queues exactly one distinct card cue at its arrival.
    for count in [2,5]:
        p.start_round();p.side=0;p.sound_cues.clear()
        var rng=p.rng.state
        var indices=[]
        for i in count:indices.append(i)
        assert(p.play(0,indices))
        var drops=p.sound_cues.filter(func(c):return c.key=="BL_card1")
        assert(drops.size()==count)
        for i in count:assert(is_equal_approx(drops[i].at-p.sound_age,p.DROP_TRAVEL+i*p.DROP_INTERVAL))
        p.finish_count();p.clear_age=99
    # An old active round receives its fourth base discard once, not on every resume.
    p.discards=[1,2];p.save()
    var file=ConfigFile.new();assert(file.load(p.path)==OK)
    var data=file.get_value("poker","state");data.erase("discard_rules")
    file.set_value("poker","state",data);file.save(p.path)
    assert(p.load_run() and p.discards==[2,3])
    p.save();assert(p.load_run() and p.discards==[2,3])
    # Round-end presentation is automatic and income is banked only once.
    p.scores=[300,200];p.used=[[],[]];p.boss_id=-1;p.wins=[0,0];p.money=[10,10]
    p.plays=[4,4];p.settle_round()
    assert(p.phase=="round_result" and p.is_shuffling())
    var wallet=p.money.duplicate();var state=p.rng.state
    assert(p.sound_cues.size()==8)
    for i in 260:p.tick(g,0.02)
    assert(not p.is_shuffling() and p.money==wallet and p.rng.state==state)
    assert(p.View.shown_income(p,0)==p.result.income[0])
    p.advance(g);assert(p.plays_left(0)==4 and p.discards_left(0)==4)
    p.leave_shop();assert(p.plays==[0,0] and p.discards[0]==4)
    print("PASS: four plays/four discards, Joker bonus, one-time save migration, 2/5 staggered landing cues, automatic shuffle and coin payout without duplicate income or gameplay RNG changes")
    quit()
