extends RefCounted
const Art=preload("res://scripts/boss_emblems.gd")
const Speech=preload("res://scripts/ogre_speech.gd")
static func characters(age: float,text: String,delay: float=0.8,rate: float=34.0) -> int:
    return clampi(floori(maxf(0,age-delay)*rate),0,text.length())
static func draw(g,p) -> void:
    var v=p.View;var age=p.boss_intro_age
    var tint=Color(Art.DATA[Art.index(p)][2]);var coin=Vector2(390,497)
    g.ui_help.reset();g.draw_rect(Rect2(0,0,1440,940),Color("0a151d"))
    for i in 4:
        var radius=270+i*75
        g.draw_arc(coin,radius,age*0.07+i,age*0.07+i+TAU*0.82,80,Color(tint,0.07),2)
    var enter=1-pow(1-clampf(age/0.55,0,1),3)
    var shift=Vector2(0,-35*(1-enter))
    g.draw_set_transform(shift)
    v.UI.panel(g,Rect2(125,155,1190,710),Color("17232d").lerp(tint,0.09),tint)
    g.draw_rect(Rect2(138,168,1164,684),Color(tint,0.28),false,1)
    g.frontend.draw_logo(g,Rect2(570,30,300,105))
    v.centered(g,Vector2(720,191),"STAGE %d / BOSS CHALLENGE" % p.stage,22,tint.lightened(0.6),1000)
    var name=p.boss().name
    var name_size=66
    while g.font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,name_size).x>1100:name_size-=1
    v.text(g,Vector2(720-g.font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,name_size).x/2,269),name.left(characters(age,name,0.15,32)),name_size,v.GOLD)
    g.draw_line(Vector2(215,291),Vector2(1225,291),Color(tint,0.35),2)
    # The same boss emblem the player faces, larger and framed like a seal.
    v.UI.panel(g,Rect2(205,320,365,355),Color("10202a"),tint.darkened(0.15))
    g.draw_arc(coin,149,0,TAU,96,Color(tint,0.25),3)
    p.boss_emblem.draw_at(g,p,coin+Vector2(0,sin(age*1.6)*5)+shift,Vector2.ONE*(275+sin(age*1.3)*3),false)
    g.draw_set_transform(shift)
    if g.gibs_enabled:
        for i in 16:
            var angle=i*2.39996+age*0.14;var point=coin+Vector2(cos(angle),sin(angle))*(155+sin(age+i)*8)
            g.draw_circle(point,1.2+i%3*0.5,Color(tint.lightened(0.4),0.35+0.2*sin(age*2+i)))
    v.text(g,Vector2(635,349),"THE DECREE",23,tint.lightened(0.65))
    var rule=p.boss().rule
    var count=characters(age,rule)
    var rows=Speech.wrapped_lines(g.font,rule,590,36)
    for i in rows.size():
        var line=rows[i].text.left(maxi(0,count-rows[i].start))
        v.text(g,Vector2(635,405+i*48),line,36,v.INK)
    if count<rule.length() and int(age*3)%2==0:
        for i in rows.size():
            if count>=rows[i].start and (i==rows.size()-1 or count<rows[i+1].start):
                var typed=rows[i].text.left(maxi(0,count-rows[i].start))
                var x=635+g.font.get_string_size(typed,HORIZONTAL_ALIGNMENT_LEFT,-1,36).x
                g.draw_rect(Rect2(x+3,377+i*48,3,33),tint.lightened(0.6))

    v.centered(g,Vector2(920,616),"SCORE AT LEAST",23,v.GOLD,570)
    v.centered(g,Vector2(920,668),v.Score.number(p.boss_target),49,v.INK,570)
    v.centered(g,Vector2(720,725),"%d PLAYS / %d DISCARDS / DEFEAT ENDS THE RUN" % [p.play_limit(0),p.discard_limit(0)],23,v.CYAN,1050)
    v.hand_button(g,Rect2(465,770,510,60),"LEFT CLICK TO CONTINUE",Color("a94b55"),age>=0.45)
    g.draw_set_transform(Vector2.ZERO)
