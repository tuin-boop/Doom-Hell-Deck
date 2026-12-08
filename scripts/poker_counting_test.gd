extends SceneTree
const R=preload("res://scripts/poker_rules.gd")
const S=preload("res://scripts/poker_scoring.gd")
const J=preload("res://scripts/poker_jokers.gd")
func _initialize():run.call_deferred()
func run():
    var cards=[R.card(5,0,10),R.card(5,2,11),R.card(13,1,12),R.card(2,0,13),R.card(9,3,14)]
    var context={"jokers":[0,2,4,305,335,56],"round_play":1,"total_play":1}
    var value=S.score(cards,[],context)
    var hits={}
    for e in value.events:
        if e.kind=="joker" and e.active:
            if not hits.has(e.id):hits[e.id]=[]
            hits[e.id].append(e)
    assert(hits[0][0].scope=="hand" and hits[0][0].targets==[0,1])
    assert(hits[2].size()==1 and hits[2][0].targets==[0])
    assert(hits[4][0].targets==[1] and hits[335][0].targets==[1])
    assert(hits[305].size()==2 and hits[305][0].targets==[0] and hits[305][1].targets==[1])
    assert(hits[305][0].label=="+30 CHIPS")
    assert(value.events.any(func(e):return e.kind=="retrigger" and e.targets==[0]))
    # Trace splitting must never change scoring, chance rolls or progression.
    for id in J.IDS:
        for edition in 5:
            var input={"jokers":[id,0],"editions":{id:edition},"progress":{1:1.6},"round_play":3,"total_play":4,"discarded":2,"behind":true}
            var a=RandomNumberGenerator.new();a.seed=730+id
            var b=RandomNumberGenerator.new();b.seed=730+id
            var traced=S.score(cards,[],input,a,true)
            var silent=S.score(cards,[],input,b,false)
            assert(traced.score==silent.score and traced.cash==silent.cash and traced.updates==silent.updates,str([id,edition]))
    var debuffed=S.score(cards,[],{"jokers":[2,4],"boss":R.BOSSES[1]})
    assert(not debuffed.events.any(func(e):return e.kind=="joker" and e.id==2 and e.active))
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false)
    AudioServer.set_bus_mute(0,true)
    var p=g.poker
    p.path="user://counting-test.cfg";p.profile_path="user://counting-record.cfg"
    p.enter(g,true,18);p.help_open=false;p.leave_shop();p.side=1;p.jokers[1]=[0,2]
    p.hands[1]=cards.duplicate(true)
    assert(p.play(1,[0,1]))
    var score=p.scores.duplicate()
    for i in p.pending.result.events.size():
        var e=p.pending.result.events[i]
        if e.kind=="joker" and e.id==2:
            p.count_index=i;p.count_age=0.1
            var before=p.pending.result.events[i-1]
            assert(p.count_values()==Vector2(before.chips,before.mult))
            p.count_age=0.60
            assert(p.count_values()==Vector2(e.chips,e.mult))
    p.finish_count()
    assert(p.pending.is_empty() and not p.outgoing.is_empty() and p.outgoing.owner==1)
    assert(p.side==0 and not p.can_act() and p.scores==score)
    p.tick(g,1.3)
    assert(p.outgoing.is_empty() and p.can_act() and p.scores==score)
    assert(p.hand_sentence(1)=="You have a pair.")
    p.side=0;p.clear_age=99;p.phase="play";p.hands[0]=[R.card(7,0,0),R.card(7,1,1),R.card(7,2,2),R.card(2,0,3),R.card(2,1,4)]
    p.selected=[0,1];assert(p.guide_info().text=="You have a pair.")
    p.selected=[0,1,2,3,4];assert(p.guide_info().text=="You have a full house.")
    p.boss_id=0;assert(not p.guide_allowed())
    # Poker does not expose the Ogre guide or voice controls.
    assert(not p.View.guide_box(p).intersects(Rect2(24,24,240,470)))
    var info=p.guide_info()
    p.sort_hand();assert(p.guide_info()==info)
    p.hands[0]=[R.card(10,1,0),R.card(11,1,1),R.card(12,1,2),R.card(13,1,3),R.card(14,1,4)]
    p.selected=[0,1,2,3,4];assert(p.guide_info().text=="You have a royal flush.")
    assert(p.guide_info().key!=info.key)
    p.boss_id=-1
    var head=g.get_node("TipHead")
    g.ogre_voice_muted=false
    var click=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true
    click.position=head.voice_button().get_center()
    head._input(click)
    assert(not g.ogre_voice_muted,"Poker must not expose the removed Ogre controls")
    head._process(0.1)
    assert(not head.speech.player.playing and head.view.render_target_update_mode==SubViewport.UPDATE_DISABLED)
    for name in ["BL_multhit1","BL_multhit2","BL_chips1","BL_chips2"]:assert(g.audio.sounds.has(name))
    print("PASS: targeted Joker beats, all 26 Jokers × 5 editions preserve scores, debuffs, impact-timed counters, CPU clearing, natural hand names and removed Poker Ogre controls")
    quit()
