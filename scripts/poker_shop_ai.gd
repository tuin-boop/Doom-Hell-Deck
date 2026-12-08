extends RefCounted
## Shop planning uses only this owner's deck/build and the public boss.
## No player purchases, other hand, or draw-pile order are inspected.
const J=preload("res://scripts/poker_jokers.gd")
const R=preload("res://scripts/poker_rules.gd")
const U=preload("res://scripts/poker_upgrades.gd")
const Forecast=preload("res://scripts/poker_build_projection.gd")
const EDITION_VALUE=[0.0,1.5,2.0,2.2,1.5]
static func profile(p,owner: int) -> Dictionary:
    var suits=[0.0,0.0,0.0,0.0];var low=0.0;var faces=0.0
    for card in p.decks[owner]:
        suits[card.suit]+=1
        if card.rank<=5:low+=1
        if card.rank in [11,12,13]:faces+=1
    var count=maxf(1,p.decks[owner].size())
    for i in 4:suits[i]/=count
    var hands=[0.3,1.25,1.15,1.0,0.85,0.9,0.85,0.3,0.08]
    # A stable soft preference breaks ties; purchases can change the build's focus.
    var style=posmod(hash(str(p.shop_seed)+":"+str(owner)),4)
    if style==0:
        hands[1]*=1.2;hands[2]*=1.2;hands[6]*=1.2
    elif style==1:hands[5]*=1.35
    elif style==2:hands[4]*=1.35
    for i in 9:hands[i]*=pow(float(p.levels[owner][i]),0.65)
    var suit_focus=suits.duplicate()
    for id in p.jokers[owner]:
        if id==2:suit_focus[0]+=0.22
        if id in [4,335]:suit_focus[2]+=0.22
        if id==295:suit_focus[3]+=0.22
        if id==5:hands[4]*=1.7;hands[8]*=1.4
        if id==290:hands[3]*=1.3;hands[6]*=1.5;hands[7]*=1.4
        if id==330:hands[1]*=1.25
        if id==56:
            for kind in [4,5,6,7,8]:hands[kind]*=1.15
    if suit_focus.max()>0.4:hands[5]*=1.35
    if owner==1 and p.rival_rules_version>=1 and p.Rivals.THEMES.has(p.rival_style):
        var theme=p.Rivals.THEMES[p.rival_style]
        for kind in theme.hands:hands[kind]*=1.3
        if theme.has("suit"):suit_focus[theme.suit]+=0.12
    var boss=p.boss()
    if boss.get("kind","")=="suit":suit_focus[boss.suit]*=0.35
    return {"suits":suits,"focus":suit_focus,"low":low/count,"faces":faces/count,"hands":hands,"style":style}

static func joker_value(p,owner: int,id: int,edition: int=0,build: Dictionary={}) -> float:
    var b=profile(p,owner) if build.is_empty() else build
    var h=b.hands;var value=4.0
    match id:
        0:value=5.0
        1:value=3.0+b.faces*10+maxf(0,p.progress[owner].get(id,1.0)-1)*4
        2:value=2.0+b.focus[0]*9
        3:value=4.2
        4:value=3.5+b.focus[2]*7
        5:
            var chance=(h[4]+h[8])/maxf(0.01,h.reduce(func(a,b):return a+b,0.0))
            var stored=minf(40,p.progress[owner].get(id,0)*4)
            value=1.0+stored*chance*0.8+(2.0 if p.solo_boss else 5.0)*chance
        7:value=1.0+maxi(0,p.jokers[owner].size()-(1 if id in p.jokers[owner] else 0))*1.6
        19:value=4.5 if maxf(h[4],h[5])<2 else 3.2
        20:value=4.5+(1.5 if 320 in p.jokers[owner] else 0)
        21:value=6.0 if b.focus.max()<0.45 else 3.7
        25:value=5.8
        28:value=3.5 if b.focus.max()<0.45 else 2.2
        40:value=5.0
        56:value=5.0+(h[4]+h[5]+h[6])*0.6
        57:value=4.0
        290:value=2.0+h[3]+h[6]*1.8+h[7]*2
        295:value=2.0+b.focus[3]*10
        300:value=2.0+b.low*9+(1.5 if 305 in p.jokers[owner] else 0)
        305:value=2.5+b.low*10+(1.5 if 300 in p.jokers[owner] else 0)
        310:value=7.0
        315:value=3.5
        320:value=3.5+(1.5 if 20 in p.jokers[owner] else 0)
        325:value=3.8+h[1]*0.5
        330:value=1.0+h[1]*1.1
        335:value=2.0+b.focus[2]*9
        340:value=5.8
        345:value=3.0
        346:value=4.5
        347:value=3.0
        348:value=2.0+b.faces*7
        349:value=3.0
        350:value=2.0+h[6]*2.0+h[7]
        351:value=4.5
        352:value=2.0+minf(8,p.money[owner]/3.0)*0.7
        353:value=3.5
        354:value=2.0+b.faces*8
        355:value=3.0+minf(12,p.progress[owner].get(id,0))*0.5
        356:value=2.0+h[1]*1.3
    if id==1 and p.boss().get("kind","")=="faces":value*=0.5
    return value+EDITION_VALUE[clampi(edition,0,4)]+p.joker_boosts[owner].get(id,0)*0.8

static func item_plan(p,owner: int,item: Dictionary,build: Dictionary={},project: bool=true) -> Dictionary:
    var b=profile(p,owner) if build.is_empty() else build
    var value=-999.0;var replace=-1;var choice=-1
    if item.type=="pack":
        # A sealed pack is valued by its pool, never by its hidden contents.
        var possibilities=[]
        if item.kind=="joker":
            for id in J.IDS:
                if id==57:continue
                possibilities.append(item_plan(p,owner,{"type":"joker","id":id,"edition":0},b,false).value)
        elif item.kind=="boost":
            for target in U.candidates(p,owner):possibilities.append(item_plan(p,owner,target,b).value)
        else:
            for kind in 9:possibilities.append(item_plan(p,owner,{"type":"level","kind":kind},b).value)
        possibilities.sort()
        var total=0.0
        for i in possibilities.size():total+=maxf(0,possibilities[i])*i
        value=total/maxf(1,possibilities.size()*(possibilities.size()-1)/2.0)
    elif item.type=="joker_upgrade":
        if U.usable(p,owner,item):value=2.4+joker_value(p,owner,item.id,p.editions[owner].get(item.id,0),b)*0.15
    elif item.type=="card_upgrade":
        if U.usable(p,owner,item):value=1.7+b.focus[item.card.suit]*1.8+(0.5 if item.card.rank<=5 and (300 in p.jokers[owner] or 305 in p.jokers[owner]) else 0)
    elif item.type=="joker":
        if item.id in p.jokers[owner]:return {"value":value,"replace":replace,"choice":choice}
        value=joker_value(p,owner,item.id,item.get("edition",0),b)
        if p.jokers[owner].size()>=5:
            if project:
                var before=Forecast.value(p,owner,ordered(p.jokers[owner],p.editions[owner]),p.editions[owner],p.progress[owner],p.joker_boosts[owner],p.money[owner],b)
                value=-999.0
                for i in p.jokers[owner].size():
                    var row=p.jokers[owner].duplicate();var retired=row[i];row[i]=item.id
                    var editions=p.editions[owner].duplicate();editions.erase(retired);editions[item.id]=item.get("edition",0)
                    var growth=p.progress[owner].duplicate();growth.erase(retired);growth.erase(item.id)
                    var stamps=p.joker_boosts[owner].duplicate();stamps.erase(retired);stamps.erase(item.id)
                    var after=Forecast.value(p,owner,ordered(row,editions),editions,growth,stamps,maxi(0,p.money[owner]-int(item.get("cost",0))),b)
                    var gain=(after-before)/maxf(1,before)
                    var estimate=(gain-(0.03 if p.solo_boss else 0.02))*20
                    if estimate>value:value=estimate;replace=i
            else:
                var weakest=INF
                for i in p.jokers[owner].size():
                    var id=p.jokers[owner][i]
                    var current=joker_value(p,owner,id,p.editions[owner].get(id,0),b)
                    if current<weakest:weakest=current;replace=i
                value-=weakest
    elif item.type=="level":
        if owner==1 and p.levels[owner][item.kind]>=p.Rivals.level_cap(p):return {"value":value,"replace":replace,"choice":choice}
        var level=p.levels[owner][item.kind]
        var before=R.base_values(item.kind,level);var after=R.base_values(item.kind,level+1)
        var gain=(float((after.x+30)*after.y)/maxf(1,(before.x+30)*before.y))-1
        value=4.5*b.hands[item.kind]*gain if item.kind<9 else 0.1
    elif item.type=="card":
        var card=item.card
        var suited=b.focus[card.suit]
        value=1.0+suited*2.5+(0.6 if card.rank<=5 and (300 in p.jokers[owner] or 305 in p.jokers[owner]) else 0)
        if card.enhancement in ["mult","echo","glass"]:value+=0.7
        if card.enhancement=="steel" and b.hands[1]>1.5:value+=0.7
        if p.boss().get("kind","")=="suit" and card.suit==p.boss().suit:value*=0.4
    return {"value":value,"replace":replace,"choice":choice}

static func next_purchase(p,owner: int,build: Dictionary={}) -> Dictionary:
    var best={"slot":-1,"replace":-1,"value":0.18}
    if build.is_empty():build=profile(p,owner)
    for slot in p.offers[owner].size():
        if slot in p.bought[owner] or p.shop_counts[owner]>=2:continue
        var item=p.offers[owner][slot]
        if item.cost>p.money[owner]:continue
        var plan=item_plan(p,owner,item,build)
        var efficiency=plan.value/maxf(1,item.cost)
        if efficiency>best.value:best={"slot":slot,"replace":plan.replace,"value":efficiency}
    return best

static func ordered(row: Array,editions: Dictionary) -> Array:
    # Additive effects before multiplicative effects, retaining a stable order.
    var additive=[];var mixed=[];var multiplying=[]
    for id in row:
        if editions.get(id,0)==3 and id not in [1,21,57,290,310,340,345,354,356]:mixed.append(id)
        elif id in [1,21,57,290,310,340,345,354,356]:multiplying.append(id)
        else:additive.append(id)
    return additive+mixed+multiplying

static func arrange(p,owner: int) -> void:
    p.jokers[owner]=ordered(p.jokers[owner],p.editions[owner])
