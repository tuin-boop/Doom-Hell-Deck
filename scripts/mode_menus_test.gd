extends SceneTree
func _initialize():run.call_deferred()
func escape(g):
    var e=InputEventKey.new();e.pressed=true;e.keycode=KEY_ESCAPE;g.frontend.handle(g,e)
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var f=g.frontend;var m=f.Modes;var p=g.poker
    p.path="user://hub-poker-run.cfg";p.profile_path="user://hub-poker-profile.cfg"
    g.hell_meld.run.path="user://hub-monster-run.cfg"
    g.modal="home";f.hub="";f.at_home=true
    var before=p.phase
    f.click(g,f.HOME_POKER.get_center());assert(g.modal=="home" and f.hub=="poker" and p.phase==before)
    f.click(g,m.EXTRA.get_center());assert(f.skins_open and g.modal=="home")
    escape(g);assert(not f.skins_open and f.hub=="poker")
    f.click(g,m.OPTIONS.get_center());assert(g.modal=="options")
    escape(g);assert(g.modal=="home" and f.hub=="poker")
    f.click(g,m.HELP.get_center());assert(g.modal=="poker" and p.help_open and p.help_from_home)
    var space=InputEventKey.new();space.keycode=KEY_SPACE;space.pressed=true;p.handle(g,space)
    assert(g.modal=="home" and f.hub=="poker")
    f.click(g,m.SCORES.get_center());assert(f.scores_open and f.leaderboard.poker_board)
    escape(g);assert(not f.scores_open and f.hub=="poker")
    f.click(g,m.PLAY.get_center());assert(g.modal=="poker" and p.alive)
    p.money[0]=23;p.go_home(g);assert(f.hub=="poker")
    f.click(g,m.PLAY.get_center());assert(g.modal=="poker" and p.money[0]==23)
    p.go_home(g);f.click(g,m.NEW.get_center());assert(f.poker_restart_confirm)
    escape(g);assert(not f.poker_restart_confirm and f.hub=="poker")
    f.click(g,m.BACK.get_center());assert(f.hub=="")
    f.click(g,f.HOME_PLAY.get_center());assert(g.modal=="home" and f.hub=="monster")
    f.click(g,m.EXTRA.get_center());assert(g.modal=="unlock_shop" and not f.skins_open)
    var back=InputEventKey.new();back.pressed=true;back.keycode=KEY_ESCAPE;g.unlock_shop.handle(g,back)
    assert(g.modal=="home" and f.hub=="monster")
    f.click(g,m.SCORES.get_center());assert(f.scores_open and not f.leaderboard.poker_board)
    escape(g);assert(f.hub=="monster")
    f.click(g,m.BACK.get_center());assert(f.hub=="")
    f.click(g,f.HOME_OPTIONS.get_center());assert(g.modal=="options")
    escape(g);assert(g.modal=="home" and f.hub=="")
    print("PASS: root selector opens mode hubs without starting, Poker-only skins, Monster-only coin shop, contextual options/rules/scores, resume preserves run, live-run confirmation, Back/Escape and saved mode context")
    quit()
