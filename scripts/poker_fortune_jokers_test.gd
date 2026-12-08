extends SceneTree
const R=preload("res://scripts/poker_rules.gd")
const J=preload("res://scripts/poker_jokers.gd")
const S=preload("res://scripts/poker_scoring.gd")
func cards(ranks: Array) -> Array:
    var result=[]
    for i in ranks.size():result.append(R.card(ranks[i],i%4,900+i))
    return result
func _initialize():run.call_deferred()
func run():
    var pair=cards([7,7,2]);var fh=cards([7,7,7,2,2]);var four=cards([7,7,7,7,2])
    var input={"jokers":[349]}
    var first=S.score(pair,[],input);assert(first.cash==1 and first.updates[349]==1)
    input.progress={349:1};assert(S.score(pair,[],input).cash==0)
    input.progress={};input.boss=R.BOSSES[0]
    assert(S.score(pair,[],input).score==0 and S.score(pair,[],input).updates.is_empty())
    assert(S.score(fh,[],{"jokers":[350]}).mult==S.score(fh,[],{}).mult+8)
    assert(S.score(four,[],{"jokers":[350]}).mult==S.score(four,[],{}).mult+8)
    assert(S.score(pair,[],{"jokers":[350]}).score==S.score(pair,[],{}).score)
    var rng=RandomNumberGenerator.new();rng.seed=73;var distribution={2:0,4:0,6:0}
    var dice_context={"scored":pair,"played":pair}
    for i in 6000:
        var value=J.trigger(351,dice_context,0,rng).mult
        assert(value in [2,4,6]);distribution[value]+=1
    for count in distribution.values():assert(count>1800 and count<2200)
    var preview=S.score(pair,[],{"jokers":[351]});assert(preview.mult==S.score(pair,[],{}).mult+4)
    for gold in [0,2,3,5,6,23,24,100]:
        var score=S.score(pair,[],{"jokers":[352],"money":gold})
        assert(score.mult==S.score(pair,[],{}).mult+clampi(gold/3,0,8))
    var lucky=S.score(pair,[],{"jokers":[353]});assert(lucky.mult==S.score(pair,[],{}).mult+6)
    var hits=lucky.events.filter(func(e):return e.id==353)
    assert(hits.size()==2 and hits[0].targets==[0] and hits[1].targets==[1])
    var filler=cards([12,12,7]);assert(S.score(filler,[],{"jokers":[353]}).score==S.score(filler,[],{}).score)
    var debuffed=S.score(pair,[],{"jokers":[353],"boss":{"kind":"suit","suit":0}})
    var bare=S.score(pair,[],{"boss":{"kind":"suit","suit":0}});assert(debuffed.mult==bare.mult+3)
    for id in range(349,354):
        for edition in 5:
            var ctx={"jokers":[id],"money":24,"editions":{id:edition},"joker_boosts":{id:3}}
            var a=RandomNumberGenerator.new();a.seed=13;var b=RandomNumberGenerator.new();b.seed=13
            var traced=S.score(fh,[],ctx,a,true);var fast=S.score(fh,[],ctx,b,false)
            assert(traced.score==fast.score and traced.cash==fast.cash and traced.updates==fast.updates)
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://fortune-test.cfg";p.profile_path="user://fortune-profile.cfg";p.enter(g,true,101)
    p.jokers=[[349,352],[352]];p.money=[24,3];p.leave_shop();p.help_open=false;p.boss_id=-1;p.travel.reset();p.side=0
    assert(p.context(0).money==24 and p.context(1).money==3)
    p.hands[0]=pair.duplicate(true)
    var before=p.rng.state
    for i in 10:p.preview([0,1])
    assert(p.rng.state==before and not p.progress[0].has(349))
    assert(p.play(0,[0,1]) and p.progress[0][349]==1 and p.money[0]==25)
    p.save();assert(p.load_run() and p.progress[0][349]==1 and p.money[0]==25)
    p.progress[1][349]=1;p.start_round();assert(not p.progress[0].has(349) and not p.progress[1].has(349))
    var found={}
    p.jokers=[[],[]]
    for seed in 150:
        p.rng.seed=seed;p.shop_seed=seed
        for offer in p.make_offers(g):
            if offer.type=="joker":found[offer.id]=true
            elif offer.type=="pack" and offer.kind=="joker":
                for option in offer.options:found[option.id]=true
    for id in range(349,354):assert(found.has(id) and g.hell_meld.support.is_active(id))
    g.modal="home"
    print("PASS: five Fortune Jokers, Goose once per scoring round and save/reset, Mimic hand conditions, Dice distribution/mean, own gold/cap, scoring/debuffed 7 hits, all editions/stamps parity and shop/pack inclusion")
    quit()
