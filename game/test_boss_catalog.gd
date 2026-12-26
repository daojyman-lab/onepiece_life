extends SceneTree

const Reader=preload("res://archive_reader.gd")
const Trials=preload("res://hidden_boss.gd").BOSSES

func find_boss(reader,title):
	reader.search(title)
	var rows=reader.filtered()
	assert(rows.size()==1 and title in rows[0])
	return rows[0]

func _initialize():
	var bosses=JSON.parse_string(FileAccess.get_file_as_string("res://routes.json")).routesBoss
	var title=bosses[1][0][0]
	var other=bosses[1][1][0]
	var empty=Reader.new()
	empty.load_catalog([],7)
	assert(empty.tab==7 and empty.pages[7].size()==24)
	for name in [title,other,Trials[0][0]]:
		empty.search(name)
		assert(empty.filtered().is_empty())
	var first={"victories":[[2,title,7,true],[2,other,1,false]],"trial":[0,false,1]}
	var next={"victories":[[2,title,4,true]],"trial":[1,true,8]}
	var last={"victories":[[2,title,1,false]],"trial":[1,true,5]}
	for entries in [[first,next,last],[last,next,first]]:
		var before=var_to_bytes(entries)
		var reader=Reader.new()
		reader.load_catalog(entries,7)
		assert(reader.pages[7].size()==24)
		reader.filter_by(1,"")
		assert(reader.filtered().size()==3)
		var normal=find_boss(reader,title)
		assert("격파 2회" in normal and "최단 4턴" in normal)
		var trial=find_boss(reader,Trials[1][0])
		assert("격파 2회" in trial and "최단 5턴" in trial)
		var defeat=find_boss(reader,Trials[0][0])
		assert("최단" not in defeat)
		reader.search("격파 2회 4턴")
		assert(reader.filtered()==[normal])
		reader.filter_by(0,"")
		for name in [other,Trials[2][0]]:
			reader.search(name)
			assert(reader.filtered().is_empty())
		assert(var_to_bytes(entries)==before)
	print("PASS boss catalog, merged wins, fastest clears, trial losses and concealed names")
	quit()
