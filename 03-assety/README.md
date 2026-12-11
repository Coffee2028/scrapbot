# 03 – Assety

[← Zpět na hlavní stránku](../README.md)

**Stav:** prototypové assety pro verzi 1.0.

Všechny obrázky a zvuky v prototypu jsou vlastní. Nejsou stažené odjinud – vytvářejí je dva skripty v Pythonu ve složce [`nastroje/`](nastroje). Proto nejsou potřeba žádné licence třetích stran a assety spadají pod [MIT licenci](../LICENSE) projektu.

Hotové soubory leží přímo v projektu hry: [`04-hra/assets/`](../04-hra/assets).

## Paleta

Barvy podle [ideového plánu](../01-ideovy-plan/README.md#4-popis-audiovizuálu): rez a ocel opuštěné továrny, tmavé pozadí a neonově tyrkysová pro robota a důležité věci.

| Barva | HEX | Použití |
|---|---|---|
| neonová tyrkysová | `#19E3D1` | robot, jeho střely, články baterie |
| rezavě oranžová | `#D9622B` | nepřátelé, boss, okraj střel nepřátel |
| tmavá rez | `#8A3A1C` | stíny na nepřátelích |
| ocel | `#6B7280` | zdi, kovové části |
| světlá ocel | `#A6ADB8` | odlesky, šrouby |
| výstražná žlutá | `#FFC531` | střely nepřátel, výstražné pruhy na dveřích a poklopu |
| červená | `#E0303A` | oči bosse, kontrolky na dveřích a věžičce |
| fialová | `#8C5CE6` | EMP nálož |
| růžová / limetková barva | `#E848A0` / `#A8DE40` | Lakovna: barva, kaluže, Stříkač, Sprejovka, Lakýrník |
| žhavý kov | `#FFA030` / `#BE3016` | Slévárna: Tavenina, Licí robot, Pec, ohnivé střely |
| modrá | `#4682F0` | Jádro: štít dronu, prstenec bosse |
| beton | `#282B33` | podlaha |
| pozadí | `#0E0F16` | okolí místnosti, menu |

## Grafika (`04-hra/assets/sprites/`)

Základní dlaždice má 16 × 16 px. Hra běží v rozlišení 384 × 216 px a zvětšuje se bez rozmazání (filtr *nearest*), aby pixely zůstaly ostré.

| Soubor | Velikost | Co to je |
|---|---|---|
| `player.png` | 16 × 16 | robot SCRAPBOT |
| `drone.png` | 16 × 16 | nepřítel – svářecí dron |
| `cart.png` | 16 × 16 | nepřítel – vozík |
| `turret.png` | 16 × 16 | nepřítel – věžička |
| `boss_forklift.png` | 32 × 32 | boss Kladivo (vysokozdvižný vozík) |
| `bullet_player.png`, `bullet_enemy.png` | 6 × 6 | střely robota a nepřátel |
| `floor.png`, `wall.png`, `crate.png` | 16 × 16 | podlaha, zeď, bedna |
| `crate_cracked.png` | 16 × 16 | naštípnutá bedna (po prvním zásahu) |
| `crate_steel.png` | 16 × 16 | ocelová bedna se zámkem – otevře ji jen EMP |
| `barrel.png` | 16 × 16 | výbušný sud (červený, výstražný trojúhelník) |
| `spikes.png` | 48 × 16 (3 obrázky) | hroty v podlaze: schované, blikají, vysunuté |
| `oil.png` | 16 × 16 | olejová skvrna (zpomalí) |
| `acid.png` | 32 × 16 (2 obrázky) | jezírko kyseliny s bublinkami |
| `speed_pad.png` | 32 × 16 (2 obrázky) | zrychlovací plošina s bleskem |
| `ui_button.png` | 48 × 16 (3 obrázky) | tlačítko menu jako nýtovaný plech: normální, vybrané (tyrkysové), zmáčknuté (o 2 px níž) |
| `item_beam.png`, `item_laser.png`, `item_saw.png`, `item_flame.png` | 16 × 16 | ikony zbraní: paprskomet, laser, kotoučová pila, plamenomet |
| `item_burn.png`, `item_freeze.png`, `item_shock.png`, `item_corrode.png` | 16 × 16 | ikony stavů: rozžhavená tryska, chladicí kapalina, Teslova cívka, kyselý zásobník |
| `item_capacitor.png`, `item_prism.png` | 16 × 16 | ikony Kondenzátoru a Hranolu |
| `saw.png` | 24 × 12 (2 obrázky) | letící pila (zuby se točí) |
| `flame.png` | 8 × 8 | plamínek plamenometu (barvu a velikost mění hra) |
| `door_open.png`, `door_closed.png` | 16 × 16 | dveře (kreslené pro horní stěnu, hra je otáčí) |
| `door_boss_open.png`, `door_boss_closed.png` | 16 × 16 | dveře do místnosti s bossem (rez, lebka, červené pruhy) |
| `door_boss_frame.png` | 48 × 16 | rám kolem dveří k bossovi: dva sloupy s červeno-černými pruhy a lampou, uprostřed průhledná díra pro dveře |
| `hatch.png` | 16 × 16 | poklop do dalšího patra |
| `pedestal.png` | 16 × 16 | podstavec pro předmět |
| `pickup_battery.png`, `pickup_screw.png`, `pickup_emp.png` | 8–12 px | věci na zemi |
| `item_fan.png`, `item_coil.png`, `item_chip.png`, `item_battery.png`, `item_relay.png` | 16 × 16 | ikony předmětů |
| `item_charger.png`, `item_spring.png`, `item_lens.png`, `item_splitter.png`, `item_magnet.png`, `item_armor.png` | 16 × 16 | ikony předmětů z verze 0.2 |
| `item_boots.png` | 16 × 16 | ikona Raketových bot (ukazuje se i v horní liště) |
| `pit.png` | 32 × 16 (2 obrázky) | jáma v podlaze: s horní hranou (kraj jámy, žluté výstražné tečky) a bez ní (vnitřek) |
| `item_drill.png`, `item_arc.png`, `item_rubber.png`, `item_blast.png`, `item_goggles.png`, `item_amp.png` | 16 × 16 | ikony předmětů z verze 0.5 (kreslené čarami přes `item_icon()`) |
| `player_anim.png` | 64 × 16 (4 snímky) | animace robota: stání, mrknutí, 2 kroky |
| `hats.png` | 48 × 16 (3 snímky) | čepice z Garáže: zlatá tykadla, koruna, srdíčko (kreslí se přes hlavu robota). Barvy robota (2. hráč oranžový, odemčené barvy a zlatý kov) se nekreslí zvlášť – hra přebarví `player_anim.png` za běhu (`garage.gd`). |
| `drone_anim.png` | 32 × 16 (2 snímky) | dron s točící se vrtulí |
| `cart_anim.png` | 32 × 16 (2 snímky) | vozík s jedoucími pásy |
| `turret_anim.png` | 32 × 16 (2 snímky) | věžička: klid / rozžhavené jádro před výstřelem |
| `boss_forklift_anim.png` | 64 × 32 (2 snímky) | Kladivo s točícími se koly |
| `hud_cell_full.png`, `hud_cell_empty.png` | 8 × 10 | článek baterie v horní liště |
| `04-hra/icon.png` | 64 × 64 | ikona hry |
| `floor_lakovna.png`, `floor_slevarna.png`, `floor_jadro.png` | 240 × 144 | podlaha dalších pater – jeden velký obrázek přes celou místnost, aby se vzor neopakoval |
| `wall_lakovna.png`, `wall_slevarna.png`, `wall_jadro.png` | 16 × 16 | zdi dalších pater (přebarvená zeď Skladu s detaily: potůčky barvy, žhavá spára, světýlka) |
| `decor_sklad.png`, `decor_lakovna.png`, `decor_slevarna.png`, `decor_jadro.png` | 64 × 16 (4 obrázky) | ozdoby na podlahu: olej, palety, odtokové mřížky, kaluže barvy, plechovky, praskliny, mříže, kabely … |
| `sprayer_anim.png`, `bomber_anim.png` | 32 × 16 (2 snímky) | Stříkač a Sprejovka (Lakovna) |
| `blob_anim.png`, `ladle_anim.png` | 32 × 16 (2 snímky) | Tavenina a Licí robot (Slévárna) |
| `shield_anim.png`, `spark_anim.png` | 32 × 16 (2 snímky) | Štítový dron a Jiskra (Jádro) |
| `endo.png` | 48 × 16 (3 snímky) | Endoskelet: 2× chůze a hromádka dílů |
| `crab.png` | 32 × 16 (2 snímky) | Kladecí krab (nožičky) |
| `welder.png` | 32 × 16 (2 snímky) | Svářeč: hořák zhasnutý / s plamínkem |
| `magnet_drone.png` | 32 × 16 (2 snímky) | Magnetický dron: pole vypnuté / zapnuté |
| `fire_floor.png` | 32 × 16 (2 snímky) | hořící podlaha po Svářeči |
| `wall_crack.png` | 16 × 16 | prasklina, která se kreslí přes zeď tajných dveří |
| `item_core.png`, `item_twin.png`, `item_buddy.png`, `item_overclock.png`, `item_golden.png` | 16 × 16 | tajné předměty: Záložní jádro, Dvojitá nálož, Pomocný dron, Přetaktování, Zlatý šroub |
| `buddy.png` | 8 × 8 | Pomocný dron v letu |
| `boss_proto.png` | 64 × 32 (2 snímky) | tajný boss PROTOTYP: robot přebarvený do rezavé a 2× zvětšený (normální / nabitý) |
| `boss_painter_anim.png`, `boss_furnace_anim.png`, `boss_core_anim.png` | 64 × 32 (2 snímky) | bossové Lakýrník, Pec a Jádro |
| `bullet_paint.png`, `bullet_fire.png` | 6 × 6 | kapka barvy, žhavá kapka |
| `paint_puddle.png` | 16 × 16 | kaluž barvy (zpomalí robota) |

### Animace

Animace jsou **sprite sheety**: všechny snímky leží vedle sebe v jednom obrázku. V Godotu má `Sprite2D` nastavené `hframes` (kolik snímků je vedle sebe) a skript přepíná `frame`. Snímky vznikají v `make_sprites.py` z původního obrázku, ve kterém se vymění jen pár řádků (funkce `swap()` a `sheet()`). Původní jednoobrázkové soubory zůstaly: `player.png` používá hlavní menu a ikona hry, ostatní (`drone.png`, `cart.png`, `turret.png`, `boss_forklift.png`) jsou první snímek animace a hra je už nepoužívá.

## Zvukové efekty (`04-hra/assets/sfx/`)

Krátké retro zvuky (16bitové mono WAV, 22 050 Hz) složené z obdélníkové vlny, jako na starých konzolích, a ze šumu.

| Soubor | Kdy zazní |
|---|---|
| `shoot.wav` | výstřel robota |
| `enemy_shoot.wav` | výstřel nepřítele |
| `hit.wav` | zásah nepřítele |
| `explode.wav` | zničení nepřítele |
| `hurt.wav` | zásah robota |
| `pickup.wav` | sebrání věci ze země |
| `item.wav` | sebrání předmětu |
| `door.wav` | otevření dveří |
| `emp.wav` | výbuch EMP nálože |
| `boss_charge.wav` | boss se chystá k nájezdu |
| `boss_die.wav` | zničení bosse |
| `blip.wav` | pohyb v menu |
| `clunk.wav` | zmáčknutí tlačítka v menu (kovové cvaknutí) |
| `crate.wav` | zásah a rozbití bedny |
| `paint.wav` | cáknutí barvy (Stříkač, Sprejovka, plechovky) |
| `teleport.wav` | Jiskra nebo Jádro se přenese jinam |
| `laser.wav` | laser bosse Jádro |
| `fire.wav` | hod pánve, ohnivý kruh, rozpad Taveniny |
| `grade.wav` | odhalení známky na obrazovce konce |
| `record.wav` | nový rekord |
| `shield.wav` | střela se odrazí od štítu |
| `jet.wav` | raketové boty: vzlet (šum trysky a stoupající tón) |
| `charge.wav` | nabíjení paprskometu |
| `beam.wav` | výstřel paprsku |
| `zap_laser.wav` | výstřel laseru (`laser.wav` je laser bosse Jádro) |
| `saw.wav` | vrčení pily |
| `flame.wav` | syčení plamenometu |
| `zap.wav` | výboj Teslovy cívky |

### Hudba

Pět smyček, které hra přehrává dokola (asi 20 s, 8 taktů). Skládá je `make_sfx.py` malým „sekvencerem“: každý takt má akord, z něj se hraje basa na osminách, arpeggio na šestnáctinách a bicí (kopák, hi-hat, u bosse i virbl).

| Soubor | Kde hraje | Tempo a nálada |
|---|---|---|
| `music_sklad.wav` | Sklad a hlavní menu | 96 BPM, klidná, moll |
| `music_lakovna.wav` | Lakovna | 108 BPM, jasnější, tenký zvuk |
| `music_slevarna.wav` | Slévárna | 88 BPM, těžká a nízká |
| `music_jadro.wav` | Jádro | 116 BPM, tajemná |
| `music_boss.wav` | souboj s bossem | 150 BPM, rychlé bicí |

## Jak assety znovu vygenerovat

Potřeba je Python 3 a knihovny Pillow a NumPy:

```
pip install pillow numpy
cd 03-assety/nastroje
python make_sprites.py ../../04-hra/assets/sprites
python make_sfx.py ../../04-hra/assets/sfx
```

Každý obrázek je v `make_sprites.py` zapsaný jako mřížka znaků a každý znak je jedna barva z palety (`k` = obrys, `t` = tyrkysová, `o` = rez …). Kdo změní znak, změní pixel. Po novém vygenerování si Godot obrázky při dalším otevření projektu sám znovu naimportuje.

## Co přijde později

- výbuchy jako sprity.
