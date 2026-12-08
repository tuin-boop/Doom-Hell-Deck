extends SceneTree
const R=preload("res://scripts/poker_rules.gd")
const S=preload("res://scripts/poker_scoring.gd")
const J=preload("res://scripts/poker_jokers.gd")
func cards(ranks: Array) -> Array:
    var result=[]
    for i in ranks.size():result.append(R.card(ranks[i],i%4,900+i))
    return result
func _initialize():run.call_deferred()
func run():
    var royal=cards([10,11,12,13,14]);var pair=cards([2,2,12,13])
    assert(S.score(royal,[],{"jokers":[354]}).score==roundi(S.score(royal,[],{}).score*1.5))
    assert(S.score(pair,[],{"jokers":[354]}).score==S.score(pair,[],{}).score)
    var boss={"kind":"suit","suit":2}
    assert(S.score(royal,[],{"jokers":[354],"boss":boss}).score==S.score(royal,[],{"boss":boss}).score)
    var value=0
    for i in 15:
        var score=S.score(pair,[],{"jokers":[355],"progress":{355:value}})
        assert(score.mult==S.score(pair,[],{}).mult+mini(12,i))
        value=score.updates[355];assert(value==mini(12,i+1))
    var blocked=S.score(pair,[],{"jokers":[355],"progress":{355:6},"boss":R.BOSSES[0]})
    assert(blocked.score==0 and blocked.updates.is_empty())
    for id in [354,355]:
        for edition in 5:
            var ctx={"jokers":[id],"progress":{355:6},"editions":{id:edition},"joker_boosts":{id:3}}
            var traced=S.score(royal,[],ctx,null,true);var fast=S.score(royal,[],ctx,null,false)
            assert(traced.score==fast.score and traced.updates==fast.updates)
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://crown-egg-test.cfg";p.profile_path="user://crown-egg-profile.cfg";p.enter(g,true,101)
    p.jokers[0]=[355];p.progress=[{355:6},{355:9}];p.leave_shop();p.help_open=false;p.boss_id=-1;p.travel.reset();p.side=0
    assert(p.progress[0][355]==6 and p.progress[1][355]==9)
    p.hands[0]=pair.duplicate(true);var before=p.rng.state
    for i in 10:p.preview([0,1])
    assert(p.rng.state==before and p.progress[0][355]==6)
    assert(p.play(0,[0,1]) and p.progress[0][355]==7)
    p.save();assert(p.load_run() and p.progress[0][355]==7)
    p.start_round();assert(p.progress[0][355]==7 and p.progress[1][355]==9)
    g.hell_meld.profile.purchased_jokers=[];p.jokers=[[],[]]
    var found=[{},{}];var term_direct=[false,false];var term_pack=[false,false]
    for seed in 300:
        p.rng.seed=seed;p.shop_seed=seed
        for owner in 2:
            for offer in p.make_offers(g,owner):
                if offer.type=="joker":
                    found[owner][offer.id]=true
                    if offer.id==290:term_direct[owner]=true
                elif offer.type=="pack" and offer.kind=="joker":
                    for option in offer.options:
                        found[owner][option.id]=true
                        if option.id==290:term_pack[owner]=true
    for owner in 2:
        for id in [290,354,355]:assert(found[owner].has(id))
        assert(term_direct[owner] and term_pack[owner] and not found[owner].has(57))
    g.modal="home"
    print("PASS: scoring King+Queen Crown condition/debuffs, Egg 0-to-12 next-play growth and run/save persistence, blocked/preview safety, edition/stamp parity; Crown/Egg and no-coin Terminator direct/pack inclusion for both owners")
    quit()
