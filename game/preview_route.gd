# Local rendering check. Requires a graphical Godot display driver.
extends SceneTree
func _initialize():
	call_deferred("capture")

func capture():
	if DisplayServer.window_get_current_screen()==DisplayServer.get_primary_screen():
		quit(1)
		return
	print("Secondary window ",root.position)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.size=Vector2i(960,490)
	var chart=preload("res://route_map.gd").new()
	root.add_child(chart)
	chart.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var route=[["전투","사건","선술집"],["상점","수련"],["인연","보물","강적"],["사건","수련"],["전투","상점"],["강적","보물"],["인연","전투","정비","선술집"],["전투","상점"],["사건","강적"],["수련","전투"],["정비"],["보스"]]
	chart.setup(route,2,{"chapter":2,"life":{"ascension":0},"boons":{"route_log":[[2,0,"전투"],[2,1,"상점"]]}})
	await process_frame
	chart.stops[6].grab_focus()
	RenderingServer.force_draw(false)
	var img=root.get_texture().get_image()
	if img==null or img.is_empty() or img.save_png("res://.route-check.png")!=OK:
		quit(1)
		return
	print("PASS route preview ",img.get_size())
	quit()
