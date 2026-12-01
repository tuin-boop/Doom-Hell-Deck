extends Node2D
const Face=preload("res://scripts/card_face_canvas.gd")
var game
var visual_rng:=RandomNumberGenerator.new()
var signature:=0
var previous_age:=99.0
var colors: Array[Color]=[]
var portraits: Dictionary={}
var mesh:=ArrayMesh.new()
var last_hue:=0.0

func _init()->void: visual_rng.randomize()

func active()->bool:
 if game==null or game.modal!="hell_meld": return false
 var m=game.hell_meld
 return not(m.progression.active or m.progression.recap_open or m.support.pending or m.profile.open or m.guide or m.round_intro or m.power_panel)

func clear()->void:
 for entry in portraits.values():
  if is_instance_valid(entry.viewport): entry.viewport.queue_free()
 portraits.clear()
 colors.clear()
 signature=0

func tick()->void:
 if game==null: return
 var m=game.hell_meld
 if not active() or m.announcement.is_empty() or m.banner_age>=m.reveal_duration():
  if not portraits.is_empty(): clear()
  previous_age=m.banner_age
  return
 var events: Array=m.announcement.get("support_events",[])
 var key: int=hash(m.announcement)
 if key!=signature or m.banner_age<previous_age:
  clear()
  signature=key
  for event in events:
   last_hue=fposmod(last_hue+0.23+visual_rng.randf()*0.49,1.0)
   colors.append(Color.from_hsv(last_hue,0.65,1.0))
   if not portraits.has(event.id): cache_face(m,event.id)
 previous_age=m.banner_age

func _process(_delta: float)->void:
 tick()
 queue_redraw()

func cache_face(m,id: int)->void:
 var viewport:=SubViewport.new()
 viewport.size=Vector2i(174,235)
 viewport.transparent_bg=true
 viewport.disable_3d=true
 viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 var face=Face.new()
 face.game=game
 face.meld=m
 face.card_id=id
 face.joker=true
 face.card_owner=int(m.announcement.owner)
 face.edition=m.support.edition_of(face.card_owner,id)
 face.level=m.support.edition_level(face.card_owner,id)
 face.face_size=Vector2(146,207)
 viewport.add_child(face)
 add_child(viewport)
 portraits[id]={"viewport":viewport,"texture":viewport.get_texture(),"face":face}

static func local_time(m,index: int)->float:
 return m.banner_age-(1.7+index*m.JOKER_BEAT)

static func contact(m,index: int)->float:
 var since: float=local_time(m,index)-m.JOKER_HIT
 return exp(-since*8.0) if since>=0 and since<0.55 else 0.0

static func project(point: Vector2,yaw: float,pitch: float,roll: float)->Vector2:
 var x: float=point.x*cos(yaw)
 var z: float=-point.x*sin(yaw)
 var y: float=point.y*cos(pitch)-z*sin(pitch)
 z=point.y*sin(pitch)+z*cos(pitch)
 return (Vector2(x,y)*(460.0/(460.0-z))).rotated(roll)

static func flight(t: float,origin: Vector2,target: Vector2,side: float)->Dictionary:
 var wind:=origin+Vector2(-side*40,35)
 var strike:=target+Vector2(side*28,-55)
 var point:=origin
 var yaw:=side*0.25
 var pitch:=-0.12
 var roll:=-side*0.12
 var alpha:=1.0
 if t<0.22:
  var f:=smoothstep(0,0.22,t)
  point=origin.lerp(wind,f)
  yaw=lerpf(side*0.25,-side*0.9,f)
  pitch=lerpf(-0.12,-0.65,f)
  roll=lerpf(-side*0.12,-side*0.32,f)
 elif t<0.58:
  var f:=pow(clampf((t-0.22)/0.36,0,1),2)
  point=wind.lerp(strike,f)+Vector2(0,-sin(f*PI)*70)
  yaw=lerpf(-side*0.9,side*0.2,f)
  pitch=lerpf(-0.65,0.85,f)
  roll=lerpf(-side*0.32,side*0.12,f)
 else:
  var f:=smoothstep(0.76,1.35,t)
  point=strike.lerp(origin,f)+Vector2(0,-sin(clampf((t-0.58)/0.4,0,1)*PI)*25)
  yaw=lerpf(side*0.2,-side*0.35,f)
  pitch=lerpf(0.85,-0.2,f)
  roll=lerpf(side*0.12,-side*0.1,f)
  alpha=1-smoothstep(1.05,1.38,t)
 return {"position":point,"yaw":yaw,"pitch":pitch,"roll":roll,"alpha":alpha}

func draw_face(texture: Texture2D,pose: Dictionary)->void:
 var vertices:=PackedVector3Array()
 var uv:=PackedVector2Array()
 var indices:=PackedInt32Array()
 var tint:=PackedColorArray()
 for y in 7:
  for x in 5:
   var coord:=Vector2(x/4.0,y/6.0)
   var point: Vector2=pose.position+project((coord-Vector2(0.5,0.5))*Vector2(174,235),pose.yaw,pose.pitch,pose.roll)
   vertices.append(Vector3(point.x,point.y,0))
   uv.append(coord)
   tint.append(Color(1,1,1,pose.alpha))
 for y in 6:
  for x in 4:
   var i:=y*5+x
   indices.append_array(PackedInt32Array([i,i+1,i+6,i,i+6,i+5]))
 var arrays:=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=vertices
 arrays[Mesh.ARRAY_TEX_UV]=uv
 arrays[Mesh.ARRAY_COLOR]=tint
 arrays[Mesh.ARRAY_INDEX]=indices
 mesh.clear_surfaces()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 draw_mesh(mesh,texture)

func _draw()->void:
 if not active(): return
 var m=game.hell_meld
 if m.announcement.is_empty() or m.banner_age>=m.reveal_duration(): return
 var events: Array=m.announcement.get("support_events",[])
 for index in events.size():
  var t:=local_time(m,index)
  if t<0 or t>=m.JOKER_BEAT or index>=colors.size(): continue
  var event: Dictionary=events[index]
  var count: int=m.announcement.get("ids",[]).size()
  var target:=Vector2(805,425)
  if count>0: target=m.celebration_pose(index%count,count).center
  var side:=1.0 if m.announcement.owner==0 else -1.0
  var origin:=Vector2(440 if side>0 else 1150,600)
  var tint: Color=colors[index]
  if t>0.22 and t<m.JOKER_HIT+0.12:
   var trail:=PackedVector2Array()
   for step in 12:
    var earlier:=maxf(0.22,t-step*0.013)
    trail.append(flight(earlier,origin,target,side).position)
   draw_polyline(trail,Color(tint,0.24),16)
   draw_polyline(trail,Color(tint.lightened(0.4),0.7),3)
  if portraits.has(event.id): draw_face(portraits[event.id].texture,flight(t,origin,target,side))
  var since: float=t-m.JOKER_HIT
  if since>=0:
   var fade:=1-smoothstep(0.45,0.8,since)
   draw_arc(target,20+since*150,0,TAU,48,Color(tint,fade*0.8),maxf(1,4-since*4))
   for spark in 32:
    var angle: float=spark*2.39996+index*0.8
    var velocity:=Vector2.from_angle(angle)*Vector2(1.5,0.8)*(85+spark%7*21)
    var point: Vector2=target+velocity*since+Vector2(0,since*since*125)
    var color:=tint.lerp(Color.WHITE,0.55 if spark%4==0 else 0.0)
    draw_rect(Rect2(point,Vector2(3+spark%3,3+spark%3)),Color(color,fade))
   var score_center:=Vector2(154,127 if m.announcement.owner==0 else 237)
   var travel:=clampf(since/0.55,0,1)
   var orb: Vector2=target.lerp(score_center,travel)+Vector2(0,-sin(travel*PI)*80)
   if travel<1: draw_circle(orb,5,Color(tint.lightened(0.4),fade))
   var label: String=event.get("text","+%d"%event.get("amount",0))
   var width: float=game.font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,36).x
   var at: Vector2=target+Vector2(-width/2,115-since*35)
   draw_string_outline(game.font,at,label,HORIZONTAL_ALIGNMENT_LEFT,-1,36,5,Color(0.015,0.035,0.03,fade))
   draw_string(game.font,at,label,HORIZONTAL_ALIGNMENT_LEFT,-1,36,Color(tint.lightened(0.3),fade))
