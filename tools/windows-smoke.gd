extends SceneTree

# Release builds strip assertions, so report failures with explicit exit codes.
func _initialize():
	call_deferred("verify")

func verify():
	var args=OS.get_cmdline_user_args()
	if not args.is_empty():
		if args.size()!=1 or args[0] not in ["write","read"]:
			printerr("Expected -- write or -- read")
			quit(5)
			return
		await verify_checkpoint(args[0])
		return
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	ui.render()
	await process_frame
	await process_frame
	if not ui.content.has_node("BattleStage") or ui.state.hands[0].is_empty() and ui.state.hands[1].is_empty():
		quit(2)
		return
	var art=preload("res://pixel_assets.gd")
	for key in ["icons/Iron Sword","terrain/TX Props with Shadow","ninja/Samurai_Idle"]:
		if not art.texture(key):
			quit(3)
			return
	if FileAccess.file_exists("res://test_balance.gd"):
		quit(4)
		return
	print("PASS Windows local trial, battle and imported art")
	ui.queue_free()
	await process_frame
	quit()

func fail_checkpoint(message:String):
	printerr("FAIL Windows checkpoint: ",message)
	quit(6)

func verify_checkpoint(mode:String):
	var appdata=OS.get_environment("APPDATA").replace("\\","/").simplify_path().to_lower()
	var actual=OS.get_user_data_dir().replace("\\","/").simplify_path().to_lower()
	if not appdata.is_absolute_path() or not actual.begins_with(appdata.trim_suffix("/")+"/"):
		fail_checkpoint("APPDATA is not the active user directory: "+actual)
		return
	var store=preload("res://checkpoint.gd").new("user://trial-smoke")
	if mode=="write":
		var directory=DirAccess.open("user://")
		if not directory:
			fail_checkpoint("cannot inspect user directory")
			return
		directory.include_hidden=true
		for entry in directory.get_files()+directory.get_directories():
			if entry.begins_with("trial-smoke"):
				fail_checkpoint("refusing to overwrite "+entry)
				return
	else:
		for i in range(2):
			if not FileAccess.file_exists(store.slot(i)):
				fail_checkpoint("missing checkpoint "+str(i))
				return
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=store
	root.add_child(ui)
	if mode=="write":
		for i in range(8):
			var buttons=ui.find_children("*","Button",true,false)
			if buttons.is_empty() or buttons[0].disabled:
				fail_checkpoint("prologue blocked at "+str(i))
				return
			buttons[0].pressed.emit()
		for label in ["무료","턴 종료"]:
			var found=false
			for b in ui.find_children("*","Button",true,false):
				if not b.disabled and (label==b.text or (label=="무료" and label in b.text)):
					b.pressed.emit()
					found=true
					break
			if not found:
				fail_checkpoint("missing button "+label)
				return
	if not ui.state or not ui.trip or ui.state.turn!=2 or store.generation!=10 or not ui.state.active_used:
		fail_checkpoint("expected turn 2, generation 10 and used active")
		return
	if ui.life.gift not in ui.life.gift_options or ui.life.background<0 or ui.state.birth!=ui.life.background or ui.life.talent<0:
		fail_checkpoint("birth choices missing")
		return
	if ui.life.friend_id!=0 or not ui.life.promised or ui.trip.life!=ui.life or ui.state.hands[2].size()!=2:
		fail_checkpoint("crew or shared cards missing")
		return
	if ui.find_children("*","Button",true,false).size()<10:
		fail_checkpoint("battle controls missing")
		return
	print("PASS Windows ",mode)
	ui.queue_free()
	await process_frame
	quit()
