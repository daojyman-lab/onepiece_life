extends SceneTree

const Save=preload("res://checkpoint.gd")
const KICK="회전 뒤꿈치차기"

func hand_button(ui,key,name):
	for b in ui.content.find_children("*","Button",true,false):
		if b.get_meta("combat_key",-1)==key:
			assert(name in b.text and not b.disabled)
			return b
	assert(false,name)
	return null

func _initialize():
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	ui.options.reduced=true
	var c=ui.state
	c.actor=1
	c.crew_roles=[-1,6]
	c.energy=3
	c.hands=[[],[KICK],["엄호","연막"]]
	var store=Save.new()
	var before=var_to_bytes(store.fields(c))
	for tips in [true,false]:
		ui.options.tips=tips
		ui.render()
		var kick=hand_button(ui,KEY_1,KICK)
		var cover=hand_button(ui,KEY_2,"엄호")
		var smoke=hand_button(ui,KEY_3,"연막")
		assert(("연계 후 턴 종료 시" in kick.tooltip_text)==tips)
		assert(("단독 사용 후 턴 종료 시" in kick.tooltip_text)==tips)
		kick.focus_entered.emit()
		assert(smoke.get_meta("chain_highlight",false)==tips)
		assert(not cover.get_meta("chain_highlight",false))
		kick.focus_exited.emit()
		assert(not smoke.get_meta("chain_highlight",false))
		assert(before==var_to_bytes(store.fields(c)))
	ui.queue_free()
	print("PASS focused chain source highlight, focus exit, tips toggle and immutable combat")
	quit()
