@tool
class_name MenuRow
extends Control
## One settings line: a ten-step bar, an ON/OFF switch, or a choice between
## named values (0..1, like a switch; the names are drawn on the right).

signal changed(value: float)

const STEPS: int = 10
const BAR_CELL := Vector2(7, 8)
const BAR_RIGHT_MARGIN: float = 8.0

@export var text: String = "MUSIC":
	set(value):
		text = value
		queue_redraw()
@export var is_switch: bool = false:
	set(value):
		is_switch = value
		queue_redraw()

## Labels for a choice row, e.g. ["MIRROR", "EXTENDED"]. Empty = bar or switch.
var choices: PackedStringArray = []

## 0..1; switches and choices use 0 and 1.
var value: float = 1.0

var _dragging: bool = false


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size = Vector2(220, 19)
	if Engine.is_editor_hint():
		return
	MenuKit.wire(self)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


## Without the `changed` signal.
func show_value(new_value: float) -> void:
	value = new_value
	queue_redraw()


## New names for a choice row (e.g. after a language switch).
func set_choices(labels: Array) -> void:
	choices = PackedStringArray(labels)
	queue_redraw()


func _choice_count() -> int:
	return choices.size() if choices.size() >= 2 else 0


func _choice_index() -> int:
	var count := _choice_count()
	return clampi(roundi(value * (count - 1)), 0, count - 1)


func _set_value(new_value: float) -> void:
	var count := _choice_count()
	if count > 0:
		new_value = float(posmod(roundi(new_value * (count - 1)), count)) / (count - 1)
	else:
		new_value = clampf(snappedf(new_value, 1.0 / STEPS), 0.0, 1.0)
	if is_equal_approx(new_value, value):
		return
	value = new_value
	queue_redraw()
	changed.emit(value)
	Sfx.play(&"ui_accept" if is_switch or count > 0 else &"ui_move", 0.8 + 0.4 * value)


func _gui_input(event: InputEvent) -> void:
	var count := _choice_count()
	if is_switch or count > 0:
		var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
		var step := 0
		if event.is_action_pressed(&"ui_left"):
			step = -1
		elif event.is_action_pressed(&"ui_right"):
			step = 1
		if clicked or event.is_action_pressed(&"ui_accept"):
			accept_event()
			if count > 0:
				_set_value(float(_choice_index() + 1) / (count - 1))
			else:
				_set_value(1.0 - value)
		elif step != 0 and (count > 0 or is_switch):
			accept_event()
			if count > 0:
				_set_value(float(_choice_index() + step) / (count - 1))
			else:
				_set_value(1.0 - value)
		return

	if event.is_action_pressed(&"ui_left", true):
		accept_event()
		_set_value(value - 1.0 / STEPS)
	elif event.is_action_pressed(&"ui_right", true):
		accept_event()
		_set_value(value + 1.0 / STEPS)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed and event.position.x > _bar_left() - 6.0
		if _dragging:
			_set_value_at(event.position.x)
	elif event is InputEventMouseMotion and _dragging:
		_set_value_at(event.position.x)


func _set_value_at(x: float) -> void:
	_set_value(ceilf((x - _bar_left()) / BAR_CELL.x) / STEPS)


func _bar_left() -> float:
	return size.x - BAR_RIGHT_MARGIN - BAR_CELL.x * STEPS


func _draw() -> void:
	var hot := has_focus()
	var count := _choice_count()
	draw_style_box(get_theme_stylebox(&"hover" if hot else &"normal", &"Button"), Rect2(Vector2.ZERO, size))

	var font := get_theme_font(&"font", &"Button")
	var ink := get_theme_color(&"font_focus_color" if hot else &"font_color", &"Button")
	draw_string(font, Vector2(8, 13), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ink)
	if count > 0:
		var choice := choices[_choice_index()]
		draw_string(font, Vector2(size.x - BAR_RIGHT_MARGIN - 116.0, 13), choice,
			HORIZONTAL_ALIGNMENT_RIGHT, 116.0, 16, ink)
		return
	if is_switch:
		var on_text := "ON"
		var off_text := "OFF"
		if not Engine.is_editor_hint():
			on_text = Loc.t("common.on")
			off_text = Loc.t("common.off")
		draw_string(font, Vector2(_bar_left(), 13), on_text if value > 0.5 else off_text,
			HORIZONTAL_ALIGNMENT_RIGHT, BAR_CELL.x * STEPS, 16, ink if value > 0.5 else Color(ink, 0.55))
		return
	for i in STEPS:
		var cell := Rect2(Vector2(_bar_left() + i * BAR_CELL.x + 1, 5), BAR_CELL - Vector2(1, 0))
		var lit := i < roundi(value * STEPS)
		draw_rect(cell, (MenuKit.EMBER if hot else MenuKit.PLATE) if lit else MenuKit.OUTLINE)
