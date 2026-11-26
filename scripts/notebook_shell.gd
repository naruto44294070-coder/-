class_name NotebookShell
extends PanelContainer

class HeartControl extends Button:
	var active: bool = true
	var clickable: bool = false

	func _init(p_active: bool = true) -> void:
		active = p_active
		custom_minimum_size = Vector2(34, 32)
		flat = true
		var empty := StyleBoxEmpty.new()
		add_theme_stylebox_override("normal", empty)
		add_theme_stylebox_override("hover", empty)
		add_theme_stylebox_override("pressed", empty)
		add_theme_stylebox_override("focus", empty)
		mouse_default_cursor_shape = Control.CURSOR_ARROW

	func set_heart_state(p_active: bool, p_clickable: bool = false) -> void:
		active = p_active
		clickable = p_clickable
		mouse_filter = Control.MOUSE_FILTER_STOP if clickable else Control.MOUSE_FILTER_IGNORE
		queue_redraw()

	func _draw() -> void:
		var s := size
		var cx := s.x * 0.5
		var cy := s.y * 0.5
		var scale_f := 1.0 if active else 0.78
		var pts := PackedVector2Array()
		var steps := 28
		for i in range(steps):
			var t := float(i) / float(steps) * TAU
			var hx := 16.0 * pow(sin(t), 3)
			var hy := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
			pts.append(Vector2(cx + hx * 0.88 * scale_f, cy + hy * 0.88 * scale_f))
		var fill_col := Color("#ef233c") if active else Color("#4d130e", 0.35)
		var border_col := Color("#8b0e1e") if active else Color("#4d130e", 0.45)
		draw_colored_polygon(pts, fill_col)
		var closed := pts.duplicate()
		closed.append(pts[0])
		draw_polyline(closed, border_col, 2.0, true)

class RuledPaperArea extends Control:
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), ThemeHelper.PAPER)
		# Horizontal ruled lines every 36px starting at y=22
		var y := 22.0
		while y < size.y:
			draw_line(Vector2(0, y), Vector2(size.x, y), ThemeHelper.PAPER_LINE, 1.5)
			y += 36.0

		# Right binder strip (RTL margin on the right)
		var strip_w := 56.0
		var strip_x := size.x - strip_w
		draw_rect(Rect2(Vector2(strip_x, 0), Vector2(strip_w, size.y)), Color(ThemeHelper.BINDER_BG, 0.45))
		draw_line(Vector2(strip_x, 0), Vector2(strip_x, size.y), Color(ThemeHelper.BINDER_BORDER, 0.78), 2.5)

		# 8 binder holes
		var count := 8
		for i in range(count):
			var hy := (size.y / float(count + 1)) * float(i + 1)
			var center := Vector2(strip_x + strip_w * 0.5, hy)
			draw_circle(center, 9.5, ThemeHelper.BINDER_HOLE)
			draw_arc(center, 9.5, 0, TAU, 20, ThemeHelper.BINDER_HOLE_BORDER, 1.5, true)

var header_panel: PanelContainer
var subtitle_label: Label
var title_label: Label
var hearts_box: HBoxContainer
var heart_nodes: Array[HeartControl] = []
var paper_area: RuledPaperArea
var content_margin: MarginContainer
var body_vbox: VBoxContainer

func _init(is_fail_sheet: bool = false) -> void:
	custom_minimum_size = Vector2(880, 560)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout_direction = Control.LAYOUT_DIRECTION_RTL

	var outer_style := ThemeHelper.make_box(
		ThemeHelper.PAPER,
		14,
		Color("#6e2119", 0.45),
		2,
		2,
		0,
		0
	)
	add_theme_stylebox_override("panel", outer_style)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 0)
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(root_vbox)

	# Header
	header_panel = PanelContainer.new()
	var h_bg := ThemeHelper.FAIL_HEADER_RED if is_fail_sheet else ThemeHelper.HEADER_RED
	var h_bd := ThemeHelper.FAIL_HEADER_BORDER if is_fail_sheet else ThemeHelper.HEADER_RED_DARK
	var header_sb := ThemeHelper.make_box(h_bg, 0, h_bd, 0, 4, 24, 14)
	header_sb.corner_radius_top_left = 12
	header_sb.corner_radius_top_right = 12
	header_panel.add_theme_stylebox_override("panel", header_sb)
	root_vbox.add_child(header_panel)

	var header_hbox := HBoxContainer.new()
	header_hbox.layout_direction = Control.LAYOUT_DIRECTION_RTL
	header_hbox.add_theme_constant_override("separation", 16)
	header_panel.add_child(header_hbox)

	var titles_vbox := VBoxContainer.new()
	titles_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles_vbox.add_theme_constant_override("separation", 2)
	header_hbox.add_child(titles_vbox)

	subtitle_label = ThemeHelper.make_label("اختبار هبل مصري", 13, ThemeHelper.GOLD_SUBTITLE, HORIZONTAL_ALIGNMENT_RIGHT, false)
	titles_vbox.add_child(subtitle_label)

	title_label = ThemeHelper.make_label("", 22, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, false)
	titles_vbox.add_child(title_label)

	hearts_box = HBoxContainer.new()
	hearts_box.layout_direction = Control.LAYOUT_DIRECTION_LTR
	hearts_box.add_theme_constant_override("separation", 8)
	hearts_box.alignment = BoxContainer.ALIGNMENT_CENTER
	header_hbox.add_child(hearts_box)

	for i in range(3):
		var hc := HeartControl.new(true)
		heart_nodes.append(hc)
		hearts_box.add_child(hc)

	# Ruled paper area
	paper_area = RuledPaperArea.new()
	paper_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paper_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	paper_area.custom_minimum_size = Vector2(880, 500)
	paper_area.clip_contents = true
	root_vbox.add_child(paper_area)

	content_margin = MarginContainer.new()
	content_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	content_margin.add_theme_constant_override("margin_right", 84)
	content_margin.add_theme_constant_override("margin_left", 32)
	content_margin.add_theme_constant_override("margin_top", 20)
	content_margin.add_theme_constant_override("margin_bottom", 20)
	paper_area.add_child(content_margin)

	body_vbox = VBoxContainer.new()
	body_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_vbox.add_theme_constant_override("separation", 12)
	content_margin.add_child(body_vbox)

func set_header(subtitle: String, title: String) -> void:
	subtitle_label.text = subtitle
	title_label.text = title

func set_hearts(lives: int, stage_6_clickable: bool = false, on_stage_6_pass: Callable = Callable()) -> void:
	for i in range(heart_nodes.size()):
		var hc := heart_nodes[i]
		var active := i < lives
		for conn in hc.pressed.get_connections():
			hc.pressed.disconnect(conn.callable)
		var can_click := stage_6_clickable and active and on_stage_6_pass.is_valid()
		hc.set_heart_state(active, can_click)
		if can_click:
			hc.pressed.connect(on_stage_6_pass)

func trigger_shake() -> void:
	var base_pos := position
	var tw := create_tween()
	tw.tween_property(self, "position", base_pos + Vector2(-8, 0), 0.05)
	tw.tween_property(self, "position", base_pos + Vector2(8, 0), 0.06)
	tw.tween_property(self, "position", base_pos + Vector2(-6, 0), 0.06)
	tw.tween_property(self, "position", base_pos + Vector2(6, 0), 0.06)
	tw.tween_property(self, "position", base_pos, 0.05)
