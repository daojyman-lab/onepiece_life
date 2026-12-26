extends SceneTree

const Market = preload("res://market.gd")

func _initialize():
	var t = {"life":{"background":0,"talent":65},"boons":{},"decks":[[],[],Market.COMMON.slice(0,7)],"reserve":[[],[],["엄호"]]}
	var cards = Market.offer(t)
	cards.sort()
	var expected = ["공동 방어","예비 탄환"]
	expected.sort()
	assert(cards == expected)
	t.boons.shop_seen = true
	assert(Market.offer(t).size() == 1)
	t.decks[2].append_array(expected)
	assert(Market.offer(t).is_empty())
	t.boons.clear()
	t.life.background = 9
	t.life.talent = 64
	t.boons.coupon = true
	assert(Market.price(t,20,"card") == 12)
	assert(Market.price(t,20,"training") == 20)
	t.boons.shop_seen = true
	assert(Market.price(t,20,"card") == 14)
	t.life.talent = 93
	assert(Market.price(t,20,"relic") == 20)
	t.boons.clear()
	assert(Market.price(t,20,"relic") == 15)
	t.life.talent = 71
	assert(Market.price(t,20,"training") == 18)
	t.boons.purchased = true
	assert(Market.price(t,20,"training") == 20)
	t.life.talent = 98
	assert(Market.price(t,20,"relic") == 21)
	print("PASS market")
	quit()
