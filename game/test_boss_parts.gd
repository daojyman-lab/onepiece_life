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
			var limit=2 if chapter<4 else 3
			assert(t.page=="fight" and c.echoes.part_hp==limit)
			c.energy=0
			assert(not Combat.Parts.can_strike(c))
			Combat.Parts.strike(c)
			assert(c.echoes.part_hp==limit and c.energy==0)
			c.energy=3
			for i in range(limit):
				var before=c.plan()
				var energy=c.energy
				var enemy=c.enemy
				assert(Combat.Parts.can_strike(c))
				Combat.Parts.strike(c)
				assert(c.echoes.part_hp==limit-i-1 and c.echoes.part_turn==c.turn)
				assert(c.energy==energy-1 and c.enemy==enemy and not Combat.Parts.can_strike(c))
				Combat.Parts.strike(c)
				assert(c.energy==energy-1 and c.echoes.part_hp==limit-i-1)
				var expected=before.duplicate()
				if i==limit-1: expected[2]=maxi(1,before[2]-2)
				assert(c.plan()==expected)
				if i==0 or i==limit-1:
					var snap={"version":Save.VERSION,"origin":store.fields(l),"trip":store.fields(t),"combat":store.fields(c)}
					var packed=var_to_bytes(snap)
					var loaded=store.decode(bytes_to_var(packed))
					assert(loaded.size()==3)
					c=loaded[2]
					assert(c.echoes.part_hp==limit-i-1 and c.echoes.part_turn==c.turn)
					assert(not Combat.Parts.can_strike(c) and c.plan()==expected)
					for invalid in [-1,limit+1,"1"]:
						var bad=bytes_to_var(packed)
						bad.combat.echoes.part_hp=invalid
						assert(store.decode(bad).is_empty())
				var hp=c.hp.duplicate()
				var guard=c.block.duplicate()
				c.end_turn()
				for k in range(2):
					if expected[0] in [2,k]: hp[k]-=maxi(0,expected[1]*expected[2]-guard[k])
				assert(c.hp==hp and not c.finished(),str([chapter,index,i,c.hp,hp,expected,c.echoes]))
			assert(c.echoes.part_hp==0 and not Combat.Parts.can_strike(c))
			var base=c.base_plan()
			assert(c.plan()==[base[0],base[1],maxi(1,base[2]-2)])
			count+=1
	assert(count==16)
	var dodge=Combat.new()
	dodge.chapter=4
	dodge.kind="강공"
	dodge.echoes={"part_hp":0,"part_turn":3,"haki":{0:["견문색"]}}
	dodge.turn=4
	assert(dodge.before_dodge()==[0,1,8] and dodge.plan()==[0,1,0])
	var health=dodge.hp[0]
	dodge.end_turn()
	assert(dodge.hp[0]==health and 0 in dodge.echoes.dodged)
	assert(Combat.Parts.modify(dodge,[0,0,0])==[0,0,0])
	assert(Combat.Parts.modify(dodge,[0,3,2])==[0,3,1])
	print("PASS 16 voyage bosses, limited strikes, break timing, damage, restore and forged part HP")
	quit()

