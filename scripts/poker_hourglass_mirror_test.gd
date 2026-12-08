extends SceneTree
const S=preload("res://scripts/poker_scoring.gd")
const R=preload("res://scripts/poker_rules.gd")
func _initialize():run.call_deferred()
func cards(ranks):
    var out=[]
    for i in ranks.size():out.append(R.card(ranks[i],i%4,6000+i))
    return out
func run():
    var hand=cards([5,5]);var plain=S.score(hand,[],{})
    var progress=0.0
    for expected in [0,2,4,6,6]:
        var result=S.score(hand,[],{"jokers":[347],"progress":{347:progress}})
        assert(result.mult==plain.mult+expected)
        progress=result.updates[347]
    var blocked=S.score(hand,[],{"jokers":[347],"progress":{347:2},"boss":{"kind":"five"}})
    assert(blocked.score==0 and blocked.updates.is_empty())
    var queens=cards([12,12,2]);var queen_result=S.score(queens,[],{"jokers":[348]})
    assert(queen_result.mult==S.score(queens,[],{}).mult+8)
    var hits=queen_result.events.filter(func(e):return e.id==348 and e.active)
    assert(hits.size()==2 and hits[0].targets==[0] and hits[1].targets==[1])
    var filler=cards([14,14,12]);assert(S.score(filler,[],{"jokers":[348]}).score==S.score(filler,[],{}).score)
    assert(S.score(queens,[],{"jokers":[348],"boss":{"kind":"faces"}}).score==S.score(queens,[],{"boss":{"kind":"faces"}}).score)
    for id in [347,348]:
        for edition in 5:
            var input={"jokers":[id],"progress":{347:4},"editions":{id:edition},"joker_boosts":{id:3}}
            var a=S.score(queens,[],input);var b=S.score(queens,[],input,null,false)
            assert(a.score==b.score and a.mult==b.mult and a.updates==b.updates)
    var stamped=S.score(queens,[],{"jokers":[348],"editions":{348:2},"joker_boosts":{348:3}})
    assert(stamped.mult==S.score(queens,[],{}).mult+8+10+6,"Mirror editions/stamps apply once, not once per Queen")
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://hour-mirror-test.cfg";p.profile_path="user://hour-mirror-profile.cfg"
    p.enter(g,true,101);p.help_open=false;p.jokers[0]=[347,348];p.leave_shop();p.travel.reset();p.side=0
    for i in 10:p.preview([0])
    assert(p.progress[0].get(347,0)==0)
    p.boss_id=0;p.boss_intro=false;assert(p.play(0,[0]) and p.progress[0].get(347,0)==0)
    p.finish_count();p.side=0;p.boss_id=-1;assert(p.play(0,[0]) and p.progress[0][347]==2)
    assert(p.load_run() and p.progress[0][347]==2)
    p.progress[1][347]=6;p.start_round();assert(p.progress[0].get(347,0)==0 and p.progress[1].get(347,0)==0)
    var found={347:false,348:false};p.jokers[0]=[]
    for seed in 100:
        p.rng.seed=seed+1234
        for item in p.make_offers(g,0):
            if item.type=="joker" and found.has(item.id):found[item.id]=true
            elif item.type=="pack" and item.kind=="joker":
                for option in item.options:
                    if found.has(option.id):found[option.id]=true
    assert(found.values().all(func(value):return value))
    g.modal="home"
    print("PASS: Hourglass 0/2/4/6 growth, no blocked/preview charge, saved progress and both-owner reset; Mirror scoring Queens only, individual hits, debuffs and once-only stamps/editions; both enter shops/packs")
    quit()
