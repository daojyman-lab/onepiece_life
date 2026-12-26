extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")

func _initialize():
	for talent in [9,76,87,88,92]:
		var l=Life.new()
		for n in range(3): l.choose(0)
		l.background=28
		l.talent=talent
		l.stats["집중"]=2
		l.stats["행운"]=3
		var t=Voyage.new(l)
		var c=t.fight()
		assert(not c.echoes.has("chase") and c.energy==3 and c.echoes.reroll==3)
		c.roll()
		assert(c.echoes.reroll==2)
		c.enemy=0
		t.victory(c)
		t.advance(true)
		t.enter("전투")
		for attempt in range(2):
			c=t.fight()
			assert(c.echoes.has("chase")== (talent==9))
			assert(c.energy==3+int(talent==76))
		c.enemy=0
		t.victory(c)
		t.finish_port()
		t.road[t.step]=["보물"]
		t.enter("보물")
		assert(t.stock.size()==3)
		var save=Save.new()
		var restored=save.decode({"version":1,"origin":save.fields(l),"trip":save.fields(t)})
		assert(restored.size()==3 and restored[1].stock==t.stock)
		t.finish_port()
		t.road[t.step]=["수련"]
		t.enter("수련")
		t.boons.fruits={0:"ember"}
		t.decks[0][0]="베기"
		t.train_fruit(0,"power")
		assert((t.decks[0][0]=="베기+")== (talent==92))
	print("PASS focus rerolls, treasure choice, chase, momentum, awakening and resume")
	quit()
