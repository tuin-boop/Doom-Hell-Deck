extends SceneTree
const Rivals=preload("res://scripts/poker_stage_rivals.gd")
const Planner=preload("res://scripts/poker_shop_ai.gd")
func _initialize():run.call_deferred()
func player(p) -> Array:return [p.jokers[0].duplicate(),p.money[0],p.editions[0].duplicate(),p.progress[0].duplicate(),p.joker_boosts[0].duplicate(),p.levels[0].duplicate(),p.decks[0].duplicate(true),p.vouchers[0].duplicate()]
func weak_hand(p) -> Array:
    var result=[]
    for i in 8:result.append(p.Rules.card([2,2,4,6,8,10,12,14][i],i%4,500+i))
    return result
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.begin(g,103);p.help_open=false;g.modal="poker"
    assert(p.money==[8,6] and p.jokers==[[],[]] and p.rival_stage==1 and p.Rivals.level_cap(p)==2)
    assert(p.Rivals.discard_budget(p)==2)
    assert(p.grant_item(1,{"type":"level","kind":5}) and p.levels[1][5]==2)
    assert(not p.grant_item(1,{"type":"level","kind":5}) and not p.Shop.usable(p,1,{"type":"level","kind":5}))
    assert(Planner.item_plan(p,1,{"type":"level","kind":5,"cost":3}).value<0)
    p.levels[0][5]=10;assert(p.grant_item(0,{"type":"level","kind":5}) and p.levels[0][5]==11)
    # The rookie stops searching after two discards, and actually plays.
    p.start_round();p.side=1;p.hands[1]=weak_hand(p);p.discards[1]=2;p.travel.reset();p.cpu_wait=0
    assert(p.ai_discard_allowance(1)==0);p.tick(g,0.01)
    assert(p.phase=="counting" and p.plays[1]==1 and p.discards[1]==2)
    # A stage-2 rival gets one more search in the same situation.
    p.stage=2;Rivals.spawn(p);p.prepare_shop(g);p.start_round();p.side=1;p.hands[1]=weak_hand(p);p.jokers[1]=[];p.discards[1]=2;p.travel.reset();p.cpu_wait=0
    assert(p.ai_discard_allowance(1)==1);p.tick(g,0.01)
    assert(p.phase=="play" and p.plays[1]==0 and p.discards[1]==1)
    p.begin(g,103);p.help_open=false;g.modal="poker";var previous=p.opponent
    p.jokers[0]=[1,5,310];p.money[0]=44;p.editions[0]={1:3};p.progress[0]={1:2.2,5:4};p.joker_boosts[0]={5:2};p.vouchers[0]=["hand","play","discard"]
    p.jokers[1]=[1,5,310,340,56];p.progress[1]={1:3.0,5:10};p.editions[1]={1:3};p.joker_boosts[1]={1:3};p.vouchers[1]=["play"];p.levels[1].fill(9);p.money[1]=99
    var keep=player(p);p.solo_boss=true;p.phase="stage_result";p.boss_defeat_age=99;p.advance(g)
    assert(p.stage==2 and p.opponent!=previous and p.rival_stage==2 and p.jokers[1].size()==2 and p.money[1]==10)
    assert(p.progress[1].is_empty() and p.editions[1].size()==1 and p.joker_boosts[1].is_empty() and p.vouchers[1].is_empty() and p.decks[1].size()==52)
    assert(player(p)==keep)
    var cpu=[p.opponent,p.rival_style,p.jokers[1].duplicate(),p.money[1],p.levels[1].duplicate()]
    p.save();assert(p.load_run() and cpu==[p.opponent,p.rival_style,p.jokers[1],p.money[1],p.levels[1]])
    p.phase="round_result";p.result={"winner":0};p.advance(g)
    assert(cpu==[p.opponent,p.rival_style,p.jokers[1],p.money[1],p.levels[1]])
    p.phase="round_result";p.result={"winner":0,"qualifier":true};p.advance(g)
    assert(p.solo_boss and cpu==[p.opponent,p.rival_style,p.jokers[1],p.money[1],p.levels[1]])
    # A legacy save stays intact until a new stage begins.
    p.save();var file=ConfigFile.new();file.load(p.path);var data=file.get_value("poker","state")
    for field in ["rival_rules_version","rival_style","rival_stage"]:data.erase(field)
    file.set_value("poker","state",data);file.save(p.path)
    assert(p.load_run() and p.rival_rules_version==0 and p.Rivals.level_cap(p)>100 and cpu[2]==p.jokers[1])
    var names={};var themes={};var rng=p.rng.state;var budget=0
    for stage in range(1,19):
        p.stage=stage;Rivals.spawn(p)
        assert(not names.has(p.opponent));names[p.opponent]=true
        if stage<=9:assert(not themes.has(p.rival_style));themes[p.rival_style]=true
        assert(p.jokers[1].size()==(0 if stage==1 else mini(5,stage)) and p.money[1]>=budget and p.levels[1].max()<=Rivals.level_cap(p));budget=p.money[1]
        assert(p.rng.state==rng and player(p)==keep)
    # Stage training never counter-builds against the human inventory or wealth.
    var fixed=[p.opponent,p.rival_style,p.money[1],p.jokers[1].duplicate(),p.editions[1].duplicate(),p.joker_boosts[1].duplicate(),p.progress[1].duplicate(),p.levels[1].duplicate()]
    p.money[0]+=100000;p.jokers[0]=[0];p.levels[0].fill(99)
    Rivals.spawn(p)
    assert(fixed==[p.opponent,p.rival_style,p.money[1],p.jokers[1],p.editions[1],p.joker_boosts[1],p.progress[1],p.levels[1]])
    print("PASS: gentler rookie budget/cap/searching, actual novice/veteran discard behavior, fresh stage rival, preserved player build, within-stage continuity, save/legacy safety, 18 unique names/9 styles, rising loadouts, no gameplay RNG use")
    quit()
