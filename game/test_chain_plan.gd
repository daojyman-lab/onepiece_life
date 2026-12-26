extends SceneTree

const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")
const KICK="회전 뒤꿈치차기"

func check(c,owner,index,expected):
	var save=Save.new()
	var before=var_to_bytes(save.fields(c))
	var plan=c.chain_plan(owner,index)
	assert(plan==expected,str(plan))
	assert(c.chain_plan(owner,index)==plan)
	assert(before==var_to_bytes(save.fields(c)))

func _initialize():
	var c=Combat.new()
	c.actor=1
	c.crew_roles=[-1,6]
	c.hands=[[],[KICK],["엄호","연막"]]
	c.energy=3
	check(c,1,0,{"owner":2,"index":1,"shortfall":0})
	var store=Save.new()
	var snapshot=var_to_bytes(store.fields(c))
	var forecast=c.forecast_copy()
	forecast.play(2,1)
	forecast.play(1,0)
	assert(forecast.used==2)
	var hint=Combat.Signatures.hand_hint(c,1,0)
	assert("지금 연계 가능" in hint)
	assert("연계 피해 %d"%(c.enemy-forecast.enemy) in hint,str(hint))
	assert("잔여 에너지 %d"%forecast.energy in hint,str(hint))
	assert(snapshot==var_to_bytes(store.fields(c)))
	c.energy=2
	check(c,1,0,{"owner":2,"index":1,"shortfall":1})
	snapshot=var_to_bytes(store.fields(c))
	hint=Combat.Signatures.hand_hint(c,1,0)
	assert("에너지 1 부족" in hint)
	assert("연계 피해" not in hint and "잔여 에너지" not in hint,str(hint))
	assert(snapshot==var_to_bytes(store.fields(c)))
	c.energy=0
	check(c,1,0,{})
	c.energy=3
	c.weak=1
	check(c,1,0,{})
	c.weak=0
	c.hands[2]=[]
	check(c,1,0,{})
	c.hands[1]=["잽","턱밑 두 번 치기",KICK]
	check(c,1,2,{})
	c.play(1,0)
	check(c,1,1,{"owner":1,"index":0,"shortfall":0})
	c.enemy=1
	check(c,1,1,{})
	c.enemy=45
	c.hands[1]=["돌풍",KICK]
	c.wet=2
	check(c,1,1,{"owner":1,"index":0,"shortfall":0})
	c.play(1,0)
	assert(c.weak>0 and c.can_play_at(1,0))
	c.hands=[[],["물길 잇기"],["물통"]]
	c.wet=0
	c.energy=1
	check(c,1,0,{"owner":2,"index":0,"shortfall":0})
	print("PASS chain plan, shared and personal setup, shortfall and immutable combat")
	quit()
