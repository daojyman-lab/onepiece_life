extends RefCounted

const CATALOG={
	"쌍매듭 끈":["매 턴 개인·공용 카드를 처음 번갈아 쓰면 행동자 방어 +4",50],
	"교대 북":["매 턴 개인·공용 사이를 두 번째로 전환하면 에너지 +1",80],
	"빈 탄띠":["매 턴 처음으로 공용 카드 사용 직후 공용 손패가 비면 개인 1장 뽑기",45],
	"회전 책꽂이":["매 턴 공용 카드 직후 개인 카드를 처음 쓰면 공용 1장 뽑기",65]
}

static func owned(relics):
	return CATALOG.keys().filter(func(key):return key in relics)

static func after(c,owner):
	var keys=c.echoes.get("relay_relics",[])
	if keys.is_empty(): return
	var shared=owner==2
	if c.echoes.get("previous_shared",shared)!=shared:
		var count=c.echoes.get("switches",0)+1
		c.echoes.switches=count
		if count==1 and "쌍매듭 끈" in keys:
			c.block[c.actor]+=4
			trace(c,"쌍매듭 끈 · 방어 +4")
		if count==2 and "교대 북" in keys:
			c.energy+=1
			trace(c,"교대 북 · 에너지 +1")
		if not shared and "회전 책꽂이" in keys and not c.echoes.has("shelf_used"):
			c.echoes.shelf_used=true
			var gained=c.draw(2,1,true)
			trace(c,"회전 책꽂이 · 공용 1장 뽑기" if gained else "회전 책꽂이 · 발동해도 뽑을 수 없음")
	if shared and c.hands[2].is_empty() and "빈 탄띠" in keys and not c.echoes.has("belt_used"):
		c.echoes.belt_used=true
		var gained=c.draw(c.actor,1,true)
		trace(c,"빈 탄띠 · 개인 1장 뽑기" if gained else "빈 탄띠 · 발동해도 뽑을 수 없음")

static func trace(c,message):
	if c.has_meta("relay_trace"): c.get_meta("relay_trace").append(message)

static func hint(c,owner,index):
	if not c.echoes.has("relay_relics") or not c.can_play_at(owner,index): return ""
	var copy=c.forecast_copy()
	copy.set_meta("relay_trace",[])
	copy.play(owner,index)
	return "\n".join(copy.get_meta("relay_trace"))

static func status(c):
	var rows=[]
	for key in c.echoes.get("relay_relics",[]):
		var fired=false
		match key:
			"쌍매듭 끈": fired=c.echoes.get("switches",0)>=1
			"교대 북": fired=c.echoes.get("switches",0)>=2
			"빈 탄띠": fired=c.echoes.has("belt_used")
			"회전 책꽂이": fired=c.echoes.has("shelf_used")
		rows.append("%s · %s    %s"%[key,"발동 완료" if fired else "대기",CATALOG[key][0]])
	return rows
