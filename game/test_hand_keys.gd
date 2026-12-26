extends SceneTree

var ui

func key(code,control=false):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	e.ctrl_pressed=control
	ui._unhandled_key_input(e)
	return root.gui_get_focus_owner()

func _initialize():
	call_deferred("verify")

func verify():
	seed(495)
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=preload("res://checkpoint.gd").new("res://.hand-keys-%d"%OS.get_process_id())
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	var c=ui.state
	c.actor=0
	c.energy=3
	c.reroll=true
	c.hands[0]=["베기","불면","강타","베기"]
	c.hands[2]=["공동 방어","엄호","공동 방어","엄호","공동 방어","만선 포격"]
	ui.render()
	await process_frame
	var slots=[]
	for b in ui.content.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and b.text.count("\n")>=2:
			var line=b.text.get_slice("\n",1)
			if (c.hands[0]+c.hands[2]).any(func(card): return card in line): slots.append(b)
	assert(slots.size()==10 and slots[1].disabled)
	var snapshot=var_to_bytes(ui.checkpoint.fields(c))
	var codes=[KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0]
	for i in range(10):
		assert(key(codes[i])==slots[0 if i==1 else i])
	for code in [KEY_1,KEY_E,KEY_R]:
		assert(key(code,true)==slots[9])
	assert(key(KEY_KP_4)==slots[3])
	var end=key(KEY_E)
	assert(end is Button and "턴 종료" in end.text)
	var roll=key(KEY_R)
	assert(roll is Button and "재굴림" in roll.text)
	assert(snapshot==var_to_bytes(ui.checkpoint.fields(c)))
	key(KEY_ESCAPE)
	await process_frame
	assert(ui.settings_open)
	var setting=ui.content.find_children("*","Button",true,false)[0]
	setting.grab_focus()
	for code in [KEY_1,KEY_0,KEY_E,KEY_R]:
		assert(key(code)==setting and ui.settings_open)
	assert(snapshot==var_to_bytes(ui.checkpoint.fields(c)))
	ui.queue_free()
	print("PASS hand focus shortcuts, disabled slots, modifiers, settings and no auto play")
	quit()
