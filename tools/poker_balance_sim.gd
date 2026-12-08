extends SceneTree
## Development-only combat audit: real Poker planning, discards, scoring, progress and bosses.
## Fixed loadouts and equal hand levels isolate combat power from shop availability.
const Mode=preload("res://scripts/poker_mode.gd")
const R=preload("res://scripts/poker_rules.gd")
const S=preload("res://scripts/poker_scoring.gd")
const J=preload("res://scripts/poker_jokers.gd")
const AI=preload("res://scripts/poker_ai.gd")
class Simulation:
    extends "res://scripts/poker_mode.gd"
    func save() -> void:pass

var start=0
var count=50
var label="baseline"
var stats={}
var games=[]
var started=Time.get_ticks_msec()

func _initialize():
    var args=OS.get_cmdline_user_args()
    for i in range(0,args.size(),2):
        match args[i]:
            "--start":start=int(args[i+1])
            "--games":count=int(args[i+1])
            "--label":label=args[i+1]
    run.call_deferred()

func stat(id: int) -> Dictionary:
    if not stats.has(id):stats[id]={"id":id,"name":J.title(id),"games":0,"wins":0.0,"rounds":0,"round_wins":0.0,"points":0,"plays":0,"bonus_expected":0.0,"cash":0,"kinds":{},"isolated_games":0,"isolated_wins":0.0}
    return stats[id]

func setup(index: int) -> Dictionary:
    var pair=index/2
    var random=RandomNumberGenerator.new();random.seed=743091+int(pair)*919
    var rows=[]
    var level=1
    var edition=0
    var isolated=pair<(26 if label=="current-100" else 52)
    if isolated:
        var id=J.IDS[int(pair)%J.IDS.size()]
        rows=[[id],[0]]
        level=1 if pair<26 else 3
    else:
        level=1+int(pair)%3
        var pool=J.IDS.duplicate()
        for i in range(pool.size()-1,0,-1):
            var other=random.randi_range(0,i);var old=pool[i];pool[i]=pool[other];pool[other]=old
        var size=3 if int(pair)%2==0 else 5
        rows=[pool.slice(0,size),pool.slice(size,size*2)]
        # Ensure the suspect Dagger has a substantial mixed-build sample.
        if int(pair)%3==0 and 330 not in rows[0] and 330 not in rows[1]:rows[0][0]=330
        edition=3 if int(pair)%8==0 else 0
    if index%2==1:rows.reverse()
    return {"seed":743091+int(pair)*919,"rows":rows,"level":level,"edition":edition,"isolated":isolated,"boss":int(pair)%R.BOSSES.size(),"stamps":int(pair)%4 if label=="current-100" and not isolated else 0}

func game(index: int) -> void:
    var config=setup(index)
    var p=Simulation.new()
    p.profile_path="user://balance-sim-record-"+str(start)+".cfg"
    p.alive=true;p.jokers=config.rows.duplicate(true);p.levels=[[],[]]
    for owner in 2:
        p.levels[owner].resize(R.NAMES.size());p.levels[owner].fill(config.level)
        for id in p.jokers[owner]:p.joker_boosts[owner][id]=config.stamps
        if config.edition>0:p.editions[owner][p.jokers[owner][-1]]=config.edition
    p.decks=[R.deck(),R.deck()]
    var rounds=[]
    var totals=[0,0]
    var round_limit=0
    while p.wins.max()<3 and round_limit<12:
        p.round_number=mini(5,round_limit+1)
        p.boss_id=config.boss if p.round_number in [3,5] else -1
        p.rng.seed=config.seed+round_limit*7919
        p.start_round()
        if p.boss_intro:p.acknowledge_boss()
        var safety=0
        while p.phase=="play" and safety<64:
            safety+=1
            var owner=p.side
            var context=p.context(owner)
            var plan=AI.best(p.hands[owner],context)
            var drop=AI.discard(p.hands[owner],context,p.discards[owner],plan)
            if not drop.is_empty() and not p.piles[owner].is_empty():
                assert(p.discard(owner,drop));continue
            var played=[];var kept=[]
            for i in p.hands[owner].size():
                if i in plan.indices:played.append(p.hands[owner][i])
                else:kept.append(p.hands[owner][i])
            var expected=S.score(played,kept,context,null,false).score
            for id in p.jokers[owner]:
                var row=stat(id)
                var without=context.duplicate(true);without.jokers.erase(id)
                row.bonus_expected+=expected-S.score(played,kept,without,null,false).score
            assert(p.play(owner,plan.indices))
            for id in p.jokers[owner]:
                var row=stat(id)
                row.plays+=1;row.points+=p.pending.result.score;row.cash+=p.pending.result.cash
                var kind=str(p.pending.result.kind)
                row.kinds[kind]=row.kinds.get(kind,0)+1
            p.finish_count()
            p.sound_cues.clear()
        assert(p.plays==[4,4],str([index,p.phase,p.plays,safety]))
        rounds.append(p.result.duplicate(true))
        for owner in 2:
            totals[owner]+=p.result.scores[owner]
            for id in p.jokers[owner]:
                var row=stat(id);row.rounds+=1
                row.round_wins+=0.5 if p.result.winner<0 else 1.0 if p.result.winner==owner else 0.0
        round_limit+=1
    var winner=-1 if p.wins[0]==p.wins[1] else 0 if p.wins[0]>p.wins[1] else 1
    for owner in 2:
        for id in p.jokers[owner]:
            var row=stat(id);row.games+=1
            var won=0.5 if winner<0 else 1.0 if winner==owner else 0.0
            row.wins+=won
            if config.isolated and p.jokers[owner]!=[0]:row.isolated_games+=1;row.isolated_wins+=won
    games.append({"index":index,"config":config,"winner":winner,"wins":p.wins,"totals":totals,"rounds":rounds})

func fixture(ranks: Array,suits: Array=[]) -> Array:
    var cards=[]
    for i in ranks.size():cards.append(R.card(ranks[i],suits[i] if not suits.is_empty() else i%4,i))
    return cards

func ladder() -> Array:
    var result=[]
    var pair=fixture([13,13],[0,2])
    var full=fixture([8,8,8,4,4])
    for id in J.IDS:
        var row={"id":id,"name":J.title(id),"cases":[]}
        for level in [1,3,5]:
            for round_play in [1,3,4]:
                for edition in [0,2,3]:
                    var levels=[];levels.resize(R.NAMES.size());levels.fill(level)
                    var input={"jokers":[id],"levels":levels,"round_play":round_play,"total_play":12,"discarded":1,"last_kind":0,"behind":true,"editions":{id:edition},"progress":{1:1.6,5:4}}
                    var small=S.score(pair,fixture([2,3,4,5,6,7]),input,null,false)
                    var strong=S.score(full,fixture([2,3,4]),input,null,false)
                    var plain=S.score(full,[],{"levels":levels},null,false)
                    row.cases.append({"level":level,"play":round_play,"edition":edition,"pair":small.score,"full_house":strong.score,"plain_full_house":plain.score})
        result.append(row)
    return result

func run():
    for index in range(start,start+count):
        game(index)
        if (index-start+1)%5==0:print("PROGRESS ",label," ",index-start+1,"/",count," elapsed ",Time.get_ticks_msec()-started,"ms")
    var output={"label":label,"start":start,"count":count,"seconds":(Time.get_ticks_msec()-started)/1000.0,"stats":stats.values(),"games":games,"ladder":ladder()}
    var path="res://reports/poker-balance-"+label+"-"+str(start)+".json"
    var file=FileAccess.open(path,FileAccess.WRITE);file.store_string(JSON.stringify(output,"  "));file.close()
    print("PASS: ",count," full best-of-five Poker games / ",label," / ",path)
    quit()
