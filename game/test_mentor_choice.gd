extends SceneTree
const Life = preload("res://childhood.gd")

func _initialize():
	seed(812)
	assert(Life.MENTORS.keys()==[6,8,10,14,15,0,1,2,3,4,5,7,9,11,12,13,16,17,18,19])
	for id in [4,12]:
		assert(Life.MENTORS[id][1]=="마무리 일격")
	for id in Life.MENTORS:
		var life = Life.new()
		assert(Life.MENTORS[id].size()==4)
		for value in Life.MENTORS[id]:
			assert(not value.is_empty())
		for i in range(3):
			assert(not life.choose_mentor(id))
			assert(life.mentor==-1)
			life.choose(i)
		var boss = life.boss
		var notes = life.notes.duplicate()
		assert(not life.choose_mentor(-1))
		for invalid in [20,21]:
			assert(not life.choose_mentor(invalid))
		assert(life.choose_mentor(id))
		for other in Life.MENTORS:
			assert(not life.choose_mentor(other))
		assert(life.mentor==id and life.boss==boss and life.notes==notes)
	print("PASS 20 mentor choices, progression gate and single selection")
	quit()
