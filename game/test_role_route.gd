extends SceneTree

const Voyage=preload("res://voyage.gd")
const Events=Voyage.Events

func check_pool(t):
	var pool=Events.route_pool(t)
	var seen={}
	for id in pool:
		assert(not seen.has(id) and id not in t.boons.visited_events)
		seen[id]=true
	return pool

func _initialize():
	seed(814)
	var life=preload("res://childhood.gd").new()
	for i in range(3): life.choose(i)
	life.choose_mentor(6)
	life.choose_friend(1)
	life.promise(false)
	var t=Voyage.new(life)
	t.page="growth"
	t.advance(true)
	t.roles=[1]
	t.boons.visited_events=[0,5]
	var hits=0
	for i in range(200):
		seed(i)
		var pool=check_pool(t)
		assert(pool.size()==Events.ENCORE_START-2 and 63 in pool)
		if 63 in pool.slice(-3): hits+=1
	assert(hits>=70 and hits<=130,str(hits))
	t.boons.visited_events.append(Events.LESSON_START)
	for i in range(200):
		seed(i)
		var pool=check_pool(t)
		assert(Events.ENCORE_START in pool.slice(-2))
	t.boons.visited_events.append_array([63,Events.ENCORE_START])
	for i in range(200):
		seed(i)
		var pool=check_pool(t)
		assert(63 not in pool and Events.ENCORE_START not in pool)
	print("PASS role encounter in first three ",hits,"/200, encore priority and no repeats")
	quit()
