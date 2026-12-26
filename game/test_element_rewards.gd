extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")

func win(t):
	var c=t.fight()
	c.enemy=0
	t.victory(c)

func _initialize():
	seed(703)
	var early={0:["얼음 송곳","독침"],1:[],2:["물통","쇠약 가루"]}
	var late={0:["우박"],2:["독병"]}
	for job in [0,2,3]:
		late[1]=[{0:"우박",2:"독침",3:"냉각탄"}[job]]
		var seen=[[],[],[]]
		for trial in range(24):
			var life=Life.new()
			life.begin(0)
			for i in range(3): life.choose(0)
			assert(life.choose_mentor(6))
			assert(life.choose_friend(job))
			assert(life.promise(false))
			life.talent=0
			var t=Voyage.new(life)
			win(t)
			for chapter in [2,3]:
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
						assert(card not in t.reserve[k] and card not in t.decks[k])
						if chapter==2: assert(card not in late[k])
						if card in (early[k] if chapter==2 else late[k]):
							seen[k].append(card)
					t.selected=trial%t.offers.size()
					preload("res://test_reward_policy.gd").take(t)
				t.step=t.road.size()-1
				t.enter("보스")
				win(t)
		for k in range(3):
			for card in early[k]+late[k]:
				assert(card in seen[k],card)
	print("PASS elemental rewards across 72 voyages, chapters 2-3")
	quit()
