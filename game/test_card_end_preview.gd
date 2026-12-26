extends SceneTree

const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")

func encounter():
	var c=Combat.new()
	c.actor=0
	c.chapter=4
	c.boss=-1
	c.kind="한파"
	c.enemy_max=100
	c.enemy=70
	c.echoes={"boss_resist":true,"phase":1}
	c.hands=[["베기","강타","전투 준비"],[],["엄호","작전 지시"]]
	c.target=0
	return c

func preview(c,owner,index):
	var store=Save.new()
	var before=var_to_bytes(store.fields(c))
	seed(307)
	var next_random=randi()
	seed(307)
	var result=c.after_card(owner,index)
	assert(result==c.after_card(owner,index))
	assert(next_random==randi() and before==var_to_bytes(store.fields(c)))
	return result

func compare(c,owner,index):
	var expected=preview(c,owner,index).duplicate(true)
	c.play(owner,index)
	if not c.finished(): c.resolve_enemy()
	assert(expected.health==c.hp and expected.enemy==c.enemy and expected.phase==c.echoes.phase)
	return expected

func _initialize():
	var c=encounter()
	assert(c.can_play_at(2,1) and preview(c,2,1).is_empty())
	c.energy=1
	assert(preview(c,0,1).is_empty())
	var crossed=compare(c,0,0)
	assert(crossed.enemy<=65 and crossed.phase==2)
	c=encounter()
	c.enemy=4
	var hp=c.hp.duplicate()
	var kill=compare(c,0,0)
	assert(kill.enemy==0 and kill.health==hp and kill.phase==1)
	c=encounter()
	var unguarded=c.preview_enemy().health[0]
	var defense=compare(c,2,0)
	assert(defense.health[0]>unguarded and defense.phase==1)
	c=encounter()
	c.piles[0]=[]
	c.discard[0]=["강타","베기","버티기"]
	compare(c,0,2)
	c=encounter()
	c.hands[0]=["파도 방벽"]
	for pile in [["빚 독촉","베기","버티기","강타"],["베기","버티기","강타","빚 독촉"]]:
		c.piles[0]=pile
		assert(preview(c,0,0).is_empty())
	print("PASS end after card, phase crossing, lethal, defense, reshuffle and immutable RNG")
	quit()
