class_name Levels
## Campaign and endless level data.
##
## Keys used by PlayPlate.generate_puzzle(): seed, steps, max_visits, size, portals, split, coolants.
## Keys used by Game: name, hint, base_time, step_time (seconds per step), coolant_time.

const COUNT: int = 15

const DEFAULTS: Dictionary = {
	"name": "",
	"hint": "",
	"seed": 1,
	"steps": 20,
	"max_visits": 2,
	"size": Vector2i(5, 5),
	"portals": false,
	"split": false,
	"coolants": 0,
	"coolant_time": 4.0,
	"base_time": 4.0,
	"step_time": 1.0,
}

## English is `name` / `hint`, Polish is `name_pl` / `hint_pl`. Loc picks one.
const CAMPAIGN: Array[Dictionary] = [
	{"name": "THE DUD", "name_pl": "NIEWYPAL", "seed": 1004, "steps": 8, "max_visits": 1, "size": Vector2i(4, 4),
		"step_time": 1.3, "hint": "VISIT EVERY PLATE, THEN FINISH ON D",
		"hint_pl": "WSZYSTKIE PŁYTY, NA KONIEC D"},
	{"name": "WET FIRECRACKER", "name_pl": "MOKRA PETARDA", "seed": 2020, "steps": 11, "max_visits": 2, "size": Vector2i(4, 4),
		"step_time": 1.3, "hint": "A 2 MUST BE VISITED TWICE",
		"hint_pl": "PŁYTĘ Z 2 ODWIEDŹ DWA RAZY"},
	{"name": "ALARM CLOCK", "name_pl": "BUDZIK", "seed": 3025, "steps": 14, "max_visits": 2, "size": Vector2i(5, 4),
		"step_time": 1.28, "hint": "STUCK? PRESS Z TO REWIND ONE STEP",
		"hint_pl": "UTKNĄŁEŚ? WCISKAJ Z, BY COFNĄĆ KROK"},
	{"name": "LUNCHBOX", "name_pl": "ŚNIADANIÓWKA", "seed": 4075, "steps": 18, "max_visits": 2, "size": Vector2i(5, 5),
		"step_time": 1.25, "hint": "MORE FUSE LEFT, MORE STARS",
		"hint_pl": "WIĘCEJ LONTU, WIĘCEJ GWIAZDEK"},
	{"name": "RUDE PARCEL", "name_pl": "NIEMIŁA PACZKA", "seed": 5011, "steps": 22, "max_visits": 3, "size": Vector2i(5, 5),
		"step_time": 1.06},
	{"name": "DOUBLE TROUBLE", "name_pl": "PODWÓJNE KŁOPOTY", "seed": 6002, "steps": 22, "max_visits": 2, "size": Vector2i(6, 5),
		"step_time": 1.03, "portals": true, "hint": "IN ONE PORTAL,\nOUT THE OTHER",
		"hint_pl": "WCHODZISZ PRZEZ JEDEN,\nWYCHODZISZ PRZEZ DRUGI"},
	{"name": "LONG-DISTANCE CALL", "name_pl": "ROZMOWA ZAMIEJSKA", "seed": 7018, "steps": 27, "max_visits": 3, "size": Vector2i(7, 5),
		"step_time": 0.97, "portals": true, "split": true},
	{"name": "GRANDMA'S CAKE", "name_pl": "CIASTO BABCI", "seed": 8022, "steps": 32, "max_visits": 3, "size": Vector2i(6, 6),
		"step_time": 0.9},
	{"name": "COLD FEET", "name_pl": "ZIMNE STOPY", "seed": 9033, "steps": 32, "max_visits": 3, "size": Vector2i(6, 6),
		"step_time": 0.8, "coolants": 1, "hint": "BREAK COOLANT TO WIN SOME FUSE BACK",
		"hint_pl": "ZBIIJ CHŁODZIWO, BY ZYSKAĆ LONT"},
	{"name": "COFFEE MACHINE", "name_pl": "EKSPRES DO KAWY", "seed": 10059, "steps": 38, "max_visits": 3, "size": Vector2i(7, 6),
		"step_time": 0.78, "coolants": 2},
	{"name": "HOT POTATO", "name_pl": "GORĄCY ZIEMNIACZEK", "seed": 11043, "steps": 42, "max_visits": 3, "size": Vector2i(7, 7),
		"step_time": 0.76, "portals": true},
	{"name": "DISCO BALL", "name_pl": "KULA DISCO", "seed": 12280, "steps": 46, "max_visits": 4, "size": Vector2i(7, 7),
		"step_time": 0.71, "base_time": 3.0},
	{"name": "UNLUCKY 13", "name_pl": "PECHOWA 13", "seed": 13010, "steps": 50, "max_visits": 3, "size": Vector2i(9, 7),
		"step_time": 0.65, "base_time": 3.0, "portals": true, "split": true, "coolants": 1},
	{"name": "MONDAY MORNING", "name_pl": "PONIEDZIAŁKOWY RANEK", "seed": 14060, "steps": 55, "max_visits": 4, "size": Vector2i(8, 8),
		"step_time": 0.62, "base_time": 3.0, "coolants": 2},
	{"name": "BIG BERTHA", "name_pl": "WIELKA BERTA", "seed": 15388, "steps": 60, "max_visits": 4, "size": Vector2i(10, 10),
		"step_time": 0.58, "base_time": 3.0, "portals": true, "coolants": 2},
]

const ENDLESS_ADJECTIVES: Array[String] = [
	"RUSTY", "ANGRY", "SMELLY", "SHY", "CHEAP", "HAUNTED", "SPICY", "NERVOUS", "FANCY", "SOGGY",
]
const ENDLESS_NOUNS: Array[String] = [
	"TOASTER", "TEAPOT", "PINATA", "GNOME", "KETTLE", "RADIO", "MELON", "TROMBONE", "SUITCASE", "TURNIP",
]
# Same indices as above; every noun is masculine so the adjectives agree.
const ENDLESS_ADJECTIVES_PL: Array[String] = [
	"RDZAWY", "ZŁY", "ŚMIERDZĄCY", "NIEŚMIAŁY", "TANI", "NAWIEDZONY", "PIKANTNY", "NERWOWY", "WYBREDNY", "MOKRY",
]
const ENDLESS_NOUNS_PL: Array[String] = [
	"TOSTER", "CZAJNIK", "GNOM", "KOCIOŁ", "GŁOŚNIK", "MELON", "TROMBON", "KUFER", "RZEP", "KAPELUSZ",
]


## `index` is 0-based.
static func get_level(index: int) -> Dictionary:
	return CAMPAIGN[clampi(index, 0, COUNT - 1)].merged(DEFAULTS)


## `bomb_number` is 1-based. Every `run_seed` is a different night.
static func get_endless(bomb_number: int, run_seed: int = 0) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([run_seed, bomb_number])

	var adjective_index := rng.randi_range(0, ENDLESS_ADJECTIVES.size() - 1)
	var noun_index := rng.randi_range(0, ENDLESS_NOUNS.size() - 1)

	var step := bomb_number - 1
	var side := mini(4 + floori(step / 3.0), PlayPlate.GRID_SIZE)
	var level := {
		"name": "%s %s" % [ENDLESS_ADJECTIVES[adjective_index], ENDLESS_NOUNS[noun_index]],
		"name_pl": "%s %s" % [ENDLESS_ADJECTIVES_PL[adjective_index], ENDLESS_NOUNS_PL[noun_index]],
		"seed": rng.randi(),
		"steps": mini(10 + step * 3, 64),
		"max_visits": clampi(2 + floori(step / 4.0), 2, 4),
		"size": Vector2i(side, side),
		"step_time": maxf(0.55, 1.2 - step * 0.025),
	}
	if bomb_number >= 4 and rng.randf() < 0.4:
		level["portals"] = true
		level["split"] = side >= 7 and rng.randf() < 0.5
	if bomb_number >= 3 and rng.randf() < 0.5:
		level["coolants"] = rng.randi_range(1, 2)
	return level.merged(DEFAULTS)


## Fuse length for a board that takes `steps` moves.
static func get_fuse_time(level: Dictionary, steps: int) -> float:
	return float(level["base_time"]) + steps * float(level["step_time"])
