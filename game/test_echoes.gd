extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")

func _initialize():
	var l=Life.new()
	l.events=[0,99]
	for i in [0,0,2]: l.choose(i)
	var t=Voyage.new(l)
	t.page="growth"
	t.advance(true)
	t.step=2
	t.enter("인연")
	assert("엄호" in Voyage.Reunions.option(t,true))
	t.resolve(true)
	assert(t.journal.size()==1 and t.boons.cover==1)
	var save=Save.new()
	var record={"version":1,"origin":save.fields(l),"trip":save.fields(t)}
	t=save.decode(bytes_to_var(var_to_bytes(record)))[1]
	assert(t.journal[0].echo==l.data.reunions[0][2][0][3])
	t.port="전투"
	t.page="fight"
	t.foe=["시험",100,"전투"]
	t.boons.merge({"draw":1,"energy":1,"training":1,"weak":1,"shield":1})
	var c=t.fight()
	assert(c.hands[c.actor].size()==5 and c.energy==4 and c.weak==1)
	c.hands[2]=["엄호"]
	c.play(2,0)
	assert(c.block[0]==9)
	assert(t.fight().energy==4)
	c.enemy=0
	t.victory(c)
	assert(t.boons=={"damage_stats":{2:{"turns":1,"total":0,"peak":0,"high":0}},"cover":1,"shield":1,"slash":1,"plays":{"엄호":1},"route_log":[[2,2,"인연"]]})
	t.port="보스"
	c=t.fight()
	assert(c.block[0]==5 and c.energy==3 and c.slash_bonus==2)
	var direct=0
	for i in range(100):
		for j in range(3):
			for first in [true,false]:
				var e=Voyage.Reunions.Book.entry(l,{"id":i,"branch":j},first)
				if e.benefit in Voyage.Reunions.BONUSES or e.benefit in Voyage.Reunions.INSTANT: direct+=1
				var sample=Voyage.new(l)
				sample.chapter=e.chapter
				sample.links={0:{"id":i,"branch":j}}
				sample.gold=100
				sample.port="인연"
				sample.page="visit"
				assert(Voyage.Reunions.allowed(sample,first))
				sample.resolve(first)
				assert(sample.journal.size()==1 and sample.journal[0].echo==e.echo)
				if sample.at_inn():
					sample.choose_recruit(sample.candidates.front())
					sample.sign_on()
					assert(sample.crew().size()==3)
				assert(sample.step==1 and sample.gold>=0 and sample.health[0]>0)
	assert(direct==600)
	var visit=Voyage.new(l)
	visit.page="visit"
	visit.port="상점"
	visit.boons.coupon=1
	visit.gold=13
	visit.buy_card()
	assert(visit.gold==13 and visit.reserve[2].is_empty())
	visit.gold+=1
	visit.buy_card()
	assert(visit.gold==0 and visit.reserve[2]==["물통"] and visit.page=="map")
	print("PASS reunion save, battle rewards, retry and victory; matched ",direct," of 600")
	quit()

