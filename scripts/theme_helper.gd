class_name ThemeHelper
extends RefCounted

const BG_DESK := Color("#261f19")
const PAPER := Color("#f3e4c7")
const PAPER_LINE := Color("#dec8a4")
const BINDER_BG := Color("#eedcb9")
const BINDER_BORDER := Color("#c94b42")
const BINDER_HOLE := Color("#d3bfa0")
const BINDER_HOLE_BORDER := Color("#ab9574")

const HEADER_RED := Color("#b83528")
const HEADER_RED_DARK := Color("#91261c")
const FAIL_HEADER_RED := Color("#9d251a")
const FAIL_HEADER_BORDER := Color("#741810")

const GOLD_SUBTITLE := Color("#f5be4f")
const INK_DARK := Color("#2b2119")
const INK_MEDIUM := Color("#3a2a1e")
const INK_MUTED := Color("#7a6b57")
const INK_HINT_GREEN := Color("#2c7a3f")
const INK_SKIP_RED := Color("#8c3226")
const INK_ROAST := Color("#7e1f17")

const ROAST_BG := Color("#fae1df")
const ROAST_BORDER := Color("#d37b74")

const BTN_ORANGE := Color("#d47a29")
const BTN_ORANGE_HOVER := Color("#de8433")
const BTN_ORANGE_BORDER := Color("#965014")

const BTN_GREEN := Color("#279a46")
const BTN_GREEN_HOVER := Color("#2ca94e")
const BTN_GREEN_BORDER := Color("#17682d")

const BTN_BLUE := Color("#2f6ea2")
const BTN_BLUE_HOVER := Color("#367bb4")
const BTN_BLUE_BORDER := Color("#1d496e")

const TOP_BAR_BTN := Color("#382e26")
const TOP_BAR_BTN_HOVER := Color("#463a30")

static var _arabic_font: SystemFont = null

static func get_font() -> Font:
	if _arabic_font == null:
		_arabic_font = SystemFont.new()
		_arabic_font.font_names = PackedStringArray([
			"Cairo",
			"IBM Plex Sans Arabic",
			"Tahoma",
			"Segoe UI",
			"Noto Sans Arabic",
			"Arial",
			"DejaVu Sans"
		])
	return _arabic_font

static func make_box(
	bg: Color,
	radius: int = 12,
	border_color: Color = Color.TRANSPARENT,
	border_width: int = 0,
	bottom_border: int = -1,
	pad_h: int = 14,
	pad_v: int = 10
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	if border_width > 0:
		sb.border_color = border_color
		sb.border_width_left = border_width
		sb.border_width_right = border_width
		sb.border_width_top = border_width
		sb.border_width_bottom = bottom_border if bottom_border >= 0 else border_width
	elif bottom_border > 0:
		sb.border_color = border_color
		sb.border_width_bottom = bottom_border
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb

static func style_chunky_button(btn: Button, bg: Color, hover_bg: Color, border_bg: Color, font_size: int = 24) -> void:
	var normal := make_box(bg, 14, border_bg, 0, 6, 16, 12)
	var hover := make_box(hover_bg, 14, border_bg, 0, 6, 16, 12)
	var pressed := make_box(hover_bg, 14, border_bg, 0, 2, 16, 12)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	btn.add_theme_font_override("font", get_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

static func style_flat_text_button(btn: Button, color: Color, font_size: int = 18, pointer: bool = false) -> void:
	var empty := StyleBoxEmpty.new()
	btn.add_theme_stylebox_override("normal", empty)
	btn.add_theme_stylebox_override("hover", empty)
	btn.add_theme_stylebox_override("pressed", empty)
	btn.add_theme_stylebox_override("focus", empty)
	btn.add_theme_color_override("font_color", color)
	btn.add_theme_color_override("font_hover_color", color)
	btn.add_theme_color_override("font_pressed_color", color)
	btn.add_theme_font_override("font", get_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if pointer else Control.CURSOR_ARROW

static func style_top_button(btn: Button, active: bool = false) -> void:
	var bg := PAPER if active else TOP_BAR_BTN
	var hbg := PAPER if active else TOP_BAR_BTN_HOVER
	var fg := INK_DARK if active else Color("#eedec7")
	btn.add_theme_stylebox_override("normal", make_box(bg, 8, Color.TRANSPARENT, 0, 0, 10, 6))
	btn.add_theme_stylebox_override("hover", make_box(hbg, 8, Color.TRANSPARENT, 0, 0, 10, 6))
	btn.add_theme_stylebox_override("pressed", make_box(hbg, 8, Color.TRANSPARENT, 0, 0, 10, 6))
	btn.add_theme_stylebox_override("focus", make_box(hbg, 8, Color.TRANSPARENT, 0, 0, 10, 6))
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", Color.WHITE if not active else INK_DARK)
	btn.add_theme_color_override("font_pressed_color", fg)
	btn.add_theme_font_override("font", get_font())
	btn.add_theme_font_size_override("font_size", 14)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

static func make_label(text: String, size: int = 16, color: Color = INK_DARK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER, autowrap: bool = true) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = align
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if autowrap:
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.layout_direction = Control.LAYOUT_DIRECTION_RTL
	lbl.add_theme_font_override("font", get_font())
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	return lbl

static func arabic_num(n: int) -> String:
	var digits := ["٠", "١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩"]
	var s := str(n)
	var out := ""
	for i in s.length():
		var c := s[i]
		if c >= "0" and c <= "9":
			out += digits[int(c)]
		else:
			out += c
	return out
