extends SceneTree
## Pictures of the loading screen, to compare with its design.
##     Godot --always-on-top --path . -s tools/loading_shot.gd -- OUT_DIR [progress ...]
## Shows the screen with the axolotl and the first tip at each progress (default 0.6) and
## saves loading_<progress>.png in OUT_DIR, at the window's size.

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://"
	var at: Array = Array(args.slice(1)).map(func(a: String) -> float: return float(a))
	if at.is_empty():
		at = [0.6]
	DisplayServer.window_set_size(Vector2i(1672, 941))
	var ls := LoadingScreen.open(self)
	await ls.shown
	await process_frame
	ls.art_rect.texture = UiKit.art(DB.by_name("Dreamreef Anchorite"))
	ls.set_tip(LoadingScreen.TIPS[0])
	ls.set_process(false)
	for p: float in at:
		ls._show(p)
		for i in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out.path_join("loading_%s.png" % str(p)))
	quit()
