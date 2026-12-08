extends RefCounted
const V=preload("res://scripts/poker_view.gd")
const TABS=["GRAPHICS","AUDIO","GENERAL","TESTING"]
const BACK=Rect2(285,819,350,55)
const GENERAL_SAVE=Rect2(740,503,405,58)
var tab=0
var return_to="home"
static func tab_box(i: int) -> Rect2:return Rect2(270+i*228,344,214,48)
static func option_box(i: int) -> Rect2:return Rect2(285+(i%2)*455,425+(i/2)*78,405,58)
func open(g,origin: String="home") -> void:return_to=origin;g.modal="options";g.ui_help.reset()
func back(g) -> void:
    g.modal="home" if return_to=="poker" and g.poker.phase=="" else return_to
    if return_to=="poker":g.poker.paused=true
    g.ui_help.reset()
func draw(g,f) -> void:
    V.UI.panel(g,Rect2(240,265,960,630),Color("17282d"),Color("597c7c"))
    V.centered(g,Vector2(720,315),"OPTIONS",36,V.GOLD,900)
    for i in 4:V.hand_button(g,tab_box(i),TABS[i],Color("a6772d") if tab==i else Color("315363"),true,tab==i)
    if tab==0:
        var labels=["CARD ANTI-ALIASING: "+("ON" if g.card_antialiasing else "OFF"),"FULLSCREEN: "+("ON" if g.fullscreen else "OFF"),"CRT SCREEN: "+("ON" if g.crt_enabled else "OFF"),"SWIRLING TABLE: "+("ON" if g.table_swirl else "OFF"),"SCREEN SHAKE: "+("ON" if g.screen_shake else "OFF"),"GEM PARTICLES: "+("ON" if g.gibs_enabled else "OFF"),"TEXT SIZE: "+("STANDARD" if g.ui_text_scale<1.2 else "LARGE" if g.ui_text_scale<1.4 else "EXTRA LARGE")]
        for i in labels.size():g.button(option_box(i),labels[i])
        V.blurb(g,"ON smooths only the paper edges. Artwork and numbers stay sharp.",Vector2(290,755),400,18,V.MUTED,2)
        V.text(g,Vector2(765,646),"LIVE CARD PREVIEW",17,V.CYAN)
        for i in 3:V.card(g,{"rank":[14,12,10][i],"suit":i,"uid":-400-i,"enhancement":""},Rect2(775+i*105,662,75,105),false,false,false,false,(i-1)*0.07)
        g.ui_help.offer(option_box(0),"CARD ANTI-ALIASING","Smooth the outer paper silhouette without blurring the artwork or numbers. Your choice is saved.")
    elif tab==1:
        for i in 2:
            var x=310+i*455
            V.text(g,Vector2(x,470),"MASTER VOLUME" if i==0 else "SOUNDTRACK",27,V.GOLD)
            V.centered(g,Vector2(x+175,560),"%d%%" % roundi((g.master_volume if i==0 else g.music.volume)*100),42,V.INK,300)
            g.button(Rect2(x+15,600,130,60),"−");g.button(Rect2(x+205,600,130,60),"+")
    elif tab==2:
        g.button(option_box(0),"JOKER REMINDERS: "+("ON" if g.joker_reminders else "OFF"))
        g.button(option_box(1),"MODE TUTORIALS: "+("ON" if g.mode_tutorials else "OFF"))
        g.button(option_box(2),"CURSOR PREVIEW");g.button(GENERAL_SAVE,"SAVES & REPAIR")
        V.blurb(g,"Card skins live in Poker → Card Skins. Saves & Repair manages saved runs and legacy Hellatro data.",Vector2(300,625),800,22,V.MUTED,3)
    else:
        var enabled=g.poker.alive and g.poker.phase not in ["","game_over"]
        g.button(option_box(0),"SKIP ROUND / F6",enabled);g.button(option_box(1),"NEXT BOSS / F7",enabled)
        V.blurb(g,"F6 skips the current round through the normal progression. F7 opens boss preparation immediately; press it again to inspect the following boss.",Vector2(300,550),800,23,V.INK,4)
        V.blurb(g,"You can also type OGRESKIP or OGREBOSS during Poker. These shortcuts keep your build and do not add fake run points.",Vector2(300,680),800,21,V.CYAN,3)
        if not enabled:V.text(g,Vector2(300,780),"Start or resume a Poker run first.",20,V.GOLD)
    g.button(BACK,"BACK TO POKER" if return_to=="poker" else "BACK")
    V.text(g,Vector2(800,854),"Changes save automatically",18,V.MUTED)
func click(g,f,point: Vector2) -> void:
    for i in 4:
        if tab_box(i).has_point(point):tab=i;g.ui_help.reset();return
    if BACK.has_point(point):back(g);return
    if tab==0:
        var i=-1
        for index in 7:
            if option_box(index).has_point(point):i=index;break
        match i:
            0:g.card_antialiasing=not g.card_antialiasing
            1:g.fullscreen=not g.fullscreen
            2:g.crt_enabled=not g.crt_enabled
            3:g.table_swirl=not g.table_swirl
            4:g.screen_shake=not g.screen_shake
            5:g.gibs_enabled=not g.gibs_enabled
            6:g.ui_text_scale=1.3 if g.ui_text_scale<1.2 else 1.5 if g.ui_text_scale<1.4 else 1.0
            _:return
    elif tab==1:
        var found=false
        for i in 2:
            for side in 2:
                if Rect2(325+i*455+side*190,600,130,60).has_point(point):
                    var delta=(-0.1 if side==0 else 0.1)
                    if i==0:g.master_volume=clampf(g.master_volume+delta,0,1)
                    else:g.music.set_volume(g.music.volume+delta/2)
                    found=true
        if not found:return
    elif tab==2:
        if option_box(0).has_point(point):g.joker_reminders=not g.joker_reminders
        elif option_box(1).has_point(point):g.mode_tutorials=not g.mode_tutorials
        elif option_box(2).has_point(point):f.cursors_open=true;return
        elif GENERAL_SAVE.has_point(point):f.save_tools.show(g);return
        else:return
    else:
        if option_box(0).has_point(point):preload("res://scripts/poker_testing.gd").skip_round(g,g.poker)
        elif option_box(1).has_point(point):preload("res://scripts/poker_testing.gd").next_boss(g,g.poker)
        return
    g.apply_options();g.save_view_setting()
