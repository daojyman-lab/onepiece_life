extends SceneTree
var ui
var path="res://.display-%d"%OS.get_process_id()

func open():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=preload("res://checkpoint.gd").new(path)
	root.add_child(ui)

func press(label):
	for b in ui.find_children("*","Button",true,false):
		if label in b.text and not b.disabled:
			b.grab_focus()
			b.pressed.emit()
			return
	assert(false,label)

func escape():
	var e=InputEventKey.new()
	e.keycode=KEY_ESCAPE
	e.pressed=true
	ui._unhandled_key_input(e)

func _initialize():
	call_deferred("verify")

func verify():
	open()
	press("설정  Esc")
	press("큰 글씨")
	press("고대비")
	press("카드와 인물")
	press("전투 모션 줄이기")
	assert(not ui.options.sfx)
	press("전투 효과음")
	assert(ui.combat_sfx.clips.has("card"))
	escape()
	assert(ui.options=={"large":true,"contrast":true,"tips":false,"reduced":true,"sfx":true})
	assert(ui.checkpoint.generation==0 and not ui.settings_open)
	ui.queue_free()
	await process_frame
	open()
	assert(ui.options.sfx and ui.options.reduced and ui.options.large and ui.options.contrast and not ui.options.tips)
	assert(ui.content.theme.default_font_size==21)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	ui.render()
	var old=ui.state
	escape()
	assert(ui.settings_open)
	press("전투 효과음")
	assert(not ui.options.sfx and not ui.combat_sfx.playing)
	press("돌아가기")
	assert(ui.state==old and ui.checkpoint.generation==0)
	for b in ui.find_children("*","Button",true,false):
		assert(b.tooltip_text=="")
	ui.set_anchors_preset(Control.PRESET_TOP_LEFT)
	ui.size=Vector2(880,400)
	await process_frame
	await process_frame
	assert(ui.content.size.x<=ui.size.x and ui.content.size.y>ui.size.y)
	assert(ui.get_v_scroll_bar().visible)
	for suffix in ["-settings.bin","-settings.bin.bak"]:
		assert(DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))==OK)
	ui.queue_free()
	print("PASS display options, Escape, large text, vertical overflow, read-only resume")
	quit()
