extends MenuPage
## The rules on one page, illustrated with the real plates.

# Plates that may not exist yet are skipped.
const RULES: Array[Dictionary] = [
	{"plate": "res://assets/start_plate.png", "key": "howto.walk"},
	{"plate": "res://assets/number_plate.png", "digit": "3", "key": "howto.number"},
	{"plate": "res://assets/goal_plate.png", "key": "howto.goal"},
	{"plate": "res://assets/portal_plate.png", "key": "howto.portal"},
	{"plate": "res://assets/coolant_plate.png", "key": "howto.coolant"},
	{"symbol": "Z", "key": "howto.rewind"},
]
const TEXT_WIDTH: float = 186.0

@onready var rows: VBoxContainer = $Panel/Rows
@onready var demo: Node2D = $Demo

var _rule_labels: Array[Label] = []


func _ready() -> void:
	super()
	for rule in RULES:
		if rule.has("plate") and not ResourceLoader.exists(rule["plate"]):
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 7)
		row.add_child(_make_icon(rule))
		var label := Label.new()
		label.theme_type_variation = &"SmallLightLabel"
		label.autowrap_mode = TextServer.AUTOWRAP_WORD
		label.custom_minimum_size.x = TEXT_WIDTH
		label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(label)
		rows.add_child(row)
		_rule_labels.append(label)
	_refresh_language()


func _refresh_language() -> void:
	super()
	$Title.text = Loc.t("howto.title")
	for i in _rule_labels.size():
		_rule_labels[i].text = Loc.t(RULES[i]["key"])


func _on_open() -> void:
	demo.call(&"restart")


func _make_icon(rule: Dictionary) -> Control:
	var icon := Control.new()
	icon.custom_minimum_size = Vector2(16, 16)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# the lambda keeps the texture alive; loaded while drawing it would be freed too early
	var texture: Texture2D = load(rule["plate"]) if rule.has("plate") else null
	icon.draw.connect(func() -> void:
		var font := icon.get_theme_font(&"font", &"Button")
		if texture:
			icon.draw_texture(texture, Vector2.ZERO)
		else:
			icon.draw_style_box(icon.get_theme_stylebox(&"normal", &"Button"), Rect2(0, 0, 16, 16))
		var letter: String = rule.get("digit", rule.get("symbol", ""))
		icon.draw_string(font, Vector2(1, 12), letter, HORIZONTAL_ALIGNMENT_CENTER, 16, 16,
			MenuKit.INK if texture else MenuKit.LIGHT))
	return icon
