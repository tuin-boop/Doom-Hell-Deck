extends Node2D
const ACTION_HELP := {
	"POKER":"Start or resume your separate Poker run. Take turns against the rival, score Chips × Mult, buy poker-specific Jokers and beat boss rounds.",
	"RESUME POKER":"Resume your saved Poker run. Your Monster Combos run stays separate.",
	"MONSTER COMBOS":"Start or resume Monster Combos, with sets, Flushes, Marches and named teams. Your Poker run stays separate.",
	"RESUME MONSTER COMBOS":"Resume your saved Monster Combos run. Your Poker run stays separate.",
	"POKER RULES":"Read Poker hands, scoring, Joker order, shops and boss rules.",
	"POKER RULES / SPACE":"Read Poker hands, scoring, Joker order, shops and boss rules. Space opens this screen too.",
	"PLAY HAND / ENTER":"Play the selected one to five cards. Poker hands match the printed ranks, not the monster pictures. Select all five cards for a Full House. Cards and Jokers count before your rival's turn.",

	"COIN SHOP":"Open the permanent unlock shop. Earn one coin per 1,000 run points, then unlock Jokers and card backs for future runs.",
	"HIGH SCORES":"See the ten best Ogre & Odds runs saved on this computer, including their scores, stages and player names.",
	"POKER HIGH SCORES":"Open the separate Poker top ten. Name and save your finished run, or browse earlier Poker records.",
	"SAVE SCORE":"Save this finished run to the local high-score board using the name you typed.",
	"START NEW RUN":"Replace the unfinished saved run and start again at stage 1. Your records and unlocked artwork stay.",
	"KEEP SAVED RUN":"Cancel the restart and keep your unfinished run.",
	"PLAY HELL DECK":"Open Hell Deck Alpha, the tactical lane-battle mode.",
	"JOKERS":"Browse the three shop Jokers. Buy one for your build or reserve it while you save chips.",
	"UPGRADE PACKS":"Browse packs for a new Joker, a Joker edition or a permanent combo-family bonus.",
	"NEW JOKER":"Choose a Joker pack and its tier, then buy it to reveal the choices.",
	"UPGRADE YOUR JOKER":"Choose an edition pack to strengthen a Joker you already own.",
	"UPGRADE A COMBO":"Choose a combo pack to add a lasting bonus to one combo family.",
	"ENTER ROUND":"Leave the shop and prepare for the round. Unspent chips and your reserved Joker carry over.",
	"START ROUND":"Begin the round with the bonus, relic and boss objectives shown here.",
	"NEXT ROUND":"Continue to the next round and its shop.",
	"NEXT STAGE":"Finish shopping and start the next stage with your new cards added to your personal deck.",
	"STAGE CARD SHOP":"Browse six special-card offers after clearing the stage. You and the opponent can each buy up to two with Supply.",
	"ADDED TO YOUR DECK":"You already bought this special card. It stays in your personal deck for later rounds.",
	"PREVIEW UPGRADE":"See how the selected edition would change this Joker before confirming.",
	"CONFIRM UPGRADE":"Apply the previewed edition to this Joker. Its normal ability and stored progress stay.",
	"MAX LEVEL":"This Joker already has the strongest version of this edition: level 4.",
	"CHOOSE ANOTHER JOKER":"Return to your Jokers and choose a different target for this edition.",
	"SKIP PACK":"Discard the remaining pack choices and return to the shop. The opening cost is not refunded.",
	"BACK TO PACK CHOICES":"Return to the revealed pack cards without trading away a Joker.",
	"TRADE THIS":"Replace this owned Joker with the pack reward. The old edition and progress are lost, with no sale payout.",
	"SOLD":"This Joker has already been bought from this shop.",
	"PURCHASED":"You already bought this pack type here. It becomes available again in the next round's shop.",
	"RESERVE":"Keep this Joker, its edition and its price through rerolls and later shops. One reservation is free; reserving another replaces it.",
	"RELEASE RESERVATION":"Stop holding this Joker. It stays in the current offers until the next shop refresh.",
	"CARD BACKS":"View the current standard card back.",
	"CARD SKINS":"Open the skin gallery. Preview all seven card styles, choose matching backs, or switch Aspecs between light and dark.",
	"BACK TO POKER":"Close this screen and return to the Poker menu.",
	"BACK TO MONSTERS":"Close this screen and return to the Monster Combos menu.",
	"BACK TO MODES":"Return to the game selector. Both modes keep their own saved runs.",
	"OGRE & ODDS CARD BACKS":"View the current ogre card back used by both players.",
	"CURSOR PREVIEW":"See the new mouse cursors and what each color means. They change automatically as you play.",
	"BACK TO RESULTS":"Close the collection or recap and return to the stage results.",
	"RUN INFO":"Read the current stage, round, turn, run score and recent combo without leaving the table.",
	"TOOLS / HOVER":"Open the table tools. Click to keep the menu open.",
	"TOOLS / PINNED":"Unpin the table tools so the menu can close when the pointer leaves.",
	"CONTENTS":"Return to the Field Guide contents and choose a section.",
	"BASICS":"Read the rules for turns, drawing, discards and extending the table.",
	"COMBOS":"Browse illustrated examples of Sets, Armies, Flushes, Marches and other combos.",
	"NAMED TEAMS":"Browse the exact monster recipes for named teams such as Pain Sandwich.",
	"JOKERS & SHOP":"Read about Jokers, editions, packs, reservations and spending chips.",
	"ROUND RULES":"Read about boss objectives, round bonuses and relics.",
	"STAGE UNLOCKS":"See the combos, stronger rewards and pack tiers that become available at later stages.",
	"FULL EXAMPLE  >":"Open the full Field Guide page for this illustrated combo.",
	"BACK TO OPTIONS":"Return to the game settings.",
	"CONTINUE / ENTER":"Close this boss introduction and continue to the round.",
	"CONTINUE RUN":"Advance to the next stage with your Jokers, chips, editions and upgrades.",
	"RESUME OGRE & ODDS":"Load your unfinished run with its current cards, Jokers, chips, shop choices and turn.",
	"NEW RUN":"Start again at stage 1. If an unfinished run exists, you'll be asked before replacing it. Records and unlocked artwork stay.",
	"SKIP COUNT":"Jump to the finished score tally without changing any points.",
	"SKIP":"Skip the remaining quick-start pages and continue.",
	"LET'S PLAY":"Finish the quick start and launch the selected mode.",
	"DONE":"Close these instructions and return to the menu.",
	"START LEARNING":"Open the guided tutorial and practice the rules with hands you can play.",
	"TAKE THE QUIZ":"Start ten random combo questions. Each has four answers and an explanation; there is no timer.",
	"NEXT QUESTION":"Keep your answer and deal the next quiz hand. The quiz waits until you click.",
	"SEE RESULTS":"Finish the quiz and see how many of the ten questions you answered correctly.",
	"MENU":"Open the match menu. You can return to play without leaving the battle.",
	"ARMORY":"Open your card collection and deck-building tools.",
	"END TURN":"End your turn and let the monsters fight. The opponent then takes its turn.",
	"ATTACKING...":"The current battle is resolving. Wait for the attacks and animations to finish.",
	"COMBAT HISTORY":"Read the recent battle actions, damage, shields and other effects.",
	"ENERGY CURVE":"Show how many cards your deck has at each Energy cost.",
	"SQUADS / LEVELS":"Browse monster squads, their required members and the bonuses from leveling them.",
	"< NEWER":"Show newer entries in the combat history.",
	"OLDER >":"Show older entries in the combat history.",
	"BACK TO BUILDING":"Close the Energy curve and return to deck building.",
	"< PREVIOUS":"Show the previous page.",
	"< PREV":"Show the previous page of cards.",
	"NEXT >":"Show the next page of cards.",
	"MORE SQUADS >":"Show the next page of monster squads.",
	"BACK TO BATTLE":"Close this panel and return to the current battle.",
	"BACK TO ARMORY":"Close the combo examples and return to the Armory.",
	"CLEAR SQUAD FILTER":"Show the full collection instead of only cards belonging to the selected squad.",
	"SHOW COLLECTION":"Show every card in your collection.",
	"SHOW DECK CARDS":"Show only cards used by the current deck.",
	"REMOVE A COPY":"Remove one copy of the selected card from this deck.",
	"SAVE / USE DECK":"Save this legal 20-card deck and use it for the next Hell Deck battle.",
	"SAVE DRAFT / RETURN":"Save the unfinished deck for later and return. It cannot be used in battle until it meets the deck rules.",
	"RESTORE STARTER":"Replace the cards in this working deck with the starter deck.",
	"ALL CARDS":"Switch the collection filter to show the full card catalog.",
	"SAVE NAME":"Save the name you entered for this deck.",
	"CANCEL":"Cancel this edit or choice and return without applying it.",
	"KEEP":"Cancel the deletion and keep this deck.",
	"DELETE":"Delete the selected saved deck. The collection cards themselves are kept.",
	"EDIT CARDS":"Open the selected deck so you can change its cards.",
	"GUIDE":"Open the guided builder for the selected deck.",
	"USE DECK":"Choose this legal deck for the next Hell Deck battle.",
	"RENAME":"Edit the name of the selected deck.",
	"NEW EMPTY DECK":"Create an empty deck that you can fill from your collection.",
	"UAC STARTER":"Create a deck using the UAC starter cards.",
	"GUIDED DECK BUILDER":"Build a deck step by step, with squad suggestions, card choices and a final rules check.",
	"HOW THIS WORKS":"Read the explanation for the current deck-building step.",
	"CHOOSE CARDS >":"Continue to choosing the cards for your deck.",
	"FILL WITH SUGGESTIONS":"Add suggested cards to fill the remaining spaces in your working deck.",
	"APPLY CUTS / KEEP BUILDING":"Remove the suggested excess cards and return to card selection.",
	"NO CUTS NEEDED / KEEP BUILDING":"Return to choosing cards; the builder has no cuts to apply.",
	"SAVE / NAME DECK":"Save this legal deck and choose its name.",
	"SAVE UNFINISHED DRAFT":"Save this work for later. You can finish its missing cards or fix its budget before playing it.",
	"< SQUADS":"Return to choosing a squad for this deck.",
	"< CHOOSE CARDS":"Return to the card-selection step.",
	"REVIEW >":"Check the deck's card count, budget and squad bonuses before saving.",
	"HELP FINISH / SUGGEST CUTS":"Review what is missing or over budget and suggest changes to finish the deck.",
	"GOT IT / CONTINUE":"Close this explanation and continue building.",
	"ENTER THE ARENA":"Confirm this hero and continue to your first battle.",
	"SAVE FOR NEXT MATCH":"Save this hero choice for the next battle.",
	"NEXT MATCH":"Choose the setup for your next Hell Deck battle.",
	"RESTART CONTAINMENT":"Start another Hell Deck battle after defeat.",
	"FIGHT / SKIP INTRO":"Skip the matchup introduction and begin the battle.",
	"ALL":"Show cards of every rarity.",
	"CLOSE":"Close this collection and return to the previous screen.",
}
var game
var title := ""
var body := ""
var sections: Array = []
var key := ""
var age := 0.0
var last_key := ""
var scroll_line := 0
var scroll_max := 0
var above_card := false
var anchor_rect := Rect2()
var pinned_top := false
func _input(event: InputEvent) -> void:
	if body=="" or age<0.4 or scroll_max==0: return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN: scroll_line = mini(scroll_max,scroll_line+3)
		elif event.button_index==MOUSE_BUTTON_WHEEL_UP: scroll_line = maxi(0,scroll_line-3)
		else: return
		get_viewport().set_input_as_handled()
func _ready() -> void:
	z_index = 100
func reset() -> void:
	sections.clear()
	pinned_top = false
	above_card = false
	title = ""
	body = ""
	key = ""
func offer(rect: Rect2, heading: String, explanation: String, above := false) -> void:
	if rect.has_point(game.get_global_mouse_position()):
		pinned_top = false
		sections.clear()
		above_card = above
		anchor_rect = rect
		title = preload("res://scripts/monster_families.gd").display_text(heading)
		body = preload("res://scripts/monster_families.gd").display_text(explanation)
		key = str(rect)+heading
func offer_sections(rect: Rect2, heading: String, content: Array) -> void:
	if rect.has_point(game.get_global_mouse_position()):
		pinned_top = false
		above_card = false
		title = preload("res://scripts/monster_families.gd").display_text(heading)
		body = "rich"
		sections = content.duplicate(true)
		for section in sections: section.text=preload("res://scripts/monster_families.gd").display_text(section.text)
		key = str(rect)+heading
func offer_bonus(rect: Rect2, heading: String, explanation: String, bonus: String, above := true) -> void:
	offer(rect,heading,explanation,above)
	if rect.has_point(game.get_global_mouse_position()) and not bonus.is_empty():
		sections = [{"text":bonus,"color":Color.WHITE,"rainbow":true},{"text":body,"color":Color("e5ebdf")}]

func pin_card_info(info: Dictionary) -> void:
	pinned_top = true
	above_card = false
	title = info.heading
	body = info.body
	key = "poker-card/"+title+body+info.bonus
	sections.clear()
	if not info.bonus.is_empty():
		sections=[{"text":info.bonus,"color":Color.WHITE,"rainbow":true},{"text":body,"color":Color("e5ebdf")}]

func tooltip_position(width: float,height: float,mouse: Vector2) -> Vector2:
	if pinned_top:return Vector2((1440-width)/2.0,28)
	if above_card and anchor_rect.position.y>150:
		return Vector2(clampf(anchor_rect.get_center().x-width/2.0,10,1440-width-10),maxf(10,anchor_rect.position.y-height-18))
	return Vector2(clampf(mouse.x+20,10,1440-width-10),clampf(mouse.y+24,10,930-height))
func _process(delta: float) -> void:
	if key!=last_key:
		age = 0
		scroll_line = 0
		last_key = key
	else: age += delta
	queue_redraw()
func _draw() -> void:
	if body=="" or age<0.4: return
	var body_size: int = game.readable_size(18)
	var line_height := body_size+7
	var tooltip_width := 535
	var max_lines := mini(24,int(790.0/line_height))
	if pinned_top:max_lines=mini(max_lines,12)
	if above_card and anchor_rect.position.y>150:
		max_lines = mini(max_lines,maxi(1,int((anchor_rect.position.y-110)/line_height)))
	var lines: Array = []
	var content: Array = sections if not sections.is_empty() else [{"text":body,"color":Color("e5ebdf")}]
	for section in content:
		if not lines.is_empty() and not sections.is_empty(): lines.append({"text":"","color":Color.WHITE})
		for paragraph in str(section.text).split("\n"):
			var line := ""
			for word in paragraph.split(" "):
				var candidate := word if line=="" else line+" "+word
				if line!="" and game.font.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,body_size).x>tooltip_width-36:
					lines.append({"text":line,"color":section.color,"rainbow":section.get("rainbow",false)})
					line = word
				else: line = candidate
			if line!="": lines.append({"text":line,"color":section.color,"rainbow":section.get("rainbow",false)})
	scroll_max = maxi(0,lines.size()-max_lines)
	scroll_line = mini(scroll_line,scroll_max)
	var visible_lines: Array = lines.slice(scroll_line,scroll_line+max_lines)
	var height := 62+visible_lines.size()*line_height+(25 if scroll_max>0 else 0)
	var mouse: Vector2 = game.get_global_mouse_position()
	var pos := tooltip_position(tooltip_width,height,mouse)
	draw_rect(Rect2(pos+Vector2(4,5),Vector2(tooltip_width,height)),Color(0,0,0,0.6))
	draw_rect(Rect2(pos,Vector2(tooltip_width,height)),Color("101e22"))
	draw_rect(Rect2(pos,Vector2(tooltip_width,height)),Color("edb665"),false,2)
	var heading: String = "AUTOMATIC TUTORIALS" if "DON'T SHOW TUTORIALS" in title else title
	var heading_size: int=game.readable_size(20)
	while heading_size>12 and game.font.get_string_size(heading,HORIZONTAL_ALIGNMENT_LEFT,-1,heading_size).x>tooltip_width-30:
		heading_size-=1
	draw_string(game.font,pos+Vector2(15,28),heading,HORIZONTAL_ALIGNMENT_LEFT,-1,heading_size,Color("ffd482"))
	for i in visible_lines.size():
		var line: Dictionary = visible_lines[i]
		var origin := pos+Vector2(15,55+i*line_height)
		if line.get("rainbow",false):
			for letter in str(line.text).length():
				var character: String = str(line.text).substr(letter,1)
				draw_string(game.font,origin,character,HORIZONTAL_ALIGNMENT_LEFT,-1,body_size,Color.from_hsv(fposmod(game.clock*0.18+letter*0.035,1.0),0.65,1))
				origin.x += game.font.get_string_size(character,HORIZONTAL_ALIGNMENT_LEFT,-1,body_size).x
		else: draw_string(game.font,origin,line.text,HORIZONTAL_ALIGNMENT_LEFT,-1,body_size,line.color)
	if scroll_max>0: draw_string(game.font,pos+Vector2(15,height-12),"SCROLL / %d-%d OF %d" % [scroll_line+1,mini(scroll_line+max_lines,lines.size()),lines.size()],HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("ffd482"))
func button_help(text: String) -> String:
	var specific:=specific_button_help(text)
	if not specific.is_empty(): return specific
	if game.modal=="guided_tutorial":
		var tutorial_help := {
	"NEXT":"Read at your own pace. Click to continue to the next page.",
			"TRY AGAIN":"Start this step over with a fresh hand.",
			"SKIP THIS":"Go to the next chapter. You can come back later.",
			"SHOW ME":"I'll select the cards for you. Drag them to the table when you're ready.",
			"BACK TO MENU":"Head back to the menu. Your place in the tutorial is saved.",
			"BACK":"Go back one chapter.",
			"EARLIER":"Show the earlier chapters.",
			"LATER":"Show the later chapters."
		}
		if tutorial_help.has(text): return tutorial_help[text]
	var lookup := {
	"HELL DECK":"Tactical battles with heroes, weapons and squads. Choose a built deck or random cards next.",
	"HOW TO PLAY":"Choose the guided tutorial or a random combo quiz for Ogre & Odds. Hell Deck has its own quick start.",
	"EXIT TRAINING":"Return to the main menu.",
	"NEXT LESSON":"Continue after completing this practice goal.",
	"RETRY":"Reset the current practice lesson.",
	"SKIP LESSON":"Move on without completing the current practice goal.",
	"SHOW ME":"Select the cards that meet this practice goal. You still choose when to play them.",
	"OGRE & ODDS":"An endless saved run of best-of-five stages. Win stages to continue with your build and unlock higher pack tiers. Lose a stage and the run ends. Points build your high score.",
	"JOKER COLLECTION":"Browse all support Jokers. Hover each card for its exact effect. Your personal Jokers stay active throughout the match.",
	"MATCH POWERS":"Inspect the shared Match Bonus, enhanced cards, your hand upgrades, and your personal Joker effects.",
	"COMBINATIONS":"Illustrated examples of every combination. This guide does not solve your hand.",
	"FIELD GUIDE":"Illustrated examples of every combination. This guide does not solve your hand.",
	"PLAY SELECTION":"Commit your selected cards. They must form a new combination or extend the combo on the table. Invalid attempts keep your cards.",
	"DRAW / PASS":"Click this button or the deck to draw at least one card, refilling your hand to three if needed and stock allows. Clear the table and end your turn. Extra-draw Jokers add to this refill. You may pass even with a legal play.",
	"SORT":"Cycle through Value, Suit and Monster sorting. A brief message shows the applied sort. Selected cards stay selected.",
	"SORT HAND":"Cycle through Value, Suit and Monster sorting. Selected cards stay selected.",
	"CLEAR SELECTION":"Deselect all cards without playing them.",
	"CHOOSE ROUTE":"Open the next-round choices. You and CPU alternate route control; each chooses their own +5 combo-family upgrade. Upgrades last the run. The shared mutation, relic and boss last only the next round. Past points never change.",
	"CHOOSE UPGRADE":"Choose a personal +5 family upgrade for the rest of the run. You and CPU alternate choosing the next battlefield. Past scores do not change.",
	"OPTIONS":"Change master volume, fullscreen and battle presentation.",
	"BUILT DECK":"Start a battle using your selected saved deck.",
	"RANDOM CARDS":"Start a battle with freshly randomized decks for both sides.",
	"DECK BUILDER":"Create or edit a 20-card deck within its points budget.",
	"CHOOSE HERO":"Choose your hero and their special ability.",
	"MAIN MENU":"Return to the game-mode menu. An unfinished match asks for confirmation before ending.",
	"LEAVE / MAIN MENU":"Return to the main menu. Ogre & Odds saves your run for resuming; Hell Deck ends the current battle.",
	"KEEP PLAYING":"Close the warning and continue your current match.",
	"PLAY AGAIN":"Begin a fresh run. Run upgrades and powers reset.",
	"RESUME OGRE & ODDS":"Resume your saved run with the same cards, Jokers, chips, pack choices and current turn.",
	"PLAY OGRE & ODDS":"Start an endless run. Win best-of-five stages; defeat ends the run. Saves automatically.",
	"CONTINUE RUN":"Advance to the next stage. Keep Jokers, editions, chips and upgrades. Stage scores reset; run score continues.",
	"REPLAY STAGE":"An exactly tied stage can be replayed with your build intact.",
	"NEW RUN":"Start again from stage 1. Your high score, unlocked card backs and pack tiers are kept.",
	"BACK TO SHOP":"Close the preview without buying anything.",
	"RUN RECAP":"See your build performance and strongest play.",
	"PACK PURCHASED":"Already purchased in this shop. Each type may be bought once per round, across all tiers.",
	"PAUSE":"Pause the music without changing the current song.",
	"PLAY":"Start the round when you are ready.",
	"NEXT":"Read at your own pace. Click to continue to the next page.",
	"PLAY ALBUM IN ORDER":"Play the selected album in track order, looping back to its first song at the end.",
	"SHUFFLE THIS ALBUM":"Choose random songs only from the selected album, avoiding immediate repeats.",
	"SHUFFLE ALL MUSIC":"Choose from all installed music, avoiding immediate repeats.",
	"QUIT":"Close the game.",
	"BACK TO TABLE":"Close this panel and return to your cards.",
	"PREVIOUS":"View the previous guide page.",
	"BACK":"Return to the previous menu.",
	"BACK TO MAIN MENU":"Return to the game-mode selection screen."
	}
	if "DON'T SHOW TUTORIALS" in text:
		return "Checked: skip tutorials when starting a game. Unchecked: show the tutorial before playing. You can still open How to Play from the main menu."
	var label := text.trim_prefix("* ")
	if lookup.has(label): return lookup[label]
	if game.modal=="hell_meld" and game.hell_meld.power_panel:
		if game.hell_meld.round_over:
			for family in game.hell_meld.FAMILY_NAMES:
				if game.hell_meld.FAMILY_NAMES[family]==label: return game.hell_meld.FAMILY_HELP[family]+" Earn +5 extra points each time you play or extend this family. Stacks for the rest of this match."
	if label=="+" or label=="-": return "Adjust this volume setting."
	if "ALBUMS" in label: return "Browse another page of albums. Click an album to start listening."
	if "TRACKS" in label: return "Browse another page of tracks in the selected album. Click a song to play it."
	if "FULLSCREEN" in label: return "Toggle between fullscreen and a window."
	if "BATTLE VIEW" in label: return "Toggle the cinematic side-view combat animations."
	return ""
func specific_button_help(text: String) -> String:
	var label:=text.strip_edges().trim_prefix("* ").trim_suffix(" *")
	if label.is_empty(): return ""
	if game.modal=="poker":
		if label.begins_with("DISCARD"):return "Replace up to five selected cards without spending a scoring play. Each discard action uses one of your remaining discards."
		if label.begins_with("SORT /"):return "Switch your hand between rank order and suit order."
		if label.begins_with("REROLL /"):return "Refresh only your six shop offers. Pay the displayed money; your two-purchase limit stays the same."
		if label=="START ROUND":return "Finish shopping. The rival buys from their own matching offers, then both decks are shuffled for the next round."
		if label=="NEXT STAGE":return "Advance to a fresh best-of-five stage. Keep your deck, hand levels, Jokers and money."
		if label=="NEXT ROUND / SHOP":return "Visit the shared shop before the next round."
		if label=="MENU / ESC":return "Pause Poker. Resume, read the rules, start a new Poker run or save and return to the main menu."
		if label=="SAVE / MAIN MENU" or label=="MAIN MENU":return "Save this Poker run and return to mode selection."
		if label=="NEW POKER RUN":return "Start again at stage one after confirming. Only your Poker run is replaced."
		if label=="GOT IT / CONTINUE":return "Close these Poker rules and return to the game or menu."
		if label=="KEEP THIS RUN":return "Cancel the restart and return to your current Poker run."
	if game.modal=="learning":
		if label=="PLAY AGAIN": return "Try another ten-question quiz with fresh hands and shuffled answers. Your score starts at zero."
		if label=="HOW TO PLAY": return "Return to the learning menu to choose the tutorial or another quiz."
		if label=="MAIN MENU": return "Leave practice and return to the main menu. Your real run stays as it is."
	if game.modal=="guided_tutorial":
		var training: Dictionary={
			"PLAY SELECTION":"Play the selected practice cards to try this lesson's combo.",
			"ROLL 8 PRACTICE PLAYS":"Run eight Lucky Ogre attempts and see how often its bonus triggers.",
			"UPGRADE GOLDEN":"Apply the Golden edition in this practice example and see how its bonus changes.",
			"KEEP SELECTED":"Keep the Joker you selected from this practice pack.",
			"TRADE THE BARREL":"Swap the Barrel for the chosen practice Joker. This doesn't change your real build.",
			"BREAK THE TABLE":"Use the practice hammer to clear the table for 10 round points and keep your turn.",
			"YOU WIN":"Choose you as the stage winner in this practice question.",
			"CPU WINS":"Choose the opponent as the stage winner in this practice question.",
			"BACK TO MENU":"Leave the tutorial. Your completed lessons and place are saved."
		}
		if training.has(label): return training[label]
	if label=="MAIN MENU" and game.frontend.scores_open: return "Close the high-score board and return to the main menu."
	if label=="MAIN MENU" and game.hell_meld.progression.active: return "Return to the main menu. Your unfinished run, chips and current shop choices are saved."
	if label in ["PREVIOUS","NEXT"]:
		var direction: String="previous" if label=="PREVIOUS" else "next"
		if game.hell_meld.profile.open: return "Show the "+direction+" page of card backs."
		if game.hell_meld.support.library: return "Show the "+direction+" page of the Joker collection."
		if game.hell_meld.guide: return "Show the "+direction+" page in this Field Guide section."
	if label=="+": return "Increase this volume setting."
	if label=="-": return "Decrease this volume setting."
	if ACTION_HELP.has(label): return ACTION_HELP[label]
	var settings: Dictionary={
		"JOKER REMINDERS:":"Turn helpful reminders about your Jokers on or off.",
		"SCREEN SHAKE:":"Turn impact shakes on or off. Scoring and damage stay the same.",
		"GEM PARTICLES:":"Show or hide the spinning gemstone particles during scoring effects.",
		"MODE TUTORIALS:":"Show or skip the quick start when launching Hell Deck. How to Play stays available from the menu.",
		"CARD ART:":"Choose Monsters, Classic, Tuin Edition, Crisp, PixelCards or Aspecs. Crisp uses the supplied pixel cards with sharp nearest-neighbour rendering and three matching backs. Your choice is remembered.",
		"BACK:":"Cycle the Crisp deck's Red, Lattice and Blue backs. Changes every Poker card back, including dealing and shuffling. Your choice is remembered.",
		"CRT SCREEN:":"Turn the scanlines and retro screen treatment on or off.",
		"SWIRLING TABLE:":"Switch the animated swirling background on or off.",
		"TEXT SIZE:":"Cycle through Standard, Large and Extra Large text.",
		"FULLSCREEN:":"Switch between a fullscreen display and a window.",
		"BATTLE VIEW:":"Turn the side-view battle animations on or off."
	}
	for prefix in settings:
		if label.begins_with(prefix): return settings[prefix]
	if label in ["STANDARD","RARE","LEGENDARY"] and game.modal not in ["deck_guide","collection"]:
		return "Preview the "+label.to_lower()+" tier of this pack. Selecting a tier doesn't spend chips; Buy & Open does."
	if label in ["COMMON","UNCOMMON","RARE","EPIC","LEGENDARY","MYTHIC"]: return "Show only "+label.to_lower()+" cards in the builder."
	if label.begins_with("REROLL / "): return "Pay the displayed chips to replace unreserved shop Jokers. Your reserved Joker stays; the next reroll costs one more chip."
	if label.begins_with("BUY & OPEN / "): return "Spend the displayed chips to open this pack and reveal your choices. You can buy each pack type once per shop."
	if label.begins_with("BUY / ") and label.ends_with("SUPPLY"): return "Spend the displayed Supply to add this special card to your personal deck. You can buy two cards after each cleared stage."
	if label.begins_with("BUY / "): return "Spend the displayed chips to buy this Joker. You need enough chips and a free Joker slot."
	if label.begins_with("SELL / "): return "Sell this Joker for the displayed chips and free its slot. Its edition and stored progress are lost."
	if label.begins_with("KEEP ") and label.trim_prefix("KEEP ") in ["STANDARD","BLOODSTAINED","GOLDEN","PLASMA","HOLOGRAPHIC","HAUNTED","INFERNAL","FROZEN","VOID"]: return "Keep the current edition and return to the upgrade preview without replacing it."
	if label.begins_with("REPLACE WITH "): return "Replace the current edition with the one shown. The Joker's normal ability and progress stay."
	if label.begins_with("MY DECKS"): return "Browse, name, edit or choose your saved Hell Deck decks."
	if label.begins_with("DECK COMBOS /"): return "See which squad combos the current deck can assemble and the cards each one needs."
	if label.begins_with("NEW ") and label.substr(4).is_valid_int(): return "Show the newer expansion cards in the collection."
	if label.begins_with("DISCARD"): return "Replace the selected cards with the same number from your deck. Two uses per round; it keeps your turn. Negative cards cannot be discarded."
	if label in ["LAST DRAW","FINISH TURN","DRAW USED"]: return preload("res://scripts/final_play.gd").help(game.hell_meld,0)
	if label.begins_with("HAMMER"): return "Smash the table and keep your turn. Once per round; costs up to 10 round points."
	if label.begins_with("SURGE"): return "Spend 3 Souls to gain 2 Energy this turn."
	if label.begins_with("REVIVE"): return "Spend 3 Souls to bring the most recently fallen friendly monster back at half Health. Requires a ready Arch-Vile and an empty lane."
	if label.begins_with("REPLACE ") and label.ends_with("START BATTLE"): return "Replace the marked opening cards, then begin the battle. You get one opening redraw."
	if label=="KEEP HAND / START BATTLE": return "Keep all five opening cards and begin the battle."
	if label.begins_with("OPEN PACK /"): return "Open the practice pack and reveal the Joker choices. Your real chips aren't spent."
	if label.ends_with(" +5"):
		if game.modal=="guided_tutorial": return "Try the +5 "+label.trim_suffix(" +5").to_lower()+" upgrade in this practice example."
		return "Choose a lasting +5 bonus for the "+label.trim_suffix(" +5").to_lower()+" combo family."
	if label=="CHOOSE UPGRADE": return "Keep this combo-family bonus for the rest of the run. Matching new plays and extensions both receive it."
	return ""

func disabled_reason(text: String) -> String:
	var label:=text.strip_edges().trim_suffix(" *")
	if game.modal=="poker":
		var p=game.poker
		if label.begins_with("REROLL"):return "You need enough shop money and at least one purchase left."
		if p.phase=="counting":return "Let the current hand finish counting. Hold left-click to speed it up."
		if p.side!=0 or p.autoplay:return "Wait for your turn, or turn off AI vs AI to take control."
		if p.selected.is_empty():return "Select one to five cards first."
		if label.begins_with("DISCARD") and p.discards[0]<=0:return "No discards remain this round. Play a hand instead."
		return "This action is unavailable right now."
	if game.busy: return "Wait for the current battle animation to finish."
	if game.modal=="learning": return "Wait for the cards to finish dealing."
	if game.modal=="guided_tutorial":
		if label=="NEXT": return "Finish this practice step before moving on."
		if game.guided_tutorial.sandbox!=null and game.guided_tutorial.sandbox.sort_age<0.75: return "Let the cards finish moving first."
		return "This practice action is finished; use Next or Try Again."
	if label=="MAX LEVEL": return "This edition is already at level 4. Choose another Joker."
	if label=="SOLD": return "This shop copy has already been bought."
	if label in ["PURCHASED","PACK PURCHASED"]: return "You can buy this pack type again in the next round's shop."
	if label=="ADDED TO YOUR DECK": return "This offer has already been added to your personal deck."
	var m=game.hell_meld
	if label in ["STANDARD","RARE","LEGENDARY"] and m.run.enabled:
		var stage: int=2 if label=="RARE" else 4 if label=="LEGENDARY" else 1
		return "Reach stage %d to unlock this pack tier permanently."%stage
	if label.begins_with("BUY & OPEN") and m.progression.preview_pack>=0:
		return m.progression.pack_reason(m,m.progression.preview_pack,m.progression.preview_tier)
	if label in ["RESERVE","RELEASE RESERVATION"]: return "Only an unsold Joker you don't already own can be reserved."
	if game.modal=="hell_meld" and (label in ["PLAY SELECTION","SORT","DRAW / PASS","LAST DRAW","FINISH TURN"] or label.begins_with("DISCARD") or label.begins_with("HAMMER")):
		if m.table_completion.active: return "Wait for the Combo Complete effect to finish."
		if m.round_over: return "This round has ended. Continue to the next round or results."
		if m.side!=0: return "Wait for your opponent to finish their turn."
		if label=="PLAY SELECTION" and m.selected.is_empty(): return "Select the cards you want to play first."
		if label.begins_with("DISCARD"): return preload("res://scripts/hand_discard.gd").issue(m,0,m.selected)
		if m.banner_age<m.reveal_duration(): return "Wait for the current combo's points to finish counting."
		if not m.draw_flights.is_empty(): return "Wait for the drawn cards to reach your hand."
		if label=="SORT": return "Finish dragging and let the cards settle before sorting again."
	if label.begins_with("SURGE") or label.begins_with("REVIVE"):
		if game.ended: return "This battle has ended."
		if game.souls<3: return "You need 3 Souls to use this."
		if label.begins_with("REVIVE"):
			if game.grave.is_empty(): return "No friendly monster has fallen yet."
			if not game.friendly.has({}): return "You need an empty friendly lane."
			return "Your Arch-Vile must be ready; its revive has a two-turn cooldown."
	if label=="END TURN": return "Wait for the current battle to finish resolving."
	return ""
