extends SceneTree
const Combat=preload("res://combat.gd")

func prepare(personal,shared):
	var c=Combat.new()
	c.actor=0
	c.hands=[personal,[],shared]
	c.piles[0]=["강타","베기","버티기","속공"]
	c.energy=9
	return c

func _initialize():
	for boosted in [false,true]:
		var s=prepare(["호위","속공"],["물통","연막","붕대","공동 방어"])
		if boosted: s.echoes={"water":1,"bandage":1,"team":1,"speed":1,"escort":1}
		s.play(2,0)
		assert(s.wet==2 and s.hands[0].size()==(3 if boosted else 2))
		s.play(2,0)
		assert(s.weak==1 and "연막" in s.ashes)
		s.target=1
		s.hp[1]=1
		s.play(2,0)
		assert(s.hp[1]==(9 if boosted else 6))
		s.play(2,0)
		s.play(0,0)
		s.play(0,0)
		assert(s.block==([9,16] if boosted else [5,12]))
		var c=prepare(["베기","버티기"],["작전 지시"])
		c.discounts=[1]
		c.retained=[0]
		if boosted: c.echoes={"order":1}
		assert(c.choice_options(2,0).size()==2)
		c.play(2,0,9)
		assert(c.hands[2]==["작전 지시"])
		c.play(2,0,0)
		assert(c.hands[0][0]=="버티기" and c.discounts==[0] and c.retained==[])
		assert(c.hands[0].size()==(3 if boosted else 2))
		assert(c.discard[0]==["베기"] and c.discard[2]==["작전 지시"])
	assert(not prepare([],["작전 지시"]).can_play_at(2,0))
	var c=prepare(["강타","쌍격","베기"],[])
	c.echoes={"homeblade":0}
	c.play(0,0)
	assert(c.preview_damage(0,"쌍격")==9 and c.preview_damage(0,"쌍격")==9)
	c.play(0,0)
	assert(c.enemy==24 and c.preview_damage(0,"베기")==6)
	c.hp[1]=0
	c.end_turn()
	assert(c.preview_damage(0,"베기")==9)
	c=prepare(["흘리기"],[])
	c.echoes={"first_guard":1,"parry":1}
	c.play(0,0)
	c.end_turn()
	assert(c.hp[0]==42 and c.enemy==39 and not c.echoes.has("first_guard"))
	c=prepare([],[])
	c.echoes={"reroll":1,"switch_guard":1}
	c.bonus_roll=true
	c.roll()
	assert(c.actor==1 and c.block[1]==3 and c.echoes.reroll==0 and c.bonus_roll)
	c.roll()
	assert(c.actor==0 and c.block[0]==3 and c.reroll and not c.bonus_roll)
	c.roll()
	assert(not c.reroll)
	print("PASS four shared cards, echo upgrades, first hit, counters, rerolls and homeblade")
	quit()
