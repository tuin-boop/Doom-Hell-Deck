extends SceneTree
const Sales=preload("res://scripts/poker_joker_sales.gd")
func _initialize():run.call_deferred()
func click(point: Vector2) -> InputEventMouseButton:
    var e=InputEventMouseButton.new();e.position=point;e.pressed=true;e.button_index=MOUSE_BUTTON_LEFT;return e
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.enter(g,true,101);p.help_open=false
    p.jokers[0]=[0,1,356];p.editions[0]={0:0,1:3,356:1};p.progress[0]={1:2.2};p.joker_boosts[0]={1:2};p.money[0]=10
    p.shop_counts[0]=2;var count=p.shop_counts.duplicate();var bought=p.bought.duplicate(true);var cpu=[p.jokers[1].duplicate(),p.money[1]];var rng=p.rng.state
    assert(Sales.price(p,1)==5 and Sales.price(p,0)==2)
    p.handle(g,click(p.joker_display_rect(1).get_center()));assert(p.sale_id==1 and p.money[0]==10)
    var escape=InputEventKey.new();escape.pressed=true;escape.keycode=KEY_ESCAPE;p.handle(g,escape)
    assert(p.sale_id==-1 and not p.paused and p.money[0]==10)
    p.handle(g,click(p.joker_display_rect(1).get_center()));p.handle(g,click(Sales.ACTION.get_center()))
    assert(p.money[0]==15 and p.jokers[0]==[0,356] and not p.progress[0].has(1) and not p.editions[0].has(1) and not p.joker_boosts[0].has(1))
    assert(p.shop_counts==count and p.bought==bought and p.rng.state==rng and [p.jokers[1],p.money[1]]==cpu)
    p.handle(g,click(Sales.ACTION.get_center()));assert(p.money[0]==15 and not Sales.sell(g,p,1))
    p.save();assert(p.load_run() and p.money[0]==15 and p.jokers[0]==[0,356] and p.sale_id==-1 and p.sale_fx.is_empty())
    assert(not p.buy(0,0)) # Selling does not refresh purchases already spent.
    p.shop_counts[0]=1;p.offers[0][0]={"type":"joker","id":1,"edition":0,"cost":8};p.bought[0].erase(0)
    assert(p.buy(0,0) and p.jokers[0]==[0,356,1] and p.money[0]==7 and not p.progress[0].has(1) and not p.joker_boosts[0].has(1))
    # Busy reward/purchase UI cannot sell an unrelated owned Joker.
    p.pack_state={"age":2,"selected":-1};assert(not Sales.select(p,0));p.pack_state={}
    p.voucher_state={"id":"play","age":2,"redeemed":false};assert(not Sales.select(p,0));p.voucher_state={}
    p.receipt={"item":{"type":"joker_upgrade"}};p.purchase_age=0;assert(not Sales.select(p,0));p.receipt={};p.purchase_age=99
    p.purchase_target=0;assert(not Sales.select(p,0));p.sale_id=0;assert(not Sales.sell(g,p,0));p.purchase_target=-1
    p.phase="play";assert(not Sales.sell(g,p,0));p.phase="shop";p.sale_id=-1
    assert(Sales.select(p,0) and Sales.select(p,0) and p.sale_id==-1)
    for id in p.Jokers.IDS:
        p.jokers[0]=[id]
        for edition in 5:
            p.editions[0]={id:edition}
            for stamps in 4:
                p.joker_boosts[0]={id:stamps}
                assert(Sales.price(p,id)==maxi(1,floori((p.Jokers.price(id)+(2 if edition>0 else 0))/2.0)))
    print("PASS: shop selection and Escape, half-price sale including editions, stamps do not alter price, no purchase cost, metadata removal, no double payout, save/resume, fresh repurchase, busy UI/play guards and no CPU/RNG changes")
    quit()
