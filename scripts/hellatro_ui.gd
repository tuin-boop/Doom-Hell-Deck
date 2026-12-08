extends RefCounted
static var panel_styles={}
static func panel(g, rect: Rect2, color := Color("1c3034"), border := Color("51686a")) -> void:
 var key=color.to_html(true)+border.to_html(true)
 var style: StyleBoxFlat=panel_styles.get(key)
 if style==null:
  style=StyleBoxFlat.new();style.bg_color=color;style.border_color=border
  style.set_border_width_all(2);style.set_corner_radius_all(12)
  style.shadow_color=Color(0,0,0,0.55);style.shadow_size=5;style.shadow_offset=Vector2(0,5)
  if panel_styles.size()<256:panel_styles[key]=style
 g.draw_style_box(style,rect)
 g.draw_line(rect.position+Vector2(12,5),rect.position+Vector2(rect.size.x-12,5),Color(1,1,1,0.14),2)
 if rect.size.x>160 and rect.size.y>70:
  var sweep: float=fposmod(g.clock*32+rect.position.y,rect.size.x-30)
  g.draw_line(rect.position+Vector2(15+sweep,2),rect.position+Vector2(minf(rect.size.x-12,40+sweep),2),Color(border.lightened(0.3),0.7),2)
static func text(g, pos: Vector2, value: String, size: int, color: Color) -> void:
 value=preload("res://scripts/monster_families.gd").display_text(value)
 if size<28:
  if color.get_luminance()>0.25:g.draw_string_outline(g.font,pos,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,3,Color("0a171a"))
  g.draw_string(g.font,pos,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
  return
 var x: float=pos.x
 for i in value.length():
  var letter:=value.substr(i,1)
  var origin:=Vector2(x,pos.y+sin(g.clock*1.8+i*0.38)*(0.85 if size>=28 else 0.0))
  var tint:=color.lightened(0.07*maxf(0,sin(g.clock*1.4+i*0.25))) if size>=28 else color
  if color.get_luminance()>0.25:
   g.draw_string_outline(g.font,origin,letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size,3,Color("0a171a"))
  g.draw_string(g.font,origin,letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)
  x+=g.font.get_string_size(letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
static func sidebar_details_visible(m) -> bool:
 return m.support.player_drawer_open and m.support.drawer[0]>=0.98
static func sidebar_offset(m) -> float:
 var progress: float=m.support.drawer[0]
 # A short overshoot settles the panel against the left edge.
 var t: float=progress-1.0
 var eased: float=1.0+2.4*t*t*t+1.4*t*t
 return -310.0*(1.0-eased)
static func sidebar(g,m) -> void:
 panel(g,Rect2(18,25,272,291),Color("222e34"),Color("627c85"))
 text(g,Vector2(45,60),"ROUND SCORE",24,Color("edf1e9"))
 var values: Array=m.effects.round_values(m)
 for owner in 2:
  var y:=78+owner*110
  var accent:=Color("55bed4") if owner==0 else Color("ef746b")
  var kick: float=g.game_feel.impact(m,owner)
  var score_center:=Vector2(154,y+49)
  var score_transform:=Transform2D(0,Vector2.ONE*(1+kick*0.035),0,score_center+Vector2(0,-kick*2))
  g.draw_set_transform_matrix(score_transform*Transform2D(0,-score_center))
  panel(g,Rect2(34,y,240,98),Color("204651") if owner==0 else Color("4a2b39"),accent.darkened(0.15))
  g.game_feel.score_fire(g,m,Rect2(34,y,240,98),owner)
  text(g,Vector2(48,y+27),("YOUR AI" if m.autoplay.enabled else "YOU") if owner==0 else m.cpu_mugshot.display_name(m),21,accent if owner==0 else m.cpu_mugshot.name_color(m))
  text(g,Vector2(48,y+71),str(roundi(values[owner])),50,Color("fff8e8"))
  var share: float=m.effects.bar_share(values,owner)
  g.draw_rect(Rect2(43,y+84,222,6),Color("24363b"))
  g.draw_rect(Rect2(43,y+84,222*share,6),accent)
  g.draw_set_transform(Vector2.ZERO)
 utility(g,m)
 if m.support.drawer[0]<0.01: return
 var offset:=Vector2(sidebar_offset(m),0)
 g.draw_set_transform(offset)
 panel(g,Rect2(18,355,272,560),Color("2b303b"),Color("9d84e2"))
 text(g,Vector2(43,387),"RUN DETAILS",24,Color("e3d8ff"))
 panel(g,Rect2(34,403,240,92),Color("3c3059"),Color("ac82cf"))
 text(g,Vector2(48,434),"ROUNDS WON",20,Color("b7ccca"))
 text(g,Vector2(48,478),"%d : %d" % m.rounds,38,Color("ffcf72"))
 for col in 2:
  var x:=34+col*124
  panel(g,Rect2(x,513,116,87),Color("584223") if col==0 else Color("24505b"),Color("d6af64") if col==0 else Color("6cb4c7"))
  text(g,Vector2(x+12,542),"STAGE" if col==0 else "ROUND",20,Color("b7ccca"))
  text(g,Vector2(x+12,583),str(m.run.stage) if col==0 else "%d / 5" % m.round_number,32,Color("ffcf72"))
 panel(g,Rect2(34,615,240,106),Color("2d353e"),Color("687e94"))
 text(g,Vector2(44,637),"RUN  %d" % m.run.score(m),23,Color("ffcf72"))
 text(g,Vector2(44,670),"BEST  %d" % maxi(m.profile.best_run,m.run.score(m)),22,Color("a9c8bc"))
 text(g,Vector2(46,704),("FINAL PLAY" if m.turns[m.side]==9 else "TURN %d / 10" % mini(10,m.turns[m.side]+1))+" / %d CARDS" % m.hands[m.side].size(),19,Color("ffd16c") if m.turns[m.side]==9 else Color("f0ede0"))
 g.draw_set_transform(Vector2.ZERO)
 load("res://scripts/last_combo.gd").draw(g,m,offset)
 if sidebar_details_visible(m):
  action_button(g,Rect2(35,802,238,42),"RUN INFO",Color("d7524c"))
  action_button(g,Rect2(35,860,114,42),"OPTIONS",Color("d58c25"))
  action_button(g,Rect2(159,860,114,42),"COIN SHOP",Color("b47137"))
 else:
  # Buttons travel with the panel; they become interactive once settled.
  for i in 2:
   var rect:=Rect2(Vector2(35,802+i*58)+offset,Vector2(238,42))
   panel(g,rect,Color("d7524c") if i==0 else Color("d58c25"),Color("dcae85"))
   text(g,rect.position+Vector2(50,29),"RUN INFO" if i==0 else "OPTIONS",24,Color("fff6df"))
static func utility(g,m) -> void:
 preload("res://scripts/deck_stack.gd").draw(g,m)
 for i in 2:
  var index: int=m.modifier if i==0 else m.relic
  if index<0: continue
  var data: Dictionary=m.MODIFIERS[index] if i==0 else m.RELICS[index]
  var box:=Rect2(34,590+i*145,240,131)
  var tint:=Color("f6b765") if i==0 else Color("73d9df")
  panel(g,box,Color("343024") if i==0 else Color("203b41"),tint.darkened(0.3))
  if i==1: g.card_finish.effect(g,box.grow(-5),9,0.25)
  text(g,box.position+Vector2(12,24),"ROUND BONUS" if i==0 else "ROUND RELIC",16,tint)
  wrap_text(g,data.name,box.position+Vector2(12,49),216,21,Color("fff3df"))
  wrap_text(g,data.rule,box.position+Vector2(12,76),216,17,Color("e5eae3"))
  g.ui_help.offer(box,data.name,data.rule)
 text(g,Vector2(48,899),"HOLD SPACE / RUN DETAILS",16,Color("b5cbbb"))
static func wrap_text(g, value: String, pos: Vector2, width: float, size: int, color: Color) -> void:
 value=preload("res://scripts/monster_families.gd").display_text(value)
 var rows=preload("res://scripts/text_layout_cache.gd").lines(g.font,value,width,size)
 for row in rows.size():text(g,pos+Vector2(0,row*(size+6)),rows[row],size,color)
static func action_button(g, rect: Rect2, label: String, color: Color, selected := false, enabled := true, attention := false) -> void:
 var back_sound: bool=label.begins_with("BACK") or label.contains("CANCEL") or label.contains("MAIN MENU") or label.contains("KEEP PLAYING") or label.contains("CLOSE") or label.contains("CHOOSE ANOTHER")
 g.button_sound_regions.append({"rect":rect,"enabled":enabled and not g.busy,"sound":"BL_cancel" if back_sound else "BL_button"})
 var hover: bool = enabled and not g.busy and rect.has_point(g.get_global_mouse_position())
 var pulse: float = 0.5+0.5*sin(g.clock*2.6)
 var fill := color if enabled else color.lerp(Color("27343b"),0.8)
 if hover: fill=fill.lightened(0.12)
 if attention and enabled:
  for ring in range(3,0,-1): g.draw_rect(rect.grow(ring*2),Color(color,(0.025+pulse*0.025)*(4-ring)),false,2)
 var base := StyleBoxFlat.new()
 base.bg_color=fill.darkened(0.44)
 base.set_corner_radius_all(9)
 base.shadow_color=Color(0,0,0,0.65)
 base.shadow_offset=Vector2(0,5)
 base.shadow_size=3
 g.draw_style_box(base,Rect2(rect.position+Vector2(0,5),rect.size))
 var face := StyleBoxFlat.new()
 face.bg_color=fill
 face.set_corner_radius_all(9)
 face.border_color=fill.lightened(0.2)
 face.border_width_top=2
 g.draw_style_box(face,rect)
 g.draw_line(rect.position+Vector2(9,5),rect.position+Vector2(rect.size.x-9,5),Color(1,1,1,0.14),2)
 if selected:
  g.draw_rect(Rect2(rect.position+Vector2(9,12),Vector2(4,rect.size.y-24)),Color("fff3b1"))
 var size: int = g.readable_size(21)
 while size>16 and g.font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>rect.size.x-28: size-=1
 var wiggle: float = sin(g.clock*2.0+rect.position.y*0.02)*(0.016 if hover else 0.008 if attention or selected else 0.005 if enabled else 0.0)
 var bob: float = sin(g.clock*2.0+rect.position.y*0.02)*(1.0 if attention or hover else 0.0)
 g.draw_set_transform(rect.get_center()+Vector2(0,bob),wiggle)
 var origin := Vector2(-g.font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2,size*0.3)
 g.draw_string_outline(g.font,origin+Vector2(0,2),label,HORIZONTAL_ALIGNMENT_LEFT,-1,size,2,fill.darkened(0.5))
 g.draw_string(g.font,origin,label,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("fff6df") if enabled else Color("8e9999"))
 g.draw_set_transform(Vector2.ZERO)
 var help: String=g.ui_help.button_help(label)
 var reason: String=g.ui_help.disabled_reason(label) if not enabled else ""
 if not reason.is_empty(): help+=("\n\n" if not help.is_empty() else "")+reason
 if not help.is_empty(): g.ui_help.offer(rect,label,help)

static func family_color(family: String) -> Color:
 return Color({"set":"df7754","pairs":"cf739e","type":"49bac7","run":"9d84e2","rainbow":"e6bd5a","team":"72bd85"}.get(family,"75b9ba"))
static func combo_reward(g,m,box: Rect2,family: String,amount: int) -> void:
 var tint:=family_color(family)
 var hover: bool=box.has_point(g.get_global_mouse_position())
 panel(g,box,tint.darkened(0.70 if hover else 0.78),tint)
 g.card_finish.effect(g,box.grow(-5),9,0.3)
 var header:=Rect2(box.position+Vector2(12,14),Vector2(box.size.x-24,64))
 panel(g,header,tint.darkened(0.35),tint.lightened(0.2))
 wrap_text(g,m.FAMILY_NAMES[family],header.position+Vector2(14,30),header.size.x-28,24,Color("fff2dc"))
 var center:=box.get_center()-Vector2(0,30)
 var symbol_size:=Vector2(43,62)
 var count:=3
 for i in count:
  var x: float=(i-1)*47
  var y:=sin(g.clock*1.8+i*0.8)*5
  var card:=Rect2(center+Vector2(x-21,y-28),symbol_size)
  panel(g,card,tint.darkened(0.45),tint.lightened(0.3))
  var symbol: String=str(i+1) if family=="run" else "=" if family in ["set","pairs"] else "+" if family=="team" else "*"
  text(g,card.position+Vector2(13,39),symbol,29,Color.from_hsv(fposmod(g.clock*0.1+i*0.23,1),0.55,1) if family=="rainbow" else Color("fff2dc"))
 var gain:= "+%d" % amount
 text(g,Vector2(box.get_center().x-g.font.get_string_size(gain,HORIZONTAL_ALIGNMENT_LEFT,-1,52).x/2,box.end.y-135),gain,52,tint.lightened(0.25))
 text(g,box.position+Vector2(22,box.size.y-99),"PER MATCHING PLAY",19,Color("ebeedb"))
 action_button(g,Rect2(box.position+Vector2(16,box.size.y-70),Vector2(box.size.x-32,49)),"CHOOSE UPGRADE",tint.darkened(0.15),false,true,hover)
