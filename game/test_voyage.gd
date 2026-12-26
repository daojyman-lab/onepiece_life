extends SceneTree
const Life = preload("res://childhood.gd")
const Voyage = preload("res://voyage.gd")
const Combat = preload("res://combat.gd")

func _initialize():
	seed(110)
	var wins = 0
	var links = 0
	for run in range(100):
		var life = Life.new()
		for j in range(3): life.choose(randi()%3)
		var t = Voyage.new(life)
		for step in range(200):
			match t.page:
				"fight":
					var c = t.fight()
					while not c.finished():
						for attacks in [true,false]:
							for k in [c.actor,2]:
								for i in range(c.hands[k].size()-1,-1,-1):
									if (Combat.CARDS[c.hands[k][i]][1]>0)==attacks:
										c.play(k,i)
						c.end_turn()
						assert(c.turn<100)
					if c.hp[0]==0: break
					t.victory(c)
				"growth":
					t.advance(true)
					assert(t.road.size()==12 and t.road[11]==["보스"])
				"map":
					var choices = t.road[t.step]
					t.enter(choices.front() if "인연" in choices else choices.pick_random())
				"reward":
					if t.offers.is_empty(): t.resolve(false)
					else:
						t.selected = randi()%t.offers.size()
						var offer=t.offers[t.selected]
						preload("res://test_reward_policy.gd").take(t)
						assert(t.decks[offer[0]][1]==offer[1])
				"visit":
					if t.port=="정비":
						t.service("휴식")
						if t.page=="visit": t.service("수련")
						assert(t.page=="map")
						continue
					if t.port=="인연":
						links+=1
						var m = t.links[t.step]
						assert(life.data.reunions[m.id][2][m.branch].size()>=2)
					t.resolve(Voyage.Reunions.allowed(t,true) if t.port=="인연" else t.gold>=30 or t.port not in ["사건","상점"])
				"ending":
					assert(t.chapter==5 and t.step==11)
					wins+=1
					break
			assert(step<199)
	assert(wins>0 and links>0)
	print("PASS 100 voyages, endings ",wins,", memories ",links)
	quit()
