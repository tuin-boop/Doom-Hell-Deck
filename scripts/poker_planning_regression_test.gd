extends SceneTree
const Planner=preload("res://scripts/poker_shop_ai.gd")
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.begin(g,2028638943);p.help_open=false
    p.stage=8;p.solo_boss=true;p.boss_id=p.Solo.decree(8);p.boss_target=p.Solo.target(8)
    p.money=[100,100];p.levels[0]=[4,10,9,5,5,4,8,3,1,1,1,1]
    p.jokers[0]=[305,352,7,1,310];p.editions[0]={7:3};p.progress[0]={1:3.0};p.joker_boosts[0]={305:3,352:2,7:1}
    var item={"type":"joker","id":5,"edition":0,"cost":6}
    var before=[p.jokers.duplicate(true),p.editions.duplicate(true),p.progress.duplicate(true),p.joker_boosts.duplicate(true),p.money.duplicate(),p.rng.state]
    var start=Time.get_ticks_usec()
    var plan=Planner.item_plan(p,0,item)
    print("Stage 8 uncharged Professor replacement value: ",plan.value," / slot ",plan.replace," / ",(Time.get_ticks_usec()-start)/1000.0,"ms")
    assert(plan.value<=0,"Do not throw away the strong boss build for an uncharged Professor")
    assert(before==[p.jokers,p.editions,p.progress,p.joker_boosts,p.money,p.rng.state])
    p.hands=[[],[]];p.piles=[[],[]];p.jokers[1]=[0,25,340];p.money[1]=999
    assert(Planner.item_plan(p,0,item)==plan)
    # Replacements also have to protect accumulated growth and stamps.
    p.jokers[0]=[1,5,25,310,340];p.progress[0]={1:3.0,5:10};p.joker_boosts[0]={1:3,5:3}
    plan=Planner.item_plan(p,0,{"type":"joker","id":355,"edition":0,"cost":6})
    assert(plan.value<=0)
    # A genuine immediate upgrade still replaces a weak full-row Joker.
    p.jokers[0]=[330,347,349,355,315];p.progress[0]={};p.joker_boosts[0]={};p.editions[0]={}
    plan=Planner.item_plan(p,0,{"type":"joker","id":310,"edition":0,"cost":8})
    assert(plan.value>0 and plan.replace>=0)
    # The new multiplier and mixed Prismatic effects belong before pure ×Mult.
    assert(Planner.ordered([310,356,0,25],{0:3})==[25,0,310,356])
    print("PASS: stage-8 Professor regression, retained growth/stamps, worthwhile replacement, fair deterministic projections and multiplier ordering")
    quit()
