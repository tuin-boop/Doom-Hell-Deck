extends SceneTree
const V=preload("res://scripts/poker_vouchers.gd")
func _initialize():run.call_deferred()
func click(point: Vector2) -> InputEventMouseButton:
    var e=InputEventMouseButton.new();e.position=point;e.pressed=true;e.button_index=MOUSE_BUTTON_LEFT;return e
func offer(p,id: String,owner: int=0):p.voucher_offers[owner]={"id":id,"bought":false}
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.enter(g,true,101);p.help_open=false;p.money=[9,50];offer(p,"hand")
    assert(not V.buy(p,0) and p.money[0]==9 and p.shop_counts[0]==0)
    p.money[0]=10;p.handle(g,click(Vector2(144,620)))
    assert(p.money[0]==0 and p.shop_counts[0]==1 and not p.voucher_state.is_empty() and p.hand_limit(0)==8)
    var state=p.rng.state
    assert(not V.buy(p,0) and not p.buy(0,0) and not p.reroll(g,0))
    p.leave_shop();assert(p.phase=="shop")
    assert(not V.redeem(p));p.save();assert(p.load_run() and not p.voucher_state.redeemed)
    p.tick(g,2.1);p.handle(g,click(Vector2(720,750)))
    assert(p.hand_limit(0)==9 and p.vouchers[0]==["hand"] and p.voucher_state.redeemed and not V.redeem(p))
    assert(p.rng.state==state)
    p.save();assert(p.load_run() and p.voucher_state.redeemed and p.hand_limit(0)==9)
    p.tick(g,0.8);V.close(p);assert(p.voucher_state.is_empty())
    # Add remaining voucher effects; every paid redemption uses exactly one pick.
    for id in ["play","discard"]:
        p.prepare_shop(g);p.money[0]=10;offer(p,id);assert(V.buy(p,0));assert(p.shop_counts[0]==1)
        p.voucher_state.age=2;assert(V.redeem(p));p.voucher_state.reveal_age=1;V.close(p)
    assert(p.play_limit(0)==5 and p.discard_limit(0)==5 and p.hand_limit(0)==9)
    p.leave_shop();p.travel.reset();assert(p.hands[0].size()==9 and p.hands[1].size()==8 and p.discards[0]==5)
    p.save();assert(p.load_run() and p.hands[0].size()==9 and p.play_limit(0)==5)
    p.jokers=[[],[]]
    for i in 9:
        var owner=p.side;p.travel.reset();p.clear_age=99
        assert(p.play(owner,[0]));p.finish_count()
    assert(p.plays==[5,4] and p.phase=="round_result")
    # Knockout moves to the new last play; Cake remains once on the third.
    var context=p.context(0);context.round_play=4
    var cards=[p.Rules.card(2,0,1)];var score=p.Scoring.score(cards,[],context.merged({"jokers":[345]},true))
    context.round_play=5
    var last=p.Scoring.score(cards,[],context.merged({"jokers":[345]},true))
    assert(last.score>score.score)
    p.stage=1;p.Solo.prepare(p,g);p.boss_target=100000000;p.leave_shop();p.acknowledge_boss()
    for i in 5:
        p.travel.reset();p.clear_age=99;assert(p.play(0,[0,1,2,3,4]));p.finish_count()
    assert(p.plays[0]==5 and p.phase=="game_over")
    # Deterministic independent occasional offers, no duplicate ownership or RNG use.
    p.begin(g,103);var random_state=p.rng.state;var count=0;var different=false
    for seed in 400:
        p.shop_seed=seed;V.generate(p);var offers=p.voucher_offers.duplicate(true);V.generate(p);assert(p.voucher_offers==offers)
        if not offers[0].is_empty():count+=1
        if offers[0]!=offers[1]:different=true
    assert(count>90 and count<190 and different and p.rng.state==random_state)
    p.money[1]=10;offer(p,"play",1);assert(V.buy(p,1) and p.money[1]==0 and p.play_limit(1)==5 and p.play_limit(0)==4)
    assert(p.voucher_state.is_empty() and p.vouchers[0].is_empty())
    p.start_round();p.jokers=[[],[]]
    for i in 9:
        var owner=p.side;p.travel.reset();p.clear_age=99;assert(p.play(owner,[0]));p.finish_count()
    assert(p.plays==[4,5] and p.phase=="round_result")
    p.vouchers[0]=V.DATA.keys();V.generate(p);assert(p.voucher_offers[0].is_empty())
    p.begin(g,105);p.save()
    var old=ConfigFile.new();assert(old.load(p.path)==OK);var data=old.get_value("poker","state")
    for name in ["vouchers","voucher_offers","voucher_state"]:data.erase(name)
    old.set_value("poker","state",data);old.save(p.path)
    assert(p.load_run() and p.hand_limit(0)==8 and p.play_limit(0)==4 and p.voucher_state.is_empty())
    print("PASS: $10 atomic purchase, opening/redeem/resume exactly once, blocked shop actions, nine-card save/refill, asymmetric 5/4-play duel, five-play boss, last-play Joker, independent deterministic offers and CPU ownership")
    quit()
