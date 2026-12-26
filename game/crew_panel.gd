extends RefCounted

static func show_roster(ui):
	var t=ui.trip
	var members=t.crew()
	ui.caption("해적단    ·    동료 %d / %d"%[members.size()-1,t.capacity()],24)
	for k in members:
		var line=ui.row()
		var profile=t.boons.get("profiles",{}).get(k,-1)
		var face
		if profile>=0:
			face=ui.recruit_face(profile,t.items.gear[k])
		else:
			face=preload("res://deck_figure.gd").new()
			face.role=t.roles[k]
			face.weapon=t.items.gear[k]
			face.mouse_filter=Control.MOUSE_FILTER_IGNORE
		face.custom_minimum_size=Vector2(58,58)
		line.add_child(face)
		var info=VBoxContainer.new()
		info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		info.alignment=BoxContainer.ALIGNMENT_CENTER
		line.add_child(info)
		var title=Label.new()
		title.text="%s    체력 %d / %d    ·    %s"%[ui.owner_name(k),t.health[k],t.maximum[k],ui.weapon_label(t.items.gear[k])]
		title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		title.add_theme_color_override("font_color",Color("#ffda8a"))
		info.add_child(title)
		var detail=Label.new()
		detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		if k==0:
			var talent=t.life.talent
			if talent>=0:
				var trait_info=t.life.Birth.data.talents[talent]
				detail.text="재능  %s  ·  %s"%[trait_info[0],trait_info[1]]
			else:
				detail.text="선장 카드 %d장"%t.decks[k].size()
		else:
			detail.text=ui.Combat.ROLE_PASSIVES[t.roles[k]]
			if profile>=0:
				var skill=ui.Combat.Signatures.ROWS[profile][0]
				detail.text+="    ·    고유기  "+skill
				detail.tooltip_text=skill+"    "+ui.Combat.describe(skill)
		info.add_child(detail)
		var tools=HBoxContainer.new()
		tools.custom_minimum_size.x=184
		line.add_child(tools)
		ui.button(tools,"덱",ui.open_crew_tool.bind(k,false))
		ui.button(tools,"무기",ui.open_crew_tool.bind(k,true))
	ui.archive_button(ui.row(),"돌아가기",ui.toggle_crew)
