extends SceneTree

const Save=preload("res://checkpoint.gd")
var ui

func key(code):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=true
	ui._unhandled_key_input(event)
	return root.gui_get_focus_owner()

func choice(text):
	for b in ui.content.find_children("*","Button",true,false):
		if b.text.begins_with(text): return b
	assert(false,text)
	return null

func _initialize():
	call_deferred("verify")

func verify():
	seed(193)
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.life.choose_mentor(6)
	ui.life.choose_friend(1)
	ui.life.promise(false)
	ui.life.talent=70
	ui.depart()
	var t=ui.trip
	t.page="growth"
	t.advance(true)
	t.road[0]=["사건"]
	t.events=[63]
	t.enter("사건")
	var row=t.data.adventures[63]
	var store=Save.new()
	for gold in [5,4]:
		t.gold=gold
		ui.render()
		await process_frame
		var paid=choice(row[2])
		var free=choice(row[3])
		assert(paid.disabled==(gold<5) and not free.disabled)
		var before=var_to_bytes(store.fields(t))
		free.grab_focus()
		assert(key(KEY_1)==(paid if gold==5 else free))
		assert(key(KEY_2)==free)
		assert(t.gold==gold and t.page=="visit" and t.events==[63])
		assert(before==var_to_bytes(store.fields(t)))
	ui.queue_free()
	await process_frame
	print("PASS event choice focus, discounted fee, disabled shortcut and no spending")
	quit()
