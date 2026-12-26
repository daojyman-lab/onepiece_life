extends SceneTree

const Awakening=preload("res://awakening.gd")

func check_preview(t,owner,expected):
	var snapshot=var_to_bytes(t)
	assert(Awakening.preview(t,owner)==expected)
	assert(Awakening.preview(t,owner)==expected)
	assert(snapshot==var_to_bytes(t))

func _initialize():
	var t={"life":{"talent":92},"boons":{},"gold":17,
		"decks":[["베기"],["강타"],["엄호"],["독침","강타"]],"reserve":[["베기"]]}
	var before=t.decks.duplicate(true)
	for invalid in [-1,2,4]:
		check_preview(t,invalid,{})
		assert(Awakening.apply(t,invalid)=="")
	t.life.talent=91
	check_preview(t,1,{})
	assert(Awakening.apply(t,1)=="" and t.boons.is_empty() and t.decks==before)
	t.life.talent=92
	for k in [3,0,2,1]:
		var slot=1 if k==3 else 0
		var expected=t.decks.duplicate(true)
		expected[k][slot]+="+"
		check_preview(t,3,{"owner":k,"slot":slot,"card":t.decks[k][slot],"upgraded":expected[k][slot]})
		assert(Awakening.apply(t,3)==expected[k][slot])
		check_preview(t,0,{})
		assert(t.boons.awakening_used==1 and Awakening.apply(t,0)=="")
		assert(t.decks==expected and t.reserve==[["베기"]] and t.gold==17)
		t.boons.clear()
	check_preview(t,3,{})
	assert(Awakening.apply(t,3)=="" and t.boons.has("awakening_used"))
	t.decks[0].append("강타")
	check_preview(t,0,{})
	assert(Awakening.apply(t,0)=="" and t.decks[0].back()=="강타")
	t.boons.clear()
	t.decks=[["베기"],["검집 밀치기"],["엄호"]]
	check_preview(t,1,{"owner":1,"slot":0,"card":"검집 밀치기","upgraded":"검집 밀치기+"})
	assert(Awakening.apply(t,1)=="검집 밀치기+" and t.decks[0]==["베기"])
	print("PASS awakening priority, one use, no eligible card and unchanged reserve")
	quit()
