extends SceneTree
const Trial=preload("res://hidden_boss.gd")
const Voyage=preload("res://voyage.gd")
const Life=preload("res://childhood.gd")

func ending():
	var l=Life.new()
	l.begin(0)
	for i in range(3): l.choose(0)
	var t=Voyage.new(l)
	t.chapter=5
	t.port="보스"
	t.boss=t.data.routesBoss[4][0].duplicate()
	t.foe=t.boss
	t.health=[13,0]
	var c=t.fight()
	c.enemy=0
	t.victory(c)
	assert(t.page=="ending")
	return t

func _initialize():
	seed(490)
	var t=ending()
	assert(Trial.eligible(t)==[0])
	assert(not Trial.start(t,-1) and not Trial.start(t,1) and not Trial.start(t,4))
	t.relics=Voyage.Relics.CATALOG.keys().slice(0,5)
	t.journal=[[],[]]
	t.boons.visited_events=[0,1,2,3,3]
	assert(Trial.eligible(t)==[0,1,2])
	t.boons.visited_events.append(4)
	assert(Trial.eligible(t)==[0,1,2,3])
	t.chapter=4
	assert(not Trial.start(t,0))
	t.chapter=5
	t.port="강적"
	assert(not Trial.start(t,0))
	t.port="보스"
	t.page="map"
	assert(not Trial.start(t,0))
	for id in range(4):
		for outcome in ["won","lost","retired"]:
			t=ending()
			t.relics=Voyage.Relics.CATALOG.keys().slice(0,5)
			t.journal=[[],[]]
			t.boons.visited_events=[0,1,2,3,4]
			var before=[t.foe,t.health,t.gold,t.victories,t.history,t.relics,t.maximum,t.boons].duplicate(true)
			assert(Trial.start(t,id))
			assert(t.page=="fight" and t.health==t.maximum and t.foe==Trial.BOSSES[id].slice(0,3))
			assert(not Trial.start(t,id))
			var c=t.fight()
			assert(c.kind==Trial.BOSSES[id][2] and c.enemy==Trial.BOSSES[id][1])
			c.turn=7
			if outcome=="won": c.enemy=0
			if outcome=="lost": c.hp[0]=0
			assert(Trial.finish(t,c))
			assert(t.page=="ending" and t.boons.trial_result==[id,outcome=="won",7])
			assert(not Trial.finish(t,c) and Trial.eligible(t)==[] and not Trial.start(t,0))
			var boons=t.boons.duplicate(true)
			boons.erase("trial_result")
			assert([t.foe,t.health,t.gold,t.victories,t.history,t.relics,t.maximum,boons]==before)
	print("PASS 4 optional trials, unlock gates, wins, defeat, retreat and restored endings")
	quit()
