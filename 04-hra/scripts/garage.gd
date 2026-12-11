extends RefCounted
## Garáž (verze 1.0): úspěchy a vzhled robota, který za ně hráč odemkne.
## Mění se JEN vzhled – na sílu robota nemá vliv. Co je odemčené a co si kdo vybral,
## ukládá Stats do user://stats.cfg. Obrazovku Garáže kreslí menus.gd.

const BASE := preload("res://assets/sprites/player_anim.png")   # robot v původních barvách
const HATS := preload("res://assets/sprites/hats.png")          # 3 čepice: anténa, koruna, srdíčko

# původní barvy v obrázku robota (z palety v make_sprites.py)
const SRC_LIGHT := Color8(25, 227, 209)
const SRC_DARK := Color8(15, 143, 134)
const SRC_METAL := Color8(166, 173, 184)
const SRC_METAL_DARK := Color8(107, 114, 128)

# části vzhledu: [id, název]; "" = výchozí (vždy odemčené)
const PARTS := {
	"color": ["Barva", [["", "Výchozí"], ["yellow", "Výstražná žlutá"], ["violet", "Fialová"], ["red", "Prototyp"]]],
	"metal": ["Kov", [["", "Ocel"], ["gold", "Zlato"]]],
	"hat": ["Čepice", [["", "Žádná"], ["antenna", "Zlatá tykadla"], ["crown", "Koruna"], ["heart", "Srdíčko"]]],
	"trail": ["Stopa", [["", "Žádná"], ["sparks", "Jiskry"]]],
}
# barvy: [světlá, tmavá]
const COLORS := {
	"turquoise": [Color8(25, 227, 209), Color8(15, 143, 134)],
	"orange": [Color8(255, 150, 40), Color8(170, 80, 20)],
	"yellow": [Color8(255, 197, 49), Color8(190, 130, 20)],
	"violet": [Color8(160, 110, 255), Color8(95, 60, 180)],
	"red": [Color8(224, 48, 58), Color8(130, 30, 34)],
}
const METALS := {"gold": [Color8(240, 200, 80), Color8(170, 120, 40)]}
const HAT_FRAMES := {"antenna": 0, "crown": 1, "heart": 2}

# úspěchy: id, co udělat, cíl, co odemkne [část, id]
const ACHIEVEMENTS := [
	{"id": "boss", "text": "Poraz prvního bosse", "goal": 1, "unlock": ["color", "yellow"]},
	{"id": "core", "text": "Dojdi do Jádra (4. patro)", "goal": 4, "unlock": ["hat", "antenna"]},
	{"id": "grade", "text": "Získej známku S", "goal": 1, "unlock": ["metal", "gold"]},
	{"id": "secrets", "text": "Najdi 3 tajné místnosti", "goal": 3, "unlock": ["color", "violet"]},
	{"id": "proto", "text": "Poraz tajného bosse", "goal": 1, "unlock": ["color", "red"]},
	{"id": "bosses", "text": "Poraz celkem 10 bossů", "goal": 10, "unlock": ["hat", "crown"]},
	{"id": "coop", "text": "Poraz bosse ve dvou", "goal": 1, "unlock": ["hat", "heart"]},
	{"id": "kills", "text": "Znič celkem 1000 nepřátel", "goal": 1000, "unlock": ["trail", "sparks"]},
]


## Kolik už hráč má (pro ukazatel „3/10“).
static func progress(id: String) -> int:
	match id:
		"boss":
			return Stats.boss_kills
		"core":
			return maxi(Stats.best_floor, Stats.floor_reached if Stats.run_active else 0)
		"grade":
			return 1 if Stats.records.get("grade", 0) >= 4 else 0
		"secrets":
			return Stats.secrets_found
		"proto":
			return Stats.secret_boss_kills
		"bosses":
			return Stats.boss_kills
		"coop":
			return Stats.coop_boss_kills
		"kills":
			return Stats.totals.get("kills", 0) + (Stats.kills if Stats.run_active else 0)
	return 0


## Projde úspěchy a vrátí ty, které hráč právě splnil (a uloží je).
static func check() -> Array:
	var fresh := []
	for a in ACHIEVEMENTS:
		if a["id"] not in Stats.unlocked and progress(a["id"]) >= a["goal"]:
			Stats.unlocked.append(a["id"])
			fresh.append(a)
	if not fresh.is_empty():
		Stats.save()
	return fresh


## Je tahle část vzhledu odemčená? (výchozí je vždy)
static func is_unlocked(part: String, id: String) -> bool:
	if id == "":
		return true
	for a in ACHIEVEMENTS:
		if a["unlock"] == [part, id]:
			return a["id"] in Stats.unlocked
	return false


## Název odměny, např. „Koruna“.
static func part_name(part: String, id: String) -> String:
	for option in PARTS[part][1]:
		if option[0] == id:
			return option[1]
	return id


## Vzhled robota (who = 0 / 1). Co hráč nemá odemčené (třeba po smazání statistik), se nepoužije.
static func look(who: int) -> Dictionary:
	var l: Dictionary = Stats.looks[who] if who < Stats.looks.size() else {}
	var out := {}
	for part in PARTS:
		var id: String = l.get(part, "")
		out[part] = id if is_unlocked(part, id) else ""
	return out


## Obrázek robota v barvách podle vzhledu (4 snímky jako player_anim.png).
static func texture(who: int) -> Texture2D:
	var l := look(who)
	var color: Array = COLORS[l["color"]] if l["color"] != "" else COLORS["orange" if who == 1 else "turquoise"]
	var swap := {SRC_LIGHT: color[0], SRC_DARK: color[1]}
	if l["metal"] != "":
		swap[SRC_METAL] = METALS[l["metal"]][0]
		swap[SRC_METAL_DARK] = METALS[l["metal"]][1]
	var img := BASE.get_image()
	img.convert(Image.FORMAT_RGBA8)
	for x in img.get_width():
		for y in img.get_height():
			var c := img.get_pixel(x, y)
			for from in swap:
				if c.is_equal_approx(from):
					img.set_pixel(x, y, swap[from])
					break
	if l["hat"] != "":                          # čepice nahradí anténu
		for f in img.get_width() / 16:
			for p in [Vector2i(7, 1), Vector2i(8, 1), Vector2i(7, 2), Vector2i(8, 2)]:
				img.set_pixelv(p + Vector2i(f * 16, 0), Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(img)


## Barva jisker stopy podle barvy robota.
static func spark_color(who: int) -> String:
	var c: String = look(who)["color"]
	return {"yellow": "yellow", "violet": "violet", "red": "orange"}.get(c, "orange" if who == 1 else "turquoise")
