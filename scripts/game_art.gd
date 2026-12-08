extends RefCounted
const Roster=preload("res://scripts/monster_families.gd")
const ATTACK_POSES := {}
const EFFECT_POSES := {}
var textures: Dictionary={}
var font_glyphs: Dictionary={}
var sounds: Dictionary={}
var attack_textures: Dictionary={}
var effect_textures: Dictionary={}
var side_textures: Dictionary={}
var side_attack_textures: Dictionary={}
var side_effect_textures: Dictionary={}
var monster_sounds: Dictionary={}
var status := "Ogre & Odds artwork and original effects"
func _init() -> void:
 for id in Roster.POOL: textures[Roster.DATA[id].art]=[Roster.texture(id)]
 textures["FAMILY_WILD"]=[Roster.texture(-1)]
