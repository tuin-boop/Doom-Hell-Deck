extends SceneTree
const Edge=preload("res://scripts/poker_hand_level_edge.gd")
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.enter(g,true,103);p.help_open=false;p.start_round();p.side=0;p.levels[0][1]=7;p.hands[0]=[]
    for i in 5:p.hands[0].append(p.Rules.card([8,8,2,4,6][i],[0,1,2,3,2][i],800+i))
    var expected=p.Scoring.score(p.hands[0],[],p.context(0));assert(p.play(0,[0,1,2,3,4]))
    assert(p.pending.hand_level==7 and p.pending.result.score==expected.score)
    var fingerprint=[p.scores.duplicate(),p.money.duplicate(),p.progress.duplicate(true),p.rng.state,p.pending.duplicate(true)]
    assert(Edge.hand_level(p,p.pending,0)==7 and Edge.hand_level(p,p.pending,1)==7)
    for i in [2,3,4]:assert(Edge.hand_level(p,p.pending,i)==1)
    assert(Edge.tier(1)==0 and Edge.tier(2)==1 and Edge.tier(3)==1 and Edge.tier(4)==2 and Edge.tier(6)==2 and Edge.tier(7)==3 and Edge.tier(9)==3 and Edge.tier(10)==4 and Edge.tier(100)==4)
    assert(Edge.color(10,0)!=Edge.color(10,1) and Edge.color(10,0,0)!=Edge.color(10,0,0.5))
    for skin in 7:
        g.frontend.skins.equip(g,skin)
        var paths=Edge.outline(p.pending.cards[0],Rect2(-75,-104,150,208));assert(not paths.is_empty())
        for path in paths:assert(path.length>0 and path.points[0]==path.points[-1])
    assert(fingerprint==[p.scores,p.money,p.progress,p.rng.state,p.pending])
    p.save();assert(p.load_run() and p.pending.hand_level==7);p.finish_count()
    assert(p.outgoing.hand_level==7 and Edge.hand_level(p,p.outgoing,0)==7)
    var legacy=p.outgoing.duplicate(true);legacy.erase("hand_level");assert(Edge.hand_level(p,legacy,0)==7)
    legacy.result.score=0;assert(Edge.hand_level(p,legacy,0)==1)
    assert(Edge.hand_level(p,{},0)==1)
    print("PASS: level tiers/animated rainbow, scoring cards only, seven skin contours, unchanged scoring/RNG, saved and clearing hand level, legacy counting fallback and zero-score suppression")
    quit()
