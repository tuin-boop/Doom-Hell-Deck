extends RefCounted
const SOURCE=preload("res://assets/fonts/m6x11plus.ttf")
static var card_font: Font

static func face() -> Font:
	if card_font==null:
		var source: FontFile=SOURCE.duplicate()
		source.antialiasing=TextServer.FONT_ANTIALIASING_GRAY
		source.hinting=TextServer.HINTING_NONE
		source.subpixel_positioning=TextServer.SUBPIXEL_POSITIONING_DISABLED
		card_font=source
	return card_font
