extends SceneTree
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://selection-fan.cfg";p.profile_path="user://selection-fan-record.cfg"
    p.enter(g,true,101);p.help_open=false;p.leave_shop();p.side=0;p.travel.reset();p.clear_age=99
    p.hand_motion.tick(p,1)
    for selection in [[2,3],[3,2],[0,1,2,3,4]]:
        p.selected=selection;p.hand_motion.sync(p);p.hand_motion.tick(p,1)
        for i in 8:
            var box=p.hand_motion.rect(p,i);var angle=p.hand_motion.angle(p,i)
            # Rank/suit strip stays visible and clickable, even under neighbours.
            for corner in [Vector2(12,18),Vector2(15,43)]:
                var point=box.get_center()+(-box.size/2+corner).rotated(angle)
                assert(p.hand_hit(point)==i,str([selection,i,corner]))
            assert(is_equal_approx(angle,p.View.hand_angle(i,8,false)))
        var right=p.hand_motion.rect(p,3)
        var overlap=right.get_center()+Vector2(-right.size.x/2+10,0).rotated(p.hand_motion.angle(p,3))
        assert(p.hand_hit(overlap)==3)
    var chosen=[]
    for i in p.selected:chosen.append(p.hands[0][i].uid)
    p.sort_hand(1);p.hand_motion.tick(p,1)
    var after=[]
    for i in p.selected:after.append(p.hands[0][i].uid)
    chosen.sort();after.sort();assert(chosen==after)
    print("PASS: raised fan preserves rank/suit corners, click-order-independent overlap/hit tests, unchanged fan angles, sort selection identity")
    quit()
