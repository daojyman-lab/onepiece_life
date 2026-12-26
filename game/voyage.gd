extends RefCounted
const Events = preload("res://events.gd")
const Reunions = preload("res://reunion_effects.gd")
var journal=[]
var boons={}
const Market=preload("res://market.gd")
const Relics = preload("res://relics.gd")
var relics = []
var stock = []
var serviced = []
const Armory = preload("res://armory.gd")
const Combat = preload("res://combat.gd")
var data = JSON.parse_string(FileAccess.get_file_as_string("res://routes.json"))
var chapter = 1
var step = 0
var road = []
var health = []
var maximum = []
var gold = 0
var first_fight = true
var strength = 0
var defense = 0
var boss = []
var foe = []
var port = ""
var page = "fight"
var history = []
var victories = []
var links = {}
var events = []
var decks = Combat.START.duplicate(true)
var reserve = [[],[],[]]
var offers = []
var selected = -1
var life
var items = {}
var cache_step = -1
var found = ""
var weapon_owner = 0
var roles = []
var candidates = []
var recruit_id = -1
var farewell = -1

func _init(origin):
	data.adventures.append_array(Events.EXTRA)
	life = origin
	roles=[-1,life.friend_id if life.friend_id>=0 else 1]
	items = Armory.initial(life.friend_id)
	if life.friend_id>=0:
		decks[1]=Combat.ROLE_DECK[life.friend_id].duplicate()
	if life.mentor!=-1:
		decks[0][0]=life.MENTORS[life.mentor][1]
	maximum = [42+life.stats["최대 체력"],30]
	if life.gift=="깨진 모래병": maximum[0]-=4
	if life.gift=="봉인된 금고": gold=100
	maximum[0]+={0:2,13:3}.get(life.background,0)+{59:5,96:-3}.get(life.talent,0)
	if life.talent==98: gold+=80
	gold+={3:15,21:20}.get(life.background,0)
	if life.background==15: maximum[1]+=2
	if life.gift=="꽃잎 주머니": maximum[1]+=5
	health = maximum.duplicate()
	match life.gift:
		"물결 동전","두꺼운 붕대","단단한 조개": Relics.grant(self,life.gift)
		"금이 간 망원경": Relics.grant(self,["교대 종","비상 식량통","은빛 나침반"].pick_random())
		"훈련 목검":
			var slot=decks[0].find("베기",1)
			if slot>=1: decks[0][slot]="베기+"
		"수선 가위":
			var slot=decks[2].find("엄호")
			if slot>=0: decks[2][slot]="엄호+"
		"대금 영수증": gold+=150
		"백지 수표":
			gold+=200
			boons.unpaid=3
	if life.ascension>=7: health[0]=maxi(1,health[0]-5)
	foe = [life.data.bosses[life.boss],45,"출항"]

func fight():
	var c = Combat.new(life,health,decks,roles)
	c.enemy_max = int(foe[1])
	c.mentor = life.mentor
	c.max_hp = maximum.duplicate()
	for k in crew(): c.weapon_bonus[k]=Armory.bonus(items.gear[k])
	match life.gift:
		"붉은 끈": c.block[0]+=3
		"깨진 모래병": c.energy+=1
		"종이 갈매기": c.bonus_roll=first_fight
	if chapter > 1:
		c.boss = -1
		c.chapter = chapter
		c.kind = foe[2]
		c.enemy = int(foe[1])
		c.hp = health.duplicate()
		c.power += strength
		c.lead += strength
		c.guard += defense

	for k in boons.get("year_guard",[]):
		if k in c.living(): c.block[k]+=3
	Relics.start(self,c)
	Reunions.start(self,c)
	var relay=Relics.Relay.owned(relics)
	if relay: c.echoes.relay_relics=relay
	var conditional=Armory.conditional(items)
	if not conditional.is_empty(): c.echoes.conditional_weapons=conditional
	c.echoes.ascension=life.ascension
	if chapter==1 or port=="보스": c.echoes.boss_resist=true
	if chapter>=2 and port=="보스":
		c.echoes.phase=1
		if not boons.has("trial_id"):
			Combat.Parts.setup(c)
			Combat.Support.setup(c)
	c.birth=life.background
	c.talent=life.talent
	if life.stats["집중"]>0: c.echoes.reroll=c.echoes.get("reroll",0)+life.stats["집중"]
	if not victories.is_empty():
		if life.talent==9: c.echoes.chase=true
		if life.talent==76: c.energy+=1
	if c.birth==1: c.cover_bonus+=1
	if c.birth==5: c.slash_bonus+=1
	if chapter==1:
		match c.birth:
			2: c.block[0]+=4
			7: c.energy+=1
			12: c.wet=2
			19: c.block[1]+=4
			22: c.vulnerable=true
			23: c.weak=1
			28: c.echoes.reroll=c.echoes.get("reroll",0)+1
	match life.talent:
		20: c.block[0]+=5
		38:
			if c.living().size()>=3:
				for k in c.living(): c.block[k]+=2
		44: c.wet=2
		53: c.oil=2
		72:
			if port=="강적": c.block[0]+=5
		82: c.draw(c.actor,1)
		96: c.draw(c.actor,2)
	preload("res://opening_traits.gd").apply(self,c)
	if port=="재회전": preload("res://year_flow.gd").prepare(c)
	c.echoes.turn_damage={}
	return c

func relic_count():
	return relics.size()+int(life.gift!="" and life.gift not in relics)

func elite_mark():
	return "%d장 첫 강적 격파" % chapter

func victory(c):
	if port=="재회전": return
	if boons.has("trial_id"): return
	if page!="fight" or c.enemy>0 or c.hp[0]<=0:
		return
	if boons.has("aftershock"):
		boons.aftershock-=1
		if boons.aftershock==0:
			decks[0].erase("후유증")
			boons.erase("aftershock")
			history.append("저주 해제 · 후유증")
	for card in c.echoes.get("plays",{}):
		if not boons.has("plays"): boons.plays={}
		boons.plays[card]=boons.plays.get(card,0)+c.echoes.plays[card]
	preload("res://turn_damage.gd").victory(self,c)
	Reunions.won(self)
	first_fight=false
	health = c.hp.duplicate()
	if life.talent==60: heal(2)
	history.append(foe[0])
	victories.append([chapter,foe[0],c.turn,chapter==1 or port=="보스"])
	if boons.get("unpaid",0)>0:
		boons.unpaid-=1
	else:
		gold += 35 if port=="강적" else 20
		if port=="전투" and "물결 동전" in relics: gold+=2
		if port=="전투" and life.talent==66: gold+=2
	Relics.Victory.apply(self,c)
	if port=="강적":
		uncover()
		var count=1
		if not boons.has("elite_relic"):
			boons.elite_relic=1
			count+=int(life.talent==67)+int(life.gift=="길잡이 종")
		boons.loot=[]
		for key in Relics.offer(relics,count):
			if Relics.grant(self,key):
				boons.loot.append(key)
				history.append("유물 획득 · "+key)
	if port=="강적" and elite_mark() not in history:
		history.append(elite_mark())
		strength += 1
	if chapter==1 or port=="보스":
		if life.talent==91: maximum[0]+=2
		page = "ending" if chapter==5 else "growth"
	else:
		page = "reward"
		selected = -1
		offers.clear()
		var pools = [["속공","전투 준비","방패 돌진"],["연속 베기","발도","받아넘기기"],["빈틈 만들기","비상식량","투척"]]
		for k in range(3,decks.size()): pools.append([])
		for k in crew().slice(1):
			if k!=1 or life.friend_id>=0 or roles[k]!=1:
				pools[k]=Combat.ROLE_POOL[roles[k]].duplicate()
			if chapter>=3:
				match roles[k]:
					0: pools[k].append("우박")
					1: pools[k].append("칼날 춤")
					2: pools[k].append("독침")
					3: pools[k].append_array(["냉각탄","조준경"])
		if chapter>=2:
			pools[0].append_array(["얼음 송곳","독침","칼날 춤","예비 동력"])
			pools[2].append_array(["물통","쇠약 가루","뒤늦은 지원"])
		if chapter>=3:
			pools[0].append_array(["각오","결산","우박","긴 호흡"])
			pools[2].append_array(["독병","집중 포화","격리","화덕"])
		if chapter>=4: pools[2].append_array(["검은 계약","잔향"])
		for k in range(decks.size()):
			pools[k].append_array(preload("res://card_unlocks.gd").eligible(k,life.card_level,chapter))
			pools[k].append_array(preload("res://role_skills.gd").eligible(k,roles,life.card_level,chapter))
			pools[k].append_array(Combat.RolePowers.eligible(k,roles,life.card_level,chapter))
			var choices = pools[k].filter(func(n):
				if n in Combat.Signatures.Skills.ids and (n+"+" in decks[k] or n+"+" in reserve[k]): return false
				return n not in decks[k] and n not in reserve[k])
			if not choices.is_empty():
				var pick=choices.pick_random()
				offers.append([k,pick])
				if k==0 and life.background==20 and port=="전투" and not boons.has("bonus_offer_used"):
					boons.bonus_offer_used=1
					choices.erase(pick)
					if not choices.is_empty(): offers.append([k,choices.pick_random()])
				if k==2 and boons.has("more"):
					choices.erase(pick)
					if not choices.is_empty(): offers.append([k,choices.pick_random()])
		boons.erase("more")
		if port=="강적": roll_fruit(6)

func advance(training:bool):
	if page!="growth" or boons.has("year") or boons.has("return_index"):
		return
	for key in ["purchased","coupon","elite_map","elite_plan","scout","event_seen"]: boons.erase(key)
	chapter += 1
	if boons.has("investment"):
		gold+=boons.investment
		history.append("투자금 회수 · %d만 베리"%boons.investment)
		boons.erase("investment")
	if chapter==2 and life.gift=="접이식 지도": boons.scout=2
	first_fight=true
	maximum[0] += 5
	for k in crew().slice(1): maximum[k] += 4
	strength += 1 if training else 0
	defense += 0 if training else 2
	health = maximum.duplicate()
	step = 0
	port = ""
	road = [["전투","수련"],["전투","사건"],["강적","보물"],["사건","상점"],["전투","정비"],["강적","수련"],["보물","상점"],["전투","정비"],["사건","강적"]]
	road.shuffle()
	road.push_front(["전투","사건"])
	road.append(["정비"])
	road.append(["보스"])
	for i in [0,6]: road[i].append("선술집")
	links.clear()
	for memory in life.memories:
		if memory.chapter==chapter:
			var i = 2+4*links.size()
			links[i] = memory
			road[i].push_front("인연")
	boons.erase("danger_step")
	if life.ascension>=1:
		var elite_rows=range(1,10).filter(func(i): return "강적" not in road[i] and road[i].size()==2)
		road[elite_rows.pick_random()].append("강적")
	if life.ascension>=10:
		var safe_rows=range(1,10).filter(func(i): return road[i].size()==2 and "사건" not in road[i] and ("정비" in road[i] or "수련" in road[i] or "보물" in road[i]))
		boons.danger_step=safe_rows.pick_random()
		road[boons.danger_step].append("사건")
	events = Events.route_pool(self)
	if life.ascension>=10 and events.size()<5:
		# Events are popped from the back. Use repeats only after exhausting unseen stories.
		var extras=range(Events.ENCORE_START).filter(func(id): return id not in events)
		extras.shuffle()
		events=extras.slice(0,5-events.size())+events
	boss = data.routesBoss[chapter-1].pick_random().duplicate()
	boss[1] = Combat.BossPhase.scaled_health(chapter,boss[1])
	var caches=[]
	for i in range(road.size()):
		if "강적" in road[i] or "보물" in road[i]: caches.append(i)
	cache_step=caches.pick_random()
	if life.background==14 and not boons.has("shop_seen"):
		boons.preview=Relics.offer(relics,3)
		boons.wares=Market.offer(self)
	page = "map"

func uncover():
	if cache_step!=step or port not in ["강적","보물"]: return
	cache_step=-1
	found=Armory.discover(items)
	if found!="": on_weapon()

func on_weapon():
	if life.talent==70 and not boons.has("weapon_growth"):
		boons.weapon_growth=1
		maximum[0]+=2
		health[0]+=2

func change_weapon(index:int):
	if page=="armory": Armory.equip(items,weapon_owner,index)

func trade_weapons(first=0,second=1):
	if page=="armory": Armory.swap(items,first,second)

const JOBS=["항해사","검사","선의","저격수","요리사","선목수","격투가"]

func capacity():
	var limit=3
	for name in Relics.CREW_RELICS:
		if name in relics: limit+=1
	return limit

func crew():
	return range(health.size()).filter(func(k): return k!=2)

func at_inn():
	return page=="visit" and port=="선술집"

const Profiles=preload("res://crew_profiles.gd")
const Stories=preload("res://crew_stories.gd")

func candidate_profile(role:int) -> int:
	var candidates_for_job=Profiles.pool(role,life.crew_level)
	var offset=posmod(hash([life.events,life.homes,chapter,step,role]),candidates_for_job.size())
	return candidates_for_job[offset]

func candidate_deck(role:int):
	var cards=Combat.ROLE_DECK[role].duplicate()
	var id=candidate_profile(role)
	cards[5]=Combat.Signatures.ROWS[id][0]
	cards[-1 if id<21 else -2]=Profiles.DATA[id][3]
	return cards

func crew_name(k):
	var id=boons.get("profiles",{}).get(k,-1)
	return JOBS[roles[k]]+(" "+Profiles.DATA[id][0] if id>=0 else "")

func listeners():
	var result=[]
	if page!="visit" or port!="정비" or boons.has("talked_here"): return result
	for k in crew().slice(1):
		var id=boons.get("profiles",{}).get(k,-1)
		if id>=0 and id not in boons.get("conversations",{}) and roles[k] not in boons.get("stories",[]): result.append(k)
	return result

func story_owner():
	var available=listeners()
	if available.is_empty(): return -1
	var chosen=boons.get("listener",-1)
	return chosen if chosen in available else available[0]

func select_listener(k:int):
	if k in listeners(): boons.listener=k

func listen(k:int,first:bool):
	if k<1 or story_owner()!=k: return
	var id=boons.profiles[k]
	Stories.apply(self,k,first)
	if not boons.has("conversations"): boons.conversations={}
	boons.conversations[id]=first
	boons.talked_here=true
	boons.erase("listener")
	var story=Stories.personal(id)
	history.append(crew_name(k)+" · "+story[0]+" · "+story[2 if first else 3])

func choose_recruit(id:int):
	if not at_inn() or id not in candidates: return
	recruit_id=id
	farewell=-1

func replace_member(k:int):
	if at_inn() and recruit_id in candidates and crew().size()==capacity()+1 and k in crew().slice(1):
		farewell=k

func sign_on():
	if not at_inn() or recruit_id not in candidates or recruit_id in roles: return
	var full=crew().size()==capacity()+1
	var k=farewell if full else decks.size()
	if full and k not in crew().slice(1): return
	var profile=candidate_profile(recruit_id)
	if not Armory.recruit(items,recruit_id,k,Profiles.DATA[profile][2]): return
	if full:
		if k in boons.get("fruits",{}):
			if not boons.has("consumed"): boons.consumed=[]
			if boons.fruits[k] not in boons.consumed: boons.consumed.append(boons.fruits[k])
		for key in ["haki","fruits","fruit_paths","discipline","year_guard"]:
			if boons.has(key): boons[key].erase(k)
		history.append(crew_name(k)+"와 작별")
		if life.talent==40:
			for member in crew().slice(1):
				if member!=k: health[member]=mini(maximum[member],health[member]+4)
	else:
		if health.size()==2:
			health.append(0)
			maximum.append(0)
			roles.append(-1)
		health.append(0)
		maximum.append(0)
		roles.append(-1)
		decks.append([])
		reserve.append([])
	if life.talent==34: boons.recruited=true
	if life.talent==90: maximum[0]+=1
	if life.gift=="너덜너덜한 깃발": health[0]=mini(maximum[0],health[0]+5)
	roles[k]=recruit_id
	maximum[k]=30+4*(chapter-1)
	health[k]=maximum[k]
	decks[k]=candidate_deck(recruit_id)
	if not boons.has("profiles"): boons.profiles={}
	boons.profiles[k]=profile
	if not boons.has("hires"): boons.hires=[]
	if profile not in boons.hires: boons.hires.append(profile)
	reserve[k]=[]
	history.append(crew_name(k)+" 합류")
	finish_port()

func enter(node:String):
	if page!="map" or node not in road[step]:
		return
	port = node
	if not boons.has("route_log"): boons.route_log=[]
	boons.route_log.append([chapter,step,node])
	if node=="사건" and life.ascension>=10 and step==boons.get("danger_step",-1): health[0]=maxi(1,health[0]-5)
	if node=="인연" and life.talent==39: heal(5)
	if node=="선술집":
		candidates=range(JOBS.size()).filter(func(id): return id not in roles)
		candidates.shuffle()
		var count=3 if life.talent==34 and not boons.has("recruited") else 2
		if life.background==16 and not boons.has("extra_inn"):
			boons.extra_inn=1
			count+=1
		candidates=candidates.slice(0,count)
	if node=="보물":
		stock=Relics.offer(relics,1+mini(2,life.stats["행운"]))
		roll_fruit()
	if node=="상점":
		if not shop_locked(): roll_fruit(8)
		stock=boons.preview.filter(func(key): return key not in relics) if boons.has("preview") else Relics.offer(relics,3)
		if not boons.has("wares"): boons.wares=Market.offer(self)
		boons.wares=boons.wares.filter(func(card): return card not in decks[2] and card not in reserve[2])
	found=""
	if node=="보물":
		uncover()
		if life.talent==69 and not boons.has("treasure_income"):
			gold+=30
			boons.treasure_income=1
	if node in ["전투","강적","보스"]:
		var sizes = [0,0,55,90,145,220] if node=="강적" else [0,0,36,55,85,130]
		foe = boss if node=="보스" else [["","","항로 경비대","사막의 약탈단","설원 순찰대","결전의 선봉"][chapter],sizes[chapter],node]
		page = "fight"
	else:
		page = "visit"

var inventory_owner = 0
var bag_slot = -1

func exchange_preview(slot:int) -> Array:
	var k=inventory_owner
	if page!="inventory" or k<0 or k>=decks.size() or bag_slot<0 or bag_slot>=reserve[k].size(): return []
	if slot<0 or slot>=decks[k].size() or (k not in [0,2] and slot==0) or decks[k][slot] in Combat.Signatures.ids: return []
	if decks[k][slot] in Combat.CURSES or reserve[k][bag_slot] in Combat.CURSES: return []
	var result=decks[k].duplicate()
	result[slot]=reserve[k][bag_slot]
	return result

func exchange(slot:int):
	var result=exchange_preview(slot)
	if result.is_empty(): return
	var k=inventory_owner
	var old = decks[k][slot]
	decks[k][slot] = result[slot]
	reserve[k][bag_slot] = old
	bag_slot = -1

func card_limit(k:int) -> int:
	if k==2 or k<0 or k>=decks.size(): return 0
	return 15 if k==0 else 12

func full_deck(k:int) -> bool:
	var limit=card_limit(k)
	return limit>0 and decks[k].size()+reserve[k].size()>=limit

func can_forget(k:int,index:int) -> bool:
	if k<0 or k>=reserve.size() or index<0 or index>=reserve[k].size(): return false
	var card=reserve[k][index]
	return card not in Combat.Signatures.ids and card not in Combat.CURSES and card not in Combat.FRUIT_SKILLS.values()

func _valid_forget(k:int,index:int) -> bool:
	return can_forget(k,index) if full_deck(k) else index==-1

func _replace_card(k:int,slot:int,card:String,forget:int):
	# All validation precedes this swap, including shop payment eligibility.
	if forget>=0: reserve[k].remove_at(forget)
	reserve[k].append(decks[k][slot])
	decks[k][slot]=card

func reward_preview(index:int,slot:int) -> Dictionary:
	if page!="reward" or index<0 or index>=offers.size(): return {}
	var offer=offers[index]
	var k=offer[0]
	if k<0 or k>=decks.size() or slot<0 or slot>=decks[k].size(): return {}
	if k not in [0,2] and slot==0: return {}
	var old=decks[k][slot]
	var card=offer[1]
	for name in [old,card]:
		if name not in Combat.CARDS or name in Combat.Signatures.ids or name in Combat.CURSES: return {}
	return {"old":old,"card":card,"delta":Combat.CARDS[card][0]-Combat.CARDS[old][0],"full":full_deck(k)}

func equip(slot:int,forget:int=-1):
	if reward_preview(selected,slot).is_empty(): return
	var offer=offers[selected]
	var k=offer[0]
	if not _valid_forget(k,forget): return
	_replace_card(k,slot,offer[1],forget)
	history.append(offer[1]+" 습득")
	finish_port()

func finish_port():
	if page=="visit": Relics.Port.apply(self)
	boons.erase("talked_here")
	boons.erase("listener")
	boons.erase("loot")
	boons.erase("fruit_offer")
	if port=="상점":
		boons.shop_seen=1
		boons.erase("preview")
		boons.erase("wares")
	candidates.clear()
	recruit_id=-1
	farewell=-1
	stock.clear()
	serviced.clear()
	selected=-1
	offers.clear()
	step+=1
	page="map"

func balance_after(price:int) -> int:
	return gold-price+(mini(2,price) if life.talent==73 else 0)

func shop_locked():
	return life.gift=="대금 영수증" and not boons.has("shop_seen")

const FRUIT_IDS=["ember","shell","lynx","mist","tide","frost","hawk","resin","eel","echo"]

func roll_fruit(denominator:int=4):
	if denominator<1 or boons.has("fruit_offer"): return
	# Derive a local stream from saved childhood draws so reloading cannot reroll it.
	var rng=RandomNumberGenerator.new()
	rng.seed=hash([life.events,life.homes,life.background,life.talent])
	if not boons.has("fruit_known"):
		boons.fruit_known={}
	boons.fruit_known.ember=true
	boons.fruit_known.shell=true
	for id in FRUIT_IDS.slice(2):
		var known=rng.randi_range(0,1)==1
		if not boons.fruit_known.has(id): boons.fruit_known[id]=known
	rng.seed=hash([rng.seed,chapter,step])
	if rng.randi_range(0,denominator-1)!=0: return
	var seen=boons.get("fruit_seen",[])
	var owned=boons.get("fruits",{}).values()
	var pool=FRUIT_IDS.filter(func(id): return id not in seen and id not in owned and id not in boons.get("consumed",[]))
	if pool.is_empty(): return
	boons.fruit_offer=pool[rng.randi_range(0,pool.size()-1)]
	seen.append(boons.fruit_offer)
	boons.fruit_seen=seen

func fruit_visible() -> bool:
	var id=boons.get("fruit_offer","")
	return id in ["ember","shell"] or boons.get("fruit_known",{}).get(id,false)

func fruit_price() -> int:
	return Market.price(self,90,"training")

func valid_fruit_slot(k:int,i:int) -> bool:
	if k not in crew() or k in boons.get("fruits",{}) or i<=0 or i>=decks[k].size(): return false
	var card=decks[k][i]
	return card in Combat.CARDS and card not in Combat.CURSES and card not in Combat.Signatures.ids

func fruit_slot(k:int) -> int:
	if k not in crew() or k in boons.get("fruits",{}): return -1
	var fallback=-1
	for i in range(decks[k].size()-1,0,-1):
		var card=decks[k][i]
		if not valid_fruit_slot(k,i): continue
		if not card.ends_with("+"): return i
		if fallback<0: fallback=i
	return fallback

func eat_fruit(k:int,forget:int=-1,chosen:int=-1):
	var shop=page=="visit" and port=="상점"
	if not (shop or (page=="visit" and port=="보물") or (page=="reward" and port=="강적")): return
	var id=boons.get("fruit_offer","")
	var owners=boons.get("fruits",{})
	var slot=fruit_slot(k) if chosen==-1 else chosen
	if not valid_fruit_slot(k,slot) or id not in Combat.FRUIT_SKILLS or id in owners.values(): return
	if not _valid_forget(k,forget): return
	if shop:
		var price=fruit_price()
		if shop_locked() or gold<price: return
		gold=balance_after(price)
		boons.purchased=1
	_replace_card(k,slot,Combat.FRUIT_SKILLS[id],forget)
	owners[k]=id
	boons.fruits=owners
	if not boons.has("consumed"): boons.consumed=owners.values()
	if id not in boons.consumed: boons.consumed.append(id)
	history.append(("선장" if k==0 else JOBS[roles[k]])+" · 열매 섭취")
	finish_port()

func train_fruit(k:int,path:String):
	if page!="visit" or port!="수련" or k not in crew(): return
	if path not in ["power","guard"] or k not in boons.get("fruits",{}): return
	var paths=boons.get("fruit_paths",{})
	if k in paths: return
	paths[k]=path
	boons.fruit_paths=paths
	var upgraded=preload("res://awakening.gd").apply(self,k)
	if upgraded!="": history.append("잠재력 · "+upgraded+" 강화")
	history.append("열매 수련 · "+("공격" if path=="power" else "방어"))
	if life.talent==58: heal(3)
	finish_port()

func train_mundane(k:int):
	if page!="visit" or port!="수련" or k not in crew(): return
	var trained=boons.get("discipline",[])
	if k in trained or k in boons.get("fruits",{}): return
	trained.append(k)
	boons.discipline=trained
	history.append(("선장" if k==0 else JOBS[roles[k]])+" · 기초 단련")
	if life.talent==58: heal(3)
	finish_port()

func can_take_aftershock() -> bool:
	return page=="visit" and port=="보물" and chapter in range(2,6) and "후유증" not in decks[0] and "후유증" not in boons.get("pacts",[])

func take_aftershock():
	if not can_take_aftershock(): return
	decks[0].append("후유증")
	if not boons.has("pacts"): boons.pacts=[]
	boons.pacts.append("후유증")
	boons.aftershock=3
	gold+=40
	history.append("저주 계약 · 후유증")
	finish_port()

func pact_card() -> String:
	if page!="visit" or port!="보물": return ""
	var card={2:"빚 독촉",3:"불면",4:"심해의 낙인",5:"심해의 낙인"}.get(chapter,"")
	if card in decks[0] or card in boons.get("pacts",[]): return ""
	return card

func take_pact():
	var card=pact_card()
	if card.is_empty(): return
	decks[0].append(card)
	if not boons.has("pacts"): boons.pacts=[]
	boons.pacts.append(card)
	match card:
		"빚 독촉": gold+=70
		"불면":
			maximum[0]+=6
			health[0]+=6
		"심해의 낙인": strength+=2
	history.append("저주 계약 · "+card)
	finish_port()

func remove_curse(card:String):
	if page!="visit" or port!="상점" or shop_locked(): return
	if not Combat.CURSES.get(card,false) or card not in decks[0]: return
	var price=Market.price(self,30,"training")
	if gold<price: return
	decks[0].erase(card)
	gold=balance_after(price)
	boons.purchased=1
	history.append("저주 해제 · "+card)
	finish_port()

func acquire(key:String):
	if page!="visit" or port not in ["상점","보물"] or key not in stock: return
	if port=="상점" and shop_locked(): return
	var price=Market.price(self,Relics.CATALOG[key][1],"relic") if port=="상점" else 0
	if gold<price or not Relics.grant(self,key): return
	if port=="상점": boons.purchased=1
	gold=balance_after(price)
	history.append("유물 획득 · "+key)
	finish_port()

const TREASURE_GOLD=30
const TREASURE_HEAL=12

func treasure_preview(first:bool) -> Dictionary:
	if page!="visit" or port!="보물": return {}
	var hp=health.duplicate()
	if not first:
		for k in crew(): hp[k]=mini(maximum[k],hp[k]+TREASURE_HEAL)
	var bonus=Relics.Port.treasure_heal(self,hp)
	var gain=0
	for k in crew():
		hp[k]=mini(maximum[k],hp[k]+bonus)
		gain+=hp[k]-health[k]
	return {"gold":gold+(TREASURE_GOLD if first else 0),"health":hp,"bonus":bonus,"gain":gain}

func rest_amount():
	return 24-(5 if life.ascension>=4 else 0)+Market.rest_bonus(self)+(4 if life.background==6 and not boons.has("rested") else 0)+(4 if life.talent==55 else 0)

func service_preview(action:String) -> Dictionary:
	if page!="visit" or port!="정비" or action in serviced: return {}
	return camp_outcome(action)

func training_effect() -> String:
	var effect="수레 수리 · 공동 방어 +1" if boons.has("repair") else "선장 방어 +1"
	if life.talent==58: effect+=" · 전원 체력 +3"
	if "훈련용 모래시계" in relics: effect+=" · 다음 전투 재굴림 +1"
	return effect

func camp_outcome(action:String) -> Dictionary:
	var hp=health.duplicate()
	var cap=maximum.duplicate()
	var amount=0
	match action:
		"휴식":
			if life.talent==54 and not boons.has("rested"): cap[0]+=2
			amount=rest_amount()
		"수련":
			if life.talent==58: amount=3
		"의무실":
			if 2 not in roles: return {}
			hp=cap.duplicate()
		_: return {}
	if amount>0:
		for k in crew(): hp[k]=mini(cap[k],hp[k]+amount)
	return {"health":hp,"maximum":cap}

func service(action:String):
	var preview=service_preview(action)
	if preview.is_empty(): return
	health=preview.health
	maximum=preview.maximum
	if action=="휴식": boons.rested=1
	if action=="수련":
		if boons.has("repair"):
			boons.erase("repair")
			boons.team=1
		else: defense+=1
	serviced.append(action)
	if serviced.size()>=2 or "교대 종" not in relics: finish_port()

func clinic():
	service("의무실")

func coupon_card():
	var pool=["물통","연막","붕대","작전 지시"].filter(func(n): return n not in decks[2] and n not in reserve[2])
	return "" if pool.is_empty() else pool.front()

func shop_cards():
	if boons.has("wares"): return boons.wares
	return [coupon_card()] if boons.has("coupon") and coupon_card()!="" else []

func buy_card(card=""):
	if page!="visit" or port!="상점" or shop_locked(): return
	var cards=shop_cards()
	if card=="" and cards.size()==1: card=cards[0]
	var price=Market.price(self,20,"card")
	if card in Combat.CURSES or card not in cards or gold<price: return
	gold=balance_after(price)
	boons.purchased=1
	boons.erase("coupon")
	reserve[2].append(card)
	history.append(card+" 습득")
	finish_port()

func has_king_trait(owner:int) -> bool:
	if owner not in crew(): return false
	return life.stats.get("통솔",0)>=2 if owner==0 else roles[owner]==6

func haki_options(owner:int) -> Array:
	if page!="visit" or port!="수련" or chapter<3 or owner not in crew(): return []
	return haki_candidates(owner)

func haki_candidates(owner:int) -> Array:
	if chapter<3 or owner not in crew(): return []
	var options=["무장색","견문색"]
	if chapter>=4 and has_king_trait(owner): options.append("패왕색")
	for learned in boons.get("haki",{}).get(owner,[]): options.erase(learned)
	return options

func learn_haki(owner:int,name:String):
	if name not in haki_options(owner): return
	if not boons.has("haki"): boons.haki={}
	if not boons.haki.has(owner): boons.haki[owner]=[]
	boons.haki[owner].append(name)
	var who="선장" if owner==0 else JOBS[roles[owner]]
	history.append(who+" · "+name+" 습득")
	if life.talent==58: heal(3)
	finish_port()

func upgrade_options() -> Array:
	var options=[]
	if page!="visit" or port!="수련": return options
	return upgrade_candidates()

func upgrade_candidates() -> Array:
	var options=[]
	for owner in range(decks.size()):
		var eligible=Combat.Signatures.Skills.eligible(owner,roles,life.card_level,chapter)
		if owner==0: eligible.append_array(["베기","강타"])
		if owner==2: eligible.append_array(["엄호","공동 방어","예비 탄환"])
		for slot in range(decks[owner].size()):
			if decks[owner][slot] in eligible: options.append([owner,slot])
	return options

func train_card(owner:int,slot:int):
	if [owner,slot] not in upgrade_options(): return
	decks[owner][slot]+="+"
	history.append(decks[owner][slot]+" 수련")
	if life.talent==58: heal(3)
	finish_port()

func resolve(first:bool):
	if page=="reward":
		heal(5)
	elif page=="visit":
		match port:
			"정비":
				service("휴식" if first else "수련")
				return
			"수련":
				if life.talent==58: heal(3)
				if first: strength += 1
				else: defense += 1
			"보물":
				if first: gold += TREASURE_GOLD
				else: heal(TREASURE_HEAL)
			"상점":
				if first:
					if shop_locked(): return
					var price=Market.price(self,30,"training")
					if gold<price: return
					gold=balance_after(price)
					boons.purchased=1
					strength += 1
			"인연":
				if not Reunions.allowed(self,first): return
				Reunions.resolve(self,first)
				if at_inn(): return
			"사건":
				if not Events.resolve(self,first): return
				if life.talent==68 or life.gift=="낡은 나침반": boons.event_seen=1
				events.pop_back()
	else:
		return
	finish_port()

func heal(amount:int):
	for k in crew():
		health[k] = mini(maximum[k],health[k]+amount)

