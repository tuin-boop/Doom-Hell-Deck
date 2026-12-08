extends SceneTree
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://duplicate-test.cfg";p.profile_path="user://duplicate-profile.cfg"
    p.enter(g,true,101);p.help_open=false;p.jokers=[[0,5,7,305,56],[1,2,330]]
    for seed in 100:
        p.rng.seed=seed+2000
        for owner in 2:
            var offers=p.make_offers(g,owner);var seen={}
            for item in offers:
                var choices=item.options if item.type=="pack" and item.kind=="joker" else [item] if item.type=="joker" else []
                for choice in choices:
                    assert(choice.id not in p.jokers[owner] and not seen.has(choice.id))
                    seen[choice.id]=true
    p.offers[0]=p.make_offers(g,0);p.money[0]=8
    p.offers[0][2]={"type":"pack","kind":"joker","cost":4,"options":[{"type":"joker","id":0,"edition":2,"cost":0},{"type":"joker","id":5,"edition":0,"cost":0}]}
    var state=p.rng.state
    assert(p.buy(0,2))
    assert(p.money[0]==4 and p.shop_counts[0]==1 and p.rng.state==state)
    var ids=p.pack_state.options.map(func(item):return item.id)
    assert(ids[0]!=ids[1] and ids.all(func(id):return id not in p.jokers[0] and id!=57))
    var choices=p.pack_state.options.duplicate(true);p.save();assert(p.load_run() and p.pack_state.options==choices)
    p.pack_state.options[0].id=0;p.pack_state.selected=0;p.save();assert(p.load_run())
    assert(p.pack_state.options[0].id not in p.jokers[0] and p.pack_state.selected==-1 and p.money[0]==4 and p.shop_counts[0]==1)
    assert(p.Shop.usable(p,0,{"type":"joker_upgrade","id":0}),"Upgrade packs intentionally target owned Jokers")
    var boss=load("res://scripts/poker_boss_result.gd")
    p.result={"winner":0,"boss":"THE LOCKSMITH","penalties":[0,0]};p.phase="round_result"
    assert(boss.title(p)=="BOSS DEFEATED!" and boss.status(p).contains("ended"))
    p.result.winner=-1;assert(boss.status(p).contains("stays active"))
    p.result.winner=1;p.phase="game_over";assert(boss.status(p).contains("run ends"))
    g.modal="home"
    print("PASS: 200 owner-specific shops exclude owned/duplicate Jokers; legacy/pending pack repair preserves RNG, cost, editions and resume; owned-Joker upgrades remain valid; boss win/loss/draw statuses")
    quit()
