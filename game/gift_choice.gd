extends Button
const Badge=preload("res://gift_badge.gd")
var badge=Badge.new()
var description=Label.new()

func setup(key,effect,options):
	text=key
	size_flags_horizontal=SIZE_EXPAND_FILL
	custom_minimum_size.y=300 if options.large else 232
	mouse_default_cursor_shape=CURSOR_POINTING_HAND
	add_theme_font_size_override("font_size",25 if options.large else 21)
	add_theme_color_override("font_color",Color("#ffe3a0"))
	add_theme_color_override("font_hover_color",Color.WHITE)
	for mode in ["normal","hover","pressed","focus","disabled"]:
		var box=StyleBoxFlat.new()
		var hot=mode not in ["normal","disabled"]
		box.bg_color=Color("#162d47") if hot else Color("#101f36")
		if options.contrast: box.bg_color=Color.BLACK
		box.set_corner_radius_all(10)
		box.border_color=Color("#ffce68") if hot else (Color.WHITE if options.contrast else Color("#345273"))
		box.set_border_width_all(3 if hot else 1)
		box.content_margin_top=109
		box.content_margin_bottom=152 if options.large else 84
		add_theme_stylebox_override(mode,box)
	add_theme_color_override("font_disabled_color",Color("#dfafa3"))
	badge.key=key
	badge.size=Vector2(86,86)
	add_child(badge)
	description.text=effect
	description.mouse_filter=MOUSE_FILTER_IGNORE
	description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	description.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	description.add_theme_font_size_override("font_size",21 if options.large else 17)
	description.add_theme_color_override("font_color",Color.WHITE if options.contrast else Color("#ceebff"))
	add_child(description)
	resized.connect(_layout)
	description.minimum_size_changed.connect(_fit_text)
	set_meta("base_height",custom_minimum_size.y)
	mouse_entered.connect(_highlight.bind(true))
	mouse_exited.connect(_highlight.bind(false))
	focus_entered.connect(_highlight.bind(true))
	focus_exited.connect(_highlight.bind(false))

func _layout():
	badge.position=Vector2((size.x-badge.size.x)*0.5,14)
	description.position=Vector2(15,155)
	description.size=Vector2(maxf(0,size.x-30),maxf(0,size.y-158))

func _fit_text():
	if description.size.x>10:
		var base=get_meta("base_height",232)
		custom_minimum_size.y=maxf(base,171+description.get_minimum_size().y)
		for mode in ["normal","hover","pressed","focus","disabled"]:
			get_theme_stylebox(mode).content_margin_bottom=(152 if base==300 else 84)+custom_minimum_size.y-base

func _highlight(on):
	badge.position.y=10 if on else 14

func merchandise(key,effect,options,price,owned):
	setup(key,effect,options)
	disabled=price>owned
	text=key
	var tag=Label.new()
	tag.text="%d만 베리"%price if price>0 else "보물"
	tag.add_theme_color_override("font_color",Color("#ffb5a1") if disabled else Color("#ffe39b"))
	tag.add_theme_font_size_override("font_size",19 if options.large else 16)
	tag.mouse_filter=MOUSE_FILTER_IGNORE
	tag.position=Vector2(12,9)
	add_child(tag)
	if disabled:
		tag.text+="\n%d만 부족"%(price-owned)
		badge.modulate=Color(0.72,0.75,0.85)
		mouse_default_cursor_shape=CURSOR_ARROW
