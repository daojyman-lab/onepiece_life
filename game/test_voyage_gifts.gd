extends SceneTree
const Life = preload("res://childhood.gd")
const Voyage = preload("res://voyage.gd")

func trip(gift, talent=0):
	var l=Life.new()
	l.begin(0)
	for j in range(3): l.choose(0)
	l.background=1
	l.talent=talent
	l.gift=gift
	return Voyage.new(l)

func visit(t,node):
	t.road[t.step]=[node]
	t.enter(node)

func win(t):
	var c=t.fight()
	c.enemy=0
	t.victory(c)
	if t.page=="growth": t.advance(true)
	else: t.resolve(false)

func _initialize():
	seed(182)
	var t=trip("물결 동전")
	assert(t.relics==["물결 동전"])
	win(t)
	visit(t,"전투")
	win(t)
	assert(t.gold==42)
	assert(trip("두꺼운 붕대").rest_amount()==27)
	t=trip("단단한 조개")
	assert(t.health==t.maximum and t.health[0]==48+t.life.stats["최대 체력"])
	t=trip("꽃잎 주머니")
	assert(t.health[1]==35 and t.relics.is_empty())
	win(t)
	visit(t,"선술집")
	t.choose_recruit(t.candidates[0])
	t.sign_on()
	assert(t.maximum[1]==39 and t.maximum[3]==34)
	t=trip("대금 영수증")
	assert(t.gold==150)
	win(t)
	visit(t,"상점")
	assert(t.shop_locked())
	t.acquire(t.stock[0])
	t.buy_card(t.shop_cards()[0])
	t.resolve(true)
	assert(t.gold==170 and t.page=="visit" and not t.boons.has("purchased"))
	t.resolve(false)
	visit(t,"상점")
	assert(not t.shop_locked())
	t.buy_card(t.shop_cards()[0])
	assert(t.gold==150 and t.page=="map")
	t=trip("백지 수표",66)
	win(t)
	for node in ["전투","강적","전투"]:
		assert(t.gold==200)
		visit(t,node)
		win(t)
	assert(t.gold==222)
	t=trip("너덜너덜한 깃발")
	win(t)
	t.health[0]=1
	visit(t,"선술집")
	t.choose_recruit(t.candidates[0])
	t.sign_on()
	assert(t.health[0]==6)
	for talent in [0,67]:
		t=trip("길잡이 종",talent)
		win(t)
		for i in range(2):
			visit(t,"강적")
			win(t)
			assert(t.relics.size()==i+1+(2 if talent==67 else 1))
	t=trip("금이 간 망원경")
	assert(t.relics.size()==1 and t.relics[0] in ["교대 종","비상 식량통","은빛 나침반"])
	t=trip("접이식 지도")
	win(t)
	assert(t.boons.scout==2)
	visit(t,"사건")
	t.resolve(false)
	assert(t.boons.scout==1)
	t.page="growth"
	t.advance(true)
	assert(not t.boons.has("scout"))
	print("PASS ten voyage gifts")
	quit()
