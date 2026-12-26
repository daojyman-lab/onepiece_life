extends SceneTree
const Settlement=preload("res://settlement.gd")

func _initialize():
	var t={
		"life":{"ascension":0,"talent":0,"background":1,"gift":"","mentor":2,"friend_id":0,
			"notes":["첫날","훈련","결심"],"memories":[],"stats":{"힘":1}},
		"chapter":1,"step":0,"foe":["시험",45,"출항"],"items":{"gear":["",""],"bag":[]},
		"victories":[],"decks":[["베기"],["돌풍"],["물통"]],"reserve":[[],[],[]],
		"roles":[-1,0],"maximum":[42,30],"relics":[],"gold":0,"strength":0,"defense":0,
		"journal":[],"history":[],"boons":{}
	}
	var lost=Settlement.build(t,false)
	assert(lost.xp>0 and not lost.win and lost.ending==-1 and lost.scores["결말"]==0)
	t.chapter=5
	t.step=11
	t.strength=5
	t.defense=3
	t.journal=[{"title":"재회"}]
	t.history=["약속"]
	t.boons={"epilogue":3,"visited_events":[1,2,3,4],"haki":{0:["무장색"]}}
	t.relics=["승선 명부","교대 종","두꺼운 붕대","물결 동전"]
	for i in range(20): t.victories.append([1+floori(i/4.0),"상대",3,i%4==0])
	var before=var_to_bytes(t)
	var result=Settlement.build(t,true)
	assert(result==Settlement.build(t,true) and before==var_to_bytes(t))
	assert(result.scores.keys()==["모험","전투","성장","인연","발견","도전","결말"])
	assert(result.xp==result.scores.values().reduce(func(a,b): return a+b,0))
	assert(result.xp>=185 and result.xp<=215 and result.title=="맨손의 전설")
	assert(result.ending==3 and result.bosses==5 and result.turns==60)
	t.life.ascension=4
	t.boons.trial_result=[1,true,6]
	t.boons.haki[0].clear()
	t.decks[0].clear()
	t.items.gear[0]="검"
	t.journal[0].title="변경"
	var advanced=Settlement.build(t,true)
	assert(advanced.xp>result.xp and advanced.ascension==4 and advanced.title!=result.title)
	assert(result.haki[0]==["무장색"] and result.decks[0]==["베기"])
	assert(result.items.gear[0]=="" and result.journal[0].title=="재회")
	print("PASS 7 settlement scores, loss, ascension, trial and isolated archive. Sample XP ",result.xp)
	quit()
