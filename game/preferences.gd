extends RefCounted

const DEFAULTS={"large":false,"contrast":false,"tips":true,"reduced":false,"sfx":false}
const MAGIC=0x50524631
var path:String
var warning:String=""

func _init(location:String):
	path=location

func _load(file_path:String) -> Dictionary:
	if not FileAccess.file_exists(file_path): return {}
	var file=FileAccess.open(file_path,FileAccess.READ)
	if not file or file.get_length()!=6 or file.get_32()!=MAGIC: return {}
	var bits=file.get_8()
	if bits>31 or file.get_8()!=(bits^255): return {}
	return {"large":bool(bits&1),"contrast":bool(bits&2),"tips":bool(bits&4),"reduced":bool(bits&8),"sfx":bool(bits&16)}

func read() -> Dictionary:
	warning=""
	var options=_load(path)
	if not options.is_empty(): return options
	var backup=_load(path+".bak")
	if not backup.is_empty():
		warning="최근 설정을 읽을 수 없어 이전 설정을 불러왔습니다."
		return backup
	if FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak"):
		warning="설정을 읽을 수 없어 기본값을 사용합니다."
	return DEFAULTS.duplicate()

func save(options:Dictionary) -> bool:
	warning="설정값 형식이 올바르지 않습니다."
	if options.size()!=DEFAULTS.size(): return false
	for key in DEFAULTS:
		if not options.get(key) is bool: return false
	warning="설정을 저장할 수 없습니다."
	if path.is_empty(): return false
	var directory=path.get_base_dir()
	if not directory.is_empty() and not DirAccess.dir_exists_absolute(directory):
		if DirAccess.make_dir_recursive_absolute(directory)!=OK: return false
	var temp=path+".tmp"
	var file=FileAccess.open(temp,FileAccess.WRITE)
	if not file: return false
	var bits=int(options.large)+2*int(options.contrast)+4*int(options.tips)+8*int(options.reduced)+16*int(options.sfx)
	file.store_32(MAGIC)
	file.store_8(bits)
	file.store_8(bits^255)
	file.flush()
	var error=file.get_error()
	file.close()
	if error!=OK or _load(temp)!=options: return false
	# Never replace a healthy backup with a corrupt primary.
	if not _load(path).is_empty():
		if DirAccess.rename_absolute(path,path+".bak")!=OK: return false
	if DirAccess.rename_absolute(temp,path)!=OK: return false
	warning=""
	return true
