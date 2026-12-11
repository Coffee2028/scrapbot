extends Node
## (autoload) Ovládání pro klávesnici i herní ovladač (rozložení Xbox / PlayStation).
## Akce vytváříme tady v kódu, aby bylo celé ovládání vidět na jednom místě.
## Klávesy a tlačítka jdou v Nastavení přemapovat (ukládá je settings.gd),
## směry páček zůstávají pevné.
##
## Výchozí – klávesnice: WASD pohyb, šipky střelba, E = EMP nálož, F = vzít / koupit předmět,
##                        mezerník = let (raketové boty), Esc = pauza, R = rychlý restart
##           ovladač:    levá páčka / D-pad pohyb, pravá páčka nebo Y/A/X/B střelba,
##                       LB nebo RT = EMP, LT = let, RB = vzít / koupit, Start = pauza, Select = rychlý restart

signal device_changed(using_pad: bool)

const DEADZONE := 0.3

# akce: [klávesy, tlačítka ovladače, směry páček]
const DEFAULTS := {
	"move_up": [[KEY_W], [JOY_BUTTON_DPAD_UP], [[JOY_AXIS_LEFT_Y, -1.0]]],
	"move_down": [[KEY_S], [JOY_BUTTON_DPAD_DOWN], [[JOY_AXIS_LEFT_Y, 1.0]]],
	"move_left": [[KEY_A], [JOY_BUTTON_DPAD_LEFT], [[JOY_AXIS_LEFT_X, -1.0]]],
	"move_right": [[KEY_D], [JOY_BUTTON_DPAD_RIGHT], [[JOY_AXIS_LEFT_X, 1.0]]],
	# střelba: šipky, pravá páčka, nebo tlačítka Y/A/X/B (jako v The Binding of Isaac)
	"shoot_up": [[KEY_UP], [JOY_BUTTON_Y], [[JOY_AXIS_RIGHT_Y, -1.0]]],
	"shoot_down": [[KEY_DOWN], [JOY_BUTTON_A], [[JOY_AXIS_RIGHT_Y, 1.0]]],
	"shoot_left": [[KEY_LEFT], [JOY_BUTTON_X], [[JOY_AXIS_RIGHT_X, -1.0]]],
	"shoot_right": [[KEY_RIGHT], [JOY_BUTTON_B], [[JOY_AXIS_RIGHT_X, 1.0]]],
	"emp": [[KEY_E, KEY_SHIFT], [JOY_BUTTON_LEFT_SHOULDER], [[JOY_AXIS_TRIGGER_RIGHT, 1.0]]],
	# raketové boty: krátký let přes jámy (jen když je robot má)
	"boost": [[KEY_SPACE], [], [[JOY_AXIS_TRIGGER_LEFT, 1.0]]],
	# předměty se berou tlačítkem, ať je hráč omylem nekoupí, když jde kolem
	"interact": [[KEY_F], [JOY_BUTTON_RIGHT_SHOULDER], []],
	"pause": [[KEY_ESCAPE, KEY_P], [JOY_BUTTON_START], []],
	"restart": [[KEY_R], [JOY_BUTTON_BACK], []],
}
# rozložení ovladače „Páčky“: střílí se jen pravou páčkou, tlačítka Y/A/X/B jsou volná
# (A = vzít / koupit, B = EMP). Co tu není, je stejné jako ve výchozím rozložení „Isaac“.
const PAD_STICKS := {
	"shoot_up": [], "shoot_down": [], "shoot_left": [], "shoot_right": [],
	"emp": [JOY_BUTTON_B, JOY_BUTTON_LEFT_SHOULDER],
	"interact": [JOY_BUTTON_A, JOY_BUTTON_RIGHT_SHOULDER],
}
# pořadí a názvy na obrazovce Ovládání
const LABELS := {
	"move_up": "Pohyb nahoru", "move_down": "Pohyb dolů",
	"move_left": "Pohyb doleva", "move_right": "Pohyb doprava",
	"shoot_up": "Střelba nahoru", "shoot_down": "Střelba dolů",
	"shoot_left": "Střelba doleva", "shoot_right": "Střelba doprava",
	"emp": "EMP nálož", "boost": "Let (raketové boty)", "interact": "Vzít / koupit", "pause": "Pauza", "restart": "Rychlý restart",
}
const PAD_NAMES := {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "Select", JOY_BUTTON_START: "Start", JOY_BUTTON_GUIDE: "Home",
	JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_DPAD_UP: "D-pad ↑", JOY_BUTTON_DPAD_DOWN: "D-pad ↓",
	JOY_BUTTON_DPAD_LEFT: "D-pad ←", JOY_BUTTON_DPAD_RIGHT: "D-pad →",
}
const ARROWS := {KEY_UP: "↑", KEY_DOWN: "↓", KEY_LEFT: "←", KEY_RIGHT: "→"}

# --- hra ve dvou na jedné obrazovce ---
# Akce, které patří jednomu robotovi. 2. hráč má stejné akce s předponou „p2_“.
const PLAY := ["move_up", "move_down", "move_left", "move_right", "shoot_up", "shoot_down",
	"shoot_left", "shoot_right", "emp", "boost", "interact"]
# klávesy 2. hráče (pravá půlka klávesnice): IJKL pohyb, numerická klávesnice střelba
const P2_KEYS := {
	"move_up": [KEY_I], "move_down": [KEY_K], "move_left": [KEY_J], "move_right": [KEY_L],
	"shoot_up": [KEY_KP_8], "shoot_down": [KEY_KP_5, KEY_KP_2], "shoot_left": [KEY_KP_4], "shoot_right": [KEY_KP_6],
	"emp": [KEY_KP_0, KEY_O], "boost": [KEY_KP_ENTER, KEY_H], "interact": [KEY_U],
}
const NO_PAD := 99                 # číslo ovladače, který neexistuje (= hráč hraje bez ovladače)
var coop := false
var p1_pad := 0                    # ovladač 1. hráče
var p2_pad := NO_PAD               # ovladač 2. hráče

## true, když hráč naposledy sáhl na ovladač (podle toho ukazujeme nápovědu)
var using_pad := false
var _pad_device := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	rebuild()
	Input.joy_connection_changed.connect(func(_device, _connected):
		if coop:
			set_coop(true))           # někdo zapojil / odpojil ovladač: rozdělíme je znovu


## Hra ve dvou: rozdělí ovladače. Se dvěma ovladači má každý svůj; s jedním hraje
## 2. hráč na ovladači a 1. na klávesnici; bez ovladače hrají oba na klávesnici.
func set_coop(on: bool) -> void:
	coop = on
	var pads := Input.get_connected_joypads()
	p1_pad = 0
	p2_pad = NO_PAD
	if on:
		p1_pad = pads[0] if pads.size() >= 2 else NO_PAD
		p2_pad = pads[1] if pads.size() >= 2 else (pads[0] if pads.size() == 1 else NO_PAD)
	rebuild()


func _input(event: InputEvent) -> void:
	var pad := using_pad
	if event is InputEventJoypadButton:
		pad = true
	elif event is InputEventJoypadMotion and absf(event.axis_value) > 0.5:
		pad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		pad = false
	if pad and (event is InputEventJoypadButton or event is InputEventJoypadMotion):
		_pad_device = event.device
	if pad != using_pad:
		using_pad = pad
		device_changed.emit(using_pad)


## Vytvoří všechny akce znovu – výchozí ovládání, přepsané tím, co si hráč přemapoval.
func rebuild() -> void:
	for action in DEFAULTS:
		# pauzu a restart ve hře ve dvou zmáčkne kdokoli
		var device: int = p1_pad if action in PLAY else (-1 if coop else 0)
		_add(action, keys(action), buttons(action), DEFAULTS[action][2], device)
	for action in PLAY:
		_add("p2_" + action, P2_KEYS[action], buttons(action), DEFAULTS[action][2], p2_pad)


func keys(action: String) -> Array:
	return Settings.bindings.get(action, {}).get("keys", DEFAULTS[action][0])


func buttons(action: String) -> Array:
	var default: Array = DEFAULTS[action][1]
	if Settings.pad_layout == "sticks":
		default = PAD_STICKS.get(action, default)
	return Settings.bindings.get(action, {}).get("buttons", default)


## Vytvoří akci a přidá k ní klávesy, tlačítka ovladače a směry páček.
func _add(action: String, key_list: Array, button_list: Array, axes: Array, device := 0) -> void:
	if InputMap.has_action(action):
		InputMap.erase_action(action)
	InputMap.add_action(action, DEADZONE)
	for key in key_list:
		var e := InputEventKey.new()
		e.physical_keycode = key
		InputMap.action_add_event(action, e)
	for button in button_list:
		var e := InputEventJoypadButton.new()
		e.button_index = button
		e.device = device
		InputMap.action_add_event(action, e)
	for axis in axes:
		var e := InputEventJoypadMotion.new()
		e.axis = axis[0]
		e.axis_value = axis[1]
		e.device = device
		InputMap.action_add_event(action, e)


## Název první klávesy / prvního tlačítka akce, např. „E“, „↑“ nebo „LB“.
## who = 1: pro 2. hráče (ovladač, když nějaký má, jinak jeho klávesy).
func key_name(action: String, pad := using_pad, who := 0) -> String:
	if who == 1:
		pad = p2_pad != NO_PAD
	elif coop and p1_pad == NO_PAD:
		pad = false
	if pad:
		var b: Array = buttons(action)
		if b.is_empty():                       # akce jen na spoušti (let = LT)
			for axis in DEFAULTS[action][2]:
				if axis[0] == JOY_AXIS_TRIGGER_LEFT:
					return "LT"
				if axis[0] == JOY_AXIS_TRIGGER_RIGHT:
					return "RT"
			return "–"
		return PAD_NAMES.get(b[0], "#%d" % b[0])
	var k: Array = P2_KEYS[action] if who == 1 else keys(action)
	if k.is_empty():
		return "–"
	if ARROWS.has(k[0]):
		return ARROWS[k[0]]
	if DisplayServer.get_name() == "headless":       # bez okna (testy) rozložení klávesnice neznáme
		return OS.get_keycode_string(k[0])
	# podle rozložení klávesnice: na české QWERTZ je fyzické „Y“ klávesa Z
	return OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(k[0]))


## Krátký text s ovládáním podle toho, čím hráč zrovna hraje (už přeložený).
func hint() -> String:
	if coop:
		return "%s   ·   %s" % [tr("1. hráč: %s") % tr("ovladač" if p1_pad != NO_PAD else "WASD + šipky"),
			tr("2. hráč: %s") % tr("ovladač" if p2_pad != NO_PAD else "IJKL + Num 8456, O = EMP, U = vzít")]
	if using_pad:
		var aim := tr("P páčka")
		if not buttons("shoot_up").is_empty():      # rozložení „Isaac“: střílí i Y/A/X/B
			aim += " / " + _group(["shoot_up", "shoot_down", "shoot_left", "shoot_right"])
		return "%s: %s   %s: %s   %s: EMP   %s: %s" % [
			tr("L páčka"), tr("pohyb"), aim, tr("střelba"), key_name("emp"), key_name("pause"), tr("pauza")]
	var shoot := _group(["shoot_up", "shoot_down", "shoot_left", "shoot_right"])
	if shoot == "↑↓←→":
		shoot = tr("Šipky")
	return "%s: %s   %s: %s   %s: %s   %s: %s   F11: %s" % [
		_group(["move_up", "move_left", "move_down", "move_right"]), tr("pohyb"), shoot, tr("střelba"),
		key_name("emp"), tr("EMP nálož"), key_name("pause"), tr("pauza"), tr("celá obrazovka")]


## Názvy několika akcí za sebou: „WASD“, nebo „Num8/Num4/…“, když jsou názvy delší.
func _group(actions: Array) -> String:
	var names := []
	for a in actions:
		names.append(key_name(a))
	var joined := "".join(names)
	return joined if joined.length() == names.size() else "/".join(names)


## Krátké zavibrování ovladače (jen když hráč hraje na ovladači a má vibrace zapnuté).
func vibrate(weak: float, strong: float, seconds: float) -> void:
	if using_pad and Settings.vibration:
		Input.start_joy_vibration(_pad_device, weak, strong, seconds)
