extends SceneTree
const Planner=preload("res://scripts/poker_shop_ai.gd")
func _initialize():run.call_deferred()
func single_suit(p,suit):
    p.decks[1]=[]
    for rank in range(2,15):p.decks[1].append(p.Rules.card(rank,suit,rank))
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://independent-shops.cfg";p.profile_path="user://independent-shop-record.cfg"
    p.enter(g,true,101);p.help_open=false
    assert(p.jokers==[[],[]] and p.money==[8,6])
    var different=0;var different_packs=0;var max_us=0
    for seed in range(1,201):
        p.begin(g,seed);p.help_open=false
        if p.offers[0]!=p.offers[1]:different+=1
        if p.offers[0][2].options!=p.offers[1][2].options:different_packs+=1
        var own=p.offers[1].duplicate(true);var stream=p.rng.state
        assert(p.make_offers(g,1)==own and p.rng.state==stream)
        var before=Planner.next_purchase(p,1)
        # Human purchases, hidden cards and extra RNG calls must not steer the rival.
        p.jokers[0]=[0,1,2,3,4];p.levels[0][5]=50;p.money[0]=100
        p.hands[0].clear();p.piles[0].reverse();p.bought[0]=[0,2]
        for i in 12:p.rng.randf()
        assert(Planner.next_purchase(p,1)==before)
        assert(p.make_offers(g,1)==own)
        var start=Time.get_ticks_usec();p.shop_ai(1);max_us=maxi(max_us,Time.get_ticks_usec()-start)
        assert(p.shop_counts[1]<=2 and p.money[1]>=0 and p.jokers[1].size()<=5)
    assert(different>=190 and different_packs>=190)
    p.begin(g,101);p.help_open=false;p.money[1]=20;p.jokers[1]=[]
    p.offers[1]=[{"type":"joker","id":2,"edition":0,"cost":5},{"type":"joker","id":335,"edition":0,"cost":5}]
    single_suit(p,0);assert(Planner.next_purchase(p,1).slot==0)
    single_suit(p,2);assert(Planner.next_purchase(p,1).slot==1)
    var options=p.offers[1].duplicate(true)
    single_suit(p,0);p.Shop.resolve_ai(p,1,options);assert(p.jokers[1]==[2])
    p.jokers[1]=[];single_suit(p,2);p.Shop.resolve_ai(p,1,options);assert(p.jokers[1]==[335])
    p.begin(g,101);p.help_open=false;p.stage=5;p.jokers[1]=[5];p.levels[1][4]=5
    p.offers[1]=[{"type":"level","kind":4,"cost":3},{"type":"level","kind":5,"cost":3}]
    assert(Planner.next_purchase(p,1).slot==0)
    p.jokers[1]=[0,21,56,310,340]
    p.offers[1]=[{"type":"joker","id":330,"edition":0,"cost":3}]
    assert(Planner.next_purchase(p,1).slot==-1)
    # Sealed contents never affect the purchase decision. Choice happens after paying.
    var pack={"type":"pack","kind":"joker","cost":4,"options":options}
    var estimate=Planner.item_plan(p,1,pack).value
    pack.options=[{"type":"joker","id":310,"edition":0},{"type":"joker","id":340,"edition":0}]
    assert(Planner.item_plan(p,1,pack).value==estimate)
    p.jokers[1]=[310,0,340,25,21];Planner.arrange(p,1)
    assert(p.jokers[1]==[0,25,310,340,21])
    p.save();var row=p.jokers[1].duplicate();assert(p.load_run() and p.jokers[1]==row)
    p.begin(g,500);assert(p.jokers==[[],[]])
    p.save()
    var same_offers=p.make_offers(g,1)
    var restored=load("res://scripts/poker_mode.gd").new();restored.path=p.path
    assert(restored.load_run() and restored.shop_seed==p.shop_seed)
    assert(restored.make_offers(g,1)==same_offers)
    print("PASS: 200 independent shops, ",different," different inventories / ",different_packs," different Joker packs; own-deck synergy, hand upgrades, replacement restraint, sealed-pack fairness, stable plans, empty starts, saved builds. Max shop CPU: ",max_us/1000.0," ms")
    quit()
