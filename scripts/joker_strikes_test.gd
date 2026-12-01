extends SceneTree
const Strike=preload("res://scripts/joker_strikes.gd")
func _initialize()->void: run.call_deferred()
func run()->void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.hide()
 g.set_process(false)
 g.joker_strikes.set_process(false)
 var m=g.hell_meld
 m.start(g)
 g.modal="hell_meld"
 m.support.pending=false
 m.progression.active=false
 m.round_intro=false
 m.modifier=-1
 m.relic=-1
 m.boss=-1
 m.passive_joker=[-1,-1]
 m.draw_flights.clear()
 for owner in 2:
  m.round_over=false
  m.banner_age=99
  m.melds.clear()
  m.side=owner
  m.hands[owner]=[1,1,1,1]
  m.support.slots[owner]=[2,0,31]
  m.support.editions[owner]={2:2}
  assert(m.play(owner,[0,1,2,3],-1))
  var a: Dictionary=m.announcement
  var before: int=a.gain-a.support_bonus
  var rng: int=m.random.state
  var scores: Array=m.scores.duplicate()
  var first_hit: float=1.7+m.JOKER_HIT
  m.banner_age=first_hit-0.01
  assert(is_equal_approx(m.effects.gain_shown(m),before),"No Joker points before contact")
  assert(Strike.contact(m,0)==0)
  m.banner_age=first_hit+0.19
  var shown: float=m.effects.gain_shown(m)
  assert(shown>before and shown<a.support_events[0].total)
  assert(Strike.contact(m,0)>0)
  m.banner_age=first_hit+0.38
  assert(is_equal_approx(m.effects.gain_shown(m),a.support_events[0].total))
  m.banner_age=m.reveal_duration()
  assert(is_equal_approx(m.effects.gain_shown(m),a.gain))
  m.banner_age=1.7
  g.joker_strikes.tick()
  assert(g.joker_strikes.colors.size()==a.support_events.size())
  var unique: Array=g.joker_strikes.portraits.keys()
  assert(unique.size()==3,"Duplicate edition beats reuse their Joker portrait")
  for i in a.support_events.size():
   var hit_time: float=1.7+i*m.JOKER_BEAT+m.JOKER_HIT
   assert(m.sound_cues.any(func(c):return c.key.begins_with("BL_coin") and is_equal_approx(c.delay,hit_time)))
  assert(m.random.state==rng and m.scores==scores)
  g.joker_strikes.clear()
  assert(g.joker_strikes.portraits.is_empty())
 m.progression.active=true
 g.joker_strikes.tick()
 assert(not g.joker_strikes.active() and g.joker_strikes.portraits.is_empty(),"Scoring cards cannot leak onto the shop")
 m.progression.active=false
 for time in [0.0,0.2,0.4,0.58,0.9,1.3]:
  var pose: Dictionary=Strike.flight(time,Vector2(440,600),Vector2(760,425),1)
  for corner in [Vector2(-87,-117.5),Vector2(87,-117.5),Vector2(87,117.5),Vector2(-87,117.5)]:
   var point:=Strike.project(corner,pose.yaw,pose.pitch,pose.roll)
   assert(is_finite(point.x) and point.length()<200)
 print("PASS: both seats count after contact, exact totals, hit-synced coin sounds, edition-cache reuse, independent colors, perspective bounds and cleanup")
 quit()
