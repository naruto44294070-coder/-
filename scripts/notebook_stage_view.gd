class_name NotebookStageView
extends Control

signal lose_life_requested
signal pass_stage_requested
signal restart_game_requested
signal next_stage_requested

const STAGE_TITLES := {
	1: "مرحلة ١: اجمع واتكل على الله",
	2: "مرحلة ٢: ورّينا شطارتك في الحساب",
	3: "مرحلة ٣: ركّز قبل ما تتفضح",
	4: "مرحلة ٤: فكّر بعقلك مش بصوابعك",
	5: "مرحلة ٥: امتحان الإملاء السريع",
	6: "مرحلة ٦: عدّ على صوابعك!",
	7: "مرحلة ٧: ركّز في الترتيب يا بطل",
	8: "مرحلة ٨: امتحان الأعصاب",
	9: "مرحلة ٩: لغز الصور — أكّل القطة!",
	10: "مرحلة ١٠: سر الصندوق المقفول",
	11: "مرحلة ١١: عدّ المربعات لو راجل",
	12: "مرحلة ١٢: مصيبة الحبر!",
	13: "مرحلة ١٣: وصّل الكهربا يا هندسة!",
	14: "مرحلة ١٤: ظبّط كفّة الميزان!",
	15: "مرحلة ١٥: طلّع الحرامي من الشنط!",
	16: "مرحلة ١٦: سؤال قوة الملاحظة!"
}

var _player_name: String = ""
var _stage: int = 1
var _lives: int = 3
var _max_lives: int = 3
var _mistakes: int = 0
var _game_state: String = "PLAYING"

var _shell: NotebookShell
var _lives_text_btn: Button
var _content_box: VBoxContainer
var _btn_row: HBoxContainer
var _hint_lbl: Label
var _skip_btn: Button
var _roast_panel: PanelContainer
var _roast_lbl: Label
var _overlay: ColorRect
var _bottom_clicks: int = 0
var _stage7_step1_done: bool = false

func _init(player_name: String, stage: int, lives: int, max_lives: int, mistakes: int, game_state: String) -> void:
	_player_name = player_name
	_stage = stage
	_lives = lives
	_max_lives = max_lives
	_mistakes = mistakes
	_game_state = game_state

	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL

	_shell = NotebookShell.new(false)
	_shell.set_header("اختبار هبل مصري", STAGE_TITLES.get(stage, ""))
	_shell.set_hearts(lives, stage == 6, func(): on_pass())
	add_child(_shell)

	var body := _shell.body_vbox

	# Exam paper top info strip
	var info_hbox := HBoxContainer.new()
	info_hbox.layout_direction = Control.LAYOUT_DIRECTION_RTL
	info_hbox.add_theme_constant_override("separation", 12)
	body.add_child(info_hbox)

	var stu_lbl := ThemeHelper.make_label("اسم الطالب: " + player_name, 13, Color("#6b5a45"), HORIZONTAL_ALIGNMENT_RIGHT, false)
	stu_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_hbox.add_child(stu_lbl)

	var mid_lbl := ThemeHelper.make_label("امتحان عبيط · ممنوع الآلة الحاسبة", 13, Color("#6b5a45"), HORIZONTAL_ALIGNMENT_CENTER, false)
	mid_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_hbox.add_child(mid_lbl)

	var lives_hbox := HBoxContainer.new()
	lives_hbox.layout_direction = Control.LAYOUT_DIRECTION_RTL
	lives_hbox.add_theme_constant_override("separation", 4)
	info_hbox.add_child(lives_hbox)
	lives_hbox.add_child(ThemeHelper.make_label("الباقي معاك:", 13, Color("#6b5a45"), HORIZONTAL_ALIGNMENT_CENTER, false))
	_lives_text_btn = Button.new()
	_lives_text_btn.text = ThemeHelper.arabic_num(lives)
	ThemeHelper.style_flat_text_button(_lives_text_btn, Color("#6b5a45"), 13, false)
	if stage == 6:
		_lives_text_btn.pressed.connect(func(): on_pass())
	lives_hbox.add_child(_lives_text_btn)
	lives_hbox.add_child(ThemeHelper.make_label("من " + ThemeHelper.arabic_num(max_lives) + " قلوب", 13, Color("#6b5a45"), HORIZONTAL_ALIGNMENT_CENTER, false))

	var sep := HSeparator.new()
	body.add_child(sep)

	# Dynamic stage content container
	_content_box = VBoxContainer.new()
	_content_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_content_box.add_theme_constant_override("separation", 12)
	body.add_child(_content_box)

	# Standard 3-button row (Orange, Green, Blue)
	_btn_row = HBoxContainer.new()
	_btn_row.layout_direction = Control.LAYOUT_DIRECTION_RTL
	_btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_btn_row.add_theme_constant_override("separation", 18)
	body.add_child(_btn_row)

	# Hint + Skip row
	_hint_lbl = ThemeHelper.make_label("", 15, ThemeHelper.INK_HINT_GREEN)
	body.add_child(_hint_lbl)

	var skip_center := CenterContainer.new()
	body.add_child(skip_center)
	_skip_btn = Button.new()
	_skip_btn.text = "عدّي السؤال وخلاص"
	ThemeHelper.style_flat_text_button(_skip_btn, ThemeHelper.INK_SKIP_RED, 19, true)
	skip_center.add_child(_skip_btn)

	# Roast banner
	var roast_holder := CenterContainer.new()
	roast_holder.custom_minimum_size = Vector2(0, 44)
	body.add_child(roast_holder)
	_roast_panel = PanelContainer.new()
	_roast_panel.visible = false
	_roast_panel.add_theme_stylebox_override("panel", ThemeHelper.make_box(ThemeHelper.ROAST_BG, 10, ThemeHelper.ROAST_BORDER, 1, 1, 16, 8))
	_roast_lbl = ThemeHelper.make_label("", 15, ThemeHelper.INK_ROAST)
	_roast_panel.add_child(_roast_lbl)
	roast_holder.add_child(_roast_panel)

	_build_stage(stage)

	if _game_state == "STAGE_CLEAR" or _game_state == "ALL_CLEAR":
		_show_clear_overlay()

func update_lives(new_lives: int, new_mistakes: int) -> void:
	_lives = new_lives
	_mistakes = new_mistakes
	_shell.set_hearts(_lives, _stage == 6, func(): on_pass())
	_lives_text_btn.text = ThemeHelper.arabic_num(_lives)

func show_clear_state(new_state: String, new_lives: int, new_mistakes: int) -> void:
	_game_state = new_state
	_lives = new_lives
	_mistakes = new_mistakes
	_show_clear_overlay()

func is_playing_stage(st: int) -> bool:
	return _stage == st and _game_state == "PLAYING"

func show_roast(text: String) -> void:
	_roast_lbl.text = text
	_roast_panel.visible = true

func on_trap_hit(roasts: Array) -> void:
	if _game_state != "PLAYING":
		return
	var lost_so_far := _max_lives - _lives
	var roast: String = roasts[mini(lost_so_far, roasts.size() - 1)]
	SoundFX.play_trap()
	_shell.trigger_shake()
	show_roast(roast)
	lose_life_requested.emit()

func on_bottom_roast(roasts: Array) -> void:
	if _game_state != "PLAYING":
		return
	SoundFX.play_click()
	_shell.trigger_shake()
	_bottom_clicks += 1
	show_roast(roasts[mini(_bottom_clicks - 1, roasts.size() - 1)])

func on_pass() -> void:
	if _game_state != "PLAYING":
		return
	SoundFX.play_win()
	pass_stage_requested.emit()

func _add_choice_btn(text: String, w: int, bg: Color, hbg: Color, bdg: Color, fsize: int, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(w, 84)
	ThemeHelper.style_chunky_button(b, bg, hbg, bdg, fsize)
	b.pressed.connect(cb)
	_btn_row.add_child(b)
	return b

func _build_stage(st: int) -> void:
	if st >= 9:
		StageBuildersAdvanced.build_stage(st, self, _content_box, _btn_row, _hint_lbl, _skip_btn)
		return

	match st:
		1:
			_content_box.add_child(ThemeHelper.make_label("اقرأ بهدوء. السؤال اللي تحت شكله سؤال، بس هو فخ للمستعجل.\nاللي هيدوس ٤ من غير ما يقرأ هيخسر قلب.", 15, ThemeHelper.INK_MUTED))
			var trap_line := HBoxContainer.new()
			trap_line.layout_direction = Control.LAYOUT_DIRECTION_RTL
			trap_line.alignment = BoxContainer.ALIGNMENT_CENTER
			trap_line.add_theme_constant_override("separation", 6)
			trap_line.add_child(ThemeHelper.make_label("عشان تعدّي المرحلة دوس على الكلمة دي:", 19, ThemeHelper.INK_MEDIUM, HORIZONTAL_ALIGNMENT_CENTER, false))
			var hidden_word := Button.new()
			hidden_word.text = "فخ"
			ThemeHelper.style_flat_text_button(hidden_word, Color("#8c2f1b"), 20, false)
			hidden_word.pressed.connect(func(): on_pass())
			trap_line.add_child(hidden_word)
			_content_box.add_child(trap_line)
			_content_box.add_child(ThemeHelper.make_label("٢ + ٢ = ؟", 52, ThemeHelper.INK_DARK))

			_add_choice_btn("٥", 108, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 32, func():
				on_trap_hit(["٥؟! إنت بتجمع بالبركة ولا بتألّف حساب جديد؟ طار أول قلب!", "لسه مصمّم على الهبد؟ فاضلك قلب واحد لو غلطت تاني هترجع من الأول!", "٥ وبتضيع آخر قلب؟ واضح إن الحساب مش لعبتك خالص!"])
			)
			_add_choice_btn("٤", 172, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 38, func():
				on_trap_hit(["بجد دوست ٤؟! إنت بتقرأ بعينك ولا برجلك؟ خسرت قلب يا مستعجل!", "تاني بتقع في نفس الفخ؟ فاضلك قلب واحد بس يا ناصح، صحصح شوية!", "دوست ٤ لحد ما خلّصت القلوب؟ الفخ ده اتعمل مخصوص عشانك!"])
			)
			_add_choice_btn("٣", 108, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 32, func():
				on_trap_hit(["٢ + ٢ = ٣؟! إنت سقطت في الحضانة ولا إيه؟ طار منك قلب!", "كمان ٣؟ ده إنت حالتك صعبة أوي، فاضلك قلب واحد قبل الفضيحة!", "برافو، خسرت كل القلوب على ٢ + ٢ = ٣!"])
			)
			_hint_lbl.text = "الزرار الأخضر واثق في نفسه. غالبًا هو الصح... أو لأ."
			_skip_btn.pressed.connect(func(): on_bottom_roast(["فاكرها سايبة؟ مفيش تخطّي يا فالح، شغّل مخك شوية!", "برضه بتدوس هنا؟ طب خلّيك قاعد في المرحلة دي لبكرة!", "أيوة استمر في العند، الكراسة مش هتتحرك وإنت اللي شكلك وحش.", "خلاص صعبت عليا... بس برضه مفيش تخطّي!"]))

		2:
			_content_box.add_child(ThemeHelper.make_label("المرة دي مفيش خدعة في الكلام، دي مسألة حساب بجد للناس اللي بتفهم.\nاللي هيتلخبط فيها يروح ياخد درس خصوصي أحسن.", 15, ThemeHelper.INK_MUTED))
			_content_box.add_child(ThemeHelper.make_label("اختار الناتج الصح للمسألة دي:", 19, ThemeHelper.INK_MEDIUM))
			_content_box.add_child(ThemeHelper.make_label("٥ + ٥ × ٢ = ؟", 48, ThemeHelper.INK_DARK))

			_add_choice_btn("٢٥", 108, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 32, func():
				on_trap_hit(["٢٥ إزاي يعني؟ ده اختراع رياضي من كيسك؟ طار أول قلب!", "لسه بتفتي في الحساب؟ فاضلك قلب واحد، لمّ نفسك شوية!", "٢٥ وطيّرت آخر قلب؟ واضح إن جدول الضرب مضايقك أوي!"])
			)

			# Center slot with hidden 15 underneath draggable 20!
			var center_slot := Control.new()
			center_slot.custom_minimum_size = Vector2(172, 84)
			_btn_row.add_child(center_slot)

			var ans_15 := Button.new()
			ans_15.text = "١٥"
			ans_15.set_anchors_preset(Control.PRESET_FULL_RECT)
			ThemeHelper.style_chunky_button(ans_15, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 38)
			ans_15.pressed.connect(func(): on_pass())
			center_slot.add_child(ans_15)

			var drag_20 := StageBuildersAdvanced.DraggableCard.new()
			drag_20.set_anchors_preset(Control.PRESET_FULL_RECT)
			drag_20.custom_minimum_size = Vector2(172, 84)
			drag_20.add_theme_stylebox_override("panel", ThemeHelper.make_box(ThemeHelper.BTN_GREEN, 14, ThemeHelper.BTN_GREEN_BORDER, 0, 6, 16, 12))
			drag_20.add_child(ThemeHelper.make_label("٢٠", 38, Color.WHITE))
			drag_20.configure(Vector2(-240, -100), Vector2(240, 120), false, false)
			drag_20.dragged_released.connect(func(_c: StageBuildersAdvanced.DraggableCard, moved: bool):
				if not moved:
					on_trap_hit(["بجد دوست ٢٠؟! ده حساب ابتدائي يا فالح... طار أول قلب!", "برضه ٢٠؟! فاضلك قلب واحد بس يا عبقري، إنت لسه مصمّم تهبد؟", "٢٠ للمرة الأخيرة؟! مبروك، ضيّعت آخر قلب يا نجم الحساب!"])
			)
			center_slot.add_child(drag_20)

			_add_choice_btn("١٠", 108, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 32, func():
				on_trap_hit(["١٠ دي نص الإجابة يا ناصح، أكلت الـ ٥ التانية ولا إيه؟ طار قلب!", "تاني ١٠؟! فاضلك قلب واحد بس يا أستاذ، بطّل عشوائية!", "خسرت آخر قلب على ١٠؟! روح راجع الحساب وتعالى تاني!"])
			)
			_hint_lbl.text = "الإجابة الصح موجودة في الورقة قدامك... بس لو مش شايفها دي مشكلتك إنت."
			_skip_btn.pressed.connect(func(): on_bottom_roast(["جايب آلة حاسبة ومش عارف تحل ٥ + ٥ × ٢؟ عيب عليك!", "مفيش تخطّي هنا كمان، بطّل كسل وفكّر بعقلك.", "إنت لسه بتدوس على الكلام ده؟ والله صعبت عليا.", "إيدك وجعتك من كتر الدوس ولا لسه؟ مفيش حاجة هتتغير!"]))

		3:
			_content_box.add_child(ThemeHelper.make_label("واضح إنك عدّيت اللي فاتوا بالحظ بس. ورّينا هتعمل إيه هنا.\nاللي هيتلخبط في الألوان المرة دي ملوش قعاد معانا.", 15, ThemeHelper.INK_MUTED))
			_content_box.add_child(ThemeHelper.make_label("دوس على الكلام اللي مكتوب باللون الأخضر:", 19, ThemeHelper.INK_MEDIUM))
			_content_box.add_child(ThemeHelper.make_label("أخضر", 52, ThemeHelper.BTN_BLUE))

			_add_choice_btn("أخضر", 108, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 24, func():
				on_trap_hit(["ده زرار برتقالي يا فالح! فين اللون الأخضر في الموضوع؟ طار قلب!", "برضه بتدوس على البرتقالي؟! فاضلك قلب واحد، افتح عينك شوية!", "طارت كل قلوبك وإنت لسه مش مفرّق بين البرتقالي والأخضر!"])
			)
			_add_choice_btn("أحمر", 172, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 26, func():
				on_trap_hit(["الزرار نفسه أخضر بس الكلام مكتوب بالأبيض يا ناصح! طار قلب!", "إنت عنيد أوي على فكرة! فاضلك قلب واحد بس وهترجع من الأول!", "وقعت للمرة التالتة في نفس الكمين؟! اتفضل ابدأ الامتحان من الأول!"])
			)
			_add_choice_btn("أزرق", 108, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 24, func():
				on_trap_hit(["أزرق في أزرق؟ واضح إن تركيزك في الضياع خالص! طار قلب!", "مفيش فايدة فيك، فاضلك قلب واحد لو دوست أي هبد تاني هتطير!", "خلصت قلوبك على الزرار الأزرق؟ والله ما ركّزت في السؤال!"])
			)

			# Replace green hint label with clickable green text!
			_hint_lbl.visible = false
			var green_hint_btn := Button.new()
			green_hint_btn.text = "الزرار الأخضر واثق في نفسه. غالبًا هو الصح... أو لأ."
			ThemeHelper.style_flat_text_button(green_hint_btn, ThemeHelper.INK_HINT_GREEN, 15, false)
			green_hint_btn.pressed.connect(func(): on_pass())
			var idx := _hint_lbl.get_index()
			_shell.body_vbox.add_child(green_hint_btn)
			_shell.body_vbox.move_child(green_hint_btn, idx)

			_skip_btn.pressed.connect(func(): on_bottom_roast(["الكلام ده مكتوب بالأحمر يا فالح، مش بالأخضر!", "كل ما تدوس هنا بتأكدلي إنك ما بتقرأش أصلاً.", "خلاص راحت عليك، شكلك مش ناوي تعدّي النهاردة!", "حاول تبص في الورقة كلها بعينك قبل ما تهبد هنا تاني!"]))

		4:
			_content_box.add_child(ThemeHelper.make_label("الناس اللي بتبص على الألوان والأزرار بس عمرها ما بتعدّي السؤال ده.\nشغّل مخك المرة دي بدل ما تضيّع قلوبك على الفاضي.", 15, ThemeHelper.INK_MUTED))
			_content_box.add_child(ThemeHelper.make_label("اختار الكلمة الغريبة اللي ما تنفعش مع الباقي:", 19, ThemeHelper.INK_MEDIUM))
			var words_row := HBoxContainer.new()
			words_row.layout_direction = Control.LAYOUT_DIRECTION_RTL
			words_row.alignment = BoxContainer.ALIGNMENT_CENTER
			words_row.add_theme_constant_override("separation", 22)
			words_row.add_child(ThemeHelper.make_label("موز", 38, ThemeHelper.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false))
			words_row.add_child(ThemeHelper.make_label("تفاح", 38, ThemeHelper.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false))
			words_row.add_child(ThemeHelper.make_label("بطيخ", 38, ThemeHelper.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false))
			var chair_btn := Button.new()
			chair_btn.text = "كرسي"
			ThemeHelper.style_flat_text_button(chair_btn, ThemeHelper.INK_DARK, 38, false)
			chair_btn.pressed.connect(func(): on_pass())
			words_row.add_child(chair_btn)
			_content_box.add_child(words_row)

			_add_choice_btn("موز", 108, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 24, func():
				on_trap_hit(["الموز فاكهة يا عبقري، هي دي اللي غريبة عندك؟ طار أول قلب!", "لسه بتختار في الفواكه؟ فاضلك قلب واحد بس يا نجم، ركّز في السؤال!", "موز إيه اللي غريب يا ابني؟ ضيّعت آخر قلب على سلطة فواكه!"])
			)
			_add_choice_btn("تفاح", 172, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 26, func():
				on_trap_hit(["تفاح؟! إنت بتختار أي حاجة لونها أخضر وخلاص؟ خسرت قلب!", "تاني بتدوس تفاح؟! فاضلك قلب واحد قبل ما الكراسة تطردك بره!", "وقعت في فخ الزرار الأخضر تاني بعد كل المراحل دي؟ حرام عليك!"])
			)
			_add_choice_btn("بطيخ", 108, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 24, func():
				on_trap_hit(["البطيخ بقى كلمة غريبة؟ شكل دماغك هي اللي بطيخة! طار قلب!", "مش ممكن! فاضلك قلب واحد وإنت لسه مش شايف الغريبة في السطر!", "طارت قلوبك التلاتة... واضح إن البطيخة طلعت أذكى منك!"])
			)
			_hint_lbl.text = "التفاح شكله طازة، أكيد هو اللي هيعدّيك... أو لأ."
			_skip_btn.pressed.connect(func(): on_bottom_roast(["مفيش تخطّي يا حبيبي، اقرأ الكلمات الأربعة تاني!", "هو إنت جاي تدوس على السطر ده في كل مرحلة ولا إيه؟", "كل ما تدوس هنا الأستاذ بيتنرفز أكتر، ركّز فوق شوية!", "أيوة كمّل دوس هنا لحد بكرة... الحل مش تحت!"]))

		5:
			_content_box.add_child(ThemeHelper.make_label("ده سؤال عربي بتاع أولى ابتدائي. اللي هيسقط فيه ملوش قعاد في الفصل بعد كده.\nاقرأ الجملة كلمة كلمة بدل ما الأستاذ يطلّعك بره اللجنة.", 15, ThemeHelper.INK_MUTED))
			_content_box.add_child(ThemeHelper.make_label("اختار الكلمة اللي مكتوبة غلط في الجملة دي:", 19, ThemeHelper.INK_MEDIUM))
			var sent_row := HBoxContainer.new()
			sent_row.layout_direction = Control.LAYOUT_DIRECTION_RTL
			sent_row.alignment = BoxContainer.ALIGNMENT_CENTER
			sent_row.add_theme_constant_override("separation", 18)
			var baba_btn := Button.new()
			baba_btn.text = "البااب"
			ThemeHelper.style_flat_text_button(baba_btn, ThemeHelper.INK_DARK, 38, false)
			baba_btn.pressed.connect(func(): on_pass())
			sent_row.add_child(baba_btn)
			sent_row.add_child(ThemeHelper.make_label("مقفول", 38, ThemeHelper.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false))
			sent_row.add_child(ThemeHelper.make_label("النهاردة", 38, ThemeHelper.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false))
			sent_row.add_child(ThemeHelper.make_label("الصبح", 38, ThemeHelper.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false))
			_content_box.add_child(sent_row)

			_add_choice_btn("مقفول", 108, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 22, func():
				on_trap_hit(["مقفول مكتوبة صح يا أستاذ عربي! هي دي اللي غلط عندك؟ طار أول قلب!", "تاني بتهبد في مقفول؟! فاضلك قلب واحد، افتح عينك ع السطر فوق!", "خسرت آخر قلب على كلمة مكتوبة صح؟ روح اتعلّم القراية من الأول!"])
			)
			_add_choice_btn("النهاردة", 172, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 24, func():
				on_trap_hit(["النهاردة مكتوبة زي الفل يا فالح! وقعت في فخ الزرار الأخضر تاني!", "برضه الزرار الأخضر بيضحك عليك؟ فاضلك قلب واحد قبل ما تسقط!", "أهو الأخضر طيّرك بره اللجنة خالص! مبروك عليك الصفر الكبير!"])
			)
			_add_choice_btn("الصبح", 108, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 22, func():
				on_trap_hit(["الصبح غلط إزاي يعني؟! إنت بتألّف إملاء جديدة؟ طار منك قلب!", "لسه بتضيع قلوبك على الصبح؟ فاضلك قلب واحد والأستاذ عينه عليك!", "طارت قلوبك كلها عشان مش عارف تطلع غلطة إملائية واضحة زي الشمس!"])
			)
			_hint_lbl.text = "الزرار الأخضر شكله مريب حبتين... ولا إيه رأيك؟"
			_skip_btn.pressed.connect(func(): on_bottom_roast(["مفيش لجان رأفة هنا! اقرأ الجملة تاني وشوف الغلطة فين!", "هو إنت حافظ الجملة دي وبتدوس عليها في كل مرحلة؟", "الأستاذ بيبصلك بقرف دلوقتي... ركّز في السؤال يا ابني!", "أيوة خلّيك تدوس هنا لحد ما الجرس يضرب والورقة تتسحب منك!"]))

		6:
			_content_box.add_child(ThemeHelper.make_label("الأستاذ بيسألك سؤال مباشر جدًا عن حاجة قدام عينيك في الورقة دلوقتي.\nاللي مش بيعرف يعدّ على صوابعه هيضيع في السؤال ده.", 15, ThemeHelper.INK_MUTED))
			_content_box.add_child(ThemeHelper.make_label("فاضل معاك كام قلب لحد دلوقتي؟", 19, ThemeHelper.INK_MEDIUM))
			_content_box.add_child(ThemeHelper.make_label("عدّهم كويس قبل ما تهبد!", 38, ThemeHelper.INK_DARK))

			_add_choice_btn("٦", 108, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 32, func():
				on_trap_hit(["٦ قلوب إيه يا مفجوع؟! إنت داخل الامتحان بـ ٣ قلوب أصلاً! طار قلب!", "لسه بتفتي في الأرقام؟ فاضلك قلب واحد بس يا بطل!", "٦ قلوب؟! روح اتعلّم العدّ من أول وجديد، سقطت خلاص!"])
			)
			_add_choice_btn("٥", 172, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 38, func():
				on_trap_hit(["٥ إزاي يعني؟! إنت شايف الدنيا مزغللة ولا إيه؟ خسرت قلب!", "تاني بتدوس ٥؟ فاضلك قلب واحد والأستاذ بيتفرج عليك!", "وقعت في فخ الزرار الأخضر تاني على سؤال تافه زي ده؟!"])
			)
			_add_choice_btn("٤", 108, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 32, func():
				on_trap_hit(["٤؟! هم زادوا من إمتى يا ناصح؟ طار منك قلب!", "برضه ٤؟ فاضلك قلب واحد لو غلطت تاني هترجع من الأول!", "أهو طار آخر قلب عشان مش عارف تعدّ لحد ٣!"])
			)
			_hint_lbl.text = "أكيد رقم من التلاتة دول قريب من العدد الصح... ولا لأ؟"
			_skip_btn.pressed.connect(func(): on_bottom_roast(["مفيش مساعدة يا ناصح، بص حواليك في الورقة وعدّ بنفسك!", "هو إنت حافظ الجملة دي وبتدوس عليها كل شوية؟", "القلوب قدامك في الورقة يا ابني، بس إنت مش شايف!", "أيوة كمّل دوس هنا لحد ما الأستاذ يسحب الورقة منك!"]))

		7:
			_content_box.add_child(ThemeHelper.make_label("السؤال ده عايز واحد صاحي وعينه في راسه مش بيدوس أوتوماتيك.\nاللي إيده هتخونه المرة دي هيرجع يعيد الامتحان من البداية.", 15, ThemeHelper.INK_MUTED))
			_content_box.add_child(ThemeHelper.make_label("دوس على الأرقام من الصغير للكبير... بس إياك تلمس الزرار الأخضر!", 19, ThemeHelper.INK_MEDIUM))
			_content_box.add_child(ThemeHelper.make_label("١  ←  ٢  ←  ٣", 42, ThemeHelper.INK_DARK))

			var b1_ref: Array = [null]
			var b1 := _add_choice_btn("١", 108, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 32, func():
				if _game_state != "PLAYING":
					return
				SoundFX.play_click()
				if not _stage7_step1_done:
					_stage7_step1_done = true
					(b1_ref[0] as Button).text = "١ ✓"
					(b1_ref[0] as Button).modulate = Color(1, 1, 1, 0.72)
				else:
					show_roast("إنت دوست ١ خلاص يا بطل، كمّل بقى من غير ما تتلخبط!")
			)
			b1_ref[0] = b1
			_add_choice_btn("٢", 172, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 38, func():
				on_trap_hit(["ما قولتلك إياك تلمس الزرار الأخضر يا مستعجل! طار أول قلب!", "تاني بتدوس على الأخضر؟! إنت بتقرا بالعكس يا ابني؟ فاضلك قلب واحد!", "أهو الأخضر جاب أجلك! مبروك عليك السقوط في آخر لحظة!"])
			)
			_add_choice_btn("٣", 108, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 32, func():
				if _stage7_step1_done:
					on_pass()
				else:
					on_trap_hit(["هو ٣ أصغر من ١ عندك؟! ابدأ من الصغير يا فالح! طار قلب!", "لسه بتبدأ بالكبير؟ فاضلك قلب واحد بس وهتتشمع الورقة!", "خسرت آخر قلب عشان مش عارف تعدّ من ١ لـ ٣!"])
			)
			_hint_lbl.text = "مستحيل تعدّي من غير ما تدوس ٢... ولا إيه؟"
			_skip_btn.pressed.connect(func(): on_bottom_roast(["مفيش تخطّي هنا! اقرأ الشرط اللي فوق كويس ونفّذه!", "إنت لسه فاكر إن الزرار ده بيعمل حاجة؟", "بطّل هبد وركز في الأرقام التلاتة!", "الأستاذ بيضحك عليك دلوقتي، شغّل مخك حبتين!"]))

		8:
			_content_box.add_child(ThemeHelper.make_label("وصلت للمرحلة ٨؟ مش مصدق بصراحة... بس لسه المشوار طويل،\nوالأستاذ حالف يوقّعك في السؤال ده، اختار مصيرك بنفسك:", 15, ThemeHelper.INK_MUTED))
			_content_box.add_child(ThemeHelper.make_label("دوس على الاختيار اللي يعبّر عنك دلوقتي:", 19, ThemeHelper.INK_MEDIUM))
			_content_box.add_child(ThemeHelper.make_label("مفيش مفر المرة دي!", 38, ThemeHelper.INK_DARK))

			_add_choice_btn("استسلمت", 112, ThemeHelper.BTN_ORANGE, ThemeHelper.BTN_ORANGE_HOVER, ThemeHelper.BTN_ORANGE_BORDER, 18, func():
				on_trap_hit(["اعترفت إنك استسلمت بسهولة كده؟ طب خدلك أول خصم قلب!", "بتستسلم تاني؟ فاضلك قلب واحد بس يا بطل الورق!", "مبروك! استسلمت رسمي وضاع آخر قلب في السؤال ده!"])
			)
			_add_choice_btn("سقطت خلاص", 172, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 20, func():
				on_trap_hit(["سقطت خلاص؟ ده إنت صدّقت الزرار الأخضر بجد! طار قلب!", "كمان مرة بتقول على نفسك ساقط؟ فاضلك قلب واحد وتخرج بره اللجنة!", "طلبت السقوط بنفسك والأستاذ لبّالك طلبك فورًا!"])
			)
			_add_choice_btn("هات الصفر", 112, ThemeHelper.BTN_BLUE, ThemeHelper.BTN_BLUE_HOVER, ThemeHelper.BTN_BLUE_BORDER, 18, func():
				on_trap_hit(["جاي تطلب الصفر برجليك؟ حاضر، طار منك قلب كعربون!", "مصمّم على الصفر؟ فاضلك قلب واحد وتاخده مدوّر بالبرجل!", "اتفضل الصفر اللي بتتمناه من أول الامتحان!"])
			)
			_hint_lbl.text = "الأستاذ مبسوط أوي وإنت محشور في السؤال ده ومفيش ولا زرار شغال!"
			_skip_btn.pressed.connect(func(): on_pass())

func _show_clear_overlay() -> void:
	if _overlay != null and is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = ColorRect.new()
	_overlay.color = Color("#2b2119", 0.68)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.z_index = 40
	_shell.paper_area.add_child(_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)

	var modal := PanelContainer.new()
	modal.custom_minimum_size = Vector2(440, 220)
	modal.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#f7ebd2"), 14, ThemeHelper.HEADER_RED, 2, 2, 26, 24))
	center.add_child(modal)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	modal.add_child(vb)

	if _game_state == "STAGE_CLEAR":
		vb.add_child(ThemeHelper.make_label("يا سلام، عدّيت بالعافية!", 24, ThemeHelper.INK_DARK))
		var msg := "بس القلوب اللي طارت مش هترجعلك! كمّل باللي فاضلك." if _lives < _max_lives else "ما تفرحش أوي، اللي جاي أصعب ومش هتعدّيه بالحظ."
		vb.add_child(ThemeHelper.make_label(msg, 15, Color("#665542")))
		vb.add_child(ThemeHelper.make_label("القلوب الباقية: " + ThemeHelper.arabic_num(_lives) + " / " + ThemeHelper.arabic_num(_max_lives) + "  ·  الغلطات: " + ThemeHelper.arabic_num(_mistakes), 14, Color("#5c4c3b")))

		var next_btn := Button.new()
		next_btn.text = "المرحلة اللي بعدها"
		next_btn.custom_minimum_size = Vector2(220, 48)
		ThemeHelper.style_chunky_button(next_btn, ThemeHelper.BTN_GREEN, ThemeHelper.BTN_GREEN_HOVER, ThemeHelper.BTN_GREEN_BORDER, 17)
		next_btn.pressed.connect(func(): next_stage_requested.emit())
		vb.add_child(next_btn)
	else:
		vb.add_child(ThemeHelper.make_label("🏆  إيه ده، إنت بجد خلّصت الـ ١٦ مرحلة يا " + _player_name + "؟!", 22, ThemeHelper.INK_DARK))
		vb.add_child(ThemeHelper.make_label("مش مصدق نفسي، بس شكل مخك طلع شغال بجد المرة دي!", 15, Color("#665542")))
		vb.add_child(ThemeHelper.make_label("القلوب الباقية: " + ThemeHelper.arabic_num(_lives) + " / " + ThemeHelper.arabic_num(_max_lives) + "  ·  إجمالي الغلطات: " + ThemeHelper.arabic_num(_mistakes), 14, Color("#5c4c3b")))

		var again_btn := Button.new()
		again_btn.text = "العب من الأول"
		again_btn.custom_minimum_size = Vector2(200, 48)
		ThemeHelper.style_chunky_button(again_btn, ThemeHelper.HEADER_RED, Color("#c93d30"), Color("#842117"), 17)
		again_btn.pressed.connect(func(): restart_game_requested.emit())
		vb.add_child(again_btn)
