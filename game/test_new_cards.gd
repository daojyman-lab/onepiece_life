extends SceneTree
const Combat=preload("res://combat.gd")

func battle():
	var c=Combat.new()
	c.actor=0
	c.hands=[[],[],[]]
	c.piles=Combat.START.duplicate(true)
	c.enemy=200
	return c

func play_card(c,name):
	var k=2 if name in Combat.SHARED_COMBOS else 0
	var slot=c.hands[k].size()
	c.hands[k].append(name)
	assert(c.can_play_at(k,slot),name)
	var old=c.enemy
	var prediction=c.preview_damage(k,name)
	c.play(k,slot)
	assert(old-c.enemy==prediction,name)
	return prediction

func refund_check():
	for free in [true,false]:
		for lethal in [true,false]:
			var b=battle()
			b.enemy=7 if lethal else 8
			b.energy=2
			if free: b.discounts=[0]
			assert(play_card(b,"마무리")==7)
			assert(b.energy==(2 if free or lethal else 1))

func _initialize():
	refund_check()
	assert(Combat.CAPTAIN_COMBOS.size()==11 and Combat.SHARED_COMBOS.size()==11)
	for name in Combat.CAPTAIN_COMBOS+Combat.SHARED_COMBOS:
		assert(Combat.TEXT.has(name))
		if name in Combat.REPLAYS: continue
		var b=battle()
		if name=="정리": b.hands[0]=["베기"]
		play_card(b,name)
		assert(b.used==1 and b.hands[2].is_empty())
	var c=battle()
	c.wet=2
	assert(play_card(c,"파도 가르기")==6 and c.hands[0].size()==1 and c.wet==2)
	play_card(c,"비상 노질")
	assert(c.energy==3 and c.ashes==["비상 노질"])
	c.weak=1
	assert(play_card(c,"추격 베기")==10)
	play_card(c,"나란히 막기")
	assert(c.block==[7,7])
	c=battle()
	play_card(c,"닻 내리기")
	play_card(c,"닻 내리기")
	assert(c.block[0]==16)
	c.hp[1]=18
	play_card(c,"구조 밧줄")
	assert(c.block[1]==6 and c.hands[0].size()==1)
	c=battle()
	play_card(c,"돌파 명령")
	assert(c.mark==2 and c.vulnerable)
	play_card(c,"조명탄")
	assert(c.hands[0].size()==1)
	assert(play_card(c,"쌍돛 연격")==16 and c.hits==4)
	c=battle()
	assert(play_card(c,"쌍돛 연격")==9)
	play_card(c,"집중 신호")
	assert(c.energy==1 and c.hands[0].size()==2)
	c.oil=3
	assert(play_card(c,"도화선 점화")==11 and c.oil==0)
	c=battle()
	assert(play_card(c,"최후의 포성")==10)
	c.energy=2
	assert(play_card(c,"최후의 포성")==18 and c.energy==0)
	print("PASS 20 captain and shared combos, conditions, draw, energy, guard and damage")
	quit()
