extends RefCounted
const Pack=preload("res://scripts/pack_opening_fx.gd")
const Face=preload("res://scripts/card_face_canvas.gd")
const DURATION:=2.8
var active:=false
var age:=0.0
var signature:=0
var searched:=false
var growable:=false
var groups: Array=[]
var counts: Array=[]
var cursor: Array=[]
var old: Dictionary={}
var pictures: Array=[]
var nodes: Array=[]

func reset() -> void:
 for node in nodes:
  if is_instance_valid(node): node.queue_free()
 nodes.clear()
 pictures.clear()
 active=false
 signature=0
 searched=false

func candidate(m,extra: Array) -> bool:
 if extra.is_empty(): return false
 var raw: Array=old.ids+extra
 var resolved: Array=old.get("resolved_ids",m.base_ids(old.ids))+m.base_ids(extra)
 for owner in 2:
  var result: Dictionary=m.card_pattern(owner,raw,"",resolved,old.get("prism_type",""))
  if result.get("points",-1)>old.points: return true
 return false

func prepare(m) -> void:
 old=m.melds[0].duplicate(true)
 groups=[]
 counts=[]
 # Include both decks and recoverable discarded cards: recovery powers must never
 # make an automatic clear remove a combo that could still grow.
 var pool: Array=m.hands[0]+m.hands[1]+m.stock+m.cpu_stock
 if pool.any(func(id):return m.specials.kind(id)==16):
  pool+=m.discarded.filter(m.specials.ordinary)
 var keys: Dictionary={}
 for id in pool:
  var data: Dictionary=m.card_data(id)
  var key:=str([m.base_ids([id])[0],data.cost,m.Traits.kind(id)==2,m.specials.kind(id) if m.specials.kind(id) in [6,7] else -1])
  if keys.has(key): counts[keys[key]]+=1
  else:
   keys[key]=groups.size()
   groups.append(id)
   counts.append(1)
 cursor=[]
 cursor.resize(groups.size())
 cursor.fill(0)
 searched=groups.is_empty()
 growable=false
 # A maximal collection often proves an evolution immediately (e.g. armies).
 var maximal: Array=pool.filter(func(id):return id!=m.JOKER)
 if candidate(m,maximal): growable=true; searched=true

func search_step(m,budget:=96) -> void:
 if searched: return
 var started:=Time.get_ticks_usec()
 for iteration in budget:
  if iteration>0 and Time.get_ticks_usec()-started>=1500: return
  var digit:=0
  while digit<cursor.size() and cursor[digit]==counts[digit]:
   cursor[digit]=0
   digit+=1
  if digit==cursor.size(): searched=true; return
  cursor[digit]+=1
  var extra: Array=[]
  for i in cursor.size():
   for copy in cursor[i]: extra.append(groups[i])
  if candidate(m,extra): growable=true; searched=true; return

func begin(g,m) -> void:
 active=true
 age=0
 for i in old.ids.size():
  var viewport:=SubViewport.new()
  viewport.size=Vector2i(173,233)
  viewport.disable_3d=true
  viewport.transparent_bg=true
  viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
  var face=Face.new()
  face.game=g
  face.meld=m
  face.card_id=old.ids[i]
  face.face_size=Vector2(145,205)
  viewport.add_child(face)
  g.card_finish.add_child(viewport)
  nodes.append(viewport)
  pictures.append({"texture":viewport.get_texture(),"center":m.center_card(i,old.ids.size()),"seed":i})
 g.audio.play("BL_cardFan2",-20)
 m.selected.clear()
 m.dragging=false
 m.hint_signature=""

func tick(g,m,delta: float) -> bool:
 if active:
  age+=delta
  if age>=DURATION:
   m.discarded.append_array(m.melds[0].ids)
   m.melds.clear()
   m.flights.clear()
   m.target=-1
   m.extension_chain=0
   m.hint_signature=""
   m.cpu_wait=maxf(m.cpu_wait,1.1)
   m.message="Combo complete. Table cleared for a new combo."
   reset()
  return true
 if m.melds.is_empty():
  if signature!=0: reset()
  return false
 var next_signature:=hash([m.melds,m.hands,m.stock,m.cpu_stock,m.discarded,m.support.slots,m.run.stage])
 if next_signature!=signature:
  signature=next_signature
  prepare(m)
 search_step(m)
 if searched and not growable:
  begin(g,m)
  return true
 return false

func draw(g) -> void:
 if not active: return
 var progress:=smoothstep(0.18,1.4,age)
 for picture in pictures:
  var rect:=Rect2(picture.center-Vector2(86.5,116.5),Vector2(173,233))
  for y in 18:
   for x in 12:
    var uv:=Vector2(x/12.0,y/18.0)
    var corners:=PackedVector2Array([uv,uv+Vector2(1/12.0,0),uv+Vector2(1/12.0,1/18.0),uv+Vector2(0,1/18.0)])
    var values:=PackedFloat32Array()
    for point in corners: values.append(Pack.field(point+Vector2(picture.seed*0.37,0)))
    var polygon:=Pack.remaining_polygon(corners,values,lerpf(-0.1,1.1,progress))
    if polygon.size()<3: continue
    var positions:=PackedVector2Array()
    for point in polygon: positions.append(rect.position+point*rect.size)
    g.draw_polygon(positions,PackedColorArray([Color.WHITE]),polygon,picture.texture)
    var edge:=PackedVector2Array()
    var cutoff:=lerpf(-0.1,1.1,progress)
    for i in 4:
     var next: int=(i+1)%4
     if (values[i]>=cutoff)!=(values[next]>=cutoff):
      var point:=corners[i].lerp(corners[next],(cutoff-values[i])/(values[next]-values[i]))
      edge.append(rect.position+point*rect.size)
    if edge.size()>=2:
     g.draw_line(edge[0],edge[1],Color(0.5,0.95,0.9,0.4),3)
     g.draw_line(edge[0],edge[1],Color("fff2d6"),1)
  var burst:=maxf(0,age-0.2)
  if burst<=0: continue
  for i in mini(24,maxi(3,180/maxi(1,pictures.size()))):
   var seed:=Vector2(i+picture.seed*29,71)
   var origin:=rect.position+Vector2(Pack.hash_at(seed),Pack.hash_at(seed+Vector2(3,7)))*rect.size
   var point:=origin+Vector2.from_angle(Pack.hash_at(seed+Vector2(8,3))*TAU)*burst*90+Vector2(0,-burst*60)
   var color:=Color("fff0cd") if i%3 else Color("8ee8df")
   color.a=clampf(1-burst/1.6,0,1)
   g.draw_set_transform(point,burst*(i%5+1))
   g.draw_rect(Rect2(-Vector2.ONE*2,Vector2(4,4+3*sin(burst*7+i))),color)
   g.draw_set_transform(Vector2.ZERO)
 if age<0.42: return
 var arrival:=clampf((age-0.42)/0.38,0,1)
 var fade:=1.0-smoothstep(2.35,DURATION,age)
 var pop:=1.0+2.7*pow(arrival-1.0,3)+1.7*pow(arrival-1.0,2)
 var center:=Vector2(835,413)+Vector2(0,22*pow(1-arrival,2))
 g.draw_set_transform(center,0,Vector2.ONE*lerpf(0.82,1.0,pop))
 var box:=Rect2(-285,-70,570,140)
 for ring in range(9,0,-1):
  g.draw_rect(box.grow(ring*2),Color(0.36,0.92,0.82,0.015*fade*arrival),false,2)
 var style:=StyleBoxFlat.new()
 style.bg_color=Color(0.035,0.095,0.095,0.95*fade)
 style.border_color=Color(0.98,0.82,0.42,fade)
 style.set_border_width_all(2)
 style.set_corner_radius_all(13)
 style.shadow_color=Color(0,0,0,0.55*fade)
 style.shadow_size=12
 style.shadow_offset=Vector2(0,7)
 g.draw_style_box(style,box)
 for side in [-1,1]:
  g.draw_line(Vector2(side*257,-49),Vector2(side*213,-49),Color(0.5,1,0.91,fade),3)
  g.draw_line(Vector2(side*257,49),Vector2(side*213,49),Color(0.5,1,0.91,fade),3)
 var title: String="COMBO COMPLETE"
 var width: float=g.font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,38).x
 g.label_at(Vector2(-width/2,-3),title,38,Color(1,0.88,0.58,fade))
 var detail: String="THE NEXT PLAY STARTS A NEW COMBO"
 width=g.font.get_string_size(detail,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
 g.label_at(Vector2(-width/2,32),detail,18,Color(0.65,0.95,0.87,fade))
 var shine:=sin(clampf((age-0.55)/0.65,0,1)*PI)
 g.draw_line(Vector2(-170,47),Vector2(170,47),Color(1,0.95,0.75,shine*fade),2)
 g.draw_set_transform(Vector2.ZERO)
