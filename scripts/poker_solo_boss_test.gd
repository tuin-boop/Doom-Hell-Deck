extends SceneTree
const R=preload("res://scripts/poker_rules.gd")
func _initialize():run.call_deferred()
func weak_hand() -> Array:
    var result=[]
    for i in 5:result.append(R.card([2,3,4,5,7][i],i%4,900+i))
    return result
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://solo-boss-test.cfg";p.profile_path="user://solo-boss-profile.cfg";p.enter(g,true,101);p.help_open=false
    p.wins=[2,0];p.scores=[100,10];p.plays=[4,4];p.settle_round()
    assert(p.phase=="round_result" and p.result.qualifier and p.wins==[3,0] and not p.solo_boss)
    p.advance(g);assert(p.phase=="shop" and p.solo_boss and p.stage==1 and p.boss_target==1500 and p.offers[1].is_empty())
    var cpu=[p.money[1],p.jokers[1].duplicate(),p.progress[1].duplicate(true)]
    var target=p.boss_target;p.money[0]=20
    assert(p.reroll(g,0) and p.boss_target==target)
    assert(not p.buy(1,0));p.save();assert(p.load_run() and p.solo_boss and p.boss_target==target)
    p.leave_shop();assert(p.boss_intro and p.side==0 and p.hands[0].size()==8 and p.hands[1].is_empty() and p.piles[1].is_empty())
    assert(p.plays==[0,0] and p.discards[0]==4 and p.boss().kind=="five")
    assert([p.money[1],p.jokers[1],p.progress[1]]==cpu)
    p.acknowledge_boss();p.travel.reset();p.clear_age=99
    assert(not p.play(1,[0]) and not p.discard(1,[0]))
    p.hands[0]=weak_hand();p.jokers[0]=[]
    assert(p.play(0,[0]));assert(p.pending.result.score==0);p.finish_count()
    assert(p.side==0 and p.phase=="play" and p.plays==[1,0])
    for i in 3:
        p.hands[0]=weak_hand();p.travel.reset()
        assert(p.play(0,[0,1,2,3,4]));p.finish_count()
    assert(p.phase=="game_over" and not p.alive and p.result.solo_boss and p.result.target==1500)
    assert(p.pending_score.score==p.run_score and not p.available() and p.result.winner==1)
    # Exact target wins after the count, with no CPU turn, and saves resume safely.
    p.begin(g,103);p.solo_boss=true;p.boss_target=1500;p.prepare_shop(g);p.leave_shop();p.acknowledge_boss();p.travel.reset()
    p.hands[0]=weak_hand();p.scores[0]=1488;p.run_score=1488;p.jokers[0]=[]
    var money=p.money[0]
    assert(p.play(0,[0,1,2,3,4]) and p.scores[0]==1500)
    p.save();assert(p.load_run() and p.solo_boss and p.phase=="counting" and p.boss_target==1500)
    p.finish_count();assert(p.phase=="stage_result" and p.alive and p.result.winner==0 and p.plays==[1,0])
    assert(p.money[0]==money+8 and p.result.solo_boss and p.result.income==[8,0])
    p.save();assert(p.load_run() and p.phase=="stage_result" and p.money[0]==money+8)
    p.tick(g,3.3)
    p.advance(g);assert(p.stage==2 and not p.solo_boss and p.boss_target==0 and p.wins==[0,0] and p.offers[1].size()==4 and p.boss_id==-1)
    # Legacy stage-win saves get the mandatory boss before advancing.
    p.phase="stage_result";p.solo_boss=false;p.advance(g);assert(p.stage==2 and p.solo_boss and p.boss_target==3500)
    var previous=0
    for stage in range(1,30):
        assert(p.Solo.target(stage)>previous);previous=p.Solo.target(stage)
    # Fresh duels no longer attach shared boss modifiers to rounds 3 and 5.
    p.solo_boss=false;p.round_number=3;p.prepare_shop(g);assert(p.boss_id==-1)
    p.round_number=5;p.prepare_shop(g);assert(p.boss_id==-1)
    g.modal="home"
    print("PASS: mandatory duel-to-prep-to-solo-to-stage flow; fixed rising targets, no CPU actions/shop/cards, rule/4 plays/4 discards, blocked hands, early exact-target win, four-play loss, reward/highscore and count/result saves, legacy transition, no shared duel bosses")
    quit()
