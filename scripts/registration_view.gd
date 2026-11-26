class_name RegistrationView
extends Control

signal exam_started(player_name: String, confidence: String)

const CONFIDENCE_OPTIONS := [
	{
		"id": "genius",
		"label": "أذكى واحد في الشلة",
		"tease": "أه الثقة الزيادة دي أخرتها وحشة... افتكر كلامي لما توقع في أول سؤال!"
	},
	{
		"id": "focused",
		"label": "مصحصح ومذاكر كويس",
		"tease": "مذاكر؟! ده امتحان ملهوش منهج أصلاً، ورّينا شطارتك جوه!"
	},
	{
		"id": "lucky",
		"label": "جاي أهبد وأجرّب حظي",
		"tease": "على الأقل صريح مع نفسك... بس الحظ مش هيعدّيك المرة دي!"
	}
]

var _shell: NotebookShell
var _name_input: LineEdit
var _tease_label: Label
var _error_panel: PanelContainer
var _error_label: Label
var _selected_confidence: String = "genius"
var _conf_buttons: Dictionary = {}

func _init(initial_name: String = "") -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL

	_shell = NotebookShell.new(false)
	_shell.set_header("اختبار هبل مصري", "سجل دخول اللجنة — اكتب اسمك الأول")
	_shell.set_hearts(3)
	add_child(_shell)

	var body := _shell.body_vbox
	body.alignment = BoxContainer.ALIGNMENT_CENTER

	var badge := ThemeHelper.make_label("استمارة دخول الامتحان", 14, ThemeHelper.INK_SKIP_RED)
	body.add_child(badge)

	var heading := ThemeHelper.make_label("اقف مكانك قبل ما تدخل اللجنة!", 28, ThemeHelper.INK_DARK)
	body.add_child(heading)

	var sub := ThemeHelper.make_label(
		"مفيش امتحان من غير ما تسجّل اسمك في الكشف الأول، عشان الأستاذ يعرف مين اللي هياخد صفر النهاردة ويبعت لولي أمره.",
		15,
		Color("#6d5b45")
	)
	body.add_child(sub)

	# Name field
	var name_lbl := ThemeHelper.make_label("اسم الطالب (بلاش أسامي مزيفة):", 17, ThemeHelper.INK_MEDIUM, HORIZONTAL_ALIGNMENT_RIGHT)
	body.add_child(name_lbl)

	_name_input = LineEdit.new()
	_name_input.text = initial_name
	_name_input.max_length = 28
	_name_input.placeholder_text = "اكتب اسمك هنا يا عبقري..."
	_name_input.layout_direction = Control.LAYOUT_DIRECTION_RTL
	_name_input.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_name_input.custom_minimum_size = Vector2(0, 48)
	_name_input.add_theme_font_override("font", ThemeHelper.get_font())
	_name_input.add_theme_font_size_override("font_size", 18)
	_name_input.add_theme_color_override("font_color", ThemeHelper.INK_DARK)
	_name_input.add_theme_color_override("font_placeholder_color", Color("#9c8970"))
	_name_input.add_theme_stylebox_override("normal", ThemeHelper.make_box(Color("#fdf6e7"), 12, Color("#b79b6c"), 2, 2, 16, 10))
	_name_input.add_theme_stylebox_override("focus", ThemeHelper.make_box(Color("#fdf6e7"), 12, ThemeHelper.HEADER_RED, 2, 2, 16, 10))
	_name_input.text_changed.connect(_on_name_changed)
	_name_input.text_submitted.connect(_on_submit_text)
	body.add_child(_name_input)

	# Confidence selector
	var conf_lbl := ThemeHelper.make_label("شايف نفسك إزاي قبل الامتحان؟", 17, ThemeHelper.INK_MEDIUM, HORIZONTAL_ALIGNMENT_RIGHT)
	body.add_child(conf_lbl)

	var conf_hbox := HBoxContainer.new()
	conf_hbox.layout_direction = Control.LAYOUT_DIRECTION_RTL
	conf_hbox.add_theme_constant_override("separation", 10)
	body.add_child(conf_hbox)

	for opt in CONFIDENCE_OPTIONS:
		var btn := Button.new()
		btn.text = opt["label"]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 44)
		var opt_id: String = opt["id"]
		btn.pressed.connect(func(): _select_confidence(opt_id))
		conf_hbox.add_child(btn)
		_conf_buttons[opt_id] = btn

	_tease_label = ThemeHelper.make_label("", 14, ThemeHelper.INK_ROAST, HORIZONTAL_ALIGNMENT_RIGHT)
	body.add_child(_tease_label)
	_refresh_confidence_ui()

	# Error banner
	_error_panel = PanelContainer.new()
	_error_panel.visible = false
	_error_panel.add_theme_stylebox_override("panel", ThemeHelper.make_box(ThemeHelper.ROAST_BG, 10, ThemeHelper.ROAST_BORDER, 1, 1, 14, 10))
	_error_label = ThemeHelper.make_label("", 15, ThemeHelper.INK_ROAST)
	_error_panel.add_child(_error_label)
	body.add_child(_error_panel)

	# Submit button
	var btn_center := CenterContainer.new()
	body.add_child(btn_center)

	var start_btn := Button.new()
	start_btn.text = "ادخل اللجنة (ابدأ الامتحان)  ←"
	start_btn.custom_minimum_size = Vector2(300, 56)
	ThemeHelper.style_chunky_button(start_btn, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 20)
	start_btn.pressed.connect(_on_start_pressed)
	btn_center.add_child(start_btn)

	var warn_lbl := ThemeHelper.make_label("تحذير: معاك ٣ قلوب بس للامتحان كله... لو خلّصوا هترجع تسقط من الأول!", 13, ThemeHelper.INK_MUTED)
	body.add_child(warn_lbl)

func _select_confidence(cid: String) -> void:
	SoundFX.play_click()
	_selected_confidence = cid
	_refresh_confidence_ui()

func _refresh_confidence_ui() -> void:
	for opt in CONFIDENCE_OPTIONS:
		var cid: String = opt["id"]
		var btn: Button = _conf_buttons[cid]
		var active := cid == _selected_confidence
		if active:
			_tease_label.text = "رد الأستاذ عليك: «" + opt["tease"] + "»"
			btn.add_theme_stylebox_override("normal", ThemeHelper.make_box(ThemeHelper.BTN_BLUE, 12, ThemeHelper.BTN_BLUE_BORDER, 2, 2, 12, 8))
			btn.add_theme_stylebox_override("hover", ThemeHelper.make_box(ThemeHelper.BTN_BLUE, 12, ThemeHelper.BTN_BLUE_BORDER, 2, 2, 12, 8))
			btn.add_theme_color_override("font_color", Color.WHITE)
		else:
			btn.add_theme_stylebox_override("normal", ThemeHelper.make_box(Color("#ead7b4"), 12, Color("#bfa57a"), 2, 2, 12, 8))
			btn.add_theme_stylebox_override("hover", ThemeHelper.make_box(Color("#e5cea6"), 12, Color("#bfa57a"), 2, 2, 12, 8))
			btn.add_theme_color_override("font_color", ThemeHelper.INK_MEDIUM)
		btn.add_theme_font_override("font", ThemeHelper.get_font())
		btn.add_theme_font_size_override("font_size", 14)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _on_name_changed(_new_text: String) -> void:
	if _error_panel.visible:
		_error_panel.visible = false

func _on_submit_text(_text: String) -> void:
	_on_start_pressed()

func _on_start_pressed() -> void:
	var cleaned := _name_input.text.strip_edges()
	if cleaned.is_empty():
		SoundFX.play_trap()
		_shell.trigger_shake()
		_error_label.text = "إيه ده، مكسوف تكتب اسمك من دلوقتي؟ اكتب اسمك عشان نعرف نكتبلك الشهادة الحمرا!"
		_error_panel.visible = true
		return
	if cleaned.length() < 2:
		SoundFX.play_trap()
		_shell.trigger_shake()
		_error_label.text = "حرف واحد إيه يا ناصح؟ اكتب اسمك كامل عشان الأستاذ يندهلك في الطابور!"
		_error_panel.visible = true
		return
	SoundFX.play_click()
	exam_started.emit(cleaned, _selected_confidence)
