extends SceneTree
const Defeat=preload("res://scripts/poker_defeat.gd")
func _initialize():run.call_deferred()
func click(p,g,point):
    var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=point;p.handle(g,e)
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://defeat-test.cfg";p.profile_path="user://defeat-profile.cfg"
    p.enter(g,true,101);p.help_open=false;p.wins=[1,2];p.scores=[150,900];p.run_score=1234
    var state=p.rng.state
    p.settle_round()
    assert(p.phase=="game_over" and not p.alive and not p.available())
    assert(p.rng.state==state,"Cosmetic defeat must not consume gameplay RNG")
    assert(p.result.defeat_remark in Defeat.REMARKS)
    var quote=p.result.defeat_remark
    p.shuffle_age=99;assert(Defeat.visible(g,p))
    p.paused=true;assert(not Defeat.visible(g,p));p.paused=false
    p.help_open=true;assert(not Defeat.visible(g,p));p.help_open=false
    var cfg=ConfigFile.new();assert(cfg.load(p.path)==OK)
    assert(not cfg.get_value("poker","alive"))
    assert(cfg.get_value("poker","state").result.defeat_remark==quote)
    click(p,g,p.View.CONTINUE.get_center())
    assert(p.phase=="shop" and p.alive and not p.confirm_new and p.wins==[0,0])
    p.help_open=false;p.request_new(g);assert(p.confirm_new)
    p.confirm_new=false;p.wins=[0,0];p.scores=[10,20];p.settle_round()
    assert(p.phase=="round_result" and p.alive and not p.result.has("defeat_remark"))
    assert(not Defeat.visible(g,p))
    for texture in p.Upgrades.STAMPS:
        assert(texture.get_image().has_mipmaps())
        assert(g.card_finish.smooth_print(texture).texture_filter==CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
    print("PASS: final defeat/regular round loss, saved one-time cosmetic remark, no gameplay RNG changes, restart without confirmation after defeat, live-run confirmation retained and all stamps use smooth mipmapped rendering")
    quit()
