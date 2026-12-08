extends RefCounted
const V=preload("res://scripts/poker_view.gd")
const ROOT_MONSTERS=Rect2(230,335,485,360)
const ROOT_POKER=Rect2(725,335,485,360)
const PLAY=Rect2(340,390,760,65)
const NEW=Rect2(340,490,350,55)
const HELP=Rect2(750,490,350,55)
const HELP_FRESH=Rect2(340,490,760,55)
const SCORES=Rect2(340,570,350,55)
const EXTRA=Rect2(750,570,350,55)
const OPTIONS=Rect2(340,650,350,55)
const BACK=Rect2(750,650,350,55)

static func root(g) -> void:
    var f=g.frontend
    f.draw_logo(g,Rect2(320,25,800,230))
    V.centered(g,Vector2(720,300),"CHOOSE YOUR GAME",31,V.GOLD,1200)
    for mode in 2:
        var box=ROOT_MONSTERS if mode==0 else ROOT_POKER
        var tint=Color("71ba95") if mode==0 else Color("aa9ce8")
        V.UI.panel(g,box,Color("172e2d") if mode==0 else Color("242a3b"),tint.darkened(0.25))
        if mode==0:
            for i in 2:
                g.hell_meld.support.card(g,g.hell_meld,[0,295][i],Rect2(box.position+Vector2(110+i*130,35+abs(i-0.5)*12),Vector2(105,150)),-1,false)
        else:
            var cards=preload("res://scripts/crisp_poker_face.gd")
            cards.draw(g,14,0,Vector2(105,145),Transform2D(-0.12,box.position+Vector2(190,113)))
            cards.draw(g,12,1,Vector2(105,145),Transform2D(0.12,box.position+Vector2(300,113)))
            g.draw_set_transform(Vector2.ZERO)
        V.centered(g,box.position+Vector2(box.size.x/2,224),"Sets, families and named teams" if mode==0 else "Poker hands, Chips and Mult",22,V.INK,440)
        g.button(f.HOME_PLAY if mode==0 else f.HOME_POKER,"MONSTER COMBOS" if mode==0 else "POKER")
        g.ui_help.offer(box,"MONSTER COMBOS MENU" if mode==0 else "POKER MENU","Open this mode's own menu to play, resume, learn the rules and browse its records.")
    g.button(f.HOME_OPTIONS,"OPTIONS")
    g.button(f.HOME_QUIT,"QUIT")

static func draw(g) -> void:
    var f=g.frontend;var poker=f.hub=="poker"
    var tint=Color("ad9bed") if poker else Color("78bf99")
    f.draw_logo(g,Rect2(460,10,520,185))
    V.centered(g,Vector2(720,273),"POKER" if poker else "MONSTER COMBOS",53,tint,1150)
    V.centered(g,Vector2(720,315),"Build your Jokers. Score Chips × Mult." if poker else "Match monsters. Discover powerful teams.",23,V.MUTED,1100)
    for side in 2:
        var box=Rect2(95+side*1090,410+sin(g.clock*1.5+side)*8,155,216)
        g.hell_meld.support.card(g,g.hell_meld,([5,56] if poker else [0,295])[side],box,-1,false)
    V.UI.panel(g,Rect2(300,350,840,430),Color("1e293a") if poker else Color("182f2c"),tint.darkened(0.35))
    var saved=g.poker.available() if poker else g.hell_meld.run.available()
    g.hell_meld.profile.ensure_loaded()
    g.button(PLAY,"RESUME RUN" if saved else "START RUN")
    if saved:g.button(NEW,"NEW RUN")
    g.button(HELP if saved else HELP_FRESH,"POKER RULES" if poker else "HOW TO PLAY")
    g.button(SCORES,"POKER HIGH SCORES" if poker else "HIGH SCORES")
    g.button(EXTRA,"CARD SKINS" if poker else "COIN SHOP")
    g.button(OPTIONS,"OPTIONS")
    g.button(BACK,"BACK TO MODES")
    var best=g.poker.best_score if poker else g.hell_meld.profile.best_run
    var stage=g.poker.highest_stage if poker else g.hell_meld.profile.highest_stage
    V.centered(g,Vector2(720,751),"BEST RUN / %s    FURTHEST STAGE / %d" % [V.Score.number(best),stage],19,V.GOLD,780)
    g.ui_help.offer(PLAY,"RESUME "+("POKER" if poker else "MONSTER COMBOS") if saved else "START "+("POKER" if poker else "MONSTER COMBOS"),"Continue your saved run." if saved else "Start this mode with a fresh run.")
    g.ui_help.offer(BACK,"BACK TO MODES","Return to the game selector. Both modes keep their own saved runs.")

static func click(g,point: Vector2) -> void:
    var f=g.frontend;var poker=f.hub=="poker"
    var saved=g.poker.available() if poker else g.hell_meld.run.available()
    if PLAY.has_point(point):
        if poker:g.poker.enter(g)
        else:f.select_mode(g,1)
    elif saved and NEW.has_point(point):
        if poker:
            if g.poker.available():f.poker_restart_confirm=true
            else:g.poker.enter(g,true)
        elif g.hell_meld.run.available():f.restart_confirm=true
        else:g.hell_meld.start(g)
    elif (HELP if saved else HELP_FRESH).has_point(point):
        if poker:g.poker.show_help(g,true)
        else:g.learning_menu.open(g)
    elif SCORES.has_point(point):f.show_scores(g,poker)
    elif EXTRA.has_point(point):
        if poker:f.skins.open(g)
        else:g.unlock_shop.open(g)
    elif OPTIONS.has_point(point):f.settings.open(g,"home")
    elif BACK.has_point(point):f.hub=""
