extends RefCounted

const MAGIC=0x4c4f4731
const MAX_BYTES=8*1024*1024
var directory:String
var warning:String=""

func _init(path:String):
	directory=path

func _id_ok(id:String) -> bool:
	return id.length()==32 and id==id.to_lower() and id.is_valid_hex_number(false) and not id.begins_with("-") and not id.begins_with("+")

func _entry_ok(entry) -> bool:
	return entry is Dictionary and entry.get("xp") is int and entry.xp>=0 and entry.xp<=2147483647 and entry.get("win") is bool and entry.get("ascension") is int and entry.ascension in range(11)

func _digest(bytes:PackedByteArray) -> PackedByteArray:
	var context=HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(bytes)
	return context.finish()

func _load(path:String,id:String,modified:Dictionary={}) -> Dictionary:
	var f=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()<44 or f.get_length()>MAX_BYTES+40: return {}
	if f.get_32()!=MAGIC: return {}
	var checksum=f.get_buffer(32)
	var length=f.get_32()
	if length<4 or length!=f.get_length()-40: return {}
	if _digest(f.get_buffer(length))!=checksum: return {}
	f.seek(36)
	var saved=f.get_var(false)
	if not saved is Dictionary or saved.get("id")!=id or not _entry_ok(saved.get("entry")): return {}
	modified[id]=saved.get("created",0)
	return saved.entry

func read_entry(id:String) -> Dictionary:
	if not _id_ok(id): return {}
	var path=directory.path_join(id+".var")
	if not FileAccess.file_exists(path): return {}
	var result=_load(path,id)
	if result.is_empty(): warning="읽을 수 없는 항해 기록이 있어 집계에서 제외했습니다."
	return result

func ids() -> Array:
	warning=""
	var result=[]
	if not DirAccess.dir_exists_absolute(directory): return result
	var dir=DirAccess.open(directory)
	if not dir:
		warning="항해 기록 폴더를 열 수 없습니다."
		return result
	var modified={}
	for filename in dir.get_files():
		var id=filename.get_basename()
		if not filename.ends_with(".var") or not _id_ok(id): continue
		if _load(directory.path_join(filename),id,modified).is_empty():
			warning="읽을 수 없는 항해 기록이 있어 집계에서 제외했습니다."
			continue
		result.append(id)
	result.sort_custom(func(a,b): return modified[a]>modified[b] if modified[a]!=modified[b] else a>b)
	return result

func summary() -> Dictionary:
	warning=""
	var result={"xp":0,"level":1,"lives":0,"wins":0,"best":0}
	if not DirAccess.dir_exists_absolute(directory): return result
	var dir=DirAccess.open(directory)
	if not dir:
		warning="항해 기록 폴더를 열 수 없습니다."
		return result
	for filename in dir.get_files():
		if not filename.ends_with(".var") or not _id_ok(filename.get_basename()): continue
		var entry=read_entry(filename.get_basename())
		if entry.is_empty(): continue
		result.xp+=entry.xp
		result.lives+=1
		if entry.win:
			result.wins+=1
			result.best=maxi(result.best,entry.ascension)
	result.level=1+floori(result.xp/200.0)
	return result

func record(id:String,entry:Dictionary) -> bool:
	warning=""
	if not _id_ok(id) or not _entry_ok(entry):
		warning="항해 기록의 형식이 올바르지 않습니다."
		return false
	var path=directory.path_join(id+".var")
	if FileAccess.file_exists(path):
		if read_entry(id)==entry: return true
		if warning.is_empty(): warning="같은 항해에 다른 기록이 있어 기존 기록을 유지했습니다."
		return false
	warning="항해 기록을 저장하지 못했습니다."
	if DirAccess.make_dir_recursive_absolute(directory)!=OK: return false
	var data=var_to_bytes({"id":id,"entry":entry,"created":int(Time.get_unix_time_from_system()*1000000.0)})
	if data.is_empty() or data.size()>MAX_BYTES: return false
	var temp=path+".tmp"
	var file=FileAccess.open(temp,FileAccess.WRITE)
	if not file: return false
	file.store_32(MAGIC)
	file.store_buffer(_digest(data))
	file.store_32(data.size())
	file.store_buffer(data)
	file.flush()
	var error=file.get_error()
	file.close()
	if error!=OK or _load(temp,id)!=entry: return false
	if FileAccess.file_exists(path) or DirAccess.rename_absolute(temp,path)!=OK: return false
	warning=""
	return true
