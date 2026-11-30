extends SceneTree
const Print=preload("res://scripts/card_print.gd")
func _initialize() -> void:
 var support=preload("res://scripts/support_jokers.gd").new()
 var checked:=0
 for id in support.DATA.size():
  for edition in 9:
   var bg=support.print_background(id,edition)
   assert(Print.contrast(Print.ink(bg),bg)>=4.5)
   for color in [support.rarity_color(id),Color("ffe7a2"),Color("e49d61"),Color("ff8833")]:
    assert(Print.contrast(Print.tint(color,bg),bg)>=4.5)
   checked+=1
 for palette in preload("res://scripts/special_card_fx.gd").PALETTES:
  var bg:=Color(palette[0])
  assert(Print.contrast(Print.ink(bg),bg)>=4.5)
  for color in [Color("39bfff"),Color("ff5566"),Color("ffe594")]:
   assert(Print.contrast(Print.tint(color,bg),bg)>=4.5)
 print("PASS: readable names, rarity and status colors across %d Joker/edition combinations and all special palettes"%checked)
 quit()
