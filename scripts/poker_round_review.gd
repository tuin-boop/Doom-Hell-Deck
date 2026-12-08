extends RefCounted
const CLOSE=Rect2(1190,64,160,44)
const PREVIOUS=Rect2(575,790,150,38)
const NEXT=Rect2(745,790,150,38)
const PAGE=12
static func button(p) -> Rect2:
    var celebration=p.phase=="game_over" or p.result.get("winner",-1)==0
    return Rect2(710,737,320,44) if celebration else Rect2(677.5,720,320,44)
static func reset(p) -> void:
    p.round_log=[];p.review_complete=true;p.review_open=false;p.review_selected=0;p.review_scroll=0
static func record(p,owner: int,cards: Array,scored: Dictionary) -> void:
    p.round_log.append({"owner":owner,"play":p.plays[owner]+1,"cards":cards.duplicate(true),"level":p.levels[owner][scored.kind],"result":scored.duplicate(true)})
static func restore(p,data: Dictionary) -> void:
    p.round_log=[];p.review_open=false;p.review_scroll=0;p.review_selected=0
    var entries=data.get("round_log",[])
    if entries is Array:
        for entry in entries.slice(0,32):
            if entry is Dictionary and entry.get("owner",-1) in [0,1] and entry.get("cards",null) is Array and entry.get("result",null) is Dictionary and entry.result.get("events",null) is Array:
                p.round_log.append(entry.duplicate(true))
    p.review_complete=bool(data.get("review_complete",p.plays[0]+p.plays[1]==0)) and p.round_log.size()==p.plays[0]+p.plays[1]
static func available(p) -> bool:return p.phase in ["round_result","stage_result","game_over"] and not p.is_shuffling() and not p.is_boss_defeating()
static func open(p) -> void:
    if not available(p):return
    p.review_open=true;p.review_selected=maxi(0,p.round_log.size()-1);p.review_scroll=0
    p.details_held=false;p.details_mouse_held=false;p.details_slide=0
static func row(index: int) -> Rect2:return Rect2(85,215+index*47,440,43)
static func selected(p) -> Dictionary:
    return p.round_log[clampi(p.review_selected,0,p.round_log.size()-1)] if not p.round_log.is_empty() else {}
static func scroll(p,amount: int) -> void:
    var entry=selected(p)
    if not entry.is_empty():p.review_scroll=clampi(p.review_scroll+amount,0,maxi(0,entry.result.events.size()-PAGE))
static func handle(p,e: InputEvent) -> void:
    if e is InputEventKey and e.pressed and not e.echo:
        if e.keycode in [KEY_ESCAPE,KEY_ENTER,KEY_KP_ENTER]:p.review_open=false
        elif e.keycode in [KEY_DOWN,KEY_PAGEDOWN]:scroll(p,PAGE if e.keycode==KEY_PAGEDOWN else 1)
        elif e.keycode in [KEY_UP,KEY_PAGEUP]:scroll(p,-PAGE if e.keycode==KEY_PAGEUP else -1)
    if e is InputEventMouseButton and e.pressed:
        if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:scroll(p,1)
        elif e.button_index==MOUSE_BUTTON_WHEEL_UP:scroll(p,-1)
        elif e.button_index==MOUSE_BUTTON_LEFT:
            if CLOSE.has_point(e.position):p.review_open=false
            elif PREVIOUS.has_point(e.position):scroll(p,-PAGE)
            elif NEXT.has_point(e.position):scroll(p,PAGE)
            else:
                for i in p.round_log.size():
                    if row(i).has_point(e.position):p.review_selected=i;p.review_scroll=0;break
static func number(value) -> String:return preload("res://scripts/poker_scoring.gd").number(value)
static func fit(g,value: String,size: int,width: float) -> String:
    while g.font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width and value.length()>3:value=value.left(value.length()-4)+"..."
    return value
static func label(p,entry: Dictionary,event: Dictionary) -> String:
    var value=str(event.label)
    if event.kind=="joker":return p.Jokers.title(event.id)+" / "+value
    if event.kind=="card" and event.index>=0 and event.index<entry.cards.size():
        var c=entry.cards[event.index];var rank={11:"J",12:"Q",13:"K",14:"A"}.get(c.rank,str(c.rank))
        return rank+" "+p.Rules.SUITS[c.suit]+" / "+value
    return value
static func totals(p,owner: int) -> Dictionary:
    var points=0;var best=0;var count=0
    for entry in p.round_log:
        if entry.owner==owner:points+=entry.result.score;best=maxi(best,entry.result.score);count+=1
    return {"points":points,"best":best,"count":count}
static func draw(g,p) -> void:
    var v=p.View
    g.ui_help.reset();g.draw_rect(Rect2(0,0,1440,940),Color("0b191d"))
    v.panel(g,Rect2(50,45,1340,850),v.GOLD)
    v.text(g,Vector2(85,104),"ROUND BREAKDOWN",36,v.GOLD)
    g.button(CLOSE,"CLOSE / ESC")
    v.text(g,Vector2(85,143),"STAGE %d / %s / ROUND %d" % [p.stage,"SOLO BOSS" if p.solo_boss else "POKER DUEL",p.round_number],18,v.MUTED)
    var final_scores=p.result.get("scores",p.scores)
    var outcome=("BOSS DEFEATED" if p.result.get("winner",-1)==0 else "BOSS TARGET MISSED") if p.solo_boss else "DRAW" if p.result.get("winner",-1)<0 else "YOU WON" if p.result.winner==0 else p.opponent+" WON"
    v.text(g,Vector2(575,143),fit(g,outcome,20,755),20,v.GOLD)
    v.text(g,Vector2(85,185),"PLAYS / SELECT A HAND",20,v.CYAN)
    for i in p.round_log.size():
        var entry=p.round_log[i];var box=row(i);var tint=v.CYAN if entry.owner==0 else v.Opponents.color(p.opponent)
        g.draw_rect(box,Color(tint,0.2 if i==p.review_selected else 0.06))
        if i==p.review_selected:g.draw_rect(box,Color(tint,0.7),false,1)
        var owner="YOU" if entry.owner==0 else "RIVAL"
        v.text(g,box.position+Vector2(10,15),owner+" / PLAY "+str(entry.play),13,tint)
        v.text(g,box.position+Vector2(10,35),fit(g,entry.result.name+" / LV "+str(entry.level),17,275),17,v.INK)
        v.centered(g,box.position+Vector2(365,29),number(entry.result.score),23,v.INK,133)
    if p.round_log.is_empty():v.paragraph(g,"No detailed plays were recorded for this round.",Vector2(95,246),410,22,v.MUTED)
    if not p.review_complete:v.paragraph(g,"Earlier plays predate this update. Their totals are kept, but their detailed steps are unavailable.",Vector2(95,724),410,16,v.GOLD)
    else:
        var a=totals(p,0);var b=totals(p,1)
        v.text(g,Vector2(95,744),"BEST / YOU "+number(a.best)+( " / RIVAL "+number(b.best) if not p.solo_boss else ""),16,v.GOLD)
    v.text(g,Vector2(95,792),"YOU / "+number(final_scores[0]),23,v.CYAN)
    v.text(g,Vector2(95,826),("TARGET / " if p.solo_boss else "RIVAL / ")+number(final_scores[1]),23,v.GOLD if p.solo_boss else v.RED)
    v.text(g,Vector2(95,855),"YOU / %d PLAYS / %d DISCARDS USED" % [p.plays[0],p.discard_limit(0)-p.discards[0]],14,v.MUTED)
    if not p.solo_boss:v.text(g,Vector2(95,877),"RIVAL / %d PLAYS / %d DISCARDS USED" % [p.plays[1],p.discard_limit(1)-p.discards[1]],14,v.MUTED)
    var entry=selected(p)
    if entry.is_empty():
        v.paragraph(g,"New plays will record their real Chips, Mult, random rolls and Joker triggers here. Select a recorded hand on the left to inspect it.",Vector2(590,260),710,25,v.INK)
        return
    v.text(g,Vector2(575,190),("YOUR" if entry.owner==0 else "RIVAL")+" PLAY "+str(entry.play)+" / "+entry.result.name+" / LV "+str(entry.level),24,v.CYAN if entry.owner==0 else v.RED)
    for i in entry.cards.size():v.card(g,entry.cards[i],Rect2(575+i*77,218,68,93),false,false,false,false)
    v.centered(g,Vector2(1160,251),number(entry.result.chips)+" CHIPS",27,v.CYAN,310)
    v.centered(g,Vector2(1160,285),"× "+number(entry.result.mult)+" MULT",27,v.RED,310)
    v.centered(g,Vector2(1160,322),"= "+number(entry.result.score),29,v.GOLD,310)
    if entry.result.get("warning","")!="":v.text(g,Vector2(575,347),fit(g,entry.result.warning,16,750),16,v.RED)
    v.text(g,Vector2(575,379),"SCORING STEP",17,v.MUTED)
    v.centered(g,Vector2(1210,379),"CHIPS × MULT",17,v.MUTED,230)
    var events=entry.result.events
    for offset in mini(PAGE,maxi(0,events.size()-p.review_scroll)):
        var event=events[p.review_scroll+offset];var y=410+offset*29
        var color=v.MUTED if not event.get("active",true) else v.GOLD if event.kind=="final" else v.INK
        v.text(g,Vector2(575,y),fit(g,label(p,entry,event),17,515),17,color)
        v.centered(g,Vector2(1210,y),number(event.chips)+" × "+number(event.mult),19,color,235)
    if events.size()>PAGE:
        g.button(PREVIOUS,"PREVIOUS");g.button(NEXT,"NEXT")
        v.text(g,Vector2(915,816),"STEPS %d–%d / %d" % [p.review_scroll+1,mini(events.size(),p.review_scroll+PAGE),events.size()],16,v.MUTED)
    var penalty=p.result.get("penalties",[0,0])[entry.owner]
    var footer="ROUND PENALTY / −"+number(penalty) if penalty>0 else "ACTUAL SCORED VALUES / INACTIVE JOKERS ARE GREY"
    v.text(g,Vector2(575,861),footer,16,v.MUTED if penalty==0 else v.RED)
