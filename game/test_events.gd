extends SceneTree
const Voyage=preload("res://voyage.gd")
const Life=preload("res://childhood.gd")

func _initialize():
	var l=Life.new()
	for i in range(3): l.choose(i)
	l.ascension=10
	for first in [true,false]:
		var t=Voyage.new(l)
		for chapter in range(2,6):
			t.page="growth"
			t.advance(true)
			t.events=range((chapter-2)*6,(chapter-1)*6)
			for i in range(6):
				t.road[i]=["사건"]
				t.road[i+1]=["상점"]
				t.gold=10
				t.health[0]=1
				t.boons.erase("coupon")
				var id=t.events.back()
				assert(id not in t.boons.get("visited_events",[]))
				var code=t.data.adventures[id][4 if first else 5]
				var old=t.boons.duplicate(true)
				var preview=Voyage.Events.preview(t)
				t.enter("사건")
				assert(Voyage.Events.effect(t,first) in preview)
				var weapons=t.items.bag.size()
				t.resolve(first)
				assert(t.page=="map" and id in t.boons.visited_events)
				assert(t.gold==(0 if first else (20 if code=="cash" else 10)))
				match code:
					"max": assert(t.health[0]==3)
					"heal": assert(t.health[0]==17)
					"heal_small": assert(t.health[0]==7)
					"guard","guard_small": assert(t.boons.guard==old.get("guard",0)+(2 if code=="guard" else 1))
					"draw","draw2": assert(t.boons.draw==old.get("draw",0)+(2 if code=="draw2" else 1))
					"reroll": assert(t.boons.reroll==old.get("reroll",0)+1)
					"coupon": assert(t.boons.coupon==1)
					"weapon": assert(t.items.bag.size()==weapons+1 and t.found in t.items.bag and t.found in t.history.back())
					"cash": pass
					_: assert(false)
		assert(t.events.is_empty() and t.boons.visited_events.size()==24)
	l.talent=70
	var t=Voyage.new(l)
	t.page="growth"
	t.advance(true)
	t.events=[21,20]
	t.gold=9
	t.road[0]=["사건"]
	t.enter("사건")
	seed(771)
	var expected=randi()
	seed(771)
	assert("미보유 무기" in Voyage.Events.preview(t))
	t.resolve(true)
	assert(randi()==expected and t.page=="visit" and t.items.bag.is_empty() and t.gold==9)
	var cap=t.maximum[0]
	t.gold=20
	t.resolve(true)
	assert(t.maximum[0]==cap+2 and t.found==t.items.bag.back())
	t.road[1]=["사건"]
	t.enter("사건")
	t.resolve(true)
	assert(t.items.bag.size()==2 and t.maximum[0]==cap+2)
	t.items={"gear":["",""],"bag":Voyage.Armory.WEAPONS.keys()}
	var missing=t.items.bag.pop_back()
	t.items.bag.append("귀향검")
	t.events=[20]
	t.gold=10
	assert(Voyage.Events.reward(t,true)=="weapon")
	assert(Voyage.Armory.discover(t.items)==missing)
	assert(t.items.bag.size()==31)
	for i in range(4):
		t.events=[20+i]
		t.road[t.step]=["사건"]
		t.enter("사건")
		t.gold=10
		var first=i<2
		var old=t.boons.get("draw",0)
		assert("개인 +2장" in Voyage.Events.effect(t,first))
		assert("무기" not in Voyage.Events.effect(t,not first))
		t.resolve(first)
		assert(t.boons.draw==old+2 and t.found=="" and Voyage.Armory.valid(t.items))
	var fresh=Life.new()
	for i in range(3): fresh.choose(i)
	check_extra(fresh)
	check_specialists()
	print("PASS 166 event outcomes, weapon discovery, one-time talent and exhausted armory")
	quit()

func check_extra(l):
	var titles=[]
	var all=Voyage.new(l).data.adventures
	assert(all.size()==83)
	for event in all:
		assert(event.size()==6 and event[0] not in titles)
		titles.append(event[0])
	for id in range(24,all.size()):
		for first in [true,false]:
			var t=Voyage.new(l)
			t.page="growth"
			t.advance(true)
			t.road[0]=["사건"]
			t.road[1]=["사건"]
			t.road[2]=["상점"]
			t.events=[0,id]
			t.gold=10
			t.health[0]=2
			t.health[1]=1
			var caps=t.maximum.duplicate()
			var code=Voyage.Events.reward(t,first)
			var preview=Voyage.Events.preview(t)
			t.enter("사건")
			assert(Voyage.Events.effect(t,first) in preview)
			t.resolve(first)
			assert(t.page=="map" and t.boons.visited_events==[id] and t.events==[0])
			if code in Voyage.Events.LESSONS:
				var card:String=Voyage.Events.LESSONS[code]
				assert(t.gold==0 and t.reserve[2].count(card)==1 and card in preview)
				var store=preload("res://checkpoint.gd").new()
				var loaded=store.decode({"version":1,"origin":store.fields(l),"trip":store.fields(t)})
				assert(loaded.size()==3 and card in loaded[1].reserve[2],card)
				t.events=[id]
				assert(Voyage.Events.reward(t,true)=="draw2")
				t.reserve[2].erase(card)
				t.decks[2][0]=card
				assert(Voyage.Events.reward(t,true)=="draw2")
			match code:
				"heal": assert(t.health[0]==18 and t.health[1]==17)
				"heal_small": assert(t.health[0]==8 and t.health[1]==7)
				"cash": assert(t.gold==20)
				"draw2": assert(t.boons.draw==2)
				"guard": assert(t.boons.guard==2)
				"draw": assert(t.boons.draw==1)
				"guard_small": assert(t.boons.guard==1)
				"reroll": assert(t.boons.reroll==1)
				"supply": assert(t.health[0]==10 and t.health[1]==9 and t.boons.draw==1)
				"invest":
					assert(t.gold==0 and t.boons.investment==30)
					assert("회수할 투자금   30만 베리" in " ".join(preload("res://forecast.gd").lines(t)))
					var save=preload("res://checkpoint.gd").new()
					var snap={"version":1,"origin":save.fields(l),"trip":save.fields(t)}
					var restored=save.decode(snap)
					assert(restored.size()==3)
					t=restored[1]
					t.page="growth"
					t.advance(true)
					assert(t.gold==30 and not t.boons.has("investment"))
					t.chapter=5
					t.events=[id]
					assert(Voyage.Events.reward(t,true)=="payout")
					assert(Voyage.Events.resolve(t,true) and t.gold==40)
					snap.trip.boons.investment=-30
					assert(save.decode(snap).is_empty())
				"salvage": assert(t.gold==5 and t.found in t.items.bag)
				"shelter": assert(t.health[0]==10 and t.boons.guard==1)
				"drill": assert(t.boons.draw==1 and t.boons.reroll==1)
				"chart":
					assert(t.boons.scout==2 and t.boons.draw==1)
					t.events=[id]
					t.road=[["수련"],["수련"],["사건"]]
					assert(Voyage.Events.reward(t,true)=="draw2")
				"feast": assert(t.maximum[1]==caps[1]+1 and t.health[0]==3 and t.health[1]==2)
				"aid": assert(t.health[1]==mini(caps[1],21) and t.health[0]==2 and t.gold==5)

func check_specialists():
	var store=preload("res://checkpoint.gd").new()
	for role in range(7):
		var l=Life.new()
		for i in range(3): l.choose(i)
		l.choose_mentor(6)
		l.choose_friend((role+1)%4)
		l.promise(false)
		var t=Voyage.new(l)
		t.page="growth"
		t.advance(true)
		var id=62+role
		t.events=[id]
		t.gold=5
		assert(Voyage.Events.fee(t)==10 and Voyage.Events.outcome(t,true).is_empty())
		t.road[0]=["선술집"]
		t.road[1]=["사건"]
		t.enter("선술집")
		t.candidates=[role]
		t.choose_recruit(role)
		t.sign_on()
		t.enter("사건")
		t.gold=5
		assert(Voyage.Events.fee(t)==5)
		assert(t.JOBS[role] in Voyage.Events.effect(t,true))
		assert(Voyage.Events.outcome(t,true).gold==0)
		t.resolve(true)
		assert(t.page=="map" and t.gold==0 and t.boons.event_choices[id]==1)
		var loaded=store.decode({"version":1,"origin":store.fields(l),"trip":store.fields(t)})
		assert(loaded.size()==3 and loaded[1].boons.event_choices[id]==1,str(role))
