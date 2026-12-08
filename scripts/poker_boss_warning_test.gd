extends SceneTree
const R=preload("res://scripts/poker_rules.gd")
const S=preload("res://scripts/poker_scoring.gd")
func _initialize():run.call_deferred()
func flush_cards() -> Array:
    var result=[]
    for i in 5:result.append(R.card([2,5,8,10,13][i],1,800+i))
    return result
func run():
    var cards=flush_cards()
    assert(R.evaluate(cards).kind==5)
    for boss in R.BOSSES:
        assert(S.score(cards,[],{"boss":boss,"used":[]}).score>0)
        var repeat=S.score(cards,[],{"boss":boss,"used":[5]})
        assert((repeat.score==0)==(boss.kind=="repeat"))
    assert(S.score(cards,[],{"boss":R.BOSSES[4],"used":[1]}).warning.contains("Oathkeeper"))
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://boss-warning.cfg";p.profile_path="user://boss-warning-record.cfg"
    p.enter(g,true,101);p.help_open=false;p.boss_id=3;p.round_number=3;p.start_round()
    assert(p.boss_intro and not p.can_act() and not p.guide_allowed())
    var rng=p.rng.state;var hands=p.hands.duplicate(true);var cpu_wait=p.cpu_wait
    p.tick(g,2)
    assert(p.rng.state==rng and p.hands==hands and p.cpu_wait==cpu_wait and p.plays==[0,0])
    assert(not p.play(0,[0]) and not p.discard(0,[0]))
    p.save();assert(p.load_run() and p.boss_intro)
    p.tick(g,0.5)
    var enter=InputEventKey.new();enter.keycode=KEY_ENTER;enter.pressed=true;p.handle(g,enter)
    assert(not p.boss_intro);p.save();assert(p.load_run() and not p.boss_intro)
    for turn in 3:
        p.side=0;p.clear_age=99;p.travel.reset();p.hands[0]=flush_cards();p.selected=[0,1,2,3,4]
        var before=p.scores[0];var preview=p.preview(p.selected)
        if turn>0:
            assert(preview.score==0 and preview.warning.contains("Locksmith"))
            assert(p.guide_info().text.contains("Locksmith"))
        assert(p.play(0,[0,1,2,3,4]))
        assert((p.pending.result.score==0)==(turn>0))
        p.finish_count()
        if turn>0:assert(p.scores[0]==before and p.last_hand_warning.contains("Locksmith"))
        else:assert(p.scores[0]>before)
    p.side=0;p.clear_age=99;p.selected=[]
    assert(p.guide_info().text.contains("Locksmith"))
    assert(not p.Jokers.description(40).contains("CPU") and not p.Jokers.description(40).contains("average"))
    print("PASS: Flush scores under every first-use boss rule; Locksmith repeats explain zero, Oathkeeper restriction, intro pauses gameplay, saved acknowledgement, early warning, no duplicate points, natural Joker copy")
    quit()
