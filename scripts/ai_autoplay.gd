extends RefCounted
const CODE := "johnromeroai"
const Build = preload("res://scripts/cpu_build.gd")
var enabled := false
var buffer := ""
var timer := 0.0
var phase := ""
var notice_age := 99.0
var actions := [0,0]
func reset() -> void:
 enabled=false
 buffer=""
 timer=0
 phase=""
 actions=[0,0]
 notice_age=99
func feed(g,m,event: InputEvent) -> bool:
 if not (event is InputEventKey and event.pressed and not event.echo and event.unicode>=32): return false
 buffer=(buffer+String.chr(event.unicode).to_lower()).right(CODE.length())
 if buffer!=CODE: return false
 buffer=""
 enabled=not enabled
 timer=0
 phase=""
 notice_age=0
 m.cancel_drag()
 if enabled:
  m.guide=false
  m.power_panel=false
  m.support.library=false
  m.profile.open=false
  m.progression.recap_open=false
  m.deck_art=""
  m.selection_check.clear()
  m.support.set_player_drawer(g,false)
 m.message="ROMERO AI / "+("AI VS AI ON" if enabled else "OFF / YOUR CONTROL")
 m.cpu_wait=1.35
 g.audio.play("FX_victory" if enabled else "BL_cancel",-16)
 return true
func manage(g,m,delta: float) -> void:
 notice_age+=delta
 if not enabled or g.modal!="hell_meld": return
 if m.guide or m.power_panel or m.profile.open or m.progression.recap_open or m.support.library or m.support.player_drawer_open or m.deck_art!="" or not m.selection_check.is_empty() or m.dragging:
  timer=0
  return
 var current: String="cards" if m.specials.active() else "draft" if m.support.pending else "shop" if m.progression.active else "intro:"+str(floori(m.round_intro_age/3.3)) if m.round_intro else "result" if m.round_over else "table"
 if current!=phase: phase=current; timer=0
 timer+=delta
 if current=="table": return
 if m.round_over and m.finished and m.result_winner==1 and m.result_age>=m.finale.duration(m):
  enabled=false
  notice_age=0
  return
 if timer<2.0: return
 if current=="cards":
  m.specials.auto_buy(m,0)
  m.specials.finish_shop(g,m)
 elif current=="draft":
  if m.support.draft_age<3.0: return
  if m.support.offers.is_empty(): return
  m.support.chosen=m.support.auto_pick(m,0,m.support.offers)
  m.support.finish_pick(m)
 elif current=="shop":
  if m.progression.pack_kind>=0:
   if m.progression.pack_age<m.progression.reveal_at(maxi(0,m.progression.pack_choices.size()-1)): return
   resolve_paid_pack(m)
  else:
   m.progression.preview_pack=-1
   Build.shop(m,0,true)
   m.progression.finish(m)
 elif current.begins_with("intro:"): m.advance_round_intro()
 elif current=="result":
  if m.banner_age<m.reveal_duration() or m.boss_outro_active(): return
  if m.finished:
   if m.result_age<m.finale.duration(m)+3: return
   if m.run.enabled and m.result_winner!=1: m.run.continue_stage(g,m)
   else: enabled=false
  elif m.result_age>=3: m.continue_round()
 timer=0
static func resolve_paid_pack(m) -> void:
 var p=m.progression
 if p.pack_kind==2:
  var best:=0
  var score: float=-INF
  for i in p.pack_choices.size():
   var family: String=p.pack_choices[i]
   var value: float=m.family_plays[0].get(family,0)+m.upgrades[0].get(family,0)
   if value>score: score=value; best=i
  p.choose_pack(m,best)
 elif p.pack_kind==0:
  var baseline:=Build.value(m,0)
  var best: Dictionary={"value":baseline,"index":-1,"slot":-1}
  for i in p.pack_choices.size():
   var item: Dictionary=p.pack_choices[i]
   if m.support.owned_family(0,item.id): continue
   var slots: Array=[-1] if m.support.slots[0].size()<m.slot_limit() else range(m.support.slots[0].size())
   for slot in slots:
    var value: float=Build.candidate_value(m,0,item.id,item.edition,slot)
    if value>best.value: best={"value":value,"index":i,"slot":slot}
  if best.index>=0:
   if best.slot<0: p.choose_pack(m,best.index)
   else: p.trade_pack_joker(m,0,p.pack_choices[best.index],best.slot)
  p.pack_swap=-1
  p.pack_kind=-1
 elif p.pack_kind==1:
  var old_editions: Dictionary=m.support.editions[0].duplicate()
  var old_levels: Dictionary=m.support.edition_levels[0].duplicate()
  var best: Dictionary={"value":Build.value(m,0),"id":-1,"edition":-1}
  var choices: Array=[p.apply_edition] if p.apply_edition>=1 else p.pack_choices
  for id in m.support.slots[0]:
   for edition in choices:
    if not m.support.can_upgrade(0,id,edition): continue
    m.support.upgrade_edition(0,id,edition)
    var value: float=Build.value(m,0)
    if value>best.value: best={"value":value,"id":id,"edition":edition}
    m.support.editions[0]=old_editions.duplicate()
    m.support.edition_levels[0]=old_levels.duplicate()
  if best.id>=0:
   p.apply_edition=best.edition
   p.upgrade_target=best.id
   p.confirm_upgrade(m)
  p.pack_kind=-1
  p.apply_edition=-1
  p.upgrade_target=-1
  p.replace_warning=false
static func act(m,owner: int) -> void:
 # Both seats use the normal CPU policy, with their own hands and resources.
 var hints: bool=m.cheat_hints
 m.cheat_hints=false
 var move: Dictionary=m.best_move(owner)
 m.cheat_hints=hints
 if move.indices.is_empty() and m.ExtraPowers.activate(m,owner,1): return
 if not move.indices.is_empty() and m.melds.is_empty() and not m.overcharge_ready[owner]:
  var candidate: Dictionary=m.evaluate(owner,move.indices,-1)
  if candidate.get("points",0)>=20 and m.ExtraPowers.activate(m,owner,0): return
 if not move.indices.is_empty(): m.play(owner,move.indices,move.target); return
 if m.turns[owner]==9 and not m.last_draw_used[owner]: m.draw_one(owner); return
 if m.turns[owner]==9 and m.last_draw_used[owner] and m.FinalPlay.has_play(m,owner):
  m.play(owner,m.FinalPlay.first_move(m,owner),-1)
  return
 var pitch: Array=m.HandDiscard.cpu_choice(m,owner)
 if not pitch.is_empty() and m.discard_selected(owner,pitch): m.cpu_wait=1.1; return
 if m.can_break(owner):
  var old: Array=m.melds
  m.melds=[]
  hints=m.cheat_hints
  m.cheat_hints=false
  var fresh: Dictionary=m.best_move(owner)
  m.cheat_hints=hints
  m.melds=old
  if not fresh.indices.is_empty(): m.break_table(owner); return
 m.draw_one(owner)
func draw(g,m) -> void:
 if m.guide or m.profile.open or m.progression.recap_open or m.power_panel or m.support.library or m.deck_art!="" or not m.selection_check.is_empty(): return
 if not enabled and notice_age>2.0: return
 var box:=Rect2(1025,22,385,34)
 g.draw_rect(box,Color(0.035,0.08,0.1,0.93))
 var color:=Color("91e5f4") if enabled else Color("ffdb8a")
 g.draw_rect(box,color,false,1)
 g.label_at(box.position+Vector2(10,23),"AI VS AI / JOHNROMEROAI TO STOP" if enabled else "ROMERO AI OFF / YOUR CONTROL",16,color)
