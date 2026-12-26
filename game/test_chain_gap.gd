extends SceneTree

const Combat=preload("res://combat.gd")

func check_gap(c,card:String,missing:int):
	var text=c.chain_gap(card)
	if missing==0:
		assert(text.is_empty(),card)
	else:
		assert(str(missing) in text and RegEx.create_from_string("[가-힣]").search(text)!=null,card+" "+text)

func _initialize():
	var c=Combat.new()
	c.actor=1
	c.hands=[[],["일섬 되감기","폭풍 뒤의 순풍","다섯 번째 접시"],[]]
	assert(c.chain_gap("베기")=="" and c.chain_gap("엄호")=="")
	for i in range(6):
		c.hits=i
		check_gap(c,"일섬 되감기",maxi(0,4-i))
		c.used=i
		check_gap(c,"다섯 번째 접시",maxi(0,4-i))
	for i in range(4):
		check_gap(c,"폭풍 뒤의 순풍",maxi(0,2-i))
		c.hands[2].append("엄호")
	print("PASS chain deficits for hits, plays and shared hand size")
	quit()
