extends SceneTree
const Combat=preload("res://combat.gd")

func battle(id,cards):
	var c=Combat.new()
	c.actor=0
	c.talent=id
	c.hands=[cards,[],[]]
	c.piles[0]=Combat.START[0].duplicate()
	return c

func _init():
	var c=battle(2,["호위","호위"])
	c.target=1
	c.play(0,0)
	c.play(0,0)
	assert(c.block[1]==17)
	c.end_turn()
	assert(not c.echoes.has("talent_cover"))
	for row in [[4,"베기"],[24,"전투 준비"]]:
		c=battle(row[0],[row[1],row[1]])
		c.energy=0
		assert(c.price(0,0)==0 and c.can_play_at(0,0))
		if row[0]==4: assert(c.preview_damage(0,row[1])==6)
		c.play(0,0)
		assert(c.price(0,0)==1 and not c.can_play_at(0,0))
	c=battle(23,["버티기","흘리기"])
	c.play(0,0)
	c.play(0,0)
	c.chapter=5
	c.end_turn()
	assert(c.hp[0]==42)
	c=battle(25,["납도","베기","납도","강타"])
	c.play(0,0,0)
	assert(c.energy==3)
	c.play(0,0,1)
	c.play(0,0,1)
	assert(c.energy==4 and c.used==2)
	c=battle(26,["베기","버티기","물통"])
	for i in range(3): c.play(0,0)
	assert(c.hands[0].size()==1)
	c=battle(27,["속공","속공"])
	c.play(0,0)
	c.play(0,0)
	assert(c.hands[0].size()==3)
	c=battle(30,["각오"])
	c.hp[0]=15
	c.play(0,0)
	assert(c.hands[0].size()==2)
	c=battle(30,[])
	c.hp=[17,0]
	c.end_turn()
	assert(c.hp[0]==10 and c.hands[0].size()==6)
	c.end_turn()
	assert(c.hands[0].size()==4)
	c=battle(62,["붕대"])
	c.hp[1]=20
	c.play(0,0)
	assert(c.hp[1]==22)
	c=battle(94,["버티기"])
	c.hands[2]=["공동 방어"]
	c.play(0,0)
	c.play(2,0)
	assert(c.block==[7,3])
	print("PASS 10 card talents")
	quit()
