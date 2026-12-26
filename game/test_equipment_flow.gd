extends SceneTree
const Save=preload("res://checkpoint.gd")
const Voyage=preload("res://voyage.gd")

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
	assert(ui.state.weapon_bonus==[0,1])
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	assert("강적" in t.road[t.cache_step] or "보물" in t.road[t.cache_step])
	t.step=t.cache_step
	t.road[t.step]=["보물"]
	t.enter("보물")
	assert(t.found!="" and t.items.bag==[t.found])
	t.uncover()
	assert(t.items.bag.size()==1)
	var weapon=t.found
	t.resolve(true)
	ui.render()
	for b in ui.find_children("*","Button",true,false):
		if b.text.begins_with("무기"):
			b.pressed.emit()
			break
	assert(t.page=="armory")
	for b in ui.find_children("*","Button",true,false):
		if b.text.begins_with(weapon):
			b.pressed.emit()
			break
	assert(t.items.gear[0]==weapon)
	var store=Save.new()
	var snapshot={"version":1,"origin":store.fields(ui.life),"trip":store.fields(t)}
	var saved=store.decode(bytes_to_var(var_to_bytes(snapshot)))
	t=saved[1]
	assert(t.page=="armory" and t.items.gear==[weapon,"무명 검"])
	t.trade_weapons()
	t.page="map"
	t.cache_step=t.step
	t.road[t.step]=["강적"]
	t.enter("강적")
	var c=t.fight()
	assert(c.weapon_bonus==[1,Voyage.Armory.bonus(weapon)])
	assert(t.items.bag.is_empty())
	c.enemy=0
	t.victory(c)
	assert(t.items.bag.size()==1 and t.found!=weapon)
	t.victory(c)
	assert(t.items.bag.size()==1)
	ui.queue_free()
	print("PASS weapon discovery, UI equip, reload, swap and elite victory")
	quit()
