extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")

func _initialize():
	seed(1127)
	var store=Save.new()
	var count=0
	for chapter in range(2,6):
		for index in range(4):
			var l=Life.new()
			for i in range(3): l.choose(i)
			var t=Voyage.new(l)
			for stage in range(1,chapter):
				t.page="growth"
				t.advance(true)
			t.step=11
			t.boss=t.data.routesBoss[chapter-1][index].duplicate()
			t.boss[1]=roundi(t.boss[1]*[0,0,1.25,1.75,1.35,1.6][chapter])
			t.enter("보스")
			var c=t.fight()
			assert(c.echoes.support_hp==-1)
			c.enemy=floori(c.enemy_max*0.5)
			var ordinary=5 if c.kind=="분신 방어" else 0
			assert(c.enemy_guard_gain()==ordinary)
			c.end_turn()
			assert(c.echoes.phase==2 and c.echoes.support_hp==chapter and c.armor==ordinary)
			assert(c.enemy_guard_gain()==ordinary+chapter+2)
			c.end_turn()
			assert(c.armor==ordinary+chapter+2 and c.echoes.support_hp==chapter)
			c.actor=0
			c.energy=3
			c.hands[0]=["버티기","연속 베기"]
			c.play(0,0)
			assert(c.echoes.support_hp==chapter)
			c.play(0,0)
			assert(c.echoes.support_hp==chapter-1 and c.energy==1)
			var snap={"version":Save.VERSION,"origin":store.fields(l),"trip":store.fields(t),"combat":store.fields(c)}
			var packed=var_to_bytes(snap)
			var old=bytes_to_var(packed)
			old.combat.echoes.erase("support_hp")
			var legacy=store.decode(old)
			assert(legacy.size()==3 and legacy[2].enemy_guard_gain()==ordinary)
			legacy[2].end_turn()
			assert(not legacy[2].echoes.has("support_hp"))
			if chapter>=4:
				var skip=t.fight()
				skip.enemy=floori(skip.enemy_max*0.25)
				skip.end_turn()
				assert(skip.echoes.phase==3 and skip.echoes.support_hp==chapter)
			var loaded=store.decode(bytes_to_var(packed))
			assert(loaded.size()==3)
			c=loaded[2]
			assert(c.echoes.support_hp==chapter-1 and c.enemy_guard_gain()==ordinary+chapter+2)
			for invalid in [-2,chapter+1,"1"]:
				var bad=bytes_to_var(packed)
				bad.combat.echoes.support_hp=invalid
				assert(store.decode(bad).is_empty())
			for remaining in range(chapter-2,-1,-1):
				c.hands[0]=["베기"]
				c.energy=1
				c.play(0,0)
				assert(c.echoes.support_hp==remaining)
				assert(c.energy==(1 if remaining==0 else 0))
			assert(c.enemy_guard_gain()==ordinary)
			c.hands[0]=["베기"]
			c.play(0,0)
			assert(c.energy==0 and c.echoes.support_hp==0 and not c.finished())
			c.end_turn()
			assert(c.echoes.support_hp==0 and c.armor==ordinary and not c.finished())
			count+=1
	assert(count==16)
	print("PASS 16 boss support encounters, delayed guard, chip per attack, single payout, save validation")
	quit()
