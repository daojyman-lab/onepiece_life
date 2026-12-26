extends SceneTree

func click(ui,title,index=0):
	var buttons=ui.content.find_children("*","Button",true,false).filter(func(b):return b.text==title and not b.disabled)
	assert(buttons.size()>index)
	buttons[index].pressed.emit()

func _initialize():
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.life.choose_mentor(6)
	ui.life.choose_friend(1)
	ui.life.promise(false)
	ui.depart()
	var t=ui.trip
	var store=preload("res://checkpoint.gd").new()
	var snap={"version":1,"origin":store.fields(ui.life),"trip":store.fields(t),"combat":store.fields(ui.state)}
	snap.combat.erase("crew_roles")
	var restored=store.decode(bytes_to_var(var_to_bytes(snap)))
	assert(restored[2].crew_roles==t.roles)
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	ui.render()
	click(ui,"해적단")
	assert(ui.crew_open and t.page=="map")
	click(ui,"덱",1)
	assert(not ui.crew_open and t.page=="inventory" and t.inventory_owner==1)
	click(ui,"항로로")
	click(ui,"해적단")
	click(ui,"무기",1)
	assert(t.page=="armory" and t.weapon_owner==1)
	click(ui,"항로로")
	click(ui,"해적단")
	click(ui,"돌아가기")
	assert(t.page=="map" and not ui.crew_open)
	print("PASS roster deck and weapon links, return and legacy passive restore")
	quit()
