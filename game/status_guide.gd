extends RefCounted
const Combat=preload("res://combat.gd")
const RULES={
	"젖음":"번개구름·낙뢰에 피해 6을 더하거나 얼음 공격으로 빙결을 걸 때 소모합니다.",
	"빙결":"일반·강적은 행동을 한 번 건너뜁니다. 보스는 약화 1턴과 방어 −5로 바뀝니다.",
	"기름":"볶아치기나 불꽃 주먹으로 소모하면 피해가 6 증가합니다.",
	"병약":"중독을 걸 때 소모하면 즉시 독 피해 3을 추가로 줍니다.",
	"중독":"적 행동 직전에 턴마다 피해 3을 줍니다.",
	"출혈":"적 행동 직전에 턴마다 피해 2를 줍니다.",
	"표식":"조준 사격의 피해가 6 증가합니다.",
	"취약":"이번 턴 적이 받는 공격 피해가 50% 증가합니다.",
	"약화":"적이 주는 공격 피해가 25% 감소합니다."
}

static func lines(c):
	var durations=[c.wet,c.echoes.get("frozen",0),c.oil,c.echoes.get("sick",0),c.echoes.get("poison",0),c.echoes.get("bleed",0),c.mark,int(c.vulnerable),c.weak]
	var active=[]
	var inactive=[]
	for i in range(durations.size()):
		var key=RULES.keys()[i]
		var turns=durations[i]
		var line="%s    %s    %s"%[("● %d"%turns if turns else "—"),key,RULES[key]]
		if turns: active.append(line)
		else: inactive.append(line)
	return active+inactive

static func tip(card):
	var description=Combat.describe(card)
	var parts=[Combat.category_of(card)+"   ·   "+description]
	if card in Combat.POWERS:
		parts.append(("개인" if Combat.POWERS[card] else "해적단")+" 지속 · 전투 종료까지 유지 · 중복 설치 불가")
	for key in RULES:
		if key in description: parts.append(key+"   "+RULES[key])
	return "\n".join(parts)
