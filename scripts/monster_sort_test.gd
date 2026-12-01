extends SceneTree
func _initialize()->void:
 var m=preload("res://scripts/hell_meld.gd").new()
 m.draw_flights.clear()
 m.sort_age=1
 var enhanced: int=m.specials.token(0,27,0,104)
 m.hands[0]=[2,0,enhanced,1,0,m.JOKER]
 m.selected=[0,2,4]
 m.lifts=[0,3,7,0,14,0]
 m.overcharge_cards[0]=[true,false,true,false,false,true]
 var original: Array=m.hands[0].duplicate()
 var selected: Array=m.selected.map(func(index):return original[index])
 var charged: Array=[]
 for i in original.size():
  if m.overcharge_cards[0][i]: charged.append(original[i])
 var rng: int=m.random.state
 assert(m.next_sort_mode()=="value")
 for mode in ["value","type","monster","value"]:
  assert(m.next_sort_mode()==mode)
  m.sort_age=1
  m.sort_hand(mode)
  var chosen: Array=m.selected.map(func(index):return m.hands[0][index])
  var live: Array=[]
  for i in m.hands[0].size():
   if m.overcharge_cards[0][i]:live.append(m.hands[0][i])
  chosen.sort(); selected.sort(); live.sort(); charged.sort()
  assert(chosen==selected and live==charged)
  assert(m.hands[0][-1]==m.JOKER and m.random.state==rng)
  if mode=="monster":
   assert(m.hands[0]==[0,0,enhanced,2,1,m.JOKER])
 print("PASS: three-mode sort cycle, alphabetical monster grouping including Reforged copies, stable duplicates, Wild last, selection/charges preserved, unchanged RNG")
 quit()
