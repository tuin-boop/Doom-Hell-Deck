extends SceneTree
const Roster=preload("res://scripts/monster_families.gd")
const Layout=preload("res://scripts/playing_card_layout.gd")
const NPC=preload("res://scripts/fantasy_opponents.gd")
func _initialize():run.call_deferred()
func run():
    var tested=0
    for original in [true,false]:
        Roster.original_16bit=original
        for id in Roster.POOL:
            var texture=Roster.texture(id)
            for size in [Vector2(112,152),Vector2(126,166),Vector2(95,143),Vector2(130,178)]:
                var layout=Layout.geometry(texture,size,original)
                var portrait: Rect2=layout.portrait
                assert(portrait.position.y>=layout.area.position.y-1)
                assert(portrait.end.y<=layout.divider-5*layout.scale)
                assert(absf(portrait.end.y-layout.area.end.y)<=1)
                assert(portrait.position.x>=layout.area.position.x-1 and portrait.end.x<=layout.area.end.x+1)
                assert(absf(portrait.get_center().x-size.x/2)<=0.5)
                if original:
                    var factor=portrait.size/layout.source.size
                    assert(is_equal_approx(factor.x,roundf(factor.x)) and is_equal_approx(factor.y,factor.x))
                tested+=1
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false)
    var p=g.poker
    p.path="user://lineup-test.cfg";p.profile_path="user://lineup-record.cfg"
    p.enter(g,true,101)
    var before=p.rng.state
    for seed_value in 100:
        var person=NPC.create(seed_value)
        assert(person.name.ends_with(" THE "+person.race))
        assert(person.id in [0,7,20])
        assert(NPC.color(person.name).get_luminance()>0.35)
    assert(p.rng.state==before)
    var name=p.opponent;p.save();assert(p.load_run() and p.opponent==name)
    var m=g.hell_meld
    var gameplay_rng=m.random.state
    m.cpu_mugshot.new_identity(m)
    assert(m.cpu_mugshot.display_name(m).contains(" THE "))
    assert(m.random.state==gameplay_rng)
    print("PASS: ",tested," portrait layouts in both styles: fixed baseline, no footer overlap, centered visible bounds, crisp integer pixel scales; named colored opponents persist without touching gameplay RNG")
    quit()
