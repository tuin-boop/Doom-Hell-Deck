extends RefCounted
const REMARKS=[
    "Good news: you still have all your fingers. Terrible news: I counted them as your winnings.",
    "I would blame the cards, but they have already hired a lawyer.",
    "That was a bold strategy. Next time, shall we try the one with points?",
    "Your royal flush must be stuck in the royal plumbing.",
    "The rival won the gold. You won my emotional support. No refunds.",
    "I ate the strategy guide. In my defence, it said it was full of tips.",
    "A magnificent run! Very brief. Extremely affordable to narrate.",
    "Never give up! Except this run. This run is definitely over.",
    "I saved you a seat at the winners' table. We may need a longer chair.",
    "The cards were not in your favour. Neither was the maths, apparently.",
    "We call that a learning experience. The goblins call it rent money.",
    "You brought a pair to a Full House party. Happens to the best of us."
]
const WIN_REMARKS=[
    "A round of applause! Careful, I only have the two enormous hands.",
    "You won! I helped by looking extremely confident in your general direction.",
    "The goblins said you had no chance. The goblins now owe me lunch.",
    "That is how you play your cards! I usually just eat mine.",
    "Beautiful! Shall we spend the winnings on strategy, or an enormous sandwich?",
    "Your rival has requested a rematch. And a very small emotional support dragon.",
    "You counted the cards. I counted the snacks. A perfect partnership.",
    "Look at all that gold! Suddenly I remember we are very close friends.",
    "A magnificent hand! Much better than the one I tried to use as a spoon.",
    "Victory tastes sweet. Slightly less crunchy than the cards, though.",
    "I told everyone you would win. Please do not check when I told them.",
    "You have excellent odds. I have excellent ogre. Together, unstoppable."
]
static func won(p) -> bool:return p.phase in ["round_result","stage_result"] and p.result.get("winner",-1)==0
static func prepare(result: Dictionary) -> void:
    var cosmetic=RandomNumberGenerator.new();cosmetic.randomize()
    if result.winner==0:result.victory_remark=WIN_REMARKS[cosmetic.randi_range(0,WIN_REMARKS.size()-1)]
    else:result.defeat_remark=REMARKS[cosmetic.randi_range(0,REMARKS.size()-1)]

static func visible(g,p) -> bool:
    return g.modal=="poker" and (p.phase=="game_over" or won(p)) and not p.review_open and not p.is_boss_defeating() and not p.is_shuffling() and not p.paused and not p.help_open and not p.confirm_new and not p.details_held and p.details_slide<0.01

static func remark(p) -> String:return p.result.get("victory_remark",WIN_REMARKS[0]) if won(p) else p.result.get("defeat_remark",REMARKS[0])

static func draw(g,p) -> void:
    var v=p.View
    var victory=won(p)
    var tint=v.GOLD if victory else v.RED
    var boss=preload("res://scripts/poker_boss_result.gd")
    g.draw_rect(Rect2(0,0,1440,940),Color(0,0,0,0.65))
    v.panel(g,Rect2(330,150,1080,655),tint)
    var pop=1.0+sin(clampf(p.result_age/0.55,0,1)*PI)*0.14
    var heading=("STAGE CLEARED!" if p.phase=="stage_result" else "ROUND WON!") if victory else "YOU LOSE!"
    if boss.active(p) and p.phase!="game_over":heading=boss.title(p)
    if p.result.get("qualifier",false):heading="DUEL WON!"
    v.centered(g,Vector2(870,251),heading,roundi((62 if boss.active(p) else 66 if victory else 78)*pop),tint,980)
    v.centered(g,Vector2(870,293),p.result.boss if boss.active(p) else ("STAGE %d / ROUND %d / +$%d GOLD" % [p.stage,p.round_number,v.shown_income(p,0)]) if victory else "POKER RUN OVER / STAGE %d" % p.stage,24,v.GOLD,950)
    if boss.active(p):v.centered(g,Vector2(870,321),boss.status(p),20,v.CYAN,960)
    if victory:
        for i in 45:
            var life=fposmod(p.result_age*0.28+i*0.137,1)
            var at=Vector2(360+fposmod(i*173.7,1000),170+life*610)
            g.draw_set_transform(at,sin(p.result_age*3+i)*1.5)
            g.draw_rect(Rect2(-2,-3,4,6),Color(Color.from_hsv(fposmod(i*0.143,1),0.45,1),sin(life*PI)*0.75))
        g.draw_set_transform(Vector2.ZERO)
    for owner in 2:
        var x=590+owner*530
        v.centered(g,Vector2(x,345),"YOU" if owner==0 else "BOSS TARGET" if p.solo_boss else p.opponent,25,v.CYAN if owner==0 else v.GOLD if p.solo_boss else v.Opponents.color(p.opponent),470)
        v.centered(g,Vector2(x,406),v.Score.number(p.shown_result_score(owner)),49,v.INK,460)
        var detail=("PLAYS USED / %d OF %d" % [p.plays[0],p.play_limit(0)] if owner==0 else "TARGET REACHED" if victory else "SHORT BY %s" % v.Score.number(maxi(0,p.boss_target-p.scores[0]))) if p.solo_boss else "ROUND WINS / %d" % p.wins[owner]
        v.centered(g,Vector2(x,447),detail,22,v.GOLD,460)
    var score_line=("RUN SCORE / " if victory else "FINAL RUN SCORE / ")+v.Score.number(p.run_score)
    if boss.active(p) and boss.penalties(p)!="":score_line+=" / "+boss.penalties(p)
    v.centered(g,Vector2(870,499),score_line,29,v.GOLD,930)
    g.draw_line(Vector2(375,526),Vector2(1360,526),Color("55685d"),1)
    g.button(v.CONTINUE,("BOSS PREPARATION" if p.result.get("qualifier",false) else "NEXT STAGE" if p.phase=="stage_result" else "NEXT ROUND / SHOP") if victory else "NEW POKER RUN")
    g.button(v.RESULT_HOME,"MAIN MENU")
    g.button(v.RESULT_SCORES,"POKER HIGH SCORES")
    g.button(p.Review.button(p),"ROUND BREAKDOWN")
