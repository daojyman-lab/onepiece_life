extends SceneTree

const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")
var store=Save.new()
var checks=0

func encounter(kind="폭풍핵"):
	var c=Combat.new()
	c.actor=0
	c.chapter=5
	c.turn=3
	c.kind=kind
	c.enemy=80
	c.enemy_max=100
	c.hp=[42,30]
	c.block=[0,0]
	c.hands=[[],[],[]]
	c.echoes={"boss_resist":true,"phase":1}
	return c

func check(c,health=[],enemy=-1):
	var before=var_to_bytes(store.fields(c))
	seed(995+checks)
	var expected=[randi(),randi()]
	seed(995+checks)
	var forecast=c.preview_enemy().duplicate(true)
	assert(forecast==c.preview_enemy())
	assert(expected==[randi(),randi()])
	assert(before==var_to_bytes(store.fields(c)))
	assert(forecast.health is Array and forecast.enemy is int)
	if not health.is_empty(): assert(forecast.health==health)
	if enemy>=0: assert(forecast.enemy==enemy)
	c.end_turn()
	assert(forecast.health==c.hp and forecast.enemy==c.enemy,str(checks))
	checks+=1

func _initialize():
	var c=encounter()
	assert(c.before_dodge()==[2,2,9])
	c.echoes.fruits={0:"mist"}
	c.echoes.first_guard=1
	c.counter=[6,3]
	c.echoes.lesson_counter=true
	check(c,[36,12],65)

	c=encounter()
	c.talent=16
	c.block=[18,10]
	c.counter=[4,4]
	check(c,[42,22],70)

	c=encounter()
	c.echoes.ailments={"화상":2,"중독":1,"출혈":2}
	c.echoes.poison=2
	c.echoes.bleed=1
	c.hands[0]=["빚 독촉","빚 독촉"]
	check(c,[16,12],75)

	c=encounter()
	c.enemy=5
	c.echoes.poison=2
	c.echoes.bleed=1
	c.hands[0]=["빚 독촉"]
	check(c,[40,30],0)

	c=encounter("백야")
	c.echoes.frozen=1
	c.echoes.poison=1
	check(c,[42,30],77)
	c=encounter("백야")
	c.enemy=92
	check(c,[21,9],100)

	c=encounter("광역")
	c.echoes.haki={1:["견문색"]}
	c.echoes.first_guard=1
	check(c,[28,30],80)
	c=encounter()
	c.hp[0]=1
	check(c,[0,12],80)

	for talent in [15,16,18,19,22,23,35,57,63,83,95]:
		c=encounter()
		c.talent=talent
		c.hp=[34,19]
		c.block=[10,0]
		c.energy=2
		if talent==63: c.hp[1]=3
		if talent==83: c.echoes.talent_types=["attack","guard","skill"]
		check(c)
	for kind in ["검은달","독무","흡수","강적"]:
		c=encounter(kind)
		if kind=="검은달": c.turn=2
		c.weak=1
		c.reduction=1
		c.echoes.gift="깃털 부채"
		check(c)
	print("PASS ",checks," enemy forecasts, end-turn HP, statuses, counters, talents and unchanged RNG")
	quit()
