class_name UiAudit
extends Node
## `--ui-audit=<file>`: look for interface text that does not fit where it is drawn, in
## whatever language the run is in (--lang). Every quarter second (and at each --ui
## shot, see audit_now) every visible Label, Button and RichTextLabel is measured: the
## box its words actually take, aligned as the control aligns them, is compared with
##   - the control's own box (wrapped lines that run out of room, cut-off text),
##   - each sized ancestor up to the screen (a word sticking out of its frame or panel),
##   - the window.
## A finding has to be seen twice in the same place to count, so windows still flying in
## are not reported. Each is written once as a line to the file:
##   <tag>\t<problem>\t<node path>\t<text>\t<ink rect>\t<frame rect>
## and the screen is saved beside it as <file stem>_<n>.png with the rect, to look at.
## --ui-audit-tag=<name> names the run in each line (the screen it was opened on).

static var _me: UiAudit = null

var out := ""
var tag := ""
var _seen := {}
var _pending := {}
var _n := 0
var _t := 0.0


static func start(tree: SceneTree, file: String, name_tag: String) -> void:
	_me = UiAudit.new()
	_me.out = file
	_me.tag = name_tag
	_me.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child.call_deferred(_me)
	if name_tag == "loading":
		_me._tips.call_deferred()


## Tag "loading": the loading screen with each tip in turn, a picture of each, then quit.
func _tips() -> void:
	var ls := LoadingScreen.open(get_tree())
	await ls.shown
	ls.set_process(false)
	ls._show(0.6)
	for i in LoadingScreen.TIPS.size():
		ls.set_tip(tr(LoadingScreen.TIPS[i]))
		for f in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_scan(true)
		get_viewport().get_texture().get_image().save_png("%s_tip%02d.png" % [out.get_basename(), i])
	get_tree().quit()


## A scan now, counted at once (the screen is settled: a --ui shot is being saved).
static func audit_now() -> void:
	if _me != null:
		_me._scan(true)


## Check a card face just drawn (its SubViewport, before it is baked): each finding is
## written at once, with the card's id, and the face saved beside the report.
static func audit_face(id: String, vp: SubViewport) -> void:
	if _me == null:
		return
	var found := {}
	_me._walk(vp, found)
	for k: String in found:
		var f: Array = found[k]
		var key := id + "|" + k
		if _me._seen.has(key):
			continue
		_me._seen[key] = true
		_me._write("face %s" % id, f)
		vp.get_texture().get_image().save_png("%s_face_%s.png" % [_me.out.get_basename(), id])


func _process(dt: float) -> void:
	_t += dt / maxf(Engine.time_scale, 0.001)
	if _t < 0.25:
		return
	_t = 0.0
	_scan(false)


func _scan(settled: bool) -> void:
	var found := {}
	_walk(get_tree().root, found)
	var fresh := {}
	for k: String in found:
		if _seen.has(k):
			continue
		if settled or _pending.has(k):
			_report(k, found[k])
		else:
			fresh[k] = true
	_pending = fresh


func _walk(n: Node, found: Dictionary, top := true) -> void:
	if n is CanvasItem and not (n as CanvasItem).visible:
		return
	# Card faces are checked as they are drawn (audit_face), not in passing.
	if n is SubViewport and not top:
		return
	if n is Control:
		_check(n as Control, found)
	for c: Node in n.get_children():
		_walk(c, found, false)


## Whether `c` is drawn so faintly it cannot be read (faded out, or fading in).
func _faint(c: CanvasItem) -> bool:
	var a := c.self_modulate.a
	var n: Node = c
	while n is CanvasItem:
		a *= (n as CanvasItem).modulate.a
		n = n.get_parent()
	return a < 0.5


func _check(c: Control, found: Dictionary) -> void:
	var ink: Variant = _ink(c)
	if ink == null or _faint(c):
		return
	var r: Rect2 = ink
	var xf := c.get_global_transform_with_canvas()
	var g: Rect2 = xf * r
	# Parked wholly off the screen: not shown, so nothing to read.
	var vp0 := c.get_viewport()
	if vp0 != null and not Rect2(Vector2.ZERO, vp0.get_visible_rect().size).intersects(g):
		return
	var text := _text(c)
	var own: Rect2 = xf * Rect2(Vector2.ZERO, c.size)
	var tol := 2.0
	if _cuts(c):
		# Cut short on purpose ("…" or clipped): drawn only inside its own box. Still
		# reported (as its own kind), since a translated word cut off is unreadable.
		if not own.grow(tol).encloses(g) or _button_cut(c):
			_add(found, "cut short", c, text, g, own)
		g = g.intersection(own)
	elif not own.grow(tol).encloses(g):
		_add(found, "spills its own box", c, text, g, own)
		return
	# Text laid over a painted box (a strip in a picture) names it: meta "ui_frame", a
	# Rect2 in its parent's coordinates. A label never shrinks below its text, so one
	# given too small a size grows past the painting without leaving its own box.
	# Compared in the parent's own coordinates: a tilted piece's screen box is too loose.
	if c.has_meta("ui_frame") and c.get_parent() is CanvasItem:
		var fr: Rect2 = c.get_meta("ui_frame")
		var local: Rect2 = c.get_transform() * r
		if not fr.grow(tol).encloses(local):
			var pxf := (c.get_parent() as CanvasItem).get_global_transform_with_canvas()
			_add(found, "leaves its painted frame", c, text, g, pxf * fr)
			return
	# Ancestors with a size of their own: the words must stay inside each (or within
	# meta "ui_overhang" pixels of them, for text meant to run a little past its frame).
	tol += float(c.get_meta("ui_overhang", 0.0))
	var p: Node = c.get_parent()
	var scrolled := false
	while p is Control:
		var pc := p as Control
		if pc is ScrollContainer:
			# Rows scrolled out of view are hidden by the list, not off the screen.
			scrolled = true
			break
		if pc.size.x > 1.0 and pc.size.y > 1.0:
			var pr: Rect2 = pc.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, pc.size)
			if not pr.grow(tol).encloses(g):
				_add(found, "sticks out of %s %s" % [pc.get_class(), pc.name], c, text, g, pr)
				return
		p = p.get_parent()
	var vp := c.get_viewport()
	if vp != null and not scrolled:
		var screen := Rect2(Vector2.ZERO, vp.get_visible_rect().size)
		if not screen.grow(tol).encloses(g):
			_add(found, "off the screen", c, text, g, screen)


## Whether the control cuts its own text short rather than growing: clipped or with "…".
func _cuts(c: Control) -> bool:
	if c is Label:
		return (c as Label).clip_text or (c as Label).text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING
	if c is Button:
		return (c as Button).clip_text or (c as Button).text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING
	return false


## Whether a button that cuts its text short has had to: its words and icon are wider
## than the room inside its margins.
func _button_cut(c: Control) -> bool:
	if not c is Button:
		return false
	var b := c as Button
	var font: Font = b.get_theme_font("font")
	var fs: int = b.get_theme_font_size("font_size")
	var sb: StyleBox = b.get_theme_stylebox("normal")
	var room := b.size.x - (sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT) if sb != null else 0.0)
	var w := font.get_string_size(_text(b), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if b.icon != null:
		var iw := float(b.icon.get_width())
		var cap: int = b.get_theme_constant("icon_max_width")
		if cap > 0:
			iw = minf(iw, cap)
		if b.expand_icon:
			iw = b.icon.get_width() * (b.size.y / maxf(b.icon.get_height(), 1.0))
		w += iw + b.get_theme_constant("h_separation")
	return w > room + 1.0


func _add(found: Dictionary, what: String, c: Control, text: String, g: Rect2, frame: Rect2) -> void:
	var k := "%s|%s|%s" % [what, _path(c), text]
	found[k] = [what, c, text, g, frame]


func _path(c: Node) -> String:
	var parts: Array = []
	var n := c
	while n != null and n != get_tree().root and parts.size() < 7:
		parts.push_front(String(n.name) if not String(n.name).begins_with("@") else n.get_class())
		n = n.get_parent()
	return "/".join(parts)


func _text(c: Control) -> String:
	var t := ""
	if c is Label:
		t = c.atr((c as Label).text)
		if (c as Label).uppercase:
			t = t.to_upper()
	elif c is Button:
		t = c.atr((c as Button).text)
	elif c is RichTextLabel:
		t = (c as RichTextLabel).get_parsed_text()
	return t


## The box the control's words take, in its own coordinates, or null for none.
func _ink(c: Control) -> Variant:
	var text := _text(c)
	if text.strip_edges() == "":
		return null
	if c is RichTextLabel:
		var rl := c as RichTextLabel
		if rl.scroll_active or rl.fit_content:
			return null
		return Rect2(0, 0, c.size.x, rl.get_content_height())
	var font: Font = c.get_theme_font("font")
	var fs: int = c.get_theme_font_size("font_size")
	if font == null:
		return null
	var sb: StyleBox = c.get_theme_stylebox("normal")
	var m0 := Vector2(sb.get_margin(SIDE_LEFT), sb.get_margin(SIDE_TOP)) if sb != null else Vector2.ZERO
	var m1 := Vector2(sb.get_margin(SIDE_RIGHT), sb.get_margin(SIDE_BOTTOM)) if sb != null else Vector2.ZERO
	var room := c.size - m0 - m1
	var w := 0.0
	var h := 0.0
	var ha := HORIZONTAL_ALIGNMENT_LEFT
	var va := VERTICAL_ALIGNMENT_CENTER
	if c is Label:
		var l := c as Label
		ha = l.horizontal_alignment
		va = l.vertical_alignment
		var gap: int = l.get_theme_constant("line_spacing")
		if l.autowrap_mode != TextServer.AUTOWRAP_OFF:
			var wrap := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, room.x, fs, -1,
				TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)
			w = minf(wrap.x, room.x)
			var lines := l.get_line_count()
			h = lines * l.get_line_height() + maxi(lines - 1, 0) * gap
		else:
			var lines := text.split("\n")
			for s: String in lines:
				w = maxf(w, font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
			h = lines.size() * l.get_line_height() + maxi(lines.size() - 1, 0) * gap
		if l.max_lines_visible >= 0 and l.get_line_count() > l.max_lines_visible:
			h = room.y + 99.0
	else:
		# A button grows to fit its words and icon (unless it cuts them short), so the
		# box inside its margins is where they are drawn.
		return Rect2(m0, room)
	var x := m0.x
	match ha:
		HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_FILL:
			x = m0.x + (room.x - w) / 2.0
		HORIZONTAL_ALIGNMENT_RIGHT:
			x = m0.x + room.x - w
	var y := m0.y
	match va:
		VERTICAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_FILL:
			y = m0.y + (room.y - h) / 2.0
		VERTICAL_ALIGNMENT_BOTTOM:
			y = m0.y + room.y - h
	if c is Label and (c as Label).autowrap_mode == TextServer.AUTOWRAP_OFF:
		return _label_ink(c as Label, text, font, fs, x, y, w)
	return Rect2(x, y, w, h)


## The letters a one-line-per-row label really inks (marks above and below included),
## its rows starting at `y`, the widest `w` wide from `x`.
func _label_ink(l: Label, text: String, font: Font, fs: int, x0: float, y: float, w: float) -> Rect2:
	var gap: int = l.get_theme_constant("line_spacing")
	var box := Rect2()
	var any := false
	for s: String in text.split("\n"):
		var tl := TextLine.new()
		tl.add_string(s, font, fs)
		var adv := tl.get_size().x
		var x := x0
		match l.horizontal_alignment:
			HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_FILL:
				x = x0 + (w - adv) / 2.0
			HORIZONTAL_ALIGNMENT_RIGHT:
				x = x0 + w - adv
		var ink := UiKit.ink_rect(font, s, fs)
		if s.strip_edges() != "":
			# A Label puts each row's baseline at its font's ascent (every fallback's tallest),
			# measured against screenshots: not at the shaped words' own ascent.
			var r := Rect2(ink.position + Vector2(x, y + font.get_ascent(fs)), ink.size)
			box = r if not any else box.merge(r)
			any = true
		y += l.get_line_height() + gap
	return box if any else Rect2(x0, y, w, 0)


func _report(k: String, f: Array) -> void:
	_seen[k] = true
	_n += 1
	_write(tag, f)
	if _n <= 12 and (f[1] as Control).get_viewport() == get_viewport():
		var img := get_viewport().get_texture().get_image()
		img.save_png("%s_%s_%d.png" % [out.get_basename(), tag, _n])


func _write(t: String, f: Array) -> void:
	var g: Rect2 = f[3]
	var fr: Rect2 = f[4]
	var line := "%s\t%s\t%s\t%s\t%s\t%s\n" % [t, f[0], _path(f[1]), String(f[2]).replace("\n", " / ").left(120),
		_r(g), _r(fr)]
	var fa := FileAccess.open(out, FileAccess.READ_WRITE if FileAccess.file_exists(out) else FileAccess.WRITE)
	if fa == null:
		return
	fa.seek_end()
	fa.store_string(line)
	fa.close()


func _r(r: Rect2) -> String:
	return "%d,%d,%d,%d" % [r.position.x, r.position.y, r.size.x, r.size.y]
