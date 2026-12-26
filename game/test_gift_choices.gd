extends SceneTree
const Life=preload("res://childhood.gd")
const Trip=preload("res://voyage.gd")
const Opening=preload("res://opening_traits.gd")
const Forecast=preload("res://forecast.gd")

func _initialize():
	var l=Life.new()
	for i in range(3): l.choose(0)
	l.gift="고양이 눈"
	l.talent=32
	var t=Trip.new(l)
	var c=t.fight()
	c.piles[c.actor]=["베기","강타","버티기"]
	Opening.sort_pick(c,2)
	Opening.sort_pick(c,1)
	assert(c.piles[c.actor]==["버티기","강타","베기"])
	assert(Opening.sortable(c)==0 and Opening.available(c))
	Opening.choose(c,0)
	assert(c.hands[c.actor][0]=="베기")
	l.gift="도금 단추"
	l.talent=73
	t=Trip.new(l)
	t.page="growth"
	t.advance(true)
	t.road[0]=["상점"]
	t.enter("상점")
	var card=t.shop_cards()[0]
	t.buy_card(card)
	assert(t.gold==0 and card in t.reserve[2])
	assert(Trip.Market.price(t,20,"card")==20)
	l.gift="낡은 나침반"
	t.road[1]=["사건"]
	assert(t.data.adventures[t.events.back()][1] in Forecast.lines(t))
	t.enter("사건")
	t.resolve(false)
	assert(Forecast.lines(t).is_empty())
	print("PASS gift sorting, free card, first event")
	quit()
