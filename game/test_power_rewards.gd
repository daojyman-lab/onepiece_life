extends SceneTree

const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")

func win(t):
	var c=t.fight()
	c.enemy=0
	t.victory(c)

func _initialize():
	seed(819)
	var unlocks=[{"칼날 춤":2,"예비 동력":2,"긴 호흡":3},{},{"뒤늦은 지원":2,"집중 포화":3,"격리":3,"화덕":3,"검은 계약":4,"잔향":4}]
	var powers=unlocks[0].keys()+unlocks[2].keys()+["조준경"]
	for job in [1,3]:
		unlocks[1]={"칼날 춤":3} if job==1 else {"조준경":3}
		var seen=[{},{},{}]
		for trial in range(36):
			var life=Life.new()
			life.begin(0)
			for i in range(3): life.choose(0)
			assert(life.choose_mentor(6) and life.choose_friend(job) and life.promise(false))
			life.talent=0
			var t=Voyage.new(life)
			win(t)
			for chapter in [2,3,4]:
				t.advance(true)
				assert(t.chapter==chapter)
				for step in range(t.road.size()):
					if "전투" not in t.road[step]: continue
					t.step=step
					t.enter("전투")
					win(t)
					for offer in t.offers:
						var k=offer[0]
						var card=offer[1]
						if card not in powers: continue
						assert(unlocks[k].has(card) and chapter>=unlocks[k][card])
						assert(card not in t.decks[k] and card not in t.reserve[k])
						if chapter==unlocks[k][card]: seen[k][card]=true
					t.selected=trial%t.offers.size()
					preload("res://test_reward_policy.gd").take(t)
				t.step=t.road.size()-1
				t.enter("보스")
				win(t)
		for k in range(3):
			for card in unlocks[k]: assert(seen[k].has(card),card)
	print("PASS power rewards across 72 voyages, chapters 2-4")
	quit()
