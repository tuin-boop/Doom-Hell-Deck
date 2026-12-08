extends RefCounted
const RACES=["GOBLIN","ORC","OGRE"]
const GUEST_NAMES=["AIKO","MEI","HANA","RIN","YUNA","AKARI","YUKI","REI","EMI","NANA","MIKA","HINA","SAKURA","SUMIRE","KAORI","SORA","ELISE","CLARA","PIPER","TUIN","FREYA","RILEY","KAREN"]
const ART_IDS=[0,7,20]
const NAMES={"GOBLIN":["GRIBBIT","NIBS","MOGWICK","ZIBZAB","SNUZZ","SNIK"],"ORC":["VARKA","GRUK","BRONK","RUKKA","THRAG","ZUGG"],"OGRE":["MUGWUMP","BORKO","GRUMBLE","DROG","THUMPKIN","BOGGO"]}
const COLORS={"GOBLIN":Color("a0dc78"),"ORC":Color("f1ac73"),"OGRE":Color("c3a0ef"),"DUELIST":Color("f4a8d1")}
static func race(name: String) -> String:
    if name.to_upper().ends_with(" THE DUELIST"):return "DUELIST"
    for kind in RACES:
        if name.to_upper().ends_with("THE "+kind):return kind
    return "OGRE"
static func color(name: String) -> Color:return COLORS[race(name)]
static func create(seed_value: int,forced: String="") -> Dictionary:
    var rng=RandomNumberGenerator.new();rng.seed=seed_value
    var kind=forced if forced in RACES else RACES[rng.randi_range(0,RACES.size()-1)]
    var first=NAMES[kind][rng.randi_range(0,NAMES[kind].size()-1)]
    return {"name":first+" THE "+kind,"race":kind,"id":ART_IDS[RACES.find(kind)]}
