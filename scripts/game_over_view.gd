class_name GameOverView
extends Control

signal restart_requested

const STAGE_TEACHER_SCOLDS := {
	1: "سقطت في ٢ + ٢ يا ابني؟! ده أنا هبعت جواب لولي أمرك ييجي يستلمك من باب المدرسة حالاً!",
	2: "جايلي لجنتي ومش عارف تحسب ٥ + ٥ × ٢؟! ده لو عدت السنة مرتين في الفصل مش هتفلح!",
	3: "مش عارف تفرّق بين لون الكلام ولون الزرار؟ إنت محتاج كشف نظر قبل ما تدخل الامتحان تاني!",
	4: "البطيخة والكرسي غلبوك يا فالح؟! قوم اقف وشك للحيطة وارفع إيديك الاتنين!",
	5: "سقطت في الإملاء بتاع أولى ابتدائي يا نجم؟! روح اتعلّم القراية والكتابة قبل ما تمسك قلم!",
	6: "مش عارف تعدّ القلوب اللي قدام عينيك في الورقة؟! ده إنت ناسي تعدّ على صوابعك!",
	7: "قولتلك إياك تلمس الأخضر يا مستعجل! إنت بتسمع من ودن وتطلّع من التانية؟!",
	8: "وقعت في امتحان الأعصاب يا عبقري؟! لسه بدري على النهاية وإنت إيدك سابقة مخك كالعادة!",
	9: "إيه يا ابني، مش عارف تأكّل قطة جعانة؟! دي حتى القطة زعلت منك ومشيت!",
	10: "مش لاقي المفتاح ومعطل اللجنة كلها على الصندوق؟! ده إنت لو فتحت شقة هتضيع!",
	11: "سقطت في عدّ المربعات يا أستاذ هندسة؟! روح احسب المربعات اللي في سيراميك أوضتك الأول!",
	12: "بتهبد أرقام والورقة عليها حبر ومش شايف حاجة؟! ده إنت قلبك ميت بجد!",
	13: "معرفتش توصل فيشة في بريزة يا هندسة؟! ورايح تحط شوكة في الكهربا كمان؟!",
	14: "الميزان غلبك يا ناصح؟! ده تفاحة وبطيخة خلّوك مش عارف تفكّر!",
	15: "تفتش الشنط بالبركة وتظلم الناس من غير دليل؟! ده إنت لو ظابط هتحبس اللجنة كلها!",
	16: "اتخضّيت ولا اتسرّعت قبل ما تشوف اللي جايلك؟! هاتولي كوباية مية للطالب ده!"
}

const TEACHER_HEADLINES := [
	"صفر كبير بالبرجل! اتمسح بيك اللجنة!",
	"ساقط للمرة التانية؟! ده إنت جاي ترفع ضغط الأستاذ!",
	"كحكة حمرا للمرة التالتة! ولي أمرك مطلوب حالاً!",
	"مبروك! حجزت مكانك في الملحق مدى الحياة!"
]

const TEACHER_VERDICTS := [
	"الورقة دي مكانها مش عندي... خدها وروح ذاكر من أول الحضانة!",
	"أنا لو من أهلك أبيعك روبابيكيا وأجيب بدالك آلة حاسبة مستعملة!",
	"حتى الدكة اللي إنت قاعد عليها بتبصلك بقرف من كتر الهبد!",
	"خلاص أنا هسيب التدريس وأفتح كشك... إنت حالة مفيش منها أمل رسمي!"
]

const TEACHER_EXTRA_ROASTS := [
	"هاتلي ولي أمرك بكرة الصبح من غير نقاش، مفيش دخول من البوابة غير بيه!",
	"الدرجة دي مدوّرة أوي، تستاهل تتعلّق على باب الفصل عبرة لباقي الطلبة!",
	"لو الكراسة دي كانت بتنطق كانت رفعت عليك قضية شطب وإزعاج!",
	"الطلبة اللي زيك هما السبب إني بقيت أشرب قهوة سادة من الصبح!",
	"بصراحة الورقة دي تستحق تتبروز... كأفشل ورقة امتحان اتصححت في تاريخ المدرسة!",
	"إنت كنت بتحل الامتحان وإنت مغمّض ولا صباعك اللي بيختار لوحده؟!"
]

const TEACHER_GRADES := [
	"ضعيف جدًا جدًا",
	"مطرود من اللجنة",
	"راسب مع مرتبة الشرف",
	"حالة مستعصية"
]

var _roast_index: int = 0
var _extra_roast_lbl: Label
var _laugh_only: bool = false

func _init(player_name: String, failed_stage: int, mistakes: int, game_over_count: int) -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_laugh_only = failed_stage >= 9

	var shell := NotebookShell.new(true)
	shell.set_header("اختبار هبل مصري — تصحيح الأستاذ", "ورقة النتيجة: راسب بالقلم الأحمر!")
	shell.set_hearts(0)
	add_child(shell)

	var body := shell.body_vbox
	body.alignment = BoxContainer.ALIGNMENT_CENTER

	var idx: int = clampi(game_over_count - 1, 0, TEACHER_HEADLINES.size() - 1)
	var headline: String = TEACHER_HEADLINES[idx]
	var verdict: String = TEACHER_VERDICTS[idx]
	var grade_label: String = TEACHER_GRADES[idx]

	# Stamp + headline row
	var top_hbox := HBoxContainer.new()
	top_hbox.layout_direction = Control.LAYOUT_DIRECTION_RTL
	top_hbox.add_theme_constant_override("separation", 20)
	top_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_child(top_hbox)

	var stamp := PanelContainer.new()
	stamp.custom_minimum_size = Vector2(124, 124)
	stamp.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fae1df", 0.8), 62, Color("#b8251a"), 4, 4, 10, 10))
	top_hbox.add_child(stamp)

	var stamp_vb := VBoxContainer.new()
	stamp_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	stamp.add_child(stamp_vb)
	stamp_vb.add_child(ThemeHelper.make_label("٠ / ١٠٠", 26, Color("#b8251a")))
	stamp_vb.add_child(ThemeHelper.make_label("ساقط رسمي", 13, Color("#8e1c14")))

	var text_vb := VBoxContainer.new()
	text_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_vb.add_theme_constant_override("separation", 6)
	top_hbox.add_child(text_vb)

	text_vb.add_child(ThemeHelper.make_label("يا " + player_name + ".. " + headline, 24, Color("#8e1c14"), HORIZONTAL_ALIGNMENT_RIGHT))
	text_vb.add_child(ThemeHelper.make_label(STAGE_TEACHER_SCOLDS.get(failed_stage, ""), 15, ThemeHelper.INK_MEDIUM, HORIZONTAL_ALIGNMENT_RIGHT))
	text_vb.add_child(ThemeHelper.make_label("ملاحظة الأستاذ: «" + verdict + "»", 14, ThemeHelper.INK_ROAST, HORIZONTAL_ALIGNMENT_RIGHT))

	# Report card
	var report := PanelContainer.new()
	report.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#ead7b4", 0.88), 12, Color("#b79b6c"), 2, 2, 18, 12))
	body.add_child(report)

	var rep_vb := VBoxContainer.new()
	rep_vb.add_theme_constant_override("separation", 10)
	report.add_child(rep_vb)

	var rep_head := HBoxContainer.new()
	rep_head.layout_direction = Control.LAYOUT_DIRECTION_RTL
	rep_vb.add_child(rep_head)
	var stu_lbl := ThemeHelper.make_label("شهادة درجات الطالب: " + player_name, 16, ThemeHelper.INK_MEDIUM, HORIZONTAL_ALIGNMENT_RIGHT)
	stu_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rep_head.add_child(stu_lbl)
	rep_head.add_child(ThemeHelper.make_label(grade_label, 14, Color("#b8251a"), HORIZONTAL_ALIGNMENT_LEFT, false))

	var stats_hbox := HBoxContainer.new()
	stats_hbox.layout_direction = Control.LAYOUT_DIRECTION_RTL
	stats_hbox.add_theme_constant_override("separation", 12)
	rep_vb.add_child(stats_hbox)

	for item in [
		["سقطت في سؤال", "مرحلة " + ThemeHelper.arabic_num(failed_stage), ThemeHelper.INK_DARK],
		["عدد الغلطات", ThemeHelper.arabic_num(mistakes), Color("#b8251a")],
		["مرات السقوط", ThemeHelper.arabic_num(game_over_count), ThemeHelper.INK_DARK]
	]:
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_child(ThemeHelper.make_label(item[0], 13, Color("#6d5b45")))
		col.add_child(ThemeHelper.make_label(item[1], 20, item[2]))
		stats_hbox.add_child(col)

	# Extra roast box
	var roast_box := PanelContainer.new()
	roast_box.add_theme_stylebox_override("panel", ThemeHelper.make_box(Color("#fae1df", 0.88), 12, ThemeHelper.ROAST_BORDER, 1, 1, 16, 12))
	body.add_child(roast_box)

	var roast_vb := VBoxContainer.new()
	roast_vb.add_theme_constant_override("separation", 8)
	roast_box.add_child(roast_vb)

	roast_vb.add_child(ThemeHelper.make_label("كلام الأستاذ وهو بيصحّح ورقتك:", 13, Color("#8e241b")))
	_extra_roast_lbl = ThemeHelper.make_label("«" + TEACHER_EXTRA_ROASTS[_roast_index] + "»", 16, Color("#5e1711"))
	roast_vb.add_child(_extra_roast_lbl)

	var roast_btns := HBoxContainer.new()
	roast_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	roast_btns.add_theme_constant_override("separation", 12)
	roast_vb.add_child(roast_btns)

	var more_btn := Button.new()
	more_btn.text = "اسمع تهزيء تاني"
	more_btn.add_theme_stylebox_override("normal", ThemeHelper.make_box(Color("#e8c6c2"), 8, Color.TRANSPARENT, 0, 0, 14, 8))
	more_btn.add_theme_stylebox_override("hover", ThemeHelper.make_box(Color("#dfb5b0"), 8, Color.TRANSPARENT, 0, 0, 14, 8))
	more_btn.add_theme_color_override("font_color", Color("#6d1912"))
	more_btn.add_theme_font_override("font", ThemeHelper.get_font())
	more_btn.add_theme_font_size_override("font_size", 14)
	more_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	more_btn.pressed.connect(_on_more_roasts)
	roast_btns.add_child(more_btn)

	var laugh_btn := Button.new()
	laugh_btn.text = "اسمع ضحكة الأستاذ"
	laugh_btn.add_theme_stylebox_override("normal", ThemeHelper.make_box(Color("#e8c6c2"), 8, Color.TRANSPARENT, 0, 0, 14, 8))
	laugh_btn.add_theme_stylebox_override("hover", ThemeHelper.make_box(Color("#dfb5b0"), 8, Color.TRANSPARENT, 0, 0, 14, 8))
	laugh_btn.add_theme_color_override("font_color", Color("#6d1912"))
	laugh_btn.add_theme_font_override("font", ThemeHelper.get_font())
	laugh_btn.add_theme_font_size_override("font_size", 14)
	laugh_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	laugh_btn.pressed.connect(func(): SoundFX.play_laugh(_laugh_only))
	roast_btns.add_child(laugh_btn)

	# Restart CTA
	var restart_center := CenterContainer.new()
	body.add_child(restart_center)

	var restart_btn := Button.new()
	restart_btn.text = "هات ورقة امتحان جديدة (من الأول)"
	restart_btn.custom_minimum_size = Vector2(310, 52)
	ThemeHelper.style_chunky_button(restart_btn, ThemeHelper.HEADER_RED, Color("#c93d30"), Color("#842117"), 18)
	restart_btn.pressed.connect(func(): restart_requested.emit())
	restart_center.add_child(restart_btn)

	body.add_child(ThemeHelper.make_label("الساقط بيعيد الامتحان من السؤال الأول... ومفيش تظلّم هنا!", 12, ThemeHelper.INK_MUTED))

func _on_more_roasts() -> void:
	SoundFX.play_laugh(_laugh_only)
	_roast_index = (_roast_index + 1) % TEACHER_EXTRA_ROASTS.size()
	_extra_roast_lbl.text = "«" + TEACHER_EXTRA_ROASTS[_roast_index] + "»"
