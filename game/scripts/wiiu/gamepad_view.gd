class_name GamepadView
extends Control
## Second-screen view for the Nintendo Wii U GamePad (854x480).
##
## Shown only on the GamePad while a bomb is running. The TV keeps the whole
## puzzle; the GamePad becomes a "bomb kit": a three-times larger live copy of
## the bomb, a big readable timer, the remaining rewinds and plates, the hint
## and touch buttons for Rewind, Restart and Pause.
##
## On PC and in a browser this view is never shown (the Cafe singleton does not
## exist there), so the desktop and web builds keep working unchanged.

signal rewind_pressed
signal restart_pressed
signal pause_pressed

const VIEW_SIZE := Vector2(854, 480)
const WALL := Color("918b8c")
const FLOOR := Color("7d7675")
const FLOOR_LINE := Color("6b615e")
const FLOOR_Y: float = 368.0
const OUTLINE := Color("24211a")
const DIM := Color("acacac")
const FONT: Font = preload("res://assets/BoldPixels.ttf")
const THEME: Theme = preload("res://resources/ui_theme.tres")

## Radii of the banded light around the fuse, in GamePad pixels.
const BANDS: Array[Dictionary] = [
	{"radius": 390.0, "color": Color("999190")},
	{"radius": 260.0, "color": Color("a59a94")},
	{"radius": 150.0, "color": Color("b8a899")},
	{"radius": 76.0, "color": Color("d6bd9b")},
]

## The same spot the bomb occupies in the 240-pixel-high game, scaled 3x so
## the whole fuse and ball fit the 480-pixel GamePad screen.
const BOMB_POS := Vector2(88, 8)
const BOMB_SCALE: float = 3.0
const PANEL_X: float = 332.0
const PANEL_W: float = 496.0

var _bomb: Bomb
var _world_layer: CanvasLayer
var _ui_layer: CanvasLayer

var _number_label: Label
var _timer_label: Label
var _title_label: Label
var _rewinds_title: Label
var _plates_title: Label
var _rewinds_value: Label
var _plates_value: Label
var _hint_label: Label
var _rewind_button: Button
var _restart_button: Button
var _pause_button: Button

var _active: bool = false
var _paused: bool = false
var _light_pos: Vector2 = Vector2(184, 34)
var _flicker: float = 0.0
var _next_flicker: float = 0.0


func _ready() -> void:
	name = "GamepadView"
	# Keeps running while the tree is paused so the PAUSE button can say RESUME.
	process_mode = Node.PROCESS_MODE_ALWAYS
	position = Vector2.ZERO
	size = VIEW_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = THEME

	_world_layer = CanvasLayer.new()
	_world_layer.layer = 1
	add_child(_world_layer)

	_bomb = preload("res://scenes/bomb/bomb.tscn").instantiate()
	_bomb.position = BOMB_POS
	_bomb.scale = Vector2(BOMB_SCALE, BOMB_SCALE)
	_bomb.visible = false
	# The picture of the bomb freezes with the game while the pause menu is open.
	_bomb.process_mode = Node.PROCESS_MODE_PAUSABLE
	_world_layer.add_child(_bomb)

	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 2
	add_child(_ui_layer)

	_number_label = _make_label(Loc.t("gp.title") % "", Vector2(PANEL_X, 14.0), Vector2(PANEL_W, 36.0), 32, DIM)
	_timer_label = _make_label("0.0", Vector2(PANEL_X - 4.0, 48.0), Vector2(PANEL_W + 8.0, 112.0), 96, Color.WHITE)
	_title_label = _make_label(Loc.t("gp.time_left"), Vector2(PANEL_X, 158.0), Vector2(PANEL_W, 32.0), 32, DIM)

	_rewinds_title = _make_label(Loc.t("gp.rewinds"), Vector2(PANEL_X, 212.0), Vector2(200.0, 32.0), 32, DIM)
	_rewinds_value = _make_label("3", Vector2(PANEL_X, 242.0), Vector2(140.0, 64.0), 64, Color("fafafa"))

	_plates_title = _make_label(Loc.t("gp.plates"), Vector2(PANEL_X + 196.0, 212.0), Vector2(200.0, 32.0), 32, DIM)
	_plates_value = _make_label("0", Vector2(PANEL_X + 196.0, 242.0), Vector2(140.0, 64.0), 64, Color("f8d878"))

	_hint_label = _make_label("", Vector2(PANEL_X, 310.0), Vector2(PANEL_W, 80.0), 32, Color("fafafa"))
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_label.max_lines_visible = 2
	_hint_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	_rewind_button = _make_button(Loc.t("gp.rewind"), Vector2(PANEL_X, 404.0), Vector2(164.0, 56.0))
	_rewind_button.pressed.connect(func() -> void: rewind_pressed.emit())
	_restart_button = _make_button(Loc.t("gp.restart"), Vector2(PANEL_X + 172.0, 404.0), Vector2(164.0, 56.0))
	_restart_button.pressed.connect(func() -> void: restart_pressed.emit())
	_pause_button = _make_button(Loc.t("gp.pause"), Vector2(PANEL_X + 344.0, 404.0), Vector2(152.0, 56.0))
	_pause_button.pressed.connect(func() -> void: pause_pressed.emit())

	Loc.language_changed.connect(_refresh_language)
	deactivate()
	_preview_if_asked()


func _make_label(text: String, at: Vector2, box: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.size = box
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", OUTLINE)
	label.add_theme_constant_override("outline_size", 8)
	label.add_theme_constant_override("line_spacing", 0)
	_ui_layer.add_child(label)
	return label


func _make_button(text: String, at: Vector2, box: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.position = at
	button.size = box
	button.focus_mode = Control.FOCUS_NONE
	button.theme = THEME
	button.add_theme_font_override("font", FONT)
	button.add_theme_font_size_override("font_size", 32)
	_ui_layer.add_child(button)
	return button


## Called when a bomb starts: the GamePad stops mirroring the TV.
func activate() -> void:
	_active = true
	_bomb.visible = true
	set_process(true)
	queue_redraw()


## Called when the game scene goes away: the GamePad mirrors the TV again.
func deactivate() -> void:
	_active = false
	_bomb.visible = false
	set_process(false)


func is_active() -> bool:
	return _active


## Shows RESUME instead of PAUSE while the pause menu is open on the TV.
func set_paused(paused: bool) -> void:
	if _paused == paused:
		return
	_paused = paused
	_pause_button.text = Loc.t("gp.resume") if paused else Loc.t("gp.pause")


## New language: the fixed captions of the Bomb Kit change too.
func _refresh_language() -> void:
	_title_label.text = Loc.t("gp.time_left")
	_rewinds_title.text = Loc.t("gp.rewinds")
	_plates_title.text = Loc.t("gp.plates")
	_rewind_button.text = Loc.t("gp.rewind")
	_restart_button.text = Loc.t("gp.restart")
	_pause_button.text = Loc.t("gp.resume") if _paused else Loc.t("gp.pause")


## Copies the live state from Game every frame. Only reading happens here.
func sync_from(game: Game) -> void:
	var source: Bomb = game.bomb
	var mood: int = source.get("_mood")
	if int(_bomb.get("_mood")) != mood:
		_bomb.call("_set_mood", mood)
		if mood == Bomb.Mood.BURNING:
			_bomb.face.startle()
	for property: String in ["duration", "time_left", "running", "burn_rate", "_mood_time",
			"_shown_ratio", "_panic", "_frost", "_dark"]:
		_bomb.set(property, source.get(property))
	_bomb.face.look_target = source.face.look_target

	var hud: Hud = game.hud
	_number_label.text = Loc.t("gp.title") % hud.number_label.text
	_timer_label.text = hud.time_label.text
	_timer_label.self_modulate = hud.time_label.self_modulate
	_hint_label.text = hud.hint_label.text
	_hint_label.self_modulate = hud.hint_label.self_modulate
	_rewinds_value.text = str(game.rewinds_left)
	_plates_value.text = str(game.play_plate.get_plates_left())
	_rewind_button.disabled = game.rewinds_left <= 0 \
			or (game.state != Game.GameState.PLAYING and game.state != Game.GameState.STUCK)
	_restart_button.visible = hud.restart_button.visible


func _process(delta: float) -> void:
	if not _active:
		return
	_next_flicker -= delta
	if _next_flicker <= 0.0:
		_next_flicker = randf_range(0.06, 0.14)
		_flicker = randf_range(-1.0, 1.0)
	_light_pos = _bomb.get_flame_position()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), WALL)
	for band: Dictionary in BANDS:
		var radius: float = float(band["radius"]) + _flicker * 5.0
		if radius > 2.0:
			_draw_disc(_light_pos.round(), roundf(radius), band["color"])
	draw_rect(Rect2(0.0, FLOOR_Y, VIEW_SIZE.x, VIEW_SIZE.y - FLOOR_Y), FLOOR)
	draw_rect(Rect2(0.0, FLOOR_Y, VIEW_SIZE.x, 2.0), FLOOR_LINE)


## A disc in 4 px rows, the same banded look as the menu backdrop.
func _draw_disc(centre: Vector2, radius: float, color: Color) -> void:
	var step: float = 4.0
	var y: float = -radius
	while y < radius:
		var half: float = roundf(sqrt(maxf(0.0, radius * radius - (y + step) * (y + step))) / step) * step
		if half > 0.0:
			draw_rect(Rect2(centre.x - half, centre.y + y, half * 2.0, step), color)
		y += step


## Preview outside the console:  godot --path . <scene with GamepadView> -- --preview
## Never runs on the Wii U (no user arguments there).
func _preview_if_asked() -> void:
	if not OS.get_cmdline_user_args().has("--preview"):
		return
	activate()
	_bomb.arm(45.0)
	_bomb.add_time(-20.7)
	_bomb.light_fuse()
	_number_label.text = "BOMB KIT  //  BOMB 1/15"
	_timer_label.text = "24.3"
	_timer_label.self_modulate = Color("f8d878")
	_rewinds_value.text = "3"
	_plates_value.text = "7"
	_hint_label.text = "VISIT EVERY PLATE, THEN FINISH ON D"
