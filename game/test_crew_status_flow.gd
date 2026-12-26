extends SceneTree
const Save=preload("res://checkpoint.gd")
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")

func _initialize():
	var l=Life.new()
	for i in range(3): l.choose(0)
	l.background=16
	l.talent=34
	var t=Voyage.new(l)
	var c=t.fight()
	c.enemy=0
	t.victory(c)
	t.advance(true)
	t.enter("선술집")
	assert(t.candidates.size()==4)
	t.resolve(false)
	t.road[t.step]=["선술집"]
	t.enter("선술집")
	assert(t.candidates.size()==3)
	t.choose_recruit(t.candidates.front())
	t.sign_on()
	t.road[t.step]=["선술집"]
	t.enter("선술집")
	assert(t.candidates.size()==2)
	t.resolve(false)
	t.road[t.step]=["강적"]
	t.enter("강적")
	c=t.fight()
	c.block[0]=100
	c.end_turn()
	assert(not c.echoes.has("ailment_step"))
	c=t.fight()
	c.end_turn()
	assert(c.echoes.ailments["젖음"]==3)
	var s=Save.new()
	var data={"version":1,"origin":s.fields(l),"trip":s.fields(t),"combat":s.fields(c)}
	var decoded=s.decode(bytes_to_var(var_to_bytes(data)))
	assert(decoded.size()==3)
	data.combat.echoes.ailment_step=7
	assert(s.decode(data).is_empty())
	c=decoded[2]
	c.end_turn()
	assert(c.echoes.ailment_step==1 and c.echoes.ailments["젖음"]==2)
	c.end_turn()
	assert(c.CrewStatus.frozen(c))
	var old=c.actor
	c.roll()
	assert(c.actor==old and c.reroll)
	c.end_turn()
	assert(not c.CrewStatus.frozen(c))
	c=t.fight()
	c.talent=61
	c.actor=0
	c.hp[0]=10
	c.hands[2]=["붕대"]
	c.echoes.ailments={"출혈":2}
	c.play(2,0)
	assert(c.hp[0]==15 and not c.echoes.ailments.has("출혈"))
	print("PASS affinity, elite status damage gating, freeze, resume and bandage")
	quit()
