extends SceneTree
const Combat=preload("res://combat.gd")

func _initialize():
	for id in range(4,7):
		assert(Combat.ROLE_DECK[id].size()==8)
		for card in Combat.ROLE_DECK[id]+Combat.ROLE_POOL[id]:
			assert(card in Combat.CARDS and Combat.describe(card)!="")
		for card in Combat.ROLE_POOL[id]:
			assert(card not in Combat.ROLE_DECK[id])
	var decks=Combat.START.duplicate(true)
	decks[1]=Combat.ROLE_DECK[4]
	decks.append(Combat.ROLE_DECK[5])
	decks.append(Combat.ROLE_DECK[6])
	var c=Combat.new(null,[30,25,0,24,28],decks)
	assert(c.block==[3,3,0,3,3])
	c.actor=1
	c.hands[1]=["배식","특제 정식","볶아치기"]
	c.piles[1]=["밑간"]
	c.play(1,0)
	c.play(1,0)
	assert(c.hp==[39,30,0,30,30] and c.meal_bonus==9 and c.serving==0)
	assert(c.preview_damage(1,"볶아치기")==15)
	c.play(1,0)
	assert(c.enemy==30 and c.meal_bonus==0)
	c=Combat.new()
	c.actor=1
	c.hands[1]=["밑간","볶아치기","야식","간식"]
	c.hp[0]=10
	c.play(1,0)
	assert(c.oil==3 and c.preview_damage(1,"볶아치기")==12)
	c.play(1,0)
	assert(c.enemy==33 and c.oil==0)
	c.play(1,0)
	c.play(1,0)
	assert(c.hp[0]==18)
	c.block[0]=50
	c.end_turn()
	assert(c.hp[0]==25 and c.supper.is_empty())
	c=Combat.new()
	c.actor=1
	c.hands[1]=["잽","연환권","마무리 일격"]
	c.play(1,0)
	assert(c.preview_damage(1,"연환권")==8)
	c.play(1,0)
	assert(c.hits==5 and c.block[1]==3)
	assert(c.preview_damage(1,"마무리 일격")==20)
	c.play(1,0)
	assert(c.enemy==15 and c.block[1]==3)
	c=Combat.new()
	c.actor=1
	c.hands[1]=["견제","호위","버팀대"]
	c.play(1,0)
	c.play(1,0)
	c.play(1,0)
	assert(c.block==[7,12])
	print("PASS cook, shipwright, fighter decks, passives and combos")
	quit()
