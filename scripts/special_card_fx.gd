extends RefCounted
const S = preload("res://scripts/special_cards.gd")
static func draw(g,id: int,r: Rect2,time: float) -> void:
 if not S.is_card(id): return
 var k:=S.kind(id)
 var ink:=S.tint(id)
 var a:=r.grow(-5)
 var c:=a.get_center()
 background(g,k,a,time)
 if k==0: g.card_finish.effect(g,a,5,0.85)
 if k in [1,2,7,27,29]:
  g.card_finish.surface(g,a,{1:0,2:1,7:2,27:0,29:3}[k],0.6)
 # Each effect has a distinct moving motif, rendered below the monster and text.
 match k:
  0: # Rising embers.
   for i in 11:
    var p:=a.position+Vector2(fposmod(i*0.618,1)*a.size.x,(1-fposmod(time*0.24+i*0.31,1))*a.size.y)
    g.draw_circle(p,1.5+i%3,Color(ink,0.25+0.3*sin(time+i)*sin(time+i)))
  1,27: # Metallic foil and forge plates.
   for i in 9:
    var y:=a.position.y+fposmod(time*22+i*31,a.size.y)
    g.draw_line(Vector2(a.position.x,y),Vector2(a.end.x,y),Color(ink,0.12+0.15*maxf(0,sin(time+i))),3 if k==1 else 7)
  2: # Crystal facets.
   for i in 9:
    var p:=a.position+Vector2(fposmod(i*0.618,1),fposmod(i*0.37,1))*a.size
    var d:=Vector2(5,8)*(0.7+0.3*sin(time*2+i))
    g.draw_colored_polygon(PackedVector2Array([p-Vector2(0,d.y),p+Vector2(d.x,0),p+Vector2(0,d.y),p-Vector2(d.x,0)]),Color(ink,0.3))
  3: # Short electric arcs.
   for edge in 2:
    var points:=PackedVector2Array()
    for i in 12:
     points.append(a.position+Vector2((edge+sin(i*8+floorf(time*12))*0.035)*a.size.x,i/11.0*a.size.y))
    g.draw_polyline(points,Color(ink,0.8),1.4)
  4: # Ascending steps.
   for i in 8:
    var y:=a.end.y-fposmod(time*35+i*26,a.size.y)
    g.draw_line(Vector2(a.position.x+5,y),Vector2(a.position.x+18,y-9),Color(ink,0.6),2)
    g.draw_line(Vector2(a.end.x-18,y),Vector2(a.end.x-5,y-9),Color(ink,0.6),2)
  5,26: # Chains and pack bonds.
   for i in 8:
    var y:=a.position.y+fposmod(time*18+i*28,a.size.y)
    for side in [a.position.x+7,a.end.x-7]:
     g.draw_arc(Vector2(side,y),5,0,TAU,12,Color(ink,0.5),1.5)
  6,7: # Liquid dual-colour / rainbow foil.
   for i in 8:
    var y:=a.position.y+fposmod(time*20+i*29,a.size.y)
    var color:=Color.from_hsv(fposmod(i/8.0+time*0.09,1),0.65,1) if k==7 else ink if i%2==0 else Color("ffc877")
    var points:=PackedVector2Array()
    for step in 15: points.append(Vector2(a.position.x+step/14.0*a.size.x,y+sin(step*0.55+time)*4))
    g.draw_polyline(points,Color(color,0.23),4)
  8,24: # Echo silhouettes and drifting ghosts.
   for i in 5:
    var p:=a.position+Vector2(fposmod(i*0.38+sin(time+i)*0.06,1),fposmod(i*0.29-time*0.04,1))*a.size
    g.draw_arc(p,8+i%3,PI,TAU,14,Color(ink,0.35),2)
    g.draw_line(p+Vector2(-8,0),p+Vector2(-6,11),Color(ink,0.25),2)
    g.draw_line(p+Vector2(8,0),p+Vector2(6,11),Color(ink,0.25),2)
  9: # Growing branches.
   for side in [-1,1]:
    var x: float=c.x+side*a.size.x*0.42
    g.draw_line(Vector2(x,a.end.y),Vector2(x,a.position.y+15),Color(ink,0.4),2)
    for i in 6:
     var p:=Vector2(x,a.end.y-20-i*24)
     g.draw_line(p,p+Vector2(-side*(8+sin(time+i)*2),-9),Color(ink,0.65),2)
  10: # Clockwork.
   g.draw_arc(c,25,0,TAU,32,Color(ink,0.35),2)
   g.draw_line(c,c+Vector2(cos(time),sin(time))*23,Color(ink,0.5),2)
  11,12: # Warning pulse / heartbeat.
   var points:=PackedVector2Array()
   for i in 21:
    var x: float=a.position.x+i/20.0*a.size.x
    var beat: float=sin(i*2.7-time*4)*pow(maxf(0,sin(i*0.7-time*2)),5)*14
    points.append(Vector2(x,c.y+beat))
   g.draw_polyline(points,Color(ink,0.4),2)
  13: # Opening sunburst.
   for i in 12:
    var v:=Vector2.from_angle(i*TAU/12+time*0.1)
    g.draw_line(c+v*18,c+v*55,Color(ink,0.18),2)
  14: # Finishing slashes.
   for i in 5:
    var y:=a.position.y+fposmod(time*50+i*43,a.size.y)
    g.draw_line(Vector2(a.position.x,y),Vector2(a.end.x,minf(a.end.y,y+25)),Color(ink,0.32),3)
  15: # Floating runes.
   for i in 8:
    var p:=a.position+Vector2(fposmod(i*0.618,1),fposmod(i*0.27-time*0.05,1))*a.size
    g.draw_line(p-Vector2(3,5),p+Vector2(3,5),Color(ink,0.6),1)
    g.draw_line(p+Vector2(3,-5),p-Vector2(3,5),Color(ink,0.6),1)
  16,21: # Gathering wisps / cleansing light.
   for i in 6:
    var radius: float=8+fposmod(time*12+i*11,55)
    g.draw_arc(c,radius,time+i,time+i+1.3,16,Color(ink,0.28*(1-radius/70)),3)
  17: # Rotating coins.
   for i in 6:
    var p:=a.position+Vector2(fposmod(i*0.618,1),fposmod(i*0.28-time*0.07,1))*a.size
    g.draw_arc(p,4,0,TAU,12,Color(ink,0.6),2)
  18: # Crossing exchange trails.
   for side in [-1,1]:
    var points:=PackedVector2Array()
    for i in 17: points.append(a.position+Vector2(i/16.0*a.size.x,a.size.y*0.5+side*sin(i/16.0*PI+time)*22))
    g.draw_polyline(points,Color(ink,0.35),2)
  19,29: # Fractured red cracks.
   for side in [a.position.x+8,a.end.x-8]:
    var points:=PackedVector2Array()
    for i in 10: points.append(Vector2(side+sin(i*3.7)*5,a.position.y+i/9.0*a.size.y))
    g.draw_polyline(points,Color(ink,0.55+sin(time*3)*0.12),2)
  20: # Shield outline.
   var v:=Vector2(a.size.x*0.34,a.size.y*0.22)
   g.draw_polyline(PackedVector2Array([c+Vector2(0,v.y),c+Vector2(-v.x,0),c-v,c+Vector2(v.x,-v.y),c+Vector2(v.x,0),c+Vector2(0,v.y)]),Color(ink,0.3+sin(time*2)*0.08),2)
  22: # Pulsing blood veins.
   for i in 4:
    var p:=Vector2(a.position.x+(i+0.5)*a.size.x/4,a.end.y)
    g.draw_polyline(PackedVector2Array([p,p+Vector2(-4,-a.size.y*0.3),p+Vector2(5,-a.size.y*0.6),p+Vector2(-2,-a.size.y)]),Color(ink,0.3+maxf(0,sin(time*4))*0.2),2)
  23: # Molten bubbles.
   for i in 7:
    var p:=a.position+Vector2(fposmod(i*0.618,1),1-fposmod(time*0.07+i*0.3,1))*a.size
    g.draw_circle(p,4+i%4,Color(ink,0.2))
  25: # Bounty reticle.
   g.draw_arc(c,29,time,time+TAU*0.85,28,Color(ink,0.35),2)
   for i in 4:
    var v:=Vector2.from_angle(i*PI/2)
    g.draw_line(c+v*24,c+v*37,Color(ink,0.4),2)
  28: # Sparkling constellation.
   for i in 11:
    var p:=a.position+Vector2(fposmod(i*0.618,1),fposmod(i*0.37,1))*a.size
    var alpha:=pow(maxf(0,sin(time*2+i*2.1)),4)
    g.draw_line(p-Vector2(4,0),p+Vector2(4,0),Color(ink,alpha),1)
    g.draw_line(p-Vector2(0,4),p+Vector2(0,4),Color(ink,alpha),1)
 g.draw_rect(r.grow(-2),Color("f1e8ce"),false,2)
 g.draw_rect(r.grow(-4),Color(ink,0.75),false,1)

# Printed, full-card patterns: saturated palettes with a gentle moving foil wash.
const PALETTES := [
 ["9c3f23","ed9454","632d20"],["ddb34e","fff0a4","a97a2f"],["58407e","9a7ac2","332954"],
 ["8dbed9","e6f6fc","4d8bac"],["5b4a84","9d87c1","3d315e"],["317d66","69b897","1d5146"],
 ["5d91a1","b8d5cf","385d73"],["b5a2d4","eee3f4","7f70a8"],["527281","8bb1bd","2a475a"],
 ["387452","83b879","23583c"],["c6ac79","f4e0b1","94734c"],["a93649","e77982","6e273c"],
 ["c45b85","efb1c5","853b67"],["eed69a","fff4d3","bd9b59"],["c57634","efb969","914823"],
 ["366b93","7cafc5","23445f"],["75b6a3","b7deca","467f72"],["b7933d","efcc70","795d2c"],
 ["75548c","b292c7","493966"],["72364c","b05d7c","412b3e"],["346e70","85b7b4","255052"],
 ["d6dfd9","fff9df","92b4b2"],["7c2b43","bd5369","4e2039"],["d27b29","fbc46a","955024"],
 ["5b527f","a49cc2","383754"],["ae8143","e2be7d","775439"],["3d807d","88b7b0","285353"],
 ["99aebb","dbe4e3","647e91"],["6e4d90","caa3db","3d315c"],["6b3d62","be708b","3b2a46"]]
const PATTERNS := [4,11,0,1,4,7,10,1,0,5,3,2,6,8,1,12,7,9,10,3,0,11,6,13,11,9,10,1,8,13]
static func clipped(g,points: PackedVector2Array,a: Rect2,color: Color) -> void:
 var outline:=PackedVector2Array([a.position,Vector2(a.end.x,a.position.y),a.end,Vector2(a.position.x,a.end.y)])
 for polygon in Geometry2D.intersect_polygons(points,outline):
  if polygon.size()>=3: g.draw_colored_polygon(polygon,color)
static func background(g,k: int,a: Rect2,time: float) -> void:
 var base:=Color(PALETTES[k][0])
 var light:=Color(PALETTES[k][1])
 var dark:=Color(PALETTES[k][2])
 g.draw_rect(a,base)
 var pattern: int=PATTERNS[k]
 var cell:=a.size/Vector2(6,9)
 if pattern==1:
  for stripe in range(-12,13):
   var x: float=a.position.x+stripe*cell.x*1.55
   var sheen: float=0.1*sin(time*0.7+stripe*0.8)
   var tint:=light.lerp(base,0.24+sheen)
   if k==7: tint=Color.from_hsv(fposmod(stripe*0.09+time*0.035,1),0.26,0.92)
   var w: float=cell.x*0.7
   clipped(g,PackedVector2Array([Vector2(x,a.position.y),Vector2(x+w,a.position.y),Vector2(x+a.size.y+w,a.end.y),Vector2(x+a.size.y,a.end.y)]),a,tint)
   clipped(g,PackedVector2Array([Vector2(x+w+2,a.position.y),Vector2(x+w+4,a.position.y),Vector2(x+a.size.y+w+4,a.end.y),Vector2(x+a.size.y+w+2,a.end.y)]),a,Color(light,0.38))
 elif pattern==13:
  for row in 12:
   var y: float=a.position.y+row/12.0*a.size.y
   var ribbon:=PackedVector2Array()
   for edge in 2:
    for step in 17:
     var t: float=(step if edge==0 else 16-step)/16.0
     var wave: float=sin(t*9+row*0.8+time*0.4)*cell.y*0.28
     ribbon.append(Vector2(a.position.x+t*a.size.x,y+wave+edge*cell.y*0.48))
   clipped(g,ribbon,a,light.lerp(base,0.4) if row%2==0 else dark.lerp(base,0.3))
 else:
  for row in 9:
   for col in 6:
    var box:=Rect2(a.position+Vector2(col,row)*cell,cell)
    var c:=box.get_center()
    var accent:=light if (col+row)%2==0 else dark
    var glow: float=0.09*sin(time*0.6+row*0.5+col*0.3)
    accent=accent.lerp(base,0.18+glow)
    match pattern:
     0: # Interlocking harlequin diamonds.
      g.draw_colored_polygon(PackedVector2Array([c-Vector2(0,cell.y/2),c+Vector2(cell.x/2,0),c+Vector2(0,cell.y/2),c-Vector2(cell.x/2,0)]),accent)
      g.draw_line(c-Vector2(0,cell.y*0.28),c+Vector2(cell.x*0.28,0),Color(light,0.35),1)
     2,4: # Woven zigzags / marching chevrons.
      var h: float=0.23 if pattern==4 else 0.4
      g.draw_colored_polygon(PackedVector2Array([box.position+Vector2(0,cell.y*0.2),box.position+Vector2(cell.x/2,cell.y*0.5),box.position+Vector2(cell.x,cell.y*0.2),box.position+Vector2(cell.x,cell.y*(0.2+h)),box.position+Vector2(cell.x/2,cell.y*(0.5+h)),box.position+Vector2(0,cell.y*(0.2+h))]),accent)
     3,12: # Graph paper / connected circuitry.
      g.draw_rect(box,Color(dark,0.55),false,1)
      if pattern==12:
       g.draw_polyline(PackedVector2Array([box.position+cell*0.2,Vector2(c.x,box.position.y+cell.y*0.2),c,Vector2(box.end.x, c.y)]),Color(light,0.7),1)
       g.draw_circle(c,cell.x*0.09,light)
      elif (col+row)%3==0: g.draw_rect(Rect2(c-Vector2(1,1),Vector2(2,2)),Color(light,0.8))
     5: # Botanical print.
      g.draw_line(box.position+cell*0.25,box.position+cell*0.75,dark,1)
      g.draw_colored_polygon(PackedVector2Array([box.position+cell*0.25,c-Vector2(0,cell.y*0.25),box.position+cell*0.75,c+Vector2(0,cell.y*0.25)]),accent)
     6: # Heart brocade.
      var radius: float=minf(cell.x,cell.y)*0.2
      g.draw_circle(c+Vector2(-radius*0.55,-radius*0.3),radius,accent)
      g.draw_circle(c+Vector2(radius*0.55,-radius*0.3),radius,accent)
      g.draw_colored_polygon(PackedVector2Array([c+Vector2(-radius*1.45,0),c+Vector2(radius*1.45,0),c+Vector2(0,radius*1.8)]),accent)
     7: # Overlapping scalloped scales.
      g.draw_arc(c+Vector2(0,-cell.y*0.15),cell.x*0.45,0,PI,14,accent,2)
      g.draw_arc(c+Vector2(0,-cell.y*0.15),cell.x*0.3,0,PI,12,Color(light,0.3),1)
     8: # Repeating star print.
      var points:=PackedVector2Array()
      for i in 8:
       var length: float=cell.x*(0.36 if i%2==0 else 0.11)
       points.append(c+Vector2.from_angle(i*PI/4-PI/2)*length)
      g.draw_colored_polygon(points,accent)
     9: # Coin / medallion paper.
      var radius: float=minf(cell.x,cell.y)*0.35
      g.draw_circle(c,radius,accent)
      g.draw_arc(c,radius*0.7,0,TAU,16,Color(base,0.8),1)
      g.draw_line(c-Vector2(0,radius*0.4),c+Vector2(0,radius*0.4),Color(light,0.6),1)
     10: # Checker weave.
      if (col+row)%2==0: g.draw_rect(box,accent)
      g.draw_rect(box.grow(-cell.x*0.2),Color(light,0.25),false,1)
     11: # Ornamental diamond and petal damask.
      g.draw_colored_polygon(PackedVector2Array([c-Vector2(0,cell.y*0.43),c+Vector2(cell.x*0.43,0),c+Vector2(0,cell.y*0.43),c-Vector2(cell.x*0.43,0)]),accent)
      for i in 4:
       var p:=c+Vector2.from_angle(i*PI/2)*cell.x*0.17
       g.draw_arc(p,cell.x*0.17,0,TAU,12,Color(base,0.8),1)
 # Subtle full-width foil light catches the print, without hiding the pattern.
 for row in 16:
  var shine: float=pow(maxf(0,sin(row*0.38-time*0.55)),9)*0.1
  g.draw_rect(Rect2(a.position+Vector2(0,row*a.size.y/16),Vector2(a.size.x,a.size.y/16+0.1)),Color(light,shine))
