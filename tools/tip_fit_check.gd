extends SceneTree
## Every loading screen tip, in every language, laid out the way the game lays it out:
## does it stay inside the note?
##     Godot --screen 1 --path . -s tools/tip_fit_check.gd -- [--out=DIR] [--shots=all|bad|worst] [--ink=DIR] [--lang=vi,th]
## For each language and each tip a fresh loading screen is opened showing that tip (the
## game's own path: LoadingScreen.tip_pick), and once it is on screen the tip's label is
## measured: the font size chosen, its lines, the height they take against the note's
## text box, and whether the label has grown past that box. One line per tip is printed
## (and written to DIR/tips.tsv); a line starting with "BAD" does not fit. With --shots
## a picture of the screen is saved in DIR: of every tip, of the bad ones, or of each
## language's tallest tip. The run's exit code is the number of bad tips.
## --ink=DIR also saves each tip's words alone, in the note's own pixels (1577 x 916,
## nothing behind them), to be laid over art/ui/loading/note.png and compared pixel by
## pixel (tools/tip_ink_check.py).

func _initialize() -> void:
	var out := ""
	var shots := "bad"
	var only: Array = []
	var ink := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--shots="):
			shots = a.substr(8)
		elif a.begins_with("--ink="):
			ink = a.substr(6)
		elif a.begins_with("--lang="):
			only = Array(a.substr(7).split(",", false))
	DisplayServer.window_set_size(Vector2i(1600, 900))
	I18n.start()
	var rows: Array = []
	var bad := 0
	for code: String in I18n.codes():
		if not only.is_empty() and not only.has(code):
			continue
		I18n.set_lang(code)
		var worst := -1
		var worst_fill := 0.0
		var shot_of := {}
		for i in LoadingScreen.TIPS.size():
			LoadingScreen.tip_pick = i
			var ls := LoadingScreen.open(self)
			await ls.shown
			ls.set_process(false)
			ls._show(0.6)
			for f in 3:
				await process_frame
			var m := LoadingScreen.measure(ls.tip_label)
			var fits: bool = m.fits
			if not fits:
				bad += 1
			if m.fill > worst_fill:
				worst_fill = m.fill
				worst = i
			var row := "%s\t%s\t%02d\tsize %d\tlines %d\ttext %d of %d high\tlabel %dx%d at %d,%d\t%s\t%s" % [
				"BAD" if not fits else "ok", code, i, m.font_size, m.lines, m.height,
				LoadingScreen.TEXT_BOX.size.y, m.label.size.x, m.label.size.y,
				m.label.position.x, m.label.position.y, "clear" if m.clear else "ON THE GOLD", ls.tip_label.text]
			if ink != "":
				await _save_ink(ls.tip_label, ink.path_join("%s_tip%02d.png" % [code, i]))
			print(row)
			rows.append(row)
			if out != "" and (shots == "all" or (shots == "bad" and not fits) or shots == "worst"):
				# Drawn now: a window kept behind others is not drawn every frame.
				RenderingServer.force_draw()
				shot_of[i] = root.get_texture().get_image()
			ls.queue_free()
			await process_frame
		for i: int in shot_of:
			if shots != "worst" or i == worst:
				(shot_of[i] as Image).save_png(out.path_join("%s_tip%02d.png" % [code, i]))
	LoadingScreen.tip_pick = -1
	if out != "":
		var fa := FileAccess.open(out.path_join("tips.tsv"), FileAccess.WRITE)
		if fa != null:
			fa.store_string("\n".join(rows) + "\n")
			fa.close()
	print("%d tips do not fit" % bad)
	quit(bad)


## Save label `l`'s words alone, drawn where they sit on the note, as a picture the
## size of the note.
func _save_ink(l: Label, path: String) -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(UiKit.tex("loading/note").get_size())
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var copy: Label = l.duplicate()
	vp.add_child(copy)
	await process_frame
	await process_frame
	RenderingServer.force_draw()
	vp.get_texture().get_image().save_png(path)
	vp.queue_free()
