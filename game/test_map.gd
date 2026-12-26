extends SceneTree
const Map = preload("res://route_map.gd")
var choice = ""

func _initialize():
	call_deferred("verify")

func verify():
	var map = Map.new()
	root.add_child(map)
	map.size=Vector2(1100,430)
	var road = [["전투","사건"],["수련","상점"],["인연","보물","강적"],["정비"],["전투"],["강적"],["사건"],["보물"],["상점"],["정비"],["수련"],["보스"]]
	map.setup(road,2)
	map.selected.connect(func(node): choice=node)
	await process_frame
	assert(map.first==2 and map.scroll.visible)
	assert(map._point(2,0).y>map._point(3,0).y)
	assert(map._point(2,1).x==map._point(3,0).x)
	for stop in map.stops:
		assert(stop.visible==(stop.level in range(2,9)))
		assert(stop.disabled==(stop.level!=2))
		stop.pressed.emit()
		assert(choice==(stop.kind if stop.level==2 else ""))
		choice=""
	var wheel = InputEventMouseButton.new()
	wheel.pressed=true
	wheel.button_index=MOUSE_BUTTON_WHEEL_UP
	map._gui_input(wheel)
	assert(map.first==3)
	map.scroll.value=0
	assert(map.first==5 and map.stops.back().visible)
	map.setup(road,11)
	assert(not map.stops.back().disabled)
	map.stops.back().pressed.emit()
	assert(choice=="보스")
	map.setup(road.slice(0,4),0)
	assert(map.first==0 and not map.scroll.visible)
	var inn_route = [["선술집","수련","전투"],["인연","보물","강적","선술집"]]
	for current in range(2):
		map.setup(inn_route,current)
		await process_frame
		for stop in map.stops:
			assert(stop.position.x>=0 and stop.position.x+stop.size.x<=map.size.x)
			if stop.lane>0:
				assert(stop.position.x>map._point(stop.level,stop.lane-1).x+Map.RADIUS)
			choice=""
			stop.pressed.emit()
			assert(choice==(stop.kind if stop.level==current else ""))
			assert(stop.tooltip_text==inn_route[stop.level][stop.lane])
	await process_frame
	var trip={"life":{"ascension":10},"boons":{"danger_step":1},"health":[40,23]}
	var dangers=[["사건"],["사건","강적","정비"]]
	map.setup(dangers,1,trip)
	assert(map.stops[0].tooltip_text=="사건" and map.stops[3].tooltip_text=="정비")
	assert("체력 −5" in map.stops[1].tooltip_text and "최소 1" in map.stops[1].tooltip_text)
	assert("방어 4" in map.stops[2].tooltip_text)
	map.stops[1].pressed.emit()
	assert(choice=="사건")
	trip.life.ascension=8
	trip.boons.haki={1:["패왕색"]}
	map.setup(dangers,1,trip)
	assert(map.stops[1].tooltip_text=="사건" and "방어 2" in map.stops[2].tooltip_text)
	trip.health[1]=0
	map.setup(dangers,1,trip)
	assert("방어 4" in map.stops[2].tooltip_text)
	trip.life.ascension=7
	map.setup(dangers,1,trip)
	assert(map.stops[2].tooltip_text.begins_with("강적") and "젖음" in map.stops[2].tooltip_text and "방어" not in map.stops[2].tooltip_text)
	trip.chapter=2
	trip.boons.route_log=[[1,0,"사건"],[2,0,"전투"],[2,1,"상점"]]
	map.setup(road,2,trip)
	await process_frame
	assert(map.first==1 and map.visited=={0:0,1:1})
	assert(map.stops[3].chosen and "방문 완료" in map.stops[3].tooltip_text)
	assert(not map.stops[2].chosen and map.stops[3].disabled)
	map.stops[5].grab_focus()
	await process_frame
	assert(map.preview==1)
	map.scroll.value=0
	assert(map.preview==-1 and map.recenter.visible)
	map.recenter.pressed.emit()
	assert(map.first==1 and not map.recenter.visible and map.stops[4].has_focus())
	map.setup(road,0)
	assert(map.visited.is_empty() and not map.stops[3].chosen)
	print("PASS route map geometry, visibility, click gating, scrolling, reuse, inn rows and ascension hints")
	quit()
