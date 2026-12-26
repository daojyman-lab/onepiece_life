extends RefCounted

const Combat=preload("res://combat.gd")

static func summarize(cards:Array) -> Dictionary:
	var costs=[0,0,0,0]
	var types={}
	var sum=0
	var x_count=0
	for card in cards:
		var kind=Combat.category_of(card)
		types[kind]=types.get(kind,0)+1
		if Combat.cost_text(card)=="X":
			x_count+=1
			continue
		var cost=Combat.CARDS[card][0]
		costs[clampi(cost,0,3)]+=1
		sum+=cost
	return {"costs":costs,"average":float(sum)/maxi(1,cards.size()-x_count),"types":types,"total":cards.size(),"x_count":x_count}

static func describe(cards:Array) -> String:
	var stats=summarize(cards)
	var groups=[]
	for kind in ["공격","방어","기술","전술","지속","저주"]:
		if stats.types.has(kind): groups.append("%s %d"%[kind,stats.types[kind]])
	var average="%.2f"%stats.average
	if stats.x_count>0:
		if stats.total==stats.x_count: average="—"
		average+=" (X 제외)    ·    X 비용 %d장"%stats.x_count
	return "장착 %d장    ·    평균 기본 비용 %s\n%s"%[stats.total,average,"    ".join(groups)]
