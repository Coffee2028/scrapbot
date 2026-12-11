class_name FloorTheme
## Vzhled a obsazení každého patra: dlaždice, ozdoby na podlaze, poletující částice,
## nepřátelé a boss. Patra se opakují dokola (Sklad → Lakovna → Slévárna → Jádro → Sklad …),
## ale každé další kolo je těžší: bossové dostanou označení MK.II, MK.III … a víc útoků.

const ALL := [
	{
		"name": "SKLAD",
		"music": "sklad",
		"intro": "Zaprášené regály a staré vozíky.",
		"floor": preload("res://assets/sprites/floor.png"),
		"wall": preload("res://assets/sprites/wall.png"),
		"decor": preload("res://assets/sprites/decor_sklad.png"),
		# poletující částice: barva, kolik jich je, gravitace (záporná = stoupají)
		"ambient": {"color": Color(0.7, 0.7, 0.75, 0.35), "amount": 14, "gravity": 2.0, "speed": 4.0},
		# nepřátelé a jejich váha (čím větší číslo, tím častější)
		"enemies": {"drone": 40, "cart": 25, "turret": 20, "endo": 15},
		"boss": preload("res://scripts/enemies/boss_forklift.gd"),
		"goal": "Najdi a znič Kladivo!",
		"beaten": "Kladivo poraženo! Poklop vede o patro níž.",
	},
	{
		"name": "LAKOVNA",
		"music": "lakovna",
		"intro": "Pozor na mokrou barvu – zpomaluje.",
		"floor": preload("res://assets/sprites/floor_lakovna.png"),
		"wall": preload("res://assets/sprites/wall_lakovna.png"),
		"decor": preload("res://assets/sprites/decor_lakovna.png"),
		"ambient": {"color": Color(0.95, 0.4, 0.75, 0.4), "amount": 12, "gravity": 1.0, "speed": 6.0},
		"enemies": {"sprayer": 30, "bomber": 20, "drone": 15, "turret": 15, "crab": 20},
		"boss": preload("res://scripts/enemies/boss_painter.gd"),
		"goal": "Najdi a znič Lakýrníka!",
		"beaten": "Lakýrník poražen! Poklop vede o patro níž.",
	},
	{
		"name": "SLÉVÁRNA",
		"music": "slevarna",
		"intro": "Roztavený kov a žár pecí.",
		"floor": preload("res://assets/sprites/floor_slevarna.png"),
		"wall": preload("res://assets/sprites/wall_slevarna.png"),
		"decor": preload("res://assets/sprites/decor_slevarna.png"),
		"ambient": {"color": Color(1.0, 0.6, 0.2, 0.7), "amount": 18, "gravity": -10.0, "speed": 8.0},
		"enemies": {"blob": 30, "ladle": 20, "cart": 15, "sprayer": 15, "welder": 20},
		"boss": preload("res://scripts/enemies/boss_furnace.gd"),
		"goal": "Najdi a znič Pec!",
		"beaten": "Pec poražena! Poklop vede o patro níž.",
	},
	{
		"name": "JÁDRO",
		"music": "jadro",
		"intro": "Srdce továrny. Jádro už o tobě ví.",
		"floor": preload("res://assets/sprites/floor_jadro.png"),
		"wall": preload("res://assets/sprites/wall_jadro.png"),
		"decor": preload("res://assets/sprites/decor_jadro.png"),
		"ambient": {"color": Color(0.1, 0.9, 0.85, 0.6), "amount": 16, "gravity": -4.0, "speed": 3.0},
		"enemies": {"shield": 25, "spark": 25, "blob": 10, "ladle": 5, "bomber": 10, "magnet": 15, "endo": 10},
		"boss": preload("res://scripts/enemies/boss_core.gd"),
		"goal": "Najdi a znič Jádro!",
		"beaten": "Jádro poraženo! Poklop vede o patro níž.",
	},
]


static func of(level: int) -> Dictionary:
	return ALL[(level - 1) % ALL.size()]


## Kolikáté kolo pater to je: 0 = první průchod, 1 = MK.II, 2 = MK.III …
static func tier(level: int) -> int:
	return (level - 1) / ALL.size()


## Nepřátelé, kteří se na patře můžou objevit. Od druhého kola se přimíchají všichni ostatní.
static func enemy_weights(level: int) -> Dictionary:
	var weights: Dictionary = of(level)["enemies"].duplicate()
	if tier(level) > 0:
		for t in ALL:
			for kind in t["enemies"]:
				if not weights.has(kind):
					weights[kind] = 10
	return weights


## Náhodný druh nepřítele podle vah.
static func pick_enemy(level: int, rng: RandomNumberGenerator) -> String:
	var weights := enemy_weights(level)
	var total := 0
	for k in weights:
		total += weights[k]
	var roll := rng.randi_range(1, total)
	for k in weights:
		roll -= weights[k]
		if roll <= 0:
			return k
	return weights.keys()[0]


## Šance, že je nepřítel elitní (víc životů, zlatý nádech): od 3. patra pomalu roste.
## Šance na šampiona: 4 % na 1. patře, každé další +2 %, nejvýš 20 %.
static func champion_chance(level: int) -> float:
	return clampf(0.04 + 0.02 * (level - 1), 0.0, 0.2)


static func elite_chance(level: int) -> float:
	return clampf(0.06 * (level - 2), 0.0, 0.4)


## „MK.II“, „MK.III“ … pro bosse v dalších kolech pater.
static func mark(level: int) -> String:
	var t := tier(level)
	if t == 0:
		return ""
	return " MK." + "I".repeat(t + 1) if t < 3 else " MK.%d" % (t + 1)
