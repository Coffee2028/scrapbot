extends CanvasLayer
## Obrazovky mimo hru: hlavní menu, pauza, zničení robota, nastavení a ovládání.
## Ovládají se myší, klávesnicí (šipky + Enter) i ovladačem (D-pad + A).
## Esc nebo B na ovladači vrací z Nastavení a Ovládání o obrazovku zpět.
## Texty jsou česky; v angličtině je Godot přeloží sám (viz lang.gd).

signal play_pressed
signal resume_pressed
signal restart_pressed
signal menu_pressed
signal quit_pressed

const T_PLAYER := preload("res://assets/sprites/player.png")
const TURQUOISE := Color(0.1, 0.9, 0.82)
const ORANGE := Color(0.95, 0.45, 0.17)
const ROBOT_Y := 2.0           # robot na úvodní obrazovce (uvnitř mezery pod nadpisem)

var screen: Control
var theme_res: Theme
var _robot: TextureRect
var _t := 0.0
var _back := Callable()          # co udělá Esc / B / tlačítko ZPĚT na téhle obrazovce
var _settings_back := Callable() # odkud se přišlo do nastavení (hlavní menu nebo pauza)
var _player: Node                # robot – pro pauzu (předměty, šrouby)
var _waiting := {}               # obrazovka Ovládání: čeká se na novou klávesu / tlačítko


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme_res = _make_theme()


func _process(delta: float) -> void:
	_t += delta
	if is_instance_valid(_robot):
		_robot.position.y = ROBOT_Y + sin(_t * 2.5) * 3.0


func _unhandled_input(event: InputEvent) -> void:
	if _back.is_valid() and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		Sfx.play("blip")
		_back.call()


## Přemapování: další stisknutá klávesa (nebo tlačítko ovladače) se uloží k akci.
## Jiné zařízení nebo kliknutí myší přemapování zruší.
func _input(event: InputEvent) -> void:
	if _waiting.is_empty() or not event.is_pressed() or event.is_echo():
		return
	if Time.get_ticks_msec() - _waiting["since"] < 250:   # stisk, který přemapování spustil
		return
	var pad: bool = _waiting["pad"]
	var code := 0
	if not pad and event is InputEventKey:
		code = event.physical_keycode
	elif pad and event is InputEventJoypadButton:
		code = event.button_index + 1         # +1, ať tlačítko A (0) není „nic“
	elif not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton):
		return
	get_viewport().set_input_as_handled()
	var w := _waiting
	_waiting = {}
	if code > 0:
		Settings.set_binding(w["action"], pad, code - 1 if pad else code)
	show_controls(w["focus"])


func hide_all() -> void:
	if is_instance_valid(screen):
		screen.queue_free()
	screen = null


# ---------- obrazovky ----------

func show_title() -> void:
	var box := _new_screen(Color(0.04, 0.045, 0.065, 1.0))
	_text(box, "SCRAPBOT", 30, TURQUOISE)
	_text(box, "CESTA DO JÁDRA", 8, Color(0.7, 0.75, 0.82))
	# robot leží uvnitř mezery, takže se s ní posune, i když v menu přibude tlačítko
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 38)
	box.add_child(gap)
	_robot = TextureRect.new()
	_robot.texture = T_PLAYER
	_robot.size = Vector2(32, 32)
	_robot.stretch_mode = TextureRect.STRETCH_SCALE
	_robot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_robot.position = Vector2(176, ROBOT_Y)
	gap.add_child(_robot)
	var play := _button(box, "HRÁT", play_pressed)
	_button(box, "NASTAVENÍ", Signal()).pressed.connect(_open_settings.bind(show_title))
	_button(box, "KONEC", quit_pressed)
	var info := tr("Pokusů celkem: %d") % Stats.total_runs
	if Stats.boss_kills > 0:
		info += "   ·   " + tr("Kladivo poraženo: %d×") % Stats.boss_kills
	if Stats.best_floor > 1:
		info += "   ·   " + tr("Nejhlubší patro: %d") % Stats.best_floor
	_spacer(box, 4)
	_text(box, info, 6, Color(0.5, 0.55, 0.62))
	_text(box, Controls.hint(), 6, Color(0.5, 0.55, 0.62))
	_footer(tr("Prototyp") + " v0.3  ·  4ITE PHR  ·  Jakub Steinz (Coffee2028)")
	play.grab_focus()


func show_pause(player: Node = null) -> void:
	if player:
		_player = player
	player = _player
	var box := _new_screen(Color(0.02, 0.02, 0.04, 0.82))
	_text(box, "PAUZA", 20, TURQUOISE)
	_text(box, "%s   ·   %s   ·   %s   ·   %s" % [tr("Pokus #%d") % Stats.run_number,
		Stats.format_time(Stats.run_seconds()), tr("patro %d") % Stats.floor_reached,
		tr("Šrouby: %d") % player.screws], 6, Color(0.6, 0.65, 0.72))
	# ikony všech předmětů, které robot má
	var icons := HFlowContainer.new()
	icons.alignment = FlowContainer.ALIGNMENT_CENTER
	icons.custom_minimum_size = Vector2(0, 16)
	for id in player.items:
		var icon := TextureRect.new()
		icon.texture = Items.ALL[id]["icon"]
		icon.tooltip_text = tr(Items.ALL[id]["name"])
		icons.add_child(icon)
	box.add_child(icons)
	_spacer(box, 4)
	var resume := _button(box, "POKRAČOVAT", resume_pressed)
	_button(box, "NOVÝ POKUS", restart_pressed)
	_button(box, "NASTAVENÍ", Signal()).pressed.connect(_open_settings.bind(show_pause))
	var stats_btn := _button(box, "SLOŽKA SE STATISTIKAMI", Signal())
	stats_btn.pressed.connect(Stats.open_folder)
	_button(box, "HLAVNÍ MENU", menu_pressed)
	_spacer(box, 4)
	_text(box, Controls.hint(), 6, Color(0.5, 0.55, 0.62))
	resume.grab_focus()


func show_game_over(rooms: int, items: Array[String]) -> void:
	var box := _new_screen(Color(0.06, 0.02, 0.02, 0.85))
	_text(box, "ROBOT ZNIČEN", 20, ORANGE)
	_text(box, tr("Došel jsi do patra %d") % Stats.floor_reached, 8, Color(0.95, 0.95, 1.0))
	_text(box, "%s   ·   %s   ·   %s" % [tr("Pokus #%d") % Stats.run_number,
		tr("čas %s") % Stats.format_time(Stats.run_seconds()), tr("vyčištěno místností: %d") % rooms],
		6, Color(0.8, 0.8, 0.85))
	if not items.is_empty():
		var names := []
		for n in items:
			names.append(tr(n))
		var l := _text(box, tr("Předměty: ") + ", ".join(names), 6, Color(0.6, 0.65, 0.72))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # s hodně předměty by se nevešly
	_spacer(box, 8)
	var again := _button(box, "ZNOVU", restart_pressed)
	_button(box, "HLAVNÍ MENU", menu_pressed)
	_text(box, tr("%s: rychlý restart") % Controls.key_name("restart"), 6, Color(0.5, 0.55, 0.62))
	_delay_focus(box, again)


## ---------- nastavení ----------

func _open_settings(back: Callable) -> void:
	_settings_back = back
	show_settings()


## focus = který řádek má mít po překreslení výběr (při změně se obrazovka postaví znovu,
## aby se hned ukázala nová hodnota i nový jazyk)
func show_settings(focus := 0) -> void:
	var box := _new_screen(Color(0.03, 0.035, 0.05, 0.94))
	box.add_theme_constant_override("separation", 1)     # 10 řádků se musí vejít na výšku
	_back = _settings_back
	_text(box, "NASTAVENÍ", 12, TURQUOISE)
	var rows: Array[Control] = []
	rows.append(_setting(box, rows.size(), "JAZYK", "ČEŠTINA" if Settings.language == "cs" else "ENGLISH",
		func(): Settings.set_value("language", "en" if Settings.language == "cs" else "cs")))
	rows.append(_volume_row(box))
	rows.append(_setting(box, rows.size(), "CELÁ OBRAZOVKA", _on_off(Settings.fullscreen),
		func(): Settings.set_value("fullscreen", not Settings.fullscreen)))
	rows.append(_setting(box, rows.size(), "VELIKOST OKNA", "%d×" % Settings.window_scale,
		func(): Settings.set_value("window_scale", 2 + (Settings.window_scale - 1) % 3)))   # 2 → 3 → 4 → 2
	rows.append(_setting(box, rows.size(), "OTŘESY OBRAZOVKY", _on_off(Settings.shake),
		func(): Settings.set_value("shake", not Settings.shake)))
	rows.append(_setting(box, rows.size(), "VOLNÉ MÍŘENÍ (OVLADAČ)", _on_off(Settings.free_aim),
		func(): Settings.set_value("free_aim", not Settings.free_aim)))
	rows.append(_setting(box, rows.size(), "VIBRACE (OVLADAČ)", _on_off(Settings.vibration),
		func(): Settings.set_value("vibration", not Settings.vibration)))
	rows.append(_setting(box, rows.size(), "ROZLOŽENÍ OVLADAČE", "ISAAC" if Settings.pad_layout == "isaac" else "PÁČKY",
		func():
			Settings.set_value("pad_layout", "sticks" if Settings.pad_layout == "isaac" else "isaac")
			Controls.rebuild()))
	var controls := _button(box, "OVLÁDÁNÍ", Signal())
	controls.pressed.connect(show_controls)
	rows.append(controls)
	var back := _button(box, "ZPĚT", Signal())
	back.pressed.connect(func(): _back.call())
	rows.append(back)
	rows[clampi(focus, 0, rows.size() - 1)].grab_focus()


func _on_off(value: bool) -> String:
	return "ZAP" if value else "VYP"


## Tlačítko „NÁZEV: HODNOTA“. Po stisku změní nastavení a obrazovku překreslí.
func _setting(box: Control, index: int, label: String, value: String, change: Callable) -> Button:
	var b := _button(box, tr(label) + ": " + tr(value), Signal())
	b.custom_minimum_size.x = 190
	b.pressed.connect(func():
		change.call()
		show_settings(index))
	return b


## Hlasitost: posuvník (šipky / D-pad doleva a doprava, nebo myš).
func _volume_row(box: Control) -> Control:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var label := Label.new()
	label.custom_minimum_size = Vector2(96, 0)
	label.label_settings = Fx.small_text(Color(0.85, 0.88, 0.93))
	label.text = "%s: %d %%" % [tr("HLASITOST"), roundi(Settings.volume * 100)]
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.1
	slider.value = Settings.volume
	slider.custom_minimum_size = Vector2(90, 14)
	slider.value_changed.connect(func(v: float):
		Settings.set_value("volume", v)
		label.text = "%s: %d %%" % [tr("HLASITOST"), roundi(v * 100)]
		Sfx.play("blip"))
	row.add_child(label)
	row.add_child(slider)
	box.add_child(row)
	return slider


## ---------- ovládání (přemapování) ----------

func show_controls(focus := 0) -> void:
	var box := _new_screen(Color(0.03, 0.035, 0.05, 0.94))
	_back = show_settings.bind(8)          # zpátky na řádek OVLÁDÁNÍ (devátý řádek nastavení)
	_text(box, "OVLÁDÁNÍ", 10, TURQUOISE)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 0)
	box.add_child(grid)
	for head in ["", "Klávesnice", "Ovladač"]:
		var h := Label.new()
		h.text = head
		h.label_settings = Fx.small_text(Color(0.5, 0.55, 0.62), 6)
		h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grid.add_child(h)
	var buttons: Array[Button] = []
	for action in Controls.LABELS:
		var lbl := Label.new()
		lbl.text = Controls.LABELS[action]
		lbl.label_settings = Fx.small_text(Color(0.85, 0.88, 0.93), 6)
		lbl.custom_minimum_size = Vector2(80, 0)
		grid.add_child(lbl)
		for pad in [false, true]:
			var b := Button.new()
			b.theme_type_variation = "SmallButton"
			b.custom_minimum_size = Vector2(60, 0)
			var waiting: bool = _waiting.get("action") == action and _waiting.get("pad") == pad
			b.text = "stiskni…" if waiting else Controls.key_name(action, pad)
			b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_ALWAYS if waiting else Node.AUTO_TRANSLATE_MODE_DISABLED
			var index := buttons.size()
			b.pressed.connect(func():
				Sfx.play("blip")
				_waiting = {"action": action, "pad": pad, "since": Time.get_ticks_msec(), "focus": index}
				show_controls(index))
			b.focus_entered.connect(func(): Sfx.play("blip", -10.0, 0.0))
			grid.add_child(b)
			buttons.append(b)
	var reset := _button(box, "VÝCHOZÍ OVLÁDÁNÍ", Signal())
	reset.pressed.connect(func():
		Settings.reset_bindings()
		show_controls(buttons.size()))
	buttons.append(reset)
	buttons.append(_button(box, "ZPĚT", Signal()))
	buttons[-1].pressed.connect(func(): _back.call())
	buttons[clampi(focus, 0, buttons.size() - 1)].grab_focus()


# ---------- pomocné funkce ----------

func _new_screen(bg: Color) -> VBoxContainer:
	hide_all()
	_back = Callable()
	screen = Control.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.theme = theme_res
	add_child(screen)
	var back := ColorRect.new()
	back.color = bg
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(back)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 3)
	screen.add_child(box)
	screen.modulate.a = 0.0
	screen.create_tween().tween_property(screen, "modulate:a", 1.0, 0.2)
	return box


func _text(box: Control, text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.label_settings = Fx.small_text(color, size)
	box.add_child(l)
	return l


func _spacer(box: Control, height: float) -> void:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	box.add_child(c)


func _button(box: Control, text: String, sig: Signal) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(120, 16)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if not sig.is_null():
		b.pressed.connect(func(): sig.emit())
	b.pressed.connect(func(): Sfx.play("blip"))
	b.focus_entered.connect(func(): Sfx.play("blip", -10.0, 0.0))
	box.add_child(b)
	return b


func _footer(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.label_settings = Fx.small_text(Color(0.35, 0.38, 0.45), 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, 204)
	l.size = Vector2(384, 10)
	screen.add_child(l)


## Po zničení robota chvíli počká, než jde tlačítko zmáčknout
## (aby hráč, který právě drží „střelbu dolů“ = A, omylem hned nezačal znovu).
func _delay_focus(box: Control, button: Button) -> void:
	for c in box.get_children():
		if c is Button:
			c.disabled = true
	await get_tree().create_timer(0.8, true, false, true).timeout
	if not is_instance_valid(button):
		return
	for c in box.get_children():
		if c is Button:
			c.disabled = false
	button.grab_focus()


func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 8
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.1, 0.11, 0.15, 0.95)
	normal.border_color = Color(0.25, 0.27, 0.33)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(3)
	normal.content_margin_top = 3
	normal.content_margin_bottom = 3
	var focus := normal.duplicate()
	focus.bg_color = Color(0.06, 0.3, 0.29, 0.95)
	focus.border_color = TURQUOISE
	var pressed := focus.duplicate()
	pressed.bg_color = Color(0.1, 0.55, 0.5)
	for state in ["normal", "disabled"]:
		t.set_stylebox(state, "Button", normal)
	t.set_stylebox("hover", "Button", focus)
	t.set_stylebox("focus", "Button", focus)
	t.set_stylebox("pressed", "Button", pressed)
	t.set_color("font_color", "Button", Color(0.85, 0.88, 0.93))
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_focus_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color(0.45, 0.48, 0.55))
	# malá tlačítka na obrazovce Ovládání (menší písmo a okraje, ať se vejde 11 řádků)
	t.set_type_variation("SmallButton", "Button")
	t.set_font_size("font_size", "SmallButton", 6)
	for state in ["normal", "disabled", "hover", "focus", "pressed"]:
		var small: StyleBoxFlat = t.get_stylebox(state, "Button").duplicate()
		small.content_margin_top = 1
		small.content_margin_bottom = 1
		t.set_stylebox(state, "SmallButton", small)
	return t
