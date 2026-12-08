extends RefCounted
const UI=preload("res://scripts/hellatro_ui.gd")
const Rules=preload("res://scripts/poker_rules.gd")
const Jokers=preload("res://scripts/poker_jokers.gd")
const Score=preload("res://scripts/poker_scoring.gd")
const Roster=preload("res://scripts/monster_families.gd")
const Layout=preload("res://scripts/playing_card_layout.gd")
const Opponents=preload("res://scripts/fantasy_opponents.gd")
const Print=preload("res://scripts/card_print.gd")
const Suits=preload("res://scripts/card_suits.gd")
const INK=Color("f2ede2")
const MUTED=Color("b7c8bd")
const GOLD=Color("f3c76f")
const CYAN=Color("6cdbec")
const RED=Color("ef977e")
const SUIT_INKS=[Color("203445"),Color("bd334c"),Color("ce5d16"),Color("225b40")]
const ENHANCED_SUIT_INKS=[Color("adcfef"),Color("ff9da7"),Color("ffd18e"),Color("a5dfb9")]
const TABLE=Rect2(315,310,1100,280)
const BOSS_CONTINUE=Rect2(510,660,420,58)
const MENU=Rect2(36,850,240,58)
const HELP=Rect2(36,772,240,64)
const PLAY=Rect2(420,876,220,58)
const DISCARD=Rect2(920,876,220,58)
const SORT=Rect2(660,866,240,68)
const SORT_RANK=Rect2(670,894,105,32)
const SORT_SUIT=Rect2(785,894,105,32)
const DECK=Rect2(1300,675,100,160)
const CONTINUE=Rect2(1115,875,285,50)
const RESULT_HOME=Rect2(810,875,270,50)
const RESULT_SCORES=Rect2(375,875,390,50)
const REROLL=Rect2(325,875,270,50)
const CLOSE_HELP=Rect2(550,850,340,55)
const PACK_SKIP=Rect2(1060,812,250,42)
const DECK_REMAINING=Rect2(440,94,180,35)
const DECK_FULL=Rect2(640,94,180,35)
const SELECTION_LIFT=44

static func face_bounds(box: Rect2) -> Rect2:
    if Roster.aspecs_poker:
        var width=minf(box.size.x,roundf(box.size.y*(190.0/270.0)))
        return Rect2(Vector2(roundf(box.get_center().x-width/2),box.position.y),Vector2(width,box.size.y))
    if not Roster.royal_poker and not Roster.crisp_poker:return box
    # The Royal contact sheet uses tall cards. Fit the render, not the artwork.
    var width=minf(box.size.x,roundf(box.size.y*(57.0/79.0 if Roster.crisp_poker else 0.60)))
    return Rect2(Vector2(roundf(box.get_center().x-width/2),box.position.y),Vector2(width,box.size.y))

static func hand_rect(index: int, count: int, chosen: bool=false) -> Rect2:
    var across=(index-(count-1)/2.0)/maxf(1,(count-1)/2.0)
    var step=minf(110,770.0/maxi(1,count-1))
    return face_bounds(Rect2(Vector2(800+(index-(count-1)/2.0)*step-82,612+across*across*9-(SELECTION_LIFT if chosen else 0)).round(),Vector2(164,224)))

static func hand_angle(index: int,count: int,_chosen: bool=false) -> float:
    return (index-(count-1)/2.0)/maxf(1,(count-1)/2.0)*0.055

static func joker_bounds(box: Rect2) -> Rect2:
    return preload("res://scripts/crisp_joker_face.gd").bounds(box) if Roster.crisp_poker else box

static func joker_stamp_bounds(id: int,box: Rect2) -> Rect2:
    return Rect2(box.position-Vector2(0,box.size.y*0.43),box.size) if Roster.crisp_poker and id==356 else box

static func joker_rect(owner: int, index: int) -> Rect2:
    return joker_bounds(Rect2(322+index*194,56,174,218) if owner==0 else Rect2(40+index*46,307,48,62))

static func rival_hand_rect(index: int) -> Rect2:
    return face_bounds(Rect2(246+(index%3)*1.5,258+(index%3)*1.2,20,28))

static func owned_joker_rect(p, owner: int, index: int) -> Rect2:
    var box=joker_rect(owner,index)
    if owner==0 and p.phase=="shop":box=Rect2(320+index*149,76,128,145)
    elif owner==0:box=Rect2(320+index*155,56,145,205)
    return joker_bounds(box)

static func guide_box(p) -> Rect2:
    return Rect2(39,510,210,270) if p.phase=="shop" else Rect2(39,510,210,204)

static func blurb(g,value: String,point: Vector2,width: float,size: int,color: Color=INK,max_lines: int=3) -> void:
    var rows=preload("res://scripts/field_guide.gd").lines(g.font,value,width,size)
    for i in mini(max_lines,rows.size()):
        var line=rows[i]
        if i==max_lines-1 and rows.size()>max_lines:line=line.left(maxi(0,line.length()-3))+"..."
        text(g,point+Vector2(0,i*(size+6)),line,size,color)

static func offer_rect(slot: int) -> Rect2:
    return Rect2(320+slot*535,296,510,190) if slot<2 else Rect2(320+(slot-2)*535,516,510,238)

static func pack_choice_rect(index: int) -> Rect2:
    return Rect2(505+index*400,290,300,405)

static func text(g, point: Vector2, value: String, size: int=20, color: Color=INK) -> void:
    UI.text(g,point,value,size,color)

static func centered(g, point: Vector2, value: String, size: int, color: Color=INK, width: float=1100) -> void:
    while size>10 and g.font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:size-=1
    text(g,point-Vector2(g.font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2,0),value,size,color)

static func paragraph(g, value: String, point: Vector2, width: float, size: int=20, color: Color=INK) -> void:
    UI.wrap_text(g,value,point,width,size,color)

static func panel(g, box: Rect2, tint: Color=GOLD) -> void:
    UI.panel(g,box,Color("132b2c"),tint.darkened(0.35))

static func back(g,box: Rect2,stretch: bool=false) -> void:
    box=face_bounds(box)
    if Roster.aspecs_poker:
        preload("res://scripts/aspecs_poker_face.gd").back(g,box)
    elif Roster.pixel_poker:
        preload("res://scripts/pixel_poker_face.gd").back(g,box)
    elif Roster.crisp_poker:
        preload("res://scripts/crisp_poker_face.gd").back(g,box)
    elif Roster.royal_poker:
        preload("res://scripts/classic_poker_face.gd").draw_back(g,box)
    else:g.hell_meld.profile.draw_back(g,box,"",stretch)

static func card(g, c: Dictionary, box: Rect2, chosen: bool=false, dim: bool=false, highlight: bool=false, hover: bool=true,resting_angle: float=0.0,opacity: float=1.0,show_stamp: bool=true,table_level: int=1) -> void:
    box=face_bounds(box)
    var pointer=(g.get_global_mouse_position()-box.get_center())/box.size
    var over=hover and box.has_point(g.get_global_mouse_position())
    var pose=preload("res://scripts/card_tilt.gd").pose(box.get_center(),pointer.x,over,resting_angle,0,0,pointer.y)
    g.draw_set_transform_matrix(pose)
    var rect=Rect2(-box.size/2,box.size)
    var enhanced=c.get("enhancement","")!=""
    var style=StyleBoxFlat.new()
    style.anti_aliasing=g.card_antialiasing
    style.bg_color=Color("252944") if enhanced else Color("fbf7ef")
    style.border_color=CYAN if highlight else Color("738a7b")
    style.set_border_width_all(2)
    style.set_corner_radius_all(4)
    # Full-face skins supply their own paper silhouette. An opaque backing fills
    # Classic's transparent corner cutouts and makes the cards look square.
    if Roster.art_hidden:
        style.bg_color.a=0
        style.set_border_width_all(0)
        style.set_corner_radius_all(12 if Roster.royal_poker else roundi(8*box.size.x/142.0) if not Roster.crisp_poker and not Roster.pixel_poker else 4)
    style.shadow_color=Color(0,0,0,0.5)
    style.shadow_size=5
    style.shadow_offset=Vector2(2,4)
    # PixelCards already paints its lower bevel into the supplied artwork.
    if Roster.pixel_poker or Roster.aspecs_poker:
        style.shadow_size=0
        style.shadow_color=Color.TRANSPARENT
        style.shadow_offset=Vector2.ZERO
    style.bg_color.a*=opacity;style.border_color.a*=opacity;style.shadow_color.a*=opacity
    g.draw_style_box(style,rect)
    if Roster.art_hidden:preload("res://scripts/classic_poker_face.gd").draw_base(g,rect,opacity)
    if enhanced:g.card_finish.surface(g,rect.grow(-3),2,0.34*opacity)
    var ink=INK if enhanced else Color("202824")
    ink.a*=opacity
    var suit_type=Rules.SUIT_TYPES[c.suit]
    var suit_ink=ENHANCED_SUIT_INKS[c.suit] if enhanced else SUIT_INKS[c.suit]
    suit_ink.a*=opacity
    var font=preload("res://scripts/card_typography.gd").face()
    # Derive the portrait from rank so existing saves and shop copies agree too.
    var monster=Rules.monster_for_rank(c.rank)
    var texture: Texture2D=Roster.texture(monster)
    var layout=Layout.geometry(texture,box.size,not Roster.high_quality(monster))
    var scale=layout.scale
    var name=Roster.DATA[monster].name
    var font_size=maxi(8,roundi(10*scale))
    while font_size>7 and font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>box.size.x-40*scale:font_size-=1
    var rank=Rules.rank_name(c.rank)
    if not Roster.art_hidden:
        for flipped in [false,true]:
            g.draw_set_transform_matrix(pose*Transform2D(PI if flipped else 0.0,Vector2.ZERO))
            Print.text(g,rect.position+Vector2(7,25)*scale,rank,maxi(12,roundi(23*scale)),suit_ink,false,font)
            Suits.draw(g,suit_type,rect.position+Vector2(14,36)*scale,11*scale,suit_ink)
    g.draw_set_transform_matrix(pose)
    if Roster.art_hidden:
        preload("res://scripts/classic_poker_face.gd").draw(g,c.rank,c.suit,box.size,pose,opacity)
        if (Roster.royal_poker or Roster.crisp_poker or Roster.pixel_poker or Roster.aspecs_poker) and enhanced:g.card_finish.surface(g,rect.grow(-3),2,0.34*opacity)
    else:
        if Roster.high_quality(monster):texture=g.card_finish.smooth_print(texture)
        g.draw_texture_rect_region(preload("res://scripts/card_render_filter.gd").card(texture),Rect2(rect.position+layout.portrait.position,layout.portrait.size),layout.source,Color(1,1,1,opacity))
        var name_width=font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
        Print.text(g,Vector2(-name_width/2,rect.position.y+layout.footer),name,font_size,ink,false,font)
    if enhanced:
        var tag=c.enhancement.to_upper()
        var tag_size=maxi(7,roundi(7*scale))
        Print.text(g,Vector2(-font.get_string_size(tag,HORIZONTAL_ALIGNMENT_LEFT,-1,tag_size).x/2,rect.position.y+13*scale),tag,tag_size,Color(GOLD,opacity),false,font)
    if dim:
        var dimmer=style_dim();dimmer.bg_color.a*=opacity
        g.draw_style_box(dimmer,rect)
    g.draw_set_transform(Vector2.ZERO)
    if over:card_help(g,c)
    if show_stamp:preload("res://scripts/poker_upgrades.gd").mark(g,rect,c.get("stamp_level",0),pose,opacity)
    if table_level>1:
        g.draw_set_transform_matrix(pose)
        preload("res://scripts/poker_hand_level_edge.gd").draw(g,c,rect,table_level,opacity)
        g.draw_set_transform(Vector2.ZERO)

static func card_help(g,c: Dictionary) -> void:
    var info=preload("res://scripts/poker_bonus_text.gd").card_details(c)
    if g.modal=="poker" and g.poker.boss_id>=0 and g.poker.phase in ["play","counting"] and Rules.debuffed(c,g.poker.boss()):
        info.body+="\nBOSS DEBUFF: this card's Chips and effects are disabled."
    g.ui_help.pin_card_info(info)

static func style_dim() -> StyleBoxFlat:
    var style=StyleBoxFlat.new()
    style.bg_color=Color(0.025,0.055,0.05,0.45)
    style.set_corner_radius_all(7)
    return style

static func card_cue(g,box: Rect2,color: Color,opacity: float=1.0) -> void:
    for i in 3:g.draw_circle(Vector2(box.get_center().x+(i-1)*7,box.end.y+8),2,Color(color,opacity))

static func joker(g,p,id: int,box: Rect2,owner: int=-1,slot: int=-1,edition: int=0,show_stamp: bool=true) -> void:
    box=joker_bounds(box)
    if owner==0 and p.phase=="shop" and not p.receipt.is_empty() and p.receipt.get("joker_slot",-1)==slot and p.purchase_age<0.65:
        card_cue(g,box,GOLD,0.65)
        return
    var visual_edition={0:0,1:3,2:4,3:4,4:2}.get(edition,0)
    var e=p.current_event()
    var active=not e.is_empty() and e.get("id",-1)==id and p.pending.owner==owner and e.kind in ["joker","retrigger"]
    var beat=maxf(0,p.count_age-p.impact_at(e)) if active else 99.0
    var swap_t=clampf(p.joker_swap_age/0.48,0,1)
    var swap_tilt=sin(swap_t*TAU)*0.035 if owner==0 and p.joker_swap_age<0.48 and p.joker_motion.has(id) else 0.0
    var wiggle=sin(beat*38)*0.095*exp(-beat*8) if active and e.active and (e.get("scope","")=="hand" or e.get("all_cards",false)) and p.count_age>=p.impact_at(e) else 0.0
    if Roster.crisp_poker:
        preload("res://scripts/crisp_joker_face.gd").draw(g,p,id,box,visual_edition,edition,wiggle+swap_tilt)
    elif owner==1 and box.size.x<80:
        UI.panel(g,box,Color("253137"),Color("a66a75"))
        var texture=g.hell_meld.support.texture_for(g,g.hell_meld,id)
        if texture!=null:
            var size=texture.get_size()
            size*=minf((box.size.x-8)/size.x,(box.size.y-8)/size.y)
            g.draw_set_transform(box.get_center(),wiggle)
            g.draw_texture_rect(preload("res://scripts/card_render_filter.gd").card(texture),Rect2(-size/2,size),false)
            g.draw_set_transform(Vector2.ZERO)
    else:g.hell_meld.support.card(g,g.hell_meld,id,box,-1,false,visual_edition,1,wiggle+swap_tilt,Jokers.EDITIONS[edition])
    if active:
        var t=clampf(p.count_age/p.event_duration(e),0,1)
        var tint=Color.from_hsv(fposmod(id*0.137+p.count_index*0.19+p.total_plays.reduce(func(a,b):return a+b,0)*0.071,1),0.55,1) if e.active else MUTED
        card_cue(g,box,tint,1-t*0.4)
        if e.active:
            for i in 12:
                var angle=i*TAU/12
                var pos=box.get_center()+Vector2(cos(angle)*box.size.x*0.55,sin(angle)*box.size.y*0.5)*(1+t*0.35)
                g.draw_rect(Rect2(pos,Vector2.ONE*3),Color(tint,1-t))
        var label=e.label.split(" / ")[0]
        if owner!=1:
            g.draw_rect(Rect2(box.position+Vector2(6,box.size.y-32),Vector2(box.size.x-12,26)),Color("17252b"))
            centered(g,Vector2(box.get_center().x,box.end.y-12),label,19,tint,box.size.x-16)
    if owner==0 and not p.receipt.is_empty() and p.purchase_age<1.6 and p.receipt.get("joker_slot",-1)==slot:
        var t=clampf(p.purchase_age/1.6,0,1)
        card_cue(g,box,GOLD,1-t)
    if owner==0 and slot==p.joker_selected:card_cue(g,box,GOLD)
    if owner==0 and p.purchase_target>=0:card_cue(g,box,GOLD)
    var stamps=p.joker_boosts[owner if owner>=0 else 0].get(id,0)
    var stamp_box=joker_stamp_bounds(id,box)
    if show_stamp:preload("res://scripts/poker_upgrades.gd").mark(g,stamp_box,stamps)
    if box.has_point(g.get_global_mouse_position()):
        var ability=Jokers.description(id,edition)
        if stamps>0:ability+=" Stamped: +%d Mult whenever this Joker triggers." % (stamps*2)
        if owner==0 and p.phase=="shop" and p.Sales.allowed(p):ability+=" Click to view its sale price."
        if owner==0 and p.phase=="play":ability+=" Click this Joker, then another, to swap their scoring order."
        var bonus=preload("res://scripts/poker_bonus_text.gd").joker(p,id,owner,edition)
        g.ui_help.offer_bonus(box,Jokers.title(id)+" / POKER",ability,bonus,true)

static func shown_income(p,owner: int) -> int:
    return mini(p.result.get("income",[0,0])[owner],p.reward_coins_at_age())

static func shown_money(p,owner: int) -> int:
    if p.phase in ["round_result","stage_result","game_over"]:
        return p.money[owner]-p.result.get("income",[0,0])[owner]+shown_income(p,owner)
    return p.money[owner]

static func resource_badge(g,p,owner: int,box: Rect2,label: String,value: int,color: Color,age: float) -> void:
    var tint=color if value>0 else RED
    var style=StyleBoxFlat.new()
    style.bg_color=Color(tint,0.10)
    style.border_color=Color(tint,0.55+0.45*exp(-age*8))
    style.set_border_width_all(1);style.set_corner_radius_all(4)
    g.draw_style_box(style,box)
    if box.size.y>=55:
        centered(g,box.get_center()+Vector2(0,-11),label,16,tint,box.size.x-10)
        centered(g,box.get_center()+Vector2(0,23),str(value),35,INK if value>0 else RED,box.size.x-10)
    else:
        text(g,box.position+Vector2(5,18),label,12,tint)
        text(g,box.end-Vector2(23,5),str(value),23,INK if value>0 else RED)
    g.ui_help.offer(box,label+" LEFT",("%d scoring plays per round. Each played hand spends one." % p.play_limit(owner) if label=="PLAYS" else "%d discard actions per round, including bonuses. Each action can replace up to five cards without using a play." % p.discard_limit(owner))+" These are "+("your" if owner==0 else "the CPU's")+" remaining uses.")

static func shuffle(g,p) -> void:
    panel(g,Rect2(315,230,1080,490),GOLD)
    centered(g,Vector2(855,290),"ROUND COMPLETE",38,GOLD,1000)
    var a=p.shuffle_age
    var caption="GATHERING THE CARDS" if a<0.22 else "CUTTING THE DECKS" if a<0.48 else "RIFFLE SHUFFLE" if a<1.10 else "SQUARING THE DECKS" if a<1.43 else "READY FOR THE NEXT ROUND"
    centered(g,Vector2(855,335),caption,25,CYAN,1000)
    for owner in (1 if p.solo_boss else 2):
        var center=Vector2(855 if p.solo_boss else 610+owner*490,473)
        for i in 12:
            var pile=Vector2(-i*0.7,-i*0.8)
            var pos=center+pile
            var angle=0.0
            var direction=-1.0 if i%2==0 else 1.0
            if a<0.22:
                var t=smoothstep(0,0.22,a)
                pos=(center+Vector2(cos(i*0.9)*150,sin(i*0.9)*95)).lerp(pos,t)
                angle=(1-t)*direction*0.35
            elif a<0.48:
                var t=smoothstep(0.22,0.48,a)
                pos+=Vector2(direction*58*t,-sin(t*PI)*12)
                angle=direction*t*0.10
            elif a<1.10:
                var t=smoothstep(i*0.04,i*0.04+0.18,a-0.48)
                pos+=Vector2(direction*58*(1-t),-sin(t*PI)*22)
                angle=direction*(1-t)*0.10
            else:
                var t=smoothstep(1.10,1.43,a)
                pos.x+=sin(t*PI*4)*4*(1-t)
            g.draw_set_transform(pos,angle)
            back(g,Rect2(-43,-64,86,128))
            g.draw_set_transform(Vector2.ZERO)
        centered(g,Vector2(center.x,592),"YOUR DECK" if owner==0 else "RIVAL'S DECK",24,CYAN if owner==0 else RED,340)
        centered(g,Vector2(center.x,626),"%d CARDS" % p.decks[owner].size(),20,MUTED,340)
    centered(g,Vector2(855,684),"Your deck is gathered. The boss challenge is settled." if p.solo_boss else "Your cards return to your own deck. The rival's deck stays separate.",20,MUTED,1000)

static func side_panel(g,p) -> void:
    if p.phase=="shop":
        panel(g,Rect2(24,24,240,470),GOLD)
        centered(g,Vector2(144,70),"THE OGRE'S BAZAAR",24,GOLD,210)
        centered(g,Vector2(144,105),"STAGE %d / BOSS PREP" % p.stage if p.solo_boss else "STAGE %d / ROUND %d" % [p.stage,p.round_number],18,MUTED,210)
        centered(g,Vector2(144,161),"YOUR GOLD",23,GOLD,210)
        centered(g,Vector2(144,225),"$%d" % shown_money(p,0),62,GOLD,210)
        for i in 7:
            var x=83+i*20
            var y=276-abs(3-i)*3+sin(p.age*2+i)*2
            g.draw_circle(Vector2(x,y),10,Color("967032"))
            g.draw_circle(Vector2(x,y-3),10,GOLD)
            g.draw_circle(Vector2(x,y-3),6,Color("c38d35"),false,2)
        var picks=maxi(0,2-p.shop_counts[0])
        centered(g,Vector2(144,333),("%d PICK LEFT" if picks==1 else "%d PICKS LEFT") % picks,26,CYAN,210)
        blurb(g,("TARGET %s / %s" % [Score.number(p.boss_target),p.boss().rule]) if p.solo_boss else "Find a new trick for your next hand.",Vector2(44,380),198,17 if p.solo_boss else 21,INK,4)
        centered(g,Vector2(144,458),"Unspent gold carries over.",16,MUTED,210)
        preload("res://scripts/poker_voucher_view.gd").slot(g,p)
        g.button(HELP,"POKER RULES")
    else:
        hand_button(g,HELP,"RUN INFO",Color("39758c"),true,false,"HOLD CLICK OR SPACE")
    g.button(MENU,"MENU / ESC")

static func detail_drawers(g,p) -> void:
    if p.phase=="shop" or p.details_slide<=0:return
    var t=smoothstep(0,1,p.details_slide)
    g.ui_help.reset()
    g.draw_rect(Rect2(0,0,1440,940),Color(0.025,0.06,0.045,t))
    g.draw_set_transform(Vector2(-280*(1-t),0))
    panel(g,Rect2(24,24,240,470),CYAN)
    text(g,Vector2(43,60),"SOLO BOSS" if p.solo_boss else "POKER DUEL",28,GOLD)
    text(g,Vector2(43,92),"STAGE %d / ROUND %d" % [p.stage,p.round_number],18)
    text(g,Vector2(43,122),"TARGET / "+Score.number(p.boss_target) if p.solo_boss else "ROUNDS WON  %d : %d" % p.wins,21,GOLD)
    for owner in (1 if p.solo_boss else 2):
        var y=145+owner*126
        panel(g,Rect2(39,y,210,116),CYAN if owner==0 else RED)
        text(g,Vector2(51,y+27),"YOU" if owner==0 else p.opponent,17,CYAN if owner==0 else Opponents.color(p.opponent))
        text(g,Vector2(51,y+70),Score.number(p.shown_score(owner)),34)
        resource_badge(g,p,owner,Rect2(47,y+80,92,28),"PLAYS",p.plays_left(owner),CYAN,p.resource_flash[owner].plays)
        resource_badge(g,p,owner,Rect2(147,y+80,94,28),"DISCARDS",p.discards_left(owner),GOLD,p.resource_flash[owner].discards)
    text(g,Vector2(43,431),"GOLD  $%d" % shown_money(p,0),25,GOLD)
    text(g,Vector2(43,469),"RUN %s / BEST %s" % [Score.number(p.run_score),Score.number(p.best_score)],16,MUTED)
    text(g,Vector2(43,491),"VOUCHERS %d / HAND SIZE %d" % [p.vouchers[0].size(),p.hand_limit(0)],14,GOLD)
    g.draw_set_transform(Vector2(0,-28*(1-t)))
    var deck=preload("res://scripts/poker_deck_view.gd")
    if g.card_finish.inspector_surface!=null:
        g.draw_texture_rect(g.card_finish.inspector_surface.deck(g,p),Rect2(285,24,690,850),false)
        deck.controls(g,p);deck.tooltip(g,p)
    else:deck.draw(g,p)
    g.draw_set_transform(Vector2(460*(1-t),0))
    if g.card_finish.inspector_surface!=null:
        g.draw_texture_rect(g.card_finish.inspector_surface.rules(g,p),Rect2(995,24,425,850),false)
    else:rules_drawer(g,p)
    g.draw_set_transform(Vector2.ZERO)

static func hand_level(p,kind: int) -> int:
    return maxi(1,int(p.levels[0][kind])) if p.levels[0].size()>kind else 1

static func hand_value_badges(g,kind: int,level: int,at: Vector2) -> void:
    var values=Rules.base_values(kind,level)
    UI.panel(g,Rect2(at,Vector2(85,27)),Color("155a81"),Color("49bbe9"))
    centered(g,at+Vector2(42,21),Score.number(values.x),23,INK,77)
    text(g,at+Vector2(91,21),"×",22,GOLD)
    UI.panel(g,Rect2(at+Vector2(108,0),Vector2(62,27)),Color("8b3e50"),Color("ed7d84"))
    centered(g,at+Vector2(139,21),Score.number(values.y),23,INK,56)

static func rules_drawer(g,p) -> void:
    panel(g,Rect2(995,24,425,850),GOLD)
    text(g,Vector2(1017,62),"POKER HANDS",28,GOLD)
    text(g,Vector2(1017,87),"YOUR LEVELS / CHIPS × MULT",17,MUTED)
    for kind in range(8,-1,-1):
        var y=116+(8-kind)*60
        var level=hand_level(p,kind)
        text(g,Vector2(1017,y),Rules.NAMES[kind],22,CYAN)
        centered(g,Vector2(1373,y),"LV %d" % level,17,GOLD,75)
        hand_value_badges(g,kind,level,Vector2(1017,y+9))
        hand_example_row(g,kind,Vector2(1241,y+7))
    text(g,Vector2(1017,678),"YOUR HAND LEVELS LAST THIS RUN",17,GOLD)
    blurb(g,"These are starting Chips and Mult. Scoring cards and Jokers add on top.",Vector2(1017,710),375,18,INK,2)
    blurb(g,"Jokers count left to right. Put +Mult before ×Mult.",Vector2(1017,774),375,18,GOLD,2)
    if p.boss_id>=0:
        text(g,Vector2(1017,845),"BOSS / "+p.boss().name,18,RED)
        g.ui_help.offer(Rect2(1017,823,375,35),p.boss().name,p.boss().rule)

static func joker_rows(g,p) -> void:
    if p.phase=="shop":
        if p.pack_state.is_empty():preload("res://scripts/poker_shop_view.gd").own_row(g,p)
        return
    text(g,Vector2(322,36),"YOUR JOKERS / %d OF 5" % p.jokers[0].size(),20,CYAN)
    # The row hint belongs to its heading, never to the card faces below it.
    g.ui_help.offer(Rect2(320,12,970,32),"YOUR JOKERS","Jokers count left to right. Click two to swap their scoring order. Put +Mult before ×Mult.",true)
    for i in p.jokers[0].size():joker(g,p,p.jokers[0][i],p.joker_display_rect(i),0,i,p.editions[0].get(p.jokers[0][i],0))
    for i in range(p.jokers[0].size(),5):
        var box=owned_joker_rect(p,0,i)
        g.draw_rect(box,Color(0.1,0.2,0.17,0.07))
        g.draw_rect(box,Color(0.45,0.6,0.5,0.16),false,1)

static func rival_jokers(g,p) -> void:
    if p.solo_boss:return
    for i in p.jokers[1].size():joker(g,p,p.jokers[1][i],joker_rect(1,i),1,i,p.editions[1].get(p.jokers[1][i],0))
    if p.jokers[1].is_empty():centered(g,Vector2(156,344),"NO JOKERS",16,MUTED,220)
    for i in mini(3,p.travel.visible_count(p,1)):
        back(g,rival_hand_rect(i))

static func count_boxes(g,p) -> void:
    var value=p.count_values()
    var counting=p.phase=="counting"
    if not counting and value==Vector2.ZERO:value=p.last_hand_values
    var owner=p.pending.owner if counting else p.score_fire_owner
    var hand_name=p.pending.result.name if counting else p.last_hand_name
    var e=p.current_event()
    var previewing=not p.selected.is_empty() and p.can_act()
    if previewing:
        var preview=p.preview(p.selected)
        if not preview.is_empty():
            value=Vector2(preview.chips,preview.mult);hand_name=preview.name
    round_score_panel(g,p)
    centered(g,Vector2(156,410),hand_name,25,GOLD,240)
    var chips=Rect2(36,426,108,80)
    var mult=Rect2(168,426,108,80)
    panel(g,chips,Color("238ead"));panel(g,mult,Color("c9504e"))
    points_fire(g,p,chips,p.score_fire_heat);points_fire(g,p,mult,p.score_fire_heat)
    centered(g,Vector2(90,450),"CHIPS",17,CYAN,96)
    centered(g,Vector2(222,450),"MULT",17,Color("ffd7c7"),96)
    centered(g,Vector2(90,490),Score.number(value.x),38,INK,96)
    centered(g,Vector2(222,490),Score.number(value.y),38,INK,96)
    centered(g,Vector2(156,482),"×",27,GOLD,20)
    if counting and not e.is_empty() and e.active:
        var flare=exp(-maxf(0,p.count_age-p.impact_at(e))*7) if p.count_age>=p.impact_at(e) else 0.0
        g.draw_rect((mult if "MULT" in e.label else chips).grow(2),Color(GOLD,flare),false,2)
    var points=roundi(value.x*value.y) if counting or previewing else p.last_hand_points
    var caption="PREVIEW" if previewing else "YOUR HAND" if owner==0 else "RIVAL'S HAND"
    centered(g,Vector2(156,534),caption,17,MUTED,240)
    centered(g,Vector2(156,573),"+"+Score.number(points),39,GOLD,240)
    resource_badge(g,p,0,Rect2(36,598,114,64),"PLAYS",p.plays_left(0),CYAN,p.resource_flash[0].plays)
    resource_badge(g,p,0,Rect2(162,598,114,64),"DISCARDS",p.discards_left(0),GOLD,p.resource_flash[0].discards)
    panel(g,Rect2(36,684,240,64),GOLD)
    text(g,Vector2(49,710),"GOLD",17,GOLD)
    centered(g,Vector2(209,730),"$%d" % shown_money(p,0),38,GOLD,115)

static func round_score_panel(g,p) -> void:
    if p.solo_boss:
        preload("res://scripts/poker_solo_boss_view.gd").score_panel(g,p)
        return
    UI.panel(g,Rect2(20,24,272,892),Color("222e34"),Color("627c85"))
    centered(g,Vector2(156,62),"POKER DUEL",28,INK,240)
    centered(g,Vector2(156,88),"STAGE %d / ROUND %d" % [p.stage,p.round_number],17,MUTED,240)
    var values=[p.shown_score(0),p.shown_score(1)]
    for owner in 2:
        var y=108 if owner==0 else 214
        var box=Rect2(36,y,240,94 if owner==0 else 166)
        var accent=Color("55bed4") if owner==0 else Color("ef746b")
        UI.panel(g,box,Color("204651") if owner==0 else Color("4a2b39"),accent.darkened(0.15))
        if owner==p.score_fire_owner:points_fire(g,p,Rect2(36,y,240,94),p.score_fire_heat*0.85)
        var name="YOU" if owner==0 else p.opponent
        var size=21
        while size>12 and g.text_width(name,size)>216:size-=1
        text(g,Vector2(49,y+27),name,size,accent if owner==0 else Opponents.color(p.opponent))
        var number=Score.number(values[owner]);size=46
        while size>20 and g.text_width(number,size)>190:size-=1
        text(g,Vector2(49,y+73),number,size,INK)
        var share=g.hell_meld.effects.bar_share(values,owner)
        g.draw_rect(Rect2(45,y+82,222,6),Color("24363b"))
        g.draw_rect(Rect2(45,y+82,222*share,6),accent)
    rival_jokers(g,p)

static func points_fire(g,p,box: Rect2,heat: float) -> void:
    if heat<=0.01:return
    g.card_finish.effect(g,box.grow(-3),5,heat*0.85)
    g.draw_rect(box.grow(1),Color(1,0.5,0.12,heat*(0.6+0.15*sin(p.age*8))),false,2)
    for i in 12:
        var t=fposmod(p.age*(0.65+heat*0.4)+i*0.177,1)
        var at=Vector2(box.position.x+7+fposmod(i*31.7,box.size.x-14),box.end.y-7-t*(box.size.y+20))
        g.draw_rect(Rect2(at,Vector2(2,3+heat*3)),Color(1,0.6+t*0.3,0.15,(1-t)*heat))

static func table_in_flight(p,index: int) -> bool:
    return p.phase=="counting" and p.pending.has("origins") and p.play_age<index*p.DROP_INTERVAL+p.DROP_TRAVEL+0.18

static func back_at(g,box: Rect2,angle: float) -> void:
    box=face_bounds(box)
    g.draw_set_transform(box.get_center(),angle)
    if not Roster.royal_poker and not Roster.crisp_poker and not Roster.pixel_poker and not Roster.aspecs_poker:g.draw_rect(Rect2(-box.size/2,box.size),Color("fbf7ef"))
    back(g,Rect2(-box.size/2,box.size),true)
    g.draw_set_transform(Vector2.ZERO)

static func table_launches(g,p) -> void:
    if p.phase!="counting" or not p.pending.has("origins"):return
    var owner=p.pending.owner
    for i in p.pending.cards.size():
        if not table_in_flight(p,i):continue
        var elapsed=p.play_age-i*p.DROP_INTERVAL
        var t=clampf(elapsed/p.DROP_TRAVEL,0,1)
        var u=smoothstep(0,1,t)
        var end=table_card_rect(i,p.pending.cards.size())
        var size=p.pending.get("origin_sizes",[])[i] if p.pending.has("origin_sizes") else Vector2(130,178) if owner==0 else Vector2(38,53)
        var start_angle=p.pending.get("origin_angles",[])[i] if p.pending.has("origin_angles") else -0.10 if i%2==0 else 0.10
        var box=Rect2(p.pending.origins[i].lerp(end.position,u)+Vector2(sin(t*PI)*18,-sin(t*PI)*70),size.lerp(end.size,u))
        var angle=lerpf(start_angle,0,u)+sin(t*PI)*(0.18 if i%2==0 else -0.18)
        var since=elapsed-p.DROP_TRAVEL
        if since>=0:
            var settle=clampf(since/0.18,0,1)
            box.position.y+=sin(settle*PI)*6
            var tint=CYAN if owner==0 else RED
            g.draw_arc(box.get_center(),25+settle*60,0,TAU,24,Color(tint,(1-settle)*0.45),2)
            if g.gibs_enabled:
                for spark in 7:
                    var point=box.get_center()+Vector2(cos(spark*TAU/7)*75,sin(spark*TAU/7)*45)*settle
                    g.draw_rect(Rect2(point,Vector2.ONE*3),Color(GOLD,1-settle))
        elif elapsed>=0:
            var width=maxf(0.08,absf(cos(t*PI))) if owner==1 else 1-sin(t*PI)*0.22
            box=Rect2(box.get_center()-Vector2(box.size.x*width,box.size.y)/2,Vector2(box.size.x*width,box.size.y))
        if box.size.x<45 or (owner==1 and t<0.5):back_at(g,box,angle)
        else:
            var level=preload("res://scripts/poker_hand_level_edge.gd").hand_level(p,p.pending,i) if elapsed>=p.DROP_TRAVEL else 1
            card(g,p.pending.cards[i],box,false,false,false,false,angle,1.0,true,level)

static func card_travel(g,p) -> void:
    for flight in p.travel.outgoing:
        var t=clampf(flight.age/p.travel.TOSS_TIME,0,1)
        var source: Rect2=flight.box
        var target=Vector2(-240-flight.slot*28,-100-flight.slot*45) if flight.owner==0 else Vector2(1510+flight.slot*25,-140)
        var size=source.size*(1-t*0.25)
        var box=Rect2(source.get_center().lerp(target,t*t)+Vector2(0,-sin(t*PI)*135)-size/2,size)
        var angle=flight.angle+t*(-1.3-flight.slot*0.15)
        var flip=cos(t*PI)
        box=Rect2(box.get_center()-Vector2(size.x*maxf(0.07,absf(flip)),size.y)/2,Vector2(size.x*maxf(0.07,absf(flip)),size.y))
        if box.size.x<45 or flight.owner==1 or flip<0:back_at(g,box,angle)
        else:card(g,flight.card,box,false,false,false,false,angle)
    for flight in p.travel.incoming.values():
        if flight.age<0:continue
        var owner=flight.owner
        var index=-1
        for i in p.hands[owner].size():
            if p.hands[owner][i].uid==flight.card.uid:index=i;break
        if index<0:continue
        var t=clampf(flight.age/p.travel.DEAL_TIME,0,1)
        var u=smoothstep(0,1,t)
        var start=DECK if owner==0 else Rect2(246,258,20,28)
        var end=p.hand_motion.rect(p,index) if owner==0 else rival_hand_rect(index)
        var size=start.size.lerp(end.size,u)
        var box=Rect2(start.get_center().lerp(end.get_center(),u)+Vector2(-sin(t*PI)*20,-sin(t*PI)*85)-size/2,size)
        var angle=lerpf(0.30,p.hand_motion.angle(p,index) if owner==0 else 0,u)+sin(t*PI)*0.30
        var width=maxf(0.07,absf(cos(t*PI)))
        box=Rect2(box.get_center()-Vector2(size.x*width,size.y)/2,Vector2(size.x*width,size.y))
        if box.size.x<45 or owner==1 or t<0.5:back_at(g,box,angle)
        else:card(g,flight.card,box,false,false,false,false,angle)

static var example_cache={}
static var example_scores={}
static var example_styles={}
static func hand_example(kind: int) -> Array:
    if not example_cache.has(kind):
        var ranks=[[14,11,8,5,2],[8,8,4,3,2],[8,8,4,4,2],[8,8,8,4,2],[5,6,7,8,9],[2,5,8,11,14],[8,8,8,4,4],[9,9,9,9,2],[5,6,7,8,9]][kind]
        var suits=[[0,1,2,3,0],[0,1,0,2,3],[0,1,0,1,3],[0,1,2,0,1],[0,1,2,3,0],[3,3,3,3,3],[0,1,2,0,1],[0,1,2,3,0],[0,0,0,0,0]][kind]
        var cards=[]
        for i in 5:cards.append(Rules.card(ranks[i],suits[i],-100-kind*10-i))
        example_cache[kind]=cards
    return example_cache[kind]

static func hand_example_row(g,kind: int,point: Vector2) -> void:
    var cards=hand_example(kind)
    if not example_scores.has(kind):example_scores[kind]=Rules.evaluate(cards).scoring
    var scoring=example_scores[kind]
    var font=preload("res://scripts/card_typography.gd").face()
    for i in cards.size():
        var c=cards[i]
        var box=Rect2(point+Vector2(i*32,0),Vector2(29,41))
        var active=i in scoring
        if not example_styles.has(active):
            var style=StyleBoxFlat.new();style.bg_color=Color("fbf7ef") if active else Color("9ba8a0")
            style.border_color=Color("64766c");style.set_border_width_all(1);style.set_corner_radius_all(2)
            example_styles[active]=style
        var paper=example_styles[active]
        g.draw_style_box(paper,box)
        var color=SUIT_INKS[c.suit]
        Print.text(g,box.position+Vector2(3,11),Rules.rank_name(c.rank),11,color,false,font)
        Suits.draw(g,Rules.SUIT_TYPES[c.suit],box.get_center()+Vector2(0,1),11,color)
        Print.text(g,box.end-Vector2(9,3),Rules.rank_name(c.rank),8,color,false,font)

static func table_card_rect(index: int, count: int) -> Rect2:
    var width=150 if Roster.crisp_poker else 125 if Roster.royal_poker else 152
    return Rect2(TABLE.get_center().x+(index-(count-1)/2.0)*(width+12)-width/2.0,345,width,208)

static func hit_fx(g,p,box: Rect2,e: Dictionary,link: bool=false) -> void:
    var tint=Color.from_hsv(fposmod(p.count_index*0.19+p.total_plays[0]*0.07+p.total_plays[1]*0.13,1),0.55,1)
    var elapsed=p.count_age-p.impact_at(e)
    if link and e.kind=="joker":
        var from=owned_joker_rect(p,p.pending.owner,e.index).get_center()
        var to=box.get_center()
        var travel=clampf(p.count_age/p.impact_at(e),0,1)
        var points=PackedVector2Array()
        var control=Vector2((from.x+to.x)/2,minf(from.y,to.y)-55)
        for step in 13:
            var t=travel*step/12.0
            points.append(from.lerp(control,t).lerp(control.lerp(to,t),t))
        if elapsed<0.15:
            g.draw_polyline(points,Color(tint,0.65*(1-maxf(0,elapsed)/0.15)),3,true)
            g.draw_circle(points[-1],5,tint)
    if elapsed<0:return
    var life=clampf(elapsed/0.43,0,1)
    g.draw_arc(box.get_center(),30+life*62,0,TAU,32,Color(tint,(1-life)*0.6),2)
    if g.gibs_enabled:
        for i in 12:
            var angle=i*TAU/12+p.count_index*0.4
            var at=box.get_center()+Vector2(cos(angle),sin(angle))*(20+life*95)
            g.draw_rect(Rect2(at,Vector2.ONE*3),Color(tint,1-life))
    # Conditional group bonuses apply once; don't print their full amount on
    # every qualifying card and suggest that the bonus was awarded repeatedly.
    if not (e.kind=="joker" and e.id in [1,295,300]):
        var label=e.label.split(" / ")[0]
        centered(g,Vector2(box.get_center().x,(box.position.y-10 if e.kind=="held" else 565)-life*7),label,17,Color(tint,1-life*0.45),135)

static func table(g,p) -> void:
    var shown=p.pending if not p.pending.is_empty() else p.outgoing if p.clear_age<0.5 else {}
    var owner=int(shown.get("owner",p.side))
    var tint=CYAN if owner==0 else RED
    if not shown.is_empty():centered(g,Vector2(TABLE.get_center().x,329),"YOUR HAND" if owner==0 else p.opponent+" / RIVAL HAND",22,tint,1000)
    if shown.is_empty():
        centered(g,Vector2(TABLE.get_center().x,329),"YOUR TURN" if p.side==0 else p.opponent+" IS THINKING",20,MUTED,1000)
        if p.side==0 and not p.selected.is_empty() and p.can_act():
            var preview=p.preview(p.selected)
            if preview.get("warning","")!="":
                centered(g,Vector2(TABLE.get_center().x,417),preview.name+" / 0 POINTS",36,RED,1000)
                blurb(g,preview.warning,Vector2(TABLE.position.x+65,462),990,24,INK,3)
                return
        return
    var e=p.current_event()
    var cards=shown.cards
    var clearing=p.pending.is_empty()
    var fade=1-smoothstep(0,0.5,p.clear_age) if clearing else 1.0
    for i in cards.size():
        var box=table_card_rect(i,cards.size())
        var angle=0.0
        var targeted=not e.is_empty() and e.active and i in e.get("targets",[]) and e.get("scope","")=="cards"
        var global=not e.is_empty() and e.active and e.get("scope","")=="hand" and i in e.get("targets",[])
        if table_in_flight(p,i):continue
        if not clearing and not targeted and not global:
            var landed=p.play_age-i*p.DROP_INTERVAL-p.DROP_TRAVEL-0.18
            var drift=preload("res://scripts/poker_idle_motion.gd").sample(p.hand_motion.idle_clock,cards[i].uid,0.7*smoothstep(0,0.5,landed))
            box.position+=Vector2(drift.x,drift.y);angle+=drift.z
        if targeted and p.count_age>=p.impact_at(e):
            var elapsed=p.count_age-p.impact_at(e)
            var power=1.35 if e.kind in ["joker","retrigger"] else 1.0
            var movement=1.0 if g.screen_shake else 0.35
            box.position.y-=sin(minf(1,elapsed/0.24)*PI)*25*power*movement
            box.position.x+=sin(elapsed*32)*7*exp(-elapsed*12)*movement
            angle=sin(elapsed*38)*0.12*power*exp(-elapsed*9)*movement
            var bump=sin(minf(1,elapsed/0.22)*PI)*0.04*power*movement
            box=Rect2(box.get_center()-box.size*(1+bump)/2,box.size*(1+bump))
        if clearing:box.position.y+=(1-fade)*(-100 if owner==1 else 70)
        var level=preload("res://scripts/poker_hand_level_edge.gd").hand_level(p,shown,i)
        card(g,cards[i],box,false,false,targeted or global,false,angle,fade,true,level)
        if i not in shown.result.scoring:
            centered(g,Vector2(box.get_center().x,box.position.y-10),"NOT SCORING",12,Color(MUTED,fade),box.size.x)
        if targeted:hit_fx(g,p,box,e,true)
    var hand_level=int(shown.get("hand_level",p.levels[owner][shown.result.kind]))
    var level_ink=preload("res://scripts/poker_hand_level_edge.gd").color(hand_level,g.clock) if hand_level>1 and shown.result.score>0 else GOLD
    centered(g,Vector2(TABLE.get_center().x,581),shown.result.name+" / LV "+str(hand_level),26,Color(level_ink,fade))
    if shown.result.get("warning","")!="":
        centered(g,Vector2(TABLE.get_center().x,609),"0 POINTS / "+shown.result.warning,19,RED,1060)
    elif not e.is_empty():
        var label=(Jokers.title(e.id)+" / " if e.kind=="joker" else "")+e.label
        if e.kind=="base":label="BASE / %s CHIPS × %s MULT" % [Score.number(e.chips),Score.number(e.mult)]
        centered(g,Vector2(TABLE.get_center().x,609),label,22,CYAN if e.kind in ["card","retrigger"] else GOLD,1060)
    elif not clearing:centered(g,Vector2(TABLE.get_center().x,609),"+%s POINTS" % Score.number(shown.result.score),25,CYAN)

static func hand(g,p) -> void:
    var best=[]
    if p.hints and p.can_act():best=p.best_hint()
    var hovered=p.hand_hit(g.get_global_mouse_position()) if p.can_act() else -1
    # Preserve the fan's left-to-right overlap, regardless of click order.
    for i in p.hands[0].size():
        if p.travel.is_incoming(0,p.hands[0][i].uid):continue
        if p.dragging and i in p.selected:continue
        var box=p.hand_motion.rect(p,i)
        var e=p.current_event()
        var held=not e.is_empty() and e.kind=="held" and e.id==p.hands[0][i].uid
        card(g,p.hands[0][i],box,i in p.selected,false,i in best or held,i==hovered,p.hand_motion.angle(p,i))
        if held:hit_fx(g,p,box,e)
    if p.dragging:
        for index in p.selected.size():
            var box=Rect2(p.drag_position+Vector2(index*25,-90),hand_rect(0,1).size)
            card(g,p.hands[0][p.selected[index]],box,true,false,false,false)
    # Use the same rotated, overlapping hit test as selection, even at fan edges.
    if hovered>=0 and not p.dragging and not p.travel.is_incoming(0,p.hands[0][hovered].uid):
        card_help(g,p.hands[0][hovered])
    var count_label="%d / %d" % [p.travel.visible_count(p,0),p.hand_limit(0)]
    if not p.selected.is_empty() and p.can_act():
        var preview=p.preview(p.selected)
        if not preview.is_empty():
            count_label+="   /   "+preview.name+"   /   %d SELECTED" % p.selected.size()
            if preview.warning!="":g.ui_help.offer(PLAY,"BOSS WARNING",preview.warning,true)
    elif p.sort_age<1.6:count_label+="   /   SORTED BY "+("SUIT" if p.sort_by_suit else "RANK")
    centered(g,Vector2(800,860),count_label,17,INK,880)
    var sort_frame=StyleBoxFlat.new()
    sort_frame.bg_color=Color("24352e")
    sort_frame.border_color=INK;sort_frame.set_border_width_all(2)
    sort_frame.set_corner_radius_all(5)
    sort_frame.shadow_size=3;sort_frame.shadow_offset=Vector2(0,3)
    sort_frame.shadow_color=Color(0,0,0,0.5)
    g.draw_style_box(sort_frame,SORT)
    centered(g,Vector2(780,887),"SORT HAND",19,INK,200)
    var blocked=not p.selected.is_empty() and p.can_act() and p.preview(p.selected).get("warning","")!=""
    hand_button(g,PLAY,"PLAY / 0 POINTS" if blocked else "PLAY HAND",Color("b94f4d") if blocked else Color("378ba5"),p.can_act() and not p.selected.is_empty())
    hand_button(g,DISCARD,"DISCARD",Color("b94f4d"),p.can_act() and not p.selected.is_empty() and p.discards[0]>0)
    hand_button(g,SORT_RANK,"RANK",Color("b97d25"),p.can_act(),p.sort_enabled and not p.sort_by_suit)
    hand_button(g,SORT_SUIT,"SUIT",Color("b97d25"),p.can_act(),p.sort_enabled and p.sort_by_suit)
    g.ui_help.offer(PLAY,"PLAY HAND / ENTER","Play your selected cards. You have %d plays left." % p.plays_left(0),true)
    g.ui_help.offer(DISCARD,"DISCARD / %d LEFT" % p.discards[0],"Replace your selected cards. This uses one discard, and keeps your scoring play.",true)
    g.ui_help.offer(SORT_RANK,"SORT BY RANK","Highest rank on the left, lowest on the right. Your selected cards stay raised.",true)
    g.ui_help.offer(SORT_SUIT,"SORT BY SUIT","Group Spades, Hearts, Diamonds, then Clubs. Within each suit, highest ranks come first. New cards keep this order.",true)
    deck_stack(g,p)
    if p.autoplay:text(g,Vector2(1100,305),"AI VS AI / JOHNROMEROAI",16,CYAN)

static func hand_button(g,box: Rect2,label: String,tint: Color,enabled: bool,selected: bool=false,subtitle: String="") -> void:
    g.button_sound_regions.append({"rect":box,"enabled":enabled and not g.busy,"sound":"BL_button"})
    var hovered=enabled and box.has_point(g.get_global_mouse_position())
    var style=StyleBoxFlat.new()
    style.bg_color=(tint.lightened(0.13) if hovered else tint) if enabled else Color("34413c")
    style.border_color=INK if selected else style.bg_color.lightened(0.12)
    style.set_border_width_all(2 if selected else 1);style.set_corner_radius_all(4)
    style.shadow_color=Color(0,0,0,0.65);style.shadow_size=2;style.shadow_offset=Vector2(0,3)
    g.draw_style_box(style,box)
    centered(g,box.get_center()+Vector2(0,-2 if subtitle!="" else 8),label,26,INK if enabled else Color("81918a"),box.size.x-12)
    if subtitle!="":centered(g,box.get_center()+Vector2(0,22),subtitle,13,INK,box.size.x-16)

static func deck_stack(g,p) -> void:
    var remaining=p.travel.pile_count(p,0)
    var layers=mini(5,maxi(1,ceili(remaining/10.0)))
    for i in range(layers-1,-1,-1):
        var box=face_bounds(Rect2(DECK.position+Vector2(i*1.5,i*2.2),DECK.size))
        g.draw_set_transform(box.get_center(),0.035)
        if Roster.aspecs_poker and remaining>0:
            back(g,Rect2(-box.size/2,box.size))
        elif Roster.royal_poker or Roster.crisp_poker or Roster.pixel_poker or Roster.aspecs_poker:
            var paper=StyleBoxFlat.new();paper.bg_color=Color("f5efdf")
            paper.set_corner_radius_all(8 if Roster.royal_poker else 4)
            paper.border_color=Color("c4c7b9");paper.set_border_width_all(1)
            g.draw_style_box(paper,Rect2(-box.size/2,box.size))
        else:g.draw_rect(Rect2(-box.size/2,box.size),Color("f5efdf"))
        if i==0 and remaining>0:back(g,Rect2(-box.size/2,box.size))
        elif not Roster.royal_poker and not Roster.crisp_poker and not Roster.pixel_poker and not Roster.aspecs_poker:g.draw_rect(Rect2(-box.size/2,box.size).grow(-2),Color("c4c7b9"),false,1)
        g.draw_set_transform(Vector2.ZERO)
    centered(g,Vector2(DECK.get_center().x,659),"YOUR DECK",16,MUTED,120)
    centered(g,Vector2(DECK.get_center().x,869),"%d / %d" % [remaining,p.decks[0].size()],21,INK,130)
    g.ui_help.offer(DECK.grow(8),"YOUR DRAW PILE","%d cards left to draw out of %d in your deck. Used cards return when the next round starts." % [remaining,p.decks[0].size()],true)

static func shop(g,p) -> void:
    preload("res://scripts/poker_shop_view.gd").draw(g,p)

static func purchase_effect(g,p) -> void:
    if p.receipt.is_empty() or p.purchase_age>1.3:return
    var item=p.receipt.item
    var t=clampf(p.purchase_age/0.65,0,1)
    var source=offer_rect(p.receipt.slot)
    if item.type=="joker" and t<1:
        var begin=p.receipt.get("source",Rect2(source.position+Vector2(14,10),Vector2(120,168)))
        var end=owned_joker_rect(p,0,p.receipt.joker_slot)
        var box=Rect2(begin.position.lerp(end.position,smoothstep(0,1,t))+Vector2(sin(t*PI)*35,-sin(t*PI)*35),begin.size.lerp(end.size,t))
        joker(g,p,item.id,box,-1,-1,item.edition)
    var center=source.get_center()
    var color=Color.from_hsv(fposmod(p.purchase_serial*0.23,1),0.45,1)
    for i in 16:
        var a=i*TAU/16
        var age=clampf(p.purchase_age/1.3,0,1)
        var point=center+Vector2(cos(a),sin(a))*Vector2(170,80)*age
        g.draw_rect(Rect2(point,Vector2.ONE*4),Color(color,1-age))

static func results(g,p) -> void:
    if p.phase=="game_over" or preload("res://scripts/poker_defeat.gd").won(p):
        preload("res://scripts/poker_defeat.gd").draw(g,p)
        return
    panel(g,Rect2(375,210,925,575),GOLD)
    var title="DRAW / REPLAY THIS ROUND" if p.result.winner<0 else "YOU WON THE ROUND" if p.result.winner==0 else p.opponent+" WON THE ROUND"
    var boss_result=preload("res://scripts/poker_boss_result.gd")
    if boss_result.active(p):title=boss_result.title(p)
    if p.phase=="stage_result":title="STAGE %d CLEARED!" % p.stage
    elif p.phase=="game_over":title="YOUR POKER RUN ENDS"
    centered(g,Vector2(837,276),title,38,GOLD,860)
    centered(g,Vector2(837,325),str(p.result.boss) if boss_result.active(p) else "PLAYS / YOU %d / RIVAL %d" % [p.play_limit(0),p.play_limit(1)],24,GOLD if boss_result.active(p) else MUTED)
    if boss_result.active(p):centered(g,Vector2(837,355),boss_result.status(p),20,CYAN,850)
    for owner in 2:
        var x=610+owner*445
        centered(g,Vector2(x,391),"YOU" if owner==0 else p.opponent,25,CYAN if owner==0 else Opponents.color(p.opponent),390)
        centered(g,Vector2(x,458),Score.number(p.shown_result_score(owner)),52,INK,380)
        centered(g,Vector2(x,508),"ROUND WINS / %d" % p.wins[owner],24,GOLD,390)
        centered(g,Vector2(x,550),"SHOP INCOME +$%d" % shown_income(p,owner),20,MUTED,390)
        if p.result.penalties[owner]>0:centered(g,Vector2(x,584),"BOSS PENALTY −%d" % p.result.penalties[owner],21,RED,390)
    centered(g,Vector2(837,648),"RUN SCORE / "+Score.number(p.run_score),29,GOLD,850)
    centered(g,Vector2(837,692),"Equal starting decks, equal turns. Your purchases carry into later rounds.",20,MUTED,850)
    g.button(CONTINUE,"NEW POKER RUN" if p.phase=="game_over" else "NEXT STAGE" if p.phase=="stage_result" else "REPLAY ROUND" if p.result.winner<0 else "NEXT ROUND / SHOP")
    g.button(RESULT_HOME,"MAIN MENU")
    g.button(p.Review.button(p),"ROUND BREAKDOWN")

static func rules(g,p) -> void:
    g.draw_rect(Rect2(0,0,1440,940),Color(0,0,0,0.88))
    panel(g,Rect2(90,75,1260,745),GOLD)
    centered(g,Vector2(720,129),"POKER / CHIPS × MULT",40,GOLD)
    text(g,Vector2(125,182),"STANDARD POKER HANDS",25,CYAN)
    for kind in range(8,-1,-1):
        var y=228+(8-kind)*48
        text(g,Vector2(125,y),Rules.NAMES[kind],22)
        var level=hand_level(p,kind)
        centered(g,Vector2(363,y),"LV %d" % level,15,GOLD,62)
        hand_value_badges(g,kind,level,Vector2(571,y-24))
        hand_example_row(g,kind,Vector2(400,y-26))
        text(g,Vector2(125,y+21),["One highest card","Two of the same rank","Two different pairs","Three of the same rank","Five consecutive ranks","Five cards of one suit","Three of a kind plus a pair","Four of the same rank","A Straight in one suit"][kind],15,MUTED)
    paragraph(g,"Extra copies from the shop can also make Five of a Kind, Flush House and Flush Five.",Vector2(125,689),510,19,MUTED)
    text(g,Vector2(760,182),"A DUEL AGAINST THE RIVAL",25,RED)
    var lines=[
        "Each player starts with a separate, identical 52-card deck: ranks 2–Ace and four suits. Each rank has the same monster in every suit, from Slime at 2 to Purple Worm at Ace. Rank and suit decide hands.",
        "Draw eight cards. Select or drag up to five. Only cards that make your poker hand score. A High Card is always a hand.",
        "Start with four scoring plays, four discards and eight cards in hand. Vouchers can raise these limits for the run. Discards do not spend plays.",
        "Hand Chips + scoring card Chips, then Joker effects: final Chips × Mult. Face cards add 10 Chips; Aces add 11. Aces can also be low in A–2–3–4–5.",
        "Jokers count left to right. Click two of your Jokers to swap their order. Put +Mult before ×Mult for a stronger result. Hold left-click to count 2.75× faster.",
        "Highest round total wins. First to three duel wins earns a preparation shop, then a mandatory solo boss battle. Reach his stage target within your remaining plays to clear the stage; missing it ends your run. Each new stage has a fresh rival; you keep your build. Ties in duels replay.",
        "Buy up to two things: two direct offers and two choice packs are available. Each pack reveals two rewards; keep one. Rerolls refresh direct offers. Money carries over between rounds.",
        "Poker has its own save and Joker abilities. Monster Combos runs stay separate. JOHNROMEROGOD shows hints; JOHNROMEROAI lets both sides play."
    ]
    var y=218.0
    for value in lines:
        paragraph(g,value,Vector2(760,y),550,17)
        var rows=preload("res://scripts/field_guide.gd").lines(g.font,value,550,17).size()
        y+=rows*24+12
    g.button(CLOSE_HELP,"GOT IT / CONTINUE")

static func overlays(g,p) -> void:
    if p.help_open:rules(g,p);return
    if p.confirm_new:
        g.draw_rect(Rect2(0,0,1440,940),Color(0,0,0,0.8))
        panel(g,Rect2(375,300,690,310),GOLD)
        centered(g,Vector2(720,364),"START A NEW POKER RUN?",31,GOLD,640)
        paragraph(g,"This replaces only your Poker run. Your Monster Combos run and permanent unlocks stay.",Vector2(420,420),600,23)
        g.button(Rect2(425,510,260,55),"START NEW RUN")
        g.button(Rect2(755,510,260,55),"KEEP THIS RUN")
    elif p.paused:
        g.draw_rect(Rect2(0,0,1440,940),Color(0,0,0,0.78))
        panel(g,Rect2(440,250,560,465),CYAN)
        centered(g,Vector2(720,304),"POKER / PAUSED",33,GOLD)
        for i in 5:g.button(Rect2(540,335+i*75,360,55),["RESUME","POKER RULES","OPTIONS","NEW POKER RUN","SAVE / MAIN MENU"][i])

static func boss_entrance(g,p) -> void:
    if p.solo_boss:
        preload("res://scripts/poker_solo_boss_view.gd").intro(g,p)
        return
    g.ui_help.reset()
    g.draw_rect(Rect2(0,0,1440,940),Color(0.015,0.025,0.035,0.9))
    var t=clampf(p.boss_intro_age/0.45,0,1)
    var drop=-55*pow(1-t,3)
    var pulse=0.5+0.5*sin(p.boss_intro_age*3)
    for i in 3:
        g.draw_arc(Vector2(720,455),270+i*44,p.boss_intro_age*0.15+i,p.boss_intro_age*0.15+i+TAU*0.8,64,Color(RED,0.07+pulse*0.04),2)
    g.draw_set_transform(Vector2(0,drop))
    UI.panel(g,Rect2(270,170,900,590),Color("241d30"),RED)
    g.draw_rect(Rect2(286,186,868,558),Color(GOLD,0.35),false,1)
    g.draw_circle(Vector2(720,181),35,Color("4a2534"))
    g.draw_arc(Vector2(720,181),35,0,TAU,48,GOLD,3)
    centered(g,Vector2(720,198),"!",48,GOLD,60)
    centered(g,Vector2(720,284),"BOSS ROUND",64,RED,800)
    centered(g,Vector2(720,329),"STAGE %d / ROUND %d" % [p.stage,p.round_number],22,MUTED,780)
    centered(g,Vector2(720,408),p.boss().name,46,GOLD,800)
    g.draw_line(Vector2(400,434),Vector2(1040,434),Color(GOLD,0.35),2)
    var lines=preload("res://scripts/field_guide.gd").lines(g.font,p.boss().rule,700,27)
    for row in lines.size():centered(g,Vector2(720,486+row*36),lines[row],27,INK,720)
    centered(g,Vector2(720,613),"THIS RULE APPLIES TO BOTH PLAYERS",20,RED,780)
    hand_button(g,BOSS_CONTINUE,"FACE THE BOSS",Color("a94b55"),p.boss_intro_age>=0.35)
    centered(g,Vector2(720,744),"PRESS ENTER TO CONTINUE",16,MUTED,780)
    g.draw_set_transform(Vector2.ZERO)

static func boss_reminder(g,p) -> void:
    if p.boss_id<0 or p.phase not in ["play","counting"]:return
    var box=Rect2(322,278,775,32) if p.solo_boss else Rect2(322,287,1080,27)
    UI.panel(g,box,Color("38232c"),RED.darkened(0.3))
    centered(g,box.get_center()+Vector2(0,5),p.boss().name+" / HOLD SPACE FOR THE DECREE",15,INK,box.size.x-20)
    g.ui_help.offer(box,"BOSS ROUND / "+p.boss().name,p.boss().rule)

static func draw(g,p) -> void:
    g.ui_help.reset()
    if p.review_open:p.Review.draw(g,p);return
    if p.help_open:rules(g,p);return
    if p.is_boss_defeating():preload("res://scripts/poker_boss_victory.gd").draw(g,p);return
    if p.boss_intro:
        boss_entrance(g,p);overlays(g,p);return
    if p.is_shuffling():
        shuffle(g,p)
        overlays(g,p)
        return
    if p.details_slide>=1.0 and not p.paused and not p.confirm_new:
        detail_drawers(g,p)
        return
    if p.phase!="shop":count_boxes(g,p)
    side_panel(g,p)
    joker_rows(g,p)
    if p.solo_boss and p.phase not in ["shop","stage_result"]:preload("res://scripts/poker_solo_boss_view.gd").portrait(g,p,Rect2(1124,26,280,250))
    if not p.solo_boss:preload("res://scripts/poker_rival_portrait.gd").draw(g,p)
    boss_reminder(g,p)
    if p.phase=="shop":shop(g,p)
    elif p.phase in ["round_result","stage_result","game_over"]:results(g,p)
    else:
        table(g,p);hand(g,p)
        card_travel(g,p)
        table_launches(g,p)
    detail_drawers(g,p)
    if not p.pack_state.is_empty():preload("res://scripts/poker_shop_view.gd").pack(g,p)
    if not p.voucher_state.is_empty():preload("res://scripts/poker_voucher_view.gd").opening(g,p)
    preload("res://scripts/poker_upgrades.gd").draw(g,p)
    p.boss_emblem.draw_floating(g,p)
    overlays(g,p)
