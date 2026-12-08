extends RefCounted
static func active(p) -> bool:return not str(p.result.get("boss","")).is_empty()
static func title(p) -> String:
    return "BOSS DEFEATED!" if p.result.winner==0 else "BOSS ROUND DRAW" if p.result.winner<0 else "BOSS ROUND LOST"
static func status(p) -> String:
    if p.result.get("solo_boss",false):return "STAGE %d CLEARED / +$8 GOLD" % p.stage if p.result.winner==0 else "TARGET MISSED / YOUR RUN ENDS HERE"
    if p.result.winner<0:return "Boss rule stays active for the replay."
    if p.phase=="game_over":return "Boss round lost. Your run ends here."
    if p.phase=="stage_result":return "STAGE %d CLEARED / BOSS RULE ENDED" % p.stage
    return "Boss rule ended. Next round returns to normal."
static func penalties(p) -> String:
    var values=p.result.get("penalties",[0,0])
    return "BOSS PENALTY / YOU −%d  ·  RIVAL −%d" % values if values[0]>0 or values[1]>0 else ""
