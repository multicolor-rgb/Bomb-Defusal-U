extends Node2D
class_name Game
## Runs one bomb after another. The only place that connects the board with Bomb, Effects and Sfx.

enum GameState { INTRO, INSPECT, PLAYING, STUCK, WON, LOST }

const MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const PAUSE_MENU_SCENE := "res://scenes/pause_menu/pause_menu.tscn"

const INSPECT_TIME: float = 4.0
const STUCK_BURN_TIME: float = 2.5
const WIN_OVERLAY_DELAY: float = 1.1
const LOSS_OVERLAY_DELAY: float = 1.2
const TRANSITION_DELAY: float = 0.35

const START_REWINDS: int = 3
const MAX_REWINDS: int = 5
# Taking coolant back never kills on the spot.
const MIN_TIME_AFTER_REWIND: float = 1.0

const THREE_STARS_RATIO: float = 0.5
const TWO_STARS_RATIO: float = 0.2

const SCORE_PER_STEP: int = 10
const SCORE_PER_SECOND: int = 5

const TICK_SECONDS: int = 5
const STREAK_BREAK_TIME: float = 1.2
const BOMB_CENTER: Vector2 = Vector2(32, 124)

var state: GameState = GameState.INTRO
var level: Dictionary = {}
var player_pos: Vector2i = Vector2i.ZERO
var rewinds_left: int = START_REWINDS

# Endless run.
var run_seed: int = 0
var bomb_number: int = 1
var score: int = 0
var _best_before_run: int = 0

# One entry per step: `from`, `entered`, `landed` tiles and the `time_gained` from coolant.
var _history: Array[Dictionary] = []

var _inspect_left: float = 0.0
var _stuck_time_left: float = 0.0
var _got_stuck: bool = false
var _last_tick: int = 0
var _streak: int = 0
var _idle_time: float = 0.0
var _land_sound_frame: int = -1
var _resumed_frame: int = -1
var _credits_playing: bool = false
var _delay_tween: Tween
var _pause_menu: CanvasLayer

@onready var play_plate: PlayPlate = $PlayPlate
@onready var selector: Selector = $Selector
@onready var selector_controller: SelectorController = $SelectorController
@onready var bomb: Bomb = $Bomb
@onready var effects: Effects = $Effects
@onready var hud: Hud = $Hud
@onready var game_overlay: GameOverlay = $GameOverlay


func _ready() -> void:
	_apply_widescreen_layout()
	selector_controller.play_plate = play_plate
	selector_controller.move_requested.connect(_on_selector_move_requested)

	play_plate.plate_landed.connect(_on_plate_landed)
	play_plate.intro_finished.connect(_on_intro_finished)
	bomb.bomb_exploded.connect(_on_bomb_exploded)

	hud.rewind_pressed.connect(_rewind)
	hud.restart_pressed.connect(_restart)
	hud.pause_pressed.connect(_open_pause_menu)

	game_overlay.next_requested.connect(_on_overlay_next_requested)
	game_overlay.restart_requested.connect(_on_overlay_restart_requested)
	game_overlay.exit_requested.connect(_leave_to_menu)

	var gamepad_view: GamepadView = SecondScreen.get_view()
	if gamepad_view != null:
		gamepad_view.rewind_pressed.connect(_on_gamepad_rewind_pressed)
		gamepad_view.restart_pressed.connect(_on_gamepad_restart_pressed)
		gamepad_view.pause_pressed.connect(_on_gamepad_pause_pressed)

	_load_pause_menu()
	Sfx.play_music(&"game")
	Loc.language_changed.connect(_refresh_language)

	if _is_endless():
		_start_endless_run()
	else:
		_start_bomb()


## The game was drawn for 256x240 with the board at (16, 40) and the bomb at
## (186, 48). On the 426x240 widescreen view the board stays on the left, the
## bomb moves to the right and the room fills everything in between.
func _apply_widescreen_layout() -> void:
	var view_w: float = get_viewport().get_visible_rect().size.x
	if view_w < 400.0:
		return
	play_plate.position = Vector2(28, 40)
	bomb.position = Vector2(328, 48)
	effects.cover_screen(view_w)


func _exit_tree() -> void:
	SecondScreen.mirror()


func _load_pause_menu() -> void:
	if not ResourceLoader.exists(PAUSE_MENU_SCENE):
		return
	_pause_menu = load(PAUSE_MENU_SCENE).instantiate()
	if "can_restart" in _pause_menu:
		_pause_menu.set("can_restart", not _is_endless())
	add_child(_pause_menu)
	_pause_menu.connect("resumed", _on_pause_menu_resumed)
	_pause_menu.connect("restart_requested", _on_pause_menu_restart_requested)
	_pause_menu.connect("menu_requested", _leave_to_menu)


func _is_endless() -> bool:
	return Progress.mode == Progress.Mode.ENDLESS


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("rewind"):
		_rewind()
	elif event.is_action_pressed("restart"):
		_restart()
	elif event.is_action_pressed("pause"):
		_open_pause_menu()


func _process(delta: float) -> void:
	_idle_time += delta

	match state:
		GameState.INSPECT:
			_inspect_left -= delta
			if _inspect_left <= 0.0:
				_light_fuse()
			else:
				hud.set_countdown(_inspect_left)
		GameState.PLAYING, GameState.STUCK:
			_update_burning()
	_sync_gamepad()


## Mirrors the live state into the GamePad "Bomb Kit" while it is shown.
func _sync_gamepad() -> void:
	if SecondScreen.is_dual_active():
		(SecondScreen.get_view() as GamepadView).sync_from(self)


## The hint that is normally under the board (campaign hint or endless score).
func _current_hint() -> String:
	if _is_endless():
		return Loc.t("hud.score") % score
	return Loc.level_hint(level)


func _stuck_text() -> String:
	return Loc.t("game.stuck_rewind") if rewinds_left > 0 else Loc.t("game.stuck_no_rewinds")


## New language: rewrite the HUD (this also runs while the pause menu is open)
## and push it to the Bomb Kit straight away.
func _refresh_language() -> void:
	if not level.is_empty():
		if _is_endless():
			hud.set_bomb(Loc.t("hud.night_shift") % bomb_number, Loc.level_name(level))
		else:
			hud.set_bomb(Loc.t("hud.bomb_number") % [Progress.level_index + 1, Levels.COUNT], Loc.level_name(level))
		if state == GameState.INSPECT:
			hud.set_countdown(_inspect_left)
		else:
			hud.set_time(bomb.time_left)
		hud.set_hint(_current_hint())
		if state == GameState.STUCK:
			hud.set_alert(_stuck_text())
		else:
			hud.set_alert("")
	_sync_gamepad()


func _on_gamepad_rewind_pressed() -> void:
	if get_tree().paused:
		return
	_rewind()


func _on_gamepad_restart_pressed() -> void:
	if get_tree().paused:
		return
	_restart()


func _on_gamepad_pause_pressed() -> void:
	if get_tree().paused:
		if not bool(_pause_menu.get("is_open")):
			return
		var settings_page: Variant = _pause_menu.get("settings_page")
		if settings_page != null and bool((settings_page as CanvasItem).visible):
			return
		_pause_menu.call("close")
	else:
		_open_pause_menu()


func _update_burning() -> void:
	var danger := 1.0 - bomb.get_ratio()
	effects.set_danger(danger)
	Sfx.set_tension(danger)
	hud.set_time(bomb.time_left)

	var second := ceili(bomb.time_left)
	if second < _last_tick and second > 0 and second <= TICK_SECONDS:
		Sfx.play(&"tick", 1.0 + (TICK_SECONDS - second) * 0.08)
	_last_tick = second


# --- starting a bomb ---

func _start_endless_run() -> void:
	run_seed = randi()
	bomb_number = 1
	score = 0
	rewinds_left = START_REWINDS
	_best_before_run = Progress.endless_best
	_start_bomb()


func _start_bomb() -> void:
	if _delay_tween:
		_delay_tween.kill()
	game_overlay.hide_all()
	effects.reset()
	effects.set_danger(0.0)
	Sfx.stop_fuse()
	Sfx.set_tension(0.0)
	Sfx.set_muffled(false)
	if _credits_playing:
		_credits_playing = false
		Sfx.play_music(&"game")

	if _is_endless():
		level = Levels.get_endless(bomb_number, run_seed)
		hud.set_bomb(Loc.t("hud.night_shift") % bomb_number, Loc.level_name(level))
		hud.set_hint(_current_hint())
	else:
		level = Levels.get_level(Progress.level_index)
		rewinds_left = START_REWINDS
		hud.set_bomb(Loc.t("hud.bomb_number") % [Progress.level_index + 1, Levels.COUNT], Loc.level_name(level))
		hud.set_hint(_current_hint())

	play_plate.generate_puzzle(level)
	player_pos = play_plate.start_pos
	_history.clear()
	_streak = 0
	_got_stuck = false

	bomb.arm(Levels.get_fuse_time(level, play_plate.get_step_count()))
	_last_tick = ceili(bomb.time_left)
	_inspect_left = INSPECT_TIME

	hud.set_alert("")
	hud.set_can_restart(not _is_endless())
	hud.set_rewinds(rewinds_left)
	hud.set_plates(play_plate.get_plates_left())
	hud.set_time(bomb.time_left)

	state = GameState.INTRO
	selector_controller.input_enabled = false
	selector.visible = false
	play_plate.play_intro(TRANSITION_DELAY if Transition.is_busy else 0.0)
	bomb.look_at_point(play_plate.get_tile_center(player_pos))

	# On a Wii U the GamePad stops mirroring and shows the Bomb Kit (extended
	# mode), or keeps mirroring the TV when the player chose that in Settings.
	SecondScreen.use_gamepad_view(self)
	_sync_gamepad()


func _on_plate_landed(center: Vector2) -> void:
	effects.plate_landed(center)
	# one thud per wave, not one per plate
	if _land_sound_frame != Engine.get_process_frames():
		_land_sound_frame = Engine.get_process_frames()
		Sfx.play(&"plate_land", randf_range(0.9, 1.1), -4.0)


func _on_intro_finished() -> void:
	state = GameState.INSPECT
	selector.set_grid_pos(player_pos, play_plate)
	selector.visible = true
	selector_controller.grid_pos = player_pos
	selector_controller.input_enabled = true


func _light_fuse() -> void:
	state = GameState.PLAYING
	bomb.light_fuse()
	Sfx.play(&"ignite")
	Sfx.start_fuse()


# --- moving ---

func _on_selector_move_requested(target_grid_pos: Vector2i) -> void:
	if state != GameState.INSPECT and state != GameState.PLAYING:
		return

	if not play_plate.is_tile_walkable(target_grid_pos):
		effects.move_blocked(play_plate.get_tile_center(player_pos), target_grid_pos - player_pos)
		Sfx.play(&"blocked")
		return

	if state == GameState.INSPECT:
		_light_fuse()

	var step := {
		"from": player_pos,
		"entered": target_grid_pos,
		"landed": play_plate.get_landing_pos(target_grid_pos),
		"time_gained": _leave_plate(player_pos),
	}
	_history.append(step)

	_streak = 0 if _idle_time > STREAK_BREAK_TIME else _streak + 1
	_idle_time = 0.0
	Sfx.play_step(_streak)

	if step["landed"] != step["entered"]:
		effects.portal_jump(
			play_plate.get_tile_center(step["entered"]),
			play_plate.get_tile_center(step["landed"]))
		Sfx.play(&"portal")
		_place_player(step["landed"], true)
	else:
		_place_player(step["landed"], false)
	selector.apply_step()

	hud.set_plates(play_plate.get_plates_left())
	_check_win_or_stuck()


## Returns the fuse time won by breaking the plate.
func _leave_plate(pos: Vector2i) -> float:
	var plate := play_plate.get_tile_at(pos)
	var center := play_plate.get_tile_center(pos)
	play_plate.apply_step_at(pos)

	if plate is NumberPlate and not plate.is_cleared:
		effects.plate_stepped(center, plate.value)
	elif plate is NumberPlate or plate is StartPlate:
		effects.plate_cleared(center, plate.sprite.texture)
		Sfx.play(&"plate_break")

	if not plate is CoolantPlate:
		return 0.0

	var time_before := bomb.time_left
	bomb.add_time(level["coolant_time"])
	effects.coolant_released(center, bomb.to_global(BOMB_CENTER))
	Sfx.play(&"coolant")
	_last_tick = ceili(bomb.time_left)
	return bomb.time_left - time_before


func _place_player(pos: Vector2i, teleport: bool) -> void:
	player_pos = pos
	selector_controller.grid_pos = pos
	if teleport and selector.has_method("teleport_to_grid_pos"):
		selector.call("teleport_to_grid_pos", pos, play_plate)
	else:
		selector.move_to_grid_pos(pos, play_plate)
	bomb.look_at_point(play_plate.get_tile_center(pos))


func _check_win_or_stuck() -> void:
	if play_plate.is_solved_at(player_pos):
		_handle_win()
	elif play_plate.is_stuck_at(player_pos):
		_handle_stuck()


func _rewind() -> void:
	if state != GameState.PLAYING and state != GameState.STUCK:
		return
	if _history.is_empty() or rewinds_left <= 0:
		Sfx.play(&"blocked")
		return

	var step: Dictionary = _history.pop_back()
	rewinds_left -= 1
	_streak = 0
	play_plate.undo_step_at(step["from"])

	if state == GameState.STUCK:
		state = GameState.PLAYING
		selector_controller.input_enabled = true
		bomb.restore_time(_stuck_time_left)
		hud.set_alert("")
		Sfx.set_muffled(false)

	if step["time_gained"] > 0.0:
		var affordable := maxf(0.0, bomb.time_left - MIN_TIME_AFTER_REWIND)
		bomb.add_time(-minf(step["time_gained"], affordable))
	_last_tick = ceili(bomb.time_left)

	_place_player(step["from"], true)
	effects.rewind()
	Sfx.play(&"rewind")
	hud.set_rewinds(rewinds_left)
	hud.set_plates(play_plate.get_plates_left())


# --- endings ---

func _handle_stuck() -> void:
	state = GameState.STUCK
	selector_controller.input_enabled = false
	_got_stuck = true
	_stuck_time_left = bomb.time_left
	bomb.burn_out(STUCK_BURN_TIME)

	effects.stuck_warning(play_plate.get_tile_center(player_pos))
	Sfx.play(&"stuck")
	Sfx.set_muffled(true)
	hud.set_alert(_stuck_text())


func _handle_win() -> void:
	state = GameState.WON
	selector_controller.input_enabled = false

	bomb.stop_bomb()
	bomb.play_defused()
	effects.set_danger(0.0)
	effects.defused(bomb.to_global(BOMB_CENTER), _get_walked_path())
	Sfx.stop_fuse()
	Sfx.set_tension(0.0)
	Sfx.play(&"defused")

	var result := _finish_endless_bomb() if _is_endless() else _finish_level()
	_show_result_after(WIN_OVERLAY_DELAY, result)


func _get_walked_path() -> PackedVector2Array:
	var path := PackedVector2Array([play_plate.get_tile_center(play_plate.start_pos)])
	for step in _history:
		path.append(play_plate.get_tile_center(step["entered"]))
		if step["landed"] != step["entered"]:
			path.append(play_plate.get_tile_center(step["landed"]))
	return path


func _finish_level() -> Dictionary:
	var index := Progress.level_index
	var earned := get_stars_for(bomb.get_ratio())
	var previous := Progress.get_stars(index)
	var improved := Progress.record_level(index, earned, Levels.COUNT)

	var result := {
		"title": Loc.t("game.defused"),
		"info": Loc.t("game.fuse_left") % bomb.time_left,
		"stars": earned,
		"next": true,
	}
	if improved and previous > 0:
		result["info"] += "\n" + Loc.t("game.new_best")
		result["sound"] = &"new_best"

	if index == Levels.COUNT - 1:
		result["title"] = Loc.t("game.all_clear")
		result["info"] = Loc.t("game.last_bomb_info") % [Progress.total_stars(), Levels.COUNT * 3]
		result["next"] = false
		result["focus_menu"] = true
		result["sound"] = &"new_best"
		_credits_playing = true
	return result


func _finish_endless_bomb() -> Dictionary:
	var gained := _history.size() * SCORE_PER_STEP + floori(bomb.time_left) * SCORE_PER_SECOND
	score += gained
	Progress.record_endless(score, bomb_number)

	var info := Loc.t("game.endless_gain") % [gained, score]
	if rewinds_left < MAX_REWINDS:
		rewinds_left += 1
		info += "\n" + Loc.t("game.endless_rewind")
	hud.set_rewinds(rewinds_left)
	hud.set_hint(_current_hint())
	return {"title": Loc.t("game.defused"), "info": info, "next": true, "retry": false}


static func get_stars_for(ratio: float) -> int:
	if ratio >= THREE_STARS_RATIO:
		return 3
	if ratio >= TWO_STARS_RATIO:
		return 2
	return 1


func _on_bomb_exploded() -> void:
	if state != GameState.PLAYING and state != GameState.STUCK:
		return

	state = GameState.LOST
	selector_controller.input_enabled = false
	hud.set_time(0.0)
	hud.set_alert("")

	var targets := play_plate.get_standing_plates()
	targets.append(selector)
	bomb.play_exploded()
	effects.explode(bomb.to_global(BOMB_CENTER), targets)
	Sfx.stop_fuse()
	Sfx.set_tension(0.0)
	Sfx.set_muffled(true)
	Sfx.play(&"explosion")

	var result := _get_loss_result()
	result["lost"] = true
	_show_result_after(LOSS_OVERLAY_DELAY, result)


func _get_loss_result() -> Dictionary:
	if _is_endless():
		Progress.record_endless(score, bomb_number - 1)
		var result := {
			"title": Loc.t("game.kaboom"),
			"info": Loc.t("game.endless_loss") % [score, bomb_number - 1, Progress.endless_best],
		}
		if score > _best_before_run:
			result["info"] = Loc.t("game.endless_loss_best") % [score, bomb_number - 1]
			result["sound"] = &"new_best"
		return result

	var plates := play_plate.get_plates_left()
	var left := Loc.t("game.so_close")
	if plates > 0:
		var key: String = "game.plates_left_many"
		if plates == 1:
			key = "game.plates_left_one"
		elif plates % 10 >= 2 and plates % 10 <= 4 and not (plates % 100 >= 12 and plates % 100 <= 14):
			key = "game.plates_left_few"
		left = Loc.t(key) % plates
	return {
		"title": Loc.t("game.kaboom"),
		"info": "%s\n%s" % [Loc.t("game.nowhere") if _got_stuck else Loc.t("game.out_of_fuse"), left],
	}


func _show_result_after(delay: float, result: Dictionary) -> void:
	if _delay_tween:
		_delay_tween.kill()
	_delay_tween = create_tween()
	_delay_tween.tween_interval(delay)
	_delay_tween.tween_callback(_show_result.bind(result))


func _show_result(result: Dictionary) -> void:
	# The GamePad goes back to mirroring the TV so the result panel, its stars
	# and its buttons show on both screens. The next bomb brings the Bomb Kit back.
	SecondScreen.mirror()
	if _credits_playing:
		Sfx.play_music(&"credits")
	game_overlay.show_result(result)


# --- restart, next, pause, menu ---

## The same board again. In endless mode only a finished run can be restarted.
func _restart() -> void:
	if _is_endless():
		if state == GameState.LOST and game_overlay.visible:
			_start_endless_run()
		return

	# a win is shown first, everything else can be cut short
	if state == GameState.INTRO or (state == GameState.WON and not game_overlay.visible):
		return
	_start_bomb()


func _on_overlay_restart_requested() -> void:
	_restart()


func _on_overlay_next_requested() -> void:
	if _is_endless():
		bomb_number += 1
	else:
		Progress.level_index = mini(Progress.level_index + 1, Levels.COUNT - 1)
	_start_bomb()


func _open_pause_menu() -> void:
	# the key that closes the menu must not open it again
	if _pause_menu == null or Engine.get_process_frames() == _resumed_frame:
		return
	if state == GameState.WON or state == GameState.LOST:
		return
	_pause_menu.call("open")
	if bool(_pause_menu.get("is_open")):
		SecondScreen.set_paused(true)


func _on_pause_menu_resumed() -> void:
	_resumed_frame = Engine.get_process_frames()
	SecondScreen.set_paused(false)


func _on_pause_menu_restart_requested() -> void:
	_on_pause_menu_resumed()
	if _is_endless():
		_start_endless_run()
	else:
		_start_bomb()


func _leave_to_menu() -> void:
	# nothing may happen behind the transition
	set_process(false)
	set_process_unhandled_input(false)
	selector_controller.input_enabled = false
	bomb.stop_bomb()
	Sfx.stop_fuse()
	Sfx.set_tension(0.0)
	Sfx.set_muffled(false)
	Transition.change_scene(MENU_SCENE)
