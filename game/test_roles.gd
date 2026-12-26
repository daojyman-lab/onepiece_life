extends SceneTree
const Combat = preload("res://combat.gd")

func setup(cards):
	var c=Combat.new()
	c.actor=1
	c.hands=[[],cards,[]]
	return c

func _initialize():
	var names=["돌풍","난무","긴급 수술","삼점 사격"]
	for i in range(4):
		var deck=Combat.ROLE_DECK[i]
		assert(deck.size()==8 and deck[0]==names[i])
		for card in deck+Combat.ROLE_POOL[i]:
			assert(Combat.CARDS.has(card) and not Combat.describe(card).is_empty())
		for n in Combat.ROLE_POOL[i]: assert(n not in deck)
	var c=setup(["비구름","순풍","돌풍","번개구름"])
	c.play(1,0)
	c.play(1,0)
	assert(c.energy==3 and c.wet==2 and c.ashes==["순풍"])
	c.play(1,0)
	assert(c.weak==1 and c.plan()[2]==5)
	assert(c.preview_damage(1,"번개구름")==15)
	c.play(1,0)
	assert(c.enemy==26 and c.wet==0)
	c.end_turn()
	assert(c.weak==0 and c.hp[0]==37)
	c=setup(["난무","칼등치기"])
	c.play(1,0)
	c.play(1,0)
	assert(c.hits==4 and c.plan()[2]==5)
	c.end_turn()
	assert(c.hp[0]==37 and c.reduction==0)
	c=setup(["처방","긴급 수술","응급 봉합"])
	c.hp[0]=20
	c.play(1,0)
	c.play(1,0)
	assert(c.hp[0]==31 and c.healing_bonus==0)
	c.kind="갈증"
	c.play(1,0)
	assert(c.hp[0]==34 and c.health_cost("각오")==5)
	c=setup(["표식탄","조준 사격","권총 사격"])
	c.play(1,0)
	c.play(1,0)
	assert(c.enemy==29 and c.preview_damage(1,"권총 사격")==10)
	c.play(1,0)
	assert(c.enemy==19)
	c.end_turn()
	assert(c.mark==1)
	c.end_turn()
	assert(c.mark==0)
	c=setup(["관통탄"])
	c.armor=8
	c.play(1,0)
	assert(c.armor==8 and c.enemy==35)
	print("PASS 4 role decks, pools, weather, marks, pierce, healing and cost")
	quit()
