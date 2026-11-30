extends RefCounted
static func draw(g,m) -> void:
 if m.deck_art=="": return
 g.ui_help.reset()
 var t: float=clampf(m.deck_art_age/0.3,0,1)
 var enter: float=1.0+2.4*pow(t-1.0,3)+1.4*pow(t-1.0,2)
 var opacity: float=clampf(m.deck_art_age/0.15,0,1)
 g.draw_rect(Rect2(0,0,1440,940),Color(0.01,0.025,0.03,0.9*opacity))
 var entry: Dictionary=m.profile.entry_for(m.deck_art)
 var accent:=Color(entry.accent)
 var size:=Vector2(440,660)*lerpf(0.8,1.0,enter)
 var box:=Rect2(Vector2(720,465)-size/2,size)
 for ring in range(5,0,-1):
  g.draw_rect(box.grow(ring*4),Color(accent,0.035*opacity*(6-ring)),false,2)
 m.profile.draw_back(g,box,m.deck_art)
 m.centered_at(g,entry.name,Vector2(720,95),34,Color(1,0.96,0.85,opacity))
 m.centered_at(g,"CLICK OR ESC TO CLOSE",Vector2(720,850),19,Color(0.75,0.85,0.83,opacity))
