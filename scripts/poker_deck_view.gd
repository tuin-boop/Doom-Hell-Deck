extends RefCounted
static func counts(cards: Array) -> Dictionary:
    var result={}
    for c in cards:
        var key=str(c.suit)+":"+str(c.rank)
        result[key]=result.get(key,0)+1
    return result

static func upgrades(cards: Array,suit: int,rank: int) -> String:
    var kinds={}
    var names={"":"standard","chips":"foil","mult":"enchanted","glass":"prism","gold":"gold","echo":"echo","steel":"steel"}
    for c in cards:
        if c.suit==suit and c.rank==rank:
            var name=names.get(c.get("enhancement",""),"standard")
            if c.get("stamp_level",0)>0:name+=" +%d Mult stamp" % (c.stamp_level*4)
            kinds[name]=kinds.get(name,0)+1
    var parts=[]
    for name in kinds:parts.append("%d %s" % [kinds[name],name])
    return ", ".join(parts)

static var snapshot_key=0
static var snapshot={}
static var styles={}
static func aggregate(cards: Array) -> Dictionary:
    var amount=counts(cards)
    var kinds={};var enhanced={};var descriptions={}
    var names={"":"standard","chips":"foil","mult":"enchanted","glass":"prism","gold":"gold","echo":"echo","steel":"steel"}
    for c in cards:
        var key=str(c.suit)+":"+str(c.rank)
        if not kinds.has(key):kinds[key]={}
        var enhancement=c.get("enhancement","")
        var name=names.get(enhancement,"standard")
        if c.get("stamp_level",0)>0:name+=" +%d Mult stamp" % (c.stamp_level*4)
        kinds[key][name]=kinds[key].get(name,0)+1
        if enhancement!="" or c.get("stamp_level",0)>0:enhanced[key]=true
    for key in kinds:
        var parts=[]
        for name in kinds[key]:parts.append("%d %s" % [kinds[key][name],name])
        descriptions[key]=", ".join(parts)
    return {"counts":amount,"enhanced":enhanced,"upgrades":descriptions}
static func data(p) -> Dictionary:
    var key=hash([p.decks[0],p.piles[0]])
    if snapshot.is_empty() or key!=snapshot_key:
        snapshot_key=key;snapshot={"full":aggregate(p.decks[0]),"remaining":aggregate(p.piles[0])}
    return snapshot
static func paper_style(active: bool,enhanced: bool,gold: Color) -> StyleBoxFlat:
    var key=int(active)+2*int(enhanced)
    if not styles.has(key):
        var style=StyleBoxFlat.new();style.bg_color=Color("fbf7ef") if active else Color("3b4e48")
        style.border_color=gold if enhanced else Color("82978c") if active else Color("53625d")
        style.set_border_width_all(1);style.set_corner_radius_all(3);styles[key]=style
    return styles[key]

static func controls(g,p) -> void:
    var v=p.View
    v.hand_button(g,v.DECK_REMAINING,"REMAINING",Color("a5722b"),true,not p.deck_full)
    v.hand_button(g,v.DECK_FULL,"FULL DECK",Color("397e75"),true,p.deck_full)

static func tooltip(g,p) -> void:
    if p.details_slide<0.99:return
    var point=g.get_global_mouse_position()
    var column=int(floor((point.x-338)/47))
    var row=int(floor((point.y-188)/128))
    if column<0 or column>=13 or row<0 or row>=4:return
    var box=Rect2(338+column*47,188+row*128,43,85)
    if not box.has_point(point):return
    var suit=[0,1,3,2][row];var rank=14-column
    var key=str(suit)+":"+str(rank);var cached=data(p)
    var left=cached.remaining.counts.get(key,0);var all=cached.full.counts.get(key,0)
    var current=cached.full if p.deck_full else cached.remaining
    var enhancements=current.upgrades.get(key,"none")
    g.ui_help.offer(box,p.Rules.rank_name(rank)+" OF "+p.Rules.SUITS[suit],"%d of %d copies remain in your draw pile. " % [left,all]+("Full deck: " if p.deck_full else "Draw pile: ")+enhancements+". Faded cards have already left the pile.",true)

static func draw(g,p,show_controls: bool=true,show_tooltips: bool=true) -> void:
    var v=p.View
    v.panel(g,Rect2(285,24,690,850),v.GOLD)
    v.centered(g,Vector2(630,67),"YOUR DECK",31,v.GOLD,650)
    if show_controls:controls(g,p)
    var cached=data(p)
    var remaining=cached.remaining.counts;var full=cached.full.counts
    var current=cached.full if p.deck_full else cached.remaining
    var pointer=g.get_global_mouse_position()
    var font=preload("res://scripts/card_typography.gd").face()
    for row in 4:
        var suit=[0,1,3,2][row]
        var y=188+row*128
        var total=0
        for column in 13:
            var rank=14-column
            var key=str(suit)+":"+str(rank)
            var left=remaining.get(key,0);var all=full.get(key,0)
            var number=all if p.deck_full else left
            var enhancements=current.upgrades.get(key,"")
            total+=number
            var box=Rect2(338+column*47,y,43,85)
            var enhanced=current.enhanced.get(key,false)
            var style=paper_style(number>0,enhanced,v.GOLD)
            g.draw_style_box(style,box)
            var ink=v.SUIT_INKS[suit] if number>0 else Color("77877e")
            v.Print.text(g,box.position+Vector2(4,19),p.Rules.rank_name(rank),16,ink,false,font)
            v.Suits.draw(g,p.Rules.SUIT_TYPES[suit],box.get_center(),17,ink)
            v.Print.text(g,box.end-Vector2(14,7),p.Rules.rank_name(rank),11,ink,false,font)
            if number>1:
                g.draw_circle(box.get_center()+Vector2(0,26),10,v.GOLD)
                v.centered(g,box.get_center()+Vector2(0,31),"×"+str(number),13,Color("1b2823"),30)
            if show_tooltips and box.has_point(pointer):g.ui_help.offer(box,p.Rules.rank_name(rank)+" OF "+p.Rules.SUITS[suit],"%d of %d copies remain in your draw pile. " % [left,all]+("Full deck: " if p.deck_full else "Draw pile: ")+(enhancements if number>0 else "none")+". Faded cards have already left the pile.",true)
        v.Suits.draw(g,p.Rules.SUIT_TYPES[suit],Vector2(313,y+28),19,v.ENHANCED_SUIT_INKS[suit])
        v.centered(g,Vector2(313,y+66),str(total),20,v.INK,35)
    v.centered(g,Vector2(630,161),"FULL DECK / %d CARDS" % p.decks[0].size() if p.deck_full else "DRAW PILE / %d CARDS LEFT" % p.piles[0].size(),20,v.CYAN,650)
    v.centered(g,Vector2(630,717),"DRAW PILE %d   /   HAND %d   /   DECK %d" % [p.piles[0].size(),p.hands[0].size(),p.decks[0].size()],20,v.GOLD,650)
    v.blurb(g,"Your complete deck, including cards in hand and already used this round. Extra copies show a count." if p.deck_full else "Bright cards can still be drawn. Faded cards have already left the pile. Extra copies show a count.",Vector2(312,770),630,19,v.INK,3)
    v.centered(g,Vector2(630,851),"RELEASE SPACE TO RETURN",17,v.MUTED,650)
