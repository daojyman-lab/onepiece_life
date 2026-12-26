extends Control

const Analysis=preload("res://deck_analysis.gd")
const COLORS=[Color("#61dbc8"),Color("#7bbdf7"),Color("#ffcb65"),Color("#f58979")]

var cards:Array=[]:
	set(value):
		cards=value.duplicate()
		queue_redraw()

func _init():
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func _draw():
	var scale_factor=minf(size.x/300.0,size.y/90.0)
	if scale_factor<=0: return
	var stats=Analysis.summarize(cards)
	var counts=stats.costs
	var width=236 if stats.x_count else 288
	var peak=maxi(1,counts.max())
	draw_set_transform(size*0.5-Vector2(150,45)*scale_factor,0,Vector2.ONE*scale_factor)
	var font=ThemeDB.fallback_font
	draw_rect(Rect2(0,0,300,90),Color("#101b31"))
	for y in [20,43,66]:
		draw_line(Vector2(8,y),Vector2(width+4,y),Color("#34465c"),1)
	if stats.x_count:
		draw_rect(Rect2(246,15,49,60),Color("#34294e"))
		draw_string(font,Vector2(246,39),"X",HORIZONTAL_ALIGNMENT_CENTER,49,17,Color("#dcbbff"))
		draw_string(font,Vector2(246,62),str(stats.x_count),HORIZONTAL_ALIGNMENT_CENTER,49,16,Color("#fff5da"))
	for i in range(4):
		var x=6+width*(i+0.5)/4
		var h=46.0*counts[i]/peak
		if h>0:
			draw_rect(Rect2(x-20,66-h,40,h),COLORS[i].darkened(0.23))
			draw_rect(Rect2(x-20,66-h,40,minf(h,3)),COLORS[i])
		draw_string(font,Vector2(x-32,62-h),str(counts[i]),HORIZONTAL_ALIGNMENT_CENTER,64,15,Color("#fff5da"))
		draw_string(font,Vector2(x-32,84),"3+" if i==3 else str(i),HORIZONTAL_ALIGNMENT_CENTER,64,14,COLORS[i])
