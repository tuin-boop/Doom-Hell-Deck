extends SceneTree
const Opening=preload("res://scripts/poker_boss_opening.gd")
const Filter=preload("res://scripts/card_render_filter.gd")
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.enter(g,true,101);p.help_open=false;p.Solo.prepare(p,g);p.leave_shop()
    var state=p.rng.state;var hands=p.hands.duplicate(true)
    assert(p.boss_intro and not p.can_act())
    var rule=p.boss().rule
    assert(Opening.characters(0,rule)==0 and Opening.characters(1.3,rule)>0 and Opening.characters(20,rule)==rule.length())
    var click=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true;click.position=Vector2(10,10)
    p.handle(g,click);assert(p.boss_intro) # Initial click cannot dismiss its own entrance.
    p.tick(g,0.6);assert(p.rng.state==state and p.hands==hands and p.plays==[0,0])
    p.handle(g,click);assert(not p.boss_intro)
    var image=Image.create(8,12,false,Image.FORMAT_RGBA8);image.fill(Color.WHITE)
    var texture=ImageTexture.create_from_image(image);var source=Rect2(0,0,8,12)
    Filter.enabled=true;assert(Filter.card(texture)==texture)
    var mesh=Filter.mesh(texture,source,Vector2(80,120));assert(mesh!=null)
    var arrays=mesh.surface_get_arrays(0);var faded=0;var opaque=0
    for i in arrays[Mesh.ARRAY_VERTEX].size():
        var vertex=arrays[Mesh.ARRAY_VERTEX][i];var uv=arrays[Mesh.ARRAY_TEX_UV][i];var alpha=arrays[Mesh.ARRAY_COLOR][i].a
        if alpha==0:faded+=1
        else:
            opaque+=1
            # Interior geometry retains the exact original pixel-to-UV mapping.
            assert(Vector2(vertex.x/80,vertex.y/120).distance_to(uv)<0.00001)
    assert(faded>0 and faded==opaque and Filter.mesh(texture,source,Vector2(80,120))==mesh)
    print("PASS: typewriter timing, boss gameplay gate, click-anywhere continue, no RNG/hand changes; cached alpha fringe preserves exact interior texture mapping")
    quit()
