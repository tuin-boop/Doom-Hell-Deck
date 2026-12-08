extends RefCounted
const Score=preload("res://scripts/poker_scoring.gd")

## Stored values only: hovering never triggers a Joker, advances growth or rolls chance.
static func joker(p, id: int, owner: int, edition: int=0) -> String:
    if owner<0:return ""
    var lines=[]
    match id:
        1:lines.append("Current multiplier: ×"+Score.number(maxf(1,p.progress[owner].get(id,1)))+" Mult")
        5:lines.append("Current bonus: +%d Mult on Straights / Straight Flushes" % (mini(10,int(p.progress[owner].get(id,0)))*4))
        7:lines.append("Current bonus: +%d Mult" % (maxi(0,p.jokers[owner].size()-1)*2))
        20:lines.append("Readied bonus: +%d Mult on your next play" % (4 if p.discarded_since[owner]>0 else 0))
        320:lines.append("Banked bonus: +%d Mult on your next play" % mini(12,p.discarded_since[owner]*4))
        310:lines.append("Wishes left this round: %d / 3 · ×1.75 Mult" % maxi(0,3-p.plays[owner]))
        340:lines.append("Birthday bonus: ×3 Mult on play 3 · Next play: %d" % (p.plays[owner]+1))
        345:lines.append("KNOCKOUT READY / ×1.5 Mult" if p.plays[owner]==p.play_limit(owner)-1 else "Knockout: ×1.5 Mult on play %d · Next play: %d" % [p.play_limit(owner),p.plays[owner]+1])
        346:lines.append("Current bonus: +%d Mult / %d discards remaining" % [clampi(p.discards[owner]*2,0,8),p.discards[owner]])
        347:lines.append("Current bonus: +%d Mult / resets each round" % (0 if p.phase=="shop" else clampi(int(p.progress[owner].get(347,0)),0,6)))
        349:lines.append("Golden egg ready: +$1 on your next scoring play" if p.phase=="shop" or p.progress[owner].get(349,0)<1 else "Egg collected / returns next round")
        351:lines.append("Next roll: +2 / +4 / +6 Mult")
        352:lines.append("Current bonus: +%d Mult / $%d held" % [clampi(int(p.money[owner])/3,0,8),p.money[owner]])
        355:lines.append("Current bonus: +%d Mult / grows up to +12 for this run" % clampi(int(p.progress[owner].get(355,0)),0,12))
        357:lines.append("Nine Lives: +9 Mult ready" if p.phase=="shop" or p.plays[owner]==0 else "First-play bonus used / returns next round")
        359:lines.append("Rekindle: ×1.5 Mult ready" if p.phase!="shop" and p.discards[owner]==0 else "Spend all discards to activate ×1.5 Mult")
        360:lines.append("Study: hand level minus 1 / up to +12 Mult")
        362:lines.append("Current bonus: +%d Mult" % (0 if p.phase=="shop" else clampi(p.plays[owner]*4,0,12)))
        365:lines.append("Current bonus: +%d Chips" % clampi((p.discard_limit(owner) if p.phase=="shop" else p.discards[owner])*20,0,80))
    var stamps=int(p.joker_boosts[owner].get(id,0))
    if stamps>0:lines.append("Stamped: +%d Mult whenever this Joker triggers" % (stamps*2))
    match edition:
        1:lines.append("Foil: +50 Chips when triggered")
        2:lines.append("Holographic: +10 Mult when triggered")
        3:lines.append("Prismatic: ×1.5 Mult when triggered")
        4:lines.append("Golden: +$2 when triggered")
    return "\n".join(lines)

static func card(c: Dictionary) -> String:
    var lines=[]
    var mult=int(c.get("stamp_level",0))*4
    match c.get("enhancement",""):
        "chips":lines.append("Bonus: +30 Chips when scored")
        "mult":mult+=4
        "glass":lines.append("Multiplier: ×1.5 Mult when scored")
        "gold":lines.append("Bonus: +$1 when scored")
        "steel":lines.append("Multiplier: ×1.25 Mult while held")
        "echo":lines.append("Echo: scores twice")
    if mult>0:lines.push_front("Current bonus: +%d Mult when scored" % mult)
    return "\n".join(lines)

static func card_details(c: Dictionary) -> Dictionary:
    var rules=preload("res://scripts/poker_rules.gd")
    var enhancement=str(c.get("enhancement",""))
    var labels={"chips":"FOIL","mult":"ENCHANTED","glass":"PRISM","gold":"GOLD","steel":"STEEL","echo":"ECHO"}
    var heading=rules.rank_name(c.rank)+" OF "+rules.SUITS[c.suit]
    if labels.has(enhancement):heading+=" / "+labels[enhancement]
    var detail="Base: +%d Chips when this card scores." % rules.card_chips(c)
    var stamps=clampi(int(c.get("stamp_level",0)),0,3)
    if stamps>0:
        detail+="\nStamps: "+" + ".join(["Bronze","Silver","Gold"].slice(0,stamps))+" (%d/3)." % stamps
    elif enhancement.is_empty():detail+="\nNo enhancements or stamps."
    return {"heading":heading,"body":detail,"bonus":card(c)}
