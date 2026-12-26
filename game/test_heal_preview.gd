extends SceneTree

const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")
var store=Save.new()

func encounter(actor:int):
	var decks=Combat.START.duplicate(true)
	decks[1]=Combat.ROLE_DECK[2].duplicate()
	decks.append(Combat.ROLE_DECK[4].duplicate())
	var c=Combat.new(null,[40,30,0,23],decks,[-1,2,-1,4])
	c.actor=actor
	c.hands=[[],["응급처치"],["붕대"],["특제 정식","간식","야식","식칼질"]]
	c.block=[1,2,0,3]
	c.target=3
	return c

func preview(c,owner:int,index:int):
	var before=var_to_bytes(store.fields(c))
	var result=c.preview_heal(owner,index)
	assert(result==c.preview_heal(owner,index))
	assert(before==var_to_bytes(store.fields(c)))
	return result

func compare(c,owner:int,index:int,hp:Array,block:Array,bonus:int):
	var predicted=preview(c,owner,index).duplicate(true)
	assert(predicted.health==hp and predicted.block==block)
	assert(predicted.meal_bonus is int and predicted.meal_bonus==bonus)
	c.play(owner,index)
	assert(predicted.health==c.hp and predicted.block==c.block)
	assert(predicted.meal_bonus==c.meal_bonus)

func _initialize():
	seed(391)
	var c=encounter(3)
	assert(preview(c,1,0)=={})
	assert(preview(c,3,-1)=={} and preview(c,3,4)=={})
	assert(preview(c,3,2)=={} and preview(c,3,3)=={})
	c.energy=1
	assert(preview(c,3,0)=={})
	c.energy=3
	compare(c,3,0,[42,30,0,28],[4,7,0,3],2)
	# The common heal must preserve the first actual heal's meal bonus.
	compare(c,2,0,[42,30,0,30],[4,7,0,6],2)
	c=encounter(3)
	c.energy=1
	compare(c,3,1,[40,30,0,30],[1,2,0,4],7)
	c=encounter(3)
	compare(c,3,1,[40,30,0,27],[1,2,0,3],4)
	c=encounter(1)
	c.target=0
	compare(c,1,0,[42,30,0,23],[7,2,0,3],2)
	c=encounter(3)
	c.target=1
	compare(c,2,0,[40,30,0,23],[1,7,0,3],0)
	c=encounter(3)
	c.hp[1]=0
	c.target=1
	assert(preview(c,2,0)=={})
	c.target=0
	compare(c,2,0,[42,0,0,23],[1,2,0,3],2)
	for talent in [43,56,61,62]:
		for card in Combat.HEAL_CARDS:
			c=encounter(3)
			c.actor=0
			c.talent=talent
			c.echoes.ailments={"출혈":1}
			c.hands[0]=[card]
			c.target=0
			c.healing_bonus=3
			c.serving=4
			var prediction=preview(c,0,0)
			c.play(0,0)
			assert(c.hp==prediction.health and c.block==prediction.block and c.meal_bonus==prediction.meal_bonus)
	print("PASS instant heal previews, overheal, meal bonus, finisher and unchanged combat state")
	quit()
