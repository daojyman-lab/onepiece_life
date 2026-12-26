extends RefCounted

# Base weapon damage and first-hit eligibility are handled by Combat.
const DATA = {
	"해무 작살":["젖은 적에게 +3"],
	"사냥꾼의 장총":["표식이 있는 적에게 +3"],
	"잔불 곡도":["화염 공격 +3"],
	"흑산호 철퇴":["방어가 남아 있는 적에게 +3"],
	"파수꾼의 대검":["행동자 체력이 절반 이하면 +4"],
	"해독사의 단검":["중독된 적에게 +4"],
	"새벽 쌍검":["기본 타격 수가 2회 이상이면 +2"],
	"결전의 전투도끼":["기본 비용이 2 이상이면 +3"]
}

static func bonus(c,weapon:String,card:String,x=-1) -> int:
	match weapon:
		"해무 작살":
			# Both cards apply wet immediately before resolving damage.
			if c.wet>0 or card in ["물대포","밀물 강타"]: return 3
		"사냥꾼의 장총":
			if c.mark>0: return 3
		"잔불 곡도":
			if card in c.FIRE_ATTACKS: return 3
		"흑산호 철퇴":
			if c.armor>0: return 3
		"파수꾼의 대검":
			if c.hp[c.actor]*2<=c.max_hp[c.actor]: return 4
		"해독사의 단검":
			if c.echoes.get("poison",0)>0: return 4
		"새벽 쌍검":
			if (x if card in c.X_CARDS else c.CARDS[card][2])>=2: return 2
		"결전의 전투도끼":
			if (x if card in c.X_CARDS else c.CARDS[card][0])>=2: return 3
	return 0
