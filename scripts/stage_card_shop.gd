extends RefCounted
const UI = preload("res://scripts/hellatro_ui.gd")
const S = preload("res://scripts/special_cards.gd")
const CONTINUE := Rect2(1040,866,285,48)
static func box(i: int) -> Rect2: return Rect2(125+(i%3)*405,180+int(i/3)*335,380,315)
static func buy_rect(i: int) -> Rect2: return Rect2(box(i).position+Vector2(12,263),Vector2(356,40))
static func draw(g,m) -> void:
 var store=m.specials
 g.draw_menu_backdrop()
 g.ui_help.reset()
 UI.panel(g,Rect2(75,45,1290,885),Color(0.04,0.08,0.12,0.92),Color("a98bdf"))
 UI.text(g,Vector2(115,93),"STAGE CLEARED / BUILD YOUR DECK",32,Color("ead5ff"))
 UI.text(g,Vector2(115,127),"Same six offers and prices for both players. Add up to two cards; keep them for the run.",20,Color("e7eee4"))
 UI.text(g,Vector2(115,155),"YOUR SUPPLY: %d / BOUGHT %d OF 2 / DECK %d" % [store.shop.supply[0],store.shop.bought[0].size(),store.decks[0].size()],20,Color("ffda83"))
 for i in store.shop.offers.size():
  var id: int=store.shop.offers[i]
  var r:=box(i)
  var tint:=S.tint(id)
  UI.panel(g,r,Color("182b32"),tint.darkened(0.25))
  var rise: float=10*(1-smoothstep(0,0.35,clampf(store.shop_age-i*0.05,0,1)))
  m.draw_card(g,id,r.position+Vector2(80,129+rise),Vector2(122,175))
  UI.wrap_text(g,S.label(id),r.position+Vector2(154,30),212,23,tint)
  UI.text(g,r.position+Vector2(154,57),S.TIERS[S.tier(id)],16,Color("c9d8e3"))
  var description: String=store.description(m,id)
  # The full rule is always available on hover, with a short visible introduction.
  var first: String=description.split(".")[0]+"."
  if S.kind(id)==24: first=description
  if S.kind(id)==28: first="Random +%d / +%d / +%d. Equal odds; rolls only when played." % [S.amount(id,2),S.amount(id,4),S.amount(id,8)]
  UI.wrap_text(g,first,r.position+Vector2(154,86),208,18,Color("edf0e9"))
  if store.shop.bought[1].has(i): UI.text(g,r.position+Vector2(14,246),"OPPONENT BOUGHT THIS TOO",14,Color("ffb38e"))
  var bought: bool=store.shop.bought[0].has(i)
  var enabled: bool=not bought and store.shop.bought[0].size()<2 and store.shop.supply[0]>=S.price(id)
  UI.action_button(g,buy_rect(i),"ADDED TO YOUR DECK" if bought else "BUY / %d SUPPLY" % S.price(id),tint.darkened(0.15),bought,enabled)
  g.ui_help.offer(r,S.label(id)+" "+m.card_data(id).name,description+" Added to your personal deck every round. Price %d Supply." % S.price(id))
 UI.text(g,Vector2(115,872),"OPPONENT: %d PURCHASES / %d SUPPLY LEFT" % [store.shop.bought[1].size(),store.shop.supply[1]],18,Color("ffb38e"))
 UI.text(g,Vector2(115,902),"12 Supply each per stage. Unspent Supply expires. Effects never change turn counts.",17,Color("b8cbd2"))
 UI.action_button(g,CONTINUE,"NEXT STAGE",Color("4d9db4"))
static func handle(g,m,event: InputEvent) -> void:
 if not (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT): return
 for i in m.specials.shop.offers.size():
  if buy_rect(i).has_point(event.position):
   if m.specials.purchase(m,0,i):
    g.audio.play("BL_card1",-12)
    m.run.save_run(m)
   else: g.audio.play("BL_cancel",-20)
   return
 if CONTINUE.has_point(event.position):
  g.audio.play("BL_cardSlide1",-12)
  m.specials.finish_shop(g,m)
