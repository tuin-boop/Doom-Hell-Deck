extends SceneTree
func _initialize():run.call_deferred()
func click(point: Vector2) -> InputEventMouseButton:
    var e=InputEventMouseButton.new();e.position=point;e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;return e
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.enter(g,true,103);p.help_open=false;p.start_round();p.side=0
    p.jokers[0]=[7,354,356];p.levels[0].fill(1)
    p.hands[0]=[]
    for i in 5:p.hands[0].append(p.Rules.card([3,6,7,12,13][i],2,800+i))
    assert(p.play(0,[0,1,2,3,4]))
    assert(p.round_log.size()==1 and p.round_log[0].result.score==852 and p.round_log[0].level==1)
    var first=p.round_log[0].duplicate(true);var random=p.rng.state
    assert(p.load_run() and p.round_log[0]==first and p.rng.state==random)
    p.finish_count();assert(p.round_log.size()==1)
    p.jokers[1]=[351,330];p.levels[1][5]=2;p.hands[1]=[]
    for i in 5:p.hands[1].append(p.Rules.card([3,7,9,11,14][i],3,900+i))
    assert(p.play(1,[0,1,2,3,4]));var rolled=p.pending.result.score
    assert(rolled in [945,1155,1365] and p.round_log[1].result.score==rolled)
    p.finish_count()
    while p.phase=="play":
        p.travel.reset();assert(p.play(p.side,[0]));p.finish_count()
    assert(p.phase=="round_result" and p.round_log.size()==8 and p.round_log[0]==first)
    for owner in 2:assert(p.Review.totals(p,owner).points==p.result.scores[owner])
    assert(Rect2(375,210,925,575).encloses(p.Review.button(p)))
    var winner=p.result.winner;p.result.winner=0;assert(Rect2(330,150,1080,655).encloses(p.Review.button(p)));p.result.winner=winner
    assert(p.View.MENU.position.y-p.View.HELP.end.y>=12)
    p.shuffle_age=99;var ledger=[p.scores.duplicate(),p.money.duplicate(),p.rng.state,p.wins.duplicate()]
    p.handle(g,click(p.Review.button(p).get_center()));assert(p.review_open and p.review_selected==7)
    p.handle(g,click(p.Review.row(0).get_center()));assert(p.review_selected==0)
    var e=InputEventKey.new();e.keycode=KEY_SPACE;e.pressed=true;p.handle(g,e);assert(not p.details_held)
    p.tick(g,20);assert(ledger==[p.scores,p.money,p.rng.state,p.wins])
    e.keycode=KEY_ESCAPE;p.handle(g,e);assert(not p.review_open and not p.paused)
    p.save();assert(p.load_run() and p.round_log.size()==8 and p.review_complete)
    var file=ConfigFile.new();file.load(p.path);var data=file.get_value("poker","state");data.erase("round_log");data.erase("review_complete");file.set_value("poker","state",data);file.save(p.path)
    assert(p.load_run() and not p.review_complete and p.round_log.is_empty())
    p.Review.open(p);assert(p.review_open);p.start_round();assert(not p.review_open and p.round_log.is_empty() and p.review_complete)
    # Solo bosses have player-only logs, including blocked zero-point hands.
    p.solo_boss=true;p.boss_id=0;p.boss_target=999999;p.start_round();p.acknowledge_boss()
    assert(p.play(0,[0]));assert(p.round_log[0].result.score==0 and p.round_log[0].result.warning!="")
    p.finish_count();assert(p.round_log.size()==1)
    # Scoring-step pagination handles long retrigger / per-card traces.
    p.round_log[0].result.events.resize(30);p.review_selected=0;p.review_scroll=0
    p.Review.scroll(p,12);assert(p.review_scroll==12);p.Review.scroll(p,99);assert(p.review_scroll==18);p.Review.scroll(p,-99);assert(p.review_scroll==0)
    print("PASS: exact played-card and random-roll traces, immutable history, count save/resume without duplication, full-round sums, optional button/modal input/no score or RNG changes, legacy warning, next-round reset, boss zero-score history and step pagination")
    quit()
