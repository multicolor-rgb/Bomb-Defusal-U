class_name MenuPage
extends Control
## A full-screen page (level select, settings, ...) that slides in, and closes on
## its BACK button or on ui_cancel.

signal closed

const SLIDE: float = 14.0
const SLIDE_TIME: float = 0.16

@export var back_button: Button
## Gets the focus when the page opens; BACK if empty.
@export var first_focus: Control

var _opened_frame: int = -1
var _slide_tween: Tween


func _ready() -> void:
	# Widescreen: keep the 256-pixel-wide page composition in the middle.
	var shift: float = (get_viewport_rect().size.x - 256.0) * 0.5
	if shift > 0.0:
		offset_left += shift
		offset_right += shift
	hide()
	if back_button:
		MenuKit.wire(back_button, &"")
		back_button.pressed.connect(close)
	Loc.language_changed.connect(_refresh_language)
	_refresh_language()


## Overridden by pages that also have a title and rows; call super() there.
func _refresh_language() -> void:
	if back_button:
		back_button.text = Loc.t("common.back")


func open() -> void:
	_opened_frame = Engine.get_process_frames()
	show()
	_on_open()
	MenuKit.focus(first_focus if first_focus else back_button)
	if _slide_tween:
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.tween_method(func(y: float) -> void: position.y = roundf(y), SLIDE, 0.0, SLIDE_TIME) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func close() -> void:
	if not visible:
		return
	Sfx.play(&"ui_back")
	hide()
	closed.emit()


## Override to refresh the content.
func _on_open() -> void:
	pass


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or Engine.get_process_frames() == _opened_frame:
		return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		close()
