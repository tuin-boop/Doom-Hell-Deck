extends SceneTree
func body(sections: Array)->String:
 var result: String=""
 for part in sections:result+=part.text+" "
 return result
func _initialize()->void: run.call_deferred()
func run()->void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 g.hide()
 AudioServer.set_bus_mute(0,true)
 var q=g.learning_menu
 q.open(g)
 q.rng.seed=341
 q.view="quiz"
 for i in 500:
  q.next_question()
  for option in q.options:
   assert(not "needs" in body(q.option_help(option)),"No recipe hints before answering")
  q.chosen=0
  for option in q.options:
   var text: String=body(q.option_help(option))
   assert(text.length()>40 and not "Select this option" in text and not "Grey controls" in text)
   if option!=q.correct and option!="NO COMBO":
    assert(not q.reference_for(option).is_empty())
    assert(not "different group of cards" in text,"Every distractor needs a real recipe")
 q.ids=[2,2,20]
 q.correct="PAIN SANDWICH"
 q.chosen=0
 var help: String=body(q.option_help("HELL KNIGHT DUO"))
 assert("two Hell Knights" in help and "two Pinkies" in help and "one Pain Elemental" in help)
 assert("There is a combo here" in body(q.option_help("NO COMBO")))
 q.ids=[0,0,0]
 q.correct="IMP PACK"
 q.explanation=q.explain(q.sandbox.card_pattern(0,q.ids,""))
 help=body(q.option_help("HELLFIRE SMALL FLUSH"))
 assert("fits too" in help and "20" in help and "30" in help)
 assert("That's right" in body(q.option_help("IMP PACK")))
 assert(q.explanation.begins_with("Three Imps"))
 print("PASS: all four choices across 500 questions have natural, specific post-answer help; no early spoilers or generic filler; exact monster requirements and lower-scoring overlaps explained")
 quit()
