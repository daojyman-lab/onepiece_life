extends SceneTree
const Collection = preload("res://collection.gd")
var path = "res://.test-endings-%s-%s.json" % [OS.get_process_id(),Time.get_ticks_usec()]

func fixture(text):
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(text)
	file.close()

func _initialize():
	assert(not FileAccess.file_exists(path))
	var a=Collection.new(path)
	var b=Collection.new(path)
	assert(a.unlocked()==[] and a.warning=="")
	assert(not a.unlock(-1) and not a.unlock(10) and not FileAccess.file_exists(path))
	assert(a.unlock(9) and b.unlock(0) and a.unlock(5))
	var before=FileAccess.get_file_as_string(path)
	assert(not b.unlock(0) and b.warning=="")
	assert(FileAccess.get_file_as_string(path)==before)
	assert(Collection.new(path).unlocked()==[0,5,9])
	fixture('{"version":1,"unlocked":[9,4,2,4,2]}')
	assert(a.unlocked()==[2,4,9] and a.warning=="")
	assert(a.highest==1)
	assert(a.unlock(8) and b.unlocked()==[2,4,8,9])
	for item in b.unlocked(): assert(item is int)
	for text in ['{"version":1,"unlocked":[1],"highest":11}','{','null','[]','{"version":2,"unlocked":[4]}','{"version":1,"unlocked":false}','{"version":1,"unlocked":[2,3.5,-1,10,"5",null,true,9]}']:
		fixture(text)
		var ids=a.unlocked()
		assert(ids==([2,9] if "3.5" in text else ([1] if "highest" in text else [])))
		assert(a.warning!="" and not a.unlock(1) and a.warning!="")
		assert(FileAccess.get_file_as_string(path)==text)
	var result=DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	assert(result==OK and a.unlocked()==[] and a.warning=="")
	print("PASS ending collection, duplicate unlocks, independent instances, corruption and version protection")
	quit()
