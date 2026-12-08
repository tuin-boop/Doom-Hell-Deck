extends Node2D
# Render a hovered face at higher than display resolution, then project that complete
# texture (including its typography) as a curved perspective mesh on the table.
class QuietHelp extends RefCounted:
	func offer(_rect,_title,_body,_above:=false) -> void: pass
	func offer_sections(_rect,_title,_sections) -> void: pass
func _init()->void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

var game
var meld
var card_id := 0
var joker := false
var card_owner := -1
var edition := 0
var level := -1
var face_size := Vector2(180,260)
var chosen := false
var electric := false
var ui_help = QuietHelp.new()
const MARGIN := Vector2(14,14)

func _get(property: StringName) -> Variant:
	if game==null: return null
	var constants: Dictionary=game.get_script().get_script_constant_map()
	return constants[property] if constants.has(property) else game.get(property)

func is_card_face_proxy() -> bool: return true

func readable_size(size: int) -> int: return game.readable_size(size)

func label_at(point: Vector2,text: String,size:=16,color:=Color.WHITE) -> void:
	text=preload("res://scripts/monster_families.gd").display_text(text)
	if color.get_luminance()>0.25: draw_string_outline(game.font,point,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,2,Color(0.015,0.02,0.02,color.a*0.8))
	draw_string(game.font,point,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw() -> void:
	if game==null or meld==null: return
	if joker: meld.support.card(self,meld,card_id,Rect2(MARGIN,face_size),card_owner,false,edition,level)
	else: meld.draw_card(self,card_id,MARGIN+face_size/2,face_size,0.0,chosen,electric,card_owner)
