extends SceneTree
const Idle=preload("res://scripts/poker_idle_motion.gd")
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://idle-cards-test.cfg";p.profile_path="user://idle-cards-profile.cfg";p.enter(g,true,101);p.help_open=false;p.leave_shop();p.side=0;p.travel.reset();p.hand_motion.sync(p,false,true)
    var before=p.rng.state;var uid=p.hands[0][0].uid
    p.hand_motion.tick(p,1);var first=p.hand_motion.rect(p,0);var angle=p.hand_motion.angle(p,0)
    p.hand_motion.tick(p,0.7);var next=p.hand_motion.rect(p,0)
    assert(first!=next and angle!=p.hand_motion.angle(p,0) and first.size==next.size)
    var base=p.View.hand_rect(0,8)
    assert(next.position.distance_to(base.position)<2 and absf(p.hand_motion.angle(p,0)-p.View.hand_angle(0,8))<0.007)
    for i in 8:
        var box=p.hand_motion.rect(p,i);var a=p.hand_motion.angle(p,i)
        var rank=box.get_center()+Vector2(-box.size.x/2+10,-box.size.y/2+14).rotated(a)
        assert(p.hand_hit(rank)==i)
    assert(Idle.sample(2,uid)!=Idle.sample(2,p.hands[0][1].uid))
    var sixty=0.0;var fast=0.0
    for i in 60:sixty+=1.0/60
    for i in 144:fast+=1.0/144
    assert(Idle.sample(sixty,uid).distance_to(Idle.sample(fast,uid))<0.00001)
    for i in 600:
        var drift=Idle.sample(i*0.016,uid)
        assert(absf(drift.x)<=0.45 and absf(drift.y)<=1.6 and absf(drift.z)<=0.0065)
    p.selected=[0,3];p.hand_motion.tick(p,1)
    for i in p.selected:assert(p.hand_motion.rect(p,i).position.y<base.position.y-35)
    var clock=p.hand_motion.idle_clock;p.paused=true;p.tick(g,1);assert(p.hand_motion.idle_clock==clock)
    assert(p.rng.state==before)
    print("PASS: subtle distinct card wobble, bounded rigid transforms/no scaling, moving printed-rank hitboxes, raised selections, pause freeze, 60/144Hz agreement and no gameplay RNG changes")
    quit()
