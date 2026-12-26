extends SceneTree
const Save = preload("res://checkpoint.gd")

func _initialize():
	call_deferred("verify")

func verify():
	var args = OS.get_cmdline_user_args()
	assert(args.size()==2 and args[1].is_valid_int())
	var ui = load("res://battle.tscn").instantiate()
	ui.checkpoint = Save.new("res://.test-reopen-"+args[1]+"-")
	root.add_child(ui)
	if args[0]=="write":
		for i in range(8):
			ui.find_children("*","Button",true,false)[0].pressed.emit()
		for b in ui.find_children("*","Button",true,false):
			if "무료" in b.text:
				b.pressed.emit()
				break
		for b in ui.find_children("*","Button",true,false):
			if b.text=="턴 종료":
				b.pressed.emit()
				break
		assert(ui.state.turn==2 and ui.checkpoint.generation==10 and ui.state.active_used)
		print("PASS saved on turn 2")
	else:
		assert(ui.state.turn==2 and ui.checkpoint.generation==10 and ui.state.active_used)
		assert(ui.life.gift in ui.life.gift_options)
		assert(ui.life.background>=0 and ui.state.birth==ui.life.background and ui.life.talent>=0)
		assert(ui.life.friend_id==0 and ui.life.promised)
		assert(ui.trip.life==ui.life and ui.state.hands[2].size()==2)
		assert(ui.find_children("*","Button",true,false).size()>=10)
		for i in range(2):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(ui.checkpoint.slot(i)))
		print("PASS resumed turn 2 after process restart")
	quit()
