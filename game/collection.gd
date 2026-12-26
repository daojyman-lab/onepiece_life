extends RefCounted

const VERSION = 1
const ENDING_COUNT = 10
const MAX_BYTES = 16384

var highest=0
var warning: String = ""
var _path: String

func _init(path: String = "user://endings.json"):
	_path = path

func _valid_number(value) -> bool:
	return value is int or (value is float and is_finite(value) and floor(value)==value)

func unlocked() -> Array:
	highest=0
	warning = ""
	var ids = []
	if not FileAccess.file_exists(_path): return ids
	var file = FileAccess.open(_path,FileAccess.READ)
	if not file or file.get_length()>MAX_BYTES:
		warning = "엔딩 기록을 읽을 수 없어 저장을 중단했습니다."
		return ids
	var parser = JSON.new()
	var parsed = parser.parse(file.get_as_text())
	file.close()
	var data = parser.data
	if parsed!=OK or not data is Dictionary or not _valid_number(data.get("version")):
		warning = "엔딩 기록이 손상되어 원본을 보존했습니다."
		return ids
	if data.version!=VERSION:
		warning = "지원하지 않는 버전의 엔딩 기록입니다. 원본을 보존했습니다."
		return ids
	if not data.get("unlocked") is Array:
		warning = "엔딩 목록을 읽을 수 없어 원본을 보존했습니다."
		return ids
	for item in data.unlocked:
		if not _valid_number(item) or item<0 or item>=ENDING_COUNT:
			warning = "엔딩 기록 일부가 손상되어 읽을 수 있는 항목만 표시합니다."
			continue
		if int(item) not in ids: ids.append(int(item))
	ids.sort()
	var limit=data.get("highest",0 if ids.is_empty() else 1)
	if not _valid_number(limit) or limit<0 or limit>10:
		warning="승천 기록이 손상되어 원본을 보존했습니다."
	else: highest=int(limit)
	return ids

func unlock(id: int,level:int=0) -> bool:
	# Refresh before saving so another session's discoveries or newer format survive.
	var ids = unlocked()
	if not warning.is_empty() or id<0 or id>=ENDING_COUNT or level<0 or level>highest: return false
	var target=maxi(highest,mini(10,level+1))
	if id in ids and target==highest: return false
	if id not in ids: ids.append(id)
	ids.sort()
	var temporary = _path+".tmp-"+str(OS.get_process_id())
	var file = FileAccess.open(temporary,FileAccess.WRITE)
	if not file:
		warning = "엔딩 기록을 저장할 수 없습니다."
		return false
	file.store_string(JSON.stringify({"version":VERSION,"highest":target,"unlocked":ids}))
	file.flush()
	var error = file.get_error()
	file.close()
	var source = ProjectSettings.globalize_path(temporary)
	if error!=OK or DirAccess.rename_absolute(source,ProjectSettings.globalize_path(_path))!=OK:
		DirAccess.remove_absolute(source)
		warning = "엔딩 기록 저장에 실패했습니다."
		return false
	highest=target
	return true
