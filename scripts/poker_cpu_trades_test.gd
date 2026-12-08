extends SceneTree
const Trades=preload("res://scripts/poker_shop_trades.gd")
const Planner=preload("res://scripts/poker_shop_ai.gd")
func _initialize():run.call_deferred()
func fixture(g,money: int=6) -> void:
    var p=g.poker;p.begin(g,103);p.help_open=false
    p.jokers[1]=[330,347,349,355,315];p.progress[1]={};p.editions[1]={};p.joker_boosts[1]={};p.money[1]=money
    p.offers[1]=[{"type":"joker","id":310,"edition":0,"cost":8}];p.voucher_offers=[{},{}]
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;fixture(g)
    var original=[p.jokers.duplicate(true),p.money.duplicate(),p.progress.duplicate(true),p.editions.duplicate(true),p.joker_boosts.duplicate(true),p.rng.state]
    var start=Time.get_ticks_usec();var plan=Trades.next_trade(p,1)
    print("Single sale: ",plan.get("sell",[])," / gain ",plan.get("gain",0)," / ms ",(Time.get_ticks_usec()-start)/1000.0)
    assert(not plan.is_empty() and plan.sell.size()==1 and plan.gain>=Trades.MIN_GAIN)
    assert(original==[p.jokers,p.money,p.progress,p.editions,p.joker_boosts,p.rng.state])
    # The player's build, live hands/piles and sealed pack contents are irrelevant.
    p.jokers[0]=[1,5,340];p.progress[0]={1:3.0};p.money[0]=999;p.hands=[[],[]];p.piles=[[],[]]
    assert(Trades.next_trade(p,1)==plan)
    p.offers[1].append({"type":"pack","kind":"joker","cost":4,"options":[{"type":"joker","id":1,"edition":3}]})
    var unchanged=Trades.next_trade(p,1);p.offers[1][1].options=[{"type":"joker","id":0,"edition":0}]
    assert(Trades.next_trade(p,1)==unchanged)
    p.offers[1].pop_back();p.money[1]+=1
    var wallet=p.money.duplicate();assert(not Trades.execute(p,1,plan) and p.money==wallet)
    p.money[1]-=1
    var human=[p.jokers[0].duplicate(),p.progress[0].duplicate(),p.money[0]];var rng=p.rng.state
    assert(Trades.execute(p,1,plan))
    assert(310 in p.jokers[1] and p.money[1]==6+plan.proceeds-8 and p.shop_counts[1]==1 and p.bought[1]==[0])
    for id in plan.sell:assert(id not in p.jokers[1] and not p.progress[1].has(id) and not p.editions[1].has(id) and not p.joker_boosts[1].has(id))
    wallet=p.money.duplicate();assert(not Trades.execute(p,1,plan) and p.money==wallet)
    assert(human==[p.jokers[0],p.progress[0],p.money[0]] and p.rng.state==rng)
    p.save();var row=p.jokers[1].duplicate();assert(p.load_run() and p.jokers[1]==row and p.money==wallet)
    fixture(g,3);plan=Trades.next_trade(p,1)
    print("Two sales: ",plan.get("sell",[])," / gain ",plan.get("gain",0))
    assert(not plan.is_empty() and plan.sell.size()==2 and Trades.execute(p,1,plan))
    assert(p.money[1]==3+plan.proceeds-8 and p.money[1]>=0 and p.jokers[1].size()==4 and p.shop_counts[1]==1)
    fixture(g,6);p.shop_ai(1);assert(310 in p.jokers[1] and p.shop_counts[1]==1 and p.money[1]>=0)
    fixture(g,0);assert(Trades.next_trade(p,1).is_empty())
    fixture(g);p.shop_counts[1]=2;assert(Trades.next_trade(p,1).is_empty())
    fixture(g);p.solo_boss=true;assert(Trades.next_trade(p,1).is_empty());p.solo_boss=false
    # Keep mature grown/stamped cards when an offered low-value specialist is worse.
    p.jokers[1]=[1,5,25,310,340];p.progress[1]={1:3.0,5:10};p.joker_boosts[1]={1:3,5:3};p.money[1]=20
    p.offers[1]=[{"type":"joker","id":330,"edition":0,"cost":3}]
    plan=Trades.next_trade(p,1)
    assert(plan.is_empty() or (1 not in plan.sell and 5 not in plan.sell))
    fixture(g);p.jokers[1]=[1,340];p.money[1]=8
    assert(Trades.next_trade(p,1).is_empty()) # Buy into a free slot without a sale.
    # Screen deterministic, varied builds for mutation and bounded run time.
    var rng_test=RandomNumberGenerator.new();rng_test.seed=501;var maximum=0;var trades=0
    for trial in 40:
        fixture(g,trial%10);p.jokers[1]=[]
        while p.jokers[1].size()<5:
            var id=p.Jokers.IDS[rng_test.randi_range(0,p.Jokers.IDS.size()-1)]
            if id not in p.jokers[1]:p.jokers[1].append(id)
        var snapshot=[p.jokers.duplicate(true),p.money.duplicate(),p.progress.duplicate(true),p.rng.state]
        start=Time.get_ticks_usec();plan=Trades.next_trade(p,1);maximum=maxi(maximum,Time.get_ticks_usec()-start)
        assert(snapshot==[p.jokers,p.money,p.progress,p.rng.state])
        if not plan.is_empty():assert(plan.gain>=Trades.MIN_GAIN and Trades.execute(p,1,plan));trades+=1
    print("PASS: CPU half-price funding, one/two sales, exact ledger/save, no double/stale commits, mature assets, no needless sales, independent visible-only planning, ",trades,"/40 varied upgrades; max ",maximum/1000.0," ms")
    quit()
