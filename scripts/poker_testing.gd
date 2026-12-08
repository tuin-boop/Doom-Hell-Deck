extends RefCounted
static func ready(g,p) -> bool:
    if not p.alive or p.phase in ["","game_over"]:return false
    if not p.voucher_state.is_empty():p.Vouchers.redeem(p,true);p.voucher_state={}
    if p.boss_chatter!=null:p.boss_chatter.reset()
    p.boss_emblem.release();p.boss_intro=false;p.paused=false;p.help_open=false;p.confirm_new=false
    p.details_held=false;p.details_mouse_held=false;p.details_slide=0
    p.pressed_card=-1;p.dragging=false;p.sweeping=false;p.selected.clear()
    p.sale_id=-1;p.sale_fx={}
    p.pack_state={};p.purchase_target=-1;p.receipt={};p.purchase_age=99
    p.pending={};p.outgoing={};p.clear_age=99;p.travel.reset();p.sound_cues.clear()
    p.boss_defeat_age=99;p.shuffle_age=99;p.result_age=99
    g.modal="poker"
    return true
static func skip_round(g,p) -> void:
    if not ready(g,p):return
    if p.phase in ["round_result","stage_result"]:
        p.boss_defeat_age=99;p.shuffle_age=99;p.advance(g)
    else:
        # Use the normal win/progression path, without adding fabricated run points.
        if p.solo_boss:p.scores[0]=maxi(p.scores[0],p.boss_target)
        else:p.scores[0]=maxi(p.scores[0],p.scores[1]+1)
        p.settle_round();p.boss_defeat_age=99;p.shuffle_age=99;p.advance(g)
    p.message="TEST SKIP / Round skipped. No artificial points added.";p.save()
static func next_boss(g,p) -> void:
    var was_boss=p.solo_boss
    if not ready(g,p):return
    if was_boss:p.stage+=1
    p.round_number=1;p.wins=[0,0];p.Solo.prepare(p,g)
    p.message="BOSS TEST / "+p.boss().name+" / Start round to inspect this boss.";p.save()
