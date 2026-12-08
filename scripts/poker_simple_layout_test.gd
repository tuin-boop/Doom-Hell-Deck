extends SceneTree
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://simple-layout.cfg";p.profile_path="user://simple-layout-record.cfg"
    p.enter(g,true,101);p.help_open=false;p.leave_shop();p.travel.reset();p.side=0;p.clear_age=99
    p.jokers=[[0,25,300,21,310],[2,4,335,1,340]];p.hand_motion.tick(p,1)
    var v=p.View
    assert(v.hand_rect(0,8).size==Vector2(164,224) and v.joker_rect(0,0).size==Vector2(174,218))
    var all=Rect2(0,0,1440,940)
    for i in 5:
        var own=v.joker_rect(0,i);var other=v.joker_rect(1,i)
        assert(all.encloses(own) and all.encloses(other) and not own.intersects(v.TABLE))
        assert(not own.intersects(v.hand_rect(0,8)))
        assert(Rect2(36,214,240,166).encloses(other))
    var click=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true;click.position=v.HELP.get_center()
    var before=[p.rng.state,p.scores.duplicate(),p.hands.duplicate(true),p.cpu_wait]
    p.handle(g,click);assert(p.details_held and p.details_mouse_held)
    p.tick(g,1);assert(p.details_slide==1 and [p.rng.state,p.scores,p.hands,p.cpu_wait]==before)
    click.pressed=false;p.handle(g,click);assert(not p.details_held and not p.details_mouse_held)
    p.tick(g,1);assert(p.details_slide==0)
    # Pointer release outside the button must also release the held inspector.
    click.pressed=true;p.handle(g,click);click.pressed=false;click.position=Vector2(1000,500);p.handle(g,click)
    assert(not p.details_held)
    assert(not p.guide_allowed())
    var head=g.get_node("TipHead");head._process(0.1)
    assert(head.view.render_target_update_mode==SubViewport.UPDATE_DISABLED and not head.speech.player.playing)
    # Card texture lookup is shared by compact CPU portraits and full-size Jokers.
    for id in p.Jokers.IDS:assert(g.hell_meld.support.texture_for(g,g.hell_meld,id)!=null)
    print("PASS: larger hand/Jokers, compact rival row bounds, inspector hold/release outside target, gameplay pause, no Poker Ogre/speech, all active Joker portraits")
    quit()
