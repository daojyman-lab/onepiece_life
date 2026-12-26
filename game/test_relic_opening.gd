extends SceneTree
const Opening=preload("res://relic_opening.gd")
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")

func _initialize():
	Opening.apply({"relics":[]},{})
	seed(402)
	var life=Life.new()
	for i in range(3): life.choose(0)
	var t=Voyage.new(life)
	for name in Opening.CATALOG:
		assert(Voyage.Relics.grant(t,name))
	t.relics.append_array(["비상 식량통","경비대 배지","은빛 나침반"])
	t.health[0]=floori(t.maximum[0]*0.5)
	t.gold=29
	var c=t.fight()
	assert(c.energy==5 and c.block==[9,5 if c.actor==1 else 3] and c.hands[2].size()==4)
	assert(c.weak==0)
	c.enemy=0
	t.victory(c)
	t.advance(true)
	t.gold=30
	t.road[t.step]=["강적"]
	t.enter("강적")
	var actors={}
	for i in range(30):
		c=t.fight()
		actors[c.actor]=true
		assert(c.energy==4 and c.block==[3,5 if c.actor==1 else 3] and c.hands[2].size()==3)
		assert(c.hands[c.actor].size()==(4 if c.actor==0 else 5))
		assert(c.weak==1 and c.plan()[2]==3)
		c.end_turn()
		assert(c.weak==0 and c.energy==3 and c.hands[c.actor].size()==4)
	assert(actors.size()==2)
	c.enemy=0
	t.victory(c)
	t.resolve(false)
	t.road[t.step]=["선술집"]
	t.enter("선술집")
	t.choose_recruit(t.candidates[0])
	t.sign_on()
	assert(t.crew().size()==3)
	t.road[t.step]=["전투"]
	t.enter("전투")
	t.relics.clear()
	seed(420)
	var before=t.fight().block
	seed(420)
	t.relics=["삼색 신호기"]
	c=t.fight()
	assert(c.block[2]==0)
	for k in t.crew(): assert(c.block[k]==before[k]+2)
	t.health[3]=0
	c=t.fight()
	assert(c.block==[0,2 if c.actor==1 else 0,0,0])
	t.port="보스"
	t.foe=t.boss
	t.relics=["결전의 북"]
	c=t.fight()
	assert(c.energy==4)
	print("PASS 6 conditional opening relics, normal, elite, boss, stack and crew thresholds")
	quit()
