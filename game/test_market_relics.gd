extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Market=preload("res://market.gd")
const Relics=preload("res://relics.gd")

func _initialize():
	seed(718)
	var l=Life.new()
	l.begin(0)
	for i in range(3): l.choose(0)
	l.talent=0
	l.background=1
	l.gift=""
	var t=Voyage.new(l)
	t.page="growth"
	t.advance(true)
	assert(Relics.grant(t,"수집가의 안경"))
	assert(Relics.grant(t,"새벽 장터 표찰"))
	assert(Market.price(t,50,"relic")==50)
	assert(Relics.grant(t,"단골 도장"))
	assert(Market.price(t,50,"relic")==43)
	assert(Market.price(t,20,"card")==16)
	assert(t.fruit_price()==90)
	t.road[0]=["상점"]
	t.enter("상점")
	t.gold=16
	t.buy_card(t.shop_cards()[0])
	assert(t.gold==0 and t.page=="map")
	assert(Market.price(t,20,"card")==20 and t.fruit_price()==81)
	assert(Market.price(t,30,"training")==27)
	t.page="growth"
	t.advance(false)
	assert(t.fruit_price()==90 and Market.price(t,20,"card")==16)
	l.talent=64
	l.background=9
	l.ascension=5
	t.boons.coupon=true
	assert(Market.price(t,20,"card")==12)
	t.boons.erase("shop_seen")
	assert(Market.price(t,20,"card")==10)
	for key in ["두꺼운 붕대","구급 호루라기","공동 침낭","비상 건빵"]:
		assert(Relics.grant(t,key))
	t.health[0]=16
	t.gold=30
	assert(Market.rest_bonus(t)==3)
	t.health[0]=15
	assert(Market.rest_bonus(t)==9)
	t.gold=29
	assert(Market.rest_bonus(t)==14)
	for i in range(2):
		t.road[t.step]=["선술집"]
		t.enter("선술집")
		t.choose_recruit(t.candidates[0])
		t.sign_on()
		assert(Market.rest_bonus(t)==14+4*i)
	assert(t.rest_amount()==37)
	t.road[t.step]=["정비"]
	t.enter("정비")
	t.service("휴식")
	assert(t.health[0]==mini(t.maximum[0],52) and t.page=="map")
	print("PASS six conditional relics, threshold prices, chapter reset and rest stacking")
	quit()
