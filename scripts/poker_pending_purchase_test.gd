extends SceneTree
func _initialize():run.call_deferred()
func click(g,p,point):
    var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=point;p.handle(g,e)
func setup(g,p):
    p.prepare_shop(g);p.help_open=false;p.paused=false;p.money[0]=20
    p.jokers[0]=[0,1,2,3,4];p.editions[0]={1:3};p.progress[0]={1:12};p.joker_boosts[0]={1:2}
    p.offers[0][0]={"type":"joker","id":330,"edition":0,"cost":5}
    p.offers[0][1]={"type":"level","kind":2,"cost":99}
    p.offers[0][2]={"type":"pack","kind":"level","cost":4,"options":[{"type":"level","kind":3,"cost":0},{"type":"level","kind":4,"cost":0}]}
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://pending-purchase-test.cfg";p.profile_path="user://pending-purchase-record.cfg";p.enter(g,true,101)
    setup(g,p)
    # Exact reported sequence: full row, select Dagger, buy another pack instead.
    click(g,p,p.View.offer_rect(0).get_center())
    assert(p.purchase_target==0 and p.money[0]==20 and p.shop_counts[0]==0 and 330 not in p.jokers[0])
    click(g,p,p.View.offer_rect(2).get_center())
    assert(p.purchase_target==-1 and p.money[0]==16 and p.shop_counts[0]==1 and p.bought[0]==[2])
    assert(330 not in p.jokers[0] and not p.pack_state.is_empty())
    p.pack_state.age=2;assert(p.Shop.choose(p,0));assert(p.money[0]==16 and p.shop_counts[0]==1)
    setup(g,p);click(g,p,p.View.offer_rect(0).get_center());click(g,p,p.Shop.CANCEL_REPLACEMENT.get_center())
    assert(p.purchase_target==-1 and p.money[0]==20 and p.shop_counts[0]==0)
    click(g,p,p.View.offer_rect(0).get_center())
    var escape=InputEventKey.new();escape.pressed=true;escape.keycode=KEY_ESCAPE;p.handle(g,escape)
    assert(p.purchase_target==-1 and not p.paused and p.money[0]==20)
    click(g,p,p.View.offer_rect(0).get_center());click(g,p,p.View.offer_rect(1).get_center())
    assert(p.purchase_target==-1 and p.money[0]==20 and p.shop_counts[0]==0)
    click(g,p,p.View.owned_joker_rect(p,0,1).get_center());assert(330 not in p.jokers[0])
    click(g,p,p.View.offer_rect(0).get_center());p.save();assert(p.load_run())
    assert(p.purchase_target==-1 and p.money[0]==20 and p.shop_counts[0]==0)
    var paid_cost=p.offers[0][0].cost
    click(g,p,p.View.offer_rect(0).get_center());click(g,p,p.View.owned_joker_rect(p,0,1).get_center())
    assert(p.jokers[0]==[0,330,2,3,4] and p.money[0]==20-paid_cost and p.shop_counts[0]==1 and p.bought[0]==[0])
    assert(not p.progress[0].has(1) and not p.editions[0].has(1) and not p.joker_boosts[0].has(1))
    click(g,p,p.View.offer_rect(0).get_center());assert(p.money[0]==20-paid_cost and p.shop_counts[0]==1)
    print("PASS: full-row Dagger abandoned for pack charges only pack; cancel/Escape/failed-switch/save-resume spend nothing; confirmed replacement charges once and removes old growth")
    quit()
