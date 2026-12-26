extends SceneTree
const V=preload("res://voyage.gd")
const E=V.Events
const Save=preload("res://checkpoint.gd")

func _initialize():
	seed(814)
	for paid in [true,false]:
		for i in range(7):
			var l=preload("res://childhood.gd").new()
			for k in range(3): l.choose(k)
			l.choose_mentor(6)
			l.choose_friend(1)
			l.promise(false)
			var t=V.new(l)
			t.page="growth"
			t.advance(true)
			assert(t.events.all(func(id): return id<E.ENCORE_START))
			t.events=[E.LESSON_START+i]
			t.road[0]=["사건"]
			t.gold=10
			t.enter("사건")
			t.resolve(paid)
			t.page="growth"
			t.advance(true)
			var id=E.ENCORE_START+i
			assert(id in t.events.slice(-2))
			if t.events.back()!=id: t.events.pop_back()
			t.road[0]=["사건"]
			t.enter("사건")
			t.gold=5
			var save=Save.new()
			var loaded=save.decode({"version":1,"origin":save.fields(l),"trip":save.fields(t)})
			assert(loaded.size()==3)
			t=loaded[1]
			assert(E.fee(t)==(5 if paid else 10))
			assert(("수강생 할인" in E.effect(t,true))==paid)
			t.resolve(true)
			if not paid:
				assert(t.page=="visit" and t.gold==5)
				t.resolve(false)
			assert(t.page=="map" and id in t.boons.visited_events)
			assert(id not in E.route_pool(t))
	print("PASS seven encore routes, both choices, saved prices and no repeats")
	quit()
