extends SceneTree

const Reader=preload("res://archive_reader.gd")
const CrewStories=preload("res://crew_stories.gd")
const Voyage=preload("res://voyage.gd")

func _initialize():
	var win={"win":true,"hires":[0,3],"conversations":{0:true,3:false}}
	var entries=[win,win,{"win":false,"hires":[0,99],"conversations":{0:false,99:true}},
		{"win":true,"hires":[99],"conversations":{}}]
	var before=var_to_bytes(entries)
	var reader=Reader.new()
	reader.load_catalog(entries,9)
	assert(reader.tab==9 and reader.pages[9].size()==200)
	assert("2/200" in reader.tabs[9])
	reader.filter_by(1,"")
	assert(reader.filtered().size()==2)
	reader.filter_by(1,Voyage.JOBS[0])
	assert(reader.filtered().size()==1 and CrewStories.PERSONAL[0][4] in reader.filtered()[0])
	reader.filter_by(1,Voyage.JOBS[1])
	assert(reader.filtered().size()==1 and CrewStories.PERSONAL[3][5] in reader.filtered()[0])
	reader.filter_by(2,"")
	assert(reader.filtered().size()==198)
	reader.filter_by(0,"")
	for hidden in [CrewStories.PERSONAL[0][5],CrewStories.PERSONAL[3][4],CrewStories.PERSONAL[99][4]]:
		reader.search(hidden)
		assert(reader.filtered().is_empty())
	assert(before==var_to_bytes(entries))
	var all_entries=[]
	for choice in [true,false]:
		var choices={}
		for id in range(100): choices[id]=choice
		all_entries.append({"win":true,"hires":range(100),"conversations":choices})
	var complete=Reader.new()
	complete.load_catalog(all_entries,9)
	complete.filter_by(1,"")
	var lines=complete.filtered()
	assert(lines.size()==200)
	var text="\n".join(lines)
	for story in CrewStories.PERSONAL:
		assert(story[4] in text and story[5] in text)
	complete.filter_by(2,"")
	assert(complete.filtered().is_empty())
	print("PASS crew endings, duplicate wins, isolated losses, job filters and both outcomes")
	quit()
