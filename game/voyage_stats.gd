extends RefCounted

const Damage=preload("res://turn_damage.gd")
var entries=[]
var tier=-1
var show_losses=false

static func summarize(records:Array,level:int=-1,include_defeats:bool=false) -> Dictionary:
	var data={"runs":0,"wins":0,"reached":[0,0,0,0,0],"cleared":[0,0,0,0,0],"losses":{},"tiers":[],"damage":{},"peaks":{},"tracked":0,"close":0}
	for entry in records:
		if not entry is Dictionary or not entry.get("win") is bool: continue
		var chapter=entry.get("chapter")
		var difficulty=entry.get("ascension",0)
		if not chapter is int or chapter not in range(1,6): continue
		if not difficulty is int or difficulty not in range(11): continue
		if difficulty not in data.tiers: data.tiers.append(difficulty)
		if level!=-1 and difficulty!=level: continue
		var stats=entry.get("damage_stats",{})
		if Damage.valid(stats):
			for stage in stats: Damage.merge(data.damage,stage,stats[stage])
		var combos=entry.get("peak_combos",{})
		if Damage.valid_combos(combos,stats):
			for stage in combos:
				if combos[stage].damage>data.peaks.get(stage,{}).get("damage",0):
					data.peaks[stage]=combos[stage].duplicate(true)
		data.runs+=1
		data.wins+=int(entry.win)
		for i in range(chapter):
			data.reached[i]+=1
			if i+1<chapter or entry.win: data.cleared[i]+=1
		if entry.win: continue
		var foe=entry.get("foe",[])
		if foe is Array and not foe.is_empty() and foe[0] is String and not foe[0].is_empty():
			data.losses[foe[0]]=data.losses.get(foe[0],0)+1
		var defeat=entry.get("defeat",{})
		if not defeat is Dictionary or not Damage.valid({chapter:defeat}): continue
		if not defeat.get("remaining") is int or defeat.remaining<0: continue
		data.tracked+=1
		data.close+=int(defeat.remaining<=10)
		if not include_defeats: continue
		Damage.merge(data.damage,chapter,defeat)
		if defeat.peak<=data.peaks.get(chapter,{}).get("damage",0): continue
		var name=foe[0] if foe is Array and not foe.is_empty() else ""
		var combo={"turn":defeat.get("peak_turn"),"damage":defeat.peak,"foe":name,"cards":defeat.get("cards")}
		if Damage.valid_combos({chapter:combo},{chapter:defeat}): data.peaks[chapter]=combo.duplicate(true)
	data.tiers.sort()
	return data

static func rate(n,total):
	return "%.1f%%"%(100.0*n/total) if total else "—"

func choose(level):
	tier=level

func show(ui):
	var data=summarize(entries,tier,show_losses)
	ui.caption("항해 통계    ·    결산한 인생 %d회    ·    완주 %d회    ·    완주율 %s"%[data.runs,data.wins,rate(data.wins,data.runs)],23)
	var tabs=ui.row()
	ui.archive_button(tabs,"전체",choose.bind(-1),tier==-1)
	for i in range(data.tiers.size()):
		if i==5: tabs=ui.row()
		var level=data.tiers[i]
		ui.archive_button(tabs,ui.level_name(level),choose.bind(level),tier==level)
	ui.caption("장별 통과율은 해당 장에 도달한 항해만 집계합니다. 숨겨진 결전은 완주율에 영향을 주지 않습니다.",16)
	for i in range(5):
		var seen=data.reached[i]
		var won=data.cleared[i]
		ui.caption("%d장    ·    도달 %d회    ·    통과 %d회    ·    패배 %d회    ·    통과율 %s"%[i+1,seen,won,seen-won,rate(won,seen)],18)
	if data.tracked:
		ui.caption("마지막 패전 중 적 체력이 10 이하였던 전투    %d / %d회"%[data.close,data.tracked],17)
		var filters=ui.row()
		ui.archive_button(filters,"승리 전투만",func(): show_losses=false,not show_losses)
		ui.archive_button(filters,"마지막 패전 포함",func(): show_losses=true,show_losses)
	if data.damage:
		ui.caption("승리 전투와 기록된 패전의 턴별 카드 피해" if show_losses and data.tracked else "승리한 전투의 턴별 카드 피해",20)
		ui.caption("카드를 사용할 때 줄인 적 체력만 셉니다. 반격과 턴 종료 피해는 제외합니다.",16)
		for chapter in range(1,6):
			if not data.damage.has(chapter): continue
			var row=data.damage[chapter]
			ui.caption("%d장   ·   %d턴   ·   평균 %.1f   ·   최고 %d   ·   %d 이상 %s"%[chapter,row.turns,float(row.total)/row.turns,row.peak,Damage.HIGH,rate(row.high,row.turns)],17)
			if chapter in data.peaks and data.peaks[chapter].damage==row.peak:
				var combo=data.peaks[chapter]
				ui.caption("%s %d턴   ·   %s"%[combo.foe,combo.turn," → ".join(combo.cards)],16)
	var foes=data.losses.keys()
	foes.sort_custom(func(a,b): return a<b if data.losses[a]==data.losses[b] else data.losses[a]>data.losses[b])
	if foes:
		ui.caption("가장 자주 패배한 상대",19)
		for foe in foes.slice(0,3): ui.caption("%s    ·    %d회"%[foe,data.losses[foe]],17)
	ui.archive_button(ui.row(),"기록부로",func(): ui.reader=null)
