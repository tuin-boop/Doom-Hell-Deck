extends RefCounted
# Stable numeric slots remain readable; the retired battle catalogue has no assets.
const BASE_DATA := [
  {
    "name": "GOBLIN",
    "art": "FAMILY_goblin",
    "cost": 1,
    "type": "FIRE",
    "family": "WILDLINGS",
    "rarity": 0,
    "atk": 1,
    "hp": 1,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "MUMMY",
    "art": "FAMILY_mummy",
    "cost": 1,
    "type": "BULLET",
    "family": "DESERTIC",
    "rarity": 0,
    "atk": 1,
    "hp": 1,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "MEDUSA",
    "art": "FAMILY_medusa",
    "cost": 2,
    "type": "MELEE",
    "family": "BOG DWELLERS",
    "rarity": 0,
    "atk": 2,
    "hp": 2,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "DJINN",
    "art": "FAMILY_djinn",
    "cost": 2,
    "type": "BULLET",
    "family": "DESERTIC",
    "rarity": 0,
    "atk": 2,
    "hp": 2,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "SLIME",
    "art": "FAMILY_slime",
    "cost": 1,
    "type": "MELEE",
    "family": "BOG DWELLERS",
    "rarity": 0,
    "atk": 1,
    "hp": 1,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "PIXIE",
    "art": "FAMILY_pixie",
    "cost": 1,
    "type": "ENERGY",
    "family": "FEYWILD",
    "rarity": 0,
    "atk": 1,
    "hp": 1,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "OWLBEAR",
    "art": "FAMILY_owlbear",
    "cost": 5,
    "type": "ENERGY",
    "family": "FEYWILD",
    "rarity": 0,
    "atk": 5,
    "hp": 5,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "ORC",
    "art": "FAMILY_orc",
    "cost": 2,
    "type": "FIRE",
    "family": "WILDLINGS",
    "rarity": 0,
    "atk": 2,
    "hp": 2,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "DEATH KNIGHT",
    "art": "FAMILY_death_knight",
    "cost": 6,
    "type": "ROCKET",
    "family": "UNDEAD",
    "rarity": 0,
    "atk": 6,
    "hp": 6,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "BEHOLDER",
    "art": "FAMILY_beholder",
    "cost": 6,
    "type": "MELEE",
    "family": "BOG DWELLERS",
    "rarity": 0,
    "atk": 6,
    "hp": 6,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "SKELETON",
    "art": "FAMILY_skeleton",
    "cost": 1,
    "type": "ROCKET",
    "family": "UNDEAD",
    "rarity": 0,
    "atk": 1,
    "hp": 1,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "VAMPIRE",
    "art": "FAMILY_vampire",
    "cost": 2,
    "type": "ROCKET",
    "family": "UNDEAD",
    "rarity": 0,
    "atk": 2,
    "hp": 2,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "RETIRED CARD",
    "art": "",
    "cost": 0,
    "atk": 0,
    "hp": 0,
    "type": "EVENT",
    "rarity": 0,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "RETIRED CARD",
    "art": "",
    "cost": 0,
    "atk": 0,
    "hp": 0,
    "type": "EVENT",
    "rarity": 0,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "LIZARDFOLK",
    "art": "FAMILY_lizardfolk",
    "cost": 3,
    "type": "MELEE",
    "family": "BOG DWELLERS",
    "rarity": 0,
    "atk": 3,
    "hp": 3,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "ANUBIS WARRIOR",
    "art": "FAMILY_anubis_warrior",
    "cost": 4,
    "type": "BULLET",
    "family": "DESERTIC",
    "rarity": 0,
    "atk": 4,
    "hp": 4,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "SATYR",
    "art": "FAMILY_satyr",
    "cost": 2,
    "type": "ENERGY",
    "family": "FEYWILD",
    "rarity": 0,
    "atk": 2,
    "hp": 2,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "LICH",
    "art": "FAMILY_lich",
    "cost": 4,
    "type": "ROCKET",
    "family": "UNDEAD",
    "rarity": 0,
    "atk": 4,
    "hp": 4,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "CYCLOPS",
    "art": "FAMILY_cyclops",
    "cost": 4,
    "type": "FIRE",
    "family": "WILDLINGS",
    "rarity": 0,
    "atk": 4,
    "hp": 4,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "DRYAD",
    "art": "FAMILY_dryad",
    "cost": 3,
    "type": "ENERGY",
    "family": "FEYWILD",
    "rarity": 0,
    "atk": 3,
    "hp": 3,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "OGRE",
    "art": "FAMILY_ogre",
    "cost": 5,
    "type": "FIRE",
    "family": "WILDLINGS",
    "rarity": 0,
    "atk": 5,
    "hp": 5,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "PURPLE WORM",
    "art": "FAMILY_purple_worm",
    "cost": 7,
    "type": "BULLET",
    "family": "DESERTIC",
    "rarity": 0,
    "atk": 7,
    "hp": 7,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "RETIRED CARD",
    "art": "",
    "cost": 0,
    "atk": 0,
    "hp": 0,
    "type": "EVENT",
    "rarity": 0,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "RETIRED CARD",
    "art": "",
    "cost": 0,
    "atk": 0,
    "hp": 0,
    "type": "EVENT",
    "rarity": 0,
    "ability": "",
    "weak": "",
    "resist": ""
  },
  {
    "name": "RETIRED CARD",
    "art": "",
    "cost": 0,
    "atk": 0,
    "hp": 0,
    "type": "EVENT",
    "rarity": 0,
    "ability": "",
    "weak": "",
    "resist": ""
  }
]
const STARTER := [0,0,0,1,1,2,2,3,3,4,5,14,15,15,16,16,17,18,19,20]
const SQUAD_STARTER := STARTER
const MONSTERS := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 14, 15, 16, 17, 18, 19, 20, 21]
const LEGACY_SIZE := 82
const CATALOG_SIZE := 155
static var DATA: Array=build_levels()

static func build_levels() -> Array:
    var catalog := build_catalog()
    var result: Array = []
    for level in range(1,11):
        for source in catalog.size():
            var card: Dictionary = catalog[source].duplicate(true)
            card.source_id = source
            card.base_id = card.get("base_id",source)
            card.level = level if card.hp > 0 else 1
            if card.hp > 0 and level > 1:
                card.atk += mini(1 if card.get("strikes",1)>1 else 3,int((level-1)/3))
                card.hp += int(level/2)
                card.cost = mini(8,card.cost+int(level/4))
                if level >= 5:
                    card.extra_resist = "ENERGY" if card.resist == "BULLET" else "BULLET"
                    card.ability += " Veteran: also resists "+card.extra_resist+"."
                if level == 10:
                    card.name = "PRISM " + card.name
                    card.ability += " Prism strike: +1 damage against units."
            result.append(card)
    return result

static func leveled_id(id: int, level: int) -> int:
    var source: int = DATA[id].source_id
    return source if DATA[source].hp == 0 else source+(clampi(level,1,10)-1)*CATALOG_SIZE

static func build_catalog() -> Array:
 var result: Array=BASE_DATA.duplicate(true)
 while result.size()<CATALOG_SIZE:
  result.append({"name":"RETIRED CARD","art":"","cost":0,"atk":0,"hp":0,"type":"EVENT","rarity":0,"ability":"","weak":"","resist":"","base_id":0})
 return result
static func by_actor(_actor: String) -> int: return -1
static func pack_starter() -> Array: return STARTER.duplicate()

static func base_id(id: int) -> int:
    return DATA[id].get("base_id",id)

static func unit(id: int, summoned := false) -> Dictionary:
    return {"id":id, "hp":DATA[id].hp, "shield":base_id(id) == 5 or DATA[id].get("starting_shield",false), "cooldown":0, "ready":not summoned or DATA[id].get("ambush",false)}

static func armor(unit: Dictionary) -> int:
    return 0 if unit.get("suit_broken",false) else int(DATA[unit.id].get("armor",0))

static func art_key(id: int, unit: Dictionary = {}) -> String:
    return DATA[id].get("unarmored_art",DATA[id].art) if unit.get("suit_broken",false) else DATA[id].art

static func receive_damage(unit: Dictionary, amount: int, counter := false) -> int:
    var damage := maxi(1,amount-(0 if counter else armor(unit)))
    var before: int = unit.hp
    unit.hp -= damage
    if DATA[unit.id].get("breakable_suit",false) and not unit.get("suit_broken",false):
        var threshold := ceili(float(DATA[unit.id].hp)/2.0)
        if unit.hp<=threshold:
            unit.hp = threshold
            unit.suit_broken = true
    return before-int(unit.hp)

static func weakness_bonus(kind: String) -> int:
    return 1 if kind in ["FIRE","ROCKET"] else 2

static func damage(attacker: int, defender: int) -> int:
    var attack: Dictionary = DATA[attacker]
    var target: Dictionary = DATA[defender]
    return maxi(1, attack.atk + (weakness_bonus(attack.type) if target.weak == attack.type else 0) - (1 if target.resist == attack.type or target.get("extra_resist","") == attack.type else 0))
