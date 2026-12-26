extends SceneTree
const Save=preload("res://checkpoint.gd")
var ui
var path="res://.test-gallery-%s"%OS.get_process_id()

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
	press("결말 도감")
	press("미발견")
	press("결말 목록")
	press("돌아가기")
	assert(ui.checkpoint.generation==0)
	for i in range(3): ui.life.choose(0)
	ui.depart()
	var t=ui.trip
	for chapter in range(1,6):
		if chapter>1:
			t.advance(true)
			t.step=11
			ui.arrive("보스")
			ui.render()
			press("결전 시작")
		ui.state.enemy=0
		ui.render()
		press("전리품 확인")
	assert(t.page=="ending")
	var run=ui.life.run_id
	assert(ui.ledger.summary().wins==1)
	press("결산")
	press("돌아가기")
	var id=t.boons.epilogue
	assert(ui.endings.unlocked()==[id])
	ui.queue_free()
	open_game()
	assert(ui.trip.page=="ending" and ui.trip.boons.epilogue==id)
	press("항해 기록")
	assert(ui.trip.victories.size()==5 and ui.gallery==-3)
	press("노년의 항해록으로")
	press("새 인생")
	var generation=ui.checkpoint.generation
	press("결말 도감")
	press(ui.Epilogues.STORIES[id][0])
	assert(ui.gallery==id)
	press("결말 목록")
	press("돌아가기")
	assert(ui.checkpoint.generation==generation and ui.endings.unlocked()==[id])
	assert(ui.ledger.summary().lives==1)
	for file in [path+"-runs/"+run+".var",path+"-runs",ui.checkpoint.slot(0),ui.checkpoint.slot(1),path+"-endings.json"]:
		assert(DirAccess.remove_absolute(ProjectSettings.globalize_path(file))==OK)
	ui.queue_free()
	print("PASS gallery reveal, archive, restart and read-only browsing")
	quit()
