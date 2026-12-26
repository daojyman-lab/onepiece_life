extends SceneTree
const Phase=preload("res://boss_phase.gd")

func _initialize():
	assert(Phase.milestones(5,584)=="단계 전환 체력 379 / 175")
	for maximum in range(71,712):
		for percent in [50,65,30]:
			var cutoff=Phase.cutoff(maximum,percent)
			assert(cutoff*100<=maximum*percent and (cutoff+1)*100>maximum*percent)
	var attack=[0,1,10]
	for chapter in range(1,7):
		var c={"chapter":chapter,"echoes":{"boss_resist":true},"enemy":100,"enemy_max":100,"turn":1}
		Phase.advance(c)
		if chapter not in range(2,6):
			assert(Phase.thresholds(chapter)==[] and Phase.brief(chapter)=="" and Phase.detail(c)=="")
			assert(not c.echoes.has("phase") and Phase.modify(c,attack)==attack)
			continue
		var limits=[50] if chapter<4 else [65,30]
		assert(Phase.thresholds(chapter)==limits and c.echoes.phase==1)
		for i in range(limits.size()):
			c.enemy=limits[i]+1
			Phase.advance(c)
			assert(c.echoes.phase==i+1)
			var before=Phase.modify(c,attack)
			c.enemy=limits[i]
			var snapshot=var_to_bytes(c)
			assert(("다음 턴 %d단계"%(i+2)) in Phase.detail(c))
			assert(str(c.enemy)+"%" in Phase.detail(c) and str(c.enemy)+"%" in Phase.brief(chapter))
			assert(Phase.modify(c,attack)==before and var_to_bytes(c)==snapshot)
			Phase.advance(c)
			assert(c.echoes.phase==i+2)
			assert(Phase.modify(c,attack)==[2 if i==1 else 0,1,11+i])
			c.enemy=100
			Phase.advance(c)
			assert(c.echoes.phase==i+2)
		assert("최종" in Phase.detail(c))
		assert(Phase.modify(c,[0,0,0])==[0,0,0])
		c.turn=2
		assert(Phase.modify(c,[1,3,6])==[1,3,6+limits.size()])
		c.turn=4
		assert(Phase.modify(c,attack)[0]==(2 if chapter>=4 else 0))
		c.echoes={}
		c.enemy=1
		Phase.advance(c)
		assert(c.echoes=={} and Phase.modify(c,attack)==attack and Phase.detail(c)=="")
		c.echoes.boss_resist=true
		Phase.advance(c)
		assert(c.echoes.phase==limits.size()+1)
	assert(attack==[0,1,10])
	print("PASS boss phase boundaries, fixed forecasts, healing, multi-hit and area targeting")
	quit()
