extends SceneTree
## Independent frequency-count oracle. The shipped evaluator uses grouped
## card arrays and sorting; this oracle uses a fixed rank histogram instead.
const R=preload("res://scripts/poker_rules.gd")
var checked=0
var categories=[0,0,0,0,0,0,0,0,0,0,0,0]
var by_size=[0,0,0,0,0]
var start=0
func _initialize():run.call_deferred()
func fail(message: String):
    printerr("FAIL: "+message)
    quit(1)
func oracle(cards: Array) -> Dictionary:
    var counts=[];counts.resize(15);counts.fill(0)
    var suits={}
    var highest=0
    for c in cards:
        counts[c.rank]+=1;suits[c.suit]=true;highest=maxi(highest,c.rank)
    var pair_count=0;var trip=0;var four=0;var five=0;var distinct=0;var lowest=15
    for rank in range(2,15):
        if counts[rank]>0:distinct+=1;lowest=mini(lowest,rank)
        if counts[rank]==2:pair_count+=1
        if counts[rank]==3:trip=rank
        if counts[rank]==4:four=rank
        if counts[rank]==5:five=rank
    var straight=cards.size()==5 and distinct==5 and (highest-lowest==4 or (counts[14]==1 and counts[2]==1 and counts[3]==1 and counts[4]==1 and counts[5]==1))
    var flush=cards.size()==5 and suits.size()==1
    var kind=0
    if five>0:kind=11 if flush else 9
    elif trip>0 and pair_count==1:kind=10 if flush else 6
    elif straight and flush:kind=8
    elif four>0:kind=7
    elif flush:kind=5
    elif straight:kind=4
    elif trip>0:kind=3
    elif pair_count==2:kind=2
    elif pair_count==1:kind=1
    var scoring=[]
    for i in cards.size():
        var rank=cards[i].rank
        if kind in [4,5,6,8,9,10,11] or (kind==7 and rank==four) or (kind==3 and rank==trip) or (kind in [1,2] and counts[rank]==2) or (kind==0 and rank==highest):scoring.append(i)
    # One highest card scores, even if an invalid artificial fixture duplicates it.
    if kind==0:scoring=scoring.slice(0,1)
    return {"kind":kind,"scoring":scoring}
func check(cards: Array) -> bool:
    var actual=R.evaluate(cards)
    var expected=oracle(cards)
    if actual.kind!=expected.kind or actual.scoring!=expected.scoring:
        fail(str([cards,actual,expected]));return false
    checked+=1
    return true
func run():
    start=Time.get_ticks_msec()
    var deck=R.deck()
    # All natural five-card hands. Expected category totals are derived from
    # rank/suit combinations, not from either implementation's output.
    for a in range(48):
        for b in range(a+1,49):
            for c in range(b+1,50):
                for d in range(c+1,51):
                    for e in range(d+1,52):
                        var hand=[deck[a],deck[b],deck[c],deck[d],deck[e]]
                        if not check(hand):return
                        categories[R.evaluate(hand).kind]+=1
                        by_size[4]+=1
        print("PROGRESS five-card combinations: ",by_size[4]," / 2598960; elapsed ",(Time.get_ticks_msec()-start)/1000.0,"s")
        await process_frame
    var expected=[1302540,1098240,123552,54912,10200,5108,3744,624,40,0,0,0]
    if categories!=expected:fail("Category totals: "+str(categories));return
    for a in 52:
        if not check([deck[a]]):return
        by_size[0]+=1
        for b in range(a+1,52):
            if not check([deck[a],deck[b]]):return
            by_size[1]+=1
            for c in range(b+1,52):
                if not check([deck[a],deck[b],deck[c]]):return
                by_size[2]+=1
                for d in range(c+1,52):
                    if not check([deck[a],deck[b],deck[c],deck[d]]):return
                    by_size[3]+=1
        await process_frame
    if by_size!=[52,1326,22100,270725,2598960]:fail("Size totals: "+str(by_size));return
    # Rank multisets with duplicates: all suit assignments of Five of a Kind,
    # plus all same-suit Full Houses (Flush House) and Flush Fives.
    var extra=0
    for rank in range(2,15):
        for mask in 1024:
            var hand=[];var rest=mask
            for i in 5:hand.append(R.card(rank,rest%4,i));rest=int(rest/4)
            if not check(hand):return
            extra+=1
        for other in range(2,15):
            if other==rank:continue
            for suit in 4:
                if not check([R.card(rank,suit,0),R.card(other,suit,1),R.card(rank,suit,2),R.card(other,suit,3),R.card(rank,suit,4)]):return
                extra+=1
    var report={"pass":true,"standard_hands":by_size,"five_card_categories":categories,"extra_duplicate_cases":extra,"total":checked,"seconds":(Time.get_ticks_msec()-start)/1000.0}
    var file=FileAccess.open("res://reports/poker-all-hands.json",FileAccess.WRITE)
    if file!=null:file.store_string(JSON.stringify(report,"  "))
    print("PASS: ",checked," hands checked against an independent oracle; every standard category, partial hand and duplicate-card category matches. ",report)
    quit()
