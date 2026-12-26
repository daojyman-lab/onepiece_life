extends SceneTree

const Save=preload("res://checkpoint.gd")
var ui

func key(code):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	ui._unhandled_key_input(e)
	return root.gui_get_focus_owner()

func _initialize():
	call_deferred("verify")

func verify():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	ui.options.reduced=true
	for i in range(3): ui.life.choose(i)
	ui.life.choose_mentor(6)
	ui.life.choose_friend(1)
	ui.life.promise(false)
	ui.depart()
	var c=ui.state
	c.actor=1
	c.hands=[[],["납도","베기","강타"],["투척"]]
	c.piles[1]=["버티기","흘리기"]
	ui.render()
	await process_frame
	var store=Save.new()
	var initial=var_to_bytes(store.fields(c))
	var tactic=key(KEY_1)
	assert(tactic is Button and "납도" in tactic.text)
	tactic.pressed.emit()
	await process_frame
	assert(ui.pending==[1,0])
	var first=key(KEY_1)
	assert(first is Button and "베기" in first.text)
	assert(ui.pending==[1,0] and initial==var_to_bytes(store.fields(c)))
	key(KEY_ESCAPE)
	await process_frame
	assert(ui.pending.is_empty() and not ui.settings_open)
	assert(initial==var_to_bytes(store.fields(c)))
	key(KEY_1).pressed.emit()
	await process_frame
	key(KEY_1).pressed.emit()
	assert(ui.pending.is_empty() and c.used==1)
	assert("베기" in c.discard[1] and "강타" in c.hands[1] and "납도" in c.ashes)
	ui.queue_free()
	await process_frame
	print("PASS tactical target number focus, Escape cancel and explicit choice")
	quit()
