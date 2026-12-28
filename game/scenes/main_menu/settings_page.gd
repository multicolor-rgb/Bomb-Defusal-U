extends MenuPage
## Settings; used by the main menu and by the pause menu.

@onready var music_row: MenuRow = $Rows/Music
@onready var sound_row: MenuRow = $Rows/Sound
@onready var shake_row: MenuRow = $Rows/Shake
@onready var flashes_row: MenuRow = $Rows/Flashes
@onready var screen_row: MenuRow = $Rows/ScreenMode
@onready var language_row: MenuRow = $Rows/Language
@onready var fullscreen_row: MenuRow = $Rows/Fullscreen


func _ready() -> void:
	super()
	# The second-screen mode only means something where there is a GamePad.
	if not SecondScreen.is_available():
		screen_row.hide()
	if MenuKit.is_wiiu():
		# Wii U has no windowed mode, so the toggle would do nothing on the console.
		fullscreen_row.hide()
	var rows: Array[Control] = [music_row, sound_row, shake_row, flashes_row]
	if SecondScreen.is_available():
		rows.append(screen_row)
	rows.append(language_row)
	if not MenuKit.is_wiiu():
		rows.append(fullscreen_row)
	rows.append(back_button)
	MenuKit.link_vertical(rows)

	music_row.changed.connect(func(value: float) -> void: Progress.music_volume = value)
	sound_row.changed.connect(func(value: float) -> void: Progress.sfx_volume = value)
	shake_row.changed.connect(func(value: float) -> void: Progress.screen_shake = value > 0.5)
	flashes_row.changed.connect(func(value: float) -> void: Progress.flashes = value > 0.5)
	screen_row.changed.connect(func(value: float) -> void: Progress.second_screen_extended = value > 0.5)
	language_row.changed.connect(func(value: float) -> void:
		Progress.language = Loc.PL if value > 0.5 else Loc.EN
		Loc.set_language(Progress.language)
	)
	fullscreen_row.changed.connect(func(value: float) -> void: Progress.set_fullscreen(value > 0.5))
	for row: MenuRow in $Rows.get_children():
		row.changed.connect(func(_value: float) -> void: Progress.notify_settings_changed())
	get_viewport().size_changed.connect(_refresh_fullscreen)


## Overrides MenuPage: every caption on the page follows the language.
func _refresh_language() -> void:
	super()
	$Title.text = Loc.t("settings.title")
	music_row.text = Loc.t("settings.music")
	sound_row.text = Loc.t("settings.sound")
	shake_row.text = Loc.t("settings.shake")
	flashes_row.text = Loc.t("settings.flashes")
	screen_row.text = Loc.t("settings.screen_mode")
	screen_row.set_choices([Loc.t("settings.screen_mirror"), Loc.t("settings.screen_extended")])
	language_row.text = Loc.t("settings.language")
	language_row.set_choices([Loc.t("settings.lang_en"), Loc.t("settings.lang_pl")])
	fullscreen_row.text = Loc.t("settings.fullscreen")


func _on_open() -> void:
	music_row.show_value(Progress.music_volume)
	sound_row.show_value(Progress.sfx_volume)
	shake_row.show_value(float(Progress.screen_shake))
	flashes_row.show_value(float(Progress.flashes))
	screen_row.show_value(1.0 if Progress.second_screen_extended else 0.0)
	language_row.show_value(1.0 if Progress.language == Loc.PL else 0.0)
	_refresh_fullscreen()


func _refresh_fullscreen() -> void:
	fullscreen_row.show_value(float(Progress.is_fullscreen()))
