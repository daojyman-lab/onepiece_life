# Run with --script test_balance.gd -- 100 110 (sample count, starting seed).
extends SceneTree
const Life = preload("res://childhood.gd")
const Voyage = preload("res://voyage.gd")
const Combat = preload("res://combat.gd")
const ROUTES = {
	"hunt":["강적","전투","인연","수련","상점","정비","보물","사건","보스"],
	"train":["인연","수련","상점","정비","보물","전투","사건","강적","보스"]
}
var unlock_level=1
var failure = ""
var mentor = -1
var companion = -1
# Compare -- 40 110 6 2 with -- 40 110 6 2 medic.
var medic=false
const HEAL_CARDS=["긴급 수술","응급 봉합","응급처치"]

func valid_totals(stats, samples):
	var expected = samples
	for s in stats:
		if s.reach!=expected or s.reach!=s.clear+s.losses: return false
		if s.clear>s.bosses or s.bosses>s.reach or s.battles<s.bosses: return false
		expected=s.clear
	return true

# Median uses the average of the two middle samples. P90 uses nearest rank.
func distribution(values):
	if values.is_empty(): return "-"
	var sorted = values.duplicate()
	sorted.sort()
	var n = sorted.size()
	var median = (sorted[floori((n-1)*0.5)]+sorted[floori(n*0.5)])*0.5
	return "%.1f/%d"%[median,sorted[ceili(n*0.9)-1]]

func _initialize():
	var fixture = [
		{"reach":3,"clear":2,"losses":1,"bosses":3,"battles":3},
		{"reach":2,"clear":0,"losses":2,"bosses":1,"battles":4},
		{"reach":0,"clear":0,"losses":0,"bosses":0,"battles":0}
	]
	assert(valid_totals(fixture,3))
	fixture[1].losses=1
	assert(not valid_totals(fixture,3))
	assert(distribution([])=="-" and distribution(range(1,11))=="5.5/9")
	var args = OS.get_cmdline_user_args()
	var samples = int(args[0]) if args.size()>0 else 100
	var start = int(args[1]) if args.size()>1 else 110
	if args.size()>2:
		mentor = int(args[2])
		if not Life.MENTORS.has(mentor):
			quit(1)
			return
		print("Mentor ",Life.MENTORS[mentor][0])
	if args.size()>3:
		companion=int(args[3])
		if companion not in range(4):
			quit(1)
			return
		print("Companion ",Life.FRIENDS[companion][0])
	if args.size()>4:
		if args[4]!="medic" or companion!=2:
			printerr("The optional medic policy requires companion 2.")
			quit(1)
			return
		medic=true
		print("Medic | triage, prescription, captain reroll")
	if samples<1:
		printerr("Expected a positive sample count")
		quit(1)
		return
	print("Balance | N per policy = ",samples," | starting seed = ",start)
	for route in ROUTES:
		for guard in [false,true]:
			var stats=[]
			for chapter in range(5):
				stats.append({"reach":0,"clear":0,"battles":0,"turns":0,"losses":0,"bosses":0,"boss_turns":0,"boss_hp":0,
					"damage":[],"boss_damage":[],"boss_lengths":[]})
			for i in range(samples):
				simulate(start+i*10000,route,guard,stats)
				if failure!="":
					printerr(route," ",guard," sample ",i," ",failure)
					quit(1)
					return
			if not valid_totals(stats,samples):
				printerr("Chapter totals disagree for ",route," ",guard)
				quit(1)
				return
			var means=[]
			var boss_means=[]
			var health=[]
			var rates=[]
			for s in stats:
				rates.append("%.1f%%"%(100.0*s.clear/s.reach) if s.reach else "-")
				boss_means.append("%.2f"%(float(s.boss_turns)/s.bosses) if s.bosses else "-")
				health.append("%.1f"%(float(s.boss_hp)/s.bosses) if s.bosses else "-")
				means.append("%.2f"%(float(s.turns)/s.battles) if s.battles else "-")
			print(route,"/", "guard" if guard else "rush",
				" | reached ",stats.map(func(s):return s.reach),
				" | cleared ",stats.map(func(s):return s.clear),
				" | clear/reached ",rates," | end/start %.1f%%"%(100.0*stats[-1].clear/samples),
				" | fights ",stats.map(func(s):return s.battles),
				" | turns/fight ",means," | turns/boss ",boss_means," | post-boss captain hp ",health,
				" | turns/boss median/p90 ",stats.map(func(s):return distribution(s.boss_lengths)),
				" | party damage/fight median/p90 ",stats.map(func(s):return distribution(s.damage)),
				" | party damage/boss median/p90 ",stats.map(func(s):return distribution(s.boss_damage)))
	print("PASS paired chapter accounting")
	quit()

func simulate(base,route,guard,stats):
	seed(base)
	var life=Life.new()
	life.card_level=unlock_level
	for j in range(3): life.choose(randi()%3)
	if mentor!=-1: life.choose_mentor(mentor)
	if companion>=0:
		life.choose_friend(companion)
		life.promise(false)
	var t=Voyage.new(life)
	if mentor!=-1 and t.decks[0][0]!=Life.MENTORS[mentor][1]:
		failure="mentor deck mismatch"
		return
	stats[0].reach+=1
	for step in range(250):
		var s=stats[t.chapter-1]
		# Keep the chapter layout and each encounter's initial shuffle paired
		# even when policies spend different amounts of time in combat.
		var key=base+t.chapter*1000+t.step*10
		match t.page:
			"fight":
				seed(key)
				var c=t.fight()
				if not c:
					failure="battle creation failed"
					return
				var damage_taken = 0
				while not c.finished():
					if c.turn>150:
						failure="battle stalled at "+str(key)
						return
					take_turn(c,guard)
					if failure!="": return
					# HP lost during the enemy phase includes poison, excludes card payments.
					var before = c.hp[0]+c.hp[1]
					c.end_turn()
					damage_taken+=before-c.hp[0]-c.hp[1]
				s.battles+=1
				s.damage.append(damage_taken)
				s.turns+=c.turn
				if t.chapter==1 or t.port=="보스":
					s.boss_lengths.append(c.turn)
					s.boss_damage.append(damage_taken)
					s.bosses+=1
					s.boss_turns+=c.turn
					s.boss_hp+=c.hp[0]
				if c.hp[0]<=0:
					s.losses+=1
					return
				seed(key+1)
				t.victory(c)
				if t.page in ["growth","ending"]: s.clear+=1
			"growth":
				seed(base+(t.chapter+1)*1000-1)
				t.advance(true)
				stats[t.chapter-1].reach+=1
			"map":
				for node in ROUTES[route]:
					if node in t.road[t.step]:
						t.enter(node)
						break
			"visit":
				match t.port:
					"인연": t.resolve(Voyage.Reunions.allowed(t,true))
					"상점": t.resolve(t.gold>=30)
					"정비":
						if 2 in t.roles: t.clinic()
						else: t.service("휴식")
						if t.page=="visit": t.service("수련")
						assert(t.page=="map")
					"사건": t.resolve(t.health[0]<t.maximum[0]-10 and t.gold>=10)
					_: t.resolve(true)
			"reward":
				if t.offers.is_empty(): t.resolve(false)
				else:
					seed(key+2)
					t.selected=randi()%t.offers.size()
					select_reward(t)
			"ending": return
			_:
				failure="unknown page "+t.page
				return
	failure="voyage stalled on "+t.page

func select_reward(t):
	preload("res://test_reward_policy.gd").take(t)

func patient_for(c,intent):
	var best=0
	var patient=-1
	for k in range(2):
		if c.hp[k]<=0: continue
		var missing=c.max_hp[k]-c.hp[k]
		if missing<3: continue
		var incoming=maxi(0,intent[1]*intent[2]-c.block[k]) if intent[0] in [k,2] else 0
		var priority=mini(11,missing)+(4 if k==0 else 0)
		if c.hp[k]<=incoming: priority+=40 if k==0 else 20
		if priority>best:
			best=priority
			patient=k
	return patient

func has_heal(c):
	for i in range(c.hands[c.actor].size()):
		if c.hands[c.actor][i] in HEAL_CARDS and c.can_play_at(c.actor,i): return true
	return false

func take_turn(c,guard):
	if medic and c.actor==1 and c.reroll:
		var patient=patient_for(c,c.plan())
		if patient<0 or not has_heal(c) or c.enemy<=18: c.roll()
	if c.can_activate(): c.activate()
	var intent=c.plan()
	c.target=0 if intent[0]==2 else intent[0]
	for play in range(80):
		if c.finished(): return
		var best=0.0
		var chosen=[]
		var patient=patient_for(c,intent) if medic else -1
		for k in [c.actor,2]:
			for i in range(c.hands[k].size()):
				var name=c.hands[k][i]
				if not c.can_play_at(k,i): continue
				var d=Combat.CARDS[name]
				var score=0.0
				if medic and d[1]>0 and c.preview_damage(k,name)>=c.enemy: score=120
				elif medic and name=="처방" and patient>=0 and has_heal(c): score=105
				elif medic and name in HEAL_CARDS:
					if patient>=0:
						var lethal=intent[0] in [patient,2] and c.hp[patient]+c.block[patient]<=intent[1]*intent[2]
						var urgent=lethal or c.hp[patient]*2<c.max_hp[patient]
						score=(94 if urgent else (47 if guard else 10))+(2 if d[0]==1 else 0)
				elif name in ["진단","기압 읽기","장전"]: score=98
				elif name=="납도" and c.energy>0: score=4
				elif name=="발도": score=100
				elif name=="빈틈 만들기": score=90
				elif name=="각오" and c.hp[c.actor]>12: score=80
				elif name=="표식탄" or (name=="순풍" and c.previous_skill): score=75
				elif name=="비구름" and not c.wet and "번개구름" in c.hands[c.actor]: score=70
				elif name in ["긴급 수술","응급 봉합","응급처치"] and c.hp[c.target]<=c.max_hp[c.target]-5: score=50 if guard else 8
				elif d[1]>0: score=20+float(d[1]*d[2])/maxf(0.25,d[0])
				elif d[3]>0 and (c.actor==c.target or name in ["엄호","공동 방어"]):
					var danger=intent[1]*intent[2]-c.block[c.target]
					if danger>0: score=60 if guard and danger>=6 and c.enemy>15 else 5
				elif name=="전투 준비": score=3
				if score>best:
					chosen=[k,i,patient if medic and name in HEAL_CARDS else c.target]
					best=score
		if chosen.is_empty(): return
		var original=c.target
		c.target=chosen[2]
		c.play(chosen[0],chosen[1])
		c.target=original
	failure="card loop"

