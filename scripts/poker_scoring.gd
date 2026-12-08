extends RefCounted
const Rules=preload("res://scripts/poker_rules.gd")
const Jokers=preload("res://scripts/poker_jokers.gd")

## First moments and their product keep chance previews exact even when a
## successful Lucky Ogre also activates a Foil/Holographic/Prismatic edition.
static func apply(state: Dictionary, chips: float, mult: float, factor: float=1.0, probability: float=1.0) -> void:
    var c: float=state.chips
    var m: float=state.mult
    state.product+=probability*((factor-1)*state.product+factor*(chips*m+mult*c+chips*mult))
    state.chips=c+probability*chips
    state.mult=m+probability*((factor-1)*m+factor*mult)

static func event(events: Array, state: Dictionary, kind: String, label: String, index: int=-1, id: int=-1, active: bool=true) -> void:
    events.append({"kind":kind,"label":label,"index":index,"id":id,"active":active,"targets":[],"scope":"none","all_cards":false,"chips":state.chips,"mult":state.mult,"score":roundi(state.product)})

static func card_effect(state: Dictionary, card: Dictionary) -> Dictionary:
    var chips=Rules.card_chips(card)
    var mult=0
    var factor=1.0
    var cash=0
    match card.get("enhancement",""):
        "chips":chips+=30
        "mult":mult=4
        "glass":factor=1.5
        "gold":cash=1
    mult+=card.get("stamp_level",0)*4
    apply(state,chips,mult,factor)
    var label="+%d CHIPS" % chips
    if mult>0:label+=" / +%d MULT" % mult
    if factor>1:label+=" / ×1.5 MULT"
    if cash>0:label+=" / +$1"
    return {"label":label,"cash":cash}

static func score(played: Array, kept: Array, input: Dictionary, rng: RandomNumberGenerator=null, trace: bool=true) -> Dictionary:
    var hand=Rules.evaluate(played)
    if hand.is_empty():return {}
    var levels: Array=input.get("levels",[])
    var level=int(levels[hand.kind]) if levels.size()>hand.kind else 1
    var base=Rules.base_values(hand.kind,level)
    var state={"chips":base.x,"mult":base.y,"product":base.x*base.y}
    var events=[]
    var boss: Dictionary=input.get("boss",{})
    var blocked=Rules.blocked(hand,played.size(),boss,input.get("used",[]))
    if trace:event(events,state,"base",hand.name+" / LV "+str(level))
    if blocked!="":
        state={"chips":0.0,"mult":0.0,"product":0.0}
        if trace:
            event(events,state,"boss","BLOCKED / 0 POINTS")
            event(events,state,"final","0 POINTS")
        return {"name":hand.name,"kind":hand.kind,"scoring":hand.scoring,"score":0,"chips":0.0,"mult":0.0,"cash":0,"updates":{},"events":events,"warning":blocked}
    if boss.get("kind","")=="half":
        state.chips=base.x/2.0
        state.mult=base.y/2.0
        state.product=state.chips*state.mult
        if trace:event(events,state,"boss","BASE CHIPS & MULT HALVED")
    var active_cards=[]
    var cash=0.0
    for index in hand.scoring:
        var c=played[index]
        if Rules.debuffed(c,boss):
            if trace:event(events,state,"card","DEBUFFED / NO CARD BONUS",index,-1,false)
            continue
        active_cards.append(c)
        for repeat in (2 if c.get("enhancement","")=="echo" else 1):
            var value=card_effect(state,c)
            cash+=value.cash
            if trace:
                event(events,state,"card",("ECHO / " if repeat>0 else "")+value.label,index)
                events[-1].targets=[index]
                events[-1].scope="cards"
    for c in kept:
        if c.get("enhancement","")=="steel" and not Rules.debuffed(c,boss):
            apply(state,0,0,1.25)
            if trace:event(events,state,"held","HELD STEEL / ×1.25 MULT",-1,c.uid)
    var context=input.duplicate()
    context.kind=hand.kind
    context.hand_level=level
    context.played=played
    context.scored=active_cards
    context.kept=kept
    context.joker_count=input.get("jokers",[]).size()
    context.last_kind=input.get("last_kind",-1)
    context.round_play=input.get("round_play",1)
    context.total_play=input.get("total_play",1)
    context.discarded=input.get("discarded",0)
    context.behind=input.get("behind",false)
    var updates={}
    var progress: Dictionary=input.get("progress",{})
    var editions: Dictionary=input.get("editions",{})
    for slot in context.joker_count:
        var id=int(input.jokers[slot])
        var bonus=Jokers.trigger(id,context,float(progress.get(id,0)),rng)
        updates[id]=bonus.progress
        var labels=[]
        var target_info=Jokers.targets(id,context)
        var split=trace and bonus.active and id in [2,4,305,335,348,353,358,368,373] and not target_info.targets.is_empty()
        var base_chips=bonus.chips
        var base_mult=bonus.mult
        if bonus.active:
            bonus.mult+=input.get("joker_boosts",{}).get(id,0)*2
            var edition=int(editions.get(id,0))
            if edition==1:bonus.chips+=50
            elif edition==2:bonus.mult+=10
            elif edition==3:bonus.x*=1.5
            elif edition==4:bonus.cash+=2
            if split:
                var count=target_info.targets.size()
                for target in target_info.targets:
                    apply(state,base_chips/count,base_mult/count)
                    var label="+%s CHIPS" % number(base_chips/count) if base_chips>0 else "+%s MULT" % number(base_mult/count)
                    event(events,state,"joker",label,slot,id)
                    events[-1].merge(target_info,true)
                    events[-1].targets=[target]
                apply(state,bonus.chips-base_chips,bonus.mult-base_mult,bonus.x,bonus.probability)
            else:apply(state,bonus.chips,bonus.mult,bonus.x,bonus.probability)
            cash+=bonus.cash*bonus.probability
            if bonus.chips>0:labels.append("+%s CHIPS" % number(bonus.chips))
            if bonus.mult>0:labels.append("+%s MULT" % number(bonus.mult))
            if bonus.x>1:labels.append("×%s MULT" % number(bonus.x))
            if bonus.cash>0:labels.append("+$%d" % bonus.cash)
            if not bonus.retrigger.is_empty():labels.append("RETRIGGER")
        if id in [347,355] and bonus.progress>float(progress.get(id,0)):labels.append("NEXT PLAY +%s MULT" % number(bonus.progress))
        if trace and (not split or bonus.chips!=base_chips or bonus.mult!=base_mult or bonus.x!=1 or bonus.cash>0):
            if split:
                labels=[]
                if bonus.chips>base_chips:labels.append("+%s CHIPS" % number(bonus.chips-base_chips))
                if bonus.mult>base_mult:labels.append("+%s MULT" % number(bonus.mult-base_mult))
                if bonus.x>1:labels.append("×%s MULT" % number(bonus.x))
                if bonus.cash>0:labels.append("+$%d" % bonus.cash)
            event(events,state,"joker"," / ".join(labels) if not labels.is_empty() else "NOT TRIGGERED",slot,id,bonus.active)
            if bonus.active:
                events[-1].merge(target_info,true)
                if split:events[-1].scope="hand"
        for c in bonus.retrigger:
            for repeat in (2 if c.get("enhancement","")=="echo" else 1):
                var value=card_effect(state,c)
                cash+=value.cash
                if trace:
                    event(events,state,"retrigger","RALLY / "+value.label,played.find(c),id)
                    events[-1].targets=[played.find(c)]
                    events[-1].scope="cards"
    var total=mini(9000000000000000,maxi(0,roundi(state.product)))
    if trace:event(events,state,"final","+%s POINTS" % number(total))
    return {"name":hand.name,"kind":hand.kind,"scoring":hand.scoring,"score":total,"chips":state.chips,"mult":state.mult,"cash":roundi(cash),"updates":updates,"events":events,"warning":""}

static func number(value: float) -> String:
    if is_equal_approx(value,roundf(value)):return str(roundi(value))
    return ("%.2f" % value).trim_suffix("0").trim_suffix(".")
