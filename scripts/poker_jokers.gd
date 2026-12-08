extends RefCounted
const Support=preload("res://scripts/support_jokers.gd")
const IDS=[0,1,2,3,4,5,7,19,20,21,25,28,40,56,57,290,295,300,305,310,315,320,325,330,335,340,345,346,347,348,349,350,351,352,353,354,355,356,357,358,359,360,361,362,363,364,365,366,367,368,369,370,371,372,373]
const ABILITIES={
    0:"Wild Grin: +4 Mult on every scoring hand.",
    1:"Blood Pact: gain ×0.04 Mult for each scoring face card. Starts at ×1, grows for this run, capped at ×3.",
    2:"Deadeye: +3 Mult for every scoring Spade.",
    3:"Lucky Break: a 1-in-4 chance of +20 Mult on each hand.",
    4:"Greedy Grin: +15 Chips per scoring Diamond. Earn $1 if at least two Diamonds score.",
    5:"Research: each Straight or Straight Flush grows this Joker by +4 Mult, up to +40. Applies to those hands.",
    7:"Loot: +2 Mult for each other Joker in your row.",
    19:"Encore: +6 Mult when your hand type changes from your previous play. No bonus on your first play.",
    20:"Another Round: +1 discard each round. Discarding readies +4 Mult for your next play; does not stack.",
    21:"Key Turn: ×1.75 Mult when both a red suit and a black suit score.",
    25:"Open Chest: +40 Chips on every hand. Every fourth scoring play also earns $3.",
    28:"Odd Company: +6 Mult when at least three scoring cards have three different suits. Non-scoring cards do not count.",
    40:"Signal Swap: add +2 to +6 Mult at random.",
    56:"Rally: retrigger every scoring card once, including its enhancement. Larger hands get more retriggers.",
    57:"Hold Your Ground: ×1.5 Mult while behind in round points.",
    290:"Target Acquired: ×2 Mult on Four of a Kind, a Straight Flush or rarer hands; +8 Mult on Three of a Kind or a Full House.",
    295:"Wild Pack: +8 Mult when at least two Clubs score.",
    300:"Small Fortune: +6 Mult when at least two scoring cards have ranks 2 through 5.",
    305:"Feast: +30 Chips for each scoring card with rank 2 through 5.",
    310:"Three Wishes: ×1.75 Mult on your first three plays each round.",
    315:"Seeing Red: +6 Mult while behind in round points.",
    320:"Keep It Lit: each discard action banks +4 Mult for your next play, capped at +12.",
    325:"Stocking Filler: +1 Mult per card kept in hand, capped at +6.",
    330:"Quick Strike: +4 Mult when you play only one or two cards. A cheap boost for small hands.",
    335:"Grave Charm: +3 Mult for each scoring Diamond.",
    340:"Birthday Treat: ×3 Mult on your third play each round.",
    345:"Knockout: ×1.5 Mult on your final play each round.",
    346:"Fresh Start: +2 Mult for each discard remaining, capped at +8. Spending a discard reduces this bonus; it resets each round.",
    347:"Time Well Spent: gain +2 Mult after each scoring play this round, up to +6. Starts at +0 and resets each round. Blocked plays do not charge it.",
    348:"Haunted Reflection: +4 Mult for each scoring Queen. Non-scoring and debuffed Queens do not count.",
    349:"Golden Egg: earn $1 on your first scoring play each round. Blocked plays do not use the egg.",
    350:"Hungry Chest: +8 Mult on a Full House or Four of a Kind.",
    351:"High Roller: roll +2, +4 or +6 Mult on each scoring play. Each result is equally likely.",
    352:"Balanced Books: +1 Mult per $3 held at the start of your play, capped at +8.",
    353:"Lucky Seven: +3 Mult per scoring 7. Non-scoring and debuffed 7s do not count.",
    354:"Sovereign: ×1.5 Mult if both a King and Queen score. Non-scoring and debuffed cards do not count.",
    355:"Incubation: gains +1 Mult after each scoring play, up to +12 for this run. Starts at +0. Growth applies from your next play; blocked plays do not grow it.",
    356:"Torn Luck: ×1.5 Mult when exactly two cards score. Filler and debuffed cards do not count.",
    357:"Nine Lives: +9 Mult on your first play each round.",
    358:"Foresight: +3 Mult per scoring Ace.",
    359:"Rekindle: ×1.5 Mult when no discards remain.",
    360:"Study: +1 Mult per level above 1 of the hand played, capped at +12.",
    361:"Poisoned Gift: +30 Chips when a 2 or 3 scores. Once per hand.",
    362:"Last Light: +4 Mult per play already used this round, capped at +12.",
    363:"Finder’s Fee: earn $1 when a King scores. Once per hand.",
    364:"Perfect Chime: +6 Mult when exactly five cards score.",
    365:"Lucky Escape: +20 Chips per discard remaining, capped at +80.",
    366:"Hold Fast: +30 Chips if at least three cards remain in your hand after playing.",
    367:"X Marks the Spot: earn $2 on a Straight or Straight Flush.",
    368:"Royal Grasp: +15 Chips per scoring face card.",
    369:"Thunderclap: +8 Mult on a Flush or Straight Flush.",
    370:"Cold Precision: +6 Mult on Three of a Kind or Four of a Kind.",
    371:"Break Free: ×1.5 Mult on a Straight or Straight Flush.",
    372:"Impact: +60 Chips on a Full House or Four of a Kind.",
    373:"Lucky Four: +4 Mult per scoring 4."
}
const EDITIONS=["STANDARD","FOIL","HOLOGRAPHIC","PRISMATIC","GOLDEN"]
const EDITION_HELP=["","When this Joker triggers: +50 Chips.","When this Joker triggers: +10 Mult.","When this Joker triggers: ×1.5 Mult.","When this Joker triggers: earn $2."]

static func title(id: int) -> String: return Support.DATA[id][1]
static func description(id: int, edition: int=0) -> String:
    return ABILITIES.get(id,"")+(" "+EDITIONS[edition]+": "+EDITION_HELP[edition] if edition>0 else "")
static func price(id: int) -> int:
    return {366:4,367:6,368:5,369:6,370:5,371:7,372:6,373:5,357:5,358:5,359:7,360:6,361:4,362:6,363:5,364:5,365:5,1:8,5:6,21:8,57:7,290:10,310:8,325:6,330:3,340:8,347:4,349:4,352:6,353:4,354:7,355:6,356:8}.get(id,5)

static func trigger(id: int, context: Dictionary, previous: float, rng: RandomNumberGenerator=null) -> Dictionary:
    var e={"chips":0.0,"mult":0.0,"x":1.0,"cash":0,"progress":previous,"retrigger":[],"active":false,"probability":1.0}
    var suits=[0,0,0,0]
    var low=0
    var faces=0
    var queens=0
    var kings=0
    var sevens=0
    var aces=0
    var tiny=0
    var fours=0
    for c in context.scored:
        suits[c.suit]+=1
        if c.rank in [11,12,13]: faces+=1
        if c.rank==12:queens+=1
        if c.rank==13:kings+=1
        if c.rank==7:sevens+=1
        if c.rank==14:aces+=1
        if c.rank==4:fours+=1
        if c.rank in [2,3]:tiny+=1
        if c.rank<=5: low+=1
    match id:
        0:e.mult=4
        1:
            e.progress=minf(3.0,maxf(1.0,previous)+faces*0.04)
            e.x=e.progress
        2:e.mult=suits[0]*3
        3:
            e.mult=(20 if rng.randf()<0.25 else 0) if rng!=null else 20
            if rng==null:e.probability=0.25
        4:e.chips=suits[2]*15; e.cash=1 if suits[2]>=2 else 0
        5:
            if context.kind in [4,8]:
                e.progress=minf(10,previous+1)
                e.mult=e.progress*4
        7:e.mult=maxi(0,context.joker_count-1)*2
        19:e.mult=6 if context.last_kind>=0 and context.last_kind!=context.kind else 0
        20:e.mult=4 if context.discarded>0 else 0
        21:e.x=1.75 if suits[0]+suits[3]>0 and suits[1]+suits[2]>0 else 1
        25:e.chips=40; e.cash=3 if context.total_play%4==0 else 0
        28:
            var different={}
            for c in context.scored: different[c.suit]=true
            e.mult=6 if context.scored.size()>=3 and different.size()>=3 else 0
        40:e.mult=rng.randi_range(2,6) if rng!=null else 4
        56:
            e.retrigger=context.scored.duplicate()
        57:e.x=1.5 if context.behind else 1
        290:
            if context.kind in [7,8,9,10,11]: e.x=2
            elif context.kind in [3,6]:e.mult=8
        295:e.mult=8 if suits[3]>=2 else 0
        300:e.mult=6 if low>=2 else 0
        305:e.chips=low*30
        310:e.x=1.75 if context.round_play<=3 else 1
        315:e.mult=6 if context.behind else 0
        320:e.mult=mini(12,context.discarded*4)
        325:e.mult=mini(6,context.kept.size())
        330:e.mult=4 if context.played.size()<=2 else 0
        335:e.mult=suits[2]*3
        340:e.x=3 if context.round_play==3 else 1
        345:e.x=1.5 if context.round_play==context.get("play_limit",4) else 1
        346:e.mult=clampi(int(context.get("discards_left",4))*2,0,8)
        347:
            e.mult=clampf(previous,0,6)
            e.progress=minf(6,e.mult+2)
        348:e.mult=queens*4
        349:
            if previous<1:e.cash=1;e.progress=1
        350:e.mult=8 if context.kind in [6,7] else 0
        351:e.mult=(rng.randi_range(1,3)*2) if rng!=null else 4
        352:e.mult=clampi(int(context.get("money",0))/3,0,8)
        353:e.mult=sevens*3
        357:e.mult=9 if context.round_play==1 else 0
        358:e.mult=aces*3
        359:e.x=1.5 if int(context.get("discards_left",4))==0 else 1
        360:e.mult=clampi(int(context.get("hand_level",1))-1,0,12)
        361:e.chips=30 if tiny>0 else 0
        362:e.mult=clampi((int(context.round_play)-1)*4,0,12)
        363:e.cash=1 if kings>0 else 0
        364:e.mult=6 if context.scored.size()==5 else 0
        365:e.chips=clampi(int(context.get("discards_left",4))*20,0,80)
        366:e.chips=30 if context.kept.size()>=3 else 0
        367:e.cash=2 if context.kind in [4,8] else 0
        368:e.chips=faces*15
        369:e.mult=8 if context.kind in [5,8] else 0
        370:e.mult=6 if context.kind in [3,7] else 0
        371:e.x=1.5 if context.kind in [4,8] else 1
        372:e.chips=60 if context.kind in [6,7] else 0
        373:e.mult=fours*4
        356:e.x=1.5 if context.scored.size()==2 else 1
        354:e.x=1.5 if kings>0 and queens>0 else 1
        355:
            e.mult=clampf(previous,0,12)
            e.progress=minf(12,e.mult+1)
    e.active=e.chips>0 or e.mult>0 or e.x>1 or e.cash>0 or not e.retrigger.is_empty()
    return e

static func targets(id: int, context: Dictionary) -> Dictionary:
    var result=[]
    var individual=id in [1,2,4,56,295,300,305,335,348,353,358,363,368,373]
    for c in context.scored:
        var matches=true
        match id:
            1:matches=c.rank in [11,12,13]
            2:matches=c.suit==0
            4,335:matches=c.suit==2
            295:matches=c.suit==3
            300,305:matches=c.rank<=5
            348:matches=c.rank==12
            353:matches=c.rank==7
            358:matches=c.rank==14
            363:matches=c.rank==13
            368:matches=c.rank in [11,12,13]
            373:matches=c.rank==4
        if matches:result.append(context.played.find(c))
    if id==1 and result.is_empty():
        individual=false
        for c in context.scored:result.append(context.played.find(c))
    return {"targets":result,"scope":"cards" if individual else "hand","all_cards":not result.is_empty() and result.size()==context.scored.size()}
