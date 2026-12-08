extends RefCounted
const Art=preload("res://scripts/poker_pack_art.gd")
const Fit=preload("res://scripts/pack_art.gd")
const Opening=preload("res://scripts/pack_opening_fx.gd")
const Sales=preload("res://scripts/poker_joker_sales.gd")
const U=preload("res://scripts/poker_upgrades.gd")
static func pack_name(kind: String) -> String:
    return {"joker":"JOKER PACK","level":"HAND UPGRADE PACK","boost":"UPGRADE PACK"}.get(kind,"UPGRADE PACK")

static func own_row(g,p) -> void:
    var v=p.View
    v.panel(g,Rect2(300,24,1110,220),v.CYAN)
    v.text(g,Vector2(320,56),"YOUR JOKERS / %d OF 5" % p.jokers[0].size(),20,v.CYAN)
    if Sales.allowed(p):v.text(g,Vector2(734,56),"CLICK A JOKER TO SELL",16,v.GOLD)
    for i in 5:
        var box=p.joker_display_rect(i) if i<p.jokers[0].size() else v.owned_joker_rect(p,0,i)
        if i<p.jokers[0].size():
            v.joker(g,p,p.jokers[0][i],box,0,i,p.editions[0].get(p.jokers[0][i],0))
            if p.sale_id==p.jokers[0][i]:v.card_cue(g,box,v.GOLD)
            if p.purchase_target>=0 or (not p.pack_state.is_empty() and p.pack_state.selected>=0):
                v.card_cue(g,box,v.GOLD)
                g.ui_help.offer(box,"REPLACE THIS JOKER","Complete your selected Joker purchase by replacing this slot. The old Joker's growth and edition are lost.",true)
        else:
            g.draw_rect(box,Color(0.1,0.2,0.17,0.3));g.draw_rect(box,Color(0.45,0.6,0.5,0.3),false,1)
            v.centered(g,box.get_center()+Vector2(0,5),"EMPTY",16,v.MUTED,box.size.x)
    if Sales.controls(g,p):return
    if p.solo_boss:
        preload("res://scripts/poker_solo_boss_view.gd").portrait(g,p,Rect2(1110,39,280,190),true)
    elif p.boss_id>=0:
        v.blurb(g,"NEXT BOSS / "+p.boss().name,Vector2(1080,86),290,21,v.GOLD,2)
        v.blurb(g,p.boss().rule,Vector2(1080,150),285,16,v.INK,4)
    else:
        v.text(g,Vector2(1080,84),"NEXT RIVAL / "+(p.Rivals.rank_name(p.stage) if p.rival_rules_version>=1 else "CHALLENGER"),17,v.GOLD)
        v.blurb(g,p.opponent,Vector2(1080,116),290,24,v.Opponents.color(p.opponent),2)
        v.blurb(g,p.Rivals.label(p),Vector2(1080,190),285,17,v.MUTED,1)

static func draw(g,p) -> void:
    var v=p.View
    if not p.voucher_state.is_empty() or not p.pack_state.is_empty() or U.busy(p):
        g.button(v.REROLL,"REROLL / $%d" % (2+p.rerolls[0]),false)
        g.button(v.CONTINUE,"START ROUND",false)
        return
    v.centered(g,Vector2(855,280),"THE TRADING TABLE",27,v.GOLD,1050)
    for slot in p.offers[0].size():
        var item=p.offers[0][slot];var box=v.offer_rect(slot)
        var sold=slot in p.bought[0]
        var owned=item.type=="joker" and item.id in p.jokers[0]
        v.panel(g,box,Color("567269") if sold else v.GOLD)
        if item.type=="pack":
            var texture=Art.texture(item.kind)
            var art=Art.shop_bounds(item.kind,box)
            g.draw_texture_rect(texture,art,false,Color(1,1,1,0.35 if sold else 1.0))
            v.blurb(g,pack_name(item.kind),box.position+Vector2(172,46),315,25,v.GOLD,2)
            var detail="Reveal two Jokers. Choose one for your row." if item.kind=="joker" else "Reveal two random upgrades for your cards or Jokers. Choose one to stamp with extra Mult." if item.kind=="boost" else "Reveal two poker hands. Choose one to gain a level for the whole run."
            v.blurb(g,detail,box.position+Vector2(172,101),315,18,v.INK,3)
            var usable=item.options.any(func(c):return p.Shop.usable(p,0,c))
            v.hand_button(g,Rect2(box.position+Vector2(172,178),Vector2(316,36)),"OPENED" if sold else "OPEN / $%d" % item.cost,Color("a5722b"),not sold and usable and p.money[0]>=item.cost and p.shop_counts[0]<2)
            g.ui_help.offer(box,pack_name(item.kind),detail+" Costs $%d and uses one purchase. Skipping gives no refund." % item.cost,true)
            continue
        if item.type=="joker":
            v.joker(g,p,item.id,Rect2(box.position+Vector2(14,10),Vector2(120,168)),-1,-1,item.edition)
            v.blurb(g,p.Jokers.title(item.id),box.position+Vector2(153,29),337,23,v.GOLD,2)
            v.blurb(g,p.Jokers.description(item.id,item.edition),box.position+Vector2(153,76),337,18,v.INK,3)
            g.ui_help.offer(box,p.Jokers.title(item.id)+" / POKER",p.Jokers.description(item.id,item.edition)+" "+p.purchase_issue(0,slot),true)
        elif item.type=="level":
            var level=p.levels[0][item.kind]
            var before=p.Rules.base_values(item.kind,level);var after=p.Rules.base_values(item.kind,level+1)
            v.text(g,box.position+Vector2(20,29),"HAND UPGRADE / WHOLE RUN",20,v.CYAN)
            v.centered(g,box.position+Vector2(255,67),p.Rules.NAMES[item.kind],27,v.GOLD,465)
            v.text(g,box.position+Vector2(20,105),"NOW LEVEL %d" % level if sold else "LEVEL %d → %d" % [level,level+1],22)
            v.text(g,box.position+Vector2(20,135),"%d × %d" % [before.x,before.y] if sold else "%d × %d  →  %d × %d" % [before.x,before.y,after.x,after.y],21,v.CYAN)
            g.ui_help.offer(box,p.Rules.NAMES[item.kind],"Permanently raise this hand's base Chips and Mult by one level for this run.",true)
        else:
            v.card(g,item.card,Rect2(box.position+Vector2(14,10),Vector2(120,168)),false,false,false,false)
            v.text(g,box.position+Vector2(153,29),"NEW CARD COPY",23,v.GOLD)
            v.text(g,box.position+Vector2(153,58),p.Rules.rank_name(item.card.rank)+" OF "+p.Rules.SUITS[item.card.suit],18,v.CYAN)
            v.blurb(g,p.Rules.enhancement_text(item.card.enhancement),box.position+Vector2(153,96),335,18,v.INK,2)
            g.ui_help.offer(box,"ADD TO YOUR DECK",p.Rules.enhancement_text(item.card.enhancement)+". One extra copy, shuffled in next round.",true)
        var button=Rect2(box.position+Vector2(280 if item.type=="level" else 153,143),Vector2(208 if item.type=="level" else 335,32))
        v.hand_button(g,button,"ADDED" if sold else "OWNED" if owned else "CHOOSE SLOT / $%d" % item.cost if p.purchase_target==slot else "BUY / $%d" % item.cost,Color("a5722b"),not sold and not owned and p.money[0]>=item.cost and p.shop_counts[0]<2)
    v.panel(g,Rect2(320,775,1060,70),v.CYAN)
    if p.purchase_target>=0:
        var item=p.offers[0][p.purchase_target]
        v.text(g,Vector2(338,800),"%s / $%d / NOT PAID YET" % [p.Jokers.title(item.id),item.cost],20,v.GOLD)
        v.blurb(g,"Choose a Joker above to replace. Gold is charged only when you confirm a slot.",Vector2(338,827),740,17,v.INK,1)
        g.button(p.Shop.CANCEL_REPLACEMENT,"CANCEL / ESC")
    elif not p.receipt.is_empty() and p.purchase_age<7:
        v.text(g,Vector2(338,800),p.receipt.title,22,v.GOLD)
        v.blurb(g,p.receipt.detail,Vector2(338,827),1015,17,v.INK,1)
    else:
        v.text(g,Vector2(338,800),"PURCHASES %d / 2" % p.shop_counts[0],22,v.CYAN)
        v.blurb(g,p.message,Vector2(338,827),1015,17,v.INK,1)
    g.button(v.REROLL,"REROLL / $%d" % (2+p.rerolls[0]),p.money[0]>=2+p.rerolls[0] and p.shop_counts[0]<2 and p.pack_state.is_empty())
    g.button(v.CONTINUE,"FACE THE KING" if p.solo_boss else "START ROUND",p.pack_state.is_empty())
    g.ui_help.offer(v.REROLL,"REROLL DIRECT OFFERS","Refresh the two direct-buy offers. Packs and purchases already used stay as they are.",true)
    v.purchase_effect(g,p)
    Sales.draw_fx(g,p)

static func pack(g,p) -> void:
    var v=p.View;var state=p.pack_state
    if state.is_empty():return
    g.ui_help.reset()
    g.draw_rect(Rect2(0,0,1440,940),Color(0,0,0,0.78))
    v.panel(g,Rect2(300,238,1110,630),v.GOLD)
    own_row(g,p)
    v.centered(g,Vector2(855,270),pack_name(state.kind),31,v.GOLD,1000)
    for i in state.options.size():
        var t=smoothstep(1.15+i*0.16,1.65+i*0.16,state.age)
        if t<=0:continue
        var target=v.pack_choice_rect(i)
        var box=Rect2(Rect2(815,365,80,120).position.lerp(target.position,t)+Vector2(0,-sin(t*PI)*40),Vector2(80,120).lerp(target.size,t))
        var item=state.options[i]
        v.panel(g,box,v.GOLD if state.selected==i else v.CYAN)
        if t<0.99:
            if item.type=="joker":v.joker(g,p,item.id,box,-1,-1,item.edition)
            elif item.type=="level":v.centered(g,box.get_center(),p.Rules.NAMES[item.kind],20,v.GOLD,box.size.x-12)
            else:v.centered(g,box.get_center(),"STAMP UPGRADE",20,v.GOLD,box.size.x-12)
            continue
        if item.type in ["joker_upgrade","card_upgrade"]:
            U.draw_choice(g,p,item,box)
        elif item.type=="joker":
            v.joker(g,p,item.id,Rect2(box.position+Vector2(70,12),Vector2(160,230)),-1,-1,item.edition)
            v.centered(g,box.position+Vector2(150,269),p.Jokers.title(item.id),24,v.GOLD,280)
            v.blurb(g,p.Jokers.description(item.id,item.edition),box.position+Vector2(18,294),264,17,v.INK,3)
        else:
            var level=p.levels[0][item.kind]
            var before=p.Rules.base_values(item.kind,level);var after=p.Rules.base_values(item.kind,level+1)
            v.centered(g,box.position+Vector2(150,43),"HAND UPGRADE",21,v.CYAN,270)
            v.centered(g,box.position+Vector2(150,87),p.Rules.NAMES[item.kind],27,v.GOLD,270)
            v.hand_example_row(g,item.kind,box.position+Vector2(71,112))
            v.centered(g,box.position+Vector2(150,200),"LEVEL %d → %d" % [level,level+1],28,v.GOLD,270)
            v.centered(g,box.position+Vector2(150,246),"%d CHIPS × %d MULT" % [before.x,before.y],20,v.MUTED,270)
            v.centered(g,box.position+Vector2(150,278),"%d CHIPS × %d MULT" % [after.x,after.y],23,v.CYAN,270)
            v.blurb(g,"Every future "+p.Rules.NAMES[item.kind]+" starts stronger for the rest of this run.",box.position+Vector2(18,314),264,17,v.INK,2)
        var usable=p.Shop.usable(p,0,item)
        v.hand_button(g,Rect2(box.position+Vector2(18,358),Vector2(264,32)),"CHOOSE" if usable else "MAX STAMPS" if item.type in ["joker_upgrade","card_upgrade"] else "ALREADY OWNED",Color("397e75"),usable and state.age>=p.Shop.READY)
    Opening.draw(g,Art.texture(state.kind),0,state.age,v.GOLD,Vector2(855,430),Art.DISPLAY_SCALE if state.kind in ["joker","level"] else 0.0)
    v.centered(g,Vector2(855,772),"Choose a Joker in your row to replace." if state.selected>=0 else "Choose ONE reward. The other stays behind.",23,v.INK,1000)
    g.button(v.PACK_SKIP,"SKIP PACK",state.age>=p.Shop.READY)
    g.ui_help.offer(v.PACK_SKIP,"SKIP / NO REFUND","Skip both rewards. The gold and purchase spent opening this pack are not refunded.",true)
