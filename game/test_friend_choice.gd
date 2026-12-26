extends SceneTree
const Life = preload("res://childhood.gd")

func _initialize():
	seed(143)
	assert(Life.FRIENDS.size()==4)
	for id in range(4):
		var entry = Life.FRIENDS[id]
		assert(entry[0]==["항해사","검사","선의","저격수"][id])
		assert(entry.size()==5 and entry[4]==id)
		for field in entry.slice(0,4):
			assert(not field.is_empty())
		for intervene in [false,true]:
			for previous in range(4):
				var life = Life.new()
				for i in range(3): life.choose(i)
				life.boss = previous
				var memories = life.memories.duplicate(true)
				assert(not life.choose_friend(id) and not life.promise(intervene))
				assert(life.choose_mentor(6))
				assert(not life.choose_friend(-1) and not life.choose_friend(4))
				assert(not life.promise(intervene))
				assert(life.choose_friend(id))
				assert(life.boss==previous and not life.promised)
				assert(not life.choose_friend((id+1)%4))
				assert(life.promise(intervene))
				assert(not life.promise(not intervene) and not life.choose_friend(id))
				assert(life.friend_id==id and life.promised)
				assert(life.boss==(id if intervene else previous))
				assert(life.memories==memories and life.notes.size()==3)
	print("PASS 32 first companion branches, mentor gate and single promise")
	quit()
