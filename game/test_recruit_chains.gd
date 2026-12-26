extends "res://test_crew_balance.gd"
const Skills=preload("res://role_skills.gd")
var offers={}
var equipped={}
var played={}
var by_role={}

func prepare_profile(life):
	life.card_level=5
	life.crew_level=13

func choose_reward(t):
	var options=[]
	for i in range(t.offers.size()):
		var offer=t.offers[i]
		var key=offer[1]
		var id=Skills.ids.get(key,-1)
		if id<Skills.ADVANCED.size() or id>=Skills.ADVANCED.size()+Skills.CHAIN.size(): continue
		var owner=offer[0]
		var role=Skills.job_of(id)
		assert(role==(7 if owner==0 else (8 if owner==2 else t.roles[owner])))
		assert(t.chapter>=Skills.chapter_of(id))
		offers[key]=offers.get(key,0)+1
		options.append(i)
	if options.is_empty():
		t.resolve(false)
		return
	t.selected=options.pick_random()
	var pick=t.offers[t.selected]
	var name=pick[1]
	var slot=pick[0]
	var replacement=1
	if not fixed_slot:
		# Keep earlier skills when a duplicate starter can be replaced instead.
		var deck=t.decks[slot]
		for i in range(1,deck.size()):
			if deck.count(deck[i])>1 and not t.reward_preview(t.selected,i).is_empty():
				replacement=i
				break
	preload("res://test_reward_policy.gd").take(t,replacement)
	if t.decks[slot][replacement]==name:
		equipped[name]=equipped.get(name,0)+1

var buy_setups=false
var purchases={}
func shop_setup(t):
	if not buy_setups or t.shop_locked() or t.gold<Voyage.Market.price(t,20,"card"): return false
	for card in t.shop_cards():
		if card not in Combat.Signatures.SETUPS: continue
		var slot=-1
		for i in range(t.decks[2].size()):
			if t.decks[2].count(t.decks[2][i])>1 and i!=1:
				slot=i
				break
		if slot<0: return false
		t.buy_card(card)
		assert(t.page=="map" and t.reserve[2].back()==card)
		t.page="inventory"
		t.inventory_owner=2
		t.bag_slot=t.reserve[2].size()-1
		t.exchange(slot)
		assert(t.decks[2][slot]==card)
		t.page="map"
		purchases[card]=purchases.get(card,0)+1
		return true
	return false

var available={}
var ready={}
var fixed_slot=true
var prioritize=false
var plan_pairs=false

func planned_score(c,owner,index,score):
	for target in [c.actor,2]:
		for slot in range(c.hands[target].size()):
			var card=c.hands[target][slot]
			if card not in Combat.Signatures.specs: continue
			if Combat.Signatures.specs[card][5] not in ["exposed","wet","weak","oil","marked"]: continue
			if target==owner and slot==index:
				if Combat.Signatures.active(c,card,c.price(owner,index)): return score+200
			elif c.hands[owner][index] in Combat.Signatures.SETUPS or c.hands[owner][index] in Combat.Signatures.specs or c.hands[owner][index]=="돌풍":
				var plan=c.chain_plan(target,slot)
				if plan and plan.shortfall==0 and plan.owner==owner and plan.index==index: return score+120
	return score

func card_priority(c,owner,index,score):
	if plan_pairs: score=planned_score(c,owner,index,score)
	var card=c.hands[owner][index]
	var id=Skills.ids.get(card.trim_suffix("+"),-1)
	if id<Skills.ADVANCED.size() or id>=Skills.ADVANCED.size()+Skills.CHAIN.size(): return score
	var key=card.trim_suffix("+")
	available[key]=available.get(key,0)+1
	var active=Combat.Signatures.active(c,card,c.price(owner,index))
	if active: ready[key]=ready.get(key,0)+1
	if not prioritize: return score
	return score+(200 if active else 110)

var triggered={}
var recruits={}
func play_choice(c,owner,index):
	var key=c.hands[owner][index]
	var name=key.trim_suffix("+")
	var id=Skills.ids.get(name,-1)
	if id<Skills.ADVANCED.size() or id>=Skills.ADVANCED.size()+Skills.CHAIN.size():
		super.play_choice(c,owner,index)
		return
	var before=c.echoes.get("plays",{}).get(key,0)
	var active=Combat.Signatures.active(c,key,c.price(owner,index))
	super.play_choice(c,owner,index)
	assert(c.echoes.plays[key]>before)
	played[name]=played.get(name,0)+1
	if owner>=3: recruits[name]=recruits.get(name,0)+1
	if active: triggered[name]=triggered.get(name,0)+1
	var role=Skills.NAMES[Skills.job_of(id)]
	by_role[role]=by_role.get(role,0)+1

func _initialize():
	var args=OS.get_cmdline_user_args()
	var runs=int(args[0]) if args.size() else 200
	var first=int(args[1]) if args.size()>1 else 110
	fixed_slot="duplicates" not in args
	buy_setups="shop" in args
	plan_pairs="pairs" in args
	prioritize="focus" in args
	print("plan pairs=",plan_pairs," chain priority=",prioritize," fixed slot=",fixed_slot)
	assert(runs>0)
	var s={"clears":[0,0,0,0,0],"lost":[0,0,0,0,0],"full":0,"hires":0,"actions":0,"turns":0,"fights":0,"max_turn":0}
	for i in range(runs):
		simulate(first+i*10000,4,s)
	var reached=runs
	for j in range(5):
		assert(reached==s.clears[j]+s.lost[j])
		reached=s.clears[j]
	for name in equipped: assert(equipped[name]<=offers[name])
	for name in played: assert(name in equipped)
	print("shop purchases=",purchases)
	print("clears=",s.clears," hires=",s.hires," offered/equipped/played=", [offers.size(),equipped.size(),played.size()]," plays=",by_role)
	print("unplayed=",Skills.CHAIN.filter(func(r):return r[0] not in played).map(func(r):return r[0]))
	print("recruited skills=",recruits.size()," triggers=",triggered.size()," inactive=",Skills.CHAIN.filter(func(r):return r[0] not in triggered).map(func(r):return r[0]))
	for row in Skills.CHAIN:
		var key=row[0]
		if key not in triggered:
			print(key," equips/affordable decisions/ready decisions/plays=",[equipped.get(key,0),available.get(key,0),ready.get(key,0),played.get(key,0)])
	if runs>=1000 and first==110: assert(played.size()==Skills.CHAIN.size())
	if runs>=200 and first==110: assert(by_role.size()==9 and recruits.size()>=12)
	print("PASS recruited crew chain coverage")
	quit()
