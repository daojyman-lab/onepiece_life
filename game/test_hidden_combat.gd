extends SceneTree
const Combat=preload("res://combat.gd")

func fight(kind):
	var c=Combat.new()
	c.chapter=5
	c.kind=kind
	c.enemy=400
	c.enemy_max=400
	c.echoes={"boss_resist":true,"phase":1}
	return c

func _initialize():
	seed(598)
	var cycles={
		"폭풍핵":[[0,3,5],[1,3,6],[2,2,9]],
		"산호성":[[0,1,14],[1,1,16],[2,1,18]],
		"검은달":[[0,1,11],[2,1,12],[2,1,20]],
		"백야":[[0,1,15],[1,1,18],[2,1,21]]
	}
	for kind in cycles:
		var c=fight(kind)
		for i in range(6):
			c.turn=i+1
			assert(c.plan()==cycles[kind][i%3] and kind in c.special_detail())
		c.turn=1
		c.echoes.phase=3
		var first=cycles[kind][0]
		assert(c.plan()==[2,first[1],first[2]+2])
		c.echoes.haki={0:["패왕색"]}
		assert(c.plan()==[2,first[1],first[2]])
		c.wet=2
		c.armor=100
		c.hands[c.actor]=["얼음 송곳"]
		c.play(c.actor,0)
		assert(c.weak==1 and not c.echoes.has("frozen") and c.armor<95)
		assert(c.plan()[2]==floori((first[2]+2)*0.75)-2)
		c=fight(kind)
		c.turn=2
		c.hp[1]=0
		assert(c.plan()[0]==(2 if kind=="검은달" else 0))
	var c=fight("폭풍핵")
	c.echoes.haki={0:["견문색"]}
	c.block[0]=6
	var hp=c.hp[0]
	c.end_turn()
	assert(c.hp[0]==hp-9)
	c=fight("산호성")
	c.end_turn()
	assert(c.armor==10)
	c.echoes.haki={0:["패왕색"]}
	c.end_turn()
	assert(c.armor==8)
	c=fight("검은달")
	c.turn=2
	c.hp[0]=3
	c.block[0]=12
	c.end_turn()
	assert(c.hp[0]==1)
	c=fight("백야")
	c.turn=3
	c.enemy=120
	c.end_turn()
	assert(c.enemy==136 and c.echoes.phase==3)
	c=fight("백야")
	c.turn=3
	c.enemy=399
	c.end_turn()
	assert(c.enemy==400)
	print("PASS four optional boss cycles, mitigation, ice conversion, phases and specials")
	quit()
