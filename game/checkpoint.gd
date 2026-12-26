extends RefCounted
const Life = preload("res://childhood.gd")
const Voyage = preload("res://voyage.gd")
const Combat = preload("res://combat.gd")
const Unlocks=preload("res://card_unlocks.gd")
const VERSION = 1
var base:String
var generation = 0
var warning = ""
var blocked = false

func _init(path="user://voyage"):
	base = path

func fields(model):
	var result = {}
	for item in model.get_property_list():
		if item.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and item.name not in ["data","life"]:
			result[item.name] = model.get(item.name)
	return result

func assign(model,values):
	if not values is Dictionary: return false
	var expected = fields(model)
	for key in expected:
		if not values.has(key) or typeof(values[key])!=typeof(expected[key]): return false
	for key in expected:
		model.set(key,values[key])
	return true

func slot(number):
	return base+str(number%2)+".sav"

func read_slot(path):
	if not FileAccess.file_exists(path): return null
	var file = FileAccess.open(path,FileAccess.READ)
	if not file or file.get_length()<20 or file.get_length()>2000000: return null
	if file.get_32()!=0x564F5931: return null
	var size = file.get_32()
	if size+12!=file.get_length(): return null
	var bytes = file.get_buffer(size)
	if hash(bytes)!=file.get_32(): return null
	var snapshot = bytes_to_var(bytes)
	if not snapshot is Dictionary or not snapshot.get("generation") is int: return null
	return snapshot

func valid_plays(plays):
	if not plays is Dictionary: return false
	for key in plays:
		if not Combat.CARDS.has(key) or not plays[key] is int or plays[key]<1: return false
	return true

func decode(snapshot):
	if snapshot.get("version")!=VERSION: return []
	var life = Life.new()
	var origin = snapshot.get("origin")
	if not origin is Dictionary: return []
	if not origin.has("run_id"): origin.run_id=var_to_bytes(origin).hex_encode().md5_text()
	if not origin.run_id is String or origin.run_id.length()!=32 or not origin.run_id.is_valid_hex_number(): return []
	if not origin.has("crew_level"): origin.crew_level=1
	if origin.crew_level not in range(1,14): return []
	if not origin.has("card_level"): origin.card_level=0
	if origin.card_level not in range(6): return []
	if not origin.has("mentor_limit"): origin.mentor_limit=20
	if origin.mentor_limit not in range(16,21): return []
	if not origin.has("ascension"): origin.ascension=0
	if origin.ascension not in range(11): return []
	if not origin.has("background"): origin.background=-1
	if not origin.has("talent"): origin.talent=-1
	if (origin.background!=-1 or origin.talent!=-1) and not Life.Birth.valid(origin.background,origin.talent): return []
	if not origin.has("friend_id"): origin.friend_id=-1
	if not origin.has("promised"): origin.promised=false
	if origin.friend_id not in [-1,0,1,2,3]: return []
	if origin.promised and origin.friend_id==-1: return []
	if not origin.has("mentor"): origin.mentor=-1
	if origin.mentor!=-1 and not Life.MENTORS.has(origin.mentor): return []
	if not origin.has("gift"): origin.gift=""
	if not origin.has("gift_options"): origin.gift_options=life.gift_options
	if not assign(life,origin): return []
	if life.gift_options.size()!=3: return []
	for key in life.gift_options:
		if not Life.GIFTS.has(key): return []
	if life.gift!="" and life.gift not in life.gift_options: return []
	if life.homes.size()!=3 or life.events.size()!=2 or life.notes.size()>3: return []
	if not snapshot.has("trip"): return [life,null,null]
	if life.boss not in range(4) or life.notes.size()!=3: return []
	var trip = Voyage.new(life)
	if not snapshot.trip is Dictionary: return []
	if not snapshot.trip.has("first_fight"): snapshot.trip.first_fight=false
	for field in ["relics","stock","serviced"]:
		if not snapshot.trip.has(field): snapshot.trip[field]=[]
	for field in ["victories","journal","boons","roles","candidates","recruit_id","farewell"]:
		if not snapshot.trip.has(field): snapshot.trip[field]=trip.get(field)
	if not snapshot.trip.has("items"): snapshot.trip.items=Voyage.Armory.initial(-1)
	if not snapshot.trip.has("cache_step"): snapshot.trip.cache_step=-1
	if not snapshot.trip.has("found"): snapshot.trip.found=""
	if not snapshot.trip.has("weapon_owner"): snapshot.trip.weapon_owner=0
	if not assign(trip,snapshot.trip): return []
	if not preload("res://year_flow.gd").valid(trip): return []
	var investment=trip.boons.get("investment",0)
	if not investment is int or investment<0 or investment%30!=0 or investment>trip.data.adventures.size()*30: return []
	if not trip.boons.get("visited_events",[]) is Array: return []
	for id in trip.events+trip.boons.get("visited_events",[]):
		if not id is int or id not in range(trip.data.adventures.size()): return []
	var choices=trip.boons.get("event_choices",{})
	if not choices is Dictionary: return []
	for id in choices:
		if not id is int or id not in trip.boons.get("visited_events",[]): return []
		if not choices[id] is int or choices[id] not in [1,2,3]: return []
	if trip.page=="visit" and trip.port=="사건" and trip.events.is_empty(): return []
	for win in trip.victories:
		if not win is Array or win.size()!=4 or not win[0] is int or not win[1] is String or not win[2] is int or not win[3] is bool: return []
	if trip.boons.has("epilogue") and trip.boons.epilogue not in range(10): return []
	var seen={}
	for key in trip.relics+trip.stock:
		if not Voyage.Relics.CATALOG.has(key) or seen.has(key): return []
		seen[key]=true
	if not trip.serviced.is_empty():
		if trip.page!="visit" or trip.port!="정비" or "교대 종" not in trip.relics: return []
		if trip.serviced.size()!=1 or trip.serviced[0] not in ["휴식","수련","의무실"]: return []
	var n=trip.health.size()
	if n not in [2,4,5,6,7,8] or trip.maximum.size()!=n or trip.roles.size()!=n: return []
	if not Voyage.Armory.valid(trip.items) or trip.items.gear.size()!=n or trip.weapon_owner not in trip.crew(): return []
	if n>2 and (trip.health[2]!=0 or trip.maximum[2]!=0): return []
	if trip.crew().size()>trip.capacity()+1: return []
	var fruits=trip.boons.get("fruits",{})
	var paths=trip.boons.get("fruit_paths",{})
	var training=trip.boons.get("discipline",[])
	var catalog=preload("res://fruit_menu.gd").DATA
	if not fruits is Dictionary or not paths is Dictionary or not training is Array: return []
	if not trip.boons.get("fruit_known",{}) is Dictionary: return []
	for id in trip.boons.get("fruit_known",{}):
		if id not in catalog or not trip.boons.fruit_known[id] is bool: return []
	for key in ["fruit_seen","consumed"]:
		var ids=trip.boons.get(key,[])
		if not ids is Array or ids.size()>catalog.size(): return []
		for id in ids:
			if id not in catalog or ids.count(id)>1: return []
	if trip.boons.has("fruit_offer"):
		var location=(trip.port in ["보물","상점"] and trip.page=="visit") or (trip.port=="강적" and trip.page=="reward")
		if not location or trip.boons.fruit_offer not in catalog or trip.boons.fruit_offer in fruits.values(): return []
	for k in fruits:
		if k not in trip.crew() or fruits[k] not in catalog or fruits.values().count(fruits[k])!=1: return []
	for k in paths:
		if k not in fruits or paths[k] not in ["power","guard"]: return []
	for k in training:
		if k not in trip.crew(): return []
	if not preload("res://turn_damage.gd").valid_combos(trip.boons.get("peak_combos",{}),trip.boons.get("damage_stats",{})): return []
	for combo in trip.boons.get("peak_combos",{}).values():
		for name in combo.cards:
			if name not in Combat.CARDS: return []
	if not valid_plays(trip.boons.get("plays",{})): return []
	var haki=trip.boons.get("haki",{})
	if not haki is Dictionary: return []
	for k in haki:
		if not k is int or k not in trip.crew() or not haki[k] is Array: return []
		for kind in haki[k]:
			if kind not in ["무장색","견문색","패왕색"] or haki[k].count(kind)!=1: return []
			if kind=="패왕색" and not trip.has_king_trait(k): return []
	var jobs=[]
	for k in trip.crew().slice(1):
		if trip.roles[k] not in range(Voyage.JOBS.size()) or trip.roles[k] in jobs: return []
		jobs.append(trip.roles[k])
	var hires=trip.boons.get("hires",[])
	if not hires is Array: return []
	for hired in hires:
		if not hired is int or hired not in range(Voyage.Profiles.DATA.size()) or Voyage.Profiles.level(hired)>life.crew_level or hires.count(hired)!=1: return []
	var profiles=trip.boons.get("profiles",{})
	if not profiles is Dictionary: return []
	for k in profiles:
		if not k is int or k not in trip.crew().slice(1): return []
		if not profiles[k] is int or profiles[k] not in range(Voyage.Profiles.DATA.size()) or Voyage.Profiles.role(profiles[k])!=trip.roles[k] or Voyage.Profiles.level(profiles[k])>life.crew_level: return []
	var conversations=trip.boons.get("conversations",{})
	if not conversations is Dictionary: return []
	for id in conversations:
		if not id is int or id not in range(Voyage.Profiles.DATA.size()) or not conversations[id] is bool: return []
		if id not in hires and id not in profiles.values(): return []
	var stories=trip.boons.get("stories",[])
	if not stories is Array: return []
	for role in stories:
		if not role is int or role not in range(Voyage.JOBS.size()) or stories.count(role)!=1: return []
	if trip.boons.has("listener") and trip.boons.listener not in trip.listeners(): return []
	for id in trip.candidates:
		if id not in range(Voyage.JOBS.size()) or id in jobs: return []
	if trip.recruit_id!=-1 and trip.recruit_id not in trip.candidates: return []
	if trip.farewell!=-1 and trip.farewell not in trip.crew().slice(1): return []
	if trip.page not in ["briefing","growth","map","armory","relics","visit","inventory","reward","fight","ending"]: return []
	if trip.chapter not in range(1,6) or trip.step not in range(12): return []
	if trip.chapter>1 and trip.road.size()!=12: return []
	if life.ascension==10 and trip.chapter>1:
		var danger=trip.boons.get("danger_step",-1)
		if not danger is int or danger not in range(1,10) or "사건" not in trip.road[danger]: return []
	if trip.boons.has("trial_id"):
		var id=trip.boons.trial_id
		var bosses=preload("res://hidden_boss.gd").BOSSES
		if not id is int or id not in range(bosses.size()) or trip.foe!=bosses[id].slice(0,3): return []
		if trip.page!="fight" or trip.chapter!=5 or trip.port!="보스": return []
		if not trip.boons.get("trial_health") is Array or trip.boons.trial_health.size()!=n: return []
		for i in range(n):
			var previous_hp=trip.boons.trial_health[i]
			if not previous_hp is int or previous_hp<0 or previous_hp>trip.maximum[i]: return []
		if trip.boons.get("trial_foe")!=trip.boss or trip.boons.has("trial_result"): return []
	if trip.boons.has("trial_result"):
		var trial=trip.boons.trial_result
		if trip.page!="ending" or not trial is Array or trial.size()!=3: return []
		if trial[0] not in range(4) or not trial[1] is bool or not trial[2] is int: return []
	if trip.page=="briefing" or trip.boons.has("preparing"):
		if not trip.boons.has("preparing") or trip.page not in ["briefing","inventory","armory","relics"]: return []
		if trip.chapter<2 or trip.step!=11 or trip.boss.size()<3 or "보스" not in trip.road[trip.step]: return []
	if trip.decks.size()!=maxi(n,3) or trip.reserve.size()!=trip.decks.size(): return []
	for owner in range(trip.decks.size()):
		for deck in [trip.decks[owner],trip.reserve[owner]]:
			if not deck is Array: return []
			for card in deck:
				if card in Combat.Signatures.ids:
					if profiles.get(owner,-1)!=Combat.Signatures.ids[card] or card in trip.reserve[owner] or deck.find(card)!=5 or deck.count(card)!=1: return []
				if not Combat.CARDS.has(card) or not Unlocks.valid(card,owner,life.card_level,trip.chapter,trip.roles): return []
	var pacts=trip.boons.get("pacts",[])
	if not pacts is Array: return []
	if trip.boons.has("aftershock"):
		var remaining=trip.boons.aftershock
		if not remaining is int or remaining not in range(1,4) or pacts.count("후유증")!=1 or trip.decks[0].count("후유증")!=1: return []
	elif "후유증" in trip.decks[0]: return []
	for k in range(trip.decks.size()):
		if "후유증" in trip.reserve[k] or (k!=0 and "후유증" in trip.decks[k]): return []
	if trip.page=="reward" and (trip.selected< -1 or trip.selected>=trip.offers.size()): return []
	if trip.page=="inventory":
		if trip.inventory_owner not in range(trip.decks.size()): return []
		if trip.bag_slot< -1 or trip.bag_slot>=trip.reserve[trip.inventory_owner].size(): return []
	for offer in trip.offers:
		if not offer is Array or offer.size()!=2 or offer[0] not in range(trip.decks.size()): return []
		if not offer[1] is String or offer[1].ends_with("+") or offer[1] in Combat.Signatures.ids or not Combat.CARDS.has(offer[1]) or not Unlocks.valid(offer[1],offer[0],life.card_level,trip.chapter,trip.roles): return []
	var fight = null
	if trip.page=="fight":
		fight = Combat.new()
		var record = snapshot.get("combat")
		if not record is Dictionary: return []
		if not record.has("wait_turns"): record.wait_turns={}
		if not record.wait_turns is Dictionary or not record.get("turn") is int or record.turn<1: return []
		for k in record.wait_turns:
			if not k is int or k not in trip.crew() or not record.wait_turns[k] is int or record.wait_turns[k]<0 or record.wait_turns[k]>=record.turn: return []
		record.crew_roles=trip.roles.duplicate()
		if not record.has("birth"): record.birth=life.background
		if not record.has("talent"): record.talent=life.talent
		if not record.has("echoes"): record.echoes={}
		if not record.echoes is Dictionary or not valid_plays(record.echoes.get("plays",{})): return []
		var damage=record.echoes.get("turn_damage",{})
		if not damage is Dictionary: return []
		for round_id in damage:
			if not round_id is int or round_id<1 or round_id>record.turn or not damage[round_id] is int or damage[round_id]<0: return []
		if not damage.is_empty() and not record.echoes.has("turn_cards"): record.echoes.partial_combo=true
		var sequences=record.echoes.get("turn_cards",{})
		if not sequences is Dictionary: return []
		for moment in sequences:
			if moment not in damage or not sequences[moment] is Array: return []
			for key in sequences[moment]:
				if not key is String or key not in Combat.CARDS: return []
		if not record.echoes.has("turn_damage") and (record.turn>1 or record.echoes.has("plays")): record.echoes.partial_damage=true
		var relay=Voyage.Relics.Relay.owned(trip.relics)
		if record.echoes.get("relay_relics",[])!=relay: return []
		var switches=record.echoes.get("switches",0)
		if not record.get("used",0) is int: return []
		if not switches is int or switches<0 or switches>maxi(0,record.get("used",0)-1): return []
		if record.echoes.has("switches") and (switches==0 or relay.is_empty()): return []
		for flag in ["belt_used","shelf_used"]:
			if not record.echoes.has(flag): continue
			if not record.echoes[flag] is bool or not record.echoes[flag]: return []
			if ("빈 탄띠" if flag=="belt_used" else "회전 책꽂이") not in relay: return []
		if not record.echoes.get("previous_shared",false) is bool: return []
		if not record.echoes.get("previous_tactic",false) is bool: return []
		if record.echoes.has("replay_source"):
			if record.echoes.replay_source not in Combat.X_CARDS: return []
			if record.get("played")!=true or not record.get("used") is int or record.used<1: return []
			if record.echoes.replay_source not in record.echoes.get("plays",{}): return []
			if not record.echoes.get("last_x") is int or record.echoes.last_x<1: return []
		var ailments=record.echoes.get("ailments",{})
		if not ailments is Dictionary or not record.echoes.get("ailment_step",0) is int or record.echoes.get("ailment_step",0) not in range(5): return []
		if not record.echoes.get("ailment_immune_used",false) is bool: return []
		for key in ailments:
			if key not in ["젖음","빙결","화상","중독","출혈"] or not ailments[key] is int or ailments[key]<1 or ailments[key]>{"젖음":3,"빙결":1}.get(key,2): return []
		if record.echoes.get("ascension",0)!=life.ascension: return []
		if record.echoes.get("haki",{})!=haki: return []
		if trip.chapter>=2 and trip.port=="보스":
			var phase=record.echoes.get("phase",1)
			if not phase is int or phase<1 or phase>Combat.BossPhase.thresholds(trip.chapter).size()+1: return []
			record.echoes.phase=phase
		elif record.echoes.has("phase"): return []
		if record.echoes.get("fruits",{})!=fruits or record.echoes.get("fruit_paths",{})!=paths: return []
		if trip.chapter==1 or trip.port=="보스": record.echoes.boss_resist=true
		var powers=record.echoes.get("powers",{})
		if not powers is Dictionary: return []
		for card in powers:
			if not Combat.POWERS.has(card) or not powers[card] is int: return []
			if card in Combat.RolePowers.ids and not trip.decks.any(func(deck): return card in deck): return []
			if Combat.POWERS[card]:
				if powers[card] not in trip.crew(): return []
			elif powers[card]!=-1: return []
		var fired=record.echoes.get("fired",[])
		if not fired is Array: return []
		for card in fired:
			if card not in powers or card not in Combat.RolePowers.ids or fired.count(card)!=1: return []
		if not record.has("supper"): record.supper=[]
		if not record.has("meal_used"): record.meal_used=false
		for status in ["cover_bonus","slash_bonus","oil","meal_bonus","serving","wet","weak","mark","reduction","healing_bonus"]:
			if not record.has(status): record[status]=0
		if not record.has("weapon_bonus"):
			record.weapon_bonus=[]
			for weapon in trip.items.gear: record.weapon_bonus.append(Voyage.Armory.bonus(weapon))
		if not record.weapon_bonus is Array or record.weapon_bonus.size()!=n: return []
		if record.echoes.get("conditional_weapons",{})!=Voyage.Armory.conditional(trip.items): return []
		if not record.has("discounts"): record.discounts=[]
		if not record.has("retained"): record.retained=[]
		if not record.has("held"): record.held=[[],[]]
		if not record.held is Array or record.held.size()!=n: return []
		if not record.has("previous_skill"): record.previous_skill=false
		if not record.has("max_hp"): record.max_hp=trip.maximum.duplicate()
		if not record.has("mentor"): record.mentor=life.mentor
		if not record.has("active_used"): record.active_used=false
		if record.mentor!=life.mentor: return []
		if not record.has("bonus_roll"): record.bonus_roll=false
		if not record.has("enemy_max"): record.enemy_max=int(trip.foe[1])
		if not record.has("cannon_disabled"): record.cannon_disabled=false
		if not assign(fight,record): return []
		if not Combat.Parts.valid(fight) or not Combat.Support.valid(fight): return []
		if fight.echoes.has("support_hp") and not fight.echoes.has("part_hp"): return []
		if fight.echoes.has("part_hp") and (trip.chapter!=fight.chapter or trip.port!="보스" or trip.boons.has("trial_id")): return []
		if trip.port=="재회전" and (fight.kind!="재회전" or fight.chapter!=4 or fight.enemy_max!=trip.foe[1]): return []
		if trip.boons.has("trial_id") and (fight.kind!=trip.foe[2] or fight.enemy_max!=trip.foe[1]): return []
		if fight.enemy_max==0: fight.enemy_max=int(trip.foe[1])
		if fight.actor not in trip.crew() or fight.hp.size()!=n or fight.hands.size()!=trip.decks.size(): return []
		for pile in fight.hands+fight.piles+fight.discard+fight.held:
			if not pile is Array: return []
			for card in pile:
				if not Combat.CARDS.has(card): return []
	return [life,trip,fight]

func resume():
	var candidates = []
	var existing = 0
	for i in range(2):
		if FileAccess.file_exists(slot(i)): existing+=1
		var entry = read_slot(slot(i))
		if entry!=null: candidates.append(entry)
	candidates.sort_custom(func(a,b): return a.generation>b.generation)
	for entry in candidates:
		if entry.get("version")!=VERSION: break
		var restored = decode(entry)
		if not restored.is_empty():
			generation = entry.generation
			if existing>candidates.size() or entry!=candidates.front():
				warning="저장 오류로 이전 기록을 복원했습니다."
			return restored
	if existing:
		blocked=true
		warning="항해 기록을 읽을 수 없어 자동 저장을 중지했습니다. 기존 파일은 유지됩니다."
	return []

func save(life,trip,combat):
	if blocked: return false
	var snapshot = {"version":VERSION,"generation":generation+1,"origin":fields(life)}
	if trip:
		snapshot.trip=fields(trip)
		if trip.page=="fight": snapshot.combat=fields(combat)
	var payload = var_to_bytes(snapshot)
	var path = slot(generation+1)
	var file = FileAccess.open(path,FileAccess.WRITE)
	if file:
		file.store_32(0x564F5931)
		file.store_32(payload.size())
		file.store_buffer(payload)
		file.store_32(hash(payload))
		file.close()
		if read_slot(path)==snapshot:
			generation+=1
			warning=""
			return true
	warning="저장하지 못했습니다. 저장 공간과 권한을 확인하세요."
	return false
