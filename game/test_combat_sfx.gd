extends SceneTree
const Sounds=preload("res://combat_sfx.gd")
func _initialize():
	call_deferred("verify")

func verify():
	var player=Sounds.new()
	root.add_child(player)
	seed(782)
	var expected=randi()
	seed(782)
	player.feedback([],false)
	assert(player.clips.is_empty())
	player.feedback([],true)
	assert(player.stream==player.clips.card)
	player.feedback([[1,"heal",4]],true)
	player.feedback([[-1,"break",3]],true)
	assert(player.stream==player.clips.block)
	player.feedback([[1,"heal",4],[-1,"hit",3]],true)
	assert(player.stream==player.clips.hit)
	assert(randi()==expected)
	for kind in Sounds.LENGTHS:
		var clip=player.clips[kind]
		var bytes=clip.data
		assert(clip.get_length()>0.09 and clip.get_length()<0.25)
		assert(bytes.decode_s16(0)==0 and bytes.decode_s16(bytes.size()-2)==0)
		var peak=0
		for i in range(0,bytes.size(),2):
			peak=maxi(peak,absi(bytes.decode_s16(i)))
		assert(peak>1000 and peak<31000)
	player.stop()
	player.queue_free()
	await create_timer(0.18).timeout
	print("PASS four combat effects, priority, PCM headroom and RNG isolation")
	quit()
