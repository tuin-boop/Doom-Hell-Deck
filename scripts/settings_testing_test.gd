extends SceneTree
const Filter=preload("res://scripts/card_render_filter.gd")
const Testing=preload("res://scripts/poker_testing.gd")
func _initialize():run.call_deferred()
func key(code: int) -> InputEventKey:
    var e=InputEventKey.new();e.keycode=code;e.pressed=true;return e
func snap(g,name: String) -> void:
    g.queue_redraw();await create_timer(0.12).timeout;await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://captures/"+name+".png")
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var f=g.frontend;var menu=f.settings;var p=g.poker
    assert(not g.card_antialiasing and not Filter.enabled)
    f.skins.equip(g,4);menu.open(g);menu.tab=0
    var texture=preload("res://scripts/crisp_poker_face.gd").face(14,0)
    assert(Filter.card(texture)==texture)
    menu.click(g,f,menu.option_box(0).get_center())
    assert(g.card_antialiasing and Filter.enabled)
    if RenderingServer.get_current_rendering_method()!="gl_compatibility":assert(root.msaa_2d==Viewport.MSAA_4X)
    assert(Filter.card(texture)==texture) # No linear filtering of card interiors.
    var edge=Filter.mesh(texture,Rect2(Vector2.ZERO,texture.get_size()),Vector2(171,237))
    assert(edge!=null and edge.get_surface_count()==1)
    assert(Filter.mesh(texture,Rect2(Vector2.ZERO,texture.get_size()),Vector2(171,237))==edge)
    g.card_antialiasing=false;g.load_view_setting();assert(g.card_antialiasing)
    menu.click(g,f,menu.option_box(0).get_center());assert(not Filter.enabled and Filter.card(texture)==texture)
    assert(root.msaa_2d==Viewport.MSAA_DISABLED and g.crisp_card_art)
    menu.tab=2;menu.click(g,f,menu.GENERAL_SAVE.get_center());assert(f.saves_open)
    f.saves_open=false;menu.back(g);assert(g.modal=="home")
    p.enter(g,true,714);p.help_open=false;p.run_score=123
    p.paused=true;p.handle(g,click(Vector2(720,512)));assert(g.modal=="options" and menu.return_to=="poker")
    f.handle(g,key(KEY_ESCAPE));assert(g.modal=="poker" and p.paused)
    var deck=p.decks[0].duplicate(true)
    p.jokers[0]=[347];p.progress[0][347]=6
    for i in 3:Testing.skip_round(g,p)
    assert(p.solo_boss and p.stage==1 and p.phase=="shop" and p.wins[0]==3)
    assert(p.run_score==123 and p.jokers[0]==[347] and p.decks[0]==deck and not p.paused)
    p.leave_shop();assert(p.boss_intro)
    p.handle(g,key(KEY_F7));assert(p.stage==2 and p.solo_boss and p.phase=="shop" and not p.boss_intro)
    assert(p.pending.is_empty() and not p.travel.busy() and p.sound_cues.is_empty() and p.run_score==123)
    # F6 beats a boss through normal progression, without fabricating run points.
    p.handle(g,key(KEY_F6));assert(p.stage==3 and not p.solo_boss and p.run_score==123)
    for c in "ogreboss":
        var e=key(0);e.unicode=c.unicode_at(0);p.handle(g,e)
    assert(p.solo_boss and p.stage==3)
    p.alive=false;p.phase="game_over";Testing.next_boss(g,p);Testing.skip_round(g,p)
    assert(p.stage==3 and p.phase=="game_over" and not p.alive)
    if "--capture-settings" in OS.get_cmdline_user_args():
        g.fullscreen=false;g.apply_options();g.ui_help.hide();menu.open(g);menu.tab=0
        await snap(g,"settings-graphics-sharp")
        menu.click(g,f,menu.option_box(0).get_center());await snap(g,"settings-graphics-smooth")
        for i in range(1,4):menu.tab=i;await snap(g,"settings-"+str(i))
        # Render every skin with smoothing enabled, then disabled.
        for enabled in [true,false]:
            g.card_antialiasing=enabled;g.apply_options()
            for skin in 7:f.skins.equip(g,skin);menu.tab=0;g.queue_redraw();await RenderingServer.frame_post_draw
    print("PASS: Graphics persistence/filter/MSAA, tabs/save tools, paused Poker return; F6 normal progression, F7 boss jump, typed cheat, build/score preservation and ended-run guard")
    quit()
func click(point: Vector2) -> InputEventMouseButton:
    var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=point;return e
