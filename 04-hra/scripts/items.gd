class_name Items
## Předměty (vylepšení robota). Co přesně dělají, je v player.gd ve funkci apply_item().

const ALL := {
	"fan": {
		"name": "Turbo ventilátor",
		"desc": "Rychlejší střelba",
		"icon": preload("res://assets/sprites/item_fan.png"),
	},
	"coil": {
		"name": "Magnetická cívka",
		"desc": "Střely se stáčejí k nepřátelům",
		"icon": preload("res://assets/sprites/item_coil.png"),
	},
	"chip": {
		"name": "Přetaktovaný čip",
		"desc": "Větší poškození, ale robot je pomalejší",
		"icon": preload("res://assets/sprites/item_chip.png"),
	},
	"battery": {
		"name": "Záložní baterie",
		"desc": "Jeden článek baterie navíc",
		"icon": preload("res://assets/sprites/item_battery.png"),
	},
	"relay": {
		"name": "Zaseknuté relé",
		"desc": "Každý výstřel je jiný",
		"icon": preload("res://assets/sprites/item_relay.png"),
	},
	# --- verze 0.2 ---
	"charger": {
		"name": "Rychlonabíječka",
		"desc": "EMP nálož se nabíjí dvakrát rychleji",
		"icon": preload("res://assets/sprites/item_charger.png"),
	},
	"spring": {
		"name": "Pružinové nohy",
		"desc": "Robot je rychlejší",
		"icon": preload("res://assets/sprites/item_spring.png"),
	},
	"lens": {
		"name": "Optická čočka",
		"desc": "Střely letí rychleji a dál",
		"icon": preload("res://assets/sprites/item_lens.png"),
	},
	"splitter": {
		"name": "Rozbočovač",
		"desc": "Trojitá střela, ale pomalejší střelba",
		"icon": preload("res://assets/sprites/item_splitter.png"),
	},
	"magnet": {
		"name": "Magnet na šrouby",
		"desc": "Věci na zemi se přitahují k robotovi",
		"icon": preload("res://assets/sprites/item_magnet.png"),
	},
	"armor": {
		"name": "Reaktivní pancíř",
		"desc": "Při zásahu robot vystřelí kruh střel",
		"icon": preload("res://assets/sprites/item_armor.png"),
	},
	# --- verze 0.5 ---
	"drill": {
		"name": "Vrtací hrot",
		"desc": "Střely prorazí nepřítele a letí dál",
		"icon": preload("res://assets/sprites/item_drill.png"),
	},
	"arc": {
		"name": "Skákající jiskra",
		"desc": "Po zásahu střela skočí k dalšímu nepříteli",
		"icon": preload("res://assets/sprites/item_arc.png"),
	},
	"rubber": {
		"name": "Gumové pouzdro",
		"desc": "Střely se odrazí od zdi",
		"icon": preload("res://assets/sprites/item_rubber.png"),
	},
	"blast": {
		"name": "Výbušné jádro",
		"desc": "Zásah vybuchne a zraní nepřátele okolo",
		"icon": preload("res://assets/sprites/item_blast.png"),
	},
	"goggles": {
		"name": "Zaměřovací brýle",
		"desc": "Šance na dvojnásobné poškození",
		"icon": preload("res://assets/sprites/item_goggles.png"),
	},
	"amp": {
		"name": "Zesilovač EMP",
		"desc": "Větší výbuch EMP a rychlejší nabíjení",
		"icon": preload("res://assets/sprites/item_amp.png"),
	},
	# --- verze 0.6 ---
	"boots": {
		"name": "Raketové boty",
		"desc": "Tlačítkem letu přeletíš jámy",
		"icon": preload("res://assets/sprites/item_boots.png"),
	},
	# --- verze 0.8: zbraně (nahradí obyčejné střely; nová zbraň nahradí starou) a stavy ---
	"beam": {
		"name": "Paprskomet",
		"desc": "Drž střelbu, pusť: silný paprsek",
		"icon": preload("res://assets/sprites/item_beam.png"),
	},
	"laser": {
		"name": "Laser",
		"desc": "Okamžitý paprsek skrz nepřátele, pomalejší",
		"icon": preload("res://assets/sprites/item_laser.png"),
	},
	"saw": {
		"name": "Kotoučová pila",
		"desc": "Pila letí a vrací se jako bumerang",
		"icon": preload("res://assets/sprites/item_saw.png"),
	},
	"flame": {
		"name": "Plamenomet",
		"desc": "Krátký plamen, který zapaluje",
		"icon": preload("res://assets/sprites/item_flame.png"),
	},
	"burn": {
		"name": "Rozžhavená tryska",
		"desc": "Zásahy můžou zapálit (3 s)",
		"icon": preload("res://assets/sprites/item_burn.png"),
	},
	"freeze": {
		"name": "Chladicí kapalina",
		"desc": "Zásahy zpomalují, 4× za sebou zmrazí",
		"icon": preload("res://assets/sprites/item_freeze.png"),
	},
	"shock": {
		"name": "Teslova cívka",
		"desc": "Výboj přeskočí na 2 další nepřátele",
		"icon": preload("res://assets/sprites/item_shock.png"),
	},
	"corrode": {
		"name": "Kyselý zásobník",
		"desc": "Rozežraný nepřítel bere o 25 % víc",
		"icon": preload("res://assets/sprites/item_corrode.png"),
	},
	"capacitor": {
		"name": "Kondenzátor",
		"desc": "Paprsek se nabíjí 2× rychleji",
		"icon": preload("res://assets/sprites/item_capacitor.png"),
	},
	"prism": {
		"name": "Hranol",
		"desc": "Paprsek a laser se rozdělí na 3",
		"icon": preload("res://assets/sprites/item_prism.png"),
	},
# --- verze 0.9: tajné předměty (jen v tajných místnostech) ---
	"core": {
		"name": "Záložní jádro",
		"desc": "Jednou tě zachrání před zničením",
		"icon": preload("res://assets/sprites/item_core.png"),
	},
	"twin": {
		"name": "Dvojitá nálož",
		"desc": "Každá EMP nálož bouchne dvakrát",
		"icon": preload("res://assets/sprites/item_twin.png"),
	},
	"buddy": {
		"name": "Pomocný dron",
		"desc": "Malý dron létá s tebou a střílí",
		"icon": preload("res://assets/sprites/item_buddy.png"),
	},
	"overclock": {
		"name": "Přetaktování",
		"desc": "Víc poškození, rychlejší střelba i chůze",
		"icon": preload("res://assets/sprites/item_overclock.png"),
	},
	"golden": {
		"name": "Zlatý šroub",
		"desc": "Každý sebraný šroub má cenu dvou",
		"icon": preload("res://assets/sprites/item_golden.png"),
	},
}
const SECRET := ["core", "twin", "buddy", "overclock", "golden"]   # jen v tajných místnostech
# vzácné předměty: mezi nové se dostanou jen s touhle šancí
const RARE := {"boots": 0.4, "beam": 0.5, "laser": 0.5, "saw": 0.5, "flame": 0.5}
# druhý kus by nic nedělal – když ho robot má, nenabízí se
const UNIQUE := ["boots", "beam", "laser", "saw", "flame", "capacitor", "prism"]
# nabízí se, jen když robot má aspoň jeden z těchhle předmětů
const REQUIRES := {"capacitor": ["beam"], "prism": ["beam", "laser"]}


## Vybere `count` různých předmětů. Přednost mají ty, které robot ještě nemá.
## Když dojdou (v hlubokých patrech), přidají se i ty, které už má.
const MAX_COPIES := 2       # stejný předmět nejvýš dvakrát (pokud je z čeho vybírat)


static func pick(count: int, owned: Array, rng: RandomNumberGenerator) -> Array:
	var fresh := []
	var seen := []
	var full := []           # předmět, který robot má už dvakrát – nabídne se až úplně nakonec
	for id in ALL:
		var have := owned.count(id)
		if id in SECRET:
			continue
		if REQUIRES.has(id) and not REQUIRES[id].any(func(w): return w in owned):
			continue
		if id in UNIQUE and have > 0:
			full.append(id)
		elif have == 0 and rng.randf() < RARE.get(id, 1.0):
			fresh.append(id)
		elif have == 0:
			seen.append(id)
		elif have < MAX_COPIES:
			seen.append(id)
		else:
			full.append(id)
	var order := _shuffled(fresh, rng) + _shuffled(seen, rng) + _shuffled(full, rng)
	var out := []
	for i in count:
		out.append(order[i % order.size()])
	return out


## Tajný předmět, který robot ještě nemá (když má všechny, obyčejný předmět).
static func pick_secret(owned: Array, rng: RandomNumberGenerator) -> String:
	var left := SECRET.filter(func(id): return id not in owned)
	if left.is_empty():
		return pick(1, owned, rng)[0]
	return left[rng.randi_range(0, left.size() - 1)]


## Zamíchání se semínkem patra (Array.shuffle() by semínko ignorovalo).
static func _shuffled(arr: Array, rng: RandomNumberGenerator) -> Array:
	var a := arr.duplicate()
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = a[i]
		a[i] = a[j]
		a[j] = tmp
	return a
