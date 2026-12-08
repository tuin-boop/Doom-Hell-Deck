extends SceneTree
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false)
    g.royal_card_art="--tuin" in OS.get_cmdline_user_args();g.apply_options()
    AudioServer.set_bus_mute(0,true)
    var p=g.poker
    p.path="user://travel-test.cfg";p.profile_path="user://travel-record.cfg"
    p.enter(g,true,101);p.help_open=false;p.leave_shop();p.side=0
    assert(p.travel.visible_count(p,0)==0 and p.travel.pile_count(p,0)==52)
    p.tick(g,1)
    assert(p.can_act() and p.travel.visible_count(p,0)==8 and p.travel.pile_count(p,0)==44)
    var discarded=[]
    p.selected=[0,3,6];p.hand_motion.tick(p,1)
    for i in p.selected:discarded.append(p.hands[0][i].uid)
    var score=p.scores.duplicate();var money=p.money.duplicate();var plays=p.plays.duplicate()
    p.sound_cues.clear()
    assert(p.discard(0,[0,3,6]))
    assert(p.travel.outgoing.size()==3 and p.travel.visible_count(p,0)==5)
    assert(p.travel.pile_count(p,0)==44 and p.piles[0].size()==41)
    assert(p.discards[0]==3 and p.scores==score and p.money==money and p.plays==plays)
    assert(not p.can_act())
    for c in p.hands[0]:assert(c.uid not in discarded)
    assert(p.sound_cues.filter(func(c):return c.key=="BL_cardSlide1").size()==3)
    assert(p.sound_cues.filter(func(c):return c.key=="BL_card3").size()==3)
    p.paused=true;var age=p.travel.outgoing[0].age;p.tick(g,0.2)
    assert(p.travel.outgoing[0].age==age);p.paused=false
    var rng=p.rng.state
    p.tick(g,0.7)
    assert(p.travel.outgoing.is_empty() and p.travel.visible_count(p,0)>5 and p.travel.visible_count(p,0)<8)
    p.tick(g,0.4)
    assert(p.can_act() and p.travel.visible_count(p,0)==8 and p.rng.state==rng)
    assert(p.scores==score and p.money==money and p.plays==plays)
    # Resume in mid-discard: only presentation is skipped, never the committed use.
    assert(p.discard(0,[0,2]));var hand=p.hands[0].duplicate(true)
    p.save();assert(p.load_run())
    assert(not p.travel.busy() and p.hands[0]==hand and p.discards[0]==2)
    assert(p.play(0,[0,1,2,3,4]))
    var committed=p.scores.duplicate();rng=p.rng.state
    assert(p.pending.origins.size()==5 and p.pending.origin_angles.size()==5)
    assert(p.travel.visible_count(p,0)==3)
    for i in 40:p.travel.tick(p,0.04)
    assert(p.travel.visible_count(p,0)==8 and p.rng.state==rng and p.scores==committed)
    for kind in 9:
        assert(p.Rules.evaluate(p.View.hand_example(kind)).kind==kind)
    print("PASS: discard trajectories and staggered deal schedule, visible hand/deck counts, per-card cues, pause, save/resume, five-card launch origins, no duplicate score/cost or RNG use, all nine guide examples")
    quit()
