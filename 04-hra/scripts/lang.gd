class_name Lang
## Překlady. Texty ve hře jsou česky a čeština je zároveň „klíč“: když je zapnutá
## angličtina, Godot podle tohoto slovníku přeloží každý nápis (Label, Button) sám
## a v kódu stačí tr("…") u textů, které se skládají z více částí.
## Nový jazyk = nový slovník a nový řádek v setup().

const EN := {
	# hlavní menu, pauza, konec pokusu
	"CESTA DO JÁDRA": "JOURNEY TO THE CORE",
	"HRÁT": "PLAY",
	"NASTAVENÍ": "SETTINGS",
	"KONEC": "QUIT",
	"Pokusů celkem: %d": "Runs total: %d",
	"Kladivo poraženo: %d×": "Kladivo defeated: %d×",
	"Nejhlubší patro: %d": "Deepest floor: %d",
	"Prototyp": "Prototype",
	"PAUZA": "PAUSED",
	"Pokus #%d": "Run #%d",
	"patro %d": "floor %d",
	"Šrouby: %d": "Screws: %d",
	"POKRAČOVAT": "RESUME",
	"NOVÝ POKUS": "NEW RUN",
	"SLOŽKA SE STATISTIKAMI": "STATS FOLDER",
	"HLAVNÍ MENU": "MAIN MENU",
	"ROBOT ZNIČEN": "ROBOT DESTROYED",
	"Došel jsi do patra %d": "You reached floor %d",
	"čas %s": "time %s",
	"vyčištěno místností: %d": "rooms cleared: %d",
	"Předměty: ": "Items: ",
	"ZNOVU": "AGAIN",
	"%s: rychlý restart": "%s: quick restart",
	# během hry
	"Najdi a znič Kladivo!": "Find and destroy Kladivo!",
	"Pokladová místnost: vyber si jeden předmět": "Treasure room: pick one item",
	"Obchod: plať šrouby": "Shop: pay with screws",
	"Kladivo poraženo! Poklop vede o patro níž.": "Kladivo defeated! The hatch leads one floor down.",
	# verze 0.4: patra, bossové, známky a rekordy
	"Zaprášené regály a staré vozíky.": "Dusty racks and old carts.",
	"Pozor na mokrou barvu – zpomaluje.": "Watch out for wet paint – it slows you down.",
	"Roztavený kov a žár pecí.": "Molten metal and furnace heat.",
	"Srdce továrny. Jádro už o tobě ví.": "The heart of the factory. The Core knows you're here.",
	"Najdi a znič Lakýrníka!": "Find and destroy the Painter!",
	"Lakýrník poražen! Poklop vede o patro níž.": "Painter defeated! The hatch leads one floor down.",
	"Najdi a znič Pec!": "Find and destroy the Furnace!",
	"Pec poražena! Poklop vede o patro níž.": "Furnace defeated! The hatch leads one floor down.",
	"Najdi a znič Jádro!": "Find and destroy the Core!",
	"Jádro poraženo! Poklop vede o patro níž.": "Core defeated! The hatch leads one floor down.",
	"LAKÝRNÍK": "PAINTER",
	"PEC": "FURNACE",
	"Továrna sílí: nepřátelé i bossové jsou tvrdší (%s)": "The factory grows stronger: tougher enemies and bosses (%s)",
	"Zničeno: %d   DPS: %.1f": "Kills: %d   DPS: %.1f",
	"poražení bossové: %d": "bosses defeated: %d",
	"Patro": "Floor",
	"Zničeno nepřátel": "Enemies destroyed",
	"Poškození": "Damage",
	"Nejvyšší DPS": "Top DPS",
	"Přesnost": "Accuracy",
	"REKORD!": "RECORD!",
	"ZNÁMKA": "GRADE",
	"NEJLEPŠÍ!": "BEST!",
	"REKORDY": "RECORDS",
	"NEJLEPŠÍ POKUS": "BEST RUN",
	"CELKEM": "ALL RUNS",
	"Nejhlubší patro": "Deepest floor",
	"Nejdelší pokus": "Longest run",
	"Nejlepší známka": "Best grade",
	"Pokusy": "Runs",
	"Poražení bossové": "Bosses defeated",
	"Čas ve hře": "Time played",
	"Nejlepší známka: %s": "Best grade: %s",
	"HUDBA": "MUSIC",
	"Štít! Obejdi ho a střílej z boku, nebo použij EMP.": "Shield! Go around it and shoot from the side, or use an EMP.",
	"Málo šroubů": "Not enough screws",
	"Baterie je plná": "Battery is full",
	"PATRO %d · %s": "FLOOR %d · %s",
	"SKLAD": "WAREHOUSE",
	"LAKOVNA": "PAINT SHOP",
	"SLÉVÁRNA": "FOUNDRY",
	"JÁDRO": "CORE",
	# předměty
	"Turbo ventilátor": "Turbo Fan",
	"Rychlejší střelba": "Faster shooting",
	"Magnetická cívka": "Magnetic Coil",
	"Střely se stáčejí k nepřátelům": "Shots curve towards enemies",
	"Přetaktovaný čip": "Overclocked Chip",
	"Větší poškození, ale robot je pomalejší": "More damage, but the robot is slower",
	"Záložní baterie": "Spare Battery",
	"Jeden článek baterie navíc": "One extra battery cell",
	"Zaseknuté relé": "Stuck Relay",
	"Každý výstřel je jiný": "Every shot is different",
	"Rychlonabíječka": "Fast Charger",
	"EMP nálož se nabíjí dvakrát rychleji": "EMP recharges twice as fast",
	"Pružinové nohy": "Spring Legs",
	"Robot je rychlejší": "The robot is faster",
	"Optická čočka": "Optical Lens",
	"Střely letí rychleji a dál": "Shots fly faster and farther",
	"Rozbočovač": "Splitter",
	"Trojitá střela, ale pomalejší střelba": "Triple shot, but slower shooting",
	"Magnet na šrouby": "Screw Magnet",
	"Věci na zemi se přitahují k robotovi": "Pickups are pulled towards the robot",
	"Reaktivní pancíř": "Reactive Armor",
	"Při zásahu robot vystřelí kruh střel": "When hit, the robot fires a ring of shots",
	# nápověda k ovládání
	"pohyb": "move",
	"střelba": "shoot",
	"pauza": "pause",
	"celá obrazovka": "fullscreen",
	"Šipky": "Arrows",
	"L páčka": "L stick",
	"P páčka": "R stick",
	# nastavení
	"JAZYK": "LANGUAGE",
	"HLASITOST": "VOLUME",
	"CELÁ OBRAZOVKA": "FULLSCREEN",
	"VELIKOST OKNA": "WINDOW SIZE",
	"OTŘESY OBRAZOVKY": "SCREEN SHAKE",
	"VOLNÉ MÍŘENÍ (OVLADAČ)": "FREE AIM (CONTROLLER)",
	"VIBRACE (OVLADAČ)": "VIBRATION (CONTROLLER)",
	"ROZLOŽENÍ OVLADAČE": "CONTROLLER LAYOUT",
	"PÁČKY": "STICKS",
	"OVLÁDÁNÍ": "CONTROLS",
	"ZPĚT": "BACK",
	"ZAP": "ON",
	"VYP": "OFF",
	"VÝCHOZÍ OVLÁDÁNÍ": "RESET CONTROLS",
	"Klávesnice": "Keyboard",
	"Ovladač": "Controller",
	"stiskni…": "press…",
	"Pohyb nahoru": "Move up",
	"Pohyb dolů": "Move down",
	"Pohyb doleva": "Move left",
	"Pohyb doprava": "Move right",
	"Střelba nahoru": "Shoot up",
	"Střelba dolů": "Shoot down",
	"Střelba doleva": "Shoot left",
	"Střelba doprava": "Shoot right",
	"EMP nálož": "EMP",
	"Pauza": "Pause",
	"Rychlý restart": "Quick restart",
	"Vzít / koupit": "Take / buy",
	"%s: vzít": "%s: take",
	"%s: koupit": "%s: buy",
}


## Zaregistruje překlady (volá se jednou při startu hry z settings.gd).
static func setup() -> void:
	var en := Translation.new()
	en.locale = "en"
	for cz in EN:
		en.add_message(cz, EN[cz])
	TranslationServer.add_translation(en)


## tr() pro statické funkce (tam, kde není uzel, který by ho měl).
static func t(text: String) -> String:
	return TranslationServer.translate(text)


static func is_english() -> bool:
	return TranslationServer.get_locale().begins_with("en")
