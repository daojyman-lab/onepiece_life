extends SceneTree
const Combat=preload("res://combat.gd")

func battle(id):
	var c=Combat.new()
	c.actor=0
	c.hands=[[],[],[]]
	c.hp[1]=0
	c.echoes.fruits={0:id}
	c.energy=8
	c.enemy=150
	return c

func play_card(c,name,owner=0):
	var index=c.hands[owner].size()
	c.hands[owner].append(name)
	assert(c.can_play_at(owner,index))
	var before=c.enemy
	var flags=c.echoes.duplicate(true)
	var expected=c.preview_damage(owner,name)
	c.intent_detail()
	assert(flags==c.echoes)
	c.play(owner,index)
	assert(before-c.enemy==expected,name)
	return expected

func _initialize():
	for id in ["frost","hawk","resin","eel","echo"]:
		var skill=Combat.FRUIT_SKILLS[id]
		assert(skill in Combat.TEXT and Combat.CARDS[skill][0]==1)
	var c=battle("frost")
	c.wet=2
	c.weak=1
	play_card(c,"예비 탄환",2)
	assert(c.block[0]==3)
	assert(play_card(c,"서릿발")==8)
	assert(c.wet==0 and c.block[0]==6 and c.echoes.has("frozen"))
	c=battle("hawk")
	assert(play_card(c,"급강하")==7 and c.mark==2 and c.hands[0].is_empty())
	c.mark=1
	play_card(c,"급강하")
	assert(c.mark==1 and c.hands[0].size()==1)
	c=battle("resin")
	play_card(c,"수지 갑옷")
	assert(c.block[0]==6 and c.oil==3)
	play_card(c,"수지 갑옷")
	assert(c.block[0]==16)
	assert(play_card(c,"도화선 점화",2)==11 and c.oil==0)
	play_card(c,"엄호",2)
	assert(c.oil==0)
	c.end_turn()
	play_card(c,"엄호",2)
	assert(c.oil==3)
	c=battle("eel")
	c.wet=2
	c.talent=45
	assert(play_card(c,"방전")==16 and c.wet==0 and c.block[0]==3)
	assert(play_card(c,"방전")==6)
	c.wet=2
	assert(play_card(c,"낙뢰")==21)
	c=battle("echo")
	c.energy=2
	assert(play_card(c,"반향타")==5)
	play_card(c,"물통",2)
	assert(play_card(c,"반향타")==12 and c.energy==1)
	assert(play_card(c,"반향타")==5 and c.energy==0)
	print("PASS 5 additional fruit abilities, skills, shared effects, timing and previews")
	quit()
