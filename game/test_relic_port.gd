extends SceneTree

const Voyage=preload("res://voyage.gd")
const Life=preload("res://childhood.gd")
const Port=preload("res://relic_port.gd")

func visit(node:String,owned:bool=true):
	var t=Voyage.new(Life.new())
	t.chapter=2
	t.page="map"
	t.road=[[node],["보스"]]
	if owned:
		for key in Port.CATALOG: assert(t.Relics.grant(t,key))
	t.enter(node)
	assert(t.page=="visit")
	return t

func _initialize():
	seed(473)
	for amount in [19,20]:
		var shop=visit("상점")
		shop.gold=amount
		shop.resolve(true)
		assert(shop.page=="visit" and shop.gold==amount)
		shop.resolve(false)
		shop.resolve(false)
		assert(shop.gold==(27 if amount==19 else 20))
	var rest=visit("정비")
	rest.service("휴식")
	assert(not rest.boons.has("reroll"))
	var training=visit("정비")
	training.boons.reroll=1
	assert(training.Relics.grant(training,"교대 종"))
	training.service("수련")
	assert(training.boons.reroll==1 and training.page=="visit")
	training.service("휴식")
	assert(training.boons.reroll==2 and training.page=="map")
	for owned in [false,true]:
		var event=visit("사건",owned)
		event.events=[0]
		event.gold=0
		event.boons.draw=1
		event.resolve(true)
		assert(event.page=="visit" and event.boons.draw==1)
		event.resolve(false)
		assert(event.page=="map" and event.boons.draw==1+int(owned))
		Port.apply(event)
		assert(event.boons.draw==1+int(owned))
	for hire in [true,false]:
		var inn=visit("선술집")
		inn.health=[10,28]
		inn.choose_recruit(inn.candidates[0])
		if hire:
			inn.sign_on()
			assert(inn.health==[18,30,0,inn.maximum[3]])
		else:
			inn.resolve(false)
			assert(inn.health==[10,28])
	for hp in [21,22]:
		var treasure=visit("보물")
		treasure.maximum[0]=43
		treasure.health=[hp,26]
		treasure.resolve(true)
		assert(treasure.health==([31,30] if hp==21 else [22,26]))
	print("PASS 5 visit relics, purchase failure, service timing, skip and HP boundaries")
	quit()
