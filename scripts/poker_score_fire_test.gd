extends SceneTree
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false)
    AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://adaptive-fire.cfg";p.profile_path="user://adaptive-fire-record.cfg"
    p.enter(g,true,101);p.help_open=false;p.leave_shop();p.travel.reset();p.clear_age=99
    var rng=p.rng.state
    assert(p.fire_threshold(0)==300 and p.points_heat(300,300)==0)
    p.recent_hand_scores[0]=[900,1000,1100,1000,1000,1000,1000,50000]
    assert(p.fire_threshold(0)==1600 and p.fire_threshold(1)==300)
    assert(p.points_heat(1000,1600)==0 and p.points_heat(2400,1600)>0 and p.points_heat(4000,1600)==1)
    p.remember_hand_score(0,1200);assert(p.recent_hand_scores[0].size()==8)
    assert(p.rng.state==rng)
    p.save();var history=p.recent_hand_scores.duplicate(true);assert(p.load_run() and p.recent_hand_scores==history)
    # Old saves have no cosmetic history; accept them with the starting floor.
    var file=ConfigFile.new();file.load(p.path);var state=file.get_value("poker","state");state.erase("recent_hand_scores")
    file.set_value("poker","state",state);file.save(p.path)
    assert(p.load_run() and p.fire_threshold(0)==300)
    p.start_round();p.travel.reset();p.clear_age=99;p.side=0
    p.hands[0]=[]
    for i in 5:p.hands[0].append(p.Rules.card(10+i,1,700+i))
    assert(p.play(0,[0,1,2,3,4]))
    var threshold=p.pending.fire_threshold;assert(threshold==300 and p.pending.result.score>threshold)
    # The current hand does not raise its own threshold while being counted.
    var peak=0.0
    for i in 1400:
        if p.phase!="counting":break
        assert(p.pending.fire_threshold==threshold)
        p.tick(g,1.0/144);peak=maxf(peak,p.score_fire_heat)
    assert(p.phase!="counting" and peak>0.5 and p.recent_hand_scores[0].size()==1)
    assert(p.fire_threshold(0)>300)
    p.side=0;p.clear_age=99
    for i in 600:p.tick(g,1.0/144)
    assert(p.score_fire_heat==0)
    # Large totals alone never create fire.
    p.scores=[1000000,2000000];p.tick(g,1.0/144);assert(p.score_fire_heat==0)
    print("PASS: adaptive per-player fire, median/outlier resistance, floor, strength, frozen threshold, fading, totals ignored, persistence/old saves, no RNG use")
    quit()
