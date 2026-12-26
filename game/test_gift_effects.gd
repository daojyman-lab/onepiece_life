extends SceneTree
const Life = preload("res://childhood.gd")
const Voyage = preload("res://voyage.gd")
const Save = preload("res://checkpoint.gd")

func _initialize():
	for gift in Life.GIFTS:
		var l = Life.new()
		l.gift_options=Life.GIFTS.keys()
		l.gift_options.erase(gift)
		l.gift_options=l.gift_options.slice(0,3)
		l.gift_options[0]=gift
		l.choose_gift(0)
		for i in range(3): l.choose(i)
		var t=Voyage.new(l)
		assert(t.gold=={"봉인된 금고":100,"백지 수표":200,"대금 영수증":150}.get(gift,0))
		assert(t.maximum[0]==42+l.stats["최대 체력"]+{"깨진 모래병":-4,"단단한 조개":6}.get(gift,0))
		for chapter in [1,2]:
			var c=t.fight()
			assert(c.energy==(4 if gift=="깨진 모래병" or "비상 식량통" in t.relics else 3))
			assert(c.echoes.gift==gift)
			if gift=="파도 유리": assert(c.wet==2)
			assert(c.block[0]==(3 if gift=="붉은 끈" else 0))
			var store=Save.new()
			var saved={"version":1,"origin":store.fields(l),"trip":store.fields(t),"combat":store.fields(c)}
			var loaded=store.decode(saved)
			assert(loaded[0].gift==gift and loaded[2].bonus_roll==c.bonus_roll)
			for extra in range(l.stats["집중"]):
				c.roll()
				assert(c.reroll)
			c.roll()
			assert(c.reroll==(gift=="종이 갈매기"))
			c.roll()
			assert(not c.reroll)
			c.end_turn()
			assert(c.energy==3 and c.block[0]==0)
			c.enemy=0
			t.victory(c)
			if chapter==1:
				t.advance(true)
				t.enter("전투")
			else:
				t.resolve(false)
				t.road[t.step]=["강적"]
				t.enter("강적")
				assert(not t.fight().bonus_roll)
	print("PASS 30 starting gifts, reload, first battle and chapter resets")
	quit()
