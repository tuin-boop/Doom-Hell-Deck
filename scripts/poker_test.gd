extends SceneTree
const R=preload("res://scripts/poker_rules.gd")
const S=preload("res://scripts/poker_scoring.gd")
const J=preload("res://scripts/poker_jokers.gd")
const AI=preload("res://scripts/poker_ai.gd")
func _initialize():run.call_deferred()
func cards(ranks: Array,suits: Array=[]) -> Array:
    var out=[]
    for i in ranks.size():out.append(R.card(ranks[i],suits[i] if not suits.is_empty() else i%4,i))
    return out
func ctx(ids: Array=[]) -> Dictionary:
    return {"jokers":ids,"round_play":1,"total_play":1,"behind":false,"discarded":0}
func run():
    assert(R.deck().size()==52)
    var examples=[[2,5,8,11,14],[2,2,7,9,13],[2,2,7,7,13],[3,3,3,7,9],[2,3,4,5,6],[2,5,8,11,14],[3,3,3,7,7],[3,3,3,3,9],[10,11,12,13,14]]
    for kind in examples.size():
        var hand=cards(examples[kind],[0,0,0,0,0] if kind in [5,8] else [])
        assert(R.evaluate(hand).kind==kind,str(kind))
        hand.reverse()
        assert(R.evaluate(hand).kind==kind)
    assert(R.evaluate(cards([14,2,3,4,5])).kind==4)
    assert(R.evaluate(cards([14,2,3,4,6])).kind==0)
    assert(R.evaluate(cards([7,7,7,7,7])).kind==9)
    assert(R.evaluate(cards([7,7,7,7,7],[0,0,0,0,0])).kind==11)
    assert(R.evaluate(cards([7,7,7,3,3],[0,0,0,0,0])).kind==10)
    assert(R.evaluate([]).is_empty())
    assert(R.evaluate(cards([2,3,4,5,6,7])).is_empty())
    var pair=cards([5,5,13],[0,1,2])
    assert(S.score(pair,[],ctx()).score==40)
    assert(S.score(pair,[],ctx([0])).score==120)
    assert(S.score(pair,[],{"boss":R.BOSSES[5]}).score==15)
    assert(S.score(cards([11]),[],{"boss":R.BOSSES[6]}).score==5)
    assert(S.score(cards([4],[2]),[],{"boss":R.BOSSES[8]}).score==5)
    assert(S.score(cards([4],[3]),[],{"boss":R.BOSSES[9]}).score==5)
    assert(S.score(cards([2]),[],ctx()).score==7)
    assert(S.score(cards([14]),[],ctx()).score==16)
    assert(S.score(pair,[],{"boss":R.BOSSES[0]}).score==0)
    assert(S.score(pair,[],{"boss":R.BOSSES[1]}).score==30)
    assert(S.score(pair,[],{"boss":R.BOSSES[3],"used":[1]}).score==0)
    assert(S.score(pair,[],{"boss":R.BOSSES[4],"used":[0]}).score==0)
    var mixed=cards([5,5],[0,1])
    assert(S.score(mixed,[],ctx([0,21])).score==210)
    assert(S.score(mixed,[],ctx([21,0])).score==150)
    var chance=ctx([3]);chance.editions={3:1}
    # Three misses score 40; one hit scores (20+50)*(2+20)=1540.
    assert(S.score(mixed,[],chance).score==415)
    var enhanced=cards([5,5]);enhanced[0].enhancement="echo"
    assert(S.score(enhanced,[],ctx()).score==50)
    assert(S.score(enhanced,[],ctx([56])).score==80)
    var fixture={"kind":3,"played":cards([3,3,3],[0,1,2]),"scored":cards([3,3,11,12,4,4],[0,0,2,2,3,3]),"kept":cards([2,4,8,10]),"joker_count":5,"last_kind":1,"round_play":3,"total_play":4,"discarded":3,"behind":true}
    for id in J.IDS:
        var input=fixture.duplicate(true)
        if id==5:input.kind=4
        if id==330:input.played=cards([3])
        if id==345:input.round_play=4
        if id==350:input.kind=6
        if id==352:input.money=12
        if id==353:input.scored.append(R.card(7,0,900))
        if id==354:input.scored.append(R.card(13,0,901))
        if id==356:input.scored=cards([3,3])
        var effect=J.trigger(id,input,2 if id in [347,355] else 0)
        assert(effect.active,"Joker failed: "+str(id))
        assert(not J.description(id).is_empty())
    var rng=RandomNumberGenerator.new();rng.seed=1234
    var hand=cards([2,2,5,7,9,11,13,14])
    var before=hand.duplicate(true)
    var plan=AI.best(hand,ctx([330]))
    assert(plan.indices.size()>=1 and plan.indices.size()<=5)
    assert(hand==before)
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false)
    AudioServer.set_bus_mute(0,true)
    var m=g.hell_meld
    var monster_state=str([m.hands,m.side,m.turns])
    var p=g.poker
    p.path="user://test-poker.cfg";p.profile_path="user://test-poker-profile.cfg"
    p.enter(g,true,20261203);p.help_open=false
    assert(p.offers[0].size()==4 and p.offers[1].size()==4 and p.money==[8,6] and p.jokers==[[],[]])
    p.leave_shop()
    assert(p.hands[0].size()==8 and p.hands[1].size()==8)
    assert(p.decks[0].size()>=52 and p.decks[1].size()>=52)
    var rounds=0
    for step in 400:
        if p.phase=="play":
            if p.boss_intro:p.acknowledge_boss()
            var owner=p.side
            var best=AI.best(p.hands[owner],p.context(owner))
            assert(p.play(owner,best.indices))
            assert(not p.play(owner,best.indices))
            # Resume the saved count: committed points must not be added twice.
            var score_before=p.scores.duplicate()
            assert(p.load_run())
            assert(p.scores==score_before and p.phase=="counting")
            p.finish_count()
            assert(p.scores==score_before or p.phase in ["round_result","stage_result","game_over"])
        elif p.phase in ["round_result","stage_result","game_over"]:
            if p.is_boss_defeating():p.tick(g,3.3)
            rounds+=1
            assert((p.plays[0]>=1 and p.plays[0]<=p.play_limit(0) and p.plays[1]==0) if p.solo_boss else p.plays==[p.play_limit(0),p.play_limit(1)])
            if p.phase=="game_over":p.begin(g,20261203+rounds);p.help_open=false
            else:p.advance(g)
        elif p.phase=="shop":
            assert(p.offers[0].size()==4 and p.offers[1].size()==(0 if p.solo_boss else 4))
            p.money=[30,30]
            for purchase in 2:
                p.shop_ai(0)
                if p.Upgrades.busy(p):p.tick(g,2.2)
            assert(p.shop_counts[0]<=2 and p.money[0]>=0)
            if p.solo_boss:assert(p.boss_id>=0)
            else:assert(p.boss_id<0)
            p.leave_shop()
        if rounds>=25:break
    assert(rounds>=25,str(rounds))
    assert(str([m.hands,m.side,m.turns])==monster_state)
    # A tie replays without awarding money and preserves the boss.
    p.solo_boss=false;p.boss_target=0;p.phase="play";p.scores=[100,100];p.wins=[0,0];p.boss_id=0;p.round_number=3
    var wallet=p.money.duplicate()
    p.settle_round();assert(p.result.winner==-1 and p.money==wallet)
    p.advance(g);assert(p.boss_id==0 and p.round_number==3)
    # Both sides must meet the variety goal.
    p.boss_id=7;p.scores=[100,200];p.used=[[1],[1,2]];p.wins=[0,0]
    p.settle_round();assert(p.scores==[75,200])
    p.go_home(g);assert(g.modal=="home")
    g.frontend.click(g,g.frontend.Modes.PLAY.get_center())
    assert(g.modal=="poker" and p.phase=="round_result")
    p.go_home(g)
    g.frontend.click(g,g.frontend.Modes.NEW.get_center());assert(g.frontend.poker_restart_confirm)
    g.frontend.click(g,Vector2(800,470));assert(not g.frontend.poker_restart_confirm and g.modal=="home")
    p.show_help(g,true)
    var space=InputEventKey.new();space.keycode=KEY_SPACE;space.pressed=true
    p.handle(g,space);assert(g.modal=="home")
    p.enter(g,true,5);p.help_open=false;p.leave_shop();p.side=0
    p.travel.reset()
    var click=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true
    click.position=p.View.hand_rect(0,8).get_center();p.handle(g,click)
    click.pressed=false;p.handle(g,click);assert(p.selected==[0])
    p.pressed_card=0;p.dragging=true;p.paused=true;p.finish_drag(g,p.View.TABLE.get_center())
    assert(p.plays[0]==0 and not p.dragging)
    p.paused=false;p.jokers[0]=[0,21]
    click.pressed=true;click.position=p.View.joker_rect(0,0).get_center();p.handle(g,click)
    click.position=p.View.joker_rect(0,1).get_center();p.handle(g,click);assert(p.jokers[0]==[21,0])
    p.money=[50,50];p.prepare_shop(g);p.jokers[0]=[0,1,2,3,4]
    p.offers[0][0]={"type":"joker","id":340,"edition":3,"cost":8}
    assert(not p.buy(0,0));assert(p.buy(0,0,2));assert(p.jokers[0].size()==5 and p.jokers[0][2]==340 and p.editions[0][340]==3)
    p.offers[0][1]={"type":"card","card":R.card(5,2,-1),"cost":4}
    assert(p.buy(0,1));assert(p.decks[0].size()==53 and p.decks[1].size()==52)
    assert(not p.buy(0,2))
    var other_offers=p.offers[1].duplicate(true)
    p.shop_counts[0]=0;assert(p.reroll(g,0));assert(p.offers[1]==other_offers)
    # Exercise the real counting/CPU tick path, rather than only skipping traces.
    p.begin(g,99);p.help_open=false;p.leave_shop();p.autoplay=true
    for step in 2000:
        p.tick(g,1.0)
        if p.phase in ["round_result","stage_result","game_over"]:break
    assert(p.plays==[4,4] and p.phase=="round_result")
    print("PASS: Poker hands, ",J.IDS.size()," Joker abilities, exact chance previews, AI, 25 duel rounds, shops, bosses, independent saves and count resume")
    quit()
