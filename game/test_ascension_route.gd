extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")

func _initialize():
	seed(319)
	for tier in range(11):
		var l=Life.new()
		l.begin(0)
		for i in range(3): l.choose(0)
		l.gift=""
		l.background=1
		l.talent=0
		l.ascension=tier
		var t=Voyage.new(l)
		var c=t.fight()
		assert(c.echoes.ascension==tier and c.hp[0]==t.maximum[0]-(5 if tier>=7 else 0))
		assert(t.rest_amount()==(19 if tier>=4 else 24))
		for kind in ["card","training","relic"]:
			assert(Voyage.Market.price(t,30,kind)==(33 if tier>=5 else 30))
		for chapter in range(2,6):
			t.page="growth"
			t.advance(false)
			assert(t.health[0]==t.maximum[0])
			assert(t.road.filter(func(row): return "강적" in row).size()==(4 if tier>=1 else 3))
			assert(t.road.filter(func(row): return "사건" in row).size()==(5 if tier>=10 else 4))
			assert(t.boons.has("danger_step")==(tier==10))
			for i in range(t.road.size()):
				if "사건" not in t.road[i]: continue
				var dangerous=i==t.boons.get("danger_step",-1)
				if dangerous:
					assert(t.road[i].any(func(n): return n in ["수련","정비","보물"]))
				t.step=i
				t.health[0]=4 if chapter==5 else 11
				var hp=t.health[0]
				assert(not t.events.is_empty())
				assert(t.events.back() not in t.boons.get("visited_events",[]))
				t.enter("사건")
				t.enter("사건")
				assert(t.health[0]==(maxi(1,hp-5) if dangerous else hp))
				t.resolve(false)
				assert(t.page=="map")
		assert(t.boons.visited_events.size()==(20 if tier==10 else 16))
	print("PASS ascension 0-10 cumulative voyage rules, captain HP and event availability")
	quit()
