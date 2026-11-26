extends Control

const MAX_LIVES := 3
const TOTAL_STAGES := 16

var _registered: bool = false
var _player_name: String = ""
var _stage: int = 1
var _lives: int = MAX_LIVES
var _mistakes: int = 0
var _game_over_count: int = 0
var _game_state: String = "PLAYING"

var _top_bar: HBoxContainer
var _stage_buttons_box: HBoxContainer
var _registry_label: Label
var _change_student_btn: Button
var _restart_btn: Button
var _mute_btn: Button
var _content_holder: Control
var _current_view: Control = null

func _ready() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL
	var bg := ColorRect.new()
	bg.color = ThemeHelper.BG_DESK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var outer_center := CenterContainer.new()
	outer_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(outer_center)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 24)
	outer_center.add_child(margin)

	var main_vb := VBoxContainer.new()
	main_vb.custom_minimum_size = Vector2(900, 0)
	main_vb.add_theme_constant_override("separation", 14)
	margin.add_child(main_vb)

	# Top Control Strip
	_top_bar = HBoxContainer.new()
	_top_bar.layout_direction = Control.LAYOUT_DIRECTION_RTL
	_top_bar.add_theme_constant_override("separation", 10)
	main_vb.add_child(_top_bar)

	_stage_buttons_box = HBoxContainer.new()
	_stage_buttons_box.layout_direction = Control.LAYOUT_DIRECTION_RTL
	_stage_buttons_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage_buttons_box.add_theme_constant_override("separation", 3)
	_top_bar.add_child(_stage_buttons_box)

	for num in range(1, TOTAL_STAGES + 1):
		var sb := Button.new()
		sb.text = ThemeHelper.arabic_num(num)
		var st_num: int = num
		sb.pressed.connect(func(): _on_select_stage(st_num))
		_stage_buttons_box.add_child(sb)

	_registry_label = ThemeHelper.make_label("كشف دخول لجنة الامتحان", 14, Color("#d8c7af"), HORIZONTAL_ALIGNMENT_RIGHT, false)
	_registry_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_top_bar.add_child(_registry_label)

	var actions_box := HBoxContainer.new()
	actions_box.layout_direction = Control.LAYOUT_DIRECTION_RTL
	actions_box.add_theme_constant_override("separation", 8)
	_top_bar.add_child(actions_box)

	_change_student_btn = Button.new()
	_change_student_btn.text = "تغيير الطالب"
	ThemeHelper.style_top_button(_change_student_btn, false)
	_change_student_btn.pressed.connect(_on_back_to_registry)
	actions_box.add_child(_change_student_btn)

	_restart_btn = Button.new()
	_restart_btn.text = "من الأول"
	ThemeHelper.style_top_button(_restart_btn, false)
	_restart_btn.pressed.connect(_on_restart_from_beginning)
	actions_box.add_child(_restart_btn)

	_mute_btn = Button.new()
	_mute_btn.text = "الصوت شغال"
	ThemeHelper.style_top_button(_mute_btn, false)
	_mute_btn.pressed.connect(_on_toggle_mute)
	actions_box.add_child(_mute_btn)

	_content_holder = VBoxContainer.new()
	_content_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_vb.add_child(_content_holder)

	_render_screen()

func _refresh_top_bar() -> void:
	_stage_buttons_box.visible = _registered
	_registry_label.visible = not _registered
	_change_student_btn.visible = _registered
	_restart_btn.visible = _registered
	_mute_btn.text = "الصوت مكتوم" if SoundFX.muted else "الصوت شغال"

	var children := _stage_buttons_box.get_children()
	for i in range(children.size()):
		var btn := children[i] as Button
		var active := (i + 1) == _stage and _game_state != "GAME_OVER"
		ThemeHelper.style_top_button(btn, active)

func _render_screen() -> void:
	_refresh_top_bar()
	if _current_view != null and is_instance_valid(_current_view):
		_current_view.queue_free()
		_current_view = null

	if not _registered:
		var reg := RegistrationView.new(_player_name)
		reg.exam_started.connect(_on_exam_started)
		_current_view = reg
		_content_holder.add_child(reg)
	elif _game_state == "GAME_OVER":
		var go := GameOverView.new(_player_name, _stage, _mistakes, _game_over_count)
		go.restart_requested.connect(_on_restart_from_beginning)
		_current_view = go
		_content_holder.add_child(go)
	else:
		var st_view := NotebookStageView.new(_player_name, _stage, _lives, MAX_LIVES, _mistakes, _game_state)
		st_view.lose_life_requested.connect(_on_lose_life)
		st_view.pass_stage_requested.connect(_on_pass_stage)
		st_view.restart_game_requested.connect(_on_restart_from_beginning)
		st_view.next_stage_requested.connect(_on_next_stage)
		_current_view = st_view
		_content_holder.add_child(st_view)

func _on_exam_started(p_name: String, _confidence: String) -> void:
	_player_name = p_name
	_registered = true
	_stage = 1
	_lives = MAX_LIVES
	_mistakes = 0
	_game_state = "PLAYING"
	_render_screen()

func _on_back_to_registry() -> void:
	SoundFX.stop_laugh()
	SoundFX.stop_jumpscare()
	SoundFX.play_click()
	_registered = false
	_game_state = "PLAYING"
	_render_screen()

func _on_lose_life() -> void:
	_mistakes += 1
	_lives = maxi(0, _lives - 1)
	if _lives == 0:
		SoundFX.stop_jumpscare()
		SoundFX.play_laugh(_stage >= 9)
		_game_over_count += 1
		_game_state = "GAME_OVER"
		_render_screen()
	elif _current_view is NotebookStageView:
		(_current_view as NotebookStageView).update_lives(_lives, _mistakes)

func _on_pass_stage() -> void:
	_game_state = "STAGE_CLEAR" if _stage < TOTAL_STAGES else "ALL_CLEAR"
	if _current_view is NotebookStageView:
		(_current_view as NotebookStageView).show_clear_state(_game_state, _lives, _mistakes)

func _on_select_stage(target_stage: int) -> void:
	SoundFX.stop_laugh()
	SoundFX.stop_jumpscare()
	SoundFX.play_click()
	_stage = target_stage
	if _game_state == "GAME_OVER":
		_lives = MAX_LIVES
		_mistakes = 0
	_game_state = "PLAYING"
	_render_screen()

func _on_restart_from_beginning() -> void:
	SoundFX.stop_laugh()
	SoundFX.stop_jumpscare()
	SoundFX.play_click()
	_stage = 1
	_lives = MAX_LIVES
	_mistakes = 0
	_game_state = "PLAYING"
	_render_screen()

func _on_next_stage() -> void:
	SoundFX.play_click()
	if _stage < TOTAL_STAGES:
		_stage += 1
	_game_state = "PLAYING"
	_render_screen()

func _on_toggle_mute() -> void:
	SoundFX.set_muted(not SoundFX.muted)
	if not SoundFX.muted:
		SoundFX.play_click()
	_refresh_top_bar()
