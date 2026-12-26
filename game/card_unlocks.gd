extends RefCounted
const Combat=preload("res://combat.gd")
const Skills=preload("res://role_skills.gd")
const CHAPTERS=[2,3,2,3,3,4,3,4,3,4,2]
const LEVELS=[1,1,2,3,4,5,2,4,3,4,2]

static func group(owner):
	if owner==0: return Combat.CAPTAIN_COMBOS
	if owner==2: return Combat.SHARED_COMBOS
	return []

static func eligible(owner,level,chapter):
	var cards=group(owner)
	var result=[]
	for i in range(cards.size()):
		if level>=LEVELS[i] and chapter>=CHAPTERS[i]: result.append(cards[i])
	return result

static func clue(card):
	if card in Combat.RolePowers.ids: return Combat.RolePowers.clue(card)
	if card in Skills.ids: return Skills.clue(card)
	if card.ends_with("+") and card.trim_suffix("+") in Skills.ids:
		return Skills.clue(card.trim_suffix("+"))+" 획득 후 수련"
	for owner in [0,2]:
		var index=group(owner).find(card)
		if index>=0:
			return "항해 레벨 %d · %d장부터 %s 전투 보상"%[LEVELS[index],CHAPTERS[index],"선장" if owner==0 else "공용"]
	return ""

static func valid(card,owner,level,chapter,roles):
	if card in Combat.RolePowers.ids: return card in Combat.RolePowers.eligible(owner,roles,level,chapter)
	var base=card.trim_suffix("+")
	if base in Skills.ids: return base in Skills.eligible(owner,roles,level,chapter)
	if card not in Combat.CAPTAIN_COMBOS and card not in Combat.SHARED_COMBOS: return true
	return card in eligible(owner,level,chapter)

static func counts(level:int) -> Dictionary:
	var crew=0
	var profiles=preload("res://crew_profiles.gd")
	for id in range(profiles.DATA.size()):
		if profiles.level(id)<=level: crew+=1
	var cards=eligible(0,level,5).size()+eligible(2,level,5).size()
	for id in range(Skills.ROWS.size()):
		if Skills.level_of(id)<=level: cards+=1
	for id in range(Combat.RolePowers.ROWS.size()):
		if Combat.RolePowers.required(id)<=level: cards+=1
	return {"crew":crew,"cards":cards,"mentors":15+mini(5,level)}

static func gains(start:int,finish:int) -> String:
	var a=counts(start)
	var b=counts(finish)
	var parts=[]
	for key in ["crew","mentors","cards"]:
		var amount=b[key]-a[key]
		if amount>0: parts.append({"crew":"동료 %d명","mentors":"스승 %d명","cards":"카드 %d장"}[key]%amount)
	return " · ".join(parts)
