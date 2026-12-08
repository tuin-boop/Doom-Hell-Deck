extends SceneTree
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://potion-test.cfg";p.profile_path="user://potion-profile.cfg"
    p.enter(g,true,101);p.help_open=false
    var cards=[p.Rules.card(5,0,6000),p.Rules.card(5,1,6001)]
    var plain=p.Scoring.score(cards,[],{})
    for left in range(0,7):
        var result=p.Scoring.score(cards,[],{"jokers":[346],"discards_left":left})
        assert(result.mult==plain.mult+mini(8,left*2))
        assert(result.score==plain.chips*result.mult)
        assert(result.events.any(func(e):return e.id==346 and e.active)==(left>0))
    p.jokers[0]=[346];p.leave_shop();p.travel.reset();p.side=0
    assert(p.context(0).discards_left==4)
    assert(p.discard(0,[0]) and p.context(0).discards_left==3 and p.plays[0]==0)
    var text=load("res://scripts/poker_bonus_text.gd")
    assert(text.joker(p,346,0).contains("+6 Mult"))
    p.discards[1]=1;p.jokers[1]=[346];assert(text.joker(p,346,1).contains("+2 Mult"))
    p.editions[0][346]=2;p.joker_boosts[0][346]=3;p.save();assert(p.load_run() and p.discards[0]==3 and p.joker_boosts[0][346]==3)
    p.start_round();assert(p.discards[0]==4)
    for edition in 5:
        for left in [0,1,4,5]:
            var ctx={"jokers":[346],"discards_left":left,"editions":{346:edition},"joker_boosts":{346:3}}
            assert(p.Scoring.score(cards,[],ctx).score==p.Scoring.score(cards,[],ctx,null,false).score)
    var blocked=p.Scoring.score(cards,[],{"jokers":[346],"discards_left":4,"boss":{"kind":"five"}})
    assert(blocked.score==0)
    assert(g.hell_meld.support.texture_for(g,g.hell_meld,346)!=null)
    g.modal="home"
    print("PASS: Potion +2 per remaining discard, +8 cap and zero behavior; real discards update context/tooltip, owner isolation, round reset, save/resume, stamps/editions and blocked hands")
    quit()
