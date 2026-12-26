extends SceneTree
const Book=preload("res://logbook.gd")
const A="0123456789abcdef0123456789abcdef"
const B="123456789abcdef0123456789abcdef0"
const C="abcdef0123456789abcdef0123456789"

func _initialize():
	var path="res://.godot/test_logbook_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	var book=Book.new(path)
	assert(book.summary()=={"xp":0,"level":1,"lives":0,"wins":0,"best":0})
	var entry={"xp":199,"win":false,"ascension":10,"snapshot":{3:["배",true,8]}}
	for invalid in ["",A.to_upper(),A.left(31),"../"+A,"-"+A.left(31),"x"+A.left(31)]:
		assert(not book.record(invalid,entry))
	for bad in [{},{"xp":-1,"win":false,"ascension":1},{"xp":5,"win":1,"ascension":1},{"xp":10,"win":true,"ascension":11}]:
		assert(not book.record(A,bad))
	assert(book.record(A,entry))
	assert(book.record(A,entry))
	assert(book.read_entry(A)==entry and book.summary().level==1)
	var win={"xp":1,"win":true,"ascension":4}
	assert(not book.record(A,win) and not book.warning.is_empty())
	assert(book.record(B,win))
	book=Book.new(path)
	assert(book.ids()==[B,A])
	assert(book.summary()=={"xp":200,"level":2,"lives":2,"wins":1,"best":4})
	var filename=path.path_join(C+".var")
	assert(DirAccess.copy_absolute(path.path_join(B+".var"),filename)==OK)
	assert(book.read_entry(C).is_empty() and not book.warning.is_empty())
	var damaged=FileAccess.open(filename,FileAccess.WRITE)
	damaged.store_32(123)
	damaged.close()
	assert(not book.record(C,win))
	var f=FileAccess.open(path.path_join(A+".var"),FileAccess.READ_WRITE)
	f.seek_end(-1)
	var last=f.get_8()
	f.seek_end(-1)
	f.store_8(last^1)
	f.close()
	assert(book.ids()==[B])
	assert(book.summary()=={"xp":1,"level":1,"lives":1,"wins":1,"best":4})
	assert(not book.warning.is_empty() and not book.record(A,entry))
	for id in [A,B,C]: assert(DirAccess.remove_absolute(path.path_join(id+".var"))==OK)
	assert(DirAccess.remove_absolute(path)==OK)
	print("PASS logbook persistence, idempotence, XP threshold, conflict and corruption isolation")
	quit()
