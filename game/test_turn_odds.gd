extends SceneTree
const Odds=preload("res://turn_odds.gd")
const Combat=preload("res://combat.gd")

func snapshot(c):
	var state={}
	for p in c.get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: state[p.name]=c.get(p.name)
	return var_to_bytes(state)

func _initialize():
	var c=Combat.new(null,[42,30,0,27],[[],[],[],[]])
	c.actor=1
	assert(Odds.reason(c)=="")
	assert(Odds.odds(c,true)=={0:0.5,3:0.5})
	assert(Odds.odds(c,false)=={0:0.375,1:0.25,3:0.375})
	assert(Odds.draws(c,2,false)==0 and Odds.draws(c,1,true)==0)
	c.hp[3]=0
	assert(Odds.odds(c,true)=={0:1.0})
	c.hp[1]=0
	c.actor=0
	assert(Odds.odds(c,true)=={} and Odds.odds(c,false)=={0:1.0})
	assert("동료" in Odds.reason(c))
	c.hp[1]=30
	c.played=true
	assert("카드" in Odds.reason(c) and Odds.odds(c,true)=={})
	c.played=false
	c.reroll=false
	assert("횟수" in Odds.reason(c))
	c.reroll=true
	c.echoes.ailments={"빙결":1}
	assert("빙결" in Odds.reason(c) and Odds.odds(c,true)=={})
	c.echoes.clear()
	c.echoes.powers={"긴 호흡":1}
	c.talent=27
	c.held[1]=["베기"]
	c.piles[1]=Combat.START[1].duplicate()
	c.hands[2]=["엄호","물통"]
	seed(339)
	var expected=randi()
	seed(339)
	var before=snapshot(c)
	assert(Odds.draws(c,1,true)==6 and Odds.draws(c,1,false)==6)
	assert(snapshot(c)==before and expected==randi())
	c.roll()
	assert(c.hands[1].size()==6)
	c=Combat.new(null,[42,0],[[],[],[]])
	c.hands[0]=["베기","강타","베기","베기","베기","베기"]
	c.retained=[1]
	c.hands[2]=["물통","붕대"]
	assert(Odds.draws(c,0,false)==4)
	c.end_turn()
	assert(c.hands[0].size()==4)
	c=Combat.new(null,[42,30],[[],[],[]])
	c.actor=0
	c.hands[0]=["강타"]
	c.echoes.borrowed=0
	c.echoes.lender=1
	c.held[1]=["버티기"]
	assert(Odds.draws(c,1,true)==2)
	c.hands[2].resize(9)
	assert(Odds.draws(c,1,true)==1)
	c.roll()
	assert(c.hands[1].size()==1)
	c.enemy=0
	assert(Odds.odds(c,false)=={} and Odds.odds(c,true)=={} and "전투" in Odds.reason(c))
	print("PASS turn odds, reroll reasons, draws, retained and borrowed cards, cap and RNG")
	quit()
