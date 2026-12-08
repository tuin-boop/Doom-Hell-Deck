extends SceneTree
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false)
    AudioServer.set_bus_mute(0,true)
    var p=g.poker
    p.path="user://pack-shop-test.cfg";p.profile_path="user://pack-shop-record.cfg"
    p.enter(g,true,101);p.help_open=false
    assert(p.offers[0].size()==4 and p.offers[1].size()==4 and p.jokers==[[],[]])
    assert(p.offers[0][2].kind=="joker" and p.offers[0][3].kind=="level")
    for slot in [2,3]:assert(p.offers[0][slot].options.size()==2)
    p.money=[12,12]
    p.offers[0][2].options=[{"type":"joker","id":25,"edition":0,"cost":0},{"type":"joker","id":40,"edition":0,"cost":0}]
    p.offers[0][3].options=[{"type":"level","kind":5,"cost":0},{"type":"level","kind":6,"cost":0}]
    assert(p.buy(0,2) and p.money[0]==8 and p.shop_counts[0]==1 and p.jokers[0]==[])
    assert(not p.Shop.choose(p,0));p.leave_shop();assert(p.phase=="shop")
    var options=p.pack_state.options.duplicate(true);p.save();assert(p.load_run())
    assert(p.pack_state.options==options and p.money[0]==8 and p.shop_counts[0]==1)
    p.pack_state.age=2
    assert(p.Shop.choose(p,0) and p.jokers[0]==[25] and p.money[0]==8 and p.shop_counts[0]==1)
    assert(not p.Shop.choose(p,1) and 40 not in p.jokers[0])
    var pack=p.offers[0][3].duplicate(true)
    assert(p.reroll(g,0) and p.offers[0][3]==pack and 2 in p.bought[0])
    assert(p.buy(0,3));p.pack_state.age=2
    assert(p.Shop.choose(p,0) and p.levels[0][5]==2 and p.shop_counts[0]==2 and p.money[0]==2)
    assert(not p.Shop.choose(p,0) and not p.buy(0,0) and not p.reroll(g,0))
    # Full Joker rows require a deliberate replacement, without charging again.
    p.prepare_shop(g);p.money[0]=10;p.jokers[0]=[0,1,2,3,4];p.editions[0][2]=3;p.progress[0][2]=9
    p.offers[0][2].options=options
    assert(p.buy(0,2));p.pack_state.age=2
    assert(not p.Shop.choose(p,0) and p.pack_state.selected==0 and p.jokers[0]==[0,1,2,3,4])
    p.save();assert(p.load_run() and p.pack_state.selected==0 and p.pack_state.age>=p.Shop.READY)
    var click=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true
    click.position=p.View.owned_joker_rect(p,0,2).get_center();p.handle(g,click)
    assert(p.pack_state.is_empty() and p.jokers[0]==[0,1,25,3,4] and p.money[0]==6 and p.shop_counts[0]==1)
    assert(not p.editions[0].has(2) and not p.progress[0].has(2))
    # Skipping keeps the committed price/purchase; the rival resolves privately.
    p.prepare_shop(g);p.money=[10,10];var levels=p.levels[0].duplicate()
    assert(p.buy(0,3));p.pack_state.age=2;p.Shop.skip(p)
    assert(p.pack_state.is_empty() and p.money[0]==6 and p.shop_counts[0]==1 and p.levels[0]==levels)
    var own=p.jokers[0].duplicate();p.offers[1][2].options=options
    assert(p.buy(1,2) and p.pack_state.is_empty() and p.jokers[0]==own and p.shop_counts[1]==1)
    # Autoplay can resolve both pack types without opening a blocking human modal.
    p.prepare_shop(g);p.jokers[0]=[0];p.money[0]=8
    for i in 2:p.offers[0][i].cost=99
    p.shop_ai(0);assert(p.pack_state.is_empty() and p.shop_counts[0]==2 and p.money[0]==0)
    p.leave_shop();p.travel.reset();p.side=1;p.cpu_wait=-1
    var deck=preload("res://scripts/poker_deck_view.gd")
    var full=deck.counts(p.decks[0]);var remaining=deck.counts(p.piles[0])
    assert(full.values().reduce(func(a,b):return a+b,0)==52)
    assert(remaining.values().reduce(func(a,b):return a+b,0)==44)
    var extra=p.piles[0][0].duplicate();extra.uid=9999
    p.decks[0].append(extra);p.piles[0].append(extra)
    var key=str(extra.suit)+":"+str(extra.rank)
    assert(deck.counts(p.piles[0])[key]==remaining[key]+1)
    var press=InputEventKey.new();press.keycode=KEY_SPACE;press.pressed=true;p.handle(g,press)
    var score=p.scores.duplicate();var rng=p.rng.state;p.tick(g,2)
    assert(p.details_slide==1 and p.scores==score and p.rng.state==rng and p.plays==[0,0])
    click.position=p.View.DECK_FULL.get_center();p.handle(g,click);assert(p.deck_full)
    click.position=p.View.DECK_REMAINING.get_center();p.handle(g,click);assert(not p.deck_full)
    press.pressed=false;p.handle(g,press);assert(not p.details_held)
    print("PASS: four shop offers, paid-pack resume, choose exactly one, hand level +1, no double spending, full-row replacement, skip, stable packs on reroll, private rival purchases, autoplay, remaining/full deck counts and safe Space inspection")
    quit()
