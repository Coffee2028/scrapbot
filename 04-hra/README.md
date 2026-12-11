# 04 – Hra

[← Zpět na hlavní stránku](../README.md)

Hratelný prototyp SCRAPBOTu v Godotu 4. Patra se náhodně generují a jdou donekonečna – za bossem Kladivem vede poklop o patro níž a každé další patro je těžší.

| | |
|---|---|
| **Verze** | 0.3.0 (prototyp) |
| **Jazyky** | čeština, angličtina (přepíná se v Nastavení) |
| **Engine** | Godot 4.7.2 (Standard), GDScript, renderer Compatibility |
| **Rozlišení** | 384 × 216 px (pixel art), okno 1152 × 648, **F11** = celá obrazovka |
| **Ovládání** | klávesnice nebo herní ovladač (Xbox / PlayStation) |

![Hlavní menu](screenshoty/menu.png)

| | |
|---|---|
| ![Boj](screenshoty/boj.png) | ![Obchod](screenshoty/obchod.png) |
| ![Boss Kladivo](screenshoty/boss.png) | |

## Jak hru spustit

1. Stáhni **Godot 4.7.2 – Standard** (ne .NET) z [godotengine.org](https://godotengine.org/download).
2. V Project Manageru klikni na **Import** a vyber soubor `04-hra/project.godot`.
3. Otevři projekt a stiskni **F5** (nebo ▶ vpravo nahoře).

Při prvním otevření Godot chvíli importuje obrázky a zvuky. Vytvoří si přitom skrytou složku `.godot/`, která se do gitu nenahrává (je v `.gitignore`).

### Export pro Windows (.exe)

1. **Project → Export… → Add… → Windows Desktop.**
2. Godot si napoprvé řekne o exportní šablony: **Manage Export Templates → Download and Install**.
3. **Export Project** a soubor ulož do složky `04-hra/export/` (ta je v `.gitignore`).
4. Hotový `.exe` se nahraje na stránku **Releases** repozitáře.

## Ovládání

| Akce | Klávesnice | Ovladač |
|---|---|---|
| Pohyb | W A S D | levá páčka nebo D-pad |
| Střelba (4 směry) | šipky | pravá páčka nebo Y / A / X / B |
| EMP nálož | E nebo Shift | LB nebo spouště |
| Vzít / koupit předmět | F | RB |
| Pauza | Esc nebo P | Start |
| Rychlý restart (po zničení robota) | R | Select |
| Menu | šipky + Enter, myš | D-pad / levá páčka + A |
| Zpět v menu | Esc | B |
| Celá obrazovka | F11 | – |

- Nápověda v horní liště se sama přepne podle toho, čím hráč zrovna hraje (klávesnice / ovladač).
- Na ovladači se míří **pravou páčkou do všech směrů** (volné míření, jde vypnout v Nastavení). Na klávesnici a tlačítky Y/A/X/B se střílí do 4 stran jako v Isaacovi. Pohyb levou páčkou je plynulý: čím víc páčku vychýlíš, tím rychleji robot jede.
- Při zásahu a po poražení bosse ovladač zavibruje (jde vypnout).
- **Rozložení ovladače** (Nastavení): **Isaac** – střílí pravá páčka i Y/A/X/B, LB = EMP, RB = vzít / koupit; **Páčky** – střílí jen pravá páčka, A = vzít / koupit, B = EMP (LB / RB fungují taky).
- Klávesy i tlačítka ovladače jde **přemapovat** v Nastavení → Ovládání (vyber akci a stiskni novou klávesu / tlačítko). Směry páček zůstávají pevné.

## Nastavení

Hlavní menu i pauza mají tlačítko **Nastavení**. Ukládá se do `%APPDATA%\SCRAPBOT\settings.cfg` (odděleně od statistik).

| Nastavení | Možnosti |
|---|---|
| Jazyk | čeština / angličtina (napoprvé podle jazyka Windows) |
| Hlasitost | 0–100 % |
| Celá obrazovka | zap / vyp (stejně jako F11) |
| Velikost okna | 2×, 3×, 4× (768 × 432 až 1536 × 864) |
| Otřesy obrazovky | zap / vyp – pro hráče, kterým otřesy vadí |
| Volné míření (ovladač) | zap / vyp |
| Vibrace (ovladač) | zap / vyp |
| Rozložení ovladače | Isaac / Páčky (viz Ovládání) |
| Ovládání | přemapování kláves a tlačítek, tlačítko Výchozí ovládání vše vrátí |

## Co prototyp obsahuje

- **Nekonečná patra**, při každém pokusu jiná: start, běžné místnosti, pokladová místnost, obchod a místnost s bossem. První patro má 10 místností, každé další o jednu víc (nejvýš 15). Patra se jmenují Sklad, Lakovna, Slévárna a Jádro a pak se názvy opakují.
- **Čím hlouběji, tím těžší:** nepřátelé i boss mají v každém dalším patře o 30 % víc životů a jsou o 8 % rychlejší (nejvýš o 60 %), každé druhé patro je v místnosti o nepřítele víc. Robot si mezi patry nechává životy, šrouby i předměty. Pokus končí až zničením robota.
- **Zavřené dveře** – dokud robot nezničí všechny nepřátele v místnosti, nedostane se ven. U otevřených dveří robota jemně navede do středu průchodu, aby se nezasekl o roh zdi.
- **3 druhy nepřátel a boss:**

| Nepřítel | Životy | Chování |
|---|---|---|
| Dron | 3 | pomalu letí k robotovi a kličkuje, zraní dotykem |
| Vozík | 4 | jezdí sem a tam; když je s robotem v jedné řadě, zabliká a vyrazí |
| Věžička | 5 | stojí na místě a střílí do čtyř stran, směr se postupně pootáčí |
| **Kladivo** (boss) | 45 (+30 % za patro) | vysokozdvižný vozík: najíždí na robota, po nárazu do zdi rozhází kruh střel, mezi nájezdy střílí vějíře; pod polovinou života se rozzuří a zrychlí |

- **Animace:** robot střídá nohy při chůzi a občas mrkne, dronu se točí vrtule, vozíku jedou pásy, věžičce se před výstřelem rozžhaví jádro a bossovi se točí kola. Snímky jsou vedle sebe v jednom obrázku (`*_anim.png`) a Godot je rozdělí přes `hframes`.
- **Věci na zemi:** článek baterie (+1 život), šroub (peníze), EMP nálož (nálož navíc).
- **Bedny:** robot je rozstřílí (dva obyčejné zásahy, po prvním praskne) nebo rozbije EMP nálož. Občas z nich vypadne šroub. Střely nepřátel se o bedny jen zastaví, takže slouží jako kryt.
- **EMP nálož:** po chvíli vybuchne, zraní nepřátele v okolí a rozbije bedny v dosahu. Robot má vždy jednu **nabíjecí nálož** – po použití se 8 sekund nabíjí (fialový proužek pod ikonou v horní liště). Nálože sebrané ze země nebo koupené v obchodě jsou navíc a nenabíjejí se. Mezi dvěma náložemi je krátká pauza.
- **11 předmětů** (vylepšení robota). Přednostně se nabízejí ty, které robot ještě nemá; v hlubokých patrech se můžou opakovat a jejich účinky se sčítají:

| Předmět | Účinek |
|---|---|
| Turbo ventilátor | rychlejší střelba |
| Magnetická cívka | střely se stáčejí k nepřátelům |
| Přetaktovaný čip | větší poškození, ale robot je pomalejší |
| Záložní baterie | jeden článek baterie navíc (a doplní všechny) |
| Zaseknuté relé | každý výstřel je jiný (rychlost, velikost, poškození) |
| Rychlonabíječka | EMP nálož se nabíjí dvakrát rychleji |
| Pružinové nohy | robot je rychlejší |
| Optická čočka | střely letí rychleji a dál |
| Rozbočovač | trojitá střela, ale pomalejší střelba |
| Magnet na šrouby | věci na zemi v okolí se přitahují k robotovi |
| Reaktivní pancíř | při zásahu robot vystřelí kruh 8 střel |

- **Kde se berou předměty:**
  - **pokladová místnost** v každém patře – dva předměty zdarma, robot si vybere jeden (druhý zmizí),
  - **obchod** – tři předměty za 6–11 šroubů, článek baterie za 3 a EMP nálož za 4 šrouby,
  - **boss** – po poražení nechá předmět zdarma nad poklopem,
  - **vzácně** z rozbité bedny (3 %) nebo za vyčištění místnosti (4 %).
- **HUD:** články baterie (životy), šrouby, EMP nálože s proužkem nabíjení, název patra, minimapa, číslo pokusu a ukazatel života bosse.
- **Menu:** hlavní menu (s nejhlubším dosaženým patrem), pauza a obrazovka prohry („Robot zničen“ s patrem, kam robot došel).
- **Pohodlí:** když robot stojí u podstavce, ukáže se název a účinek předmětu. Předměty a zboží v obchodě se berou až tlačítkem **Vzít / koupit** (F / RB), takže je hráč omylem nekoupí, když jde kolem. Šrouby, baterie a nálože zdarma robot sebere, když přes ně projde. Nad zasaženým nepřítelem vyskočí číslo poškození. Pauza ukazuje ikony všech předmětů, patro a šrouby.
- **Statistiky** pro ověření hypotéz (viz níže).

## Jak to funguje

### Uzly a skripty

Godot skládá hru z **uzlů** (nodes) – robot, zeď, střela i nápis jsou uzly. Projekt má jen jednu scénu `scenes/main.tscn` s jedním uzlem `Game`. Všechno ostatní (místnosti, robota, nepřátele, menu) si skripty vytvoří samy v kódu pomocí `.new()` a `add_child()`. Celé chování hry je tak vidět v kódu a nic není schované v editoru.

### Autoloady

`Settings`, `Controls`, `Stats` a `Sfx` jsou **autoloady** – skripty, které běží celou dobu a dají se zavolat odkudkoli svým jménem, například `Sfx.play("shoot")` nebo `Stats.end_run("smrt")`. `Settings` se načítá první, protože z něj ostatní berou nastavení (třeba přemapované klávesy).

### Překlady (`lang.gd`)

Texty v kódu jsou česky a čeština je zároveň **klíč** překladu. `lang.gd` obsahuje slovník čeština → angličtina a při startu ho předá Godotu (`TranslationServer`). Godot pak každý nápis (`Label`, `Button`) přeloží sám. Texty, které se skládají z více částí (např. „Pokus #3“), se v kódu překládají funkcí `tr("Pokus #%d") % 3`. Záložní jazyk projektu je čeština (`project.godot` → `locale/fallback`), takže česky se nic nepřekládá. Nový jazyk = nový slovník v `lang.gd`.

### Signály

Uzel ohlásí, že se něco stalo (**signál**), a jiný uzel na to zareaguje. Příklad: nepřítel při zničení vyšle signál `died` → místnost odečte počet živých nepřátel → když je nula, otevře dveře a vyšle signál `cleared`.

### Dědičnost nepřátel

Všichni nepřátelé dědí ze společného skriptu `enemy.gd` (`extends Enemy`). Ten umí životy, zásah, odhození, blikání po objevení a výstřel. Každý druh nepřítele si pak doplní jen svou funkci `think()`, tedy co má dělat každý snímek.

### Fyzikální vrstvy

Každá věc patří do jedné vrstvy a „vidí“ jen některé další vrstvy. Díky tomu střela robota nezraní robota a střela nepřítele nezraní nepřítele.

| Vrstva | Co v ní je | Narazí do |
|---|---|---|
| 1 `steny` | zdi, bedny, zavřené dveře | – |
| 2 `robot` | robot | zdi |
| 3 `nepratele` | nepřátelé a boss | zdi |
| 4 `strely_robota` | střely robota | zdi, nepřátelé |
| 5 `strely_nepratel` | střely nepřátel | zdi, robot |
| 6 `predmety` | věci na zemi, předměty | robot |

### Generování patra (`floor_gen.gd`)

1. Začne startovní místností uprostřed mřížky 7 × 7.
2. Náhodně přidává sousední místnosti, dokud jich není 9 + číslo patra (nejvýš 15). Nová místnost smí sousedit jen s jednou existující, takže nevzniknou kruhy ani shluky.
3. Najde slepé uličky (místnosti s jedněmi dveřmi). Nejvzdálenější od startu (aspoň 3 místnosti daleko) dostane bosse, další dvě se stanou pokladovou místností a obchodem.
4. Do běžných místností rozmístí bedny a nepřátele – čím dál od startu a čím hlubší patro, tím víc (nejvýš 8). Nepřátelé se nikdy neobjeví hned u dveří.
5. Vybere 6 předmětů pro patro: 2 do pokladu, 3 do obchodu a 1 pro bosse.

Patro je zatím jen slovník (`Dictionary`) s daty. Skutečná místnost se postaví (`room.gd`) až ve chvíli, kdy do ní robot vejde. Co se v ní změní (vyčištění, sebrané věci, rozbité bedny), se zapíše zpátky do dat, takže po návratu vypadá stejně.

### Průběh hry (`game.gd`)

Hra má čtyři stavy: **TITLE** (hlavní menu) → **PLAYING** (hraje se) ⇄ **PAUSED** (pauza) → **OVER** (robot zničen). Při průchodu dveřmi obrazovka krátce ztmavne, stará místnost zmizí, postaví se nová a robot se objeví u protějších dveří. Poklop za bossem vygeneruje nové patro s vyšším číslem a robota postaví do jeho startovní místnosti.

## Struktura složky

```
04-hra/
├── project.godot            nastavení projektu (rozlišení, autoloady, fyzikální vrstvy)
├── icon.png                 ikona hry
├── scenes/
│   └── main.tscn            jediná scéna – uzel Game se skriptem game.gd
├── scripts/
│   ├── game.gd              řízení hry: menu → hra → pauza → konec, přechody mezi místnostmi
│   ├── floor_gen.gd         generátor patra
│   ├── room.gd              jedna místnost: podlaha, zdi, dveře, bedny, nepřátelé, odměny
│   ├── player.gd            robot: pohyb, střelba, životy, účinky předmětů
│   ├── bullet.gd            střela robota i nepřátel (včetně samonavádění)
│   ├── emp.gd               EMP nálož
│   ├── crate.gd             bedna (rozstřílení, prasklina)
│   ├── pickup.gd            věci na zemi (baterie, šroub, EMP)
│   ├── item_pedestal.gd     podstavec s předmětem
│   ├── items.gd             seznam předmětů (název, popis, ikona)
│   ├── lang.gd              překlady (čeština → angličtina)
│   ├── hud.gd               horní lišta
│   ├── minimap.gd           minimapa
│   ├── menus.gd             hlavní menu, pauza, prohra, nastavení, ovládání
│   ├── fx.gd                efekty: jiskry, výbuchy, plovoucí text
│   ├── settings.gd          (autoload) nastavení – jazyk, zvuk, okno, ovládání
│   ├── controls.gd          (autoload) ovládání – klávesnice a ovladač, přemapování, vibrace
│   ├── stats.gd             (autoload) statistiky pro hypotézy
│   ├── sfx.gd               (autoload) přehrávání zvuků
│   └── enemies/
│       ├── enemy.gd         společný základ všech nepřátel
│       ├── drone.gd         dron
│       ├── cart.gd          vozík
│       ├── turret.gd        věžička
│       └── boss_forklift.gd boss Kladivo
├── assets/
│   ├── sprites/             36 obrázků v pixel artu (z toho 5 animací)
│   └── sfx/                 13 zvukových efektů
└── screenshoty/             obrázky do tohoto README (Godot je ignoruje díky .gdignore)
```

Soubory `.import` a `.uid` vytváří Godot sám. Patří do gitu a nemají se mazat.

## Jak něco upravit

| Co chci změnit | Kde |
|---|---|
| životy a rychlost nepřátel | `scripts/enemies/*.gd` (`hp`, `SPEED` …) |
| o kolik jsou nepřátelé silnější v dalším patře | `enemy.gd` → `_ready()` |
| počet nepřátel v místnosti | `floor_gen.gd` → `_fill_normal()` |
| počet místností | `floor_gen.gd` → `room_count` v `generate()` |
| názvy pater | `floor_gen.gd` → `NAMES` |
| doba nabíjení EMP | `player.gd` → `emp_recharge` |
| šance na vzácný předmět | `room.gd` → `RARE_ITEM_ROOM`, `RARE_ITEM_CRATE` |
| životy, rychlost a střelba robota | `player.gd` → `max_cells`, `speed`, `fire_delay`, `damage` |
| ceny v obchodě | `floor_gen.gd` → `_place_items()` |
| výdrž beden | `crate.gd` → `MAX_HP` |
| šance na šroub z bedny | `room.gd` → `break_crate()` |
| nový předmět | záznam v `items.gd` + účinek v `player.gd` → `apply_item()` + ikona v `assets/sprites/` + anglický název a popis v `lang.gd` |
| nový text v menu | česky v kódu + překlad do `lang.gd` → `EN` |
| výchozí klávesy a tlačítka | `controls.gd` → `DEFAULTS` |

## Statistiky a hypotézy

Hra sama zapisuje data, která jsou potřeba k ověření [hypotéz z ideového plánu](../01-ideovy-plan/README.md#6-hypotézy).

**Kde data najdu:** `%APPDATA%\SCRAPBOT\` (složku otevře i tlačítko **Složka se statistikami** v pauze).

- `pokusy.csv` – jeden řádek = jeden pokus. Dá se otevřít v Excelu (oddělovač je středník).
- `stats.cfg` – souhrn: počet všech pokusů, kolikrát byl poražen boss, pokus, ve kterém byl boss poražen poprvé, a nejhlubší patro.
- `pokusy_v01.csv` – data z verze 0.1, pokud nějaká byla. Nová verze má v CSV dva sloupce navíc, proto starý soubor odloží a začne nový.

| Sloupec v `pokusy.csv` | Význam |
|---|---|
| `datum` | kdy pokus skončil |
| `pokus` | pořadí pokusu na tomto počítači |
| `pokus_od_spusteni` | pořadí pokusu od posledního spuštění hry |
| `vysledek` | `smrt` nebo `vzdal` (nový pokus / odchod do menu / zavření okna) |
| `vycistene_mistnosti` | kolik místností hráč vyčistil |
| `dosel_k_bossovi` | jestli hráč došel až k bossovi |
| `cas_s` | délka pokusu v sekundách |
| `predmety` | sebrané předměty |
| `patro` | do kterého patra robot došel |
| `porazeni_bossove` | kolikrát v pokusu porazil bosse |

- **Hypotéza 1** (aspoň 3 pokusy za jedno hraní): nejvyšší hodnota `pokus_od_spusteni` při každém hraní.
- **Hypotéza 2** (boss poražený nejpozději ve 3. pokusu): hodnota `pokus` u prvního řádku, kde je `porazeni_bossove` aspoň 1.

> **Tip pro testování:** sloupec `pokus` počítá všechny pokusy na daném počítači. Když se u jednoho počítače vystřídá víc testerů, je potřeba před každým novým testerem složku `%APPDATA%\SCRAPBOT\` přejmenovat (nebo ji uschovat jinam), aby počítání začínalo znovu od 1.

## Známá omezení prototypu

- Ve všech patrech je stejný boss (Kladivo, jen silnější) a stejná grafika – názvy pater se mění, vzhled zatím ne.
- Zatím bez hudby, jen zvukové efekty.
- Grafika a zvuky jsou prototypové, vygenerované skripty (viz [03 – Assety](../03-assety/README.md)).
