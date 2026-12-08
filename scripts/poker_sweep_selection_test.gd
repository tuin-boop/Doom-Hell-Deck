extends SceneTree
func _initialize():run.call_deferred()
func press(p,g,point):
    var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=point;p.handle(g,e)
func motion(p,g,point):
    var e=InputEventMouseMotion.new();e.position=point;e.button_mask=MOUSE_BUTTON_MASK_LEFT;p.handle(g,e)
func release(p,g,point):
    var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=point;p.handle(g,e)
func point(p,index):
    var box=p.hand_motion.rect(p,index)
    return box.get_center()+Vector2(-55,0)
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    g.royal_card_art="--tuin" in OS.get_cmdline_user_args();g.apply_options()
    var p=g.poker;p.path="user://sweep-test.cfg";p.profile_path="user://sweep-record.cfg"
    p.enter(g,true,101);p.help_open=false;p.leave_shop();p.side=0;p.travel.reset();p.clear_age=99;p.hand_motion.tick(p,1)
    var before=[p.rng.state,p.scores.duplicate(),p.money.duplicate(),p.plays.duplicate(),p.discards.duplicate()]
    # One large motion must select all cards crossed, not just its endpoint.
    var start=point(p,0);var end=point(p,3)
    press(p,g,start);motion(p,g,end)
    assert(p.sweeping and not p.dragging and p.selected==[0,1,2,3])
    p.hand_motion.tick(p,0.2)
    motion(p,g,start);assert(p.selected==[0,1,2,3])
    release(p,g,start);assert(not p.sweeping and not p.dragging and p.pressed_card<0 and p.selected==[0,1,2,3])
    assert([p.rng.state,p.scores,p.money,p.plays,p.discards]==before)
    # Starting on selected cards sweeps them off; backtracking never toggles twice.
    p.hand_motion.tick(p,1);start=point(p,3);end=point(p,0)
    press(p,g,start);motion(p,g,end);assert(p.selected.is_empty());motion(p,g,start);release(p,g,start);assert(p.selected.is_empty())
    p.hand_motion.tick(p,1)
    press(p,g,point(p,7));motion(p,g,point(p,0));release(p,g,point(p,0))
    assert(p.selected==[7,6,5,4,3] and p.phase=="play")
    # Sorting keeps the selected identities after a sweep.
    var ids=[]
    for i in p.selected:ids.append(p.hands[0][i].uid)
    p.sort_hand(1);p.hand_motion.tick(p,1)
    var sorted_ids=[]
    for i in p.selected:sorted_ids.append(p.hands[0][i].uid)
    ids.sort();sorted_ids.sort();assert(ids==sorted_ids)
    # A click still toggles one card.
    p.selected=[];p.hand_motion.tick(p,1);start=point(p,1)
    press(p,g,start);release(p,g,start);assert(p.selected==[1])
    # Upward dragging an already-selected group retains drag-to-play.
    p.selected=[1,2];p.hand_motion.tick(p,1);start=point(p,1)
    press(p,g,start);motion(p,g,start+Vector2(0,-65))
    assert(p.dragging and not p.sweeping and p.selected==[1,2])
    motion(p,g,p.View.TABLE.get_center());release(p,g,p.View.TABLE.get_center())
    assert(p.phase=="counting" and p.pending.cards.size()==2 and p.plays[0]==1)
    print("PASS: fast bidirectional sweep selection/removal, no backtrack toggling, five-card limit, stable raised hit regions, sorting/clicks, drag-to-play preserved, no resource/RNG changes")
    quit()
