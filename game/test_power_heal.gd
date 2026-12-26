extends SceneTree

const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")

func battle():
	var decks=Combat.START.duplicate(true)
	decks[1]=Combat.ROLE_DECK[2].duplicate()
	decks.append(Combat.ROLE_DECK[4].duplicate())
	var c=Combat.new(null,[40,25,0,23],decks,[-1,2,-1,4])
	c.actor=3
	c.target=0
	c.block=[1,2,0,3]
	c.hands=[[],["응급처치"],["붕대","붕대"],["특제 정식"]]
	c.echoes.powers={"곁들임 한 접시":3,"구호반 대기":-1}
	return c

func compare(c,owner:int):
	var store=Save.new()
	assert(c.can_play_at(owner,0))
	var before=var_to_bytes(store.fields(c))
	seed(389)
	var next_random=randi()
	seed(389)
	var result=c.preview_heal(owner,0).duplicate(true)
	assert(result==c.preview_heal(owner,0))
	assert(before==var_to_bytes(store.fields(c)) and randi()==next_random)
	c.play(owner,0)
	assert(result.health==c.hp and result.block==c.block and result.meal_bonus==c.meal_bonus)

func _initialize():
	var c=battle()
	# The first power heals the cook, making the doctor the new lowest ally.
	compare(c,2)
	assert(c.hp==[42,29,0,26] and c.block==[4,2,0,3] and c.meal_bonus==2)
	assert(c.echoes.fired.size()==2)
	compare(c,2)
	assert(c.hp==[42,29,0,26] and c.block==[9,2,0,3] and c.meal_bonus==2)
	assert(c.echoes.fired.size()==2)
	c=battle()
	c.hp=[42,30,0,29]
	compare(c,2)
	assert(c.hp==[42,30,0,30] and c.meal_bonus==1)
	assert(c.block[0]==6 and c.block[1]+c.block[3]==11)
	c=battle()
	c.actor=1
	c.used=2
	c.echoes.powers={"갑판 구급소":1,"치료 순서표":1}
	compare(c,1)
	assert(c.echoes.fired.size()==2)
	c=battle()
	c.energy=2
	c.echoes.powers={"바닥까지 긁은 솥":3,"구호반 대기":-1}
	compare(c,3)
	assert(c.echoes.fired.size()==2)
	print("PASS direct healing with stacked powers, changing patients, overheal and fired limits")
	quit()
