extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")

func trip(talent):
	var l=Life.new()
	l.begin(0)
	for i in range(3): l.choose(0)
	l.talent=talent
	l.gift=""
	var t=Voyage.new(l)
	t.page="growth"
	t.advance(true)
	return t

func visit(t,node):
	t.road[t.step]=[node]
	t.enter(node)

func _initialize():
	seed(850)
	var shops=0
	var elites=0
	for i in range(160):
		var t=trip(71)
		visit(t,"상점")
		if t.boons.has("fruit_offer"):
			shops+=1
			var id=t.boons.fruit_offer
			assert(t.fruit_price()==81 and id in t.boons.fruit_seen)
			t.decks[0]=["베기","강타","베기+","불면"]
			assert(t.fruit_slot(0)==1)
			t.gold=80
			t.eat_fruit(0)
			assert(t.page=="visit" and t.gold==80 and t.reserve[0].is_empty())
			t.gold=81
			t.eat_fruit(2)
			assert(t.gold==81 and not t.boons.has("purchased"))
			t.eat_fruit(0)
			assert(t.gold==0 and t.boons.purchased and t.page=="map")
			assert(t.decks[0]==["베기",Voyage.Combat.FRUIT_SKILLS[id],"베기+","불면"])
			assert(t.reserve[0]==["강타"] and t.fruit_slot(0)==-1)
		else: t.resolve(false)
		visit(t,"강적")
		var c=t.fight()
		c.enemy=0
		t.victory(c)
		if t.boons.has("fruit_offer"):
			elites+=1
			var id=t.boons.fruit_offer
			var gold=t.gold
			var n=t.decks[1].size()
			t.eat_fruit(1)
			assert(t.page=="map" and t.gold==gold and t.decks[1].size()==n)
			assert(t.decks[1][-1]==Voyage.Combat.FRUIT_SKILLS[id])
			assert(t.reserve[1].size()==1 and not t.boons.has("fruit_offer"))
	assert(shops>0 and elites>0)
	var t=trip(73)
	t.life.gift="대금 영수증"
	visit(t,"상점")
	assert(not t.boons.has("fruit_offer"))
	t.boons.fruit_offer="shell"
	t.gold=90
	t.eat_fruit(0)
	assert(t.gold==90 and t.page=="visit")
	t.resolve(false)
	visit(t,"상점")
	t.boons.fruit_offer="shell"
	t.decks[0]=["베기","불면"]
	t.eat_fruit(0)
	assert(t.gold==90 and t.page=="visit" and t.fruit_slot(0)==-1)
	t.decks[0]=["베기","강타+","베기+","불면"]
	assert(t.fruit_slot(0)==2)
	t.eat_fruit(0)
	assert(t.gold==2 and t.boons.fruits[0]=="shell" and t.reserve[0]==["베기+"])
	print("PASS fruit shops ",shops,", elite offers ",elites,", replacement and payment")
	quit()
