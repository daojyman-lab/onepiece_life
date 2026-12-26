extends SceneTree

const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")

func visit(t,node):
	t.road[t.step]=[node]
	t.enter(node)

func _initialize():
	seed(479)
	var life=Life.new()
	life.begin(0)
	for i in range(3): life.choose(0)
	life.gift="대금 영수증"
	life.talent=71
	var t=Voyage.new(life)
	assert(t.pact_card()=="")
	for chapter in [2,3,4,5]:
		t.page="growth"
		t.advance(true)
		visit(t,"보물")
		if chapter==5:
			assert(t.pact_card()=="")
			break
		var card=["빚 독촉","불면","심해의 낙인"][chapter-2]
		assert(t.pact_card()==card and t.pact_card()==card)
		var gold=t.gold
		var power=t.strength
		t.health[0]-=9
		var cap=t.maximum[0]
		t.take_pact()
		t.take_pact()
		assert(t.page=="map" and t.decks[0].count(card)==1 and t.stock.is_empty())
		assert(t.gold==gold+(70 if chapter==2 else 0))
		assert(t.strength==power+(2 if chapter==4 else 0))
		assert(t.maximum[0]==cap+(6 if chapter==3 else 0) and t.health[0]==t.maximum[0]-9)
		var slot=t.decks[0].find(card)
		t.page="inventory"
		t.reserve[0]=["속공"]
		t.bag_slot=0
		t.exchange(slot)
		t.page="reward"
		t.offers=[[0,"속공"]]
		t.selected=0
		t.equip(slot)
		assert(t.decks[0][slot]==card and t.reserve[0]==["속공"])
		t.finish_port()
		visit(t,"상점")
		if chapter==2:
			t.remove_curse(card)
			assert(t.page=="visit" and t.gold==gold+70)
			t.resolve(false)
			visit(t,"상점")
		if chapter==3: life.talent=73
		var price=27 if chapter==2 else 30
		t.gold=price-1
		t.remove_curse(card)
		assert(t.page=="visit" and card in t.decks[0])
		t.gold=price
		t.remove_curse("베기")
		t.remove_curse(card)
		if chapter==4:
			assert(t.page=="visit" and card in t.decks[0] and t.gold==price)
			t.resolve(false)
		else:
			assert(t.page=="map" and card not in t.decks[0] and t.boons.has("purchased"))
			assert(t.gold==(2 if chapter==3 else 0))
		visit(t,"보물")
		assert(t.pact_card()=="")
	print("PASS treasure pacts, transfer guards and shop curse removal")
	quit()
