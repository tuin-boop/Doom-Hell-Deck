extends Node2D
const Face=preload("res://scripts/card_face_canvas.gd")
const UI=preload("res://scripts/hellatro_ui.gd")
const STAMP_SEAL=preload("res://assets/presentation/portrait-stamp-seal.png")
const STAMP_REGION=Rect2(9,8,154,156)
var game
var transition_age:=99.0
var transition_color:=Color("83ded0")
var screen_key: String=""
var initialized:=false
var upgrade_seen:=0.0
var funding_seen:=0
var reward_age:=99.0
var flip: Dictionary={}
var surfaces: Array=[]

func _process(delta: float) -> void:
 if game==null: return
 tick(game,delta)
 queue_redraw()

func tick(g,delta: float) -> void:
 transition_age+=delta
 reward_age+=delta
 if not flip.is_empty():
  flip.age+=delta
  if flip.age>=0.95 and not flip.sound:
   flip.sound=true
   g.audio.play("BL_gold_seal",-18)
  if flip.age>=2.2 or g.modal!="hell_meld": clear_flip()
 var m=g.hell_meld
 var p=m.progression
 var warmth:=0.0
 var flare:=0.0
 if g.modal=="hell_meld" and not m.guide and not p.active and not m.support.library and not m.round_intro:
  warmth=maxf(heat(m,0),heat(m,1))
  flare=maxf(impact(m,0),impact(m,1))
 if g.modal=="poker" and g.poker.phase!="shop" and not g.poker.paused and not g.poker.help_open:
  warmth=g.poker.score_fire_heat
  flare=maxf(0,1-g.poker.count_age/0.4) if g.poker.phase=="counting" else 0.0
 g.audio.set_score_fire(warmth,flare,delta)
 var key:=str([g.modal,m.guide if g.modal=="hell_meld" else false,m.round_intro if g.modal=="hell_meld" else false,p.active if g.modal=="hell_meld" else false,p.pack_kind>=0 and p.pack_tier==2 if g.modal=="hell_meld" else false,g.learning_menu.view if g.modal=="learning" else ""])
 if initialized and key!=screen_key:
  transition_age=0
  transition_color=Color("e9bb59") if g.modal=="hell_meld" and p.active and p.pack_kind>=0 and p.pack_tier==2 else Color("d47eac") if g.modal=="hell_meld" and m.boss>=0 and m.round_intro else Color("ac8fe5") if g.modal in ["learning","guided_tutorial"] or (g.modal=="hell_meld" and m.guide) else Color("79dcca")
 initialized=true
 screen_key=key
 if p.funding_serial!=funding_seen:
  funding_seen=p.funding_serial
  if p.active and g.modal=="hell_meld": reward_age=0
 if p.upgrade_flash>upgrade_seen+0.2 and p.upgraded_id>=0 and p.active and g.modal=="hell_meld" and not m.autoplay.enabled:
  start_flip(g,m,p.upgraded_id,p.upgrade_before_edition,p.upgrade_before_level)
 upgrade_seen=p.upgrade_flash

func clear_flip() -> void:
 flip.clear()
 for surface in surfaces:
  if is_instance_valid(surface): surface.queue_free()
 surfaces.clear()

func capture(g,m,id: int,edition: int,level: int) -> Texture2D:
 var viewport:=SubViewport.new()
 viewport.size=Vector2i(258,358)
 viewport.disable_3d=true
 viewport.transparent_bg=true
 viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 var face=Face.new()
 face.game=g
 face.meld=m
 face.card_id=id
 face.joker=true
 face.card_owner=0
 face.edition=edition
 face.level=level
 face.face_size=Vector2(230,330)
 viewport.add_child(face)
 add_child(viewport)
 surfaces.append(viewport)
 return viewport.get_texture()

func start_flip(g,m,id: int,before_edition: int,before_level: int) -> void:
 clear_flip()
 flip={"id":id,"age":0.0,"old":capture(g,m,id,before_edition,before_level),"new":capture(g,m,id,m.support.edition_of(0,id),m.support.edition_level(0,id)),"sound":false}
 g.audio.play("BL_cardSlide1",-19)

func is_flipping() -> bool:
 return not flip.is_empty() and flip.age<2.2

static func impact(m,owner: int,joker_id: int=-1) -> float:
 if m.announcement.is_empty() or m.announcement.owner!=owner: return 0
 var value:=0.0
 if joker_id<0: value=maxf(0,1-absf(m.banner_age-0.98)/0.28)*0.45
 var events: Array=m.announcement.get("support_events",[])
 for i in events.size():
  if joker_id>=0 and events[i].id!=joker_id: continue
  var since: float=m.banner_age-(1.7+i*m.JOKER_BEAT+m.JOKER_HIT)
  if since>=0 and since<0.6:
   value=maxf(value,exp(-since*6)*minf(1.3,0.65+float(events[i].get("amount",0))/35.0))
 return value

static func heat(m,owner: int) -> float:
 if m.announcement.is_empty() or m.announcement.owner!=owner or m.banner_age<0.9: return 0
 var gain: float=m.announcement.gain
 var base:=clampf((gain-65)/170.0,0,1)
 if gain>=75: base=maxf(0.25,base)
 var fade:=1-smoothstep(m.reveal_duration()-0.15,m.reveal_duration()+1.0,m.banner_age)
 return base*smoothstep(0.9,1.5,m.banner_age)*fade

static func score_fire(g,m,box: Rect2,owner: int) -> void:
 var warmth:=heat(m,owner)
 if warmth<=0: return
 g.card_finish.effect(g,box.grow(-3),5,warmth*0.85)
 var border:=StyleBoxFlat.new()
 border.bg_color=Color.TRANSPARENT
 border.border_color=Color(1,0.52,0.12,warmth*(0.6+0.15*sin(g.clock*6)))
 border.set_border_width_all(2)
 border.set_corner_radius_all(11)
 g.draw_style_box(border,box.grow(-1))
 for spark in 9:
  var x:=box.position.x+12+fposmod(spark*27.3,box.size.x-24)
  var phase:=fposmod(g.clock*0.65+spark*0.17,1)
  var point:=Vector2(x,box.end.y-8-phase*box.size.y*0.62)
  g.draw_rect(Rect2(point,Vector2(2,3)),Color(1,0.79,0.35,(1-phase)*warmth*0.65))

static func stamp(g,value: String,center: Vector2,elapsed: float,_color: Color,width:=250.0) -> void:
 if elapsed<0 or elapsed>1.5: return
 var landing:=clampf(elapsed/0.22,0,1)
 var scale:=lerpf(1.65,1.0,1-pow(1-landing,3))
 var alpha:=smoothstep(0,0.06,elapsed)*(1-smoothstep(0.95,1.5,elapsed))
 var radius:=clampf(width*0.27,62,81)
 var pose:=Transform2D(-0.15,Vector2.ONE*scale,0,center)
 g.draw_set_transform_matrix(pose)
 var size:=STAMP_REGION.size*(radius*2/STAMP_REGION.size.y)
 var box:=Rect2(-size/2,size)
 g.draw_texture_rect_region(STAMP_SEAL,Rect2(box.position+Vector2(3,5),box.size),STAMP_REGION,Color(0,0,0,alpha*0.35))
 g.draw_texture_rect_region(STAMP_SEAL,box,STAMP_REGION,Color(1,1,1,alpha))
 var text_size:=22
 while text_size>13 and g.font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,text_size).x>width-12: text_size-=1
 var text_width: float=g.font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,text_size).x
 var at:=Vector2(-text_width/2,radius+20)
 g.draw_string_outline(g.font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,text_size,4,Color(0.025,0.035,0.03,alpha))
 g.draw_string(g.font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,text_size,Color(1,0.91,0.77,alpha))
 g.draw_set_transform(Vector2.ZERO)
 var ring:=clampf((elapsed-0.15)/0.45,0,1)
 if elapsed>0.15 and ring<1: g.draw_arc(center,radius+ring*45,0,TAU,48,Color(0.95,0.24,0.26,(1-ring)*alpha*0.23),2)

func draw_reward(g,m) -> void:
 if reward_age>=2.4 or not m.progression.active: return
 var count:=clampi(floori(maxf(0,reward_age-0.15)*6),0,m.progression.ROUND_CHIPS)
 var fade:=smoothstep(0,0.15,reward_age)*(1-smoothstep(1.9,2.4,reward_age))
 var center:=Vector2(1030,143)
 g.draw_set_transform(center,0,Vector2.ONE*(1+maxf(0,1-reward_age/0.3)*0.1))
 var box:=Rect2(-250,-31,500,62)
 g.draw_rect(box,Color(0.04,0.085,0.075,fade*0.94))
 g.draw_rect(box,Color(0.88,0.72,0.36,fade),false,2)
 var value: String="ROUND ALLOWANCE  +%d CHIPS"%count
 var width: float=g.font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x
 g.label_at(Vector2(-width/2,-2),value,26,Color(1,0.88,0.56,fade))
 value="YOU AND YOUR OPPONENT"
 width=g.font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
 g.label_at(Vector2(-width/2,22),value,16,Color(0.7,0.94,0.83,fade))
 g.draw_set_transform(Vector2.ZERO)
 for i in m.progression.ROUND_CHIPS:
  var travel:=clampf((reward_age-0.15-i*0.15)/0.6,0,1)
  if travel<=0 or travel>=1: continue
  var point:=center.lerp(Vector2(128,625),travel)+Vector2(0,-sin(travel*PI)*80)
  preload("res://scripts/chip_stacks.gd").chip(g,point,Color("55c685"),0.8)

func draw_transition(g) -> void:
 if transition_age>=0.85: return
 var phase:=transition_age/0.85
 var x:=lerpf(-500,1900,phase)
 for band in range(7,0,-1):
  var width:=70.0+band*35
  var points:=PackedVector2Array([Vector2(x-width-120,0),Vector2(x+width-120,0),Vector2(x+width+120,940),Vector2(x-width+120,940)])
  draw_colored_polygon(points,Color(transition_color,0.025*sin(phase*PI)))
 for i in 28:
  var point:=Vector2(x+sin(i*4.3)*160,i/27.0*940)
  draw_rect(Rect2(point,Vector2(2,5)),Color(transition_color,0.3*sin(phase*PI)))

func _draw() -> void:
 if game==null: return
 var g=game
 var m=g.hell_meld
 if g.modal=="hell_meld":
  draw_reward(self,m)
  if is_flipping():
   g.ui_help.reset()
   var t: float=flip.age
   var fade:=1-smoothstep(1.85,2.2,t)
   draw_rect(Rect2(450,210,540,500),Color(0.025,0.055,0.065,0.91*fade))
   var center:=Vector2(720,430)
   var texture: Texture2D=flip.old if t<0.34 else flip.new
   var squash:=1.0
   if t<0.34: squash=maxf(0.025,cos(t/0.34*PI/2))
   elif t<0.66:
    squash=maxf(0.025,sin((t-0.34)/0.32*PI))
    g.hell_meld.draw_back(self,center,Vector2(230*squash,330),0)
   elif t<1: squash=maxf(0.025,sin((t-0.66)/0.34*PI/2))
   if t<0.34 or t>=0.66: draw_texture_rect(texture,Rect2(center-Vector2(129*squash,179),Vector2(258*squash,358)),false,Color(1,1,1,fade))
   stamp(self,"UPGRADED",Vector2(790,551),t-0.75,Color("ffdf7b"),300)
   label_at(Vector2(678,691),"ESC TO SKIP",14,Color(0.65,0.78,0.76,fade))
 draw_transition(g)

func _get(property: StringName) -> Variant:
 if game==null: return null
 var constants: Dictionary=game.get_script().get_script_constant_map()
 return constants[property] if constants.has(property) else game.get(property)
func label_at(point: Vector2,value: String,size:=16,color:=Color.WHITE) -> void:
 draw_string_outline(game.font,point,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,2,Color(0.01,0.025,0.025,color.a))
 draw_string(game.font,point,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
