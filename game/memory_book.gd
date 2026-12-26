extends RefCounted

# A reunion belongs to a specific childhood decision, even if its second
# response is shared by all three branches.
static func entry(life, m:Dictionary, first:bool) -> Dictionary:
	if life==null or not life.get("data") is Dictionary: return {}
	var reunions=life.data.get("reunions")
	var id=m.get("id",-1)
	var branch=m.get("branch",-1)
	if not reunions is Array or not id is int or id<0 or id>=reunions.size(): return {}
	if not branch is int or branch not in range(3): return {}
	var reunion=reunions[id]
	if not reunion is Array or reunion.size()<4: return {}
	if not reunion[2] is Array or branch>=reunion[2].size(): return {}
	var answer=reunion[2][branch] if first else reunion[3]
	var start=1 if first else 0
	if not answer is Array or answer.size()<start+3: return {}
	return {
		"id":id, "branch":branch, "first":first,
		"chapter":int(reunion[0]), "title":reunion[1],
		"action":answer[start], "benefit":answer[start+1], "echo":answer[start+2]
	}

static func summary(life, entries:Array) -> Array[String]:
	var lines:Array[String]=[]
	if life==null or not life.get("memories") is Array or not life.get("data") is Dictionary:
		return lines
	var stories=life.data.get("stories")
	if not stories is Array: return lines
	for m in life.memories:
		if not m is Dictionary: continue
		var id=m.get("id",-1)
		var branch=m.get("branch",-1)
		if not id is int or id<0 or id>=stories.size() or not branch is int or branch<0: continue
		var story=stories[id]
		if not story is Array or story.size()<3 or not story[2] is Array or branch>=story[2].size(): continue
		var option=story[2][branch]
		if not option is Array or option.is_empty(): continue
		var echo=""
		for record in entries:
			if not record is Dictionary or record.get("id")!=id or record.get("branch")!=branch: continue
			if record.get("echo") is String and not record.echo.is_empty():
				echo=record.echo
				break
		if echo.is_empty():
			echo="그날의 결심이 아직도 선명하다. “%s”" % option[0]
		lines.append("〈%s〉   %s" % [story[0],echo])
	return lines
