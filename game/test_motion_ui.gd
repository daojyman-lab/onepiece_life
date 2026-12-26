extends SceneTree
func _initialize():
	call_deferred("verify")

func verify():
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	ui.state.actor=0
	ui.state.hands=[["베기"],[],["엄호"]]
	ui.render()
	await process_frame
	await process_frame
	var card=ui.content.find_children("*","Button",true,false).filter(func(b):return b.get_meta("hand_slot",Vector2i(-1,-1))==Vector2i(0,0)).front()
	card.mouse_entered.emit()
	card.get_meta("lift").custom_step(0.18)
	assert(card.scale.y>1.05 and card.z_index==2)
	card.mouse_exited.emit()
	card.get_meta("lift").custom_step(0.18)
	assert(card.scale.is_equal_approx(Vector2.ONE))
	var previous=root.get_child_count()
	card.pressed.emit()
	assert(root.get_child_count()==previous+1)
	var ghost=root.get_child(-1)
	assert(ghost.mouse_filter==Control.MOUSE_FILTER_IGNORE and ghost.focus_mode==Control.FOCUS_NONE)
	ghost.get_meta("flight").custom_step(0.35)
	await process_frame
	await process_frame
	assert(root.get_child_count()==previous)
	ui.options.reduced=true
	ui.state.hands[0]=["베기"]
	ui.render()
	await process_frame
	await process_frame
	var quiet=ui.content.find_children("*","Button",true,false).filter(func(b):return b.get_meta("hand_slot",Vector2i(-1,-1))==Vector2i(0,0)).front()
	quiet.mouse_entered.emit()
	quiet.grab_focus()
	assert(not quiet.has_meta("lift") and quiet.scale==Vector2.ONE)
	var hp=ui.state.enemy
	quiet.pressed.emit()
	await process_frame
	await process_frame
	assert(ui.state.enemy<hp and root.get_child_count()==previous)
	print("PASS reduced hand motion, damage and no ghost")
	print("PASS hand lift, release and noninteractive play animation cleanup")
	quit()
