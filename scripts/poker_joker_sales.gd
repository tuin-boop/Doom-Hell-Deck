extends RefCounted
const ACTION=Rect2(1096,178,286,43)
static func allowed(p) -> bool:
    return p.alive and p.phase=="shop" and not p.paused and not p.help_open and not p.confirm_new and p.purchase_target<0 and p.pack_state.is_empty() and p.voucher_state.is_empty() and not p.Upgrades.busy(p)
static func price(p,id: int,owner: int=0) -> int:
    if owner not in [0,1] or id not in p.jokers[owner]:return 0
    var edition=int(p.editions[owner].get(id,0))
    return maxi(1,floori((p.Jokers.price(id)+(2 if edition>0 else 0))/2.0))
static func select(p,id: int) -> bool:
    if not allowed(p) or id not in p.jokers[0]:return false
    p.sale_id=-1 if p.sale_id==id else id
    return true
static func sell(g,p,id: int) -> bool:
    if not allowed(p) or id!=p.sale_id or id not in p.jokers[0]:return false
    var amount=price(p,id);var index=p.jokers[0].find(id);var origins={}
    for i in p.jokers[0].size():origins[p.jokers[0][i]]=p.joker_display_rect(i).position
    p.sale_fx={"id":id,"amount":amount,"box":p.joker_display_rect(index),"edition":p.editions[0].get(id,0),"stamps":p.joker_boosts[0].get(id,0),"age":0.0}
    p.jokers[0].remove_at(index);p.editions[0].erase(id);p.progress[0].erase(id);p.joker_boosts[0].erase(id)
    p.money[0]+=amount;p.sale_id=-1;p.joker_selected=-1;p.preview_key="";p.hint_key=""
    p.joker_motion=origins;p.joker_swap_age=0
    p.receipt={};p.purchase_age=99
    p.message="SOLD %s / +$%d GOLD / JOKER SLOT FREED" % [p.Jokers.title(id),amount]
    g.audio.play("BL_cardSlide1",-15,1.05,true)
    for i in mini(3,amount):p.queue_sound("BL_coin1",i*0.09,-11,1+i*0.05)
    p.save();return true
static func tick(p,delta: float) -> void:
    if p.sale_fx.is_empty():return
    p.sale_fx.age+=delta
    if p.sale_fx.age>=0.85:p.sale_fx={}
static func controls(g,p) -> bool:
    if p.sale_id not in p.jokers[0] or not allowed(p):return false
    var v=p.View;var amount=price(p,p.sale_id)
    v.panel(g,Rect2(1076,68,320,164),v.GOLD)
    v.blurb(g,p.Jokers.title(p.sale_id),Vector2(1096,96),282,23,v.GOLD,2)
    v.blurb(g,"Removes this Joker and its upgrades.",Vector2(1096,140),280,17,v.MUTED,2)
    v.hand_button(g,ACTION,"SELL / +$%d" % amount,Color("ac5555"),true)
    g.ui_help.offer(ACTION,"SELL THIS JOKER","Receive %d gold (half its shop price, rounded down), free a Joker slot and remove this Joker's edition, growth and stamps. Selling does not use a shop purchase. Escape cancels." % amount,true)
    return true
static func draw_fx(g,p) -> void:
    if p.sale_fx.is_empty():return
    var fx=p.sale_fx;var t=clampf(fx.age/0.65,0,1);var eased=smoothstep(0,1,t)
    var start=fx.box.get_center();var target=Vector2(144,225)
    if t<1:
        var center=start.lerp(target,eased)+Vector2(0,-sin(t*PI)*55)
        var size=fx.box.size*lerpf(1,0.12,eased)
        var box=Rect2(center-size/2,size)
        p.View.joker(g,p,fx.id,box,-1,-1,fx.edition,false)
        p.Upgrades.mark(g,p.View.joker_stamp_bounds(fx.id,box),fx.stamps)
    if g.gibs_enabled:
        for i in 12:
            var at=start.lerp(target,clampf(eased+(i%4)*0.04,0,1))+Vector2(sin(i*2.4)*20,cos(i*2.4)*16)*(1-t)
            g.draw_circle(at,1.5+(i%3)*0.4,Color(p.View.GOLD,1-t))
    p.View.centered(g,Vector2(144,319-sin(t*PI)*12),"+$%d" % fx.amount,28,Color(p.View.GOLD,1-smoothstep(0.6,0.85,fx.age)),215)
