extends SceneTree

const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")
var store=Save.new()

func snapshot(t):
	return var_to_bytes([store.fields(t.life),store.fields(t)])

func preview(t,first:bool):
	var before=snapshot(t)
	var result=t.treasure_preview(first)
	assert(result==t.treasure_preview(first))
	assert(snapshot(t)==before)
	return result

func check(t,first:bool,hp:int,expected:Array):
	t.road[t.step]=["보물"]
	t.health=[hp,29,0,0]
	t.enter("보물")
	var step=t.step
	var gold=t.gold
	var result=preview(t,first).duplicate(true)
	assert(result.gold==gold+(30 if first else 0))
	assert(result.health==expected)
	t.resolve(first)
	assert(t.page=="map" and t.step==step+1)
	assert(t.health==result.health and t.gold==result.gold)
	assert(preview(t,first)=={})

func _initialize():
	seed(690)
	var life=Life.new()
	life.begin(0)
	for i in range(3): life.choose(0)
	life.gift=""
	life.background=1
	life.talent=69
	var t=Voyage.new(life)
	t.page="growth"
	t.advance(true)
	t.enter("선술집")
	assert(preview(t,true)=={} and preview(t,false)=={})
	t.choose_recruit(t.candidates.front())
	t.sign_on()
	t.maximum=[50,34,0,34]
	t.gold=17
	check(t,true,13,[13,29,0,0])
	assert(t.gold==77)
	check(t,false,45,[50,34,0,12])
	t.relics.append("보물지기 약통")
	check(t,true,25,[35,34,0,10])
	check(t,true,26,[26,29,0,0])
	# Test half health after the ordinary 12 HP heal, before the relic triggers.
	check(t,false,12,[34,34,0,22])
	check(t,false,13,[35,34,0,22])
	check(t,false,14,[26,34,0,12])
	print("PASS treasure preview, both choices, post-heal threshold, caps and unchanged snapshots")
	quit()
