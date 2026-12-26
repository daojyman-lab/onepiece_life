extends SceneTree

const RouteMap=preload("res://route_map.gd")
var selections=[]

func _initialize():
	call_deferred("verify")

func verify():
	var map=RouteMap.new()
	root.add_child(map)
	map.size=Vector2(960,430)
	var road=[]
	for i in range(11): road.append(["전투","상점","정비"])
	road.append(["보스"])
	map.selected.connect(func(kind): selections.append(kind))
	map.setup(road,1)
	await process_frame
	var current=map.stops.filter(func(stop): return stop.level==1)
	assert(current.size()==3 and map.first==1)
	assert(map.navigate(KEY_2))
	assert(root.gui_get_focus_owner()==current[1] and current[1].lane==1)
	assert(map.key_hint.visible and current[1].kind in map.key_hint.text)
	assert(not map.navigate(KEY_9))
	assert(root.gui_get_focus_owner()==current[1] and selections.is_empty())
	assert(map.navigate(KEY_PAGEUP))
	assert(map.first==road.size()-map.ROWS and not current[1].visible)
	assert(map.navigate(KEY_PAGEDOWN))
	assert(map.first==0 and current[1].visible)
	assert(map.navigate(KEY_PAGEUP))
	assert(map.navigate(KEY_HOME))
	assert(current[0].visible and root.gui_get_focus_owner()==current[0])
	assert(map.step==1 and selections.is_empty())
	map.queue_free()
	await process_frame
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	ui.state.enemy=0
	ui.trip.victory(ui.state)
	ui.trip.advance(true)
	ui.render()
	await process_frame
	var chart=ui.content.get_node("RouteMap")
	var event=InputEventKey.new()
	event.pressed=true
	event.keycode=KEY_KP_1
	ui._unhandled_key_input(event)
	assert(chart.key_hint.visible and ui.trip.page=="map")
	var port=root.gui_get_focus_owner()
	assert(port.level==ui.trip.step and port.lane==0)
	port.pressed.emit()
	assert(ui.trip.page!="map")
	ui.queue_free()
	await process_frame
	print("PASS map number focus, hint, paging and home without selection")
	quit()
