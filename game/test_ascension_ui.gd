extends SceneTree
const Save=preload("res://checkpoint.gd")
var ui
var path="res://.test-ascension-%s"%OS.get_process_id()

func open_game():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=Save.new(path)
	root.add_child(ui)

func press(label):
	for b in ui.find_children("*","Button",true,false):
		if label in b.text and not b.disabled:
			b.pressed.emit()
			return
	assert(false,label)

func _initialize():
	call_deferred("check")

func check():
	open_game()
	var book=ui.endings
	assert(not book.unlock(0,1))
	assert(book.unlock(0))
	ui.render()
	press("난이도 변경")
	ui.choose_level(2)
	assert(ui.life.ascension==0)
	for n in range(1,10):
		assert(book.unlock(0,n))
		assert(not book.unlock(0,n))
	assert(book.highest==10 and not book.unlock(0,10))
	ui.render()
	press("난이도 변경")
	press("승천 10")
	assert(ui.life.ascension==10)
	ui.queue_free()
	open_game()
	assert(ui.life.ascension==10)
	for i in range(3): ui.life.choose(0)
	ui.depart()
	ui.choose_level(0)
	assert(ui.life.ascension==10 and ui.state.echoes.ascension==10)
	ui.checkpoint.save(ui.life,ui.trip,ui.state)
	ui.queue_free()
	open_game()
	assert(ui.state.echoes.ascension==10)
	ui.state.enemy=0
	ui.render()
	press("전리품 확인")
	ui.trip.advance(true)
	assert("매 4턴" in preload("res://boss_brief.gd").lines(ui.trip)[1])
	ui.render()
	for file in [ui.checkpoint.slot(0),ui.checkpoint.slot(1),path+"-endings.json"]:
		assert(DirAccess.remove_absolute(ProjectSettings.globalize_path(file))==OK)
	ui.queue_free()
	print("PASS ascension unlock, selection, save, battle and briefing")
	quit()
