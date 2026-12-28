extends Node
## Wii U second-screen manager. Autoload: SecondScreen.
##
## Only does anything when Cafe Godot's "Cafe" singleton exists (Nintendo Wii U).
## Elsewhere every call is a no-op, so the PC and web builds keep their single
## window unchanged.
##
## Menus leave the GamePad mirrored. While a bomb runs, the GamePad either gets
## its own 854x480 view (the Bomb Kit, "extended" mode) or keeps mirroring the
## TV, depending on Progress.second_screen_extended. `mirror()` sets the
## Bomb Kit aside when the result panel shows or the game scene is left.

const GAMEPAD_SIZE := Vector2i(854, 480)

var _cafe: Object = null
var _preview: bool = false
var _viewport: SubViewport = null
var _view: GamepadView = null
var _active: bool = false
var _paused: bool = false
# True from use_gamepad_view() until mirror(): a bomb is running (or pausing).
var _want_view: bool = false
# The running Game, so a mode switch during a pause can show the current bomb.
var _game: Node = null
# Whether the Cafe GamePad is currently fed by our SubViewport.
var _blit_active: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# `-- --wiiu-preview` on a desktop lets the second screen be tested on PC.
	var preview: bool = OS.get_cmdline_user_args().has("--wiiu-preview")
	if Engine.has_singleton("Cafe"):
		var singleton: Object = Engine.get_singleton("Cafe")
		if singleton.has_method("set_gamepad_viewport") \
				and (not singleton.has_method("is_wiiu") or bool(singleton.call("is_wiiu"))):
			_cafe = singleton
	if _cafe == null and not preview:
		return
	_preview = _cafe == null

	_viewport = SubViewport.new()
	_viewport.name = "GamePadViewport"
	_viewport.size = GAMEPAD_SIZE
	_viewport.disable_3d = true
	_viewport.transparent_bg = false
	_viewport.handle_input_locally = true
	_viewport.gui_disable_input = false
	_viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_viewport)

	_view = GamepadView.new()
	_viewport.add_child(_view)
	Progress.settings_changed.connect(_on_settings_changed)


## True on a Wii U running under Cafe Godot (or on a PC started with `--wiiu-preview`).
func is_available() -> bool:
	return (_cafe != null or _preview) and _viewport != null and _view != null


## The Bomb Kit view, or null when there is no second screen.
func get_view() -> GamepadView:
	return _view


## True while the GamePad shows the Bomb Kit instead of the mirrored picture.
func is_dual_active() -> bool:
	return _active


## The 854x480 SubViewport shown on the GamePad, or null when unavailable.
func get_gamepad_viewport() -> SubViewport:
	return _viewport


## Tells the view whether the game is paused, so its touch buttons can say
## RESUME instead of PAUSE while the pause menu is on the TV.
func set_paused(paused: bool) -> void:
	_paused = paused
	if _view != null:
		_view.set_paused(paused)


## Gives the GamePad its own view while a bomb runs (only in extended mode).
## Call when a bomb starts; `game` is used to refresh the view at once when the
## player switches modes in the pause menu.
func use_gamepad_view(game: Node = null) -> void:
	if not is_available():
		return
	_want_view = true
	_game = game
	_paused = false
	_view.set_paused(false)
	refresh_mode()


## Goes back to mirroring the TV on the GamePad. Call from Game._exit_tree and
## when the result panel shows. A later use_gamepad_view() brings the kit back.
func mirror() -> void:
	if not is_available():
		return
	_want_view = false
	_game = null
	_paused = false
	_view.set_paused(false)
	refresh_mode()


## Shows or hides the Bomb Kit according to the settings. Called when a bomb
## starts, when the game leaves, and whenever a setting changes.
func refresh_mode() -> void:
	if not is_available():
		return
	var show_view: bool = _want_view and Progress.second_screen_extended
	if show_view:
		if _game != null and is_instance_valid(_game):
			_view.sync_from(_game as Game)
		_view.activate()
		_active = true
		_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		_set_blit(true)
	else:
		_active = false
		_set_blit(false)
		_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_view.deactivate()


func _on_settings_changed() -> void:
	refresh_mode()


## Feeds the GamePad with our SubViewport (true) or gives it the TV mirror (false).
func _set_blit(enabled: bool) -> void:
	if enabled == _blit_active:
		return
	_blit_active = enabled
	if _cafe != null and is_instance_valid(_cafe):
		_cafe.call("set_gamepad_viewport", _viewport if enabled else null)
