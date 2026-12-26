extends SceneTree
const Combat=preload("res://combat.gd")

func _initialize():
	for card in Combat.CURSES:
		assert(Combat.category_of(card)=="저주")
		assert(Combat.CURSES[card]==(card in ["빚 독촉","불면"]))
		var b=Combat.new()
		b.hands[b.actor]=[card]
		b.discounts=[0]
		assert(not b.can_play(card) and not b.can_play_at(b.actor,0))
		b.play(b.actor,0)
		assert(b.used==0 and b.energy==3 and b.hands[b.actor]==[card])
	var c=Combat.new(null,[],[["불면","베기"],["불면","베기"],[]])
	assert(c.energy==2)
	c.roll()
	assert("불면" in c.hands[c.actor] and c.energy==2)
	c.end_turn()
	assert(c.energy==2)
	c=Combat.new(null,[42,0],[["불면","불면","불면","불면"],[],[]])
	assert(c.energy==0)
	c=Combat.new()
	c.actor=1
	c.hands=[[],["빚 독촉","심해의 낙인"],[]]
	c.end_turn()
	assert(c.hp==[35,28])
	c.actor=1
	c.hp[1]=2
	c.hands[1]=["빚 독촉"]
	c.echoes.frozen=1
	c.end_turn()
	assert(c.hp[1]==1)
	c=Combat.new()
	c.actor=0
	c.hands=[["빚 독촉"],[],["작전 지시"]]
	c.play(2,0,0)
	assert("빚 독촉" in c.discard[0])
	c.end_turn()
	assert(c.hp[0]==35)
	print("PASS 4 curses, hand checks, reroll, discard and floors")
	quit()
