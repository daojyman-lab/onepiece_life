extends RefCounted

const CATALOG={
	"쾌속 깃발":["일반전에서 3턴 안에 승리하면 전원 체력 3 회복.",45],
	"난파선의 약병":["선장 체력이 10 이하인 채로 승리하면 선장 체력 6 회복.",40],
	"구조용 부표":["승리하면 쓰러진 동료마다 체력 5 회복.",55],
	"승전 북":["강적에게 승리하면 다음 전투 첫 턴에 개인 카드 1장 추가.",50],
	"귀환의 매듭":["전원 생존으로 보스를 이기면 선장 최대 체력과 현재 체력 2 증가.",65]
}

# Check combat HP before any recovery, then stack the rewards on voyage HP.
static func apply(t,c) -> void:
	var owned=t.get("relics")
	if not owned is Array or not owned.any(func(key): return key in CATALOG): return
	var hp=c.get("hp")
	if not hp is Array or hp.is_empty() or hp[0]<=0: return
	if "쾌속 깃발" in owned and t.port=="전투" and c.turn<=3: t.heal(3)
	if "난파선의 약병" in owned and hp[0]<=10:
		t.health[0]=mini(t.maximum[0],t.health[0]+6)
	if "승전 북" in owned and t.port=="강적":
		t.boons.draw=t.boons.get("draw",0)+1
	var all_alive=true
	for k in range(1,hp.size()):
		if k==2 or hp[k]>0: continue
		all_alive=false
		if "구조용 부표" in owned: t.health[k]=mini(t.maximum[k],t.health[k]+5)
	if "귀환의 매듭" in owned and all_alive and (t.chapter==1 or t.port=="보스"):
		t.maximum[0]+=2
		t.health[0]+=2
