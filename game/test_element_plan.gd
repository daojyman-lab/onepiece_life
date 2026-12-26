extends SceneTree

const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")

func check(role:int,source:String,target:String):
	var c=Combat.new()
	c.actor=1
	c.crew_roles=[-1,role]
	c.energy=6
	c.enemy=100
	c.enemy_max=100
	c.hands=[[],[target],[source]]
	var store=Save.new()
	var before=var_to_bytes(store.fields(c))
	var plan=c.chain_plan(1,0,true)
	assert(plan.owner==2 and plan.index==0 and plan.shortfall==0,target)
	var sim=c.forecast_copy()
	sim.play(2,0)
	sim.play(1,0)
	assert(sim.used==2 and sim.enemy<c.enemy,target)
	var text=Combat.Signatures.hand_hint(c,1,0)
	assert(source in text,str(text))
	assert("연계 피해 %d"%(c.enemy-sim.enemy) in text,str(text))
	assert("잔여 에너지 %d"%sim.energy in text,str(text))
	assert(before==var_to_bytes(store.fields(c)),target)
	if target in ["독침","독병"]:
		var duration=2 if target=="독침" else 3
		assert("중독 3 × %d턴"%duration in text,str(text))
		c.echoes.sick=2
		before=var_to_bytes(store.fields(c))
		assert(c.chain_plan(1,0,true).is_empty())
		text=Combat.Signatures.hand_hint(c,1,0)
		assert(source not in text and "연계 피해" not in text,str(text))
		assert(before==var_to_bytes(store.fields(c)),target)

func _initialize():
	seed(135)
	check(0,"물통","번개구름")
	check(0,"물통","얼음 송곳")
	check(3,"표식탄","조준 사격")
	check(4,"밑간","볶아치기")
	check(1,"연막","추격 베기")
	for source in ["메스","쇠약 가루"]:
		for target in ["독침","독병"]:
			check(2,source,target)
	var c=Combat.new()
	c.actor=1
	c.crew_roles=[-1,2]
	c.energy=3
	c.talent=48
	c.armor=10
	c.hands=[[],["쇠약 가루","독침"],[]]
	var plan=c.chain_plan(1,1,true)
	assert(plan.owner==1 and plan.index==0 and plan.damage==3 and plan.poison==3)
	c.echoes.poison=4
	assert(c.chain_plan(1,1,true).poison==4)
	c.enemy=3
	assert("중독 3 ×" not in Combat.Signatures.hand_hint(c,1,1))
	print("PASS elemental and status chains, setup location, damage, energy and immutable combat")
	quit()
