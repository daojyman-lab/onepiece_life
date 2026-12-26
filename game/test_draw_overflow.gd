extends SceneTree

const Combat=preload("res://combat.gd")

func battle():
	var c=Combat.new()
	c.actor=1
	c.hands=[[],["베기","베기","베기","베기","베기","베기"],["엄호","엄호","엄호"]]
	c.piles=[[],[],[]]
	c.discard=[[],[],[]]
	c.block=[1,3]
	return c

func check(owner:int,mode:String):
	var c=battle()
	var other=3-owner
	var untouched=c.hands[other].duplicate()
	var deck=["강타","베기","버티기"] if owner==1 else ["공동 방어","엄호","물통"]
	c.piles[owner]=deck.duplicate()
	assert(c.draw(owner,3,false,mode)==1)
	assert(c.hands[1].size()+c.hands[2].size()==10)
	assert(c.hands[owner].back()==deck[2] and c.hands[other]==untouched)
	assert(c.discard[other].is_empty() and c.discard[0].is_empty())
	if mode=="stop":
		assert(c.piles[owner]==deck.slice(0,2) and c.discard[owner].is_empty())
		assert(c.draw(owner,1)==0 and c.piles[owner]==deck.slice(0,2))
	else:
		assert(c.piles[owner].is_empty() and c.discard[owner]==[deck[1],deck[0]])
	assert(c.block==[1,7 if mode=="guard" else 3])

func _initialize():
	seed(1839)
	for card in ["전투 준비","파도 방벽","긴급 인양"]:
		for size in range(4):
			var game=battle()
			game.actor=0
			game.hands[0]=[card,"베기","베기","베기","베기","베기","베기"]
			game.hands[1]=[]
			game.piles[0]=["강타","베기","버티기"].slice(0,size)
			var forecast=game.draw_preview(card)
			game.play(0,0)
			assert(game.hands[0].size()==6+forecast.gained)
			assert(game.block[0]==1+forecast.shield)
			assert(game.discard[0].size()==forecast.excess+int(card!="긴급 인양"))
			assert((card in game.ashes)==(card=="긴급 인양"))
			if size==2 and card=="파도 방벽": assert(game.block[0]==3)
	for owner in [1,2]:
		for mode in ["stop","discard","guard"]: check(owner,mode)
	var c=battle()
	c.talent=27
	c.piles[1]=["강타","베기","버티기"]
	assert(c.draw(2,3,true,"guard")==0)
	assert(c.block==[1,3] and not c.echoes.has("talent_draw"))
	assert(c.draw(1,1)==1 and not c.echoes.has("talent_draw"))
	assert(c.draw(2,3,true,"guard")==0 and c.block==[1,3])
	c.piles[2]=["엄호","공동 방어","물통"]
	assert(c.draw(2,1,true)==0 and not c.echoes.has("talent_draw"))
	assert(c.draw(2,1,true,"guard")==0 and c.block==[1,5])
	assert(not c.echoes.has("talent_draw") and c.discard[2]==["물통"])
	c.hands[1].resize(3)
	c.draw(2,1,true)
	assert(c.echoes.get("talent_draw",false))
	assert(c.hands[1].size()==4 and c.hands[1].back()=="베기")
	assert(c.hands[2].size()==4 and c.hands[2].back()=="공동 방어")
	assert(c.draw(2,1,true)==1 and c.hands[1].size()==4 and c.hands[2].size()==5)
	print("PASS combined hand cap, overflow destination, guard and talent draw eligibility")
	quit()
