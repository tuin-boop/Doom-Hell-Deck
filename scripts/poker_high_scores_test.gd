extends SceneTree
func _initialize():run.call_deferred()
func click(g,point):
    var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=point;g.frontend.handle(g,e)
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.path="user://poker-score-run.cfg";p.profile_path="user://poker-score-profile.cfg"
    p.enter(g,true,101);p.help_open=false
    var monster_scores=g.hell_meld.profile.high_scores.duplicate(true)
    p.high_scores=[];p.wins=[0,2];p.scores=[1,2];p.run_score=1234;p.settle_round()
    assert(p.pending_score.score==1234 and not p.alive)
    g.frontend.show_scores(g,true);assert(g.frontend.leaderboard.poker_board)
    g.frontend.leaderboard.name_text="TUIN"
    var e=InputEventKey.new();e.keycode=KEY_ENTER;e.pressed=true;g.frontend.handle(g,e)
    assert(p.high_scores.size()==1 and p.high_scores[0].name=="TUIN" and p.pending_score.is_empty())
    g.frontend.handle(g,e);assert(p.high_scores.size()==1)
    for i in 12:
        p.pending_score={"score":1000+i*500,"stage":i+1};p.submit_score("PLAYER "+str(i))
    assert(p.high_scores.size()==10 and p.high_scores[0].score==6500)
    var restored=load("res://scripts/poker_mode.gd").new();restored.profile_path=p.profile_path;restored.load_profile()
    assert(restored.high_scores==p.high_scores and restored.score_name==p.score_name)
    assert(restored.best_score==p.best_score and restored.highest_stage==p.highest_stage)
    click(g,g.frontend.leaderboard.MONSTER_TAB.get_center());assert(not g.frontend.leaderboard.poker_board)
    assert(g.hell_meld.profile.high_scores==monster_scores)
    click(g,g.frontend.leaderboard.POKER_TAB.get_center());assert(g.frontend.leaderboard.poker_board)
    click(g,Vector2(930,820));assert(g.modal=="poker" and p.alive and p.phase=="shop" and not p.confirm_new)
    p.help_open=false;p.wins=[0,0];p.scores=[900,1];p.settle_round()
    assert(p.result.has("victory_remark") and p.phase=="round_result")
    p.wins=[2,0];p.scores=[900,1];p.settle_round();assert(p.phase=="round_result" and p.result.get("qualifier",false) and p.result.has("victory_remark"))
    print("PASS: separate Poker top ten, name entry/single submission, sorting, persistence, no Monster record changes, mode tabs, fresh run after defeat and random round/stage victory remarks")
    quit()
