extends SceneTree
const Combat=preload("res://combat.gd")

func party():
	var decks=Combat.START.duplicate(true)
	for i in range(5): decks.append(Combat.ROLE_DECK[i%4])
	return Combat.new(null,[42,30,0,28,30,29,30,26],decks)

func _initialize():
	seed(400)
	var seen={}
	for i in range(100):
		var p=party()
		assert(p.living()==[0,1,3,4,5,6,7])
		var original=p.actor
		seen[original]=true
		var shared=p.hands[2].duplicate()
		p.roll()
		assert(p.actor!=original and p.actor in p.living())
		assert(p.hands[original].is_empty() and p.hands[p.actor].size()==4)
		assert(p.hands[2]==shared and shared.size()==2)
		for k in p.living():
			assert(p.hands[k].size()+p.piles[k].size()==(10 if k==0 else 8))
	assert(seen.size()==7)
	var c=party()
	c.hp[1]=0
	c.hp[3]=1
	c.boss=0
	c.turn=2
	c.target=3
	assert(c.plan()==[3,1,10] and c.plan()==[3,1,10])
	c.end_turn()
	assert(c.hp[3]==0 and c.target==0 and c.actor in c.living())
	assert(c.plan()==[2,1,3])
	c.block[5]=2
	c.end_turn()
	assert(c.hp==[39,0,0,0,27,28,27,23])
	c.turn=5
	assert(c.plan()==[5,1,10])
	c.actor=6
	c.lead=3
	c.weapon_bonus[6]=2
	c.hands[6]=["난무","긴급 수술","응급 이송"]
	c.hands[2]=["공동 방어"]
	c.energy=10
	assert(c.preview_damage(6,"난무")==11)
	c.play(6,0)
	assert(c.enemy==34)
	c.target=1
	assert(not c.can_play_at(6,0))
	c.target=2
	assert(not c.can_play_at(6,0))
	c.target=4
	c.play(6,0)
	assert(c.hp[4]==30)
	c.play(6,0)
	assert(c.block[7]==9)
	c.play(2,0)
	assert(c.block==[5,0,0,0,10,5,5,14]) # 선의가 초과 회복 5를 방어로 전환
	c=party()
	c.hp=[42,0,0,0,0,0,0,20]
	c.actor=0
	c.held[7]=["강타"]
	c.roll()
	assert(c.actor==7 and c.hands[7].front()=="강타")
	c.chapter=4
	c.turn=2
	assert(c.plan()[0]==7)
	c.turn=3
	assert(c.plan()[0]==2)
	c.end_turn()
	assert(c.hp==[25,0,0,0,0,0,0,5])
	print("PASS seven fighters, shared hand, rotation, knockout, support and weapon scaling")
	quit()
