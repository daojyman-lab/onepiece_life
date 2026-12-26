extends RefCounted

const Traits=preload("res://weapon_traits.gd")
const WEAPONS = {
	"무명 검":1, "양업물 검":2, "대업물 검":3,
	"이름난 강철창":2, "최상대업물 검":4, "흑도":5,
	"가죽 장갑":1, "강철 너클":2, "거인족의 건틀릿":4,
	"낡은 권총":1, "플린트록 쌍권총":2, "장거리 저격총":3,
	"장날의 나무 새총":1, "눈금 새긴 길잡이봉":1, "목수장의 낡은 망치":1,
	"수련용 외날검":1, "한 쌍의 실전검":1, "맞춤 손잡이 삼검":1,
	"손에 맞춘 발도검":1, "스승이 다듬은 장창":1, "수비대의 언월도":1,
	"요리사의 대형 포크":1,
	"해무 작살":1,"사냥꾼의 장총":1,"잔불 곡도":1,"흑산호 철퇴":1,
	"파수꾼의 대검":1,"해독사의 단검":1,"새벽 쌍검":1,"결전의 전투도끼":1
}
const STARTING = ["눈금 새긴 길잡이봉","무명 검","","낡은 권총","요리사의 대형 포크","목수장의 낡은 망치","가죽 장갑"]
const MAX_SLOTS = 8 # Captain, six crew and the reserved shared slot.

static func initial(friend_id:int) -> Dictionary:
	var starter = STARTING[friend_id] if friend_id in range(STARTING.size()) else ""
	return {"gear":["",starter],"bag":[]}

static func bonus(weapon:String) -> int:
	return WEAPONS.get(weapon,0)

static func description(weapon:String) -> String:
	if weapon=="귀향검": return "매 턴 첫 검술 +3"
	if weapon=="": return "맨손"
	var effect="첫 타격 +%d"%bonus(weapon)
	if weapon in Traits.DATA: effect+=" · "+Traits.DATA[weapon][0]
	return effect

static func conditional(items:Dictionary) -> Dictionary:
	var result={}
	for k in range(items.gear.size()):
		if items.gear[k] in Traits.DATA: result[k]=items.gear[k]
	return result

static func valid(items:Dictionary) -> bool:
	if not items.get("gear") is Array or not items.get("bag") is Array:
		return false
	var size = items.gear.size()
	# Two-member saves have no placeholder. Larger crews reserve 2 for the shared deck.
	if size!=2 and (size<4 or size>MAX_SLOTS or items.gear[2]!=""):
		return false
	if items.bag.size()>WEAPONS.size()+1:
		return false
	var seen = {}
	for weapon in items.gear+items.bag:
		if not weapon is String: return false
		if weapon=="": continue
		if (weapon!="귀향검" and not WEAPONS.has(weapon)) or seen.has(weapon): return false
		seen[weapon]=true
	return not items.bag.has("")

static func discover(items:Dictionary) -> String:
	if not valid(items): return ""
	var pool = []
	for weapon in WEAPONS:
		if weapon not in items.gear and weapon not in items.bag:
			pool.append(weapon)
	if pool.is_empty(): return ""
	var found = pool.pick_random()
	items.bag.append(found)
	return found

static func recruit(items:Dictionary,friend_id:int,slot:int,starter=null) -> bool:
	if not valid(items) or friend_id<0 or friend_id>=STARTING.size(): return false
	if starter!=null and starter!="" and not WEAPONS.has(starter): return false
	var next = 3 if items.gear.size()==2 else items.gear.size()
	if slot<1 or slot==2 or slot>next or slot>=MAX_SLOTS: return false
	if slot==next:
		if slot==3: items.gear.append("")
		items.gear.append("")
	elif items.gear[slot]!="":
		items.bag.append(items.gear[slot])
		items.gear[slot]=""
	var weapon = STARTING[friend_id] if starter==null else starter
	if weapon!="" and weapon not in items.gear and weapon not in items.bag:
		items.gear[slot]=weapon
	return true

static func holder(items:Dictionary,k:int) -> bool:
	return k>=0 and k!=2 and k<items.gear.size()

static func equip(items:Dictionary,k:int,index:int) -> bool:
	if not valid(items) or not holder(items,k) or index < -1 or index >= items.bag.size():
		return false
	var prior = items.gear[k]
	if index==-1 and prior=="": return false
	items.gear[k] = items.bag.pop_at(index) if index>=0 else ""
	if prior!="": items.bag.append(prior)
	return true

static func swap(items:Dictionary,first:int=0,second:int=1) -> bool:
	if not valid(items) or first==second or not holder(items,first) or not holder(items,second): return false
	var prior = items.gear[first]
	items.gear[first]=items.gear[second]
	items.gear[second]=prior
	return true
