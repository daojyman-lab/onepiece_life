extends RefCounted

const CYCLE=["젖음","빙결","화상","중독","출혈"]
const IMMUNITY={49:"빙결",50:"젖음",51:"화상",52:"중독"}
const EFFECTS={
	"젖음":"얼음에 취약",
	"빙결":"재굴림 불가",
	"화상":"턴 종료 시 체력 −2",
	"중독":"턴 종료 시 체력 −2",
	"출혈":"카드 사용 시 체력 −1"
}

static func incoming(c) -> String:
	if c.chapter<2 or c.kind!="강적" or c.turn<1: return ""
	return CYCLE[c.echoes.get("ailment_step",0)]

static func frozen(c) -> bool:
	return c.echoes.get("ailments",{}).get("빙결",0)>0

static func _immune(c,status:String) -> bool:
	return IMMUNITY.get(c.talent,"")==status and not c.echoes.get("ailment_immune_used",false)

# Called only after an enemy hit has removed captain HP.
static func apply_hit(c) -> void:
	var status=incoming(c)
	if status=="" or c.hp[0]<=0: return
	c.echoes.ailment_step=(c.echoes.get("ailment_step",0)+1)%CYCLE.size()
	var ailments=c.echoes.get("ailments",{})
	if status=="빙결":
		if ailments.get("젖음",0)<=0: return
		ailments.erase("젖음")
	if _immune(c,status):
		c.echoes.ailment_immune_used=true
		return
	ailments[status]=3 if status=="젖음" else (1 if status=="빙결" else 2)
	c.echoes.ailments=ailments

static func tick(c) -> void:
	var ailments=c.echoes.get("ailments",{})
	for status in ailments.keys():
		if status in ["화상","중독"] and c.hp[0]>1: c.hp[0]=maxi(1,c.hp[0]-2)
		ailments[status]-=1
		if ailments[status]<=0: ailments.erase(status)

static func bleeds_on_play(c) -> bool:
	return c.actor==0 and c.hp[0]>1 and c.echoes.get("ailments",{}).get("출혈",0)>0

static func on_play(c) -> void:
	if bleeds_on_play(c): c.hp[0]-=1

static func lines(c) -> Array[String]:
	var result:Array[String]=[]
	var ailments=c.echoes.get("ailments",{})
	for key in CYCLE:
		if ailments.get(key,0)>0:
			result.append("선장 %s %d턴 · %s" % [key,ailments[key],EFFECTS[key]])
	var status=incoming(c)
	if status=="": return result
	# The current debuffs tick before the enemy acts.
	if status=="빙결" and ailments.get("젖음",0)<2: return result
	var attack=c.plan()
	if attack[0] in [0,2] and attack[1]>0 and attack[2]>0 and not c.will_dodge(0):
		var suffix=" · 첫 부여 면역" if _immune(c,status) else ""
		result.append("선장 체력 피해 시 "+status+suffix)
	return result
