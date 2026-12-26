extends SceneTree

const Combat=preload("res://combat.gd")

func battle():
	var c=Combat.new()
	c.actor=0
	c.enemy=60
	c.energy=1
	c.hands=[["불면","빚 독촉","심해의 낙인","강타"],[],["정리"]]
	c.piles=[["베기"],[],[]]
	c.discard=[[],[],[]]
	c.discounts=[1,3]
	c.retained=[1,3]
	return c

func _initialize():
	seed(743)
	var c=battle()
	c.echoes.powers={"검은 계약":-1}
	assert(c.can_play_at(2,0) and c.price(2,0)==1)
	var options=c.choice_options(2,0)
	assert(options.map(func(row): return row[0])==[1,3])
	var before=var_to_bytes([c.hands,c.piles,c.discard,c.ashes,c.energy,c.enemy,c.echoes,c.discounts,c.retained])
	for slot in [0,2,4,-2]:
		c.play(2,0,slot)
	assert(c.preview_damage(2,"정리")==3)
	assert(before==var_to_bytes([c.hands,c.piles,c.discard,c.ashes,c.energy,c.enemy,c.echoes,c.discounts,c.retained]))
	c.play(2,0,1)
	assert(c.energy==0 and c.enemy==57 and c.echoes.contract_count==1)
	assert(c.hands==[["불면","심해의 낙인","강타","베기"],[],[]])
	assert(c.ashes==["빚 독촉"] and c.discard==[[],[],["정리"]])
	assert(c.discounts==[2] and c.retained==[2])
	c=battle()
	assert(c.preview_damage(2,"정리")==0)
	c.play(2,0,3)
	assert(c.ashes==["강타"] and c.hands[0]==["불면","빚 독촉","심해의 낙인","베기"])
	assert(c.enemy==60 and c.energy==0 and c.discard[2]==["정리"])
	assert(c.discounts==[1] and c.retained==[1])
	for blocked in [[],["불면"],["심해의 낙인"],["불면","심해의 낙인"]]:
		c=battle()
		c.hands[0]=blocked.duplicate()
		c.discounts=[]
		c.retained=[]
		assert(c.choice_options(2,0).is_empty() and not c.can_play_at(2,0))
		c.play(2,0)
		assert(c.energy==1 and c.ashes.is_empty() and c.hands[0]==blocked and c.hands[2]==["정리"])
	print("PASS cleanup targets, slot shifts, exhaust, replacement draw and contract preview")
	quit()
