extends RefCounted

const Events=preload("res://events.gd")

static func collect(entries:Array) -> Dictionary:
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://routes.json"))
	var rows=data.adventures+Events.EXTRA
	var collection=Events.collection(entries)
	var visits={}
	var paths={}
	for entry in entries:
		var seen=entry.get("events",[])
		if not seen is Array: continue
		var choices=entry.get("event_choices",{})
		for id in seen:
			if not id is int or id<0 or id>=rows.size(): continue
			visits[id]=visits.get(id,0)+1
			if choices is Dictionary and choices.get(id) in [1,2,3] and choices[id] is int:
				paths[id]=paths.get(id,0) | choices[id]
	var known=[]
	var unknown=[]
	for id in range(rows.size()):
		if not visits.has(id):
			unknown.append("미발견    ·    항해 지도에서 사건을 방문하세요.")
			continue
		var row=rows[id]
		var mask=paths.get(id,0)
		var options=[]
		for index in range(2):
			if mask & (1<<index):
				var cost="유료" if index==0 else "무료"
				options.append("%s · %s    →    기본 보상 · %s"%[cost,row[2+index],Events.LABEL[row[4+index]]])
		var title="%s    ·    방문 %d회    ·    선택 %d/2"%[row[0],visits[id],options.size()]
		if id>=Events.ENCORE_START:
			title+="    ·    노년의 회상 %d/4"%collection.get(id-Events.ENCORE_START,{}).size()
		if options.is_empty(): options.append("이전 항해에 선택 기록이 없습니다.")
		known.append(title+"\n"+row[1]+"\n"+"\n".join(options))
	return {"title":"사건 %d/%d"%[known.size(),rows.size()],"lines":known+unknown}

static func memories(entries:Array) -> Dictionary:
	var collection=Events.collection(entries)
	var lessons=preload("res://events_lessons.gd").ROWS
	var encores=preload("res://events_encore.gd").ROWS
	var texts=preload("res://encore_memories.gd").ROWS
	var known=[]
	var hidden=[]
	for i in range(texts.size()):
		for variant in range(texts[i].size()):
			var route=("첫선택·%s → 재회·%s"%["유료" if variant<2 else "무료","유료" if variant%2==0 else "무료"])
			var title=lessons[i][0]+" → "+encores[i][0]
			if variant in collection.get(i,{}):
				known.append(title+"    ·    "+route+"\n"+texts[i][variant])
			elif collection.has(i):
				hidden.append("미발견    ·    "+title+"    ·    "+route+"\n두 선택을 한 항해에서 마치고 완주하세요.")
			else:
				hidden.append("미발견    ·    항구의 공연자와 다음 해역에서 재회한 뒤 완주하세요.")
	return {"title":"항구 회상 %d/%d"%[known.size(),known.size()+hidden.size()],"lines":known+hidden}
