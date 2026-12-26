extends RefCounted
const Trials=preload("res://hidden_boss.gd")
const Brief=preload("res://boss_brief.gd")

static func collect(entries:Array) -> Dictionary:
	var first=JSON.parse_string(FileAccess.get_file_as_string("res://childhood.json")).bosses
	var routes=JSON.parse_string(FileAccess.get_file_as_string("res://routes.json")).routesBoss
	var list=[]
	for i in range(first.size()): list.append([1,first[i],45,"출항",i])
	for chapter in range(2,6):
		for row in routes[chapter-1]: list.append([chapter,row[0],Brief.Combat.BossPhase.scaled_health(chapter,row[1]),row[2],-1])
	for i in range(Trials.BOSSES.size()):
		var row=Trials.BOSSES[i]
		list.append([6,row[0],row[1],row[2],i])
	var known=[]
	var hidden=[]
	for row in list:
		var stage=row[0]
		var name=row[1]
		var wins=0
		var losses=0
		var best=0
		for entry in entries:
			if not entry is Dictionary: continue
			if stage==6:
				var trial=entry.get("trial",[])
				if not trial is Array or trial.size()!=3 or trial[0]!=row[4]: continue
				if trial[1]==false:
					losses+=1
				elif trial[1]==true and trial[2] is int and trial[2]>0:
					wins+=1
					best=trial[2] if best==0 else mini(best,trial[2])
				continue
			var foe=entry.get("foe",[])
			if entry.get("win",true)==false and entry.get("chapter")==stage and foe is Array and not foe.is_empty() and foe[0]==name:
				losses+=1
			var battles=entry.get("victories",[])
			if not battles is Array: continue
			for battle in battles:
				if not battle is Array or battle.size()!=4 or battle[0]!=stage or battle[1]!=name or battle[3]!=true: continue
				if not battle[2] is int or battle[2]<1: continue
				wins+=1
				best=battle[2] if best==0 else mini(best,battle[2])
		var label="추가 도전" if stage==6 else "%d장"%stage
		if wins+losses==0:
			hidden.append("미발견 · "+label+" · "+(Trials.BOSSES[row[4]][3] if stage==6 else "장 보스와 조우하고 결산하세요."))
			continue
		var line="%s · %s · 격파 %d회 · 패배 %d회"%[label,name,wins,losses]
		if best>0: line+=" · 최단 %d턴"%best
		var c=Brief.Combat.new(null,[],[],[],true)
		c.chapter=mini(5,stage)
		c.kind=row[3]
		if stage==1: c.boss=row[4]
		var tip=Brief._tip(c)
		if stage==1:
			var sequence=[]
			for action in c.PATTERNS[c.boss]:
				sequence.append("방어 +5" if action[1]==0 else "%s %d×%d"%[Brief._target(action[0]),action[2],action[1]])
			tip=" → ".join(sequence)
		if stage>=2: line+=" · "+Brief.Combat.BossPhase.milestones(c.chapter,row[2])
		known.append(line+"\n기본 체력 %d · %s · %s"%[row[2],row[3],tip])
	return {"title":"보스 %d/%d"%[known.size(),list.size()],"lines":known+hidden}
