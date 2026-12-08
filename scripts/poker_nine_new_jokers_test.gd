extends SceneTree
const J=preload("res://scripts/poker_jokers.gd")
const S=preload("res://scripts/poker_scoring.gd")
const R=preload("res://scripts/poker_rules.gd")
func _initialize():run.call_deferred()
func run():
    var pair=[R.card(14,0,1),R.card(14,1,2)]
    var full=[R.card(13,0,3),R.card(13,1,4),R.card(13,2,5),R.card(2,0,6),R.card(2,1,7)]
    var ctx={"kind":1,"scored":pair,"played":pair,"kept":[],"round_play":1,"discards_left":4,"hand_level":1}
    assert(J.trigger(357,ctx,0).mult==9)
    ctx.round_play=2;assert(not J.trigger(357,ctx,0).active)
    assert(J.trigger(358,ctx,0).mult==6 and J.targets(358,ctx).targets==[0,1])
    for left in [0,1,4,5]:
        ctx.discards_left=left
        assert(J.trigger(359,ctx,0).x==(1.5 if left==0 else 1.0))
        assert(J.trigger(365,ctx,0).chips==mini(left*20,80))
    for level in [1,2,8,13,20]:
        ctx.hand_level=level;assert(J.trigger(360,ctx,0).mult==mini(level-1,12))
    ctx.scored=full;ctx.played=full
    assert(J.trigger(361,ctx,0).chips==30)
    assert(J.trigger(363,ctx,0).cash==1 and J.targets(363,ctx).targets==[0,1,2])
    assert(J.trigger(364,ctx,0).mult==6)
    for play in [1,2,3,4,5,8]:
        ctx.round_play=play;assert(J.trigger(362,ctx,0).mult==mini((play-1)*4,12))
    ctx.scored=pair;ctx.played=pair
    assert(not J.trigger(361,ctx,0).active and not J.trigger(363,ctx,0).active and not J.trigger(364,ctx,0).active)
    ctx.kept=[{}, {}, {}];assert(J.trigger(366,ctx,0).chips==30)
    ctx.kept=[{}, {}];assert(not J.trigger(366,ctx,0).active)
    ctx.scored=full;ctx.played=full
    assert(J.trigger(368,ctx,0).chips==45)
    for kind in range(12):
        ctx.kind=kind
        assert(J.trigger(367,ctx,0).cash==(2 if kind in [4,8] else 0))
        assert(J.trigger(369,ctx,0).mult==(8 if kind in [5,8] else 0))
        assert(J.trigger(370,ctx,0).mult==(6 if kind in [3,7] else 0))
        assert(J.trigger(371,ctx,0).x==(1.5 if kind in [4,8] else 1.0))
        assert(J.trigger(372,ctx,0).chips==(60 if kind in [6,7] else 0))
    var fours=[R.card(4,0,8),R.card(4,1,9)]
    ctx.scored=fours;ctx.played=fours
    assert(J.trigger(373,ctx,0).mult==8 and J.targets(373,ctx).targets==[0,1])
    var debuffed=S.score(full,[],{"jokers":[368],"boss":{"kind":"faces"}})
    var debuffed_base=S.score(full,[],{"boss":{"kind":"faces"}})
    assert(debuffed.chips==debuffed_base.chips)
    var levels=[];levels.resize(R.NAMES.size());levels.fill(1);levels[1]=7
    var base=S.score(pair,[],{"levels":levels})
    var study=S.score(pair,[],{"levels":levels,"jokers":[360]})
    assert(study.mult==base.mult+6)
    var ace=S.score(pair,[],{"jokers":[358]})
    var hits=ace.events.filter(func(e):return e.kind=="joker" and e.id==358)
    assert(hits.size()==2 and hits[0].targets==[0] and hits[1].targets==[1])
    assert(S.score(full,[],{"jokers":[363]}).cash==1)
    assert(S.score(full,[],{"jokers":[363],"boss":{"kind":"faces"}}).cash==0)
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.enter(g,true,531);p.help_open=false
    var found=[{},{}]
    for seed in 180:
        p.rng.seed=seed;p.shop_seed=seed
        for owner in 2:
            for offer in p.make_offers(g,owner):
                if offer.type=="joker":found[owner][offer.id]=true
                elif offer.type=="pack" and offer.kind=="joker":
                    for option in offer.options:found[owner][option.id]=true
    for id in range(357,374):
        assert(id in J.IDS and id in g.hell_meld.support.POKER_ONLY_IDS and id not in g.hell_meld.support.BASE_IDS)
        assert(found[0].has(id) and found[1].has(id))
        assert(not J.description(id).is_empty() and J.price(id)>0)
        assert(S.score(pair,[],{"jokers":[id],"boss":{"kind":"five"}}).score==0)
        for edition in 5:
            var input={"jokers":[id],"round_play":4,"discards_left":0,"levels":levels,"editions":{id:edition},"joker_boosts":{id:3}}
            var before=input.duplicate(true)
            assert(S.score(full,[],input,null,true).score==S.score(full,[],input,null,false).score and input==before)
    p.jokers[0]=[357,358,359,360,361];p.save();assert(p.load_run() and p.jokers[0]==[357,358,359,360,361])
    p.jokers[0]=[362,363,364,365];p.save();assert(p.load_run() and p.jokers[0]==[362,363,364,365])
    p.jokers[0]=[366,367,368,369,370];p.save();assert(p.load_run() and p.jokers[0]==[366,367,368,369,370])
    p.jokers[0]=[371,372,373];p.save();assert(p.load_run() and p.jokers[0]==[371,372,373])
    print("PASS: seventeen new Joker triggers, caps, unused conditions, exact scoring-card hits, hand levels, single cash payout, debuffs/blocked plays, editions/stamps, trace-preview parity, both shop pools, save/load, and input immutability")
    quit()
