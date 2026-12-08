extends SceneTree
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://boxing-glove-run.cfg";p.profile_path="user://boxing-glove-profile.cfg"
    p.enter(g,true,101);p.help_open=false
    var cards=[]
    for i in 5:cards.append(p.Rules.card([13,13,8,8,8][i],i%4,6000+i))
    var plain=p.Scoring.score(cards,[],{}).score
    for play in range(1,6):
        var result=p.Scoring.score(cards,[],{"jokers":[345],"round_play":play})
        assert(result.score==roundi(plain*1.5) if play==4 else result.score==plain)
        assert(result.events.any(func(e):return e.id==345 and e.active)==(play==4))
    assert(p.Scoring.score(cards,[],{"jokers":[345],"round_play":4,"boss":{"kind":"repeat"},"used":[6]}).score==0)
    for edition in 5:
        var ctx={"jokers":[345],"round_play":4,"editions":{345:edition},"joker_boosts":{345:3}}
        assert(p.Scoring.score(cards,[],ctx).score==p.Scoring.score(cards,[],ctx,null,false).score)
    p.jokers[0]=[345,0]
    load("res://scripts/poker_shop_ai.gd").arrange(p,0);assert(p.jokers[0]==[0,345])
    p.editions[0][345]=3;p.joker_boosts[0][345]=2;p.save();assert(p.load_run() and 345 in p.jokers[0] and p.joker_boosts[0][345]==2)
    assert(g.hell_meld.support.texture_for(g,g.hell_meld,345)!=null and g.hell_meld.support.is_active(345))
    var bonus=load("res://scripts/poker_bonus_text.gd");p.plays[0]=3;assert(bonus.joker(p,345,0).contains("KNOCKOUT READY"))
    p.jokers[0]=[];var found=false
    for seed in 100:
        p.rng.seed=seed+1234
        for item in p.make_offers(g,0):
            if item.type=="joker" and item.id==345:found=true
            elif item.type=="pack" and item.kind=="joker" and item.options.any(func(c):return c.id==345):found=true
    assert(found)
    print("PASS: Boxing Glove only boosts play 4 by x1.5, respects blocked hands, editions/stamps/trace parity, AI multiplier ordering, saved ownership, ready tooltip, graphic and normal shop/pack availability")
    quit()
