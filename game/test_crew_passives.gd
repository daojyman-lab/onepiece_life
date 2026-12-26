extends SceneTree

const Combat=preload("res://combat.gd")

func encounter(role:int):
	var c=Combat.new()
	c.crew_roles=[-1,role]
	return c

func _initialize():
	seed(772)
	var c=encounter(2)
	c.hp[0]=c.max_hp[0]-3
	c.hp[1]=c.max_hp[1]-10
	c.block=[2,4]
	c.recover([0,1],8)
	assert(c.hp==[c.max_hp[0],c.max_hp[1]-2])
	assert(c.block==[7,4])
	c.recover([0,1],5)
	assert(c.hp==c.max_hp and c.block==[12,7])
	c.hp[1]=0
	c.hp[0]-=1
	c.recover([0,1],7)
	assert(c.hp==[c.max_hp[0],0] and c.block==[12,7])

	c=encounter(4)
	c.recover([0],7)
	assert(not c.meal_used and c.meal_bonus==0)
	c.hp[1]-=3
	c.recover([0,1],9)
	assert(c.meal_used and c.meal_bonus==3)
	c.hp[0]-=6
	c.recover([0],6)
	assert(c.meal_bonus==3)
	c.start_turn()
	assert(not c.meal_used and c.meal_bonus==0)
	c.hp[0]-=5
	c.recover([0],2)
	assert(c.meal_bonus==2)

	c=encounter(0)
	var previous=c.actor
	c.block=[3,4]
	c.roll()
	assert(c.actor==1-previous)
	assert(c.block[previous]==3+previous and c.block[c.actor]==5+c.actor)
	var after=c.block.duplicate()
	c.roll()
	assert(c.actor==1-previous and c.block==after)
	c=encounter(2)
	c.roll()
	assert(c.block==[0,0])

	for role in [1,3]:
		var observed={}
		for i in range(32):
			c=encounter(role)
			c.start_turn()
			observed[c.actor]=true
			assert(c.block==[0,2 if c.actor==1 else 0])
		assert(observed.size()==2)
	print("PASS crew passives, overheal, inactive medic, first real heal, reroll and actor defense")
	quit()
