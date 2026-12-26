extends RefCounted

const Combat=preload("res://combat.gd")
const HAKI={
	"무장색":"자신의 행동 턴 첫 타격은 적 방어를 깎지 않고 무시한다.",
	"견문색":"전투당 1회, 자신이 받는 피해 10 이상 단발 공격 회피 · 광역 포함, 부위 파괴 후 8 이상",
	"패왕색":"생존 중 적의 타격당 피해와 기본 방어 획득량 −2 · 증원 방어 제외, 중첩 불가"
}

# The first two rows are visible immediately. The third is the extra reveal.
static func options(t,k:int,site:int) -> Array:
	if site not in [1,2] or k not in t.crew(): return []
	var cliff=site==1
	var rows=[]
	if cliff:
		rows.append(["hp","절벽 오르기","최대 체력 +3"])
	else:
		rows.append(["guard","파도 앞의 자세","매 전투 첫 턴에 자신의 방어 +3"])

	var upgrades=[]
	for pair in t.upgrade_candidates():
		if pair[0]!=k: continue
		var slot=pair[1]
		var card=t.decks[k][slot]
		var upgraded=card+"+"
		var detail="개인 덱 %d번 · %s → %s\n%s → %s"%[slot+1,card,upgraded,Combat.describe(card),Combat.describe(upgraded)]
		upgrades.append(["upgrade:%d"%slot,"실전 연마",detail])
	# Early recruits often have no unlocked upgrade. Offer a job skill while keeping the old card.
	if k!=0 and upgrades.is_empty() and not t.full_deck(k):
		var pool=Combat.ROLE_POOL[t.roles[k]]
		for skill in pool:
			if skill in t.decks[k] or skill in t.reserve[k]: continue
			for slot in range(t.decks[k].size()-1,0,-1):
				var old=t.decks[k][slot]
				if old in Combat.Signatures.ids or old in Combat.FRUIT_SKILLS.values() or old in Combat.CURSES or old.ends_with("+"): continue
				upgrades.append(["skill:%d:%s"%[slot,skill],skill+" 습득","%s 보관 · 비용 %d · %s"%[old,Combat.CARDS[skill][0],Combat.describe(skill)]])
				break
			break
	var haki=[]
	for name in t.haki_candidates(k):
		if name in HAKI: haki.append(["haki:"+name,name+" 수련",HAKI[name]])
	if not cliff: haki.reverse()
	var preferred=upgrades if cliff else haki
	var alternate=haki if cliff else upgrades
	var reserve=["reserve","짐꾼의 일손 돕기" if cliff else "사원 지붕 수리","최대 체력 +2 · 재회 시 10만 베리 획득"]
	rows.append(preferred.front() if not preferred.is_empty() else reserve)

	if k in t.boons.get("fruits",{}) and k not in t.boons.get("fruit_paths",{}):
		if cliff: rows.append(["fruit:power","열매의 힘 집중","자신의 행동 턴 첫 타격 피해 +2 · 공용 공격 포함"])
		else: rows.append(["fruit:guard","열매의 힘 두르기","다른 동료가 행동해도 매 턴 시작 시 자신의 방어 +2"])
	elif not alternate.is_empty():
		rows.append(alternate.front())
	elif not preferred.is_empty():
		rows.append(reserve)
	elif cliff:
		rows.append(["guard","낙석 막기","매 전투 첫 턴에 자신의 방어 +3"])
	else:
		rows.append(["hp","돌계단 달리기","최대 체력 +3"])
	return rows
