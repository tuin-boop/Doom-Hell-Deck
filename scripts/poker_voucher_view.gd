extends RefCounted
const Vouchers=preload("res://scripts/poker_vouchers.gd")
const OPENING=preload("res://scripts/pack_opening_fx.gd")
const SLOT=Rect2(24,510,240,240)
const REDEEM=Rect2(470,725,500,62)
static var art: Texture2D
static func texture() -> Texture2D:
    if art==null:
        var image=Image.load_from_file("res://assets/vouchers/user-voucher-ticket.png")
        if image==null:return null
        # Rotate only the runtime print; keep the supplied PNG unchanged.
        image=image.get_region(image.get_used_rect());image.rotate_90(CLOCKWISE)
        art=ImageTexture.create_from_image(image)
    return art
static func slot(g,p) -> void:
    var offer=p.voucher_offers[0]
    if offer.is_empty():return
    var v=p.View;var data=Vouchers.DATA[offer.id];var color=Color(data.color)
    v.panel(g,SLOT,color)
    v.centered(g,Vector2(144,540),"ROYAL VOUCHER",21,color,220)
    var sold=offer.get("bought",false) or offer.id in p.vouchers[0]
    var tex=texture()
    if tex!=null:g.draw_texture_rect(preload("res://scripts/voucher_foil.gd").texture(g,tex,color,p.age),preload("res://scripts/pack_art.gd").fit(tex,Rect2(42,554,75,136)),false,Color(1,1,1,0.5 if sold else 1))
    if not sold and g.gibs_enabled:
        for i in 3:
            var at=Vector2(50+i*29,569+sin(p.age*1.7+i*2)*28+i*22)
            var shine=0.25+0.65*pow(maxf(0,sin(p.age*2+i*2.1)),3)
            g.draw_line(at-Vector2(3,0),at+Vector2(3,0),Color(color.lightened(0.5),shine),1,true)
            g.draw_line(at-Vector2(0,3),at+Vector2(0,3),Color(color.lightened(0.5),shine),1,true)
    v.blurb(g,data.bonus,Vector2(126,582),123,21,color,3)
    v.hand_button(g,Rect2(41,702,206,32),"REDEEMED" if sold else "OPEN / $10",Color("9b7436"),not sold and p.money[0]>=10 and p.shop_counts[0]<2)
    g.ui_help.offer(SLOT,data.name,data.detail+" Permanent for this run. Costs 10 gold and one shop purchase. Redeem once; uses no Joker slot.",true)
static func opening(g,p) -> void:
    if p.voucher_state.is_empty():return
    var state=p.voucher_state;var data=Vouchers.DATA[state.id];var v=p.View;var color=Color(data.color)
    g.ui_help.reset();g.draw_rect(Rect2(0,0,1440,940),Color(0.01,0.025,0.035,0.96))
    v.panel(g,Rect2(235,110,970,730),color)
    v.centered(g,Vector2(720,178),"ROYAL FAVOR GRANTED" if state.redeemed else "A ROYAL VOUCHER",46,v.GOLD,900)
    v.centered(g,Vector2(720,225),data.name,29,color,880)
    var tex=texture()
    if not state.redeemed:
        if state.age>=1.15:
            var t=smoothstep(1.15,1.95,state.age)
            if tex!=null:
                g.draw_set_transform(Vector2(720,385),-0.05*(1-t),Vector2.ONE*(0.6+0.4*t))
                g.draw_texture_rect(preload("res://scripts/voucher_foil.gd").texture(g,tex,color,p.age+state.age),preload("res://scripts/pack_art.gd").fit(tex,Rect2(-75,-115,150,230)),false,Color(1,1,1,t))
                g.draw_set_transform(Vector2.ZERO)
            v.centered(g,Vector2(720,568),data.bonus,41,color,870)
            v.blurb(g,data.detail,Vector2(335,620),780,24,v.INK,3)
        if tex!=null:OPENING.draw(g,tex,0,state.age,color,Vector2(720,385))
        v.hand_button(g,REDEEM,"REDEEM VOUCHER",Color("3a8b76"),state.age>=1.95)
    else:
        var t=state.reveal_age
        var scale=1+sin(minf(1,t/0.55)*PI)*0.07
        v.centered(g,Vector2(720,335),"REDEEMED",30,v.GOLD,880)
        g.draw_set_transform(Vector2(720,441),0,Vector2.ONE*scale)
        v.centered(g,Vector2(0,0),data.bonus,49,color,850)
        g.draw_set_transform(Vector2.ZERO)
        v.centered(g,Vector2(720,513),"FOR THE REST OF THIS RUN",25,v.GOLD,880)
        v.blurb(g,data.detail,Vector2(335,575),780,25,v.INK,3)
        if g.gibs_enabled and t<2.1:
            for i in 42:
                var angle=i*2.39996;var at=Vector2(720,435)+Vector2(cos(angle),sin(angle))*(40+t*(95+i%7*17))
                g.draw_rect(Rect2(at,Vector2.ONE*(3+i%3)),Color(color,maxf(0,1-t/2.1)))
        v.hand_button(g,REDEEM,"BACK TO THE SHOP",Color("a77d37"),t>=0.7)
