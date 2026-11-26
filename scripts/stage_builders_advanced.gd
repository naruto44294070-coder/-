class_name StageBuildersAdvanced
extends RefCounted

class DraggableCard extends PanelContainer:
	signal dragged_moved(card: DraggableCard)
	signal dragged_released(card: DraggableCard, was_moved: bool)

	var _dragging: bool = false
	var _moved: bool = false
	var _start_mouse: Vector2 = Vector2.ZERO
	var _base_pos: Vector2 = Vector2.ZERO
	var _clamp_min: Vector2 = Vector2(-9999, -9999)
	var _clamp_max: Vector2 = Vector2(9999, 9999)
	var _lock_y: bool = false
	var _return_on_release: bool = false
	var _rest_z: int = 0
	var home_pos: Vector2 = Vector2.ZERO

	func configure(clamp_min: Vector2, clamp_max: Vector2, lock_y: bool = false, return_on_release: bool = false) -> void:
		_clamp_min = clamp_min
		_clamp_max = clamp_max
		_lock_y = lock_y
		_return_on_release = return_on_release
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_dragging = true
				_moved = false
				_start_mouse = get_global_mouse_position()
				_base_pos = position
				_rest_z = z_index
				z_index = 30
				accept_event()
			else:
				if _dragging:
					_dragging = false
					z_index = _rest_z
					var did_move := _moved
					dragged_released.emit(self, did_move)
					if _return_on_release:
						position = home_pos
					accept_event()
		elif event is InputEventMouseMotion and _dragging:
			var delta := get_global_mouse_position() - _start_mouse
			if delta.length() > 7.0:
				_moved = true
			var next_pos := _base_pos + delta
			if _lock_y:
				next_pos.y = _base_pos.y
			next_pos.x = clampf(next_pos.x, _clamp_min.x, _clamp_max.x)
			next_pos.y = clampf(next_pos.y, _clamp_min.y, _clamp_max.y)
			position = next_pos
			dragged_moved.emit(self)
			accept_event()

class SquareGridControl extends Control:
	func _init() -> void:
		custom_minimum_size = Vector2(156, 156)

	func _draw() -> void:
		var m := 8.0
		var w := size.x - m * 2.0
		var h := size.y - m * 2.0
		var side := minf(w, h)
		var ox := (size.x - side) * 0.5
		var oy := (size.y - side) * 0.5
		var ink := ThemeHelper.INK_DARK
		draw_rect(Rect2(Vector2(ox, oy), Vector2(side, side)), ink, false, 4.0)
		var c1 := side / 3.0
		var c2 := (side * 2.0) / 3.0
		draw_line(Vector2(ox + c1, oy), Vector2(ox + c1, oy + side), ink, 3.5)
		draw_line(Vector2(ox + c2, oy), Vector2(ox + c2, oy + side), ink, 3.5)
		draw_line(Vector2(ox, oy + c1), Vector2(ox + side, oy + c1), ink, 3.5)
		draw_line(Vector2(ox, oy + c2), Vector2(ox + side, oy + c2), ink, 3.5)

class InkCoverControl extends Control:
	signal ink_cleared_now

	var wipe_progress: float = 0.0
	var cleared: bool = false
	var _wiping: bool = false
	var _last_pos: Vector2 = Vector2.ZERO

	func _init() -> void:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _draw() -> void:
		var alpha := clampf(1.0 - wipe_progress / 100.0, 0.0, 1.0)
		if alpha <= 0.04:
			return
		draw_rect(Rect2(Vector2.ZERO, size), Color(ThemeHelper.PAPER, alpha * 0.65))
		var ink_col := Color("#1a1614", alpha)
		var cx := size.x * 0.5
		var cy := size.y * 0.5
		var pts := PackedVector2Array([
			Vector2(cx - 140, cy - 35),
			Vector2(cx - 75, cy - 58),
			Vector2(cx + 15, cy - 50),
			Vector2(cx + 115, cy - 55),
			Vector2(cx + 150, cy - 18),
			Vector2(cx + 142, cy + 36),
			Vector2(cx + 72, cy + 56),
			Vector2(cx - 25, cy + 48),
			Vector2(cx - 115, cy + 56),
			Vector2(cx - 155, cy + 20)
		])
		draw_colored_polygon(pts, ink_col)
		draw_circle(Vector2(cx - 155, cy - 42), 11.0, ink_col)
		draw_circle(Vector2(cx + 158, cy + 44), 13.0, ink_col)
		draw_circle(Vector2(cx + 152, cy - 46), 8.0, ink_col)
		draw_circle(Vector2(cx - 140, cy + 48), 9.0, ink_col)

	func _gui_input(event: InputEvent) -> void:
		if cleared:
			return
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_wiping = true
				_last_pos = event.position
			else:
				_wiping = false
			accept_event()
		elif event is InputEventMouseMotion and _wiping:
			var dist := event.position.distance_to(_last_pos)
			if dist > 5.0:
				_last_pos = event.position
				wipe_progress = minf(100.0, wipe_progress + dist * 0.25)
				queue_redraw()
				if wipe_progress >= 75.0 and not cleared:
					cleared = true
					mouse_filter = Control.MOUSE_FILTER_IGNORE
					ink_cleared_now.emit()
			accept_event()

class ScaleVisual extends Control:
	var beam_deg: float = -13.0

	func set_tilt(deg: float) -> void:
		var tw := create_tween()
		tw.tween_property(self, "beam_deg", deg, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var cx := size.x * 0.5
		var base_y := size.y - 16.0
		var pivot := Vector2(cx, base_y - 60.0)
		var wood := Color("#5c452d")
		var pan_col := Color("#9e7b52")

		# Base & pillar
		draw_line(Vector2(cx - 56, base_y), Vector2(cx + 56, base_y), wood, 10.0)
		draw_line(Vector2(cx, base_y), pivot, wood, 10.0)

		# Tilted beam
		var rad := deg_to_rad(beam_deg)
		var half_len := 135.0
		var dir := Vector2(cos(rad), sin(rad))
		var left_end := pivot - dir * half_len
		var right_end := pivot + dir * half_len
		draw_line(left_end, right_end, wood, 8.0)

		# Pans
		for p_end in [left_end, right_end]:
			var pan_top: Vector2 = p_end + Vector2(0, -14)
			draw_line(p_end, pan_top, wood, 3.0)
			draw_rect(Rect2(pan_top - Vector2(38, 6), Vector2(76, 12)), pan_col)
			draw_rect(Rect2(pan_top - Vector2(38, 6), Vector2(76, 12)), wood, false, 2.0)

		# Pivot pin
		draw_circle(pivot, 8.0, ThemeHelper.HEADER_RED)
		draw_arc(pivot, 8.0, 0, TAU, 20, Color("#fdf6e7"), 2.0, true)

static func make_image_box(img_file: String, w: int, h: int) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = load("res://assets/images/" + img_file)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.custom_minimum_size = Vector2(w, h)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

static func build_stage(
	stage: int,
	view: Node,
	content_box: VBoxContainer,
	btn_row: HBoxContainer,
	hint_lbl: Label,
	skip_btn: Button
) -> void:
	match stage:
		9:
			_build_stage_9(view, content_box, btn_row, hint_lbl, skip_btn)
		10:
			_build_stage_10(view, content_box, btn_row, hint_lbl, skip_btn)
		11:
			_build_stage_11(view, content_box, btn_row, hint_lbl, skip_btn)
		12:
			_build_stage_12(view, content_box, btn_row, hint_lbl, skip_btn)
		13:
			_build_stage_13(view, content_box, btn_row, hint_lbl, skip_btn)
		14:
			_build_stage_14(view, content_box, btn_row, hint_lbl, skip_btn)
		15:
			_build_stage_15(view, content_box, btn_row, hint_lbl, skip_btn)
		16:
			_build_stage_16(view, content_box, btn_row, hint_lbl, skip_btn)

static func _add_traps_and_skip(
	view: Node,
	btn_row: HBoxContainer,
	skip_btn: Button,
	specs: Array,
	skip_roasts: Array[String]
) -> void:
	for s in specs:
		var b := Button.new()
		b.text = s[0]
		b.custom_minimum_size = Vector2(s[1], 82)
		ThemeHelper.style_chunky_button(b, s[2], s[3], s[4], s[5])
		var cb: Callable = s[6]
		b.pressed.connect(cb)
		btn_row.add_child(b)
	skip_btn.pressed.connect(func(): view.call("on_bottom_roast", skip_roasts))

static func _build_stage_9(view: Node, content_box: VBoxContainer, btn_row: HBoxContainer, hint_lbl: Label, skip_btn: Button) -> void:
	content_box.add_child(ThemeHelper.make_label("زهقنا من الأرقام والكلام، خدلك لغز بالصور.\nبس برضه الأستاذ حاطط فخ للي إيده سابقة مخه!", 15, ThemeHelper.INK_MUTED))
	content_box.add_child(ThemeHelper.make_label("القطة ميتة من الجوع... أكّلها بسرعة قبل ما تمشي!", 19, ThemeHelper.INK_MEDIUM))

	var stage_field := Control.new()
	stage_field.custom_minimum_size = Vector2(520, 270)
	stage_field.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content_box.add_child(stage_field)

	var cat_frame := PanelContainer.new()
	cat_frame.position = Vector2(185, 6)
	cat_frame.custom_minimum_size = Vector2(150, 146)
	cat_frame.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fdf6e7"), 14, Color("#bfa57a"), 2, 2, 6, 6))
	cat_frame.add_child(make_image_box("cat.jpg", 136, 132))
	stage_field.add_child(cat_frame)

	# Boot trap button
	var boot_btn := Button.new()
	boot_btn.position = Vector2(56, 168)
	boot_btn.custom_minimum_size = Vector2(104, 96)
	ThemeHelper.style_chunky_button(boot_btn, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 14)
	var boot_img := make_image_box("boot.jpg", 86, 78)
	boot_img.set_anchors_preset(Control.PRESET_CENTER)
	boot_btn.add_child(boot_img)
	boot_btn.pressed.connect(func():
		view.call("on_trap_hit", [
			"هتأكّل القطة جزمة قديمة معفّنة يا مفتري؟! طار أول قلب!",
			"لسه مصمّم تأكّلها جزمة؟! فاضلك قلب واحد قبل ما القطة تخربشك!",
			"القطة طفشت منك ومشيت! خسرت آخر قلب يا ناصح!"
		])
	)
	stage_field.add_child(boot_btn)

	# Draggable Fish card in the middle
	var fish_card := DraggableCard.new()
	fish_card.position = Vector2(190, 166)
	fish_card.home_pos = fish_card.position
	fish_card.custom_minimum_size = Vector2(140, 98)
	fish_card.add_theme_stylebox_override("panel", ThemeHelper.make_box(ThemeHelper.BTN_GREEN, 14, ThemeHelper.BTN_GREEN_BORDER, 0, 6, 8, 8))
	fish_card.add_child(make_image_box("fish.jpg", 122, 82))
	fish_card.configure(Vector2(0, -10), Vector2(380, 170), false, true)
	fish_card.dragged_released.connect(func(card: DraggableCard, moved: bool):
		if not moved:
			view.call("on_trap_hit", [
				"بتدوس على الزرار ليه؟ هي السمكة هتنط في بق القطة لوحدها يعني؟! طار أول قلب!",
				"تاني بتدوس عليها في مكانها؟! فاضلك قلب واحد والقطة ماتت من الجوع!",
				"القطة سابت اللجنة ومشيت وإنت لسه بتدوس على السمكة! طار آخر قلب!"
			])
			return
		if card.get_global_rect().grow(24.0).intersects(cat_frame.get_global_rect()):
			view.call("on_pass")
	)
	stage_field.add_child(fish_card)

	# Key trap button
	var key_btn := Button.new()
	key_btn.position = Vector2(360, 168)
	key_btn.custom_minimum_size = Vector2(104, 96)
	ThemeHelper.style_chunky_button(key_btn, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 14)
	var key_img := make_image_box("key.jpg", 86, 78)
	key_img.set_anchors_preset(Control.PRESET_CENTER)
	key_btn.add_child(key_img)
	key_btn.pressed.connect(func():
		view.call("on_trap_hit", [
			"القطة هتهضم مفتاح حديد إزاي يا عبقري؟! طار قلب!",
			"بتأكّلها حديد تاني؟! فاضلك قلب واحد والأستاذ بيتفرج عليك!",
			"أسنان القطة اتكسرت من المفتاح وإنت ضيّعت آخر قلب!"
		])
	)
	stage_field.add_child(key_btn)

	btn_row.visible = false
	hint_lbl.text = "الأكل الطازة قدامك أهو... بس يا ترى القطة هتاكله إزاي؟"
	skip_btn.pressed.connect(func():
		view.call("on_bottom_roast", [
			"مفيش تخطّي! القطة جعانة ومستنية تاكل، اتصرف!",
			"هو إنت كل مرحلة بتيجي تدوس على السطر ده وتستنى معجزة؟",
			"القطة بتبصلك بغيظ دلوقتي... شوف الصورة كويس!",
			"أيوة كمّل دوس هنا لحد ما القطة تاكلك إنت!"
		])
	)

static func _build_stage_10(view: Node, content_box: VBoxContainer, btn_row: HBoxContainer, hint_lbl: Label, skip_btn: Button) -> void:
	content_box.add_child(ThemeHelper.make_label("الأستاذ قفل صندوق النجاح بمفتاح وخلاه جوه اللجنة.\nاللي فاكر إنه هيتفتح بالضغط على الزرار الأخضر يبقى طيب أوي!", 15, ThemeHelper.INK_MUTED))
	content_box.add_child(ThemeHelper.make_label("افتح الصندوق المقفول عشان تعدّي المرحلة!", 19, ThemeHelper.INK_MEDIUM))

	var field := Control.new()
	field.custom_minimum_size = Vector2(520, 165)
	field.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content_box.add_child(field)

	var box_card := DraggableCard.new()
	box_card.position = Vector2(185, 10)
	box_card.custom_minimum_size = Vector2(150, 146)
	box_card.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fdf6e7"), 14, Color("#bfa57a"), 2, 2, 6, 6))
	box_card.add_child(make_image_box("box.jpg", 136, 132))
	box_card.configure(Vector2(10, 0), Vector2(360, 16), false, false)

	var key_card := DraggableCard.new()
	key_card.position = Vector2(215, 38)
	key_card.home_pos = key_card.position
	key_card.custom_minimum_size = Vector2(92, 92)
	key_card.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fdf6e7"), 12, Color("#bfa57a"), 2, 2, 6, 6))
	key_card.add_child(make_image_box("key.jpg", 78, 78))
	key_card.configure(Vector2(0, 0), Vector2(420, 72), false, true)
	key_card.z_index = 1

	box_card.z_index = 5
	box_card.dragged_released.connect(func(_c: DraggableCard, moved: bool):
		if not moved:
			SoundFX.play_click()
			view.call("show_roast", "الصندوق مقفول بقفل تقيل، ومفيش أي مفتاح ظاهر قدامك!")
	)
	key_card.dragged_released.connect(func(c: DraggableCard, moved: bool):
		if not moved:
			SoundFX.play_click()
			view.call("show_roast", "لقيت المفتاح! بس هو هيمشي لوحده لحد القفل؟")
			return
		if c.get_global_rect().grow(24.0).intersects(box_card.get_global_rect()):
			view.call("on_pass")
	)

	field.add_child(key_card)
	field.add_child(box_card)

	_add_traps_and_skip(view, btn_row, skip_btn, [
		["١٢٣٤", 110, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 22, func():
			view.call("on_trap_hit", ["١٢٣٤ إيه يا بطل؟ ده قفل بمفتاح مش شاشة موبايل! طار أول قلب!", "برضه بتجرّب باسورد؟! فاضلك قلب واحد واللجنة بتضحك عليك!", "كتبت ١٢٣٤ لحد ما الصفر جه لحد عندك! طار آخر قلب!"])
		],
		["افتح الصندوق", 175, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 20, func():
			view.call("on_trap_hit", ["بجد فاكر الصندوق هيتفتح بكلمة «افتح الصندوق»؟! طار قلب!", "تاني بتدوس على الزرار الأخضر؟ فاضلك قلب واحد، صحصح شوية!", "الأخضر قفلك الامتحان بالضبّة والمفتاح! طار آخر قلب!"])
		],
		["كسّر القفل", 110, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 20, func():
			view.call("on_trap_hit", ["تكسّر إيه يا بلطجي؟ إحنا في مدرسة مش في خناقة! طار قلب!", "لسه عايز تكسّر الصندوق؟ فاضلك قلب واحد قبل الطرد!", "اتكسرت قلوبك كلها والقفل متحركش مللي واحد!"])
		]
	], [
		"مفيش مفتاح ماستر هنا، اتصرف بدماغك!",
		"هو كل ما تتزنق تدوس على السطر ده؟",
		"الصندوق ملهوش دعوة بالكلام الأحمر ده!",
		"أيوة كمّل دوس هنا لحد ما الصندوق يصدي!"
	])
	hint_lbl.text = "يا إما الزرار الأخضر هيفتحه، يا إما الباسورد ١٢٣٤... جرب كده!"

static func _build_stage_11(view: Node, content_box: VBoxContainer, btn_row: HBoxContainer, hint_lbl: Label, skip_btn: Button) -> void:
	content_box.add_child(ThemeHelper.make_label("سؤال هندسة بس خبيث حبتين.\nاللي هيعدّ بسرعة من على الوش هيلبس في الحيط فورًا!", 15, ThemeHelper.INK_MUTED))
	content_box.add_child(ThemeHelper.make_label("الشكل ده فيه كام مربع بالظبط؟", 19, ThemeHelper.INK_MEDIUM))

	var grid_card := PanelContainer.new()
	grid_card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid_card.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fdf6e7"), 14, Color("#bfa57a"), 2, 2, 12, 12))
	grid_card.add_child(SquareGridControl.new())
	content_box.add_child(grid_card)

	_add_traps_and_skip(view, btn_row, skip_btn, [
		["٩", 110, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 28, func():
			view.call("on_trap_hit", ["٩ دول المربعات الصغيرة بس يا فالح! بص على الشكل كله! طار أول قلب!", "لسه بتقول ٩؟! إنت ما بتشوفش المربعات الكبيرة ولا إيه؟ فاضلك قلب!", "٩؟! والله ما تستاهل تعدّي السؤال ده، طار آخر قلب!"])
		],
		["١٠", 175, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 30, func():
			view.call("on_trap_hit", ["٩ صغيرين و١ كبير = ١٠؟ ده فخ للمستعجلين يا عبقري! طار قلب!", "تاني بتدوس ١٠؟! ناسي المربعات الوسط يا ناصح! فاضلك قلب واحد!", "الزرار الأخضر ضحك عليك تاني وخسرت آخر قلب!"])
		],
		["١٤", 110, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 28, func():
			view.call("on_pass")
		]
	], [
		"عدّ بمخك يا بطل، مفيش تخطّي هنا!",
		"بتدوس هنا بدل ما تعدّ المربعات؟ كسلان أوي!",
		"كل مربع متداخل بيتحسب يا ناصح، بطّل تدوس تحت!",
		"الأستاذ زهق منك، ركّز في الرسمة فوق!"
	])
	hint_lbl.text = "٩ صغيرين و١ كبير بره يبقوا ١٠... سهلة خالص أهي!"

static func _build_stage_12(view: Node, content_box: VBoxContainer, btn_row: HBoxContainer, hint_lbl: Label, skip_btn: Button) -> void:
	content_box.add_child(ThemeHelper.make_label("زميلك الغشيم دلق دواية الحبر على ورقة الامتحان وغطّى السؤال!\nالأستاذ ملوش دعوة... لازم تعرف الإجابة الصح وتدوس عليها.", 15, ThemeHelper.INK_MUTED))
	content_box.add_child(ThemeHelper.make_label("اعرف اللي تحت الحبر وجاوب صح!", 19, ThemeHelper.INK_MEDIUM))

	var note_card := PanelContainer.new()
	note_card.custom_minimum_size = Vector2(440, 148)
	note_card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	note_card.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fdf6e7"), 14, Color("#bfa57a"), 2, 2, 16, 12))
	note_card.clip_contents = true
	content_box.add_child(note_card)

	var note_vb := VBoxContainer.new()
	note_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	note_vb.add_theme_constant_override("separation", 8)
	note_card.add_child(note_vb)

	note_vb.add_child(ThemeHelper.make_label("الشاطر يدوس رقم ١...\nبس لو مكتوب تحت «الأستاذ غلس» دوس رقم ٣!", 19, ThemeHelper.INK_DARK))
	note_vb.add_child(ThemeHelper.make_label("ملاحظة سرية: الأستاذ غلس فعلاً!", 14, ThemeHelper.INK_SKIP_RED))

	var ink_cover := InkCoverControl.new()
	ink_cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	note_card.add_child(ink_cover)

	_add_traps_and_skip(view, btn_row, skip_btn, [
		["١", 110, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 28, func():
			if not ink_cover.cleared:
				view.call("on_trap_hit", ["إنت بتهبد أرقام والحبر مغطّي السؤال؟! إيه الثقة دي؟ طار أول قلب!", "برضه بتخمن والحبر لسه موجود؟ فاضلك قلب واحد يا ناصح!", "خسرت آخر قلب بالبركة من غير ما تشوف السؤال أصلاً!"])
			else:
				view.call("on_trap_hit", ["وقعت! مكملتش قراية السطر التاني ليه؟ طار قلب!", "إنت شوفت رقم ١ وجريت تدوس؟ فاضلك قلب واحد، اقرأ الشرط كويس!", "ضيّعت آخر قلب عشان قريت نص السطر وبس!"])
		],
		["٢", 175, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 30, func():
			if not ink_cover.cleared:
				view.call("on_trap_hit", ["دست ٢ والحبر مغطّي الورقة كلها؟! إنت بتقرا بالنية؟ طار قلب!", "تاني ٢ بالبركة؟ فاضلك قلب واحد قبل ما الورقة تتسحب!", "مبروك! الزرار الأخضر ضحك عليك وإنت مش شايف حاجة!"])
			else:
				view.call("on_trap_hit", ["رقم ٢ مش مكتوب تحت الحبر أصلاً يا عبقري! طار قلب!", "برضه بتدوس ٢؟ فاضلك قلب واحد، افتح عينك على الكلام!", "طارت كل قلوبك وإنت مش شايف غير الزرار الأخضر!"])
		],
		["٣", 110, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 28, func():
			if not ink_cover.cleared:
				view.call("on_trap_hit", ["تخمينك طلع في الهوا عشان الحبر مغطّي الكلام! طار قلب!", "بطّل هبد والحبر لسه ع الورقة! فاضلك قلب واحد!", "خسرت آخر قلب بالتخمين... نضّف الورقة المرة الجاية!"])
			else:
				view.call("on_pass")
		]
	], [
		"مفيش تخطّي! شوف حل للحبر اللي ع الورقة!",
		"بتدوس هنا والحبر مش هيتمسح لوحده على فكرة!",
		"لو قعدت تدوس هنا لبكرة الحبر هيفضل مكانه!",
		"الأستاذ زهق منك، ركّز في الورقة فوق!"
	])
	hint_lbl.text = "الزرار الأخضر ٢ شكله واثق في نفسه... ولا الحبر بيقول حاجة تانية؟"

static func _build_stage_13(view: Node, content_box: VBoxContainer, btn_row: HBoxContainer, hint_lbl: Label, skip_btn: Button) -> void:
	content_box.add_child(ThemeHelper.make_label("الأستاذ جاب تلفزيون قديم في اللجنة، بس السلك بتاعه قصير ومش طايل.\nاللي فاكر إن الزرار الأخضر هيشغّله بالنية يبقى بيحلم!", 15, ThemeHelper.INK_MUTED))
	content_box.add_child(ThemeHelper.make_label("شغّل التلفزيون عشان نشوف نتيجة الامتحان!", 19, ThemeHelper.INK_MEDIUM))

	var room_panel := PanelContainer.new()
	room_panel.custom_minimum_size = Vector2(520, 152)
	room_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	room_panel.layout_direction = Control.LAYOUT_DIRECTION_LTR
	room_panel.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fdf6e7"), 14, Color("#bfa57a"), 2, 2, 8, 8))
	room_panel.clip_contents = true
	content_box.add_child(room_panel)

	var room := Control.new()
	room.custom_minimum_size = Vector2(500, 136)
	room_panel.add_child(room)

	# Draggable TV + Short cord + plug tip
	var tv_card := DraggableCard.new()
	tv_card.position = Vector2(12, 16)
	tv_card.custom_minimum_size = Vector2(180, 104)
	tv_card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	tv_card.configure(Vector2(6, 16), Vector2(56, 16), true, false)

	var tv_row := HBoxContainer.new()
	tv_row.add_theme_constant_override("separation", 0)
	tv_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv_card.add_child(tv_row)

	var tv_box := PanelContainer.new()
	tv_box.custom_minimum_size = Vector2(124, 104)
	tv_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv_box.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fffaf0"), 12, Color("#bfa57a"), 2, 2, 4, 4))
	tv_box.add_child(make_image_box("tv.jpg", 114, 94))
	tv_row.add_child(tv_box)

	var tv_on_overlay := PanelContainer.new()
	tv_on_overlay.visible = false
	tv_on_overlay.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#1d6b34", 0.92), 10, Color.TRANSPARENT, 0, 0, 4, 4))
	tv_on_overlay.add_child(ThemeHelper.make_label("اشتغل!", 16, Color.WHITE))
	tv_box.add_child(tv_on_overlay)

	var cord := ColorRect.new()
	cord.color = ThemeHelper.INK_DARK
	cord.custom_minimum_size = Vector2(32, 6)
	cord.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cord.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv_row.add_child(cord)

	var plug_tip := PanelContainer.new()
	plug_tip.custom_minimum_size = Vector2(22, 24)
	plug_tip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	plug_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plug_tip.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#3c3026"), 4, Color("#1f1711"), 1, 1, 2, 2))
	tv_row.add_child(plug_tip)

	# Draggable Socket
	var sock_card := DraggableCard.new()
	sock_card.position = Vector2(396, 22)
	sock_card.custom_minimum_size = Vector2(90, 90)
	sock_card.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fffaf0"), 12, Color("#bfa57a"), 2, 2, 4, 4))
	sock_card.add_child(make_image_box("socket.jpg", 80, 80))
	sock_card.configure(Vector2(170, 4), Vector2(408, 42), false, false)

	room.add_child(tv_card)
	room.add_child(sock_card)

	var state := {"connected": false}
	var check_connect := func(_c: DraggableCard):
		if state["connected"]:
			return
		var p_center := plug_tip.get_global_rect().get_center()
		var s_center := sock_card.get_global_rect().get_center()
		if p_center.distance_to(s_center) <= 44.0:
			state["connected"] = true
			tv_on_overlay.visible = true
			SoundFX.play_win()
			var t := view.get_tree().create_timer(0.42)
			t.timeout.connect(func():
				if is_instance_valid(view):
					view.call("on_pass")
			)

	tv_card.dragged_moved.connect(check_connect)
	sock_card.dragged_moved.connect(check_connect)

	tv_card.dragged_released.connect(func(_c: DraggableCard, moved: bool):
		if state["connected"]:
			return
		if not moved:
			SoundFX.play_click()
			view.call("show_roast", "التلفزيون فاصل كهربا خالص! لازم الفيشة تدخل في البريزة.")
		else:
			SoundFX.play_click()
			view.call("show_roast", "السلك قصير ومش طايل البريزة! هتعمل إيه بقى يا هندسة؟")
	)
	sock_card.dragged_released.connect(func(_c: DraggableCard, moved: bool):
		if not state["connected"] and not moved:
			SoundFX.play_click()
			view.call("show_roast", "دي البريزة اللي مفروض الفيشة تركب فيها... بس المسافة بعيدة!")
	)

	_add_traps_and_skip(view, btn_row, skip_btn, [
		["زق الفيشة", 110, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 19, func():
			view.call("on_trap_hit", ["هتزق الفيشة بإيدك والسلك قصير؟ هو السلك مطاط يعني؟! طار أول قلب!", "تاني بتدوس على الزرار البرتقالي؟ السلك مش هيطول لوحده! فاضلك قلب!", "قطعت السلك في خيالك وخسرت آخر قلب!"])
		],
		["شغّل التلفزيون", 175, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 20, func():
			view.call("on_trap_hit", ["بتشغّل تلفزيون من غير كهربا؟ ده لو سحر مش هيشتغل! طار قلب!", "برضه بتدوس على الزرار الأخضر؟ فاضلك قلب واحد، فكّر في الفيشة!", "الزرار الأخضر جابلك قفلة في اللجنة وطار آخر قلب!"])
		],
		["حط شوكة", 110, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 19, func():
			view.call("on_trap_hit", ["حطيت شوكة حديد في الكهربا؟! شعرك وقف في اللجنة! طار أول قلب!", "بتجرّب الشوكة تاني؟ إنت بايع عمرك ولا إيه؟ فاضلك قلب!", "اتكهربت في اللجنة وطارت كل قلوبك رسمي!"])
		]
	], [
		"مفيش كهربائي في اللجنة، اتصرف إنت!",
		"كل ما تتزنق تيجي تدوس على السطر ده؟",
		"التلفزيون مش هيشتغل من الكلام الأحمر ده!",
		"أيوة كمّل دوس هنا لحد ما النور يقطع خالص!"
	])
	hint_lbl.text = "اضغط على «شغّل التلفزيون» وهينوّر في ثانية... يمكن!"

static func _build_stage_14(view: Node, content_box: VBoxContainer, btn_row: HBoxContainer, hint_lbl: Label, skip_btn: Button) -> void:
	content_box.add_child(ThemeHelper.make_label("كفّة فيها بطيخة تقيلة وكفّة فيها تفاحة غلبانة...\nالأستاذ حالف مفيش خروج غير لما الكفّتين يبقوا قد بعض بالظبط!", 15, ThemeHelper.INK_MUTED))
	content_box.add_child(ThemeHelper.make_label("خلّي كفّتين الميزان متساويين بالظبط!", 19, ThemeHelper.INK_MEDIUM))

	var scale_panel := PanelContainer.new()
	scale_panel.custom_minimum_size = Vector2(520, 175)
	scale_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	scale_panel.layout_direction = Control.LAYOUT_DIRECTION_LTR
	scale_panel.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fdf6e7"), 14, Color("#bfa57a"), 2, 2, 8, 8))
	content_box.add_child(scale_panel)

	var arena := Control.new()
	arena.custom_minimum_size = Vector2(500, 160)
	scale_panel.add_child(arena)

	var scale_vis := ScaleVisual.new()
	scale_vis.set_anchors_preset(Control.PRESET_FULL_RECT)
	scale_vis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arena.add_child(scale_vis)

	var melon_home := Vector2(86, 36)
	var apple_home := Vector2(354, 18)

	var melon := DraggableCard.new()
	melon.position = melon_home
	melon.home_pos = melon_home
	melon.custom_minimum_size = Vector2(74, 74)
	melon.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fffaf0"), 12, Color("#bfa57a"), 2, 2, 4, 4))
	melon.add_child(make_image_box("watermelon.jpg", 64, 64))
	melon.configure(Vector2(-30, -20), Vector2(440, 120), false, false)
	arena.add_child(melon)

	var apple := DraggableCard.new()
	apple.position = apple_home
	apple.home_pos = apple_home
	apple.custom_minimum_size = Vector2(62, 62)
	apple.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fffaf0"), 12, Color("#bfa57a"), 2, 2, 4, 4))
	apple.add_child(make_image_box("apple.jpg", 52, 52))
	apple.configure(Vector2(-30, -20), Vector2(440, 120), false, false)
	arena.add_child(apple)

	var st := {"melon_on": true, "apple_on": true, "won": false}
	var update_scale := func(card: DraggableCard, is_melon: bool, moved: bool):
		if st["won"]:
			return
		if not moved:
			SoundFX.play_click()
			view.call("show_roast", "البطيخة دي تقيلة أوي ومبوظة الميزان!" if is_melon else "التفاحة خفيفة مش قادرة ترفع البطيخة قصادها!")
			return
		var home := melon_home if is_melon else apple_home
		var off := card.position.distance_to(home) >= 68.0
		if is_melon:
			st["melon_on"] = not off
			if not off:
				card.position = melon_home
		else:
			st["apple_on"] = not off
			if not off:
				card.position = apple_home

		var m_on: bool = st["melon_on"]
		var a_on: bool = st["apple_on"]
		if m_on and a_on:
			scale_vis.set_tilt(-13.0)
		elif m_on and not a_on:
			scale_vis.set_tilt(-16.0)
		elif not m_on and a_on:
			scale_vis.set_tilt(10.0)
		else:
			scale_vis.set_tilt(0.0)
			st["won"] = true
			SoundFX.play_win()
			var t := view.get_tree().create_timer(0.36)
			t.timeout.connect(func():
				if is_instance_valid(view):
					view.call("on_pass")
			)
			return
		if off:
			SoundFX.play_click()
			view.call("show_roast", "الكفّة التانية هي اللي طبّت دلوقتي! لسه الميزان مش متساوي!")

	melon.dragged_released.connect(func(c: DraggableCard, moved: bool): update_scale.call(c, true, moved))
	apple.dragged_released.connect(func(c: DraggableCard, moved: bool): update_scale.call(c, false, moved))

	_add_traps_and_skip(view, btn_row, skip_btn, [
		["تفاحة زيادة", 115, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 18, func():
			view.call("on_trap_hit", ["تفاحة كمان هتوزن البطيخة كلها إزاي يا عبقري؟! طار أول قلب!", "تاني بتختار تفاحة زيادة؟ فاضلك قلب واحد والميزان لسه مايل!", "التفاحة طيّرتلك آخر قلب والبطيخة لسه مكانها!"])
		],
		["٢ كيلو حديد", 175, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 20, func():
			view.call("on_trap_hit", ["مين قالك إن البطيخة ٢ كيلو بالظبط؟! بهبدك بوظت الميزان! طار قلب!", "برضه مصمّم على الزرار الأخضر؟ فاضلك قلب واحد قبل السقوط!", "الحديد كسر الميزان وضاع آخر قلب يا أستاذ!"])
		],
		["بطيخة كمان", 115, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 18, func():
			view.call("on_trap_hit", ["لو حطيت بطيخة تانية على الكفّة التانية هتبقى أتقَل برضه! طار قلب!", "لسه بتجيب بطيخ من السوق؟ فاضلك قلب واحد يا فالح!", "فتحت شادر بطيخ وخسرت كل قلوبك!"])
		]
	], [
		"الميزان ملهوش دعوة بالكلام ده، فكّر بره الصندوق!",
		"هو كل ما تلاقي السؤال صعب تيجي تدوس هنا؟",
		"لو فضلت تدوس هنا لبكرة الكفّة مش هتتعدل!",
		"الأستاذ بيضحك عليك... بص على الفاكهة اللي في الميزان!"
	])
	hint_lbl.text = "حط ٢ كيلو حديد على الميزان وهيتظبط فورًا... جرّب وشوف!"

static func _build_stage_15(view: Node, content_box: VBoxContainer, btn_row: HBoxContainer, hint_lbl: Label, skip_btn: Button) -> void:
	content_box.add_child(ThemeHelper.make_label("ورقة الإجابة النموذجية اتسرقت من مكتب الأستاذ قبل ما اللجنة تبدأ!\nواحد من التلاتة دول مخبّيها في شنطته... بس إياك تتهم حد من غير دليل!", 15, ThemeHelper.INK_MUTED))
	content_box.add_child(ThemeHelper.make_label("اختار الشنطة اللي جواها الورقة المسروقة:", 19, ThemeHelper.INK_MEDIUM))

	var field := Control.new()
	field.custom_minimum_size = Vector2(520, 210)
	field.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	field.layout_direction = Control.LAYOUT_DIRECTION_LTR
	content_box.add_child(field)

	var bag_orange := PanelContainer.new()
	bag_orange.position = Vector2(68, 6)
	bag_orange.custom_minimum_size = Vector2(110, 108)
	bag_orange.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fdf6e7"), 14, Color("#bfa57a"), 2, 2, 6, 6))
	bag_orange.add_child(make_image_box("bag_orange.jpg", 96, 96))
	field.add_child(bag_orange)

	var bag_green := PanelContainer.new()
	bag_green.position = Vector2(205, 6)
	bag_green.custom_minimum_size = Vector2(110, 108)
	bag_green.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fdf6e7"), 14, Color("#bfa57a"), 2, 2, 6, 6))
	bag_green.add_child(make_image_box("bag_green.jpg", 96, 96))
	field.add_child(bag_green)

	var bag_blue := PanelContainer.new()
	bag_blue.position = Vector2(342, 6)
	bag_blue.custom_minimum_size = Vector2(110, 108)
	bag_blue.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fdf6e7"), 14, Color("#bfa57a"), 2, 2, 6, 6))
	bag_blue.add_child(make_image_box("bag_blue.jpg", 96, 96))
	field.add_child(bag_blue)

	# Draggable X-Ray Lens
	var lens := DraggableCard.new()
	lens.position = Vector2(214, 118)
	lens.custom_minimum_size = Vector2(92, 92)
	lens.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#dff2ff", 0.78), 46, Color("#4c3a28"), 4, 4, 6, 6))
	lens.configure(Vector2(20, 0), Vector2(410, 126), false, false)

	var lens_lbl := ThemeHelper.make_label("عدسة", 13, ThemeHelper.INK_DARK)
	lens.add_child(lens_lbl)
	field.add_child(lens)

	var st := {"found": false}
	lens.dragged_moved.connect(func(c: DraggableCard):
		var lr := c.get_global_rect()
		if lr.intersects(bag_orange.get_global_rect()):
			st["found"] = true
			c.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#0e2230", 0.90), 46, ThemeHelper.GOLD_SUBTITLE, 4, 4, 6, 6))
			lens_lbl.text = "ورقة الإجابة!"
			lens_lbl.add_theme_color_override("font_color", Color("#ffd166"))
		elif lr.intersects(bag_green.get_global_rect()):
			c.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#0e2230", 0.90), 46, ThemeHelper.GOLD_SUBTITLE, 4, 4, 6, 6))
			lens_lbl.text = "سندوتش جبنة"
			lens_lbl.add_theme_color_override("font_color", Color("#9ae6b4"))
		elif lr.intersects(bag_blue.get_global_rect()):
			c.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#0e2230", 0.90), 46, ThemeHelper.GOLD_SUBTITLE, 4, 4, 6, 6))
			lens_lbl.text = "كتب ومقلمة"
			lens_lbl.add_theme_color_override("font_color", Color("#90cdf4"))
		else:
			c.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#dff2ff", 0.78), 46, Color("#4c3a28"), 4, 4, 6, 6))
			lens_lbl.text = "عدسة"
			lens_lbl.add_theme_color_override("font_color", ThemeHelper.INK_DARK)
	)
	lens.dragged_released.connect(func(_c: DraggableCard, moved: bool):
		if not moved:
			SoundFX.play_click()
			view.call("show_roast", "دي عدسة كشف... بس لازم تعدّيها على الشنط الأول!")
	)

	var accuse := func(bag_id: String):
		if not st["found"]:
			view.call("on_trap_hit", ["بتتهم الشنطة بالظلم من غير ما تفتّش وتشوف جواها؟! مفيش حظ هنا، طار أول قلب!", "لسه بتشاور بالبركة من غير دليل؟! فاضلك قلب واحد، فتّش الشنط الأول!", "خسرت آخر قلب عشان ظلمت الشنطة من غير ما تكشف عليها!"])
			return
		if bag_id == "orange":
			view.call("on_pass")
		elif bag_id == "green":
			view.call("on_trap_hit", ["الشنطة الخضرا فيها سندوتش جبنة قديم يا ناصح! هي دي ورقة الإجابة؟ طار قلب!", "برضه بتختار الزرار الأخضر وإنت لسه شايف جواها أكل؟ فاضلك قلب!", "مبروك! سبت الحرامي ومسكت في السندوتش وضاع آخر قلب!"])
		else:
			view.call("on_trap_hit", ["الشنطة الزرقا فيها مقلمة فاضية! ركّز إنت شوفت إيه بالعدسة! طار قلب!", "تاني بتتهم الشنطة الزرقا؟ فاضلك قلب واحد قبل ما الحرامي يهرب!", "الحرامي طلع من الباب وإنت لسه بتشاور على الشنطة الغلط!"])

	_add_traps_and_skip(view, btn_row, skip_btn, [
		["البرتقالي", 110, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 18, func(): accuse.call("orange")],
		["الخضرا", 175, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 22, func(): accuse.call("green")],
		["الزرقا", 110, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 18, func(): accuse.call("blue")]
	], [
		"مفيش محضر صلح هنا! لازم تفتّش وتطلّع الحرامي!",
		"بتدوس تحت والحرامي واقف قدامك بيتفرج عليك!",
		"الورقة المسروقة مش هنا يا أستاذ، ركّز فوق!",
		"أيوة كمّل دوس هنا لحد ما الحرامي ياخد الدرجة النهائية مكانك!"
	])
	hint_lbl.text = "الشنطة الخضرا شكلها بتاعة طالب غشّاش... ولا إيه؟"

static func _build_stage_16(view: Node, content_box: VBoxContainer, btn_row: HBoxContainer, hint_lbl: Label, skip_btn: Button) -> void:
	var intro_lbl := ThemeHelper.make_label("السؤال ده محتاج هدوء أعصاب وتركيز جامد في تفاصيل الفصل الفاضي ده.\nبص في الصورة كويس أوي وما تشيلش عينك عشان تطلع الغلطة!", 15, ThemeHelper.INK_MUTED)
	content_box.add_child(intro_lbl)

	var q_lbl := ThemeHelper.make_label("إيه الحاجة الغريبة المستخبية جوه الفصل ده؟", 19, ThemeHelper.INK_MEDIUM)
	content_box.add_child(q_lbl)

	var img_panel := PanelContainer.new()
	img_panel.custom_minimum_size = Vector2(440, 186)
	img_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	img_panel.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fdf6e7"), 14, Color("#bfa57a"), 2, 2, 6, 6))
	img_panel.clip_contents = true
	content_box.add_child(img_panel)

	var calm_img := make_image_box("calm_classroom.jpg", 424, 172)
	img_panel.add_child(calm_img)

	var aftermath_box := PanelContainer.new()
	aftermath_box.visible = false
	aftermath_box.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#17120e"), 12, Color.TRANSPARENT, 0, 0, 12, 12))
	var aft_vb := VBoxContainer.new()
	aft_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	aft_vb.add_child(ThemeHelper.make_label("سماح المرة دي... عدّي!", 24, Color.WHITE))
	aft_vb.add_child(ThemeHelper.make_label("خد نفس عميق قبل ما تكمل باقي الامتحان", 13, Color("#d8c7af")))
	aftermath_box.add_child(aft_vb)
	img_panel.add_child(aftermath_box)

	var scare_done := {"done": false}

	_add_traps_and_skip(view, btn_row, skip_btn, [
		["السبورة", 110, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 20, func():
			if scare_done["done"]:
				SoundFX.play_click()
				view.call("show_roast", "خد بُق مية وامسح عرقك يا بطل... وبعدين دوس الزرار الأخضر!")
			else:
				view.call("on_trap_hit", ["السبورة مكتوب عليها واجب عادي يا مستعجل! بص في الصورة أعمق! طار قلب!", "برضه بتهبد في السبورة؟ فاضلك قلب واحد، ركّز في الفصل كويس!", "طارت كل قلوبك قبل ما تركز ثانيتين في الصورة!"])
		],
		["الشباك", 175, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 22, func():
			if scare_done["done"]:
				view.call("on_pass")
			else:
				view.call("on_trap_hit", ["الشباك عادي مفيهوش حاجة! ما تستعجلش وركّز في الصورة الأول! طار قلب!", "تاني بتدوس على الزرار الأخضر بالبركة؟ فاضلك قلب واحد!", "وقعت في فخ التسرع وخسرت آخر قلب!"])
		],
		["الساعة", 110, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 20, func():
			if scare_done["done"]:
				SoundFX.play_click()
				view.call("show_roast", "يا ساتر! ده صوتك وصل لآخر الشارع... دوس الأخضر وكمّل!")
			else:
				view.call("on_trap_hit", ["الساعة شغالة تمام وماشية مظبوط! بص تاني في الصورة! طار قلب!", "لسه بتخمّن من غير ما تبص كويس؟ فاضلك قلب واحد!", "الساعة دقت عليك خلاص وضاع آخر قلب!"])
		]
	], [
		"استنى وبص في الصورة شوية! مفيش تخطّي!",
		"هو إنت خايف من الفصل الفاضي ده ولا إيه؟ ركّز فوق!",
		"بص في التفاصيل كويس... لسه حاجة ما ظهرتش!",
		"إيدك سابقة عينك كالعادة، اصبر وبص في الصورة!"
	])
	hint_lbl.text = "ركّز في تفاصيل الفصل أوي... حاجة غريبة هتبان قدامك بعد لحظات!"

	# 6-second jumpscare timer
	var t6 := view.get_tree().create_timer(6.0)
	t6.timeout.connect(func():
		if not is_instance_valid(view) or not is_instance_valid(img_panel):
			return
		if not view.call("is_playing_stage", 16):
			return
		var scare_layer := ColorRect.new()
		scare_layer.color = Color.BLACK
		scare_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
		scare_layer.z_index = 100
		var horror_tr := make_image_box("jumpscare_horror.jpg", 800, 600)
		horror_tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		horror_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		scare_layer.add_child(horror_tr)
		view.get_tree().root.add_child(scare_layer)
		SoundFX.play_jumpscare()

		# Rapid horror shake
		var shake_tw := scare_layer.create_tween().set_loops()
		shake_tw.tween_property(horror_tr, "position", Vector2(-12, 8), 0.06)
		shake_tw.tween_property(horror_tr, "position", Vector2(14, -10), 0.06)
		shake_tw.tween_property(horror_tr, "position", Vector2(-10, -8), 0.06)
		shake_tw.tween_property(horror_tr, "position", Vector2(10, 10), 0.06)

		var t_end := view.get_tree().create_timer(2.3)
		t_end.timeout.connect(func():
			if is_instance_valid(scare_layer):
				scare_layer.queue_free()
			if not is_instance_valid(view) or not is_instance_valid(img_panel):
				return
			scare_done["done"] = true
			calm_img.visible = false
			aftermath_box.visible = true
			intro_lbl.text = "اتخضّيت يا بطل؟! كنت فاكر الامتحان كله ألغاز وضحك وبس؟\nالأستاذ حب يطّمن على أعصابك... شكلك نطّيت من على الكرسي!"
			q_lbl.text = "الحمد لله على السلامة! قلبك لسه في مكانه ولا وقع في الأرض؟"
			hint_lbl.text = "المفروض قلبك يهدى دلوقتي... ولا لسه بيدق بسرعة؟"
			var btns := btn_row.get_children()
			if btns.size() >= 3:
				(btns[0] as Button).text = "هاتولي مية"
				(btns[1] as Button).text = "لسه عايش، عدّي!"
				(btns[2] as Button).text = "يا لهوي!!"
			for conn in skip_btn.pressed.get_connections():
				skip_btn.pressed.disconnect(conn.callable)
			skip_btn.pressed.connect(func(): view.call("on_pass"))
		)
	)
