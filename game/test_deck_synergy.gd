extends SceneTree

const SKILL="회전 뒤꿈치차기"
const HELPER="턱밑 두 번 치기"
const MARK="연계 후보"
var ui

func focus_card(name):
	for button in ui.content.find_children("*","Button",true,false):
		if button.text.begins_with(name) and not button.disabled:
			button.grab_focus()
			assert(button.has_focus())
			var lines=[]
			for label in ui.content.find_children("*","Label",true,false):
				if label.is_visible_in_tree(): lines.append(label.text)
			return "\n".join(lines)
	assert(false,name)
	return ""

func _initialize():
	call_deferred("verify")

func verify():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	ui.state=null
	ui.options.tips=true
	var t=ui.trip
	t.roles[1]=6
	t.decks[1]=["연환권",HELPER,SKILL,"잽"]
	t.decks[2]=["연막","엄호"]
	ui.inventory(1)
	ui.pair_panel=preload("res://pair_panel.gd").new()
	ui.pair_panel.change_actor(1)
	ui.pair_panel.pick(1,2)
	ui.pair_panel.pick(2,0)
	ui.render()
	var before=t.decks.duplicate(true)
	for b in ui.content.find_children("*","Button",true,false):
		if b.text.begins_with("순서 적용"):
			b.pressed.emit()
			break
	assert(ui.pair_panel.selected==[[2,0],[1,2]] and before==t.decks)
	ui.render()
	assert(ui.content.get_children().any(func(n): return n is Label and "연습 피해 14" in n.text and "2번 연계" in n.text))
	for action in ["적 방어 10","자신 방어 우선","적 방어 5"]:
		for b in ui.content.find_children("*","Button",true,false):
			if b.text==action:
				b.pressed.emit()
				break
		assert(ui.pair_panel.enemy_armor==(5 if action=="적 방어 5" else 10))
	assert(ui.pair_panel.defensive and ui.pair_panel.selected==[[2,0],[1,2]])
	assert(ui.content.get_children().any(func(n): return n is Label and "연습 피해 9" in n.text))
	ui.pair_panel=null
	ui.render()
	await process_frame
	var installed=focus_card(SKILL)
	assert(MARK in installed and "연막" in installed.get_slice(MARK,1),installed)
	t.decks[1][2]="속공"
	t.reserve[1]=[SKILL]
	t.bag_slot=0
	ui.render()
	await process_frame
	var swap=focus_card(HELPER)
	assert(MARK in swap and SKILL in swap,swap)
	var hints=swap.get_slice(MARK,1)
	assert("연막" in hints and HELPER not in hints,hints)
	assert(t.decks[1][1]==HELPER and t.reserve[1]==[SKILL])
	ui.options.tips=false
	ui.render()
	await process_frame
	var quiet=focus_card(HELPER)
	assert(SKILL in quiet and MARK not in quiet,quiet)
	ui.queue_free()
	await process_frame
	print("PASS deck focus synergy, replacement helper exclusion and hidden tips")
	quit()
