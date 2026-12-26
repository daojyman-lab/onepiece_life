extends SceneTree

const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")

func check(card:String,choice:int):
	var c=Combat.new()
	c.actor=0
	c.boss=0
	c.hands=[["베기","빚 독촉","강타"],[],[]]
	c.piles=[["베기","강타","버티기"],[],[]]
	var owner=2 if card in ["작전 지시","정리"] else 0
	if card=="기압 읽기":
		c.hands[0]=["베기"]
		c.piles[0]=["강타","빚 독촉","버티기"]
	c.hands[owner].push_front(card)
	assert(c.can_play_at(owner,0))
	var store=Save.new()
	var before=var_to_bytes(store.fields(c))
	assert(c.after_card(owner,0).is_empty())
	assert(c.after_card(owner,0,-1).is_empty())
	assert(c.after_card(owner,0,99).is_empty())
	if card=="납도": assert(c.after_card(owner,0,2).is_empty())
	var expected=c.after_card(owner,0,choice).duplicate(true)
	assert(not expected.is_empty(),card)
	assert(before==var_to_bytes(store.fields(c)))
	c.play(owner,0,choice)
	assert(c.used==1)
	if card=="기압 읽기":
		assert(("빚 독촉" in c.hands[0])==(choice==1))
	c.resolve_enemy()
	assert(expected.health==c.hp and expected.enemy==c.enemy and expected.phase==c.echoes.get("phase",1),card)
	return c.hp[0]

func _initialize():
	seed(816)
	check("납도",1)
	check("납도",3)
	for card in ["작전 지시","정리"]:
		assert(check(card,1)==check(card,0)+2)
	assert(check("기압 읽기",1)==check("기압 읽기",0)-2)
	var c=Combat.new()
	c.actor=0
	c.hands=[["베기","강타"],[],["작전 지시"]]
	c.piles[0]=["빚 독촉","버티기"]
	assert(c.after_card(2,0,0).is_empty())
	c.piles[0].reverse()
	assert(c.after_card(2,0,0).is_empty())
	print("PASS explicit choice forecasts, discarded debt, visible curse pick and unchanged inputs")
	quit()
