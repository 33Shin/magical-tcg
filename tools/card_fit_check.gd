extends SceneTree
## Checks that every card face fits in every language: builds each face (no drawing)
## and reports what CardFace.build found no room for (rules or Tactic text running past
## its box, a flavour line cut off; a creature with long rules shows no flavour line, by
## design) and every one-line label whose text is wider than its box (type line, badges,
## ability header, attack name). Run from the
## project folder:
##   Godot --path . --headless -s tools/card_fit_check.gd [-- --lang=<code>] [-- --all]
## A problem English already has is shown once, under English, and not again for every
## language (unless --all). Exits 1 when any language has a problem of its own.


func _init() -> void:
	I18n.start()
	var only := ""
	var all := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--lang="):
			only = a.trim_prefix("--lang=")
		elif a == "--all":
			all = true
	var en := {}
	var own := 0
	for code: String in I18n.codes():
		if only != "" and code != only and code != "en":
			continue
		I18n.set_lang(code)
		var n := 0
		for d: Dictionary in DB.CARDS:
			var notes := _check(d)
			if code == "en":
				en[d.name] = notes
			elif not all:
				notes = notes.filter(func(x: String) -> bool: return not (en[d.name] as Array).has(x))
			for x: String in notes:
				print("%-6s %-34s %s" % [code, d.name, x])
			n += notes.size()
		print("%-6s %d problem(s)%s" % [code, n, "" if code == "en" or all else " of its own"])
		if code != "en":
			own += n
	I18n.set_lang("en")
	quit(1 if own > 0 else 0)


## What does not fit on card `d`'s face in the language in use.
func _check(d: Dictionary) -> Array:
	CardFace.fit_notes.clear()
	var vp := CardFace.build(d)
	var out: Array = CardFace.fit_notes.duplicate()
	_labels(vp, out)
	vp.free()
	return out


func _labels(n: Node, out: Array) -> void:
	for c in n.get_children():
		_labels(c, out)
	var l := n as Label
	if l == null or l.text == "" or l.autowrap_mode != TextServer.AUTOWRAP_OFF or not l.clip_text:
		return
	var f := l.get_theme_font("font")
	var fs := l.get_theme_font_size("font_size")
	var w := f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if w > l.size.x + 1.0:
		out.append("cut off by %dpx: \"%s\"" % [ceili(w - l.size.x), l.text])
