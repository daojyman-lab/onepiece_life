extends SceneTree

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
	seed(401)
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for n in range(3): ui.life.choose(0)
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	t.enter("전투")
	ui.state=t.fight()
	ui.state.enemy=0
	t.victory(ui.state)
	t.offers=[[0,"속공"],[1,"받아넘기기"],[2,"물통"]]
	var before=t.decks.duplicate(true)
	var stored=t.reserve.duplicate(true)
	ui.render()
	await process_frame
	var offers=ui.content.find_children("*","Button",true,false)
	offers[1].grab_focus()
	assert(key(KEY_1)==offers[0])
	assert(t.selected==-1 and t.page=="reward")
	offers[0].pressed.emit()
	await process_frame
	assert(t.selected==0)
	var targets=ui.content.find_children("*","Button",true,false)
	assert(not targets[0].disabled)
	targets.back().grab_focus()
	assert(key(KEY_1)==targets[0])
	assert(t.selected==0 and t.decks==before and t.reserve==stored)
	key(KEY_ESCAPE)
	await process_frame
	assert(not ui.settings_open and t.selected==-1 and t.page=="reward")
	assert(t.decks==before and t.reserve==stored)
	assert(key(KEY_1)==ui.content.find_children("*","Button",true,false)[0])
	ui.queue_free()
	await process_frame
	print("PASS reward keyboard focus, replacement preview and Escape cancel")
	quit()
