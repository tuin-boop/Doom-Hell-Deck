extends SceneTree
const Art=preload("res://scripts/boss_emblems.gd")
func _initialize():run.call_deferred()
func click(p,g,point: Vector2,down: bool) -> void:
    var e=InputEventMouseButton.new();e.position=point;e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down
    p.handle(g,e)
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.enter(g,true,101);p.help_open=false;p.stage=2;p.Solo.prepare(p,g);p.leave_shop();p.acknowledge_boss();p.travel.reset();p.hand_motion.reset()
    var m=p.boss_emblem;m.home=Rect2(1168,62,192,192);m.size=Vector2(192,192)
    var state=[p.rng.state,p.scores.duplicate(),p.money.duplicate(),p.hands.duplicate(true),p.plays.duplicate(),p.discards.duplicate()]
    var origin=m.center()
    click(p,g,origin,true);click(p,g,origin,false)
    assert(m.serial==1 and m.hit_age==0 and not m.pressed)
    click(p,g,origin,true)
    var motion=InputEventMouseMotion.new();motion.position=origin+Vector2(-480,210);p.handle(g,motion)
    assert(m.dragging and m.offset.length()>400 and p.selected.is_empty() and p.pressed_card==-1)
    var displaced=m.center();click(p,g,motion.position,false)
    assert(not m.pressed and not m.dragging and m.serial==1 and m.center()==displaced)
    m.tick(1.0/144);assert(m.center().distance_to(origin)>10)
    for frame in 144:m.tick(1.0/144)
    assert(m.offset.length()<0.5 and m.velocity.length()<1)
    assert(m.center().distance_to(m.home.get_center())<5)
    assert(state==[p.rng.state,p.scores,p.money,p.hands,p.plays,p.discards])
    click(p,g,m.center(),true);p.paused=true;p.tick(g,0.1);assert(not m.pressed)
    var age=m.clock;p.tick(g,0.2);assert(m.clock==age)
    p.paused=false;p.details_held=true;click(p,g,m.center(),true);assert(not m.pressed)
    p.details_held=false
    p.phase="shop";p.purchase_age=99
    m.home=Rect2(1192,75,115,115);m.size=Vector2(115,115)
    click(p,g,m.center(),true);assert(m.pressed)
    click(p,g,m.center(),false);assert(m.serial==2)
    for id in 10:
        assert(Art.texture(id)!=null and Art.sources[id].has_area())
        assert(Art.texture(id).texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST)
    for stage in range(1,10):
        p.stage=stage;assert(p.boss().name==Art.DATA[Art.index(p)][1])
    print("PASS: all ten transparent emblems, active boss identities, click/drag isolation, no click on release after drag, spring return, compact shop hit area, pause/inspector handling, RNG/save/gameplay unchanged")
    quit()
