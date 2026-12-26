extends SceneTree

const Reader=preload("res://archive_reader.gd")
const EventCatalog=preload("res://event_catalog.gd")
const Events=preload("res://events.gd")

func check_rewards(rows:Array):
	var ids=range(rows.size())
	for mask in range(4):
		var choices={}
		if mask:
			for id in ids: choices[id]=mask
		var lines=EventCatalog.collect([{"events":ids,"event_choices":choices}]).lines
		assert(lines.size()==rows.size())
		for id in ids:
			var row=rows[id]
			var line:String=lines[id]
			assert(row[0] in line and ("기본 보상" in line)==(mask!=0),line)
			for index in range(2):
				var label=Events.LABEL[row[4+index]]
				if mask & (1<<index):
					assert(row[2+index] in line and label in line,line)
				elif not (mask & (1<<(1-index))) or label not in Events.LABEL[row[5-index]]:
					assert(label not in line,line)

func entry_line(reader,event):
	reader.search(event[0])
	var rows=reader.filtered()
	assert(rows.size()==1 and event[0] in rows[0])
	return rows[0]

func _initialize():
	var events=JSON.parse_string(FileAccess.get_file_as_string("res://routes.json")).adventures
	check_rewards(events+Events.EXTRA)
	var lookup=Reader.new()
	lookup.load_catalog([{"events":[0],"event_choices":{0:1}}],6)
	lookup.search(Events.LABEL[events[0][4]])
	assert(lookup.filtered().size()==1)
	lookup.search(Events.LABEL[events[0][5]])
	assert(lookup.filtered().is_empty())
	var performer={"win":true,"events":[69,76],"event_choices":{69:1,76:2}}
	var loss={"win":false,"events":[69,76],"event_choices":{69:2,76:1}}
	var page=EventCatalog.collect([performer,performer,loss]).lines
	assert("노년의 회상 1/4" in page[1] and "노년의 회상" not in page[0])
	assert("노년의 회상" not in page[2])
	loss.win=true
	assert("노년의 회상 2/4" in EventCatalog.collect([performer,loss]).lines[1])
	var legacy={"events":[2]}
	var paid={"events":[0,0,1],"event_choices":{0:1,1:2}}
	var free={"events":[0,3],"event_choices":{0:2,3:3}}
	var one=Reader.new()
	one.load_catalog([paid,paid,legacy],6)
	assert(one.tab==6 and one.pages[6].size()>=events.size())
	var line=entry_line(one,events[0])
	assert("선택 1/2" in line and events[0][2] in line and events[0][3] not in line)
	line=entry_line(one,events[1])
	assert("선택 1/2" in line and events[1][3] in line and events[1][2] not in line)
	line=entry_line(one,events[2])
	assert(events[2][2] not in line and events[2][3] not in line)
	for hidden in [events[0][3],events[1][2],events[2][2],events[2][3],events[3][0]]:
		one.search(hidden)
		assert(one.filtered().is_empty())
	for entries in [[paid,free,legacy,paid],[free,paid,legacy,free]]:
		var reader=Reader.new()
		reader.load_catalog(entries,6)
		reader.filter_by(1,"")
		assert(reader.filtered().size()==4)
		for id in [0,3]:
			line=entry_line(reader,events[id])
			assert("선택 2/2" in line and events[id][2] in line and events[id][3] in line)
		reader.search(events[0][2]+" "+events[0][3])
		assert(reader.filtered().size()==1 and events[0][0] in reader.filtered()[0])
		reader.filter_by(2,"")
		assert(reader.filtered().is_empty())
		reader.search(events[4][0])
		assert(reader.filtered().is_empty())
	print("PASS event catalog, hidden choices, legacy visits, duplicate and merged outcomes")
	quit()
