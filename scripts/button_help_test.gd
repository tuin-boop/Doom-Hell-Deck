extends SceneTree
const LABELS: Dictionary={
 "home": [
  "+",
  "-",
  "< CHOOSE CARDS",
  "< NEWER",
  "< PREV",
  "< PREVIOUS",
  "< SQUADS",
  "ADDED TO YOUR DECK",
  "ALL",
  "ALL CARDS",
  "APPLY CUTS / KEEP BUILDING",
  "ARMORY",
  "ATTACKING...",
  "BACK",
  "BACK TO ARMORY",
  "BACK TO BATTLE",
  "BACK TO BUILDING",
  "BACK TO MAIN MENU",
  "BACK TO OPTIONS",
  "BACK TO PACK CHOICES",
  "BACK TO RESULTS",
  "BACK TO SHOP",
  "BACK TO TABLE",
  "BASICS",
  "BATTLE VIEW: ON",
  "BUILT DECK",
  "BUY & OPEN / 13 CHIPS",
  "BUY & OPEN / 5 CHIPS",
  "BUY / 12 CHIPS",
  "BUY / 4 SUPPLY",
  "BUY / 5 CHIPS",
  "BUY / 5 SUPPLY",
  "CANCEL",
  "CARD BACKS",
  "CHOOSE ANOTHER JOKER",
  "CHOOSE CARDS >",
  "CHOOSE HERO",
  "CHOOSE UPGRADE",
  "CLEAR SELECTION",
  "CLEAR SQUAD FILTER",
  "CLOSE",
  "COMBAT HISTORY",
  "COMBOS",
  "CONFIRM UPGRADE",
  "CONTENTS",
  "CONTINUE / ENTER",
  "CRT SCREEN: ON",
  "CURSOR PREVIEW",
  "DECK BUILDER",
  "DECK COMBOS / 4 READY",
  "DECK COMBOS / 5 READY",
  "DELETE",
  "DISCARD / 2",
  "DISCARD / 5",
  "DISCARD LOCKED",
  "DONE",
  "EDIT CARDS",
  "END TURN",
  "ENERGY CURVE",
  "ENTER ROUND",
  "ENTER THE ARENA",
  "FIELD GUIDE",
  "FIGHT / SKIP INTRO",
  "FILL WITH SUGGESTIONS",
  "FINISH TURN",
  "FLYING GIBS: ON",
  "FULL EXAMPLE  >",
  "FULLSCREEN: ON",
  "GOT IT / CONTINUE",
  "GUIDE",
  "GUIDED DECK BUILDER",
  "HAMMER / -10",
  "HAMMER / -5",
  "HAMMER USED",
  "OGRE & ODDS CARD BACKS",
  "HELP FINISH / SUGGEST CUTS",
  "HIGH SCORES",
  "HOW THIS WORKS",
  "HOW TO PLAY",
  "JOKER REMINDERS: OFF",
  "JOKERS",
  "JOKERS & SHOP",
  "KEEP",
  "KEEP HAND / START BATTLE",
  "KEEP PLASMA",
  "KEEP PLAYING",
  "KEEP SAVED RUN",
  "LAST DRAW",
  "LEAVE / MAIN MENU",
  "LEGENDARY",
  "LET'S PLAY",
  "MAIN MENU",
  "MAX LEVEL",
  "MENU",
  "MODE TUTORIALS: OFF",
  "MORE SQUADS >",
  "MY DECKS  /  5",
  "MY DECKS / 3",
  "NAMED TEAMS",
  "NEW 5",
  "NEW 73",
  "NEW EMPTY DECK",
  "NEW JOKER",
  "NEW RUN",
  "NEXT",
  "NEXT >",
  "NEXT MATCH",
  "NEXT ROUND",
  "NEXT STAGE",
  "NO CUTS NEEDED / KEEP BUILDING",
  "OLDER >",
  "OPTIONS",
  "PLAY AGAIN",
  "PLAY HELL DECK",
  "PLAY OGRE & ODDS",
  "PLAY SELECTION",
  "PREVIEW UPGRADE",
  "PREVIOUS",
  "PURCHASED",
  "QUIT",
  "RANDOM CARDS",
  "RARE",
  "RELEASE RESERVATION",
  "REMOVE A COPY",
  "RENAME",
  "REPLACE 5 / START BATTLE",
  "REPLACE WITH GOLDEN",
  "REPLAY STAGE",
  "REROLL / 2 CHIPS",
  "RESERVE",
  "RESTART CONTAINMENT",
  "RESTORE STARTER",
  "RESUME OGRE & ODDS",
  "REVIEW >",
  "REVIVE  /  3 SOULS",
  "REVIVE / 3 SOULS",
  "ROUND RULES",
  "RUN INFO",
  "RUN RECAP",
  "SAVE / NAME DECK",
  "SAVE / USE DECK",
  "SAVE DRAFT / RETURN",
  "SAVE FOR NEXT MATCH",
  "SAVE NAME",
  "SAVE SCORE",
  "SAVE UNFINISHED DRAFT",
  "SCREEN SHAKE: ON",
  "SELL / 5 CHIPS",
  "SHOW COLLECTION",
  "SHOW DECK CARDS",
  "SKIP",
  "SKIP COUNT",
  "SKIP PACK",
  "SOLD",
  "SORT",
  "SQUADS / LEVELS",
  "STAGE CARD SHOP",
  "STAGE UNLOCKS",
  "STANDARD *",
  "START NEW RUN",
  "START ROUND",
  "SURGE  /  3 SOULS",
  "SURGE / 3 SOULS",
  "SWIRLING TABLE: OFF",
  "TEXT SIZE: LARGE",
  "TOOLS / HOVER",
  "TOOLS / PINNED",
  "TRADE THIS",
  "UAC STARTER",
  "UPGRADE A COMBO",
  "UPGRADE PACKS",
  "UPGRADE YOUR JOKER",
  "USE DECK"
 ],
 "guided_tutorial": [
  "BACK",
  "BACK TO MENU",
  "CPU WINS",
  "EARLIER",
  "LATER",
  "NEXT",
  "PLAY OGRE & ODDS",
  "SHOW ME",
  "SKIP THIS",
  "TRY AGAIN",
  "YOU WIN"
 ],
 "learning": [
  "HOW TO PLAY",
  "MAIN MENU",
  "NEXT QUESTION",
  "PLAY AGAIN",
  "SEE RESULTS",
  "START LEARNING",
  "TAKE THE QUIZ"
 ]
}
func _initialize()->void: run.call_deferred()
func run()->void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 g.hide()
 AudioServer.set_bus_mute(0,true)
 var count:=0
 for mode in LABELS:
  g.modal=mode
  for label in LABELS[mode]:
   var text: String=g.ui_help.button_help(label)
   assert(not text.is_empty(),"Missing help: "+str(label))
   assert(not "Select this option" in text and not "Grey controls" in text and not "Manage this deck." in text)
   count+=1
 g.modal="home"
 assert("continue" in g.ui_help.button_help("KEEP PLAYING"))
 assert("edition" in g.ui_help.button_help("KEEP GOLDEN"))
 assert("ten" in g.ui_help.button_help("HIGH SCORES"))
 assert("local" in g.ui_help.button_help("SAVE SCORE"))
 assert("Increase" in g.ui_help.button_help("+"))
 assert("Decrease" in g.ui_help.button_help("-"))
 assert(g.ui_help.button_help("UNREGISTERED FUTURE BUTTON").is_empty())
 g.modal="learning"
 assert("quiz" in g.ui_help.button_help("PLAY AGAIN"))
 assert("real run" in g.ui_help.button_help("MAIN MENU"))
 g.modal="hell_meld"
 var m=g.hell_meld
 m.side=0
 m.round_over=false
 m.selected=[]
 m.draw_flights.clear()
 m.banner_age=99
 m.sort_age=1
 assert("Select" in g.ui_help.disabled_reason("PLAY SELECTION"))
 m.side=1
 assert("opponent" in g.ui_help.disabled_reason("SORT"))
 m.side=0
 m.discard_uses[0]=2
 assert("No discards" in g.ui_help.disabled_reason("DISCARD / 0"))
 m.progression.preview_pack=0
 m.progression.preview_tier=0
 m.progression.credits[0]=0
 assert("chips" in g.ui_help.disabled_reason("BUY & OPEN / 5 CHIPS"))
 m.profile.open=true
 assert("card backs" in g.ui_help.button_help("NEXT"))
 print("PASS: ",count," fixed/contextual/dynamic button labels, distinct actions, quiz context, paging context, real disabled reasons and no generic fallback")
 quit()
