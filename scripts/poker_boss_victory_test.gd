extends SceneTree
const FX=preload("res://scripts/poker_boss_victory.gd")
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://boss-burst-test.cfg";p.profile_path="user://boss-burst-record.cfg";p.enter(g,true,101)
    p.Solo.prepare(p,g);p.leave_shop();p.acknowledge_boss();p.help_open=false;p.travel.reset()
    p.scores[0]=p.boss_target;p.settle_round()
    assert(p.is_boss_defeating() and not p.is_shuffling() and p.phase=="stage_result")
    assert(not preload("res://scripts/poker_defeat.gd").visible(g,p))
    var money=p.money[0];var stage=p.stage;var game_rng=p.rng.state
    var start=FX.sprite_pose(p).origin
    p.boss_defeat_age=0.8;assert(FX.sprite_pose(p).origin.distance_to(FX.CENTER)<0.001)
    assert(start.distance_to(FX.CENTER)>350)
    p.boss_defeat_age=0.45;p.save();assert(p.load_run() and absf(p.boss_defeat_age-0.45)<0.001)
    assert(p.sound_cues.all(func(c):return c.at>=p.sound_age))
    assert(p.sound_cues.size()==FX.CUES.size()-1)
    p.advance(g);assert(p.stage==stage and p.is_boss_defeating())
    var click=InputEventMouseButton.new();click.pressed=true;click.button_index=MOUSE_BUTTON_LEFT;click.position=p.View.CONTINUE.get_center()
    p.handle(g,click);assert(p.stage==stage and p.is_boss_defeating())
    var escape=InputEventKey.new();escape.pressed=true;escape.keycode=KEY_ESCAPE;p.handle(g,escape)
    assert(p.paused);p.tick(g,1);assert(absf(p.boss_defeat_age-0.45)<0.001)
    p.handle(g,escape);assert(not p.paused)
    p.tick(g,FX.DURATION);assert(not p.is_boss_defeating() and p.result_age==0)
    assert(p.money[0]==money and p.rng.state==game_rng and preload("res://scripts/poker_defeat.gd").visible(g,p))
    p.tick(g,0.2);assert(p.money[0]==money)
    p.advance(g);assert(p.stage==stage+1 and not p.solo_boss)
    p.advance(g);assert(p.stage==stage+1)
    # Losing a boss keeps the loss flow and never starts the victory explosion.
    p.Solo.prepare(p,g);p.scores[0]=0;p.settle_round();assert(p.phase=="game_over" and not p.is_boss_defeating() and p.is_shuffling())
    g.modal="home"
    print("PASS: boss origin-to-centre flight, timed victory gate, no normal deck shuffle, pause/menu handling, saved animation resume/remaining cues, no duplicate gold or RNG changes, result/next-stage reveal, loss isolation")
    quit()
