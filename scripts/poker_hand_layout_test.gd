extends SceneTree
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false)
    g.royal_card_art="--tuin" in OS.get_cmdline_user_args();g.apply_options()
    AudioServer.set_bus_mute(0,true)
    var p=g.poker
    p.path="user://fan-check.cfg";p.profile_path="user://fan-record.cfg"
    p.enter(g,true,101);p.help_open=false;p.leave_shop();p.side=0
    p.travel.reset()
    p.hand_motion.tick(p,1)
    var bounds=Rect2(310,580,980,280)
    for i in 8:
        var box=p.hand_motion.rect(p,i)
        var angle=p.hand_motion.angle(p,i)
        for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
            var point=box.get_center()+(corner*box.size/2).rotated(angle)
            assert(bounds.has_point(point),str([i,point]))
        # Test the exposed top-left corner, where the printed rank lives.
        var rank_point=box.get_center()+Vector2(-box.size.x/2+10,-box.size.y/2+14).rotated(angle)
        assert(p.hand_hit(rank_point)==i,"Incorrect overlapping-card hit: "+str(i))
    assert(p.hand_motion.angle(p,0)<0 and p.hand_motion.angle(p,7)>0)
    assert(p.View.hand_rect(0,8).end.x>p.View.hand_rect(1,8).position.x)
    p.selected=[0,3,7];p.hand_motion.sync(p);p.hand_motion.tick(p,1)
    var selected_uids=[]
    for i in p.selected:
        selected_uids.append(p.hands[0][i].uid)
        assert(p.hand_hit(p.hand_motion.rect(p,i).get_center())==i)
        assert(p.hand_motion.rect(p,i).position.distance_to(p.View.hand_rect(i,8,true).position)<2)
    var old_angle=p.hand_motion.angle(p,0)
    p.sort_hand(1)
    var selected_after=[]
    for i in p.selected:selected_after.append(p.hands[0][i].uid)
    selected_uids.sort();selected_after.sort();assert(selected_uids==selected_after)
    p.hand_motion.tick(p,1)
    for i in p.selected:assert(p.hand_hit(p.hand_motion.rect(p,i).get_center())==i)
    var controls=[p.View.PLAY,p.View.DISCARD,p.View.SORT_RANK,p.View.SORT_SUIT]
    for i in controls.size():
        assert(controls[i].grow(5).end.y<940)
        assert(not controls[i].intersects(p.View.DECK))
        for j in range(i+1,controls.size()):assert(not controls[i].intersects(controls[j]))
    p.pressed_card=p.selected[0];p.dragging=true;p.drag_position=Vector2(700,600)
    p.finish_drag(g,Vector2(1430,600));assert(not p.dragging)
    p.hand_motion.tick(p,1)
    for i in p.selected:assert(p.hand_motion.rect(p,i).position.distance_to(p.View.hand_rect(i,8,true).position)<2)
    var before=p.scores.duplicate()
    var click=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true;click.position=p.View.PLAY.get_center()
    p.handle(g,click);assert(p.phase=="counting" and p.plays[0]==1 and p.scores[0]>=before[0])
    assert(p.pending.origins.size()==3)
    print("PASS: fanned cards stay in bounds, rotated corner hit tests, overlap layering, selection/sort/return motion, grouped controls and playing from the new layout")
    quit()
