extends RefCounted

# Opponent selection never consumes the combat or deck random stream.
const DEFAULT := "graves"
const ROSTER := [
	{"id":"ashfang", "name":"ASHFANG", "kind":"GOBLIN", "portrait":preload("res://assets/monsters/families/goblin.png")},
	{"id":"oculus", "name":"OCULUS", "kind":"BEHOLDER", "portrait":preload("res://assets/monsters/families/beholder.png")},
	{"id":"iron_tyrant", "name":"IRON TYRANT", "kind":"DEATH KNIGHT", "portrait":preload("res://assets/monsters/families/death_knight.png")},
	{"id":"goremaw", "name":"GOREMAW", "kind":"OGRE", "portrait":preload("res://assets/monsters/families/ogre.png")},
	{"id":"graves", "name":"CAPTAIN GRAVES", "kind":"ANUBIS WARRIOR", "portrait":preload("res://assets/monsters/families/anubis_warrior.png")},
	{"id":"synapse", "name":"SYNAPSE", "kind":"LIZARDFOLK", "portrait":preload("res://assets/monsters/families/lizardfolk.png")},
	{"id":"tuin", "name":"TUIN", "kind":"SUPPORT", "portrait":preload("res://assets/monsters/families/satyr.png")},
]

static func valid(id: Variant) -> bool:
	return id is String and ROSTER.any(func(entry): return entry.id == id)

static func entry(id: String) -> Dictionary:
	for commander in ROSTER:
		if commander.id == id: return commander
	return ROSTER[4]

static func opponent(id: String, random: RandomNumberGenerator) -> String:
	var choices := ROSTER.filter(func(commander): return commander.id != id)
	return choices[random.randi_range(0,choices.size()-1)].id
