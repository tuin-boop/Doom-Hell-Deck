extends RefCounted
const UI=preload("res://scripts/hellatro_ui.gd")
const BACK=Rect2(110,830,245,52)
const TABS=[Rect2(110,185,300,48),Rect2(425,185,300,48)]
var return_modal: String="home"
var tab:=0
var page:=0
var bought_at:=-99.0
var bought_name:=""
var message:=""
var visible_count:=2

func open(g)->void:
 g.hell_meld.run.save_run(g.hell_meld)
 g.hell_meld.profile.ensure_loaded()
 g.hell_meld.profile.save()
 return_modal=g.modal
 g.modal="unlock_shop"
 tab=0
 page=0
 visible_count=mini(4,items(g.hell_meld.profile).size())
 message=""
 g.ui_help.reset()

func items(profile)->Array:
 if tab==0: return [{"kind":"joker","id":57,"name":"HELMET","price":5},{"kind":"joker","id":290,"name":"TERMINATOR","price":10}]
 var result:=[]
 for entry in profile.entries:
  result.append({"kind":"back","id":entry.id,"name":entry.name,"price":0 if entry.id=="hellatro" else {"win":4,"rest":3,"extensions":4,"families":5,"stage2":6,"stage4":10}.get(entry.unlock,5)})
 return result

func owned(profile,item: Dictionary)->bool:
 if item.kind=="skin": return item.id in profile.purchased_skins
 return item.id in profile.purchased_jokers if item.kind=="joker" else item.id in profile.unlocked

func buy(profile,item: Dictionary)->bool:
 profile.ensure_loaded()
 if owned(profile,item) or profile.coins<item.price: return false
 profile.coins-=item.price
 if item.kind=="joker": profile.purchased_jokers.append(item.id)
 elif item.kind=="skin": profile.purchased_skins.append(item.id)
 else: profile.unlocked.append(item.id)
 profile.save()
 return true

func box(index: int)->Rect2: return Rect2((1440-(visible_count*310-20))/2+index*310,260,290,530)
func action(index: int)->Rect2: return Rect2(box(index).position.x+15,724,260,46)

func draw(g)->void:
 var m=g.hell_meld
 var profile=m.profile
 profile.ensure_loaded()
 g.draw_menu_backdrop()
 g.menu_frame(Rect2(75,35,1290,870))
 g.label_at(Vector2(110,93),"THE VAULT / PERMANENT UNLOCKS",32,Color("ffd382"))
 g.label_at(Vector2(1110,94),"%d COINS"%profile.coins,29,Color("ffdf7b"))
 g.label_at(Vector2(110,133),"Earn 1 coin per 1,000 run points. Coins carry across runs; purchases stay unlocked.",20,g.INK)
 var remaining: int=1000-profile.coin_points%1000
 g.label_at(Vector2(110,163),"NEXT COIN IN %d POINTS  /  CHIPS ARE FOR YOUR CURRENT RUN"%remaining,16,Color("a8cec0"))
 for i in 2: UI.action_button(g,TABS[i],["JOKERS & SKINS","CARD BACKS"][i]+(" *" if tab==i else ""),Color("68508e") if i==0 else Color("367b79"))
 var entries:=items(profile)
 visible_count=mini(4,entries.size()-page*4)
 for local_index in mini(4,entries.size()-page*4):
  var item: Dictionary=entries[page*4+local_index]
  var rect:=box(local_index)
  var is_owned:=owned(profile,item)
  UI.panel(g,rect,Color("1b3035"),Color("d4ad63") if is_owned else Color("638d91"))
  if item.kind!="back":
   m.support.skin_preview=item.id if item.kind=="skin" and not is_owned else -1
   m.support.card(g,m,item.id,Rect2(rect.position+Vector2(45,28),Vector2(200,284)),-1,false)
   m.support.skin_preview=-1
   UI.wrap_text(g,m.support.DATA[item.id][2],rect.position+Vector2(18,344),254,18,g.INK)
   if is_owned: g.label_at(rect.position+Vector2(18,324),("ANIMATED SKIN EQUIPPED" if profile.skin_enabled(item.id) else "ORIGINAL ART EQUIPPED") if item.id==290 else "UNLOCKED FOR FUTURE PACKS",14,Color("9de0c6"))
   elif item.kind=="skin": g.label_at(rect.position+Vector2(18,324),"ANIMATION PREVIEW / NOT EQUIPPED",14,Color("ffdf7b"))
   else: g.label_at(rect.position+Vector2(18,324),"ORIGINAL ART / ANIMATION LOCKED" if item.id==290 else "PERMANENT JOKER UNLOCK",14,Color("ffdf7b"))
  else:
   profile.draw_back(g,Rect2(rect.position+Vector2(45,28),Vector2(200,284)),item.id)
   UI.wrap_text(g,item.name,rect.position+Vector2(18,345),254,22,Color("ffe0a2"))
   UI.wrap_text(g,"Owned" if is_owned else "Buy once, then equip this card back whenever you like.",rect.position+Vector2(18,389),254,18,g.INK)
  var label: String=(("REMOVE SKIN" if profile.skin_enabled(item.id) else "EQUIP SKIN") if item.id==290 else "UNLOCKED") if is_owned and item.kind!="back" else "EQUIPPED" if is_owned and profile.selected==item.id else "EQUIP" if is_owned else "UNLOCK / %d COINS"%item.price
  var enabled: bool=(is_owned and (item.id==290 if item.kind!="back" else profile.selected!=item.id)) or (not is_owned and profile.coins>=item.price)
  UI.action_button(g,action(local_index),label,Color("397e72") if is_owned else Color("b47137"),false,enabled)
  g.ui_help.offer(action(local_index),item.name,"Permanently unlock this Joker for both players' future packs and shops." if item.kind=="joker" else "Buy this card back permanently, then select Equip to use it." if not is_owned else "Equip this owned card back.")
  if item.kind=="skin": g.ui_help.offer(action(local_index),item.name,"Permanently unlock Party Mastermind's animated confetti skin. The existing Joker and its ability stay the same.")
  if is_owned and item.id==290: g.ui_help.offer(action(local_index),item.name,"Switch between the animated skin and original artwork. Your unlock, scoring ability and upgrades stay the same.")
  elif is_owned and item.kind!="back": g.ui_help.offer(action(local_index),item.name,"Already unlocked for both players' future packs and shops.")
  if not enabled and not is_owned: g.ui_help.offer(action(local_index),item.name,"You need %d more coins to unlock this."%(item.price-profile.coins))
 UI.action_button(g,BACK,"BACK TO GAME" if return_modal=="hell_meld" else "BACK TO MENU",Color("376e86"))
 if tab==1 and entries.size()>4:
  UI.action_button(g,Rect2(775,830,245,52),"PREVIOUS",Color("655282"))
  UI.action_button(g,Rect2(1040,830,245,52),"NEXT",Color("655282"))
  g.label_at(Vector2(415,864),"PAGE %d / %d"%[page+1,ceili(entries.size()/4.0)],19,g.INK)
 if g.clock-bought_at<1.6:
  g.game_feel.stamp(g,"UNLOCKED",Vector2(1160,170),g.clock-bought_at,Color.RED,260)
 if message!="": g.label_at(Vector2(110,814),message,17,Color("ffe29a"))

func handle(g,event: InputEvent)->void:
 if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
  g.modal=return_modal
  return
 if not(event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT): return
 var point: Vector2=event.position
 if BACK.has_point(point): g.modal=return_modal; return
 for i in 2:
  if TABS[i].has_point(point): tab=i; page=0; message=""; return
 var profile=g.hell_meld.profile
 var entries:=items(profile)
 visible_count=mini(4,entries.size()-page*4)
 if tab==1:
  if Rect2(775,830,245,52).has_point(point): page=posmod(page-1,ceili(entries.size()/4.0)); return
  if Rect2(1040,830,245,52).has_point(point): page=(page+1)%ceili(entries.size()/4.0); return
 for i in mini(4,entries.size()-page*4):
  if not action(i).has_point(point): continue
  var item: Dictionary=entries[page*4+i]
  if owned(profile,item):
   if item.kind!="back" and item.id==290: profile.set_skin_enabled(item.id,not profile.skin_enabled(item.id)); g.audio.play("BL_cardSlide1",-18)
   if item.kind=="back": profile.selected=item.id; profile.save(); g.audio.play("BL_cardSlide1",-18)
   return
  if buy(profile,item):
   bought_at=g.clock
   bought_name=item.name
   message=item.name+" permanently unlocked."
   g.audio.play("BL_gold_seal",-18)
  return
