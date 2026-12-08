extends RefCounted
## Only the acting player's hand and public scoring context are accepted here.
## The planner never receives the opponent's hand or either draw-pile order.
const Scoring=preload("res://scripts/poker_scoring.gd")
const Rules=preload("res://scripts/poker_rules.gd")
static var choices={}

static func subsets(count: int) -> Array:
    if not choices.has(count):
        var result=[]
        for mask in range(1,1<<count):
            var pick=[]
            for i in count:
                if mask&(1<<i):pick.append(i)
            if pick.size()<=5:result.append(pick)
        choices[count]=result
    return choices[count]

static func best(hand: Array, context: Dictionary) -> Dictionary:
    var result={"indices":[],"value":-1,"result":{}}
    for indices in subsets(hand.size()):
        var played=[]
        var kept=[]
        for i in hand.size():
            if i in indices:played.append(hand[i])
            else:kept.append(hand[i])
        var scored=Scoring.score(played,kept,context,null,false)
        var value=scored.score
        if value>result.value or (value==result.value and indices.size()<result.indices.size()):
            result={"indices":indices.duplicate(),"value":value,"result":scored}
    return result

static func discard(hand: Array, context: Dictionary, remaining: int, plan: Dictionary) -> Array:
    if remaining<=0 or hand.size()<3 or plan.indices.is_empty():return []
    # Upgraded small hands must not make a fixed early-game threshold stop
    # the rival from using its remaining discards to look for stronger hands.
    var levels=context.get("levels",[])
    var level=int(levels[1]) if levels.size()>1 else 1
    var base=Rules.base_values(1,level)
    var stop_score=350.0*(base.x*base.y)/(Rules.BASE_CHIPS[1]*Rules.BASE_MULT[1])
    if plan.value>=stop_score or plan.result.kind>=4:return []
    var suits=[[],[],[],[]]
    var ranks={}
    for i in hand.size():
        suits[hand[i].suit].append(i)
        if not ranks.has(hand[i].rank):ranks[hand[i].rank]=[]
        ranks[hand[i].rank].append(i)
    var keep=[]
    for group in suits:
        if group.size()>=4 and group.size()>keep.size():keep=group.duplicate()
    if keep.is_empty():
        for rank in ranks:
            if ranks[rank].size()>=2 and ranks[rank].size()>keep.size():keep=ranks[rank].duplicate()
    if keep.is_empty():
        for start in range(1,11):
            var window=[]
            var seen={}
            for i in hand.size():
                var rank=1 if start==1 and hand[i].rank==14 else hand[i].rank
                if rank>=start and rank<start+5 and not seen.has(rank):
                    window.append(i)
                    seen[rank]=true
            if window.size()>=4:keep=window;break
    if keep.is_empty() and remaining>=2:
        for group in suits:
            if group.size()>=3:keep=group.duplicate();break
    if keep.is_empty():
        for i in plan.result.scoring:keep.append(plan.indices[i])
    var discard_indices=[]
    for i in hand.size():
        if i not in keep and discard_indices.size()<5:discard_indices.append(i)
    return discard_indices
