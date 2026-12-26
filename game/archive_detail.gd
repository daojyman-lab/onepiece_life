extends RefCounted

const JOBS=preload("res://voyage.gd").JOBS
const FRUITS=preload("res://fruit_menu.gd").DATA
const TRIALS=preload("res://hidden_boss.gd").BOSSES
const WIDTH=50

static func _line(out:Array,text:String):
	text=text.replace("\n"," ").replace("\r"," ").strip_edges()
	while text.length()>WIDTH:
		var cut=text.rfind(" ",WIDTH)
		if cut<25: cut=WIDTH
		out.append(text.left(cut))
		text=text.substr(cut).strip_edges()
	if not text.is_empty(): out.append(text)

static func _group(out:Array,label:String,values:Array,copies=false):
	if values.is_empty(): return
	var parts=[]
	if copies:
		var counts={}
		for item in values: counts[item]=counts.get(item,0)+1
		for item in counts:
			parts.append(str(item)+(" ×%d"%counts[item] if counts[item]>1 else ""))
	else: parts=values
	var row=label+"   "
	var separator=""
	for item in parts:
		if row.length()+separator.length()+str(item).length()>WIDTH:
			_line(out,row)
			row=label+"   "
			separator=""
		row+=separator+str(item)
		separator=" · "
	_line(out,row)

static func _route(out:Array,e:Dictionary):
	for note in e.get("notes",[]): _line(out,"유년기   "+str(note))
	if e.get("gift","")!="": _line(out,"첫 선물   "+e.gift)
	var chapters={}
	for stop in e.get("route",[]):
		if not stop is Array or stop.size()<3: continue
		if not chapters.has(stop[0]): chapters[stop[0]]=[]
		chapters[stop[0]].append("%d %s"%[stop[1]+1,stop[2]])
	for chapter in chapters: _group(out,"%d장"%chapter,chapters[chapter])
	for meeting in e.get("journal",[]):
		if meeting is Dictionary:
			_line(out,"재회   "+" · ".join([meeting.get("title",""),meeting.get("action",""),meeting.get("benefit","")].filter(func(s): return s!="")))
	var n=0
	for item in e.get("history",[]):
		n+=1
		_line(out,"%02d   %s"%[n,item])
	if e.get("win",false):
		for line in preload("res://events.gd").memories(e.get("event_choices",{})): _line(out,"항구의 추억   "+line)
		for line in preload("res://crew_stories.gd").endings(e.get("conversations",{})): _line(out,"후일담   "+line)

static func _crew(out:Array,e:Dictionary):
	var gear=e.get("items",{}).get("gear",[])
	var roles=e.get("roles",[])
	var decks=e.get("decks",[])
	var reserve=e.get("reserve",[])
	var maximum=e.get("maximum",[])
	for k in range(maxi(roles.size(),decks.size())):
		var role=roles[k] if k<roles.size() else -1
		var who=JOBS[role] if role in range(JOBS.size()) else "동료"
		if k in e.get("profiles",{}): who+=" "+preload("res://crew_profiles.gd").DATA[e.profiles[k]][0]
		if k==0: who="선장"
		if k==2: who="공용"
		var details=[]
		if k!=2:
			if k<maximum.size(): details.append("최대 체력 %d"%maximum[k])
			if k<gear.size(): details.append(gear[k] if gear[k]!="" else "맨손")
		_line(out,who+"   "+" · ".join(details))
		var powers=[]
		var id=e.get("fruits",{}).get(k,"")
		if id in FRUITS:
			powers.append(FRUITS[id][0]+{"power":" (공격)","guard":" (방어)"}.get(e.get("fruit_paths",{}).get(k,""),""))
		powers.append_array(e.get("haki",{}).get(k,[]))
		_group(out,"능력",powers)
		if k<decks.size(): _group(out,"덱",decks[k],true)
		if k<reserve.size(): _group(out,"보관",reserve[k],true)
	_group(out,"여분 무기",e.get("items",{}).get("bag",[]),true)
	_group(out,"유물",e.get("relics",[]))

static func _combat(out:Array,e:Dictionary):
	var wins=e.get("victories",[])
	if e.has("victories"):
		_line(out,"전투 %d승 · 보스 %d승 · 승리까지 총 %d턴"%[wins.size(),e.get("bosses",0),e.get("turns",0)])
		_line(out,"공격 성장 +%d · 방어 성장 +%d · %d만 베리"%[e.get("strength",0),e.get("defense",0),e.get("gold",0)])
	var combos=e.get("peak_combos",{})
	if preload("res://turn_damage.gd").valid_combos(combos,e.get("damage_stats",{})):
		for chapter in range(1,6):
			if chapter not in combos: continue
			var combo=combos[chapter]
			_line(out,"%d장 최고 피해 %d · %s · %d턴"%[chapter,combo.damage,combo.foe,combo.turn])
			_line(out," → ".join(combo.cards))
	for battle in wins:
		if not battle is Array or battle.size()<4: continue
		_line(out,"%d장   %s%s · %d턴 승리"%[battle[0],"보스 " if battle[3] else "",battle[1],battle[2]])
	var foe=e.get("foe",[])
	if not e.get("win",false) and not foe.is_empty(): _line(out,"마지막 패배   "+str(foe[0]))
	if not e.get("win",false):
		for line in preload("res://turn_damage.gd").recap_lines(e.get("defeat",{})): _line(out,line)
	var trial=e.get("trial",[])
	if trial.size()==3 and trial[0] in range(TRIALS.size()):
		_line(out,"추가 도전   %s · %d턴 %s"%[TRIALS[trial[0]][0],trial[2],"승리" if trial[1] else "패배"])

static func lines(entry:Dictionary,tab:int) -> Array:
	var out=[]
	match tab:
		0: _route(out,entry)
		1: _crew(out,entry)
		2: _combat(out,entry)
	if out.is_empty(): out.append("기록이 없습니다.")
	return out
