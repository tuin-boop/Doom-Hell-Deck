extends RefCounted
const V=preload("res://scripts/poker_view.gd")
const Roster=preload("res://scripts/monster_families.gd")
const Crisp=preload("res://scripts/crisp_poker_face.gd")
const Pixel=preload("res://scripts/pixel_poker_face.gd")
const Aspecs=preload("res://scripts/aspecs_poker_face.gd")
const NAMES=["MONSTERS","RETIRED","CLASSIC","TUIN EDITION","CRISP","PIXELCARDS","ASPECS"]
const NOTES=["STANDARD MONSTER ART","","CLASSIC PLAYING CARDS","ROYAL FACES","SHARP PIXEL CARDS","TEXTURED PIXEL CARDS","LIGHT & DARK PIXEL CARDS"]
const COLORS=[Color("73c6ac"),Color("9fa4e9"),Color("7ecbdf"),Color("e9bc65"),Color("eb999c"),Color("e69b63"),Color("a9a0f1")]
const VISIBLE=[0,2,3,4,5,6]
const BACK=Rect2(85,824,330,52)
const PREV_BACKS=Rect2(85,758,140,38)
const NEXT_BACKS=Rect2(235,758,140,38)
var back_page=0
var opened_at=0.0
var last_frame=0.0
var hover_mix=[0.0,0.0,0.0,0.0,0.0,0.0,0.0]

func open(g) -> void:
    opened_at=Time.get_ticks_msec()/1000.0;last_frame=opened_at
    hover_mix.fill(0.0)
    back_page=int(g.pixel_card_back/3) if g.pixel_card_art else 0
    g.hell_meld.profile.ensure_loaded()
    g.frontend.skins_open=true
    g.ui_help.reset()

static func current(g) -> int:
    return 6 if g.aspecs_card_art else 5 if g.pixel_card_art else 4 if g.crisp_card_art else 3 if g.royal_card_art else 2 if g.hide_card_art else 0

static func equip(g,index: int) -> void:
    if index==1:index=0 # Migrate the removed retro style without changing other saved IDs.
    g.original_card_art=false;g.hide_card_art=index>=2
    g.royal_card_art=index==3;g.crisp_card_art=index==4
    g.pixel_card_art=index==5;g.aspecs_card_art=index==6
    g.apply_options();g.save_view_setting()

func tile(index: int) -> Rect2:
    var age=Time.get_ticks_msec()/1000.0-opened_at
    var t=clampf((age-index*0.045)/0.42,0,1)
    return Rect2(85+maxi(0,VISIBLE.find(index))*215,210+30*pow(1-t,3),180,410)

static func back_tile(index: int) -> Rect2:return Rect2(520+index*277,655,255,140)

func preview(g,index: int,box: Rect2,lift: float) -> void:
    # Preview flags are scoped to this draw; the equipped skin is never changed.
    var saved=[Roster.original_16bit,Roster.art_hidden,Roster.royal_poker,Roster.crisp_poker,Roster.pixel_poker,Roster.aspecs_poker]
    Roster.original_16bit=false;Roster.art_hidden=index>=2
    Roster.royal_poker=index==3;Roster.crisp_poker=index==4
    Roster.pixel_poker=index==5;Roster.aspecs_poker=index==6
    var back_box=Rect2(box.position+Vector2(98,124-lift*9),Vector2(75,108))
    g.draw_set_transform(back_box.get_center(),0.13+lift*0.025)
    V.back(g,Rect2(-back_box.size/2,back_box.size))
    g.draw_set_transform(Vector2.ZERO)
    V.card(g,{"rank":12,"suit":1,"uid":-1,"enhancement":""},Rect2(box.position+Vector2(10,103-lift*17),Vector2(120,166)),false,false,false,false,-0.075-lift*0.018)
    Roster.original_16bit=saved[0];Roster.art_hidden=saved[1]
    Roster.royal_poker=saved[2];Roster.crisp_poker=saved[3]
    Roster.pixel_poker=saved[4];Roster.aspecs_poker=saved[5]

func draw(g) -> void:
    var now=Time.get_ticks_msec()/1000.0
    var delta=clampf(now-last_frame,0,0.05);last_frame=now
    var chosen=current(g);var pointer=g.get_global_mouse_position()
    g.draw_menu_backdrop()
    g.draw_rect(Rect2(0,0,1440,940),Color(0.015,0.035,0.045,0.88))
    for i in 30:
        var at=Vector2(fposmod(i*193.1+sin(now*0.5+i)*12,1440),940-fposmod(now*(9+i%4)+i*73,940))
        g.draw_circle(at,1.5,Color(COLORS[i%NAMES.size()],0.18))
    V.centered(g,Vector2(720,113),"CARD SKINS",53,V.GOLD,1300)
    V.centered(g,Vector2(720,154),"Choose your deck's look. Applied instantly.",22,V.MUTED,1300)
    for i in VISIBLE:
        var box=tile(i);var hovered=box.has_point(pointer)
        hover_mix[i]=lerpf(hover_mix[i],1.0 if hovered else 0.0,1-exp(-delta*14))
        var tint=COLORS[i]
        if chosen==i:
            for ring in range(3,0,-1):
                g.draw_rect(box.grow(ring*3),Color(tint,0.05+0.02*sin(now*3)),false,2)
        V.UI.panel(g,box,Color("203338") if chosen==i else Color("13262c"),tint if chosen==i else Color(tint,0.4+hover_mix[i]*0.4))
        V.centered(g,box.position+Vector2(90,41),NAMES[i],24,tint,162)
        V.centered(g,box.position+Vector2(90,69),NOTES[i],13,V.MUTED,162)
        preview(g,i,box,hover_mix[i])
        var button=Rect2(box.position+Vector2(15,331),Vector2(150,52))
        V.hand_button(g,button,"EQUIPPED" if chosen==i else "USE SKIN",tint.darkened(0.35),true,chosen==i)
        if chosen==i:V.centered(g,box.position+Vector2(90,399),"YOUR CURRENT DECK",13,tint,162)
        g.ui_help.offer(box,NAMES[i],"Use this card skin. Your choice is saved and applies to the Poker table, shop cards and animations.")
    var aspecs=chosen==6
    var pixel=chosen==5
    if not pixel:back_page=0
    V.text(g,Vector2(88,703),"ASPECS STYLE" if aspecs else "PIXELCARDS BACKS" if pixel else "CRISP BACKS",25,V.GOLD)
    V.blurb(g,"Choose light or dark cards with their matching back." if aspecs else "14 backs / page %d of 5" % (back_page+1) if pixel else "Pick a matching back to equip Crisp.",Vector2(88,738),380,19,V.MUTED,2)
    if pixel:
        V.hand_button(g,PREV_BACKS,"PREV",Color("6c4935"),true)
        V.hand_button(g,NEXT_BACKS,"NEXT",Color("6c4935"),true)
    for i in 2 if aspecs else mini(3,14-back_page*3) if pixel else 3:
        var index=back_page*3+i if pixel else i
        var box=back_tile(i);var selected=g.aspecs_variant==i if aspecs else g.pixel_card_back==index if pixel else chosen==4 and g.crisp_card_back==i
        var name=Aspecs.VARIANTS[i] if aspecs else Pixel.BACK_NAMES[index] if pixel else Crisp.BACK_NAMES[i]
        V.UI.panel(g,box,Color("273a3d") if selected else Color("14272d"),V.GOLD if selected else Color("486266"))
        if aspecs:Aspecs.back(g,Rect2(box.position+Vector2(17,15),Vector2(75,110)),i)
        else:g.draw_texture_rect(Pixel.back_texture(index) if pixel else Crisp.sharp(Crisp.BACKS[i]),Rect2(box.position+Vector2(17,15),Vector2(79,110)),false)
        V.centered(g,box.position+Vector2(172,61),name,22,V.GOLD if selected else V.INK,140)
        V.centered(g,box.position+Vector2(172,94),"EQUIPPED" if selected else "USE STYLE" if aspecs else "USE BACK",14,V.MUTED,140)
        g.ui_help.offer(box,("ASPECS / " if aspecs else "PIXELCARDS / " if pixel else "CRISP / ")+name,"Equip this matching back. Both players' face-down cards, draw piles and shuffle animations use it.")
    g.button(BACK,"BACK TO POKER" if g.modal=="home" else "BACK TO OPTIONS")
    V.centered(g,Vector2(1030,858),"EQUIPPED / "+NAMES[chosen],20,COLORS[chosen],650)

func click(g,point: Vector2) -> void:
    if current(g)==5 and (PREV_BACKS.has_point(point) or NEXT_BACKS.has_point(point)):
        back_page=posmod(back_page+(1 if NEXT_BACKS.has_point(point) else -1),5)
        g.audio.play("BL_button",-20)
        return
    if BACK.has_point(point):g.frontend.skins_open=false
    else:
        var picked=false
        for i in VISIBLE:
            if tile(i).has_point(point):equip(g,i);back_page=int(g.pixel_card_back/3) if i==5 else 0;picked=true;break
        if not picked:
            var aspecs=current(g)==6
            var pixel=current(g)==5
            for i in 2 if aspecs else mini(3,14-back_page*3) if pixel else 3:
                if back_tile(i).has_point(point):
                    if aspecs:g.aspecs_variant=i;equip(g,6)
                    elif pixel:g.pixel_card_back=back_page*3+i;equip(g,5)
                    else:g.crisp_card_back=i;equip(g,4)
                    picked=true;break
        if not picked:return
    g.audio.play("BL_button",-20)
