extends SceneTree
const Gear=preload("res://armory.gd")
const Badge=preload("res://gift_badge.gd")

func find_button(ui,prefix):
	for b in ui.content.find_children("*","Button",true,false):
		if b.text.begins_with(prefix): return b
	return null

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
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	t.items=Gear.initial(-1)
	var keys=Gear.WEAPONS.keys()+["귀향검"]
	assert(keys.size()==31 and Badge.WEAPONS.size()==31)
	for key in keys: assert(key in Badge.WEAPONS)
	t.items.bag=keys.duplicate()
	ui.select_holder(0)
	ui.render()
	find_button(ui,keys[0]).focus_entered.emit()
	assert(ui.content.get_children().any(func(n):return n is Label and "기본 첫 타격 변화" in n.text))
	for i in range(5): find_button(ui,"다음 무기").pressed.emit()
	assert(t.items.bag==keys and find_button(ui,"다음 무기").disabled)
	find_button(ui,"귀향검").pressed.emit()
	assert(t.items.gear[0]=="귀향검" and ui.weapon_page==4)
	find_button(ui,ui.owner_name(1)+"와 교환").pressed.emit()
	assert(t.items.gear==["","귀향검"])
	find_button(ui,ui.owner_name(1)+"    ").pressed.emit()
	assert(ui.weapon_page==0)
	find_button(ui,"장착 해제").pressed.emit()
	assert(t.items.bag==keys)
	find_button(ui,"항로로").pressed.emit()
	assert(t.page!="armory")
	print("PASS armory 31 icons, comparison, pagination, exchange and return")
	quit()
