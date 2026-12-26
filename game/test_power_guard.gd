extends SceneTree

const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")

func battle(power:String):
	var c=Combat.new()
	c.actor=1
	c.hands=[[],[],[]]
	c.piles=[[],[],[]]
	c.discard=[[],[],[]]
	c.block=[2,1]
	c.echoes.powers={power:1}
	return c

func check(c,owner:int,card:String,gain:Array):
	c.hands[owner].append(card)
	var index=c.hands[owner].size()-1
	assert(c.can_play_at(owner,index),card)
	var store=Save.new()
	var snapshot=var_to_bytes(store.fields(c))
	var expected=[c.block[0]+gain[0],c.block[1]+gain[1]]
	seed(719)
	var next_random=randi()
	seed(719)
	var preview=c.preview_guard(owner,index)
	assert(preview==expected and c.preview_guard(owner,index)==expected,card)
	assert(snapshot==var_to_bytes(store.fields(c)) and randi()==next_random,card)
	c.play(owner,index)
	assert(c.block==preview,card)

func _initialize():
	var c=battle("연타 뒤의 호흡")
	check(c,1,"연환권",[0,6])
	c=battle("세 번째 버팀목")
	c.used=2
	c.echoes.powers["겹쳐 댄 판재"]=1
	check(c,1,"버티기",[6,12])
	check(c,1,"버티기",[0,6])
	c=battle("마지막 배식")
	c.energy=1
	check(c,1,"철판 방어",[3,10])
	c=battle("잔해 덧대기")
	c.echoes.powers["교차 엄호"]=-1
	check(c,2,"조명탄",[4,8])
	assert(c.ashes==["조명탄"])
	c=battle("폭풍 대피령")
	c.used=2
	c.discard[1]=["돌풍","비구름","번개구름","풍벽"]
	check(c,1,"전투 준비",[3,3])
	assert(c.hands[1].size()==3 and c.piles[1].size()==1)
	c=battle("칼집의 반동")
	check(c,1,"흘리기",[0,8])
	c=battle("함대 일제 전개")
	c.actor=0
	c.echoes.powers["함대 일제 전개"]=0
	check(c,0,"철벽 돌파",[14,5])
	c=battle("함대 일제 전개")
	c.echoes.replay_source="철벽 돌파"
	c.echoes.last_x=3
	check(c,2,"기억의 파도",[5,14])
	print("PASS power guard previews, stacked triggers, reshuffle and RNG preservation")
	quit()
