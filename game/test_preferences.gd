extends SceneTree

const Preferences=preload("res://preferences.gd")

func _initialize():
	var directory="res://.godot/test_preferences_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	var path=directory.path_join("display.var")
	var settings=Preferences.new(path)
	var defaults={"large":false,"contrast":false,"tips":true,"reduced":false,"sfx":false}
	assert(settings.read()==defaults and settings.warning.is_empty())
	var copy=settings.read()
	copy.large=true
	assert(settings.read()==defaults)
	assert(settings.save(defaults))
	for bits in range(17):
		var legacy=FileAccess.open(path,FileAccess.WRITE)
		legacy.store_32(0x50524631)
		legacy.store_8(bits)
		legacy.store_8(bits^255)
		legacy.close()
		assert(settings.read()=={"large":bool(bits&1),"contrast":bool(bits&2),"tips":bool(bits&4),"reduced":bool(bits&8),"sfx":bits==16})
		assert(settings.warning.is_empty())
	for n in range(32):
		var options={"large":bool(n&1),"contrast":bool(n&2),"tips":bool(n&4),"reduced":bool(n&8),"sfx":bool(n&16)}
		assert(settings.save(options) and settings.warning.is_empty())
		assert(Preferences.new(path).read()==options)
	for bad in [{},{"large":1,"contrast":false,"tips":true,"reduced":false,"sfx":false},{"large":true,"contrast":true,"tips":true,"reduced":1,"sfx":false},{"large":true,"contrast":true,"tips":true,"reduced":false,"sfx":1},{"large":true,"contrast":true,"tips":true,"reduced":true,"sfx":true,"extra":true}]:
		assert(not settings.save(bad) and not settings.warning.is_empty())
	assert(settings.read()=={"large":true,"contrast":true,"tips":true,"reduced":true,"sfx":true})
	var file=FileAccess.open(path,FileAccess.READ_WRITE)
	file.seek(4)
	file.store_8(6)
	file.close()
	assert(settings.read()=={"large":false,"contrast":true,"tips":true,"reduced":true,"sfx":true} and not settings.warning.is_empty())
	assert(settings.save(defaults) and settings.read()==defaults)
	file=FileAccess.open(path,FileAccess.WRITE)
	file.store_8(1)
	file.close()
	assert(settings.read()=={"large":false,"contrast":true,"tips":true,"reduced":true,"sfx":true})
	assert(DirAccess.remove_absolute(path+".bak")==OK)
	assert(settings.read()==defaults and not settings.warning.is_empty())
	assert(DirAccess.remove_absolute(path)==OK)
	assert(DirAccess.remove_absolute(directory)==OK)
	print("PASS preferences: 32 combinations, legacy flags, validation, backup, corruption and recovery")
	quit()
