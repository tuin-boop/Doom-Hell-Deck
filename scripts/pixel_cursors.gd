extends RefCounted
const TEXTURES := {
 "normal":preload("res://assets/cursors/pixel/Cursor01.png"),
 "invalid":preload("res://assets/cursors/pixel/Cursor02.png"),
 "valid":preload("res://assets/cursors/pixel/Cursor03.png"),
 "hover":preload("res://assets/cursors/pixel/Hand01_Up.png"),
 "drag":preload("res://assets/cursors/pixel/Hand02_Up.png"),
 "pressed":preload("res://assets/cursors/pixel/Hand03_Up.png")
}
const SHAPES := {"normal":Input.CURSOR_ARROW,"hover":Input.CURSOR_POINTING_HAND,
 "pressed":Input.CURSOR_MOVE,"drag":Input.CURSOR_DRAG,
 "valid":Input.CURSOR_CAN_DROP,"invalid":Input.CURSOR_FORBIDDEN}
var drag_key := 0
var drag_valid := false

static func hotspot(state: String) -> Vector2:
 return Vector2(10,8) if state in ["normal","valid","invalid"] else Vector2(14,4)

static func install() -> void:
 if DisplayServer.get_name()=="headless": return
 for state in TEXTURES:
  Input.set_custom_mouse_cursor(TEXTURES[state],SHAPES[state],hotspot(state))
 Input.set_default_cursor_shape(Input.CURSOR_ARROW)

static func uninstall() -> void:
 if DisplayServer.get_name()=="headless": return
 for shape in SHAPES.values(): Input.set_custom_mouse_cursor(null,shape)
 Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func state_at(g, point: Vector2, down: bool) -> String:
 var m=g.hell_meld
 var playing: bool=g.modal=="hell_meld" and m.side==0 and not m.round_intro and not m.round_over and not m.guide and not m.power_panel and not m.progression.active and not m.progression.recap_open and not m.profile.open and not m.support.pending and not m.support.library
 if playing and m.dragging:
  if not m.CENTER.has_point(point): return "drag"
  # Cache the rules check while moving; evaluating must not change the game or RNG.
  var key: int=hash([m.drag_cards,m.hands[0],m.melds,m.turns,m.side])
  if key!=drag_key:
   drag_key=key
   drag_valid=not m.evaluate(0,m.drag_cards,-1).is_empty()
  return "valid" if drag_valid else "invalid"
 drag_key=0
 for i in range(g.button_sound_regions.size()-1,-1,-1):
  var region: Dictionary=g.button_sound_regions[i]
  if region.rect.has_point(point):
   if not region.enabled: return "drag"
   return "pressed" if down else "hover"
 if playing and m.hand_hit(point)>=0: return "pressed" if down else "hover"
 return "normal"

func tick(g) -> void:
 if DisplayServer.get_name()=="headless": return
 var state:=state_at(g,g.get_global_mouse_position(),Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
 if Input.get_current_cursor_shape()!=SHAPES[state]: Input.set_default_cursor_shape(SHAPES[state])
