extends SceneTree

const Reader=preload("res://archive_reader.gd")
const Memories=preload("res://encore_memories.gd")

func _initialize():
	var winning={"win":true,"events":[69,76],"event_choices":{69:1,76:2}}
	var entries=[
		winning,winning,
		{"win":false,"events":[69,76],"event_choices":{69:2,76:1}},
		{"win":true,"events":[75],"event_choices":{75:2}},
		{"win":true,"events":[82],"event_choices":{82:2}},
		{"win":true,"events":[70,77]}
	]
	var before=var_to_bytes(entries)
	var reader=Reader.new()
	reader.load_catalog(entries,8)
	assert(reader.tab==8 and reader.pages[8].size()==28)
	assert("1/28" in reader.tabs[8])
	reader.filter_by(1,"")
	var known=reader.filtered()
	assert(known.size()==1 and Memories.ROWS[0][1] in known[0])
	reader.filter_by(2,"")
	var hidden=reader.filtered()
	assert(hidden.size()==27 and hidden.all(func(line): return line.begins_with("미발견")))
	reader.search(Memories.ROWS[0][1])
	assert(reader.filtered().is_empty())
	reader.filter_by(0,"")
	assert(reader.filtered()==known)
	for row in Memories.ROWS:
		for text in row:
			reader.search(text)
			if text==Memories.ROWS[0][1]:
				assert(reader.filtered()==known)
			else:
				assert(reader.filtered().is_empty(),text)
	reader.search("첫선택·유료 → 재회·무료")
	assert(reader.filtered()==known)
	reader.filter_by(2,"")
	reader.search("첫선택·무료")
	assert(reader.filtered().size()==2)
	assert(before==var_to_bytes(entries))
	print("PASS performer memory catalog, exact search, filters and isolated winning choices")
	quit()
