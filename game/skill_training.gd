extends RefCounted

# Training changes a single field. Never increase energy refunds or add hits.
const EFFECT_LABELS={
	"draw":"개인 카드 +%d장","shared":"공용 카드 +%d장",
	"mark":"표식 +%d턴","wet":"젖음 +%d턴","weak":"약화 +%d턴","oil":"기름 +%d턴",
	"heal":"회복 +%d","shield":"자신 방어 +%d","team":"전원 방어 +%d"
}

static func upgrade(row:Array) -> Array:
	var result=row.duplicate()
	result[0]=row[0]+"+"
	# Keep draws below three and statuses within their normal duration range.
	match row[6]:
		"draw","shared":
			if row[7]==1:
				result[7]+=1
				return result
		"mark","wet","weak","oil":
			if row[7]<(2 if row[6]=="weak" else 3):
				result[7]+=1
				return result
		"heal","shield":
			result[7]+=2 if row[1]==1 else 3
			return result
		"team":
			if row[7]<=3:
				result[7]+=1
				return result
	if row[4]>0 and (row[2]==0 or row[6] in ["draw","shared"] and row[1]==1):
		result[4]+=2 if row[1]==1 else 3
	else:
		result[2]+=1 if row[3]>1 else (2 if row[1]==1 else 3)
	return result

static func delta(row:Array) -> String:
	var trained=upgrade(row)
	if trained[2]!=row[2]:
		var bonus=trained[2]-row[2]
		if row[3]>1: return "타격당 피해 +%d (총 +%d)"%[bonus,bonus*row[3]]
		return "피해 +%d"%bonus
	if trained[4]!=row[4]: return "방어 +%d"%(trained[4]-row[4])
	return EFFECT_LABELS[row[6]]%(trained[7]-row[7])
