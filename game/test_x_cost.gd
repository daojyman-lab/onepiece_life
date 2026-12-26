extends SceneTree

const Combat=preload("res://combat.gd")

func check(owner:int,card:String,damage:int,x:int,shield:int,weapon:int):
	var c=Combat.new()
	c.actor=0 if owner==0 else 1
	c.hands[owner]=[card]
	c.enemy=100
	c.energy=x
	c.power=0
	if card=="추적 포화": c.mark=2
	c.armor=shield
	c.weapon_bonus[c.actor]=weapon
	if owner==0: c.discounts=[0]
	else: c.echoes.gift="별빛 유리병"
	assert(card in Combat.X_CARDS)
	assert(c.can_play(card,owner)==(x>0) and c.can_play_at(owner,0)==(x>0))
	var raw=damage*x+weapon if x>0 else 0
	var predicted=c.preview_damage(owner,card)
	assert(predicted==maxi(0,raw-shield))
	assert(c.enemy==100 and c.energy==x and c.armor==shield and c.hits==0)
	assert(not c.echoes.has("last_x"))
	if x>0: assert(c.price(owner,0)==x)
	var forecast=c.preview_guard(owner,0)
	c.play(owner,0)
	assert(forecast==(c.block if x>0 else []))
	assert(c.energy==0 and c.hits==x)
	assert(c.enemy==100-predicted and c.armor==maxi(0,shield-raw))
	assert(not c.echoes.has("gift_bottle"))
	if card=="철벽 돌파": assert(c.block[c.actor]==3*x)
	if x==0:
		assert(c.hands[owner]==[card] and not c.played and not c.echoes.has("last_x"))
	else:
		assert(c.echoes.last_x==x and c.played and c.hands[owner].is_empty())

func _initialize():
	seed(741)
	var c=Combat.new()
	c.actor=0
	c.talent=75
	c.energy=3
	c.hands[0]=["철벽 돌파"]
	c.block[0]=2
	c.wet=1
	c.echoes.fruits={0:"frost"}
	c.crew_roles=[]
	c.hands[1]=["연환권"]
	assert(c.preview_guard(0,0)[0]==20 and c.block[0]==2)
	c.play(0,0)
	assert(c.block[0]==20)
	for x in [0,1,3,10]:
		for bonuses in [[0,0],[9,5]]:
			check(0,"철벽 돌파",2,x,bonuses[0],bonuses[1])
			check(2,"추적 포화",5,x,bonuses[0],bonuses[1])
			check(0,"폭풍 연타",4,x,bonuses[0],bonuses[1])
			check(2,"만선 포격",3,x,bonuses[0],bonuses[1])
	print("PASS personal and shared X costs, preview, discounts, weapon and armor")
	quit()
