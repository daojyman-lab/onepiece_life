extends Control

const SCENES=[preload("res://event_harbor.gd"),preload("res://event_storm.gd"),preload("res://event_rescue.gd"),preload("res://event_shrine.gd")]
const ORIGINAL=[0,2,2,1,0,2,1,2,0,2,2,0,1,0,0,1,0,1,2,1,0,1,0,2]
var event_id=0

func _init():
	custom_minimum_size.y=180
	mouse_filter=MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	clip_contents=true

func _draw():
	var scene=ORIGINAL[event_id] if event_id<ORIGINAL.size() else (event_id-ORIGINAL.size())/10
	if event_id>=preload("res://events.gd").CREW_START: scene=0
	var scale_factor=maxf(size.x/960.0,size.y/160.0)
	draw_set_transform((size-Vector2(960,160)*scale_factor)/2,0,Vector2.ONE*scale_factor)
	SCENES[scene].paint(self,event_id)
