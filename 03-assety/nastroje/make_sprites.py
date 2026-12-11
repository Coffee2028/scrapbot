"""Vygeneruje pixel art pro prototyp SCRAPBOTu.

Použití:  python make_sprites.py ../../04-hra/assets/sprites
(ikona hry icon.png se uloží o dvě složky výš, tedy do 04-hra/)

Paleta podle ideového plánu: rezavě oranžová, ocelově šedá, tmavé pozadí
a neonově tyrkysová pro robota a důležité věci.
Každý obrázek je mřížka znaků, každý znak je jedna barva z palety PAL.
"""
import random
import sys
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)

PAL = {
    '.': (0, 0, 0, 0),
    'k': (20, 16, 24, 255),      # obrys
    'g': (59, 63, 74, 255),      # tmavá ocel
    'G': (107, 114, 128, 255),   # ocel
    'h': (166, 173, 184, 255),   # světlá ocel
    'w': (232, 237, 242, 255),   # bílá
    't': (25, 227, 209, 255),    # neonová tyrkysová
    'T': (15, 143, 134, 255),    # tmavá tyrkysová
    'o': (217, 98, 43, 255),     # rezavě oranžová
    'O': (138, 58, 28, 255),     # tmavá rez
    'y': (255, 197, 49, 255),    # výstražná žlutá
    'r': (224, 48, 58, 255),     # červená
    'b': (122, 84, 50, 255),     # dřevo
    'B': (74, 50, 30, 255),      # tmavé dřevo
    'c': (40, 43, 51, 255),      # beton
    'C': (50, 54, 63, 255),      # světlejší beton
    'p': (140, 92, 230, 255),    # fialová (EMP)
    'P': (90, 60, 170, 255),     # tmavě fialová (EMP)
    'e': (60, 200, 90, 255),     # zelená (čip)
    'E': (25, 110, 50, 255),     # tmavě zelená (čip)
}


def grid(name, rows):
    w = len(rows[0])
    for i, r in enumerate(rows):
        assert len(r) == w, f"{name}: řádek {i} má {len(r)} znaků, má mít {w}"
    img = Image.new('RGBA', (w, len(rows)))
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            img.putpixel((x, y), PAL[ch])
    if name:
        img.save(OUT / f"{name}.png")
    return img


# ---------- postavy ----------
PLAYER = [
    "................",
    ".......tt.......",
    ".......kk.......",
    "....kkkkkkkk....",
    "...khhhhhhhhk...",
    "...khkkkkkkhk...",
    "...khktkktkhk...",
    "...khkkkkkkhk...",
    "...khhhhhhhhk...",
    "....kkkkkkkk....",
    "...kTttttttTk...",
    "..kGkTttttTkGk..",
    "..kGkTtyytTkGk..",
    "....kTttttTk....",
    "....kGk..kGk....",
    "....kkk..kkk....",
]
grid('player', PLAYER)

DRONE = [
    "................",
    "..kkkkk..kkkkk..",
    "......kkkk......",
    ".......kk.......",
    "....kkkkkkkk....",
    "...kGGGGGGGGk...",
    "..kGhhhhhhhhGk..",
    "..kGhkkkkkkhGk..",
    "..kGhkoooOkhGk..",
    "..kGhkkkkkkhGk..",
    "..kGGGGGGGGGGk..",
    "...kGGGGGGGGk...",
    "....kkkkkkkk....",
    ".......kk.......",
    "......kyyk......",
    ".......yy.......",
]
grid('drone', DRONE)

TURRET = [
    "................",
    ".......kk.......",
    "......kGGk......",
    "......kGGk......",
    "....kkkGGkkk....",
    "...kOOOOOOOOk...",
    "...kOooooooOk...",
    "kGGkOoorrooOkGGk",
    "kGGkOoorrooOkGGk",
    "...kOooooooOk...",
    "...kOOOOOOOOk...",
    "....kkkGGkkk....",
    "......kGGk......",
    "......kGGk......",
    ".......kk.......",
    "................",
]
grid('turret', TURRET)

CART = [
    "................",
    "................",
    ".kkkkkkkkkkkkkk.",
    ".kgGgGgGgGgGgGk.",
    ".kkkkkkkkkkkkkk.",
    "..kOOOOOOOOOOk..",
    "..kOooooooooOk..",
    "..kOoyykkyyoOk..",
    "..kOooooooooOk..",
    "..kOOOOOOOOOOk..",
    ".kkkkkkkkkkkkkk.",
    ".kgGgGgGgGgGgGk.",
    ".kkkkkkkkkkkkkk.",
    "................",
    "................",
    "................",
]
grid('cart', CART)

# ---------- boss: vysokozdvižný vozík „Kladivo“ (32x32), kreslený tvary ----------
def boss_img(frame=0):
    img = Image.new('RGBA', (32, 32), PAL['.'])
    d = ImageDraw.Draw(img)
    k, o, O, G, g, h, y, r = (PAL[c] for c in 'koOGghyr')
    # stožár (dvě kolejnice) vzadu
    d.rectangle([7, 1, 9, 14], fill=g, outline=k)
    d.rectangle([22, 1, 24, 14], fill=g, outline=k)
    d.rectangle([7, 1, 24, 3], fill=G, outline=k)
    # klec kabiny
    d.rectangle([9, 5, 22, 14], fill=(30, 30, 38, 255), outline=k)
    for x in (12, 15, 18):
        d.line([x, 5, x, 14], fill=G)
    # naštvané oči v kabině
    d.rectangle([11, 9, 13, 10], fill=r)
    d.rectangle([18, 9, 20, 10], fill=r)
    # karoserie
    d.rectangle([4, 14, 27, 25], fill=o, outline=k)
    d.rectangle([5, 23, 26, 24], fill=O)
    # výstražný pruh
    for i, x in enumerate(range(6, 26, 4)):
        d.rectangle([x, 16, x + 1, 17], fill=y if i % 2 == 0 else k)
    d.rectangle([13, 19, 18, 21], fill=k)          # mřížka
    d.line([14, 20, 17, 20], fill=G)
    # kola
    for x in (3, 24):
        d.rectangle([x, 22, x + 4, 28], fill=k)
        d.rectangle([x + 1, 24, x + 3, 26], fill=g)
        if frame == 1:                     # otočené kolo: paprsek
            d.line([x + 1, 25, x + 3, 25], fill=k)
    # vidle (ve druhém snímku o pixel výš, jako by se třásly)
    lift = 1 if frame == 1 else 0
    d.rectangle([9, 26 - lift, 11, 31 - lift], fill=h, outline=k)
    d.rectangle([20, 26 - lift, 22, 31 - lift], fill=h, outline=k)
    return img


boss_img().save(OUT / 'boss_forklift.png')

# ---------- střely ----------
grid('bullet_player', [
    "..tt..",
    ".twwt.",
    "twwwwt",
    "twwwwt",
    ".twwt.",
    "..tt..",
])
grid('bullet_enemy', [
    "..oo..",
    ".oyyo.",
    "oyyyyo",
    "oyyyyo",
    ".oyyo.",
    "..oo..",
])

# ---------- dlaždice ----------
def floor():
    rnd = random.Random(7)
    img = Image.new('RGBA', (16, 16), PAL['c'])
    for _ in range(18):
        img.putpixel((rnd.randrange(16), rnd.randrange(16)), PAL['C'])
    for _ in range(6):
        img.putpixel((rnd.randrange(16), rnd.randrange(16)), (34, 37, 44, 255))
    for i in range(16):  # jemné spáry, aby podlaha vypadala jako velké betonové desky
        img.putpixel((i, 15), (35, 38, 45, 255))
        img.putpixel((15, i), (35, 38, 45, 255))
    img.save(OUT / 'floor.png')


floor()

grid('wall', [
    "kkkkkkkkkkkkkkkk",
    "kGGGGGGGGGGGGGGk",
    "kGhGGGGGGGGGGhGk",
    "kGGGGGGGGGGGGGGk",
    "kGGGGGGGGGGGGGGk",
    "kGGGGGGGGGGGGGGk",
    "kgggggggggggggGk",
    "kkkkkkkkkkkkkkkk",
    "kGGGGGGkGGGGGGGk",
    "kGhGGGGkGGGGGhGk",
    "kGGGGGGkGGGGGGGk",
    "kGGGGGGkGGGGGGGk",
    "kGGGGGGkGGGGGGGk",
    "kgggggGkgggggggk",
    "kgggggGkgggggggk",
    "kkkkkkkkkkkkkkkk",
])

grid('crate', [
    "kkkkkkkkkkkkkkkk",
    "kbbbbbbbbbbbbbbk",
    "kbBkkkkkkkkkkBbk",
    "kbkbbbbbbbbbbkbk",
    "kbkBbbbbbbbbBkbk",
    "kbkbBbbbbbbBbkbk",
    "kbkbbBbbbbBbbkbk",
    "kbkbbbBbbBbbbkbk",
    "kbkbbbbBBbbbbkbk",
    "kbkbbbBbbBbbbkbk",
    "kbkbbBbbbbBbbkbk",
    "kbkbBbbbbbbBbkbk",
    "kbkBbbbbbbbbBkbk",
    "kbBkkkkkkkkkkBbk",
    "kbbbbbbbbbbbbbbk",
    "kkkkkkkkkkkkkkkk",
])
# naštípnutá bedna (po prvním zásahu): prasklina a uštípnutý roh
grid('crate_cracked', [
    "..kkkkkkkkkkkkkk",
    ".kkbbbbbbbkbbbbk",
    "kkBkkkkkkkkkkBbk",
    "kbkbbbbbbkbbbkbk",
    "kbkBbbbbbbkbBkbk",
    "kbkbBbbbbkbBbkbk",
    "kbkbbBbbbkBbbkbk",
    "kbkbbbBbkbBbbkbk",
    "kbkbbbbkBbbbbkbk",
    "kbkbbbkbbBbbbkbk",
    "kbkbbBbkbbBbbkbk",
    "kbkbkbbbkbbBbkbk",
    "kbkBbbbbbkbbBkbk",
    "kbBkkkkkkkkkkBbk",
    "kbbbbkbbbbbbbbbk",
    "kkkkkkkkkkkkkkkk",
])

# dveře jsou nakreslené pro HORNÍ stěnu; pro ostatní strany je hra otočí
grid('door_closed', [
    "kkkkkkkkkkkkkkkk",
    "kykkykkykkykkyyk",
    "kkykkykkykkykkyk",
    "kGGGGGGGGGGGGGGk",
    "kghhhhhhhhhhhhgk",
    "kGGGGGGGGGGGGGGk",
    "kghhhhhhhhhhhhgk",
    "kGGGGGGGGGGGGGGk",
    "kghhhhhhhhhhhhgk",
    "kGGGGGGGGGGGGGGk",
    "kghhhhhhhhhhhhgk",
    "kGGGGGGrrGGGGGGk",
    "kghhhhhrrhhhhhgk",
    "kGGGGGGGGGGGGGGk",
    "kgggggggggggggGk",
    "kkkkkkkkkkkkkkkk",
])
grid('door_open', [
    "kkkkkkkkkkkkkkkk",
    "kykkykkykkykkyyk",
    "kkykkykkykkykkyk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk.....tt.....kk",
    "kk.....tt.....kk",
])

grid('pedestal', [
    "................",
    "................",
    "................",
    "................",
    "................",
    "................",
    "................",
    "...kkkkkkkkkk...",
    "...khhhhhhhhk...",
    "...kGGGGGGGGk...",
    "....kGGGGGGk....",
    "....kgGGGGgk....",
    "....kgGGGGgk....",
    "...kGGGGGGGGk...",
    "...kggggggggk...",
    "...kkkkkkkkkk...",
])

grid('hatch', [  # šipka dolů: cesta do dalšího patra
    "kkkkkkkkkkkkkkkk",
    "kyykkyykkyykkyyk",
    "kykkkkkkkkkkkkyk",
    "kkkgggggggggkkkk",
    "kykgGGGGGGGGgkyk",
    "kykgGGGttGGGgkyk",
    "kkkgGGGttGGGgkkk",
    "kykgGGGttGGGgkyk",
    "kykgGGGttGGGgkyk",
    "kkkgGtttttttgkkk",
    "kykgGGttttGGgkyk",
    "kykgGGGttGGGgkyk",
    "kkkgggggggggkkkk",
    "kykkkkkkkkkkkkyk",
    "kyykkyykkyykkyyk",
    "kkkkkkkkkkkkkkkk",
])

# ---------- věci na zemi ----------
grid('pickup_battery', [
    "...kkkk...",
    "...khhk...",
    ".kkkkkkkk.",
    ".kTttttTk.",
    ".kTtwwtTk.",
    ".kTttttTk.",
    ".kTtwwtTk.",
    ".kTttttTk.",
    ".kTttttTk.",
    ".kTTTTTTk.",
    ".kkkkkkkk.",
    "..........",
])
grid('pickup_screw', [
    "..kkkk..",
    ".khhhhk.",
    "khGkkGhk",
    "khkGGkhk",
    "khkGGkhk",
    "khGkkGhk",
    ".khhhhk.",
    "..kkkk..",
])
grid('pickup_emp', [
    "...kkkk...",
    "..kPPPPk..",
    ".kPppypPk.",
    "kPppyyppPk",
    "kPpyyyypPk",
    "kPppyyppPk",
    "kPppypppPk",
    ".kPpypPPk.",
    "..kPPPPk..",
    "...kkkk...",
])

# ---------- předměty (16x16) ----------
grid('item_fan', [
    "................",
    "....kkkkkkkk....",
    "...kGGGGGGGGk...",
    "..kGkkhhhkkkGk..",
    ".kGkhhhkkkkkkGk.",
    ".kGkkhhkkkhhkGk.",
    ".kGkkkhttkhhkGk.",
    ".kGkkkttttkkkGk.",
    ".kGkkkttttkkkGk.",
    ".kGkhhkttkkkkGk.",
    ".kGhhkkkkhhkkGk.",
    ".kGkkkkkkhhhkGk.",
    "..kGkkkkkkhhGk..",
    "...kGGGGGGGGk...",
    "....kkkkkkkk....",
    "................",
])
grid('item_coil', [
    "................",
    "...kkk....kkk...",
    "...krk....kGk...",
    "...krk....kGk...",
    "..kkkkkkkkkkkk..",
    "..koooooooooOk..",
    "..kOOOOOOOOOOk..",
    "..koooooooooOk..",
    "..kOOOOOOOOOOk..",
    "..koooooooooOk..",
    "..kOOOOOOOOOOk..",
    "..koooooooooOk..",
    "..kkkkkkkkkkkk..",
    "...krk....kGk...",
    "...kkk....kkk...",
    "................",
])
grid('item_chip', [
    "................",
    "...h.h.h.h.h....",
    "...h.h.h.h.h....",
    "..kkkkkkkkkkk...",
    "hhkEEEEEEEEEkhh.",
    "..kEeeeeeeeEk...",
    "hhkEekkkkkeEkhh.",
    "..kEekrrrkeEk...",
    "hhkEekrrrkeEkhh.",
    "..kEekkkkkeEk...",
    "hhkEeeeeeeeEkhh.",
    "..kEEEEEEEEEk...",
    "..kkkkkkkkkkk...",
    "...h.h.h.h.h....",
    "...h.h.h.h.h....",
    "................",
])
grid('item_battery', [
    "................",
    "......kkkk......",
    "......khhk......",
    "...kkkkkkkkkk...",
    "...kTTTTTTTTk...",
    "...kTttttttTk...",
    "...kTttwwttTk...",
    "...kTttwwttTk...",
    "...kTwwwwwwTk...",
    "...kTwwwwwwTk...",
    "...kTttwwttTk...",
    "...kTttwwttTk...",
    "...kTttttttTk...",
    "...kTTTTTTTTk...",
    "...kkkkkkkkkk...",
    "................",
])
grid('item_relay', [
    "................",
    "..kkkkkkkkkkkk..",
    "..kGGGGGGGGGGk..",
    "..kGkkkkkkkkGk..",
    "..kGkkkkyykkGk..",
    "..kGkkkyykkkGk..",
    "..kGkkyykkkkGk..",
    "..kGkyyyyyykGk..",
    "..kGkkkkyykkGk..",
    "..kGkkkyykkkGk..",
    "..kGkkyykkkkGk..",
    "..kGkkkkkkkkGk..",
    "..kGGGGGGGGGGk..",
    "..kkkkkkkkkkkk..",
    "...kk......kk...",
    "................",
])

# ---------- HUD ----------
grid('hud_cell_full', [
    "..kkkk..",
    "kkkkkkkk",
    "kTttttTk",
    "kTtwwtTk",
    "kTttttTk",
    "kTtwwtTk",
    "kTttttTk",
    "kTTTTTTk",
    "kkkkkkkk",
    "........",
])
grid('hud_cell_empty', [
    "..kkkk..",
    "kkkkkkkk",
    "kgggggGk",
    "kg....Gk",
    "kg....Gk",
    "kg....Gk",
    "kg....Gk",
    "kGGGGGGk",
    "kkkkkkkk",
    "........",
])

# =====================================================================
# Verze 0.2 – přidáno na konec, aby se starší obrázky nezměnily.
# =====================================================================

def swap(rows, changes):
    """Kopie obrázku (seznamu řádků) s vyměněnými řádky {číslo_řádku: nový_řádek}."""
    out = list(rows)
    for i, r in changes.items():
        out[i] = r
    return out


def sheet(name, frames):
    """Animace: snímky vedle sebe v jednom obrázku. Godot ho rozdělí přes hframes."""
    imgs = [f if isinstance(f, Image.Image) else grid(None, f) for f in frames]
    w, h = imgs[0].size
    img = Image.new('RGBA', (w * len(imgs), h))
    for i, f in enumerate(imgs):
        img.paste(f, (i * w, 0))
    img.save(OUT / f"{name}.png")


# robot: 0–1 stojí (1 = mrknutí), 2–3 chůze (střídá nohy)
sheet('player_anim', [
    PLAYER,
    swap(PLAYER, {6: "...khkTkkTkhk..."}),
    swap(PLAYER, {14: "....kkk..kGk....", 15: ".........kkk...."}),
    swap(PLAYER, {14: "....kGk..kkk....", 15: "....kkk........."}),
])
# dron: točící se vrtule a blikající plamínek
sheet('drone_anim', [DRONE, swap(DRONE, {1: "....kkk..kkk....", 15: "................"})])
# vozík: posouvající se pásy
sheet('cart_anim', [CART, swap(CART, {3: ".kGgGgGgGgGgGgk.", 11: ".kGgGgGgGgGgGgk."})])
# věžička: 0 = klid, 1 = nabíjí výstřel (rozžhavené jádro)
sheet('turret_anim', [TURRET, swap(TURRET, {7: "kGGkOooyyooOkGGk", 8: "kGGkOooyyooOkGGk"})])
# boss Kladivo: točící se kola a třesoucí se vidle
sheet('boss_forklift_anim', [boss_img(0), boss_img(1)])

# ---------- nové předměty (16x16) ----------
grid('item_charger', [  # Rychlonabíječka
    "................",
    "....kk....kk....",
    "....kh....kh....",
    "....kh....kh....",
    "..kkkkkkkkkkkk..",
    "..kGGGGGGGGGGk..",
    "..kGkkkkkkkkGk..",
    "..kGkkkkppkkGk..",
    "..kGkkkppkkkGk..",
    "..kGkkppppkkGk..",
    "..kGkkkppkkkGk..",
    "..kGkkppkkkkGk..",
    "..kGkkkkkkkkGk..",
    "..kGGGGGGGGGGk..",
    "...kkkkkkkkkk...",
    "................",
])
grid('item_spring', [  # Pružinové nohy
    "................",
    "...kkkkkkkkkk...",
    "...khhhhhhhhk...",
    "...kkkkkkkkkk...",
    "....khhhhhhk....",
    "...khkkkkkkhk...",
    "....khhhhhhk....",
    "...khkkkkkkhk...",
    "....khhhhhhk....",
    "...khkkkkkkhk...",
    "....khhhhhhk....",
    "...kkkkkkkkkk...",
    "...koooooooOk...",
    "...kOOOOOOOOk...",
    "...kkkkkkkkkk...",
    "................",
])
grid('item_lens', [  # Optická čočka
    "................",
    ".....kkkkkk.....",
    "...kkGGGGGGkk...",
    "..kGGkkkkkkGGk..",
    "..kGk" + "TTttww" + "kGk..",
    ".kGk" + "Tttttwwt" + "kGk.",
    ".kGk" + "Ttttttwt" + "kGk.",
    ".kGk" + "TTtttttt" + "kGk.",
    ".kGk" + "TTTttttt" + "kGk.",
    "..kGk" + "TTTTtt" + "kGk..",
    "..kGGkkkkkkGGk..",
    "...kkGGGGGGkk...",
    ".....kkkkkkkGGk.",
    "...........kGGk.",
    "............kGGk",
    ".............kk.",
])
grid('item_splitter', [  # Rozbočovač
    "................",
    "..kkk.kkkk.kkk..",
    "..ktk.kttk.ktk..",
    "..kGk.kGGk.kGk..",
    "..kGk.kGGk.kGk..",
    ".kkkkkkkkkkkkkk.",
    ".kGGGGGGGGGGGGk.",
    ".kGhhhhhhhhhhGk.",
    ".kGGGGGGGGGGGGk.",
    ".kGkkkkkkkkkkGk.",
    ".kGkttkttkttkGk.",
    ".kGkkkkkkkkkkGk.",
    ".kGGGGGGGGGGGGk.",
    ".kgggggggggggGk.",
    ".kkkkkkkkkkkkkk.",
    "................",
])
grid('item_magnet', [  # Magnet na šrouby
    "................",
    "....kkkkkkkk....",
    "...krrrrrrrrk...",
    "..krrrrrrrrrrk..",
    ".krrrkkkkkkrrrk.",
    ".krrk......krrk.",
    ".krrk......krrk.",
    ".krrk......krrk.",
    ".krrk......krrk.",
    ".krrk......krrk.",
    ".kkkk......kkkk.",
    ".khhk......khhk.",
    ".khhk......khhk.",
    ".khhk......khhk.",
    ".kkkk......kkkk.",
    "................",
])
grid('item_armor', [  # Reaktivní pancíř
    "................",
    "..kkkkkkkkkkkk..",
    "..khhhhhhhhhhk..",
    "..khGGGGGGGGhk..",
    "..khGGGttGGGhk..",
    "..khGGttttGGhk..",
    "..khGttwwttGhk..",
    "..khGGttttGGhk..",
    "...khGGttGGhk...",
    "...khGGGGGGhk...",
    "....khGGGGhk....",
    ".....khGGhk.....",
    "......khhk......",
    ".......kk.......",
    "................",
    "................",
])

# =====================================================================
# Verze 0.4 – každé patro má vlastní vzhled, 6 nových nepřátel, 3 noví bossové.
# Přidáno na konec, aby se starší obrázky nezměnily.
# =====================================================================
PAL.update({
    'm': (232, 72, 160, 255),    # růžová barva (lakovna)
    'M': (140, 36, 100, 255),    # tmavě růžová
    'l': (168, 222, 64, 255),    # limetková barva (lakovna)
    'L': (88, 130, 32, 255),     # tmavě limetková
    'f': (255, 160, 48, 255),    # žhavý kov (slévárna)
    'F': (190, 48, 22, 255),     # tmavě rudý kov
    'u': (70, 130, 240, 255),    # modrá (jádro)
    'U': (32, 52, 128, 255),     # tmavě modrá
})


def recolor(rows, changes):
    """Obrázek z mřížky, ve kterém se vymění barvy: {'G': (r, g, b, a), …}."""
    img = grid(None, rows)
    old = {PAL[k]: v for k, v in changes.items()}
    for y in range(img.height):
        for x in range(img.width):
            img.putpixel((x, y), old.get(img.getpixel((x, y)), img.getpixel((x, y))))
    return img


WALL = [
    "kkkkkkkkkkkkkkkk",
    "kGGGGGGGGGGGGGGk",
    "kGhGGGGGGGGGGhGk",
    "kGGGGGGGGGGGGGGk",
    "kGGGGGGGGGGGGGGk",
    "kGGGGGGGGGGGGGGk",
    "kgggggggggggggGk",
    "kkkkkkkkkkkkkkkk",
    "kGGGGGGkGGGGGGGk",
    "kGhGGGGkGGGGGhGk",
    "kGGGGGGkGGGGGGGk",
    "kGGGGGGkGGGGGGGk",
    "kGGGGGGkGGGGGGGk",
    "kgggggGkgggggggk",
    "kgggggGkgggggggk",
    "kkkkkkkkkkkkkkkk",
]


def themed_floor(name, base, light, dark, extra, count):
    """Podlaha jako jeden velký obrázek přes celou místnost (240x144), aby se vzor
    neopakoval: základní barva, světlé a tmavé tečky, spáry mezi deskami 16x16
    a `count` detailů patra na náhodných místech."""
    rnd = random.Random(name)
    W, H = 240, 144
    img = Image.new('RGBA', (W, H), base)
    for _ in range(W * H * 18 // 256):
        img.putpixel((rnd.randrange(W), rnd.randrange(H)), light)
    for _ in range(W * H * 6 // 256):
        img.putpixel((rnd.randrange(W), rnd.randrange(H)), dark)
    for x in range(W):
        for y in range(H):
            if x % 16 == 15 or y % 16 == 15:
                img.putpixel((x, y), dark)
    d = ImageDraw.Draw(img)
    for _ in range(count):
        extra(d, img, rnd.randrange(4, W - 20), rnd.randrange(4, H - 20), rnd)
    img.save(OUT / f"{name}.png")


# LAKOVNA: světlejší epoxidová podlaha s kapkami barvy, zelenošedé zdi s potůčky barvy
def _paint_drop(d, img, x, y, rnd):
    c1, c2 = rnd.choice([('m', 'M'), ('l', 'L')])
    img.putpixel((x, y), PAL[c1])
    img.putpixel((x + 1, y), PAL[c2])
    if rnd.random() < 0.4:
        img.putpixel((x, y + 1), PAL[c2])


themed_floor('floor_lakovna', (46, 54, 58, 255), (56, 66, 70, 255), (36, 42, 46, 255), _paint_drop, 26)
w = recolor(WALL, {'G': (84, 108, 100, 255), 'g': (54, 72, 66, 255), 'h': (140, 168, 156, 255)})
for y in range(1, 6):
    w.putpixel((4, y), PAL['m'] if y < 5 else PAL['M'])
for y in range(8, 11):
    w.putpixel((11, y), PAL['l'] if y < 10 else PAL['L'])
w.save(OUT / 'wall_lakovna.png')


# SLÉVÁRNA: tmavé železné desky s nýty a žhavými spárami, rezavé zdi
def _crack(d, img, x, y, rnd):
    length = rnd.randrange(5, 12)
    d.line([x, y, x + length, y], fill=(120, 40, 20, 255))
    d.line([x + 2, y, x + length - 2, y], fill=PAL['F'])
    img.putpixel((x + length // 2, y), PAL['f'])


themed_floor('floor_slevarna', (44, 32, 30, 255), (54, 40, 36, 255), (30, 22, 22, 255), _crack, 9)
img = Image.open(OUT / 'floor_slevarna.png')
for bx in range(0, 240, 16):                 # nýty v rozích každé desky
    for by in range(0, 144, 16):
        for x, y in ((2, 2), (12, 2), (2, 12), (12, 12)):
            img.putpixel((bx + x, by + y), (96, 70, 62, 255))
img.save(OUT / 'floor_slevarna.png')
w = recolor(WALL, {'G': (92, 62, 50, 255), 'g': (58, 38, 32, 255), 'h': (160, 98, 62, 255)})
for x in range(1, 15):
    w.putpixel((x, 6), PAL['F'] if x % 3 else PAL['f'])
w.save(OUT / 'wall_slevarna.png')


# JÁDRO: tmavě modrá podlaha s tyrkysovými spoji jako na plošném spoji, modré zdi se světýlky
def _trace(d, img, x, y, rnd):
    c = (20, 110, 120, 255)
    a, b = rnd.randrange(6, 16), rnd.randrange(4, 12)
    if rnd.random() < 0.5:
        d.line([x, y, x + a, y, x + a, y + b], fill=c)
        end = (x + a, y + b)
    else:
        d.line([x, y, x, y + b, x + a, y + b], fill=c)
        end = (x + a, y + b)
    img.putpixel((x, y), PAL['t'])
    img.putpixel(end, PAL['t'])


themed_floor('floor_jadro', (20, 24, 42, 255), (26, 32, 54, 255), (14, 16, 30, 255), _trace, 22)
w = recolor(WALL, {'G': (40, 50, 92, 255), 'g': (26, 32, 62, 255), 'h': (80, 110, 190, 255)})
for x in (3, 12):
    w.putpixel((x, 4), PAL['t'])
w.putpixel((10, 11), PAL['u'])
w.save(OUT / 'wall_jadro.png')


# ---------- ozdoby na podlaze (4 snímky 16x16 v jednom obrázku pro každé patro) ----------
def decor(name, painters):
    frames = []
    for paint in painters:
        img = Image.new('RGBA', (16, 16), PAL['.'])
        paint(ImageDraw.Draw(img))
        frames.append(img)
    sheet(name, frames)


a = lambda c, al: c[:3] + (al,)
decor('decor_sklad', [
    lambda d: d.ellipse([2, 5, 13, 11], fill=(16, 16, 20, 150)),                  # olejová skvrna
    lambda d: [d.rectangle([1, y, 14, y + 2], fill=PAL['B'], outline=PAL['k']) for y in (3, 7, 11)],  # paleta
    lambda d: (d.rectangle([3, 3, 12, 12], fill=(24, 26, 32, 255), outline=PAL['k']),
               [d.line([x, 4, x, 11], fill=PAL['g']) for x in (5, 8, 11)]),     # odtoková mřížka (dřív žlutý pruh – vypadal jako zrychlovač)
    lambda d: (d.rectangle([5, 7, 6, 8], fill=PAL['G']), d.rectangle([10, 4, 11, 5], fill=PAL['h']),
               d.rectangle([8, 11, 9, 12], fill=PAL['g'])),                       # šroubky
])
decor('decor_lakovna', [
    lambda d: (d.ellipse([2, 4, 12, 12], fill=a(PAL['m'], 200)), d.ellipse([11, 3, 14, 6], fill=a(PAL['m'], 200))),
    lambda d: (d.ellipse([3, 5, 13, 11], fill=a(PAL['l'], 190)), d.point([(2, 3), (14, 12)], fill=PAL['l'])),
    lambda d: (d.rectangle([5, 4, 10, 12], fill=PAL['G'], outline=PAL['k']), d.rectangle([6, 7, 9, 9], fill=PAL['m']),
               d.line([5, 4, 10, 4], fill=PAL['h'])),                             # plechovka
    lambda d: [d.rectangle([x, y, x + 1, y + 2], fill=a(PAL['M'], 170)) for x, y in ((3, 2), (6, 7), (9, 3), (12, 8))],
])
decor('decor_slevarna', [
    lambda d: (d.line([1, 9, 5, 7, 9, 10, 14, 6], fill=PAL['F'], width=2), d.line([5, 7, 9, 10], fill=PAL['f'])),
    lambda d: (d.ellipse([3, 6, 13, 13], fill=(70, 50, 46, 255), outline=PAL['k']), d.point([(6, 8), (9, 10)], fill=PAL['F'])),
    lambda d: (d.rectangle([2, 2, 13, 13], fill=(30, 22, 22, 255), outline=PAL['k']),
               [d.line([x, 3, x, 12], fill=(70, 50, 46, 255)) for x in (4, 7, 10)]),  # mříž
    lambda d: [d.polygon([(x, y + 3), (x + 2, y), (x + 6, y), (x + 4, y + 3)], fill=PAL['h'], outline=PAL['G'])
               for x, y in ((2, 4), (6, 9))],                                      # ingoty
])
decor('decor_jadro', [
    lambda d: (d.line([0, 8, 5, 8, 8, 5, 15, 5], fill=PAL['U'], width=2), d.line([0, 11, 15, 11], fill=PAL['k'], width=2)),
    lambda d: (d.rectangle([5, 5, 10, 10], fill=PAL['k']), d.rectangle([6, 6, 9, 9], fill=PAL['T']), d.point([(7, 7)], fill=PAL['t'])),
    lambda d: (d.rectangle([2, 4, 13, 11], fill=(16, 18, 32, 255), outline=PAL['U']),
               [d.line([3, y, 12, y], fill=PAL['U']) for y in (6, 8, 10)]),       # větrací mřížka
    lambda d: [d.point([(x, y)], fill=PAL['t'] if (x + y) % 3 else PAL['u']) for x, y in ((3, 3), (7, 6), (12, 4), (5, 12), (10, 11))],
])

# kaluž barvy od Stříkače (zpomalí robota)
img = Image.new('RGBA', (16, 16), PAL['.'])
d = ImageDraw.Draw(img)
d.ellipse([1, 3, 14, 13], fill=PAL['M'])
d.ellipse([2, 4, 12, 11], fill=PAL['m'])
d.ellipse([11, 1, 14, 4], fill=PAL['m'])
d.point([(5, 6), (6, 6)], fill=(255, 170, 220, 255))
img.save(OUT / 'paint_puddle.png')

grid('bullet_paint', [
    "..MM..",
    ".Mmmm.",
    "Mmwmmm",
    "Mmmmmm",
    ".MmmM.",
    "..MM..",
])
grid('bullet_fire', [
    "..FF..",
    ".FffF.",
    "Ffyyff",
    "Ffyyff",
    ".FffF.",
    "..FF..",
])

# ---------- noví nepřátelé (16x16, 2 snímky) ----------
SPRAYER = [  # Stříkač: robot s nádrží barvy na zádech a tryskou
    "................",
    "......kkkk......",
    ".....kmmmmk.....",
    ".....kMmmMk.....",
    "....kkkkkkkk....",
    "...khhhhhhhhk...",
    "...khkkkkkkhkkk.",
    "...khkmkkmkhkGGk",
    "...khkkkkkkhkkk.",
    "...khhhhhhhhk...",
    "....kGGGGGGk....",
    "....kGgGGgGk....",
    "....kGGGGGGk....",
    "....kgk..kgk....",
    "...kkkk..kkkk...",
    "................",
]
sheet('sprayer_anim', [SPRAYER, swap(SPRAYER, {7: "...khkmkkmkhkGGm", 13: "....kgk...kgk...", 14: "...kkkk...kkkk.."})])

BOMBER = [  # Sprejovka: plechovka barvy na nožičkách, která se rozběhne a bouchne
    "................",
    ".......kk.......",
    "......kGGk......",
    ".....kkkkkk.....",
    ".....khhhhk.....",
    ".....kmmmmk.....",
    ".....kmwmmk.....",
    ".....kkmmkk.....",
    ".....krkkrk.....",
    ".....kmmmmk.....",
    ".....kMMMMk.....",
    ".....khhhhk.....",
    ".....kkkkkk.....",
    "......k..k......",
    ".....kk..kk.....",
    "................",
]
sheet('bomber_anim', [BOMBER, swap(BOMBER, {1: ".......yy.......", 13: ".....k....k.....", 14: "....kk....kk...."})])

BLOB = [  # Tavenina: kapka roztaveného kovu se ztuhlou krustou
    "................",
    "................",
    "................",
    "......kkkk......",
    "....kkFffFkk....",
    "...kFfyyffFFk...",
    "..kFfywyfffFFk..",
    "..kFfyyfffkfFk..",
    "..kFffkffffFFk..",
    "..kFfffffffFFk..",
    "..kOFfffffFFOk..",
    "...kOFFFFFFOk...",
    "....kkOOOOkk....",
    "......kkkk......",
    "................",
    "................",
]
sheet('blob_anim', [BLOB, swap(BLOB, {3: "................", 4: ".....kkkkkk.....", 5: "...kkFfffFFkk...",
                                       12: "...kkOOOOOOkk...", 13: ".....kkkkkk....."})])

LADLE = [  # Licí robot: nese pánev s roztaveným kovem, kterou háže
    "................",
    "..kkkkkk........",
    ".kFffyfFk.......",
    ".kOFfffFk.......",
    "..kOOOOkk.......",
    "....kGGk........",
    ".....kGkkkkk....",
    ".....kkhhhhhk...",
    "......khkkkhk...",
    "......khkfkhk...",
    "......khhhhhk...",
    ".....kOOOOOOOk..",
    ".....kOoooooOk..",
    ".....kOOOOOOOk..",
    ".....kgk...kgk..",
    ".....kkk...kkk..",
]
sheet('ladle_anim', [LADLE, swap(LADLE, {2: ".kFfyyfFk.......", 9: "......khkykhk..."})])

SHIELD = [  # Štítový dron: modrý štít je vpravo, hra dron otáčí k robotovi
    "................",
    "..........kk....",
    ".........kuuk...",
    "....kkkkkkuUk...",
    "...kGGGGGkuUk...",
    "..kGhhhhhGkuUk..",
    "..kGhkkkhGkuUk..",
    "..kGhktkhGkuUk..",
    "..kGhkkkhGkuUk..",
    "..kGhhhhhGkuUk..",
    "...kGGGGGkuUk...",
    "....kkkkkkuUk...",
    ".........kuuk...",
    "..........kk....",
    "................",
    "................",
]
sheet('shield_anim', [SHIELD, swap(SHIELD, {7: "..kGhkTkhGkwUk.."})])

SPARK = [  # Jiskra: elektrická kulička, která se teleportuje
    "................",
    "........t.......",
    ".......t........",
    ".....kkkkk......",
    "....ktttttk.....",
    "...kttwwtttk..t.",
    "...ktwwwwttk.t..",
    "..tktwwwwttk....",
    "...ktttwtttk....",
    "...kTttttttk....",
    "....kTTtTTk.....",
    ".....kkkkk......",
    "......t.........",
    ".......t........",
    "................",
    "................",
]
sheet('spark_anim', [SPARK, swap(SPARK, {1: "......t.........", 2: ".......t........", 5: ".t.kttwwtttk....",
                                         6: "..tktwwwwttk....", 7: "...ktwwwwttkt...", 12: "........t.......",
                                         13: ".........t......"})])


# ---------- noví bossové (32x32, 2 snímky, kreslení tvary) ----------
def boss_painter(frame=0):
    """Lakýrník: lakovací robot s nádrží a stříkací pistolí."""
    img = Image.new('RGBA', (32, 32), PAL['.'])
    d = ImageDraw.Draw(img)
    k, m, M, G, g, h, l, y = (PAL[c] for c in 'kmMGghly')
    d.rectangle([5, 24, 26, 30], fill=g, outline=k)                 # podstava
    d.rectangle([8, 26, 23, 27], fill=y)
    d.rectangle([10, 12, 21, 24], fill=G, outline=k)                # trup
    d.rectangle([12, 15, 19, 18], fill=k)                           # oči
    d.rectangle([13, 16, 14, 17], fill=m)
    d.rectangle([17, 16, 18, 17], fill=m)
    d.ellipse([1, 8, 10, 22], fill=m, outline=k)                    # nádrž s barvou
    d.rectangle([3, 12, 8, 13], fill=M)
    d.line([4, 10, 5, 10], fill=(255, 170, 220, 255))
    arm = 1 if frame else 0                                         # rameno s pistolí se kývá
    d.line([21, 14, 27, 6 + arm], fill=h, width=3)
    d.line([21, 14, 27, 6 + arm], fill=k)
    d.rectangle([24, 2 + arm, 31, 8 + arm], fill=G, outline=k)
    d.rectangle([29, 4 + arm, 31, 6 + arm], fill=m if frame else M)
    d.point([(12, 21), (16, 22), (19, 20)], fill=l)                 # cákance barvy
    d.point([(14, 28), (20, 29)], fill=m)
    return img


def boss_furnace(frame=0):
    """Pec: chodící tavicí pec s rozžhavenou tlamou a komínem."""
    img = Image.new('RGBA', (32, 32), PAL['.'])
    d = ImageDraw.Draw(img)
    k, F, f, y, O, o, G, g = (PAL[c] for c in 'kFfyOoGg')
    d.rectangle([20, 0, 25, 8], fill=g, outline=k)                  # komín
    d.rectangle([3, 6, 28, 27], fill=O, outline=k)                  # tělo z cihel
    for yy in range(9, 26, 4):
        d.line([4, yy, 27, yy], fill=(100, 44, 22, 255))
        for xx in range(6 + (yy % 8), 27, 8):
            d.line([xx, yy - 3, xx, yy], fill=(100, 44, 22, 255))
    d.rectangle([2, 4, 29, 7], fill=G, outline=k)                   # železná obruba
    d.rectangle([8, 12, 23, 24], fill=k)                            # tlama
    d.rectangle([9, 13 + frame, 22, 23], fill=F)
    d.rectangle([11, 16 + frame, 20, 23], fill=f)
    d.rectangle([13, 19 + frame, 18, 23], fill=y)
    d.rectangle([10, 9, 12, 10], fill=y if frame else f)            # oči nad tlamou
    d.rectangle([19, 9, 21, 10], fill=y if frame else f)
    for x in (5, 22):                                               # nohy
        d.rectangle([x, 27, x + 4, 31], fill=g, outline=k)
    if frame:
        d.point([(22, 0), (24, 1)], fill=(90, 90, 100, 255))        # kouř
    return img


def boss_core(frame=0):
    """Jádro: umělá inteligence v kovové kouli s velkým okem a prstenci."""
    img = Image.new('RGBA', (32, 32), PAL['.'])
    d = ImageDraw.Draw(img)
    k, t, T, u, U, w, G, g = (PAL[c] for c in 'ktTuUwGg')
    d.ellipse([0, 11, 31, 20], outline=U, width=2)                  # prstenec
    d.ellipse([5, 5, 26, 26], fill=g, outline=k)                    # koule
    d.ellipse([7, 7, 24, 24], fill=G)
    d.arc([7, 7, 24, 24], 200, 290, fill=PAL['h'])
    d.ellipse([10, 10, 21, 21], fill=k)                             # oko
    d.ellipse([11, 11, 20, 20], fill=T)
    e = 2 if frame else 3
    d.ellipse([15 - e, 15 - e, 16 + e, 16 + e], fill=t)
    d.point([(14, 14)], fill=w)
    if frame:
        d.ellipse([0, 11, 31, 20], outline=u, width=1)
    for x, y in ((3, 4), (27, 26), (27, 5), (4, 27)):              # obíhající kousky
        d.point([(x, y), (x + 1, y)], fill=t if frame else u)
    return img


sheet('boss_painter_anim', [boss_painter(0), boss_painter(1)])
sheet('boss_furnace_anim', [boss_furnace(0), boss_furnace(1)])
sheet('boss_core_anim', [boss_core(0), boss_core(1)])

# ---------- verze 0.5: dveře do místnosti s bossem (červené pruhy a lebka) ----------
grid('door_boss_closed', [
    "kkkkkkkkkkkkkkkk",
    "krkkrkkrkkrkkrrk",
    "kkrkkrkkrkkrkkrk",
    "kOOOOOOOOOOOOOOk",
    "kOoooookkooooOOk",
    "kOooookhhkoooOOk",
    "kOoookhhhhkooOOk",
    "kOoookrhhrkooOOk",
    "kOoookhhhhkooOOk",
    "kOooooh..hooooOk".replace('.', 'k'),
    "kOoooookkooooOOk",
    "kOOOOOOOOOOOOOOk",
    "kOoooooooooooOOk",
    "kOOOOOOOOOOOOOOk",
    "kOOOOOOOOOOOOOOk",
    "kkkkkkkkkkkkkkkk",
])
grid('door_boss_open', [
    "kkkkkkkkkkkkkkkk",
    "krkkrkkrkkrkkrrk",
    "kkrkkrkkrkkrkkrk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk............kk",
    "kk.....rr.....kk",
    "kk.....rr.....kk",
])

# rám kolem dveří k bossovi: dva sloupy s červeno-černými výstražnými pruhy a lampou,
# uprostřed díra na dveře. Kreslený pro horní stěnu (48 × 16), hra ho otáčí stejně jako dveře.
def _boss_pillar():
    rows = []
    for y in range(16):
        r = ''
        for x in range(16):
            if x == 0 or x == 15 or y == 0 or y == 15:
                r += 'k'
            elif y <= 4 and 4 <= x <= 11:                       # lampa nahoře
                r += 'k' if y in (1, 4) or x in (4, 11) else ('w' if (x, y) == (6, 2) else 'r')
            elif x >= 13:                                       # hrana u dveří: ocel s nýty
                r += 'h' if y % 4 == 2 else 'G'
            else:                                               # šikmé pruhy
                r += 'r' if (x + y) % 6 < 3 else 'k'
        rows.append(r)
    return rows


_left = _boss_pillar()
_right = [r[::-1] for r in _left]
grid('door_boss_frame', [a + '.' * 16 + b for a, b in zip(_left, _right)])

# ---------- verze 0.5: nové předměty (kreslené čarami, 16 × 16) ----------
def item_icon(name, paint):
    img = Image.new('RGBA', (16, 16), PAL['.'])
    paint(ImageDraw.Draw(img))
    img.save(OUT / f"{name}.png")


# Vrtací hrot (průrazné střely): ocelový vrták se žlutou špičkou
item_icon('item_drill', lambda d: (
    d.polygon([(2, 8), (6, 4), (13, 7), (15, 8), (13, 9), (6, 12)], fill=PAL['G'], outline=PAL['k']),
    d.line([(6, 6), (12, 8)], fill=PAL['h']), d.line([(5, 9), (9, 7)], fill=PAL['g']), d.line([(8, 11), (12, 8)], fill=PAL['g']),
    d.point([(14, 8), (13, 8)], fill=PAL['y']), d.rectangle([0, 6, 2, 10], fill=PAL['O'], outline=PAL['k'])))
# Skákající jiskra (odražení k dalšímu nepříteli): klikatý blesk mezi dvěma body
item_icon('item_arc', lambda d: (
    d.ellipse([0, 10, 5, 15], fill=PAL['o'], outline=PAL['k']), d.ellipse([10, 0, 15, 5], fill=PAL['o'], outline=PAL['k']),
    d.line([(4, 11), (7, 7), (6, 6), (9, 4), (11, 4)], fill=PAL['k'], width=3),
    d.line([(4, 11), (7, 7), (6, 6), (9, 4), (11, 4)], fill=PAL['t'], width=1)))
# Gumové pouzdro (odraz od zdí): náboj v gumovém kroužku a šipka odrazu
item_icon('item_rubber', lambda d: (
    d.rectangle([0, 0, 1, 15], fill=PAL['G']), d.line([(1, 0), (1, 15)], fill=PAL['k']),
    d.line([(14, 2), (3, 8), (14, 14)], fill=PAL['y'], width=1),
    d.ellipse([7, 5, 15, 11], fill=PAL['l'], outline=PAL['k']), d.ellipse([9, 7, 13, 9], fill=PAL['t'])))
# Výbušné jádro (výbuch při zásahu): červená koule s doutnákem
item_icon('item_blast', lambda d: (
    d.ellipse([2, 4, 13, 15], fill=PAL['F'], outline=PAL['k']), d.ellipse([4, 6, 7, 9], fill=PAL['f']),
    d.rectangle([7, 2, 9, 4], fill=PAL['G'], outline=PAL['k']), d.line([(9, 2), (12, 0)], fill=PAL['h']),
    d.point([(13, 0), (12, 1), (14, 1)], fill=PAL['y'])))
# Zaměřovací brýle (kritické zásahy): brýle s červenými skly
item_icon('item_goggles', lambda d: (
    d.line([(0, 7), (15, 7)], fill=PAL['k'], width=2),
    d.ellipse([1, 4, 7, 11], fill=PAL['r'], outline=PAL['k']), d.ellipse([8, 4, 14, 11], fill=PAL['r'], outline=PAL['k']),
    d.point([(3, 6), (10, 6)], fill=PAL['w']), d.line([(6, 7), (9, 7)], fill=PAL['G'])))
# Zesilovač EMP (větší dosah, rychlejší nabíjení): fialová cívka s vlnami
item_icon('item_amp', lambda d: (
    d.arc([0, 0, 15, 15], 200, 340, fill=PAL['p']), d.arc([3, 3, 12, 12], 200, 340, fill=PAL['P']),
    d.rectangle([5, 7, 10, 14], fill=PAL['P'], outline=PAL['k']), d.line([(6, 9), (9, 9)], fill=PAL['p']),
    d.line([(6, 11), (9, 11)], fill=PAL['p']), d.point([(7, 6), (8, 6)], fill=PAL['w'])))

# ---------- verze 0.6: jáma v podlaze (2 snímky: s horní hranou a bez ní) ----------
# Snímek 0 se kreslí tam, kde nad jámou není další jáma: je vidět kus stěny jámy.
def _pit(with_lip):
    img = Image.new('RGBA', (16, 16), (6, 6, 10, 255))
    d = ImageDraw.Draw(img)
    if with_lip:
        d.rectangle([0, 0, 15, 0], fill=PAL['h'])                  # světlá hrana podlahy
        d.rectangle([0, 1, 15, 2], fill=PAL['G'])
        d.rectangle([0, 3, 15, 4], fill=PAL['g'])                  # stěna jámy mizí do tmy
        d.rectangle([0, 5, 15, 6], fill=(30, 32, 40, 255))
        for x in range(1, 16, 4):
            d.point([(x, 1)], fill=PAL['y'])                       # výstražné tečky na hraně
    for x, y in ((3, 10), (11, 13), (7, 15)):
        d.point([(x, y)], fill=(16, 16, 24, 255))                  # trocha hloubky
    return img


sheet('pit', [_pit(True), _pit(False)])

# Raketové boty: ocelová bota s tyrkysovým pruhem a plamenem z trysky
item_icon('item_boots', lambda d: (
    d.polygon([(4, 1), (9, 1), (9, 8), (13, 9), (14, 11), (14, 12), (3, 12), (3, 8)], fill=PAL['G'], outline=PAL['k']),
    d.line([(5, 3), (8, 3)], fill=PAL['h']), d.line([(4, 7), (8, 7)], fill=PAL['t']),
    d.rectangle([5, 12, 8, 13], fill=PAL['g'], outline=PAL['k']),
    d.polygon([(5, 14), (8, 14), (7, 15), (6, 15)], fill=PAL['f']), d.point([(6, 14), (7, 14)], fill=PAL['y'])))

# ---------- verze 0.7: nástrahy v místnostech ----------
def _img(paint, size=(16, 16)):
    img = Image.new('RGBA', size, PAL['.'])
    paint(ImageDraw.Draw(img))
    return img


# výbušný sud: červený, se žlutým pruhem a výstražným trojúhelníkem
_img(lambda d: (
    d.rectangle([3, 1, 12, 15], fill=PAL['r'], outline=PAL['k']),
    d.line([(4, 2), (4, 14)], fill=(250, 110, 110, 255)), d.line([(11, 2), (11, 14)], fill=(150, 26, 34, 255)),
    d.rectangle([3, 4, 12, 4], fill=PAL['k']), d.rectangle([3, 12, 12, 12], fill=PAL['k']),
    d.polygon([(7, 6), (10, 10), (5, 10)], fill=PAL['y'], outline=PAL['k']), d.point([(7, 8)], fill=PAL['k']),
)).save(OUT / 'barrel.png')
# ocelová bedna: jen EMP ji otevře (nýty, žluto-černý pruh, zámek)
_img(lambda d: (
    d.rectangle([1, 1, 14, 14], fill=PAL['G'], outline=PAL['k']),
    d.rectangle([2, 2, 13, 3], fill=PAL['h']), d.rectangle([2, 12, 13, 13], fill=PAL['g']),
    [d.line([(x, 6), (x + 2, 9)], fill=PAL['y'] if (x // 3) % 2 == 0 else PAL['k'], width=2) for x in range(2, 13, 3)],
    d.rectangle([6, 9, 9, 12], fill=PAL['p'], outline=PAL['k']), d.point([(7, 10)], fill=PAL['w']),
    d.point([(3, 4), (12, 4), (3, 11), (12, 11)], fill=PAL['w']),
)).save(OUT / 'crate_steel.png')


def _spike(state):
    def paint(d):
        d.rectangle([1, 1, 14, 14], fill=(40, 42, 50, 255), outline=PAL['k'])
        for x, y in ((4, 4), (10, 4), (7, 8), (4, 11), (10, 11)):
            if state == 0:
                d.point([(x, y)], fill=PAL['k'])
            elif state == 1:
                d.rectangle([x - 1, y - 1, x, y], fill=PAL['r'])          # bliká: hroty se chystají
            else:
                d.polygon([(x - 2, y + 1), (x, y - 4), (x + 1, y + 1)], fill=PAL['h'], outline=PAL['k'])
    return _img(paint)


sheet('spikes', [_spike(0), _spike(1), _spike(2)])
# olejová skvrna: tmavá, lesklá (zpomalí robota)
_img(lambda d: (
    d.ellipse([0, 2, 15, 14], fill=(18, 14, 12, 235)), d.ellipse([9, 0, 15, 6], fill=(18, 14, 12, 235)),
    d.arc([3, 4, 11, 10], 200, 290, fill=(120, 110, 140, 255)), d.point([(10, 3)], fill=(150, 140, 170, 255)),
)).save(OUT / 'oil.png')


# jezírko kyseliny: zelené, s bublinkami (2 snímky)
def _acid(f):
    def paint(d):
        d.ellipse([0, 1, 15, 15], fill=PAL['L'], outline=(40, 70, 16, 255))
        d.ellipse([2, 3, 13, 13], fill=PAL['l'])
        for x, y in (((5, 6), (10, 9)) if f == 0 else ((8, 5), (5, 10), (11, 7))):
            d.ellipse([x - 1, y - 1, x + 1, y + 1], outline=(230, 255, 150, 255))
    return _img(paint)


sheet('acid', [_acid(0), _acid(1)])


# zrychlovací plošina: tmavá deska, žlutý blesk, tyrkysové šipky (2 snímky: svítí / nesvítí)
def _pad(f):
    def paint(d):
        d.rectangle([1, 1, 14, 14], fill=(30, 34, 44, 255), outline=PAL['T'] if f == 0 else PAL['t'])
        d.polygon([(9, 2), (4, 9), (8, 9), (6, 14), (12, 6), (8, 6)], fill=PAL['y'] if f else (190, 150, 40, 255), outline=PAL['k'])
        for y in (3, 12):
            d.point([(2, y), (13, y)], fill=PAL['t'])
    return _img(paint)


sheet('speed_pad', [_pad(0), _pad(1)])

# ---------- verze 0.7: tlačítka menu jako nýtované plechy řídicí desky ----------
# 3 snímky: normální, vybrané (tyrkysově svítí), zmáčknuté (zamáčknuté o 2 px dolů)
def _plate(o, H, f, r, s):
    side = o + H + f * 12 + s + o
    rivets = o + H + r + f * 10 + r + s + o
    return (['.' + o * 14 + '.', o + H * 14 + o, rivets] + [side] * 9
            + [rivets, o + s * 14 + o, '.' + 'k' * 14 + '.', '.' + 'k' * 14 + '.'])


_lit = _plate('t', 't', 'T', 'w', 'k')
sheet('ui_button', [_plate('k', 'G', 'g', 'h', 'c'), _lit, ['.' * 16] * 2 + _lit[:14]])

# ---------- verze 0.8: zbraně a stavy ----------
ICE = (130, 200, 255, 255)
ICE_D = (60, 120, 200, 255)
ACID = (150, 230, 60, 255)
# Paprskomet: hlaveň s tyrkysovou koulí energie
item_icon('item_beam', lambda d: (
    d.rectangle([1, 6, 8, 10], fill=PAL['G'], outline=PAL['k']), d.line([(2, 7), (7, 7)], fill=PAL['h']),
    d.ellipse([8, 3, 15, 12], fill=PAL['T'], outline=PAL['k']), d.ellipse([10, 5, 13, 9], fill=PAL['t']),
    d.point([(11, 6)], fill=PAL['w'])))
# Laser: malý vysílač a tenký červený paprsek
item_icon('item_laser', lambda d: (
    d.rectangle([1, 5, 6, 11], fill=PAL['g'], outline=PAL['k']), d.rectangle([2, 7, 4, 9], fill=PAL['r']),
    d.line([(7, 8), (15, 8)], fill=PAL['r']), d.line([(7, 7), (15, 7)], fill=(255, 150, 150, 255)),
    d.point([(15, 6), (15, 9)], fill=PAL['w'])))


def _saw(d, ox, oy, r, frame):
    import math
    d.ellipse([ox - r, oy - r, ox + r, oy + r], fill=PAL['G'], outline=PAL['k'])
    for i in range(8):
        a = (i + frame * 0.5) * math.pi / 4
        x, y = ox + math.cos(a) * (r + 1), oy + math.sin(a) * (r + 1)
        d.point([(round(x), round(y))], fill=PAL['h'])
    d.ellipse([ox - r + 2, oy - r + 2, ox + r - 2, oy + r - 2], outline=PAL['g'])
    d.rectangle([ox - 1, oy - 1, ox, oy], fill=PAL['k'])


# Kotoučová pila (bumerang)
item_icon('item_saw', lambda d: (_saw(d, 8, 8, 6, 0), d.point([(5, 5)], fill=PAL['w'])))
# Plamenomet: tryska a plamen
item_icon('item_flame', lambda d: (
    d.rectangle([1, 7, 6, 11], fill=PAL['G'], outline=PAL['k']), d.rectangle([6, 8, 8, 10], fill=PAL['g'], outline=PAL['k']),
    d.polygon([(9, 9), (13, 4), (15, 8), (13, 13)], fill=PAL['o'], outline=PAL['O']),
    d.polygon([(10, 9), (13, 6), (13, 11)], fill=PAL['y'])))
# Rozžhavená tryska (zapaluje): žhavý plamínek
item_icon('item_burn', lambda d: (
    d.polygon([(8, 1), (13, 8), (12, 13), (8, 15), (4, 13), (3, 8), (6, 6)], fill=PAL['r'], outline=PAL['k']),
    d.polygon([(8, 6), (11, 10), (8, 14), (5, 11)], fill=PAL['o']), d.polygon([(8, 9), (9, 12), (7, 12)], fill=PAL['y'])))
# Chladicí kapalina (zpomaluje, mrazí): modrý kanystr s vločkou
item_icon('item_freeze', lambda d: (
    d.rectangle([3, 3, 12, 15], fill=ICE_D, outline=PAL['k']), d.rectangle([6, 1, 9, 3], fill=PAL['G'], outline=PAL['k']),
    d.line([(7, 6), (7, 12)], fill=ICE), d.line([(4, 9), (10, 9)], fill=ICE),
    d.line([(5, 7), (9, 11)], fill=PAL['w']), d.line([(9, 7), (5, 11)], fill=PAL['w'])))
# Teslova cívka (výboj přeskočí): cívka a žlutý blesk
item_icon('item_shock', lambda d: (
    d.rectangle([4, 9, 11, 15], fill=PAL['O'], outline=PAL['k']),
    [d.line([(4, y), (11, y)], fill=PAL['o']) for y in (10, 12, 14)],
    d.ellipse([5, 5, 10, 9], fill=PAL['G'], outline=PAL['k']),
    d.line([(8, 4), (5, 2), (9, 1), (13, 0)], fill=PAL['y']), d.line([(4, 6), (1, 4)], fill=PAL['y'])))
# Kyselý zásobník (rozežírá): zelená baňka s kapkami
item_icon('item_corrode', lambda d: (
    d.polygon([(6, 1), (9, 1), (9, 5), (13, 13), (12, 15), (3, 15), (2, 13), (6, 5)], fill=PAL['g'], outline=PAL['k']),
    d.polygon([(4, 10), (11, 10), (12, 13), (11, 14), (4, 14), (3, 13)], fill=ACID),
    d.point([(6, 12), (9, 11)], fill=PAL['w']), d.point([(13, 4), (14, 7)], fill=ACID)))
# Kondenzátor (rychlejší nabíjení paprsku)
item_icon('item_capacitor', lambda d: (
    d.rectangle([4, 2, 11, 12], fill=PAL['G'], outline=PAL['k']), d.rectangle([4, 4, 11, 6], fill=PAL['T']),
    d.line([(5, 3), (10, 3)], fill=PAL['h']), d.line([(6, 13), (6, 15)], fill=PAL['h']), d.line([(9, 13), (9, 15)], fill=PAL['h']),
    d.line([(6, 9), (8, 9)], fill=PAL['y']), d.line([(7, 8), (7, 10)], fill=PAL['y'])))
# Hranol (paprsek se rozdělí na 3)
item_icon('item_prism', lambda d: (
    d.line([(0, 9), (5, 9)], fill=PAL['w']),
    d.polygon([(8, 3), (12, 13), (4, 13)], fill=(170, 220, 240, 255), outline=PAL['k']), d.line([(8, 5), (6, 11)], fill=PAL['w']),
    d.line([(11, 8), (15, 5)], fill=PAL['r']), d.line([(11, 10), (15, 10)], fill=PAL['t']), d.line([(11, 12), (15, 15)], fill=PAL['y'])))


# pila v letu (12 × 12, 2 snímky – zuby se točí)
def _saw_frame(f):
    img = Image.new('RGBA', (12, 12), PAL['.'])
    _saw(ImageDraw.Draw(img), 6, 6, 4, f)
    return img


sheet('saw', [_saw_frame(0), _saw_frame(1)])
# plamínek plamenometu (8 × 8, bílo-žlutý; barvu a velikost mění hra)
_fl = Image.new('RGBA', (8, 8), PAL['.'])
_d = ImageDraw.Draw(_fl)
_d.ellipse([0, 0, 7, 7], fill=(255, 150, 60, 200))
_d.ellipse([2, 2, 5, 5], fill=(255, 240, 170, 255))
_fl.save(OUT / 'flame.png')

# ---------- verze 0.9: noví nepřátelé ----------
def _frame(paint, size=(16, 16)):
    img = Image.new('RGBA', size, PAL['.'])
    paint(ImageDraw.Draw(img))
    return img


# Endoskelet: holá kovová kostra s červenýma očima (2 snímky chůze + hromádka dílů)
def _endo(step):
    def paint(d):
        d.rectangle([5, 1, 10, 5], fill=PAL['h'], outline=PAL['k'])          # lebka
        d.point([(6, 3), (9, 3)], fill=PAL['r'])
        d.line([(7, 5), (7, 6)], fill=PAL['k']); d.line([(8, 5), (8, 6)], fill=PAL['k'])  # zuby
        d.line([(8, 6), (8, 11)], fill=PAL['G'])                                # páteř
        for y in (7, 9):
            d.line([(5, y), (11, y)], fill=PAL['h'])                             # žebra
        d.line([(4, 7), (3, 10 + step)], fill=PAL['G']); d.line([(12, 7), (13, 10 - step)], fill=PAL['G'])  # ruce
        d.line([(6, 11), (10, 11)], fill=PAL['G'])                              # pánev
        d.line([(6, 12), (5 - step, 15)], fill=PAL['h']); d.line([(10, 12), (11 + step, 15)], fill=PAL['h'])  # nohy
    return _frame(paint)


def _pile(d):
    d.rectangle([5, 10, 10, 14], fill=PAL['h'], outline=PAL['k'])               # lebka na zemi
    d.point([(6, 12)], fill=(120, 30, 34, 255)); d.point([(9, 12)], fill=(120, 30, 34, 255))
    d.line([(1, 15), (6, 13)], fill=PAL['G']); d.line([(10, 15), (15, 12)], fill=PAL['G'])
    d.line([(2, 12), (4, 14)], fill=PAL['h']); d.line([(11, 14), (14, 15)], fill=PAL['h'])


sheet('endo', [_endo(0), _endo(1), _frame(_pile)])


# Kladecí krab: plochý krunýř, klepeta, nožičky (2 snímky), červená lampa
def _crab(step):
    def paint(d):
        d.ellipse([3, 5, 12, 12], fill=PAL['O'], outline=PAL['k'])
        d.line([(5, 7), (10, 7)], fill=PAL['o'])
        d.point([(7, 9), (8, 9)], fill=PAL['r'])
        d.rectangle([0, 4, 2, 7], fill=PAL['o'], outline=PAL['k']); d.rectangle([13, 4, 15, 7], fill=PAL['o'], outline=PAL['k'])
        for x in (4, 7, 10):
            d.line([(x, 12), (x - 1 + 2 * step, 15)], fill=PAL['k'])
    return _frame(paint)


sheet('crab', [_crab(0), _crab(1)])


# Magnetický dron: podkova magnetu, kolem pulzující fialové pole (2 snímky)
def _magnet(f):
    def paint(d):
        if f:
            d.ellipse([0, 0, 15, 15], outline=PAL['P'])
        d.arc([3, 3, 12, 12], 0, 180, fill=PAL['k'], width=4)
        d.arc([4, 4, 11, 11], 0, 180, fill=PAL['p'], width=2)
        d.rectangle([3, 4, 5, 8], fill=PAL['r'], outline=PAL['k']); d.rectangle([10, 4, 12, 8], fill=PAL['h'], outline=PAL['k'])
        d.point([(7, 6), (8, 6)], fill=PAL['t'])
    return _frame(paint)


sheet('magnet_drone', [_magnet(0), _magnet(1)])


# Svářeč: robot s kuklou a hořákem (2 snímky: hořák zhasnutý / plamínek)
def _welder(f):
    def paint(d):
        d.rectangle([4, 6, 11, 14], fill=PAL['g'], outline=PAL['k'])           # tělo
        d.rectangle([4, 1, 11, 6], fill=PAL['O'], outline=PAL['k'])            # kukla
        d.rectangle([5, 3, 10, 4], fill=PAL['k']); d.line([(6, 3), (9, 3)], fill=PAL['t'] if f else PAL['T'])
        d.line([(11, 9), (14, 9)], fill=PAL['G'])                              # hořák
        if f:
            d.point([(15, 9)], fill=PAL['w']); d.point([(15, 8), (15, 10)], fill=PAL['y'])
        d.line([(5, 15), (6, 15)], fill=PAL['k']); d.line([(9, 15), (10, 15)], fill=PAL['k'])
    return _frame(paint)


sheet('welder', [_welder(0), _welder(1)])


# hořící podlaha po Svářeči (2 snímky)
def _fire(f):
    def paint(d):
        d.ellipse([0, 4, 15, 15], fill=(90, 30, 10, 200))
        for x, h in ((3, 5), (7, 8), (11, 6)) if f == 0 else ((4, 7), (8, 5), (12, 8)):
            d.polygon([(x - 2, 13), (x, 13 - h), (x + 2, 13)], fill=PAL['o'])
            d.polygon([(x - 1, 13), (x, 15 - h), (x + 1, 13)], fill=PAL['y'])
    return _frame(paint)


sheet('fire_floor', [_fire(0), _fire(1)])

# ---------- verze 0.9: tajné místnosti a tajné předměty ----------
# prasklina přes zeď (kreslí se navrch zdi tajných dveří)
_cr = Image.new('RGBA', (16, 16), PAL['.'])
_d = ImageDraw.Draw(_cr)
_d.line([(8, 0), (7, 4), (9, 7), (6, 10), (8, 15)], fill=(10, 8, 12, 255))
_d.line([(9, 7), (13, 9)], fill=(10, 8, 12, 255)); _d.line([(7, 4), (3, 3)], fill=(10, 8, 12, 255))
_d.point([(10, 3), (4, 12), (12, 13)], fill=(10, 8, 12, 200))
_d.point([(9, 1), (8, 5), (10, 8), (7, 11)], fill=(255, 255, 255, 70))
_cr.save(OUT / 'wall_crack.png')
GOLD = (255, 214, 64, 255)
GOLD_D = (170, 120, 20, 255)
# Záložní jádro (jednou zachrání): tyrkysové srdce v ocelovém rámu
item_icon('item_core', lambda d: (
    d.rectangle([2, 2, 13, 13], fill=PAL['g'], outline=PAL['k']),
    d.polygon([(8, 12), (4, 8), (4, 5), (6, 4), (8, 6), (10, 4), (12, 5), (12, 8)], fill=PAL['t'], outline=PAL['T']),
    d.point([(6, 6)], fill=PAL['w']), d.point([(2, 2), (13, 2), (2, 13), (13, 13)], fill=PAL['h'])))
# Dvojitá nálož (EMP bouchne dvakrát): dvě fialové nálože
item_icon('item_twin', lambda d: (
    d.ellipse([1, 4, 8, 11], fill=PAL['P'], outline=PAL['k']), d.ellipse([7, 4, 14, 11], fill=PAL['p'], outline=PAL['k']),
    d.point([(4, 7), (10, 7)], fill=PAL['w']), d.line([(4, 1), (4, 3)], fill=PAL['y']), d.line([(11, 1), (11, 3)], fill=PAL['y'])))
# Pomocný dron: malý tyrkysový dron s vrtulkou
item_icon('item_buddy', lambda d: (
    d.line([(3, 3), (12, 3)], fill=PAL['h']), d.line([(7, 3), (7, 5)], fill=PAL['G']),
    d.ellipse([3, 5, 12, 13], fill=PAL['T'], outline=PAL['k']), d.ellipse([6, 7, 9, 10], fill=PAL['t']),
    d.point([(7, 8)], fill=PAL['w'])))
# Přetaktování: čip s červenými šipkami nahoru
item_icon('item_overclock', lambda d: (
    d.rectangle([3, 3, 12, 12], fill=PAL['E'], outline=PAL['k']),
    [d.line([(x, 1), (x, 2)], fill=PAL['h']) for x in (5, 8, 11)], [d.line([(x, 13), (x, 14)], fill=PAL['h']) for x in (5, 8, 11)],
    d.polygon([(8, 4), (11, 8), (9, 8), (9, 11), (7, 11), (7, 8), (5, 8)], fill=PAL['r'], outline=PAL['k'])))
# Zlatý šroub (šrouby mají dvojnásobnou cenu)
item_icon('item_golden', lambda d: (
    d.ellipse([3, 1, 12, 7], fill=GOLD, outline=PAL['k']), d.line([(5, 4), (10, 4)], fill=GOLD_D),
    d.rectangle([6, 7, 9, 14], fill=GOLD, outline=PAL['k']),
    [d.line([(6, y), (9, y - 1)], fill=GOLD_D) for y in (9, 11, 13)], d.point([(5, 2)], fill=PAL['w'])))
# pomocný dron v letu (8 × 8)
_b = Image.new('RGBA', (8, 8), PAL['.'])
_d = ImageDraw.Draw(_b)
_d.line([(1, 0), (6, 0)], fill=PAL['h']); _d.ellipse([1, 2, 6, 7], fill=PAL['T'], outline=PAL['k']); _d.point([(3, 4), (4, 4)], fill=PAL['t'])
_b.save(OUT / 'buddy.png')

# ---------- verze 0.9: tajný boss PROTOTYP (rezavá, 2× větší verze robota) ----------
def _proto(glow):
    src = Image.open(OUT / 'player.png').convert('RGBA')
    swap_to = {PAL['t']: (255, 240, 200, 255) if glow else PAL['r'], PAL['T']: (120, 30, 34, 255),
               PAL['G']: PAL['O'], PAL['h']: PAL['o'], PAL['g']: (70, 40, 26, 255), PAL['w']: (250, 200, 160, 255)}
    out = src.copy()
    px = out.load()
    for x in range(out.width):
        for y in range(out.height):
            if px[x, y] in swap_to:
                px[x, y] = swap_to[px[x, y]]
    return out.resize((32, 32), Image.NEAREST)


sheet('boss_proto', [_proto(False), _proto(True)])

# ---------- verze 1.0: čepice z Garáže (kreslí se přes hlavu robota, místo jeho antény) ----------
_HAT_ROWS = ["................"] * 12
sheet('hats', [
    [   # zlatá anténa (dvě tykadla)
        "....yy....yy....",
        ".....k....k.....",
        "......k..k......",
        "................",
    ] + _HAT_ROWS,
    [   # koruna s rubíny
        "....y..yy..y....",
        "....yyyyyyyy....",
        "....yryyyyry....",
        "................",
    ] + _HAT_ROWS,
    [   # srdíčko (hra ve dvou)
        ".....mm..mm.....",
        ".....mmmmmm.....",
        "......mmmm......",
        ".......mm.......",
    ] + _HAT_ROWS,
])

# ikona hry: robot, 4x zvětšený, na tmavém pozadí
robot = Image.open(OUT / 'player.png')
icon = Image.new('RGBA', (64, 64), (16, 18, 26, 255))
icon.alpha_composite(robot.resize((64, 64), Image.NEAREST))
icon.save(OUT.parent.parent / 'icon.png')
print('obrázků:', len(list(OUT.glob('*.png'))))
