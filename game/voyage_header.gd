extends HBoxContainer
const Badge=preload("res://gift_badge.gd")

func label(value,tint,point_size):
	var item=Label.new()
	item.text=value
	item.add_theme_color_override("font_color",tint)
	item.add_theme_font_size_override("font_size",point_size)
	add_child(item)
	return item

func setup(ui):
	name="VoyageHeader"
	add_theme_constant_override("separation",10)
	var t=ui.trip
	var font_size=21 if ui.options.large else 17
	var accent=Color("#ffdc88")
	label("%d장   %d세"%[t.chapter,17 if t.chapter>=4 and not t.boons.has("year") else 15],accent,font_size)
	var group=HFlowContainer.new()
	group.size_flags_horizontal=SIZE_EXPAND_FILL
	group.add_theme_constant_override("h_separation",14)
	group.add_theme_constant_override("v_separation",3)
	add_child(group)
	for k in t.crew():
		var chip=Label.new()
		var who=ui.owner_name(k)
		var job="선장" if k==0 else t.JOBS[t.roles[k]]
		chip.text="%s %d/%d"%[job,t.health[k],t.maximum[k]]
		chip.mouse_filter=MOUSE_FILTER_STOP
		if ui.options.tips:
			chip.tooltip_text=who+"    ·    "+ui.weapon_label(t.items.gear[k])+"\n"+ui.fruit_menu.summary(t,k)
		chip.add_theme_font_size_override("font_size",font_size-1)
		if t.health[k]*3<=t.maximum[k]:
			chip.text="! "+chip.text
			chip.add_theme_color_override("font_color",Color("#ffb09a"))
		group.add_child(chip)
	group.size_flags_vertical=SIZE_SHRINK_CENTER
	if ui.life.ascension: label(ui.level_name(ui.life.ascension),Color("#d6c1ff"),font_size)
	label("%d만 베리"%t.gold,accent,font_size)
	if ui.life.gift!="":
		var icon=Badge.new()
		icon.key=ui.life.gift
		if ui.options.tips:
			icon.mouse_filter=MOUSE_FILTER_STOP
			icon.tooltip_text=icon.key+"    ·    "+ui.life.GIFTS[icon.key]
		add_child(icon)
