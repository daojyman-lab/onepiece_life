extends SceneTree
const Badge=preload("res://gift_badge.gd")
const Life=preload("res://childhood.gd")
func _initialize():
	call_deferred("verify")

func verify():
	assert(Badge.KEYS.size()==30)
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	ui.set_anchors_preset(Control.PRESET_TOP_LEFT)
	ui.size=Vector2(880,520)
	for i in range(10):
		ui.life.gift_options=Life.GIFTS.keys().slice(i*3,i*3+3)
		ui.options.large=true
		ui.options.contrast=i%3==0
		var previous=var_to_bytes(ui.life.gift_options)
		ui.render()
		await process_frame
		await process_frame
		var buttons=ui.content.find_children("*","Button",true,false)
		assert(buttons.size()==3)
		for j in range(3):
			var tile=buttons[j]
			var key:String=ui.life.gift_options[j]
			assert(Badge.KEYS.count(key)==1 and tile.badge.key==key and tile.text==key)
			assert(tile.description.text==Life.GIFTS[key])
			assert(tile.description.position.y+tile.description.get_minimum_size().y<=tile.size.y,key)
			assert(tile.badge.position.y+tile.badge.size.y<=110)
			tile.grab_focus()
		assert(previous==var_to_bytes(ui.life.gift_options) and ui.life.gift=="")
	var selected=ui.life.gift_options[1]
	ui.content.find_children("*","Button",true,false)[1].pressed.emit()
	assert(ui.life.gift==selected)
	ui.queue_free()
	print("PASS 30 illustrated gifts, text bounds, focus, choice and unchanged offers")
	quit()
