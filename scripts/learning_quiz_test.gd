extends SceneTree
func click(g,point: Vector2)->void:
 var event:=InputEventMouseButton.new()
 event.button_index=MOUSE_BUTTON_LEFT
 event.pressed=true
 event.position=point
 g.learning_menu.handle(g,event)
func _initialize()->void: run.call_deferred()
func run()->void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 g.hide()
 AudioServer.set_bus_mute(0,true)
 var m=g.hell_meld
 var before: Dictionary=m.run.snapshot(m,m.run.MELD_KEYS)
 var gameplay_rng: int=m.random.state
 g.frontend.click(g,g.frontend.HOME_TUTORIAL.get_center())
 assert(g.modal=="learning" and g.learning_menu.view=="menu")
 var q=g.learning_menu
 assert(q.bank.size()>25)
 q.rng.seed=1234
 var names: Dictionary={}
 for i in 500:
  q.next_question()
  var combo: Dictionary=q.sandbox.card_pattern(0,q.ids,"")
  assert(q.correct==combo.get("name","NO COMBO"))
  assert(q.options.size()==4 and q.options.count(q.correct)==1)
  for option in q.options: assert(q.options.count(option)==1)
  names[q.correct]=true
 assert(names.size()>20 and names.has("NO COMBO"))
 q.start_quiz(g)
 q.question_age=0
 q.answer(g,0)
 assert(q.chosen==-1,"Wait for the deal animation")
 for question in q.TOTAL:
  q.tick(2)
  assert(q.chosen==-1)
  var right: int=q.options.find(q.correct)
  click(g,q.answer_rect(right).get_center())
  assert(q.score==question+1)
  q.answer(g,right)
  assert(q.score==question+1,"No duplicate awards")
  q.tick(15)
  assert(q.number==question+1,"Never auto-advance feedback")
  click(g,q.NEXT.get_center())
 assert(q.view=="results" and q.score==q.TOTAL)
 click(g,q.NEXT.get_center())
 assert(q.view=="quiz" and q.number==1 and q.score==0)
 q.question_age=2
 var wrong: int=(q.options.find(q.correct)+1)%4
 q.answer(g,wrong)
 assert(q.score==0 and q.chosen==wrong and not q.explanation.is_empty())
 click(g,q.BACK.get_center())
 assert(q.view=="menu")
 click(g,q.TUTORIAL.get_center())
 assert(g.modal=="guided_tutorial" and g.guided_tutorial.return_to_learning)
 var escape:=InputEventKey.new()
 escape.pressed=true
 escape.keycode=KEY_ESCAPE
 g.guided_tutorial.handle(g,escape)
 assert(g.modal=="learning" and q.view=="menu")
 q.handle(g,escape)
 assert(g.modal=="home")
 for state in ["quiz","results"]:
  q.open(g)
  q.view=state
  click(g,q.MAIN_MENU.get_center())
  assert(g.modal=="home","Quiz and results need a direct Main Menu route")
 assert(m.run.snapshot(m,m.run.MELD_KEYS)==before and m.random.state==gameplay_rng,"Practice must never change the real run")
 print("PASS: How to Play hub, 500 rule-checked random questions, four unique choices, correct/wrong feedback, single awards, manual Next, 10-question results/retry, tutorial return and real-run/RNG isolation")
 quit()
