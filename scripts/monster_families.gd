extends RefCounted
const PORTRAIT_SCALE := 0.5625
# Stable legacy IDs preserve owned copies and encoded special cards.
const POOL := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 14, 15, 16, 17, 18, 19, 20, 21]
const FAMILIES := {"FIRE":"WILDLINGS","BULLET":"DESERTIC","MELEE":"BOG DWELLERS","ROCKET":"UNDEAD","ENERGY":"FEYWILD"}
const DATA := {
	0:{"name": "GOBLIN", "art": "FAMILY_goblin", "cost": 1, "type": "FIRE", "family": "WILDLINGS", "rarity": 0, "atk": 1, "hp": 1, "ability": "", "weak": "", "resist": ""},
	1:{"name": "MUMMY", "art": "FAMILY_mummy", "cost": 1, "type": "BULLET", "family": "DESERTIC", "rarity": 0, "atk": 1, "hp": 1, "ability": "", "weak": "", "resist": ""},
	2:{"name": "MEDUSA", "art": "FAMILY_medusa", "cost": 2, "type": "MELEE", "family": "BOG DWELLERS", "rarity": 0, "atk": 2, "hp": 2, "ability": "", "weak": "", "resist": ""},
	3:{"name": "DJINN", "art": "FAMILY_djinn", "cost": 2, "type": "BULLET", "family": "DESERTIC", "rarity": 0, "atk": 2, "hp": 2, "ability": "", "weak": "", "resist": ""},
	4:{"name": "SLIME", "art": "FAMILY_slime", "cost": 1, "type": "MELEE", "family": "BOG DWELLERS", "rarity": 0, "atk": 1, "hp": 1, "ability": "", "weak": "", "resist": ""},
	5:{"name": "PIXIE", "art": "FAMILY_pixie", "cost": 1, "type": "ENERGY", "family": "FEYWILD", "rarity": 0, "atk": 1, "hp": 1, "ability": "", "weak": "", "resist": ""},
	6:{"name": "OWLBEAR", "art": "FAMILY_owlbear", "cost": 5, "type": "ENERGY", "family": "FEYWILD", "rarity": 0, "atk": 5, "hp": 5, "ability": "", "weak": "", "resist": ""},
	7:{"name": "ORC", "art": "FAMILY_orc", "cost": 2, "type": "FIRE", "family": "WILDLINGS", "rarity": 0, "atk": 2, "hp": 2, "ability": "", "weak": "", "resist": ""},
	8:{"name": "DEATH KNIGHT", "art": "FAMILY_death_knight", "cost": 6, "type": "ROCKET", "family": "UNDEAD", "rarity": 0, "atk": 6, "hp": 6, "ability": "", "weak": "", "resist": ""},
	9:{"name": "BEHOLDER", "art": "FAMILY_beholder", "cost": 6, "type": "MELEE", "family": "BOG DWELLERS", "rarity": 0, "atk": 6, "hp": 6, "ability": "", "weak": "", "resist": ""},
	10:{"name": "SKELETON", "art": "FAMILY_skeleton", "cost": 1, "type": "ROCKET", "family": "UNDEAD", "rarity": 0, "atk": 1, "hp": 1, "ability": "", "weak": "", "resist": ""},
	11:{"name": "VAMPIRE", "art": "FAMILY_vampire", "cost": 2, "type": "ROCKET", "family": "UNDEAD", "rarity": 0, "atk": 2, "hp": 2, "ability": "", "weak": "", "resist": ""},
	14:{"name": "LIZARDFOLK", "art": "FAMILY_lizardfolk", "cost": 3, "type": "MELEE", "family": "BOG DWELLERS", "rarity": 0, "atk": 3, "hp": 3, "ability": "", "weak": "", "resist": ""},
	15:{"name": "ANUBIS WARRIOR", "art": "FAMILY_anubis_warrior", "cost": 4, "type": "BULLET", "family": "DESERTIC", "rarity": 0, "atk": 4, "hp": 4, "ability": "", "weak": "", "resist": ""},
	16:{"name": "SATYR", "art": "FAMILY_satyr", "cost": 2, "type": "ENERGY", "family": "FEYWILD", "rarity": 0, "atk": 2, "hp": 2, "ability": "", "weak": "", "resist": ""},
	17:{"name": "LICH", "art": "FAMILY_lich", "cost": 4, "type": "ROCKET", "family": "UNDEAD", "rarity": 0, "atk": 4, "hp": 4, "ability": "", "weak": "", "resist": ""},
	18:{"name": "CYCLOPS", "art": "FAMILY_cyclops", "cost": 4, "type": "FIRE", "family": "WILDLINGS", "rarity": 0, "atk": 4, "hp": 4, "ability": "", "weak": "", "resist": ""},
	19:{"name": "DRYAD", "art": "FAMILY_dryad", "cost": 3, "type": "ENERGY", "family": "FEYWILD", "rarity": 0, "atk": 3, "hp": 3, "ability": "", "weak": "", "resist": ""},
	20:{"name": "OGRE", "art": "FAMILY_ogre", "cost": 5, "type": "FIRE", "family": "WILDLINGS", "rarity": 0, "atk": 5, "hp": 5, "ability": "", "weak": "", "resist": ""},
	21:{"name": "PURPLE WORM", "art": "FAMILY_purple_worm", "cost": 7, "type": "BULLET", "family": "DESERTIC", "rarity": 0, "atk": 7, "hp": 7, "ability": "", "weak": "", "resist": ""},
}
const TEXTURES := {
	4:preload("res://assets/monsters/families/slime.png"),
	2:preload("res://assets/monsters/families/medusa.png"),
	14:preload("res://assets/monsters/families/lizardfolk.png"),
	9:preload("res://assets/monsters/families/beholder.png"),
	1:preload("res://assets/monsters/families/mummy.png"),
	3:preload("res://assets/monsters/families/djinn.png"),
	15:preload("res://assets/monsters/families/anubis_warrior.png"),
	21:preload("res://assets/monsters/families/purple_worm.png"),
	0:preload("res://assets/monsters/families/goblin.png"),
	7:preload("res://assets/monsters/families/orc.png"),
	18:preload("res://assets/monsters/families/cyclops.png"),
	20:preload("res://assets/monsters/families/ogre.png"),
	10:preload("res://assets/monsters/families/skeleton.png"),
	11:preload("res://assets/monsters/families/vampire.png"),
	17:preload("res://assets/monsters/families/lich.png"),
	8:preload("res://assets/monsters/families/death_knight.png"),
	5:preload("res://assets/monsters/families/pixie.png"),
	16:preload("res://assets/monsters/families/satyr.png"),
	19:preload("res://assets/monsters/families/dryad.png"),
	6:preload("res://assets/monsters/families/owlbear.png")
	,-1:preload("res://assets/monsters/families/wild.png")
}
# All twenty supplied sprites are the standard artwork.
const NEW_SHEET_IDS := [0, 7, 18, 20, 1, 3, 15, 21, 4, 2, 14, 9, 10, 11, 17, 8, 5, 16, 19, 6]
static var original_16bit := false
static var art_hidden := false
static var royal_poker := false
static var crisp_poker := false
static var crisp_back := 0
static var pixel_poker := false
static var pixel_back := 0
static var aspecs_poker := false
static var aspecs_variant := 0
static func high_quality(id: int) -> bool:
	var base: int=preload("res://scripts/card_traits.gd").base(id)
	return false # Standard pixel sprites use sharp rendering.
static func portrait_scale(id: int) -> float:
	var base: int=preload("res://scripts/card_traits.gd").base(id)
	return PORTRAIT_SCALE*1.3 if TEXTURES.has(base) else PORTRAIT_SCALE
static func texture(id: int) -> Texture2D:
	var base: int=preload("res://scripts/card_traits.gd").base(id)
	return TEXTURES.get(base,null)
static func display_type(value: String) -> String:
	return FAMILIES.get(value,value)
static var text_cache := {}
static var type_regex := []
static func display_text(value: String) -> String:
	if text_cache.has(value): return text_cache[value]
	var result:=value
	for pair in [["damage types","monster families"],["damage type","monster family"],["Damage types","Monster families"],["Damage type","Monster family"],["DAMAGE TYPES","MONSTER FAMILIES"],["DAMAGE TYPE","MONSTER FAMILY"]]:
		result=result.replace(pair[0],pair[1])
	if type_regex.is_empty():
		for type in FAMILIES:
			var regex:=RegEx.new()
			regex.compile("(?i)\\b"+type+"s?\\b")
			type_regex.append([regex,FAMILIES[type]])
	for entry in type_regex: result=entry[0].sub(result,entry[1],true)
	if text_cache.size()>4096: text_cache.clear()
	text_cache[value]=result
	return result

const LEGACY_COMBOS := {"WILD ALLIANCE":"FEYBOUND PACT", "WALKING ARSENAL":"FOUR REALMS", "COVERING FIRE":"BORDER GUARD", "ARMS RACE":"RISING BANNERS", "FIRING LINE":"WARBAND", "CROSSFIRE":"WARBAND", "BALANCED CROSSFIRE":"TWIN ALLIANCE", "DOUBLE CROSSFIRE":"TWIN ALLIANCE", "TRIPLE CROSSFIRE":"TRIPLE ALLIANCE", "NOT ALONE": "SCALED ESCORT", "MOTHER'S BROOD": "ROOTS AND RUIN", "DEAD MAN'S ESCORT": "BOG BURIAL", "TRIPLE-DECKER PAIN": "GORGON COURT", "PAIN SANDWICH": "STONE GUARD", "SPIDER DOMINION": "DEEP ROOTS", "BOSS ALLIANCE": "TITAN COUNCIL", "HELL ROYALTY": "FEYBOUND PACT", "SKY TERROR": "ODD COMPANY", "IRON PATROL": "TOMB PATROL", "FURNACE GUARD": "MONSTER MASH", "SOUL COVEN": "MUD BRIGADE", "HEAVY METAL": "GRAVE ROOTS", "FIRING SQUAD": "DESERT COURT", "SUPPRESSION SQUAD": "ROYAL ESCORT", "RESURRECTION CREW": "DARK PACT", "DEMON PACK": "SWAMP RAIDERS", "SPIDER NEST": "ROOT AND SAND", "IMP MISCHIEF": "GOBLIN MISCHIEF", "IMP PACK": "GOBLIN PACK", "IMP INFERNO": "GOBLIN HORDE", "HELLFIRE": "WILDLINGS", "PLASMA": "FEYWILD", "GUNNER": "DESERTIC", "ROCKET": "UNDEAD", "FANG": "BOG DWELLERS", "DOUBLE APOCALYPSE": "DOUBLE ALLIANCE", "DEMON MARCH": "MONSTER MARCH", "HELL PARADE": "GRAND PARADE", "DOOM PROCESSION": "ROYAL PROCESSION", "HELL'S LADDER": "FAMILY LADDER", "APOCALYPSE": "GRAND ALLIANCE", "TEMPORARY DOOM RELICS": "ROUND CHARMS", "DEMON SHOP": "TRADING POST", "SOUL SPHERE": "ANCIENT CHARM", "LUCKY SHELL": "LUCKY TOKEN", "BERSERK": "BATTLE FURY", "FIRESTORM": "WILD RALLY", "THE DEMON MARCH": "THE MONSTER MARCH", "DEMON SHOP & PACKS": "TRADING POST & PACKS"}
static func migrate_combo(value: String) -> String:
	for old in LEGACY_COMBOS:
		# Bare family/edition tokens are saved rule data, not old Flush names.
		if old in ["HELLFIRE","PLASMA","GUNNER","ROCKET","FANG"] and not value.contains("FLUSH"): continue
		if value==old or value.begins_with(old+" "): return LEGACY_COMBOS[old]+value.substr(old.length())
	return value
