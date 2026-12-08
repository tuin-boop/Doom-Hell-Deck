extends SceneTree
const U=preload("res://scripts/poker_upgrades.gd")
const S=preload("res://scripts/poker_scoring.gd")
const R=preload("res://scripts/poker_rules.gd")
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://upgrade-pack.cfg";p.profile_path="user://upgrade-pack-record.cfg"
    p.enter(g,true,101);p.help_open=false;p.jokers[0]=[0]
    var target=p.decks[0][0];var uid=target.uid
    var options=[{"type":"joker_upgrade","id":0,"cost":0},{"type":"card_upgrade","uid":uid,"card":target.duplicate(true),"cost":0}]
    p.offers[0][3]={"type":"pack","kind":"boost","cost":4,"options":options};p.money=[12,12]
    assert(p.buy(0,3) and p.money[0]==8 and p.shop_counts[0]==1)
    var rng=p.rng.state;p.save();assert(p.load_run() and p.pack_state.options==options and p.money[0]==8)
    p.pack_state.age=2
    assert(p.Shop.choose(p,0) and p.joker_boosts[0][0]==1 and p.money[0]==8)
    assert(not p.Shop.choose(p,1) and U.busy(p))
    assert(not p.buy(0,0));p.leave_shop();assert(p.phase=="shop")
    p.tick(g,2.2);assert(not U.busy(p))
    var pair=[R.card(5,0,100),R.card(5,1,101)]
    var base=S.score(pair,[],{"jokers":[0]})
    var boosted=S.score(pair,[],{"jokers":[0],"joker_boosts":{0:1}})
    assert(boosted.mult==base.mult+2 and boosted.score==base.score+base.chips*2)
    var inactive=S.score(pair,[],{"jokers":[2],"joker_boosts":{2:1},"boss":R.BOSSES[1]})
    var unboosted=S.score(pair,[],{"jokers":[2],"boss":R.BOSSES[1]})
    assert(inactive.score==unboosted.score)
    # Card upgrades change the existing copy, never add an extra card.
    p.start_round();p.travel.reset();p.side=0
    var count=p.decks[0].size();assert(p.grant_item(0,options[1]))
    assert(p.decks[0].size()==count and U.card(p,0,uid).stamp_level==1)
    for group in [p.piles[0],p.hands[0]]:
        for c in group:
            if c.uid==uid:assert(c.stamp_level==1)
    var upgraded=pair.duplicate(true);upgraded[0].stamp_level=1
    assert(S.score(upgraded,[],{}).mult==S.score(pair,[],{}).mult+4)
    upgraded[0].enhancement="echo"
    assert(S.score(upgraded,[],{}).mult==S.score(pair,[],{}).mult+8)
    for i in 2:assert(p.grant_item(0,options[1]) and p.grant_item(0,options[0]))
    assert(not U.usable(p,0,options[0]) and not U.usable(p,0,options[1]))
    assert(not p.grant_item(0,options[0]) and not p.grant_item(0,options[1]))
    p.save();assert(p.load_run() and p.joker_boosts[0][0]==3 and U.card(p,0,uid).stamp_level==3)
    # Split card-target Joker traces must award their stamp exactly once.
    for id in p.Jokers.IDS:
        var hand=[R.card(3,0,1),R.card(3,2,2),R.card(3,3,3),R.card(4,1,4),R.card(4,2,5)]
        var ctx={"jokers":[id],"joker_boosts":{id:2},"round_play":3,"last_kind":1,"behind":true,"discarded":1}
        var a=S.score(hand,[],ctx,null,true);var b=S.score(hand,[],ctx,null,false)
        assert(a.score==b.score and is_equal_approx(a.mult,b.mult),str(id))
    p.round_number=2;p.jokers[0]=[0];p.joker_boosts[0]={}
    var seen=0
    for seed in range(1,101):
        p.rng.seed=seed
        var offers=p.make_offers(g)
        if offers[3].kind=="boost":
            seen+=1;assert(offers[3].options.size()==2)
            assert(offers[3].options[0]!=offers[3].options[1])
    assert(seen>10 and seen<80,str(seen))
    # The rival upgrades its own targets without opening a human modal.
    p.phase="shop";p.purchase_age=99;p.pack_state={};p.jokers[1]=[25];p.money[1]=4;p.shop_counts[1]=0;p.bought[1]=[]
    var rival_card=p.decks[1][1]
    p.offers[1]=[{"type":"pack","kind":"boost","cost":4,"options":[{"type":"joker_upgrade","id":25,"cost":0},{"type":"card_upgrade","uid":rival_card.uid,"card":rival_card.duplicate(true),"cost":0}]}]
    var own=[p.money[0],p.joker_boosts[0].duplicate(true),p.decks[0].duplicate(true)]
    assert(p.buy(1,0) and p.joker_boosts[1].get(25,0)==1 and p.money[1]==0)
    assert(p.pack_state.is_empty() and own==[p.money[0],p.joker_boosts[0],p.decks[0]])
    print("PASS: random choose-one Upgrade Packs, paid resume, no duplicate grants, Joker/card Mult, active-only boosts, retriggers, three-stamp cap, existing-copy updates, trace parity and saved upgrades; boost packs ",seen," / 100 seeds")
    quit()
