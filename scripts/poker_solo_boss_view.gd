extends RefCounted
static func portrait(g,p,box: Rect2,compact: bool=false) -> void:
    var v=p.View
    var live=not compact and box.position.x>1000
    p.boss_emblem.frame(g,p,box,compact)
    var share=clampf(float(p.shown_score(0))/maxi(1,p.boss_target),0,1) if p.phase!="shop" else 0.0
    var bar=Rect2(box.position.x+18,box.end.y-16 if live else box.end.y-37,box.size.x-36,6 if live else 9)
    g.draw_rect(bar,Color("171e26"));g.draw_rect(Rect2(bar.position,Vector2(bar.size.x*(1-share),bar.size.y)),Color("d75c62"))
    if live:reaction(g,p,Rect2(box.position+Vector2(-10,258),Vector2(box.size.x+20,54)))
    else:v.centered(g,Vector2(box.get_center().x,box.end.y-12),"TARGET / "+v.Score.number(p.boss_target),18,v.GOLD,box.size.x-26)
    g.ui_help.offer(Rect2(box.position,Vector2(box.size.x,35)),"SOLO BOSS / "+p.boss().name,"Reach %s points in %d plays. %d discards. %s" % [v.Score.number(p.boss_target),p.play_limit(0),p.discard_limit(0),p.boss().rule],true)
static func reaction(g,p,box: Rect2) -> void:
    var v=p.View;var chatter=p.boss_chatter
    var line=chatter.line if chatter!=null else "Your cards. My rules."
    var count=chatter.visible_characters() if chatter!=null else line.length()
    v.UI.panel(g,box,Color("172a35"),Color("8c9fc5"))
    var rows=preload("res://scripts/ogre_speech.gd").wrapped_lines(g.font,line,box.size.x-22,20)
    for i in mini(2,rows.size()):
        var text=rows[i].text.left(maxi(0,count-rows[i].start))
        v.text(g,box.position+Vector2(12,22+i*24),text,20,v.CYAN)
static func score_panel(g,p) -> void:
    var v=p.View
    v.UI.panel(g,Rect2(20,24,272,892),Color("222e34"),Color("b28c52"))
    v.centered(g,Vector2(156,62),"BOSS CHALLENGE",27,v.GOLD,240)
    v.centered(g,Vector2(156,88),"STAGE %d / SOLO" % p.stage,18,v.MUTED,240)
    v.panel(g,Rect2(36,108,240,94),v.CYAN)
    v.text(g,Vector2(49,135),"YOUR SCORE",21,v.CYAN)
    v.text(g,Vector2(49,181),v.Score.number(p.shown_score(0)),40,v.INK)
    v.points_fire(g,p,Rect2(36,108,240,94),p.score_fire_heat*0.85)
    v.panel(g,Rect2(36,214,240,166),v.GOLD)
    v.centered(g,Vector2(156,247),"SCORE AT LEAST",22,v.GOLD,220)
    v.centered(g,Vector2(156,298),v.Score.number(p.boss_target),43,v.INK,215)
    v.centered(g,Vector2(156,336),"NEED "+v.Score.number(maxi(0,p.boss_target-p.shown_score(0))),20,v.RED,220)
    var share=clampf(float(p.shown_score(0))/maxi(1,p.boss_target),0,1)
    g.draw_rect(Rect2(49,353,214,9),Color("172c2a"));g.draw_rect(Rect2(49,353,214*share,9),v.GOLD)
static func intro(g,p) -> void:
    preload("res://scripts/poker_boss_opening.gd").draw(g,p)
