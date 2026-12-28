extends Node
## Player-facing text in English and Polish. Autoload: Loc.
##
## Every string the player can read lives here as "key": [English, Polish].
## Screens listen to `language_changed` and ask for the texts again, so the
## switch in the settings takes effect at once, even in a pause menu.

signal language_changed

const EN := "en"
const PL := "pl"

const STRINGS: Dictionary = {
	# --- shared ---
	"common.back": ["BACK", "WRÓĆ"],
	"common.menu": ["MENU", "MENU"],
	"common.next": ["NEXT", "DALEJ"],
	"common.retry": ["RETRY", "OD NOWA"],
	"common.on": ["ON", "WŁ."],
	"common.off": ["OFF", "WYŁ."],
	"common.paused": ["PAUSED", "PAUZA"],
	"common.resume": ["RESUME", "WZNÓW"],
	"common.restart": ["RESTART", "RESTART"],
	"common.settings": ["SETTINGS", "USTAWIENIA"],

	# --- main menu ---
	"menu.play": ["PLAY", "GRAJ"],
	"menu.night_shift": ["NIGHT SHIFT", "NOCNA ZMIANA"],
	"menu.how_to_play": ["HOW TO PLAY", "JAK GRAĆ"],
	"menu.settings": ["SETTINGS", "USTAWIENIA"],
	"menu.credits": ["CREDITS", "AUTORZY"],
	"menu.quit": ["QUIT", "WYJDŹ"],
	"menu.hint.play": ["%d bombs\n%d of %d stars", "%d bomb\n%d z %d gwiazdek"],
	"menu.hint.night_best": ["One life, no end\nBest: %d", "Jedno życie\nRekord: %d"],
	"menu.hint.night_none": ["One life, no end\nNo score yet", "Jedno życie\nBrak wyniku"],
	"menu.hint.how": ["The rules on\none page", "Zasady na\njednej stronie"],
	"menu.hint.settings": ["Volume, shake,\nflashes, screen", "Głośność, drgania,\nbłyski, ekran"],
	"menu.hint.credits": ["Who made what", "Kto co zrobił"],
	"menu.hint.quit": ["Leave it ticking", "Niech tyka dalej"],

	# --- settings ---
	"settings.title": ["SETTINGS", "USTAWIENIA"],
	"settings.music": ["MUSIC", "MUZYKA"],
	"settings.sound": ["SOUND", "DŹWIĘK"],
	"settings.shake": ["SCREEN SHAKE", "DRGANIA EKRANU"],
	"settings.flashes": ["FLASHES", "BŁYSKI"],
	"settings.fullscreen": ["FULLSCREEN", "PEŁNY EKRAN"],
	"settings.screen_mode": ["SCREEN MODE", "TRYB EKRANU"],
	"settings.screen_mirror": ["MIRROR", "LUSTRO"],
	"settings.screen_extended": ["EXTENDED", "DWA EKRANY"],
	"settings.language": ["LANGUAGE", "JĘZYK"],
	"settings.lang_en": ["ENGLISH", "ENGLISH"],
	"settings.lang_pl": ["POLSKI", "POLSKI"],

	# --- level select ---
	"level.title": ["PICK A BOMB", "WYBIERZ BOMBĘ"],
	"level.locked": ["LOCKED", "ZABLOKOWANA"],
	"level.locked_note": ["Defuse bomb %d first", "Najpierw rozbrój bombę %d"],
	"level.not_defused": ["Not defused yet", "Jeszcze nie rozbrojona"],
	"level.stars2_note": ["Finish with %d %% of the fuse for 2 stars", "Skończ z %d%% lontu na 2 gwiazdki"],
	"level.stars3_note": ["Finish with %d %% of the fuse for 3 stars", "Skończ z %d%% lontu na 3 gwiazdki"],
	"level.perfect": ["Perfectly defused", "Rozbrojona perfekcyjnie"],
	"level.default_name": ["BOMB %d", "BOMBA %d"],

	# --- in-game HUD ---
	"hud.plates": ["PLATES", "PŁYTY"],
	"hud.bomb_number": ["BOMB %d/%d", "BOMBA %d/%d"],
	"hud.night_shift": ["NIGHT SHIFT %d", "NOCNA ZMIANA %d"],
	"hud.lit_in": ["LIT IN %d", "ZAPŁON ZA %d"],
	"hud.score": ["SCORE %d", "WYNIK %d"],

	# --- playing, alerts and results ---
	"game.stuck_rewind": ["STUCK!\nREWIND WITH Z", "UTKNĄŁEŚ!\nCOFNIJ KLAWISZEM Z"],
	"game.stuck_no_rewinds": ["STUCK!\nNO REWINDS LEFT", "UTKNĄŁEŚ!\nBEZ COFNIĘĆ"],
	"game.defused": ["DEFUSED!", "ROZBROJONA!"],
	"game.all_clear": ["ALL CLEAR!", "KONIEC GRY!"],
	"game.kaboom": ["KABOOM!", "KABOOM!"],
	"game.fuse_left": ["FUSE LEFT: %.1f S", "LONT: %.1f S"],
	"game.new_best": ["NEW BEST!", "NOWY REKORD!"],
	"game.last_bomb_info": [
		"THAT WAS THE LAST BOMB.\nTHE CITY SLEEPS TONIGHT.\n%d OF %d STARS",
		"TO BYŁA OSTATNIA BOMBA.\nMIASTO ŚPI SPOKOJNIE.\n%d Z %d GWIAZDEK",
	],
	"game.endless_gain": ["+%d POINTS\nSCORE %d", "+%d PKT\nWYNIK %d"],
	"game.endless_rewind": ["+1 REWIND", "+1 COFNIĘCIE"],
	"game.endless_loss": ["SCORE %d\nBOMBS DEFUSED: %d\nBEST %d", "WYNIK %d\nROZBROJONE: %d\nREKORD %d"],
	"game.endless_loss_best": ["SCORE %d\nBOMBS DEFUSED: %d\nNEW BEST!", "WYNIK %d\nROZBROJONE: %d\nNOWY REKORD!"],
	"game.nowhere": ["NOWHERE LEFT TO STEP.", "NIE MA JUŻ GDZIE WEJŚĆ."],
	"game.out_of_fuse": ["OUT OF FUSE.", "LONT SIĘ WYPALIŁ."],
	"game.plates_left_one": ["%d PLATE LEFT", "ZOSTAŁA %d PŁYTA"],
	"game.plates_left_few": ["%d PLATES LEFT", "ZOSTAŁY %d PŁYTY"],
	"game.plates_left_many": ["%d PLATES LEFT", "ZOSTAŁO %d PŁYT"],
	"game.so_close": ["SO CLOSE!", "TAK BLISKO!"],

	# --- how to play ---
	"howto.title": ["HOW TO PLAY", "JAK GRAĆ"],
	"howto.walk": [
		"Walk with arrows, WASD, gamepad or a finger. The start can only be left, once.",
		"Chodź strzałkami, WASD, padem lub palcem. Z pola startu można wyjść tylko raz.",
	],
	"howto.number": [
		"Step on it that many times and it breaks. Break them all!",
		"Wejdź na nią tyle razy, ile wskazuje, a pęknie. Rozwal wszystkie!",
	],
	"howto.goal": ["Finish here before the fuse burns out.", "Skończ tutaj, zanim lont się wypali."],
	"howto.portal": ["Portals: enter one, come out of the other.", "Portale: wejdź w jeden, wyjdź drugim."],
	"howto.coolant": [
		"Coolant: breaking it wins back some time.",
		"Chłodziwo: rozbicie go odzyskuje trochę czasu.",
	],
	"howto.rewind": ["Stuck? Rewind one step (gamepad: X).", "Utknąłeś? Cofnij jeden krok (pad: X)."],

	# --- GamePad Bomb Kit (854x480, 32 px font) ---
	"gp.title": ["BOMB KIT  //  %s", "BOMB KIT  //  %s"],
	"gp.time_left": ["TIME LEFT", "ZOSTAŁO CZASU"],
	"gp.rewinds": ["REWINDS", "COFNIĘCIA"],
	"gp.plates": ["PLATES", "PŁYTY"],
	"gp.rewind": ["REWIND", "COFNIJ"],
	"gp.restart": ["RESTART", "RESTART"],
	"gp.pause": ["PAUSE", "PAUZA"],
	"gp.resume": ["RESUME", "WZNÓW"],

	# --- credits ---
	"credits.title": ["BOMB DEFUSAL", "BOMB DEFUSAL"],
	"credits.game_by": ["Game by nieGRAMotny", "Gra: nieGRAMotny"],
	"credits.engine": ["ENGINE", "SILNIK"],
	"credits.mit": ["Godot Engine, MIT licence", "Godot Engine, licencja MIT"],
	"credits.godot_contributors": [
		"(c) 2014-present Godot Engine contributors",
		"(c) 2014-dziś Godot Engine contributors",
	],
	"credits.juan": ["(c) 2007-2014 Juan Linietsky, Ariel Manzur", "(c) 2007-2014 Juan Linietsky, Ariel Manzur"],
	"credits.fonts": ["FONTS", "CZCIONKI"],
	"credits.boldpixels": ["BoldPixels Font by Yuki (@YukiPixels)", "BoldPixels Font by Yuki (@YukiPixels)"],
	"credits.license_used": ["CC BY-SA 4.0, used unmodified", "CC BY-SA 4.0, bez zmian"],
	"credits.small_text": ["Small text: made for this game", "Mały tekst: zrobiony do tej gry"],
	"credits.music": ["MUSIC", "MUZYKA"],
	"credits.menu_music": ["Menu: \"Retro Mystic\" by Kenney, CC0", "Menu: \"Retro Mystic\", Kenney, CC0"],
	"credits.game_music": ["Game and credits: made for this game", "Gra i napisy: zrobione do tej gry"],
	"credits.sounds": ["SOUNDS", "DŹWIĘKI"],
	"credits.kenney_sounds_1": ["Impact Sounds, Interface Sounds and", "Impact Sounds, Interface Sounds i"],
	"credits.kenney_sounds_2": ["Sci-Fi Sounds by Kenney, CC0", "Sci-Fi Sounds: Kenney, CC0"],
	"credits.other_sounds": ["All other sounds: made for this game", "Pozostałe dźwięki: zrobione do tej gry"],
	"credits.thanks": ["THANK YOU FOR PLAYING", "DZIĘKUJEMY ZA GRĘ"],
	"credits.mind_fuse": ["Mind the fuse.", "Uważaj na lont."],
}

var language: String = EN


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func is_pl() -> bool:
	return language == PL


## `code` is "pl" for Polish, anything else is English.
func set_language(code: String) -> void:
	var wanted: String = PL if code == PL else EN
	if wanted == language:
		return
	language = wanted
	language_changed.emit()


## The text for `key` in the current language.
func t(key: String) -> String:
	var entry: Variant = STRINGS.get(key)
	if entry == null:
		push_warning("Loc: missing text '%s'" % key)
		return key
	return entry[1] if is_pl() else entry[0]


## Level name in the current language ("name" / "name_pl" in the level data).
func level_name(level: Dictionary) -> String:
	if is_pl() and level.has("name_pl"):
		return String(level["name_pl"])
	return String(level.get("name", ""))


## Level hint in the current language ("hint" / "hint_pl" in the level data).
func level_hint(level: Dictionary) -> String:
	if is_pl() and level.has("hint_pl"):
		return String(level["hint_pl"])
	return String(level.get("hint", ""))
