extends SceneTree

const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")

func check(enemy:int,lethal:bool):
	var c=Combat.new()
	c.actor=0
	c.chapter=4
	c.boss=-1
	c.kind="한파"
	c.enemy_max=100
	c.enemy=enemy
	c.echoes={"boss_resist":true,"phase":1}
	c.hands=[["번개구름"],[],["물통"]]
	c.target=0
	var initial=c.hp.duplicate()
	var store=Save.new()
	var before=var_to_bytes(store.fields(c))
	seed(307)
	var next_random=randi()
	seed(307)
	var plan=c.chain_plan(0,0,true)
	assert(plan.owner==2 and plan.index==0 and plan.shortfall==0)
	assert(plan==c.chain_plan(0,0,true))
	assert(next_random==randi() and before==var_to_bytes(store.fields(c)))
	var ending=plan.ending.duplicate(true)
	c.play(2,0)
	c.play(0,0)
	assert(c.used==2 and c.finished()==lethal)
	if not c.finished(): c.resolve_enemy()
	assert(ending.health==c.hp and ending.enemy==c.enemy and ending.phase==c.echoes.phase)
	if lethal:
		assert(ending.enemy==0 and ending.phase==1 and ending.health==initial)
	else:
		assert(ending.enemy<=65 and ending.phase==2 and ending.health!=initial)

func _initialize():
	check(70,false)
	check(8,true)
	print("PASS chain ending, boss phase change, lethal skip, state and RNG")
	quit()
