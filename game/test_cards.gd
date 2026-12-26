extends SceneTree
const Combat = preload("res://combat.gd")
const Voyage = preload("res://voyage.gd")
const Life = preload("res://childhood.gd")
func _initialize():
	var c = Combat.new()
	c.actor=0
	c.hands=[["각오","결산"],[],["빈틈 만들기","투척"]]
	c.play(0,0)
	c.play(2,0)
	c.play(2,0)
	assert(c.ashes.size()==3 and c.hands[2].size()==1 and c.energy==5)
	c.play(0,0)
	assert(c.enemy==19 and c.hp[0]==37 and c.energy==3)
	assert(not c.can_play("발도"))
	c.hp[0]=5
	assert(not c.can_play("각오"))
	c=Combat.new()
	c.actor=1
	c.hands=[[],["발도","연속 베기"],[]]
	c.play(1,0)
	c.play(1,0)
	assert(c.hits==4 and c.enemy==31)
	var life=Life.new()
	for i in range(3): life.choose(0)
	var t=Voyage.new(life)
	t.advance(true)
	assert(t.chapter==1)
	t.page="growth"
	t.advance(true)
	t.enter("전투")
	c=t.fight()
	c.enemy=0
	t.victory(c)
	assert(t.offers.size()==3)
	t.selected=1
	var card=t.offers[1][1]
	t.equip(0)
	assert(t.page=="reward")
	var old=t.decks[1][1]
	t.equip(1)
	assert(t.decks[1][1]==card and t.reserve[1]==[old])
	t.equip(2)
	assert(t.step==1)
	c=t.fight()
	assert(card in c.hands[1] or card in c.piles[1])
	t.page="inventory"
	t.inventory_owner=1
	t.bag_slot=0
	t.exchange(0)
	assert(t.bag_slot==0)
	t.exchange(1)
	assert(t.reserve[1]==[card] and t.decks[1][1]==old)
	assert(t.decks==Combat.START)
	var initial=t.strength
	t.page="map"
	for j in range(2):
		t.road[t.step]=["강적"]
		t.enter("강적")
		c=t.fight()
		c.enemy=0
		t.victory(c)
		assert(t.strength==initial+1)
		t.resolve(false)
	print("PASS card combos, loot, fixed slots, deck isolation and exchange")
	quit()
