extends SceneTree
const History=preload("res://route_history.gd")
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")

func _initialize():
	seed(6307)
	var life=Life.new()
	for i in range(3): life.choose(i)
	var trip=Voyage.new(life)
	trip.page="growth"
	trip.advance(true)
	trip.enter("선술집")
	assert(History.visited(trip,trip.road,trip.step).is_empty())
	trip.finish_port()
	assert(History.visited(trip,trip.road,trip.step)=={0:2})
	var store=Save.new()
	var state={"version":Save.VERSION,"origin":store.fields(life),"trip":store.fields(trip)}
	var restored=store.decode(bytes_to_var(var_to_bytes(state)))
	assert(restored.size()==3)
	var loaded=restored[1]
	assert(History.visited(loaded,loaded.road,loaded.step)=={0:2})
	loaded.page="growth"
	loaded.advance(true)
	assert(History.visited(loaded,loaded.road,1).is_empty())

	var road=[["전투","사건"],["보물"],null,["보스"]]
	for invalid in [null,{},42,{"boons":{"route_log":[[2,0,"전투"]]}},{"chapter":2},{"chapter":2,"boons":null},{"chapter":2,"boons":{}},{"chapter":2,"boons":{"route_log":"?"}}]:
		assert(History.visited(invalid,road,2).is_empty())
	var mock={"chapter":2,"boons":{"route_log":[null,{},[2,0],[2,0,"사건",0],[2,0,"사건"],[3,0,"전투"],[2,-1,"보스"],[2,7,"보스"],[2,1,"상점"],[2,"1","보물"],[2,1,1],[2,2,"사건"],[2,3,"보스"]]}}
	var old=var_to_bytes([mock,road])
	assert(History.visited(mock,road,-1).is_empty())
	assert(History.visited(mock,road,3)=={0:1})
	assert(History.visited(mock,road,10)=={0:1,3:0})
	assert(old==var_to_bytes([mock,road]))
	print("PASS route history, chapter isolation, reload, malformed logs and immutability")
	quit()
