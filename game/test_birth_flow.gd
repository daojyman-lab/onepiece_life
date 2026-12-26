extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")
func _initialize():
	seed(302)
	var l=Life.new()
	l.begin(0)
	var pair=[l.background,l.talent]
	l.begin(1)
	assert(pair==[l.background,l.talent])
	for j in range(3): l.choose(0)
	l.gift=""
	var checked=0
	for bg in Life.Birth.BACKGROUNDS:
		for talent in Life.Birth.COMMON+Life.Birth.RARE+Life.Birth.SPECIAL:
			l.background=bg
			l.talent=talent
			assert(not l.birth_text().is_empty())
			var t=Voyage.new(l)
			var c=t.fight()
			assert(c.hp==t.maximum and c.birth==bg)
			assert(c.energy==(4 if bg==7 else 3)+int(talent in [94,97]))
			assert(c.hands[c.actor].size()==4+{82:1,96:2}.get(talent,0))
			assert(c.block[0]==(4 if bg==2 else 0)+{20:5,89:6}.get(talent,0))
			assert(t.gold=={3:15,21:20}.get(bg,0)+(80 if talent==98 else 0))
			assert(c.wet==(2 if bg==12 or talent==44 else 0))
			assert(c.oil==(2 if talent==53 else 0))
			var save=Save.new()
			var data={"version":1,"origin":save.fields(l),"trip":save.fields(t),"combat":save.fields(c)}
			var loaded=save.decode(data)
			assert(loaded[0].talent==talent and loaded[2].birth==bg and loaded[2].talent==talent)
			c.enemy=0
			var old=t.maximum[0]
			t.victory(c)
			t.advance(true)
			assert(t.maximum[0]==old+5+(2 if talent==91 else 0))
			t.enter("선술집")
			assert(t.candidates.size()==2+int(bg==16)+int(talent==34))
			t.choose_recruit(t.candidates[0])
			old=t.maximum[0]
			t.sign_on()
			assert(t.maximum[0]==old+(1 if talent==90 else 0))
			t.road[t.step]=["정비"]
			t.enter("정비")
			old=t.maximum[0]
			assert(t.rest_amount()==(28 if bg==6 else 24)+4*int(talent==55))
			t.resolve(true)
			assert(t.maximum[0]==old+(2 if talent==54 else 0))
			assert(t.rest_amount()==24+4*int(talent==55))
			checked+=1
	assert(checked==3000)
	print("PASS 3000 birth combinations, first combat, reload, first recruitment and rest")
	quit()
