# Godot --script test_crew_balance.gd -- 40 110
# Expansion relics are pre-granted in the seven-person scenario to isolate
# the effects of recruiting, rather than the cost of finding the relics.
extends SceneTree
const Life = preload("res://childhood.gd")
const Voyage = preload("res://voyage.gd")
const Combat = preload("res://combat.gd")
const EXPANSION = ["승선 명부","해적단 깃발","대형 식탁"]
const ROUTE = ["선술집","인연","수련","상점","정비","보물","전투","사건","강적","보스"]

func _initialize():
	var args = OS.get_cmdline_user_args()
	var runs = int(args[0]) if args.size()>0 else 40
	var first_seed = int(args[1]) if args.size()>1 else 110
	assert(runs>0 and Voyage.JOBS.size()==Combat.ROLE_DECK.size())
	for limit in [4,7]:
		var s={"clears":[0,0,0,0,0],"lost":[0,0,0,0,0],"full":0,"hires":0,"actions":0,"turns":0,"fights":0,"max_turn":0}
		for i in range(runs):
			simulate(first_seed+i*10000,limit,s)
		var reached = runs
		for j in range(5):
			assert(reached==s.clears[j]+s.lost[j])
			reached=s.clears[j]
		assert(s.full>0 and s.actions>0 and s.hires>=s.full*(limit-2))
		print("Crew ",limit," | runs ",runs," | full crew runs ",s.full," | hires ",s.hires,
			" | chapters cleared ",s.clears," | full crew turns ",s.actions,
			" | mean turns %.2f"% (float(s.turns)/s.fights)," | max turns ",s.max_turn)
	print("PASS paired recruitment voyages")
	quit()

func simulate(base:int,limit:int,s):
	seed(base)
	var life=Life.new()
	prepare_profile(life)
	for i in range(3): life.choose(randi()%3)
	life.choose_mentor(6)
	life.choose_friend(randi()%4)
	life.promise(false)
	var t=Voyage.new(life)
	if limit==7: t.relics.append_array(EXPANSION)
	assert(t.capacity()+1==limit)
	for step in range(200):
		# Pair the layout, inn candidates and encounter shuffles across runs.
		var key=base+t.chapter*1000+t.step*10
		match t.page:
			"fight":
				seed(key)
				var c=t.fight()
				s.fights+=1
				while not c.finished():
					assert(c.actor in t.crew() and c.actor in c.living())
					assert(c.hp.size()==t.health.size() and c.hands.size()==t.decks.size())
					assert(c.turn<=120)
					if t.crew().size()==limit: s.actions+=1
					take_turn(c)
					c.end_turn()
				s.turns+=c.turn
				s.max_turn=maxi(s.max_turn,c.turn)
				if c.hp[0]<=0:
					observe_defeat(t,c)
					s.lost[t.chapter-1]+=1
					return
				seed(key+1)
				t.victory(c)
				observe_victory(t,c)
				if t.page in ["ending","growth"]: s.clears[t.chapter-1]+=1
			"growth":
				seed(base+(t.chapter+1)*1000-1)
				advance_crew(t,s,key)
			"map":
				seed(key+2)
				for node in ROUTE:
					if node in t.road[t.step]:
						t.enter(node)
						break
				assert(t.page!="map")
			"reward":
				choose_reward(t)
			"visit":
				if t.port=="선술집":
					var before=t.crew().size()
					if before==limit:
						t.resolve(false)
						assert(t.crew().size()==before)
					else:
						assert(not t.candidates.is_empty())
						var role=t.candidates.front()
						assert(role not in t.roles)
						var preview=t.candidate_deck(role)
						t.choose_recruit(t.candidates.front())
						t.sign_on()
						assert(t.crew().size()==before+1 and t.roles.back()==role)
						assert(t.decks.back()==preview and preview.size()==8 and preview[0]==Combat.ROLE_DECK[role][0])
						assert(t.items.gear.size()==t.health.size() and t.roles.size()==t.health.size())
						s.hires+=1
						if t.crew().size()==limit: s.full+=1
					assert(t.page=="map")
				elif t.port=="상점" and shop_setup(t):
					assert(t.page=="map")
				elif t.port=="정비":
					t.service("의무실" if 2 in t.roles else "휴식")
					if t.page=="visit": t.service("수련")
					assert(t.page=="map")
				else:
					t.resolve(Voyage.Reunions.allowed(t,true) if t.port=="인연" else t.gold>=30 or t.port not in ["사건","상점"])
			"ending":
				assert(t.crew().size()==limit and t.chapter==5)
				return
			_:
				assert(false,t.page)
	assert(false,"voyage stalled")

func shop_setup(_t):
	return false

func observe_defeat(_t,_c):
	pass

func observe_victory(_t,_c):
	pass

func prepare_profile(_life):
	pass

func choose_reward(t):
	t.resolve(false)

func advance_crew(t,_stats,_key):
	t.advance(true)

func take_turn(c):
	if c.can_activate(): c.activate()
	var target=c.plan()[0]
	c.target=0 if target==2 else target
	for j in range(60):
		if c.finished(): return
		var pick=[]
		var best=0.0
		for k in [c.actor,2]:
			for i in range(c.hands[k].size()):
				if not c.can_play_at(k,i): continue
				var card=c.hands[k][i]
				var score=0.0
				if card=="발도": score=100
				elif card in ["표식탄","빈틈 만들기"]: score=90
				elif card=="순풍" and c.previous_skill: score=80
				elif Combat.CARDS[card][1]>0: score=10+float(c.preview_damage(k,card))/maxf(0.25,c.price(k,i))
				elif card in ["긴급 수술","응급 봉합"] and c.hp[c.target]+5<=c.max_hp[c.target]: score=8
				elif Combat.CARDS[card][3]>0: score=5
				score=card_priority(c,k,i,score)
				if score>best:
					pick=[k,i]
					best=score
		if pick.is_empty(): return
		play_choice(c,pick[0],pick[1])
	assert(false,"turn stalled")

func card_priority(_c,_owner,_index,score):
	return score

func play_choice(c,owner,index):
	c.play(owner,index)
