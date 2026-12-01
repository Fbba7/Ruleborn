class_name HeistHud
extends VBoxContainer
## §21.8's heist layout, top row: "Clock and alarm meter at the top centre;
## loot at the top right as two numbers, what the bags can still take and what
## is left to load (12.19), beside the Vault's progress; the law banner at the
## top left". Built from the kit alone (docs/art/ui-quality/kit-spec.md 6.3):
## the clock is KitHud.clock_large with KitNumerals' baked timer figures
## (KitHud.clock while the numerals are switched off), counting down and turning to the alarm's red plate in its last 30
## seconds; the alarm is KitHud.alarm_fit, six bells with "N / 6" written
## beside them so the level never rests on colour (§20.8); the loot is
## KitHud.loot_fit, its two numbers over the bags' fill, with how far the
## Vault is cracked as a third while it is shut; each law running in the
## realm is the kit's KitCards.law_chip_fit. A piece whose numbers change is
## set in place (KitHud.set_clock, set_alarm, set_loot), and built again only
## when its shape does. Three columns, left, centre and right; with §20.8's
## large text the loot stands under the laws, at 200% beside the alarm.

## §21.8: the clock turns red in its last 30 seconds.
const RED_SECONDS := 30
const BELLS := 6
## How many coins fly to the loot at most, and how long each takes (seconds).
const COINS := 6
const FLIGHT := 0.6
## The heist's HUD layer (AD-R55): the screen's HUD columns stand here, above
## every layer of the world under them. The kit stacks the world's markers
## and marks (FxAnchors, full-screen over the world's picture) one overlay
## above the picture (kit-spec.md section 5), so the HUD stands one overlay
## above those, and no marker draws over a panel's words at any text size.
const HUD_Z := 2 * UI.OVERLAY_Z

var clock_label: Label
var alarm_label: Label
var loot_panel: PanelContainer
## §12.5's load target the screen gives, and the target card's rough loot
## estimate (12.4), -1 when the heist has none: "Left" says it until the
## Vault opens, and "?" without one. No load target (a replay) shows no
## "Load to" and no tick.
var load_target := -1
var estimate := -1
## Across a universe, the realm the crew is in and how many it has yet to
## cross to the Heart (§5.4).
var realm_label: Label
var laws_box: VBoxContainer
var clock_panel: PanelContainer
var alarm_panel: PanelContainer

var _alarm := 0
var _open := false
var _vault_full := -1
var _laws_key := ""
var _loot_key := ""
var _red := false
var _time := 0.0
## The loot's bar: the bags' fill.
var _load: KitBar
## With §20.8's large text, the Vault's number in its row ("Vault 0%" beside
## the crack), set in place as the crack fills; null while the Vault is open.
var _vault_count: Label
## Coins on their way to the loot panel: {from: Vector2 (global), t: float,
## coin: Control}.
var _flights: Array[Dictionary] = []
## The world view whose follow frame the HUD lifts, the crew tray under the
## map band, and the replay the lift was set for (AD-R65).
var _view: WorldView
var _tray: Control
var _lift_for: RulebornReplay


## Sets the screen's HUD columns (FxSkin.frame's, each in its margin) on the
## HUD's layer, once, in the screen's layer order (AD-R55): above every layer
## of the world, its markers and marks included, so no marker draws over a
## panel at any text size. Layers the screen adds after them (the guards'
## words) stack above the HUD as before.
static func layer(columns: Array[VBoxContainer]) -> void:
	for c: VBoxContainer in columns:
		(c.get_parent() as Control).z_index = HUD_Z


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", UI.px(Tokens.number("size", "gap_points")))
	# Three columns; with §20.8's large text the loot stands under the law
	# banner, rather than outgrow the phone.
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var large := Settings.text_scale > 130
	# With large text the columns stand closer, so a law's two words keep one
	# line beside the alarm.
	top.add_theme_constant_override("separation", UI.px(1 if large else 4))
	add_child(top)
	# The law banner, top left: "Laws here" over a chip for each law.
	var left := _side(top)
	var laws := VBoxContainer.new()
	laws.name = "Laws"
	laws.mouse_filter = Control.MOUSE_FILTER_IGNORE
	laws.add_theme_constant_override("separation", UI.px(4))
	# The chips share the column's width, as the designs': a name lies on one
	# line wherever the column has room for it.
	laws.size_flags_horizontal = Control.SIZE_FILL
	# AD-R18: gold words outlined in ink were lost on the night sky (ink and
	# sky a few L* apart), so the header is seated on the kit's tag plate:
	# dark capitals on gold inside the ink line, which part from any sky.
	var here := KitStatus.tag(Strings.t("HUD_LAWS_HERE"), cast_leads())
	here.name = "Here"
	if not large:
		# The plate's capitals set the laws column's width at normal text:
		# German's "GESETZE HIER" on one line pushed the top row past the
		# frame (§21.1), so a header wider than 80 points (in the bold face,
		# before the kicker's spacing; "LAWS HERE" is about 73) breaks
		# between its words. Large text already stacks the row.
		var plate := here.get_child(0) as Label
		var wide := UI.bold_font().get_string_size(plate.text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1,
			plate.get_theme_font_size("font_size")).x
		if wide > UI.px(80):
			plate.text = plate.text.replace(" ", "\n")
	if Tokens.high_contrast:
		# High contrast thickens the plate's ink line until it crowds the
		# capitals; a ring of the plate's own fill (high contrast's paper)
		# round each letter keeps them off the line (§21.8 counts an outline
		# of 1.5 points or more).
		var words := here.get_child(0) as Label
		words.add_theme_color_override("font_outline_color", Tokens.color("paper"))
		words.add_theme_constant_override("outline_size", UI.px(2))
	laws.add_child(here)
	laws_box = VBoxContainer.new()
	laws_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	laws_box.add_theme_constant_override("separation", UI.px(5))
	laws.add_child(laws_box)
	laws.visible = false
	left.add_child(laws)
	# The clock on its plate, the alarm's bells beneath.
	var centre := VBoxContainer.new()
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centre.add_theme_constant_override("separation", UI.px(3))
	centre.alignment = BoxContainer.ALIGNMENT_BEGIN
	centre.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top.add_child(centre)
	clock_panel = PanelContainer.new()
	centre.add_child(clock_panel)
	_build_clock("0:00")
	alarm_panel = PanelContainer.new()
	centre.add_child(alarm_panel)
	_build_alarm()
	# The loot, top right; with large text the whole width under the law
	# banner and the alarm instead, so each of its lines keeps one line and
	# the column stays above the hand's controls. At 200% it stands under the
	# laws beside the alarm, in the room the taller alarm leaves there, so the
	# map between the HUD and the hand stays no narrower than at 150% (the
	# wave board's note).
	loot_panel = PanelContainer.new()
	if beside_alarm():
		loot_panel.size_flags_horizontal = Control.SIZE_FILL
		left.add_child(loot_panel)
	elif large:
		loot_panel.size_flags_horizontal = Control.SIZE_FILL
		add_child(loot_panel)
	else:
		loot_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
		_side(top).add_child(loot_panel)
	_build_loot(_loot_rows("", "?"), 0.0, "", [])
	var realm_panel := KitStatus.hint("")
	realm_panel.name = "Realm"
	realm_panel.visible = false
	realm_label = realm_panel.get_node("Words")
	realm_label.visible = false
	add_child(realm_panel)


## Slimmer panels at normal text, so the world runs on between them
## (3D1-SC1-screen, plan L8: the clear band at least 55% of a phone). The hint
## reads under the law banner, in the room the clock's and the loot's columns
## leave there; the gait, with a rehearsal's pause over it, stands as a narrow
## column at the left edge over the tray, the world beside it; and the hand's
## two orders stand side by side beside the crew when they fit
## (HeistHand.fit_tray), so the tray is no taller than the portraits. The tray's
## and the crew's well's rims are thinner up to 130% (HeistScreen._build).
## The kit's pieces are the same; only where they stand changes.
func slim_panels(column: VBoxContainer, foot: HBoxContainer, hint: PanelContainer, gait: Button, pause: Button,
		hand: HeistHand, tray: Control) -> void:
	if Settings.text_scale > 100:
		return
	# The hint stands under the laws and the clock, on one line as a tip
	# says (heist_screen's _fit_hint), in a room kept for it under the alarm
	# and widened left over the laws' foot. Its outlined words draw two
	# batches a line, so wrapped in the laws' width it cost four draw calls
	# more. It is drawn after the HUD's plates and words, as it was in the
	# foot: drawn between them it broke their batches.
	var left := find_child("Laws", true, false).get_parent() as Control
	var room := Control.new()
	room.name = "HintRoom"
	room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clock_panel.get_parent().add_child(room)
	var holder := Control.new()
	holder.name = "HintHolder"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loot_panel.get_parent().add_child(holder)
	hint.reparent(holder)
	hint.custom_minimum_size.x = 0.0
	var laws := find_child("Laws", true, false) as Control
	var follow := func() -> void:
		room.visible = hint.visible
		# Before the columns have their widths the words would stand a letter
		# a line, as tall as the phone.
		if room.size.x <= 0.0:
			return
		# Under the alarm, or under the laws where more of them stand than
		# the clock and the alarm are tall; the room grows by as much.
		var top := room.global_position.y
		var y := top
		if laws.is_visible_in_tree():
			y = maxf(y, laws.get_global_rect().end.y + float(UI.px(3)))
		var from := left.global_position.x
		hint.global_position = Vector2(from, y)
		hint.size = Vector2(room.get_global_rect().end.x - from, 0.0)
		room.custom_minimum_size.y = hint.get_combined_minimum_size().y + y - top
	# The holder moves when the loot is built again (a row shorter once the
	# Vault opens), and the laws grow and shrink as pylons stand and fall.
	for moved: Signal in [room.item_rect_changed, left.item_rect_changed, item_rect_changed,
			holder.item_rect_changed, laws.item_rect_changed, laws.visibility_changed,
			hint.minimum_size_changed, hint.visibility_changed]:
		moved.connect(func() -> void: follow.call_deferred())
	# Its leather thinner top and bottom (as _tight has it for large text),
	# so the HUD ends higher over the clear band.
	var box := hint.get_theme_stylebox("panel").duplicate() as StyleBox
	box.content_margin_top = UI.px(3)
	box.content_margin_bottom = UI.px(3)
	hint.add_theme_stylebox_override("panel", box)
	var side := VBoxContainer.new()
	side.name = "Side"
	side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	side.add_theme_constant_override("separation", UI.px(Tokens.number("size", "gap_points")))
	side.size_flags_horizontal = Control.SIZE_SHRINK_END if Settings.left_handed else Control.SIZE_SHRINK_BEGIN
	for b: Button in [pause, gait]:
		if b != null:
			b.reparent(side)
			b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(side)
	column.move_child(side, foot.get_index())
	foot.free()
	hand.tray = tray
	hand.fit_tray()


## With §20.8's large text a panel's leather is thinner (3 points top and
## bottom, and 5 at the sides where `sides`), so the HUD's column keeps clear
## of the hand's tray and a law's two words keep one line beside the alarm.
static func _tight(p: PanelContainer, sides := true, side := 5.0) -> void:
	if Settings.text_scale <= 130:
		return
	var box := p.get_theme_stylebox("panel").duplicate() as StyleBox
	if sides:
		box.content_margin_left = UI.px(side)
		box.content_margin_right = UI.px(side)
	box.content_margin_top = UI.px(3)
	box.content_margin_bottom = UI.px(3)
	p.add_theme_stylebox_override("panel", box)


## With §20.8's large text a law's name keeps one line: where the column
## is too narrow for it whole (pt_BR's wider "Alarme" beside it), its size
## steps down, to 80% at most, rather than the name breaking in two and the
## banner standing a line taller, which pushed the loot into the tray (M26).
static func _one_line(l: Label, slim := false) -> void:
	if l == null or (Settings.text_scale <= 130 and not slim):
		return
	# Measured afresh at each width the column gives it, so a narrow pass
	# mid-layout leaves no name smaller than it needs; its face and full size
	# read in the tree, where its theme is.
	l.resized.connect(func() -> void:
		if not l.has_meta("full_px"):
			l.set_meta("full_px", l.get_theme_font_size("font_size"))
		var full: int = l.get_meta("full_px")
		var face := l.get_theme_font("font")
		var wide := face.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, full).x
		var room := (l.size.x - l.get_theme_stylebox("normal").get_minimum_size().x) * 0.97
		var px := full
		if wide > room and room > 0.0:
			# Never under §21.8's 13 points, which binds at normal text.
			px = maxi(maxi(int(full * 0.8), int(floorf(full * room / wide))), ceili(13 * UI.PX_PER_POINT))
		if px != l.get_theme_font_size("font_size"):
			l.add_theme_font_size_override("font_size", px))


## With §20.8's large text the kit draws the shut Vault as its icon beside a
## thin crack bar; its name and number join the icon in a row of their own
## ("Vault 0%"), in the loot's own words and figures, with the crack under
## them across the panel, so its progress is read and not only seen (§12.19;
## the wave board found the words gone at 200%). Returns the number's label.
static func _vault_words(piece: PanelContainer, vault: Array) -> Label:
	var row := piece.find_child("Vault", true, false) as HBoxContainer
	var said: Array = piece.get_meta("words", [])
	var counts: Array = piece.get_meta("numbers", [])
	if row == null or vault.is_empty() or said.is_empty() or counts.is_empty():
		return null
	var words := HBoxContainer.new()
	words.name = "VaultWords"
	words.add_theme_constant_override("separation", row.get_theme_constant("separation"))
	var word := (said[0] as Label).duplicate() as Label
	var count := (counts[0] as Label).duplicate() as Label
	word.text = str(vault[0])
	count.text = str(vault[1])
	word.custom_minimum_size.x = 0.0
	word.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	count.custom_minimum_size.x = 0.0
	row.get_child(0).reparent(words)  # The kit's Vault icon, before its name.
	words.add_child(word)
	words.add_child(count)
	row.add_sibling(words)
	row.get_parent().move_child(words, row.get_index())
	(row.get_node("Cracked") as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return count


## The alarm panel's count (KitHud.alarm_fit names it "Count").
static func alarm_label_of(piece: PanelContainer) -> Label:
	return piece.find_child("Count", true, false) as Label


## A figure in the kit's baked numerals (KitNumerals), the display finish
## the clock wears (a stroke and a hard drop baked in), in place of its flat
## live words: only with §20.8's large text, where the gate reads the
## figures at display size, and while the numerals' skin is on. The kit's
## label stays the figure's source (set_loot and set_alarm write to it),
## hidden inside a box (marked "baked") that holds the baked row; `_sync` redraws the row
## when the words change. A mark the numerals do not bake (the estimate's
## "~") stays live text before them. Baked glyphs batch with the atlas, so
## the figures cost few draws of their own (an outline and a drop on the
## live words cost 11 at 200%).
static func _bake(l: Label, finish: String) -> void:
	if l == null or Settings.text_scale <= 130 or not KitSkin.is_on("numerals"):
		return
	var box := HBoxContainer.new()
	box.name = "Baked"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_END if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT \
		else BoxContainer.ALIGNMENT_BEGIN
	box.add_theme_constant_override("separation", 0)
	box.custom_minimum_size.y = l.custom_minimum_size.y
	box.size_flags_horizontal = l.size_flags_horizontal
	box.size_flags_vertical = l.size_flags_vertical
	box.set_meta("finish", finish)
	box.set_meta("baked", true)
	var parent := l.get_parent()
	var at := l.get_index()
	parent.remove_child(l)
	parent.add_child(box)
	parent.move_child(box, at)
	box.add_child(l)
	l.visible = false
	_sync(l)


## A baked figure's row (`_bake`) drawn again for its label's words and the
## finish asked, when either changed; nothing for a label not baked.
static func _sync(l: Label, finish := "") -> void:
	if l == null or l.get_parent() == null or not l.get_parent().has_meta("baked"):
		return
	var box := l.get_parent() as HBoxContainer
	if finish == "":
		finish = str(box.get_meta("finish"))
	var shown := "%s|%s" % [l.text, finish]
	if str(box.get_meta("shown", "")) == shown:
		return
	box.set_meta("shown", shown)
	box.set_meta("finish", finish)
	for c: Node in box.get_children():
		if c != l:
			box.remove_child(c)
			c.queue_free()
	var text := l.text
	if text.begins_with("~"):
		var mark := Label.new()
		mark.text = "~"
		mark.add_theme_font_size_override("font_size", l.get_theme_font_size("font_size"))
		mark.add_theme_color_override("font_color", l.get_theme_color("font_color"))
		mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(mark)
		text = text.substr(1)
	# "4 / 6" closes up to "4/6": the baked glyphs' own sidebearings space
	# them, and the alarm's column keeps a law's two words on one line.
	var row := KitNumerals.make(text.replace(" ", ""), finish, "number", l.text)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# A figure tinted (the loot's cream in high contrast, AD-R62): the white
	# glyphs take it, their ink line stays dark.
	if l.has_meta("tint") and finish != "num_timer_red":
		if row is Label:
			row.add_theme_color_override("font_color", l.get_meta("tint"))
		else:
			row.modulate = l.get_meta("tint")
	box.add_child(row)
	_through(box)


## The alarm count's finish: white, and the timer's red from past half the
## bells, as KitHud colours the live count (§20.8).
func _alarm_finish() -> String:
	return "num_timer_red" if _alarm >= BELLS / 2 + 1 else "num_white"


## A side column of the top row: it takes what room there is.
func _side(top: HBoxContainer) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_BEGIN
	top.add_child(v)
	return v


## Puts a kit piece built afresh where `old` stood, keeping its place, how it
## sits in its column and its spoken name. The HUD lies over the world, so
## no part of it takes a touch.
func _swap(old: Control, piece: Control) -> void:
	var parent := old.get_parent()
	var at := old.get_index()
	piece.size_flags_horizontal = old.size_flags_horizontal
	piece.accessibility_name = old.accessibility_name
	parent.remove_child(old)
	old.queue_free()
	parent.add_child(piece)
	parent.move_child(piece, at)
	_through(piece)


## The chip's icon as a rendered badge in its school's shape (FxLawBadge,
## §21.8), at its painted size, in place of the kit's small glyph or disc.
static func _badge(chip: PanelContainer, icon: String, law: String) -> void:
	if not Icons.has(icon) or chip.get_child_count() == 0:
		return
	var row := chip.get_child(0) as HBoxContainer
	if row == null or row.get_child_count() < 2:
		return
	var old := row.get_child(0) as Control
	var links: Array = LawFxLinks.LAWS.get(law, [""])
	# 22 points at 100% text keeps the laws column inside §21.1's frame width.
	var large := Settings.text_scale > 130
	var badge := FxLawBadge.make(icon, str(links[0]), 26.0 if large else 22.0)
	badge.name = "Badge"
	row.add_child(badge)
	row.move_child(badge, 0)
	row.remove_child(old)
	old.queue_free()
	row.add_theme_constant_override("separation", UI.px(4 if large else 1))


static func _through(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in node.get_children():
		_through(c)


func _build_clock(text: String) -> void:
	# The large plate is the baked figures' (board 1's objection A). While the
	# numerals are switched off, its live words would be inked, outlined and
	# shadowed at display size, three passes over the frame's budget at 200%
	# text, so the clock keeps the kit's plain plate until then.
	var piece := KitHud.clock_large(text, _red) if KitSkin.is_on("numerals") else KitHud.clock(text, _red)
	piece.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_tight(piece)
	_quiet_clock(piece)
	clock_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_swap(clock_panel, piece)
	clock_panel = piece
	clock_label = piece.get_node("Time")
	_figures(text)


## The clock's time: KitHud.set_clock's words and plate, and with the kit's
## numerals switched on (kit_families.json) its baked figures instead of
## the live words, which then only name it for a screen reader.
func _set_clock(text: String) -> void:
	KitHud.set_clock(clock_panel, text, _red)
	_quiet_clock(clock_panel)
	_figures(text)


## While Cast leads (`cast_leads`) the clock's light plate is the dark name
## plate, its figures the smallest numerals in the quiet tint, so the time
## is read without outweighing Cast; past the alarm's half it keeps the
## kit's red plate.
func _quiet_clock(p: PanelContainer) -> void:
	if not cast_leads() or _red or RbBox.of(p) == null or RbBox.of(p).look == "plate_dark":
		return
	UI.dress(p, "plate_dark", 14)
	(p.get_node("Time") as Label).add_theme_color_override("font_color", Tokens.color("cream"))


func _figures(text: String) -> void:
	if not KitSkin.is_on("numerals"):
		return
	var old := clock_panel.get_node_or_null("Figures")
	var shown := "%s|%s" % [text, _red]
	if old != null and str(old.get_meta("shown", "")) == shown:
		return
	if old != null:
		clock_panel.remove_child(old)
		old.queue_free()
	var quiet := cast_leads() and not _red
	var row := KitNumerals.make(text, "num_timer_red" if _red else ("num_white" if quiet else "num_timer"),
		"number" if quiet else "display", text)
	if quiet:
		row.modulate = quiet_tint()
	row.name = "Figures"
	row.set_meta("shown", shown)
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	clock_panel.add_child(row)
	# The figures take the words' place: the row sizes the plate and the
	# screen reader says its name, so the words are hidden and cost no draws.
	clock_label.visible = false
	_through(row)


func _build_alarm() -> void:
	var piece := KitHud.alarm_fit(_alarm, BELLS, Strings.t("HUD_ALARM_WORD"))
	# The leather's frame is thick: with large text its words keep 8 points
	# off it, so "Alarm" and the count stand inside the plate (gate, display
	# type: the words ran into the frame at 5).
	_tight(piece, true, 8.0)
	if cast_leads():
		# Cast leads: the count's white is quieted as the loot's figures,
		# while the alarm is under half; past it the timer's red stays.
		alarm_label_of(piece).set_meta("tint", quiet_tint())
	_bake(alarm_label_of(piece), _alarm_finish())
	_swap(alarm_panel, piece)
	alarm_panel = piece
	alarm_label = piece.find_child("Count", true, false)
	# _swap carries the old panel's name over; the kit names the level.
	alarm_panel.accessibility_name = Strings.t("HUD_ALARM", alarm_label.text)


## Whether the loot stands beside the alarm, under the laws: with §20.8's
## largest text (200%), where the loot under the whole top row left the map
## a narrow band over the hand.
static func beside_alarm() -> bool:
	return Settings.text_scale > 175


## Whether Cast leads the screen by giving up the HUD's weight: at 200% text
## outside high contrast (gate fail on 97ecb94f, Hierarchy). The loot, the
## clock and the laws' header take dark plates and quiet figures, and the
## screen draws Cast larger than Get out (`HeistScreen._dress_hand`). High
## contrast keeps its own plates (AD-R60 to AD-R62).
static func cast_leads() -> bool:
	return beside_alarm() and not Tokens.high_contrast


## The quiet figures' tint while Cast leads: the cream a step darker, so the
## loot's, the clock's and the alarm's baked figures, outlined and bold,
## stand under Cast's gold plate (`lead_cast`) in value as in size.
static func quiet_tint() -> Color:
	return Tokens.color("cream").darkened(0.38)


## While Cast leads, Cast stands on its own gold primary plate even with no
## cast left (S1-R46, granted in lead cycle 187), the wand dimmed by
## `HeistHand.show_state`, so in the grayscale it is the lightest, largest
## plate on the screen (gate fails on 97ecb94f and 85be2fa8, Hierarchy).
## Its word takes the gold's own ink, as when a cast is left. Laid again
## after each `HeistHand.show_state`, whose `_dress_cast` puts a spent Cast
## in leather (AD-R60, which stands at every other size and in high contrast).
static func lead_cast(cast: Button) -> void:
	var box := RbBox.of(cast)
	if not cast_leads() or box == null or not cast.has_meta("words"):
		return
	var look := str(cast.get_meta("look", "gold"))
	if box.look == look:
		return
	box = UI.dress(cast, look, box.radius_points)
	cast.remove_meta("rim")
	var l := cast.get_meta("words") as Label
	l.add_theme_color_override("font_color", box.spec["text"])
	if box.spec.has("text_outline"):
		l.add_theme_color_override("font_outline_color", box.spec["text_outline"][0])
		l.add_theme_constant_override("outline_size", UI.px(box.spec["text_outline"][1]))
	else:
		l.remove_theme_color_override("font_outline_color")
		l.remove_theme_constant_override("outline_size")


## The loot's rows: what the bags can still take and what is left to load.
static func _loot_rows(room: String, left: String) -> Array:
	return [[Strings.t("HUD_ROOM"), room], [Strings.t("HUD_LEFT"), left]]


## The loot panel (KitHud.loot_fit): its two numbers, the bags' fill with a
## tick at the load target and "Load to N%" under it; while the Vault is
## shut how far it is cracked, a third row or with §20.8's large text a thin
## bar beside its icon, so its progress is always on screen (§12.19).
func _build_loot(rows: Array, bags: float, load_words: String, vault: Array) -> void:
	var aim := load_target / 100.0 if load_target >= 0 else -1.0
	# With large text the panel has the row's whole width (a 360-point phone
	# inside §21.1's sides, less its own rim), at 200% less the alarm's
	# column: loot_fit gives a large panel 2.3 times the width it is told.
	var width := 90.0
	if Settings.text_scale > 130:
		var beside := alarm_panel.get_combined_minimum_size().x / UI.px(1.0) if beside_alarm() else 0.0
		width = (360.0 - 2.0 * Tokens.number("size", "safe_side_points") - 28.0 - beside) / 2.3
	var piece := KitHud.loot_fit(rows, bags, aim, load_words, vault, width)
	_load = piece.find_child("Load", true, false)
	# _swap carries the old panel's spoken name over; the kit's names every
	# number.
	var spoken := piece.accessibility_name
	# As the alarm: the figures keep clear of the leather's frame, and are
	# the kit's baked gold numerals, so 946 and ~2,600 read as display
	# figures rather than flat gold words on the plate.
	# In high contrast the figures are information, not an order: cream, as
	# the clock's, never the kit's gold, which says "act here" (AD-R62);
	# baked, with §20.8's large text, in the numerals' white tinted cream.
	_tight(piece, true, 10.0)
	if beside_alarm() or Settings.text_scale <= 100:
		# "Load to 100%" keeps one line in the narrower column, as a law's
		# name does beside the alarm; at 100% text too, where its second line
		# would take a row of world from the clear band (3D1-SC1-screen, Q1).
		_one_line(piece.find_child("Caption", true, false) as Label, Settings.text_scale <= 100)
	var numbers: Array = piece.get_meta("numbers", []).duplicate()
	_vault_count = _vault_words(piece, vault)
	if _vault_count != null:
		numbers.append(_vault_count)
	if cast_leads():
		# Cast leads (`cast_leads`): the panel, taller with the Vault's row,
		# takes the dark name plate (as the clock), and its figures are the
		# numerals' white in the quiet tint (`quiet_tint`), so neither plate
		# nor figures outweigh Cast's word.
		UI.dress(piece, "plate_dark", 16)
		for n: Variant in numbers:
			(n as Label).set_meta("tint", quiet_tint())
	for n: Variant in numbers:
		if Tokens.high_contrast:
			(n as Label).add_theme_color_override("font_color", Tokens.color("cream"))
			(n as Label).set_meta("tint", Tokens.color("cream"))
		_bake(n as Label, "num_white" if Tokens.high_contrast or cast_leads() else "num_gold")
	_swap(loot_panel, piece)
	loot_panel = piece
	loot_panel.accessibility_name = spoken


func show_state(r: RulebornReplay) -> void:
	var tps := RulebornReplay.ticks_per_second()
	var left := maxi(0, (r.ticks() - r.tick()) / tps)
	var time := "%d:%02d" % [left / 60, left % 60]
	var red := r.ticks() > 0 and left <= RED_SECONDS
	_red = red
	_set_clock(time)
	if r.alarm() != _alarm:
		var rose := r.alarm() > _alarm and r.tick() > 0
		_alarm = r.alarm()
		KitHud.set_alarm(alarm_panel, _alarm)
		_sync(alarm_label, _alarm_finish())
		if rose and is_inside_tree():
			Motion.pop(alarm_panel)
	var carried := 0
	var carry := 0
	for m: Dictionary in r.crew():
		carried += int(m["carried"])
		carry += int(m["carry"])
	var v := r.vault()
	_open = bool(v.get("open", false))
	var room := ShopPresenter.grouped(carry - carried)
	var to_load := ShopPresenter.grouped(int(v.get("exposed", 0))) if _open \
		else ("~" + ShopPresenter.grouped(estimate) if estimate >= 0 else "?")
	var load_words := Strings.t("HUD_LOAD_TO", load_target) if load_target >= 0 else ""
	var bags := float(carried) / maxf(1.0, float(carry))
	var health := int(v.get("health", 0))
	if _vault_full < 0 or health > _vault_full:
		_vault_full = health
	var crack := 1.0 - float(health) / maxf(1.0, float(_vault_full))
	var vault := [] if _open else [Strings.t("REHEARSE_LEGEND_VAULT"), "%d%%" % int(100.0 * crack), crack]
	var rows := _loot_rows(room, to_load)
	# Built again only when its shape changes (the Vault opening, a load
	# target or none); its numbers are set in place, and the wording of a
	# row is measured again when its length does.
	var key := "%s|%d|%d|%d" % [load_words, vault.size(), room.length(), to_load.length()]
	if key != _loot_key:
		_loot_key = key
		_build_loot(rows, bags, load_words, vault)
	else:
		var aim := load_target / 100.0 if load_target >= 0 else -1.0
		KitHud.set_loot(loot_panel, rows, bags, aim, load_words, vault)
		for n: Variant in loot_panel.get_meta("numbers", []):
			_sync(n as Label)
		if _vault_count != null and not vault.is_empty():
			_vault_count.text = str(vault[1])
			_sync(_vault_count)
	realm_label.text = realm(r.realm_code(), r.realms_to_go())
	realm_label.visible = realm_label.text != ""
	(realm_label.get_parent() as Control).visible = realm_label.visible
	_show_laws(r)


## The laws running in the realm: one chip a standing pylon's law, its icon
## beside its name (§21.8's law banner; §15.3).
func _show_laws(r: RulebornReplay) -> void:
	var laws: Array[String] = []
	for p: Dictionary in r.pylons():
		if p.get("standing", false):
			laws.append(str(p.get("law", "")))
	var key := ",".join(laws)
	if key == _laws_key:
		return
	_laws_key = key
	for c in laws_box.get_children():
		laws_box.remove_child(c)
		c.queue_free()
	for law in laws:
		var icon := "laws/" + law.replace("_", "")
		var chip := KitCards.law_chip_fit(icon if Icons.has(icon) else "", Strings.term("LAW", law))
		_badge(chip, icon, law)
		_tight(chip)
		_one_line(chip.find_child("Words", true, false) as Label)
		laws_box.add_child(chip)
		_through(chip)
	(laws_box.get_parent() as Control).visible = not laws.is_empty()


## §21.8: "rewards fly into their counter": coins from a point on the screen
## (where a crew member grabbed loot) into the loot panel.
func fly_coins(from: Vector2, count: int) -> void:
	if Settings.reduced_motion:
		return
	for k in clampi(count, 1, COINS):
		var coin := Icons.view("heiststatus/lootbag", 14.0)
		coin.top_level = true
		# At the top of the HUD's layer, over its panels and their words, as it
		# flies into the loot.
		coin.z_index = HUD_Z + UI.OVERLAY_Z - 1
		coin.visible = false
		add_child(coin)
		_flights.append({"from": from + Vector2(k * 9.0 - 20.0, -k * 6.0), "t": -k * 0.08, "coin": coin})


func _process(delta: float) -> void:
	_time += delta
	if _view != null and _view.replay != _lift_for:
		_lift_vault()
	if _red and not Settings.reduced_motion:
		# The last 30 seconds pulse once a second (within §20.8's three
		# flashes a second).
		clock_panel.pivot_offset = clock_panel.size / 2.0
		clock_panel.scale = Vector2.ONE * (1.0 + 0.05 * maxf(0.0, sin(_time * TAU)))
	elif clock_panel.scale != Vector2.ONE:
		clock_panel.scale = Vector2.ONE
	if _flights.is_empty():
		return
	var to := _load.get_global_rect().position
	for f in _flights:
		var t := float(f["t"]) + delta / FLIGHT
		f["t"] = t
		var coin: Control = f["coin"]
		if t >= 1.0:
			coin.queue_free()
		elif t >= 0.0:
			var from: Vector2 = f["from"]
			var e := 1.0 - pow(1.0 - t, 3.0)
			coin.visible = true
			coin.global_position = from.lerp(to, e) + Vector2(0, -sin(t * PI) * 120.0) - coin.size / 2.0
			coin.scale = Vector2.ONE * (1.0 - 0.3 * t)
	_flights = _flights.filter(func(f: Dictionary) -> bool: return float(f["t"]) < 1.0)


## The screen's world view and crew tray, for the vault's lift (AD-R65).
func frame_vault(view: WorldView, tray: Control) -> void:
	_view = view
	_tray = tray
	_lift_for = null


## AD-R65: on the opening frame (landed, the landing's zoom settled, the
## vault's tag drawn), the follow frame stands the island higher by what
## keeps the vault and its tag inside the map band, between the loot panel's
## foot and the tray's top edge: 0 where they fit already (100% text). Where
## the band is too narrow for both, the tag's words come first. Then held,
## so the camera does not hunt as the crew walks.
func _lift_vault() -> void:
	var v := _view
	var plate: Rect2 = v.anchors._vault_plate
	if v.replay == null or not v.replay.has_landed() or v.follow.is_empty() or not plate.has_area() \
			or not is_equal_approx(v._zoom_f, float(v.zoom)) or not v.replay.vault().has("at"):
		return
	_lift_for = v.replay
	var at := v.anchors.get_global_rect().position.y
	var top := loot_panel.get_global_rect().end.y - at
	var foot := _tray.get_global_rect().position.y - at
	var pad := 6.0 * Settings.text_scale / 100.0
	# Where the tag and the vault's foot stand with no lift: a lift of n
	# pixels raises them by n.
	var base := v.camera.unproject_position(v.world_at(v.replay.vault()["at"])).y
	var low := maxf(plate.end.y, base) + v.lift
	var high := plate.position.y + v.lift
	v.lift = minf(maxf(0.0, low - (foot - pad)), maxf(0.0, high - (top + pad)))


## The designs' gold rim on a kit surface (the result's haul tile).
static func _gold_rim(p: Control) -> void:
	var box := RbBox.of(p)
	if box != null and box.material is ShaderMaterial:
		(box.material as ShaderMaterial).set_shader_parameter("rim_color", FxSkin.GOLD)
		(box.material as ShaderMaterial).set_shader_parameter("rim_w", UI.px(3.5))


## The realm the crew is in across a universe, in words; "" for a heist of
## one island or before the crew has landed.
static func realm(code: int, to_go: int) -> String:
	if code < 0:
		return ""
	if code == 0:
		return Strings.t("HEIST_IN_HEART")
	return Strings.t("HEIST_IN_REALM", [LandingPresenter.realm_name(code), to_go])
