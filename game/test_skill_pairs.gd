extends SceneTree
const C=preload("res://combat.gd")
const S=C.Signatures.Skills
const Stats=preload("res://damage_stats.gd")

func _initialize():
	var shared=S.eligible(2,[],5,5)
	for trained in [false,true]:
		var values=[]
		var peak=[]
		var attempted=0
		for job in range(8):
			var actor=0 if job==7 else 1
			var roles=[-1,-1 if actor==0 else job]
			var pool=S.eligible(actor,roles,5,5)+shared
			for a in pool:
				for b in pool:
					if a==b: continue
					attempted+=1
					var c=C.new(null,[],[],roles,true)
					c.crew_roles=roles
					c.actor=actor
					c.turn=1
					c.chapter=5
					c.enemy=500
					c.enemy_max=500
					c.energy=3
					c.piles=[[],[],[]]
					c.piles[actor]=["베기","베기","베기","베기"]
					c.piles[2]=["엄호","엄호","엄호","엄호"]
					var owners=[]
					for name in [a,b]:
						var owner=2 if name in shared else actor
						owners.append(owner)
						c.hands[owner].append(name+("+" if trained else ""))
					for owner in owners:
						if not c.can_play_at(owner,0): break
						var name=c.hands[owner][0]
						var hp=c.enemy-c.preview_damage(owner,name)
						var expected=c.preview_guard(owner,0)
						if expected.is_empty(): expected=c.block.duplicate()
						var previous=c.used
						c.play(owner,0)
						if c.used!=previous+1 or c.enemy!=hp or c.block!=expected:
							printerr("Mismatch ",[job,a,b,name,expected,c.block,hp,c.enemy])
							quit(1)
							return
					if c.used==2:
						var damage=500-c.enemy
						if peak.is_empty() or damage>peak[0]: peak=[damage,job,a,b]
						values.append(damage)
		assert(attempted==8*49*48 and values.size()>10000)
		print("trained=",trained," attempts=",attempted," stats=",Stats.summarize(values,24)," peak=",peak)
	print("PASS role skill pairs, damage and guard")
	quit()
