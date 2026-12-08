extends RefCounted
const Meld=preload("res://scripts/hell_meld.gd")
const UI=preload("res://scripts/hellatro_ui.gd")
const TOTAL:=10
const TUTORIAL:=Rect2(225,255,470,445)
const QUIZ:=Rect2(745,255,470,445)
const BACK:=Rect2(160,820,270,54)
const NEXT:=Rect2(1010,820,270,54)
const MAIN_MENU:=Rect2(450,820,270,54)
var rng:=RandomNumberGenerator.new()
var sandbox
var bank: Array=[]
var view: String="menu"
var age:=0.0
var question_age:=0.0
var ids: Array=[]
var options: Array=[]
var correct: String=""
var explanation: String=""
var chosen: int=-1
var number:=0
var score:=0
var previous: String=""
var response_age:=99.0

func open(g) -> void:
 if sandbox==null:
  sandbox=Meld.new()
  sandbox.support.pending=false
  sandbox.progression.active=false
  sandbox.run.enabled=false
  rng.randomize()
  build_bank()
 view="menu"
 age=0
 g.modal="learning"
 g.ui_help.reset()

func build_bank() -> void:
 bank.clear()
 var seen: Dictionary={}
 var recipes: Array=[]
 for id in sandbox.POOL: recipes.append([id,id]); recipes.append([id,id,id]); recipes.append([id,id,id,id])
 for page in sandbox.guide_pages():
  if page.ids.size()>=2 and page.ids.size()<=8: recipes.append(page.ids.duplicate())
 for recipe in recipes:
  if recipe.any(func(id):return id==sandbox.JOKER or sandbox.Traits.kind(id)>=0 or sandbox.specials.is_card(id)): continue
  var combo: Dictionary=sandbox.card_pattern(0,recipe,"")
  if combo.is_empty() or seen.has(combo.name): continue
  seen[combo.name]=true
  bank.append({"ids":recipe.duplicate(),"name":combo.name})

func shuffled(items: Array) -> Array:
 var result:=items.duplicate()
 for i in range(result.size()-1,0,-1):
  var other:=rng.randi_range(0,i)
  var entry=result[i]
  result[i]=result[other]
  result[other]=entry
 return result

func start_quiz(g) -> void:
 view="quiz"
 number=0
 score=0
 previous=""
 next_question()
 g.audio.play("BL_cardFan2",-20)

func next_question() -> void:
 number+=1
 chosen=-1
 response_age=99
 question_age=0
 var entry: Dictionary=bank[rng.randi_range(0,bank.size()-1)]
 for attempt in 8:
  if entry.name!=previous: break
  entry=bank[rng.randi_range(0,bank.size()-1)]
 ids=shuffled(entry.ids)
 if rng.randf()<0.22:
  ids=[]
  for i in rng.randi_range(3,6): ids.append(sandbox.POOL[rng.randi_range(0,sandbox.POOL.size()-1)])
 var combo: Dictionary=sandbox.card_pattern(0,ids,"")
 correct=combo.get("name","NO COMBO")
 previous=correct
 explanation=explain(combo)
 var distractors: Array=["NO COMBO"]
 for item in bank:
  if item.name!=correct and not distractors.has(item.name): distractors.append(item.name)
 distractors.erase(correct)
 distractors=shuffled(distractors)
 options=shuffled([correct]+distractors.slice(0,3))

func explain(combo: Dictionary) -> String:
 if combo.is_empty(): return "These cards don't make a combo together. A combo has to use every card shown."
 var facts:=hand_facts(ids)
 var parts: Array[String]=[]
 match str(combo.kind):
  "set":
   if facts.monsters.size()==1: parts.append(monster_phrase(facts.monsters.keys()[0],ids.size()))
   else: parts.append("%d different monsters, all rank %d"%[ids.size(),facts.ranks[0]])
  "type","rainbow":
   for type in facts.types: parts.append(type_phrase(type,facts.types[type]))
  "run": parts.append("Ranks "+natural_list(facts.ranks.map(func(rank):return str(rank))))
  _:
   for monster in facts.monsters: parts.append(monster_phrase(monster,facts.monsters[monster]))
 var summary:=natural_list(parts)
 return summary.left(1).to_upper()+summary.substr(1)+". That's "+str(combo.name).capitalize()+", worth %d base points."%combo.points+(" Named Teams follow their recipe; families may differ." if combo.kind=="team" else "")

func hand_facts(cards: Array) -> Dictionary:
 var result: Dictionary={"monsters":{},"types":{},"ranks":[]}
 for id in cards:
  var card: Dictionary=sandbox.card_data(id)
  result.monsters[card.name]=int(result.monsters.get(card.name,0))+1
  result.types[card.type]=int(result.types.get(card.type,0))+1
  result.ranks.append(card.cost)
 result.ranks.sort()
 return result

func natural_list(items: Array) -> String:
 var words: Array[String]=[]
 for item in items: words.append(str(item))
 if words.size()<2: return "" if words.is_empty() else words[0]
 return ", ".join(words.slice(0,-1))+" and "+words[-1]

func monster_phrase(monster: String,amount: int) -> String:
 var title:=monster.capitalize()
 if amount==1: return "one "+title
 var plural: String={"LICH":"Liches","PIXIE":"Pixies","DJINN":"Djinn","LIZARDFOLK":"Lizardfolk","MEDUSA":"Medusas","MUMMY":"Mummies","CYCLOPS":"Cyclopes","OWLBEAR":"Owlbears"}.get(monster,title+"s")
 var number: String={2:"two",3:"three",4:"four",5:"five",6:"six",7:"seven",8:"eight"}.get(amount,str(amount))
 return number+" "+plural

func type_phrase(type: String,amount: int) -> String:
 var number: String={1:"one",2:"two",3:"three",4:"four",5:"five",6:"six",7:"seven",8:"eight"}.get(amount,str(amount))
 return number+" "+type.capitalize()+(" card" if amount==1 else " cards")

func reference_for(label: String) -> Dictionary:
 for entry in bank:
  if entry.name==label: return entry
 return {}

func recipe_for(label: String) -> String:
 var entry:=reference_for(label)
 if entry.is_empty(): return "This choice needs a different group of cards."
 var combo: Dictionary=sandbox.card_pattern(0,entry.ids,"")
 var facts:=hand_facts(entry.ids)
 if label=="EQUAL FOOTING": return "Equal Footing needs at least four different monsters, all with the same rank."
 if combo.kind=="set":
  var monster: String=facts.monsters.keys()[0]
  return str(label).capitalize()+" needs "+monster_phrase(monster,entry.ids.size())+(" or more, with no other monsters mixed in." if entry.ids.size()>=4 else ", with no other monsters mixed in.")
 if label=="WARBAND": return "Warband needs two Bullet cards and one Fire card."
 if label=="TWIN ALLIANCE": return "Twin Alliance needs four different monsters: two cards of one damage type and two of another."
 if label=="TRIPLE ALLIANCE": return "Triple Alliance needs six different monsters: two cards of each of three damage types."
 if "FLUSH" in label:
  var type: String=str(facts.types.keys()[0]).capitalize()
  return str(label).capitalize()+" needs "+str(entry.ids.size())+(" or more" if "FULL FLUSH" in label else "")+" "+type+" cards. Every card must share that damage type."
 if combo.kind=="pairs":
  match label:
   "DOUBLE TROUBLE","TWO PAIRS": return "This needs two different monster pairs: two copies of each monster."
   "FULL HOUSE": return "A Full House needs three copies of one monster and two of another."
   "TWIN LEGIONS": return "Twin Legions needs three copies each of two different monsters."
   "TRIPLE THREAT": return "Triple Threat needs three different monster pairs: six cards altogether. Extra copies turn it into Triple Threat Reinforced."
   "TRIPLE THREAT REINFORCED": return "This needs three different monster pairs, plus at least one extra copy of those same monsters."
   "WAR COUNCIL": return "War Council needs two different monsters, with at least two copies of each and four or more of one."
   _: return str(label).capitalize()+" needs "+str(facts.monsters.size())+" different monsters, with at least two copies of each."+(" Extra copies make it Reinforced." if "REINFORCED" in label else "")
 if combo.kind=="run":
  if label=="DOUBLE MARCH": return "Double March needs at least three ranks in a row, with exactly two cards of each rank."
  if label=="FAMILY LADDER": return "Family Ladder needs at least four ranks in a row, with a different damage type on every card."
  return str(label).capitalize()+" needs "+str(entry.ids.size())+(" or more" if entry.ids.size()>=5 else "")+" ranks in a row, with no repeated rank."
 if label=="FOUR REALMS": return "Four Realms needs exactly four cards, each from a different monster family."
 if combo.kind=="rainbow": return str(label).capitalize()+" needs "+("two cards" if label=="DOUBLE ALLIANCE" else "one card")+" of every damage type: Bullet, Fire, Energy, Rocket and Melee."
 if label=="HEAVY ESCORT": return "Heavy Escort needs one monster ranked 6 or higher, plus two monsters ranked 1 or 2."
 var parts: Array[String]=[]
 for monster in facts.monsters: parts.append(monster_phrase(monster,facts.monsters[monster]))
 return str(label).capitalize()+" needs "+natural_list(parts)+". Their families do not have to match."

func option_help(label: String) -> Array:
 if chosen<0: return [{"text":"Take your best guess. After answering, hover any choice to see why it fits or doesn't.","color":Color("e5ebdf")}]
 if label==correct: return [{"text":"That's right. "+explanation,"color":Color("a3f0cb")}]
 if label=="NO COMBO": return [{"text":"There is a combo here: "+str(correct).capitalize()+".","color":Color("ffd39a")},{"text":explanation,"color":Color("e5ebdf")}]
 var entry:=reference_for(label)
 var result: Array=[{"text":recipe_for(label),"color":Color("ffd39a")}]
 if not entry.is_empty():
  var target: Dictionary=sandbox.card_pattern(0,entry.ids,"")
  var alternative: Dictionary=sandbox.card_pattern(0,ids,target.kind)
  if alternative.get("name","")==label:
   var best: Dictionary=sandbox.card_pattern(0,ids,"")
   result.append({"text":"That pattern fits too, but it earns %d points. %s earns %d, so it's the better answer."%[alternative.points,str(correct).capitalize(),best.points],"color":Color("e5ebdf")})
   return result
  var facts:=hand_facts(ids)
  var parts: Array[String]=[]
  if target.kind in ["type","rainbow"]:
   for type in facts.types: parts.append(type_phrase(type,facts.types[type]))
   result.append({"text":"Here you've got "+natural_list(parts)+", across %d different monsters."%facts.monsters.size(),"color":Color("e5ebdf")})
  elif target.kind=="run": result.append({"text":"Your ranks are "+natural_list(facts.ranks.map(func(rank):return str(rank)))+".","color":Color("e5ebdf")})
  else:
   for monster in facts.monsters: parts.append(monster_phrase(monster,facts.monsters[monster]))
   result.append({"text":"Here you've got "+natural_list(parts)+".","color":Color("e5ebdf")})
 result.append({"text":"These cards make "+str(correct).capitalize()+" instead." if correct!="NO COMBO" else "All the cards shown must fit together; this hand doesn't make a combo.","color":Color("b8d5d4")})
 return result

func answer(g,index: int) -> void:
 if view!="quiz" or chosen>=0 or index<0 or index>=options.size() or question_age<0.7: return
 chosen=index
 response_age=0
 if options[index]==correct:
  score+=1
  g.audio.play("BL_highlight2",-19)
 else: g.audio.play("BL_cancel",-21)

func tick(delta: float) -> void:
 age+=delta
 question_age+=delta
 response_age+=delta
 if sandbox!=null: sandbox.age+=delta

func answer_rect(index: int) -> Rect2:
 return Rect2(160+(index%2)*570,540+(index/2)*85,550,70)

func text_center(g,value: String,y: float,size: int,color: Color) -> void:
 g.label_at(Vector2(720-g.font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2,y),value,size,color)

func wrapped(g,value: String,point: Vector2,width: float,size: int,color: Color) -> void:
 var line: String=""
 for word in value.split(" "):
  var trial: String=word if line.is_empty() else line+" "+word
  if not line.is_empty() and g.font.get_string_size(trial,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:
   g.label_at(point,line,size,color)
   point.y+=size+6
   line=word
  else: line=trial
 if not line.is_empty(): g.label_at(point,line,size,color)

func draw(g) -> void:
 g.ui_help.reset()
 g.draw_rect(Rect2(0,0,1440,940),Color(0.015,0.025,0.04,0.22))
 UI.panel(g,Rect2(90,45,1260,865),Color(0.04,0.08,0.11,0.82),Color("668c94"))
 text_center(g,"HOW TO PLAY" if view=="menu" else "COMBO QUIZ",118,42,Color("ffdf9a"))
 if view=="menu":
  text_center(g,"Learn at your own pace, then put your combo knowledge to the test.",174,22,g.INK)
  for i in 2:
   var box: Rect2=TUTORIAL if i==0 else QUIZ
   var tint:=Color("9a73e0") if i==0 else Color("50c6b4")
   UI.panel(g,box,Color(0.045,0.075,0.105,0.92),tint)
   var examples: Array=[0,0] if i==0 else [2,20,2]
   for slot in examples.size():
    var center:=box.get_center()+Vector2((slot-(examples.size()-1)/2.0)*105,-55+sin(age*2+slot)*3)
    sandbox.draw_card(g,examples[slot],center,Vector2(125,178),(slot-1)*0.035,false,false,-1,false)
   var title: String="GUIDED TUTORIAL" if i==0 else "COMBO QUIZ"
   var x: float=box.get_center().x-g.font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,30).x/2
   g.label_at(Vector2(x,box.position.y+300),title,30,tint.lightened(0.25))
   wrapped(g,"Try every rule with hands you can play." if i==0 else "10 random hands. Pick the right combo.",box.position+Vector2(30,345),410,22,g.INK)
   UI.action_button(g,Rect2(box.position+Vector2(30,380),Vector2(410,48)),"START LEARNING" if i==0 else "TAKE THE QUIZ",tint.darkened(0.3))
  text_center(g,"No timer. No run progress or chips are affected.",770,20,g.MUTED)
  g.button(BACK,"MAIN MENU")
  g.button(Rect2(970,820,310,54),"POKER RULES")
  return
 if view=="results":
  for i in 18:
   var angle:=i*TAU/18+age*0.15
   var point:=Vector2(720,440)+Vector2(cos(angle)*250,sin(angle)*150)
   g.draw_rect(Rect2(point,Vector2.ONE*3),Color(0.6,1,0.86,0.4))
  text_center(g,"%d / %d"%[score,TOTAL],450,86,Color("9af3d9"))
  text_center(g,"NICE WORK!" if score>=7 else "KEEP PRACTICING!",550,32,Color("ffdc90"))
  text_center(g,"Every answer showed its recipe. Try another shuffled set whenever you like.",625,21,g.INK)
  g.button(BACK,"HOW TO PLAY")
  g.button(MAIN_MENU,"MAIN MENU")
  g.button(NEXT,"PLAY AGAIN")
  return
 text_center(g,"QUESTION %d / %d  /  SCORE %d"%[number,TOTAL,score],164,21,g.MUTED)
 text_center(g,"What combo do these cards make?",210,27,g.INK)
 text_center(g,"Use every card. If two combos fit, pick the one worth more.",240,17,g.MUTED)
 var width:=minf(150,1080.0/maxi(1,ids.size())-10)
 for i in ids.size():
  var arrival:=clampf((question_age-i*0.065)/0.28,0,1)
  var center:=Vector2(720+(i-(ids.size()-1)/2.0)*(width+10),365+(1-arrival)*65+sin(age*2+i)*1.5)
  sandbox.draw_card(g,ids[i],center,Vector2(width,width*1.4)*lerpf(0.8,1,arrival),0,false,false,-1,false)
 if chosen>=0 and options[chosen]==correct and response_age<0.7:
  g.card_finish.effect(g,Rect2(400,200,640,310),12,(1-response_age/0.7)*0.28,Color("87f3d0"))
 for i in options.size():
  var tint:=Color("435775")
  if chosen>=0:
   if options[i]==correct: tint=Color("338b69")
   elif i==chosen: tint=Color("a94755")
   else: tint=Color("303c4c")
  UI.action_button(g,answer_rect(i),str(i+1)+". "+options[i],tint,chosen==i,question_age>=0.7)
  g.ui_help.offer_sections(answer_rect(i),str(options[i]).capitalize(),option_help(options[i]))
 if chosen>=0:
  text_center(g,"Hover any answer to see why.",714,16,g.MUTED)
  var right: bool=options[chosen]==correct
  text_center(g,"YOU GOT IT!" if right else "NOT QUITE - IT'S "+correct,745,27,Color("9bf0c9") if right else Color("ffd091"))
  wrapped(g,explanation,Vector2(165,782),1110,19,g.INK)
  g.button(NEXT,"SEE RESULTS" if number==TOTAL else "NEXT QUESTION")
 else: text_center(g,"Stage 1 rules. No Jokers or bonuses. Take your time.",760,20,g.MUTED)
 g.button(BACK,"HOW TO PLAY")
 g.button(MAIN_MENU,"MAIN MENU")

func handle(g,event: InputEvent) -> void:
 if event is InputEventKey and event.pressed and not event.echo:
  if event.keycode==KEY_ESCAPE:
   if view=="menu": g.modal="home"
   else: view="menu"
   g.audio.play("BL_cancel",-20)
  elif view=="quiz" and event.keycode in [KEY_1,KEY_2,KEY_3,KEY_4]: answer(g,event.keycode-KEY_1)
  return
 if not event is InputEventMouseButton or not event.pressed or event.button_index!=MOUSE_BUTTON_LEFT: return
 var point: Vector2=event.position
 if view!="menu" and MAIN_MENU.has_point(point):
  g.modal="home"
  g.ui_help.reset()
  g.audio.play("BL_cancel",-20)
  return
 if BACK.has_point(point):
  if view=="menu": g.modal="home"
  else: view="menu"
  g.audio.play("BL_cancel",-20)
  return
 if view=="menu":
  if Rect2(970,820,310,54).has_point(point):
   g.poker.show_help(g,true)
   return
  if TUTORIAL.has_point(point):
   g.guided_tutorial.open(g,false)
   g.guided_tutorial.return_to_learning=true
  elif QUIZ.has_point(point): start_quiz(g)
 elif view=="results":
  if NEXT.has_point(point): start_quiz(g)
 elif view=="quiz":
  if chosen>=0 and NEXT.has_point(point):
   if number>=TOTAL: view="results"
   else: next_question(); g.audio.play("BL_cardFan2",-20)
  else:
   for i in options.size():
    if answer_rect(i).has_point(point): answer(g,i); break
