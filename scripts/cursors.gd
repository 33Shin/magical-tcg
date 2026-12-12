class_name Cursors
## The mouse cursor: the system's own two, the arrow and the pointing hand. The hand is
## shown over everything a click acts on: every button, check box, option list, slider
## and tab (install() sets it as they are made), the cards and rows the screens make
## clickable themselves, and on the duel table whatever Controls.cursor_shape() finds
## clickable. Everywhere else, the arrow.


## Give every button-like Control the pointing hand as it enters the tree. A
## TextureButton is left to the code that makes it: the card browser shows cards that
## are only looked at, not clicked.
static func install() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	tree.node_added.connect(_on_node_added)


static func _on_node_added(n: Node) -> void:
	if n is TextureButton:
		return
	if n is BaseButton or n is Slider or n is TabBar:
		var c := n as Control
		if c.mouse_default_cursor_shape == Control.CURSOR_ARROW:
			c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


## The cursor shown where no Control asks for its own (over the table in a duel).
static func use(shape: int) -> void:
	if _last != shape:
		_last = shape
		Input.set_default_cursor_shape(shape)


static var _last := -1
