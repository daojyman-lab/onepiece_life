extends RefCounted
const Profiles=preload("res://crew_profiles.gd")
const Unlocks=preload("res://card_unlocks.gd")
const Skills=Unlocks.Skills
const Powers=Unlocks.Combat.RolePowers
var level=1
var current=1
var xp=0

func _init(stats):
	current=stats.level
	xp=stats.xp
	level=mini(13,current+1)

# Count each base reward once, at the earliest chapter it can appear.
static func breakdown(rank:int) -> Dictionary:
	var result={"crew":[0,0,0,0,0,0,0],"mentors":0,"cards":[0,0,0,0,0,0,0,0,0],"chapters":[0,0,0,0,0,0]}
	if rank not in range(1,14): return result
	result.mentors=16 if rank==1 else int(rank<=5)
	for id in range(Profiles.DATA.size()):
		if Profiles.level(id)==rank: result.crew[Profiles.role(id)]+=1
	for id in range(Skills.ROWS.size()):
		if Skills.level_of(id)!=rank: continue
		result.cards[Skills.job_of(id)]+=1
		result.chapters[Skills.chapter_of(id)]+=1
	for id in range(Powers.ROWS.size()):
		if Powers.required(id)!=rank: continue
		result.cards[Powers.job_of(id)]+=1
		result.chapters[rank]+=1
	for owner in [0,2]:
		for id in range(Unlocks.group(owner).size()):
			if Unlocks.LEVELS[id]!=rank: continue
			result.cards[7 if owner==0 else 8]+=1
			result.chapters[Unlocks.CHAPTERS[id]]+=1
	return result

func select(rank):
	level=rank

func show(ui):
	ui.caption("항해 레벨별 개방    ·    현재 레벨 %d    ·    누적 %d XP"%[current,xp],24)
	var line
	for rank in range(1,14):
		if rank in [1,8]: line=ui.row()
		ui.archive_button(line,"%d레벨"%rank,select.bind(rank),rank==level)
	var stage=breakdown(level)
	var totals=Unlocks.counts(level)
	var status="개방 완료" if current>=level else "추가로 %d XP 필요"%((level-1)*200-xp)
	ui.caption("%d레벨    ·    %s"%[level,status],22)
	var crew=[]
	var cards=[]
	for i in range(Skills.NAMES.size()):
		if i<7 and stage.crew[i]>0: crew.append("%s %d명"%[Skills.NAMES[i],stage.crew[i]])
		if stage.cards[i]>0: cards.append("%s %d장"%[Skills.NAMES[i],stage.cards[i]])
	ui.caption("동료    "+" · ".join(crew),17)
	if stage.mentors: ui.caption("스승    %d명"%stage.mentors,17)
	if not cards.is_empty():
		ui.caption("전투 보상    "+" · ".join(cards),17)
		var windows=[]
		for chapter in range(2,6):
			if stage.chapters[chapter]: windows.append("%d장부터 %d종"%[chapter,stage.chapters[chapter]])
		ui.caption("등장 시점    "+" · ".join(windows),17)
	ui.caption("누적    동료 %d명 · 스승 %d명 · 연계·직업·지속 카드 %d장"%[totals.crew,totals.mentors,totals.cards],18)
	ui.caption("새로 열린 항목은 다음 인생부터 등장합니다. 전투 보상은 해당 인물의 직업과 진행 중인 장에 따라 달라집니다.",16)
	ui.archive_button(ui.row(),"기록부로",func(): ui.reader=null)
