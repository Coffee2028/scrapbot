# 04 – Hra

[← Zpět na hlavní stránku](../README.md)

Hratelný prototyp SCRAPBOTu v Godotu 4. Patra se náhodně generují a jdou donekonečna – za bossem vede poklop o patro níž a každé další patro je těžší. Každé ze čtyř pater (Sklad, Lakovna, Slévárna, Jádro) má vlastní vzhled, nepřátele a bosse; potom se kolo opakuje, ale silnější (MK.II, MK.III …).

| | |
|---|---|
| **Verze** | 1.0.0 |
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
| Střelba (8 směrů) | šipky (dvě naráz = šikmo) | pravá páčka nebo Y / A / X / B |
| EMP nálož | E nebo Shift | LB nebo RT |
| Let (jen s raketovými botami) | mezerník | LT |
| Vzít / koupit předmět | F | RB |
| Pauza | Esc nebo P | Start |
| Rychlý restart (po zničení robota) | R | Select |
| Menu | šipky + Enter, myš | D-pad / levá páčka + A |
| Zpět v menu | Esc | B |
| Celá obrazovka | F11 | – |

- Nápověda v horní liště se sama přepne podle toho, čím hráč zrovna hraje (klávesnice / ovladač).
- Na ovladači se míří **pravou páčkou do všech směrů** (volné míření, jde vypnout v Nastavení). Na klávesnici a tlačítky Y/A/X/B se střílí do 8 směrů: jedna šipka = rovně, dvě šipky naráz (třeba nahoru + doprava) = šikmo. Pohyb levou páčkou je plynulý: čím víc páčku vychýlíš, tím rychleji robot jede.
- Při zásahu a po poražení bosse ovladač zavibruje (jde vypnout).
- **Rozložení ovladače** (Nastavení): **Isaac** – střílí pravá páčka i Y/A/X/B, LB = EMP, RB = vzít / koupit; **Páčky** – střílí jen pravá páčka, A = vzít / koupit, B = EMP (LB / RB fungují taky).
- Klávesy i tlačítka ovladače jde **přemapovat** v Nastavení → Ovládání (vyber akci a stiskni novou klávesu / tlačítko). Směry páček zůstávají pevné.

### Hra ve dvou (tlačítko „2 HRÁČI“)

Dva roboti na jedné obrazovce: 1. hráč je tyrkysový, 2. hráč **oranžový** (barvu jde změnit v Garáži). Ovladače se rozdělí samy:

| Ovladače | 1. hráč | 2. hráč |
|---|---|---|
| žádný | klávesnice: WASD + šipky, E, F, mezerník | klávesnice: **I J K L** pohyb, **Num 8 4 5 6** střelba (i Num 2), **O** nebo Num 0 = EMP, **U** = vzít / koupit, **H** nebo Num Enter = let |
| jeden | klávesnice | ovladač (nebo jeho klávesy) |
| dva | 1. ovladač (nebo klávesnice) | 2. ovladač (nebo jeho klávesy) |

- Pauzu a restart zmáčkne kdokoli. Přemapování v Nastavení platí pro 1. hráče; 2. hráč má pevné klávesy (tlačítka ovladače má stejná jako 1. hráč).
- **Šrouby jsou společné**, ale každý robot má své články, EMP nálože a předměty – předmět dostane ten, kdo ho vezme (nebo koupí).
- Nepřátelé jdou vždy po **bližším** robotovi. Výbuchy, lasery bossů a nebezpečné plochy zraní oba.
- Kamera se dívá doprostřed mezi roboty; ve velké místnosti nesmí nikdo utéct z obrazovky.
- Když je jeden robot zničen, zůstane z něj šedý vrak a druhý hraje dál. **V další místnosti se vrak vrátí s 1 článkem** (a 2 s nezranitelností). Pokus končí, až jsou zničeni oba.
- Panel 2. hráče (oranžová „2“, články, EMP) je v liště vpravo vedle minimapy.

## Nastavení

Hlavní menu i pauza mají tlačítko **Nastavení**. Ukládá se do `%APPDATA%\SCRAPBOT\settings.cfg` (odděleně od statistik).

| Nastavení | Možnosti |
|---|---|
| Jazyk | čeština / angličtina (napoprvé podle jazyka Windows) |
| Hlasitost | 0–100 % (celková; efekty jsou proti hudbě o kus tišší) |
| Hudba | 0–100 % |
| Celá obrazovka | zap / vyp (stejně jako F11) |
| Velikost okna | 2×, 3×, 4× (768 × 432 až 1536 × 864) |
| Otřesy obrazovky | zap / vyp – pro hráče, kterým otřesy vadí |
| Volné míření (ovladač) | zap / vyp |
| Vibrace (ovladač) | zap / vyp |
| Rozložení ovladače | Isaac / Páčky (viz Ovládání) |
| Ovládání | přemapování kláves a tlačítek, tlačítko Výchozí ovládání vše vrátí |

## Co prototyp obsahuje

- **Hra ve dvou** na jedné obrazovce (tlačítko „2 HRÁČI“) – viz Ovládání → Hra ve dvou.
- **Garáž** (verze 1.0): za 8 úspěchů si hráč odemkne nový vzhled robota – viz níže.
- **Nekonečná patra**, při každém pokusu jiná: start, běžné místnosti, pokladová místnost, obchod a místnost s bossem. První patro má 10 místností, každé další o jednu víc (nejvýš 15).
- **Čtyři různá patra**, která se pak opakují dokola. Každé má vlastní podlahu, zdi, ozdoby na zemi, poletující částice, nepřátele, bosse a úvodní větu:

| Patro | Vzhled a atmosféra | Nepřátelé | Boss |
|---|---|---|---|
| Sklad | šedý beton, olejové skvrny, palety, prach | Dron, Vozík, Věžička, Endoskelet | Kladivo |
| Lakovna | zelenošedé zdi, cákance a kaluže barvy, barevná mlha | Stříkač, Sprejovka, Kladecí krab (+ Dron, Věžička) | Lakýrník |
| Slévárna | rezavé železo, žhavé praskliny, jiskry z pecí | Tavenina, Licí robot, Svářeč (+ Vozík, Stříkač) | Pec |
| Jádro | tmavě modrá, plošné spoje, kabely, světélka dat | Štítový dron, Jiskra, Magnetický dron (+ Endoskelet, Tavenina, Licí robot, Sprejovka) | Jádro |

  Od 5. patra (druhé kolo) se v každém patře můžou objevit všichni nepřátelé.
- **Čím hlouběji, tím těžší:** nepřátelé i boss mají v každém dalším patře o 30 % víc životů a jsou o 8 % rychlejší (nejvýš o 60 %), každé druhé patro je v místnosti o nepřítele víc. Od 3. patra přibývají **elitní nepřátelé** (zlatý nádech, dvojnásobek životů, vždy nechají šroub navíc) – na 3. patře 6 %, každé další o 6 % víc, nejvýš 40 %. **Šampioni** (jen ne elitní; 4 % na 1. patře, každé další +2 %, nejvýš 20 %) jsou zbarvení, mají 1,5× životů, vždy nechají baterii nebo EMP a mají jednu zvláštnost: **fialový** se po zničení rozdělí na dva menší (40 % životů), **zelený** nechává za sebou kyselou stopu (2,5 s), **růžový** se opravuje (6 % životů za sekundu), **žlutý** je o 40 % rychlejší. V druhém kole pater jsou bossové **MK.II** (rychlejší útoky a víc střel naráz), ve třetím MK.III atd. Robot si mezi patry nechává životy, šrouby i předměty. Pokus končí až zničením robota.
- **Zavřené dveře** – dokud robot nezničí všechny nepřátele v místnosti, nedostane se ven. Dveře do místnosti s bossem jsou rezavé s lebkou a mají kolem sebe pulzující výstražný rám (červeno-černé pruhy a lampy), aby hráč z dálky věděl, co ho čeká. U otevřených dveří robota jemně navede do středu průchodu, aby se nezasekl o roh zdi.
- **13 druhů nepřátel, 4 bossové a 1 tajný boss** (životy rostou o 30 % za patro):

| Nepřítel | Patro | Životy | Chování |
|---|---|---|---|
| Dron | Sklad | 3 | pomalu letí k robotovi a kličkuje, zraní dotykem |
| Vozík | Sklad | 4 | jezdí sem a tam; když je s robotem v jedné řadě, zabliká a vyrazí |
| Věžička | Sklad | 5 | stojí na místě a střílí do čtyř stran, směr se postupně pootáčí |
| Stříkač | Lakovna | 4 | drží se kousek od robota a stříká vějíř kapek barvy; některé kapky nechají kaluž, ve které robot jde pomaleji |
| Sprejovka | Lakovna | 2 | rozběhne se k robotovi, zabliká a vybuchne do kruhu kapek; když ji robot rozstřílí dřív, zůstane jen kaluž |
| Tavenina | Slévárna | 5 | poskakuje k robotovi; po zničení se rozpadne na dvě malé, rychlejší kapky |
| Licí robot | Slévárna | 6 | hází pánev roztaveného kovu na místo, kde robot stojí (kroužek ukáže dopad), po dopadu se rozletí kruh žhavých kapek |
| Štítový dron | Jádro | 5 | krouží kolem robota a pomalu na něj otáčí štít; zepředu ho střely netrefí, je potřeba ho obejít. Štít po 10 zásazích praskne a za 4 s se obnoví (EMP a výbuchy projdou vždy) |
| Jiskra | Jádro | 2,5 | vystřelí trojici střel a teleportuje se kousek od robota (nové místo bliká); když je pryč, nejde trefit |
| Endoskelet | Sklad, Jádro | 4 | holá kostra, jde k robotovi. Po „zničení“ se rozpadne na hromádku dílů (nebolí) a za 3 s znovu vstane s polovinou životů – jednou. Hromádku jde dorazit (2 životy), než vstane |
| Kladecí krab | Lakovna | 3 | cupitá bokem a pokládá miny (nejvýš 3). Mina 2 s bliká, na konci ukáže dosah a bouchne (zraní robota, odpálí sudy) |
| Svářeč | Slévárna | 5 | přijde blízko, 0,7 s nabíjí hořák a máchne obloukem jisker; kde oblouk skončí, 3 s hoří podlaha |
| Magnetický dron | Jádro | 3 | pole 2 s zapnuté (kruh): přitahuje a chytá střely robota; 2 s vypnuté: dá se trefit. Při vypnutí vrátí chycené střely (nejvýš 3). Paprsky, laser, pila a EMP na něj platí vždy |
| **Kladivo** (boss) | Sklad | 45 | vysokozdvižný vozík: najíždí na robota, po nárazu do zdi rozhází kruh střel, mezi nájezdy střílí vějíře |
| **Lakýrník** (boss) | Lakovna | 55 | přejede pistolí obloukem kapek, hází plechovky barvy (kaluže), prudce se přesune a nechá za sebou pruh barvy |
| **Pec** (boss) | Slévárna | 65 | ohnivé kruhy s mezerou (mezerou se dá proběhnout), hází pánve s kovem, vyplivne malé Taveniny |
| **Jádro** (boss) | Jádro | 75 | otáčející se lasery (napřed tenké čáry ukážou, kudy povedou), spirála střel, vyvolá Jiskry (od MK.II i Štítový dron); po každém útoku se přenese jinam |
| **PROTOTYP** (tajný boss) | tajná místnost na patře Jádra | 110 | první, rezavá verze robota. Střídá: **výpad** (červená čára ukáže směr, o zeď se rozprskne kruhem střel), **salvy** jako robot (6× 4 střely, rozzuřený 8) a **EMP** (fialový kruh se nabíjí 1,1 s – kdo je uvnitř, dostane zásah). Pod polovinou životů zavolá 2 Endoskelety. Odměna: tajný předmět, 2 baterie, 5 šroubů a **tajný rekord** (v Rekordech je do té doby „???“) |

  Každý boss se pod polovinou životů rozzuří (rychlejší a víc střel) a nikdy nepoužije stejný útok dvakrát za sebou. Když boss padne, jeho pomocníci zmizí s ním.

- **Animace:** robot střídá nohy při chůzi a občas mrkne, dronu se točí vrtule, vozíku jedou pásy, věžičce se před výstřelem rozžhaví jádro a bossovi se točí kola. Snímky jsou vedle sebe v jednom obrázku (`*_anim.png`) a Godot je rozdělí přes `hframes`.
- **Věci na zemi:** článek baterie (+1 život), šroub (peníze), EMP nálož (nálož navíc).
- **Zdi a jámy uvnitř místností:** běžná místnost dostane jedno ze 14 rozložení (`LAYOUTS` ve `floor_gen.gd`): sloupy, zídky, příkopy s mostem, jáma uprostřed, ostrůvek obehnaný jámou … Velká místnost má rozložení pro každé své políčko. **Zeď** zastaví robota, nepřátele i střely (dá se za ní schovat). **Jáma** zastaví robota a pozemní nepřátele, ale střely a létající nepřátelé ji přeletí. Rozložení, které by zatarasilo dveře, se zahodí: všechny dveře musí být propojené po zemi a hned za dveřmi musí být volno. Nepřátelé se objeví jen tam, kam se dá dojít.
- **Nástrahy** (0–2 na každé políčko místnosti, v hlubších patrech víc; nikdy u dveří ani v cestě):
  - **výbušný sud** – po 3 zásazích (od robota, nepřítele i EMP) vybuchne: zraní nepřátele i robota kolem, rozbije bedny a odpálí další sudy,
  - **ocelová bedna** – střely se od ní odrazí, otevře ji jen EMP; uvnitř 2 šrouby a baterie / EMP, vzácně předmět,
  - **hroty** – chvíli jsou schované, pak bliknou červeně a vyskočí; bolí robota i pozemní nepřátele,
  - **olej** – robot v něm jde pomaleji,
  - **kyselina** (od 2. patra) – kdo v ní chvilku stojí, přijde o článek,
  - **zrychlovací plošina** – robot je 1,2 s o polovinu rychlejší (tyrkysová stopa).
  - Letící robot (raketové boty) podlahové nástrahy přeletí.
- **Tajné místnosti:** skoro každé patro má jednu – malou místnost přilepenou k běžné místnosti. Zevnitř vypadají její dveře jako **prasklá zeď**; když u ní vybuchne EMP, zeď se rozpadne a objeví se dveře (a nápis „Tajná místnost!“). Dokud není odhalená, není ani na minimapě (pak má fialovou jiskřičku). Uvnitř je **tajný předmět** a 3 šrouby. Na patře **Jádra** (4., 8. …) v ní místo toho čeká **tajný boss PROTOTYP** (místnost je větší, když je místo); předmět dostane robot až po vítězství. Poklop se tam neobjeví – dál se jde přes normálního bosse.
- **Ostrůvky:** podlaha obehnaná jámou, kam se pěšky nedojde. Leží na ní šrouby a někdy článek baterie, EMP nebo (1 z 5) předmět zdarma. Dostane se k ní robot s raketovými botami – nebo šrouby přitáhne magnet.
- **Hledání cesty:** pozemní nepřátelé (Tavenina, Sprejovka, Stříkač) a drony zdi a jámy obcházejí. Když nepříteli nic nestojí v cestě, jde rovnou; jinak najde nejkratší cestu po dlaždicích (`AStarGrid2D` v `room.gd` → `step_dir()`). Cesta se přepočítá asi 7× za sekundu. Rozbitá bedna cestu uvolní.
- **Bedny:** robot je rozstřílí (dva obyčejné zásahy, po prvním praskne) nebo rozbije EMP nálož. Občas z nich vypadne šroub. Střely nepřátel se o bedny jen zastaví, takže slouží jako kryt.
- **EMP nálož:** po chvíli vybuchne, zraní nepřátele v okolí a rozbije bedny v dosahu. Robot má vždy jednu **nabíjecí nálož** – po použití se 8 sekund nabíjí (fialový proužek pod ikonou v horní liště). Nálože sebrané ze země nebo koupené v obchodě jsou navíc a nenabíjejí se. Mezi dvěma náložemi je krátká pauza.
- **33 předmětů** (vylepšení robota; z toho 5 tajných). Přednostně se nabízejí ty, které robot ještě nemá; v hlubokých patrech se můžou opakovat a jejich účinky se sčítají, ale stejný předmět se nabídne potřetí jen tehdy, když už není z čeho vybírat:

| Předmět | Účinek |
|---|---|
| Turbo ventilátor | rychlejší střelba |
| Magnetická cívka | střely se stáčejí k nepřátelům (jen se otáčejí, rychlost zůstává) |
| Přetaktovaný čip | větší poškození, ale robot je pomalejší |
| Záložní baterie | jeden článek baterie navíc (a doplní všechny) |
| Zaseknuté relé | každý výstřel je jiný (rychlost, velikost, poškození) |
| Rychlonabíječka | EMP nálož se nabíjí dvakrát rychleji |
| Pružinové nohy | robot je rychlejší |
| Optická čočka | střely letí rychleji a dál |
| Rozbočovač | trojitá střela, ale pomalejší střelba |
| Magnet na šrouby | věci na zemi v okolí se přitahují k robotovi |
| Reaktivní pancíř | při zásahu robot vystřelí kruh 8 střel |
| Vrtací hrot | střela proletí nepřítelem a letí dál (+1 nepřítel za kus); každým průrazem zeslábne na 70 % |
| Skákající jiskra | po zásahu střela skočí k nejbližšímu dalšímu nepříteli (+1 skok za kus) |
| Gumové pouzdro | střely se odrazí od zdi, i od vnitřní (+1 odraz za kus); každým odrazem zeslábne na 75 % |
| Výbušné jádro | zásah vybuchne a zraní nepřátele okolo polovinou poškození; projde i štítem (větší dosah za kus) |
| Zaměřovací brýle | +10 % šance na dvojnásobné poškození („KRIT!“), nejvýš 50 % |
| Zesilovač EMP | EMP vybuchne o 25 % dál a nabíjí se o 20 % rychleji |
| Raketové boty (vzácné, jen jednou) | tlačítkem **let** robot 1,2 s letí nad jámami (zdi ho zastaví dál), pak se 5 s nabíjejí (oranžový proužek v liště vedle EMP). Pod letícím robotem je stín. Když let skončí nad jámou, robot ještě 1,5 s visí a bliká; nestihne-li uletět, boty ho posadí na nejbližší podlahu |
| **Zbraně** (vzácné; nahradí obyčejné střely, nová zbraň nahradí starou) | |
| Paprskomet | drž střelbu = nabíjí se (kroužek kolem robota, ~1 s), pusť = tlustý paprsek až ke zdi, 4 zásahy po 1,2× poškození, projde všemi nepřáteli. Nenabitý nevystřelí |
| Laser | okamžitý tenký paprsek skrz všechny nepřátele, 1,2× poškození, střílí 1,5× pomaleji |
| Kotoučová pila | letí ven a vrací se jako bumerang, řeže tam i zpátky (1,4× poškození); o zeď se otočí. Další pila až po chycení (s rozbočovačem víc pil) |
| Plamenomet | krátký kužel plamínků (0,3× poškození každý), zapaluje. Plamínky se nepočítají do přesnosti |
| **Stavy** (šance na zásah; druhý kus ji zvedne) | |
| Rozžhavená tryska | 50 %: nepřítel 3 s hoří (každou půl sekundu 0,3× poškození robota) – oranžový |
| Chladicí kapalina | 50 %: zpomalí o 15 % na 2 s, sčítá se; 4× za sebou = zamrzne na 1,2 s (bosse jen zpomalí, nejvýš o 30 %) – modrý |
| Teslova cívka | 30 %: výboj přeskočí na 2 nejbližší další nepřátele (polovina poškození) |
| Kyselý zásobník | 50 %: 3 s bere o 25 % víc poškození – zelený |
| Kondenzátor (jen s paprskometem) | paprsek se nabíjí 2× rychleji |
| Hranol (jen s paprskometem nebo laserem) | paprsek i laser se rozdělí na 3 (boční mají 60 %) |
| **Tajné předměty** (jen v tajných místnostech, každý jednou) | |
| Záložní jádro | když by byl robot zničen, jednou se místo toho obnoví se 2 články (2 s nezranitelný) |
| Dvojitá nálož | každá EMP nálož bouchne podruhé o půl sekundy později na stejném místě |
| Pomocný dron | malý dron létá kolem robota a každých 0,7 s sám vystřelí po nejbližším nepříteli (polovina poškození) |
| Přetaktování | +25 % poškození, o 20 % rychlejší střelba, o 10 % rychlejší chůze |
| Zlatý šroub | každý sebraný šroub má cenu dvou |
| | Všechny zbraně používají i ostatní předměty: poškození, rychlost střelby, kritické zásahy, výbušné jádro a stavy. Rozbočovač přidá další paprsky / plamínky / pily. |

- **Kde se berou předměty:**
  - **pokladová místnost** v každém patře – dva předměty zdarma, robot si vybere jeden (druhý zmizí),
  - **obchod** – tři předměty za 6–11 šroubů (každé další patro o 2 šrouby dráž, nejvýš o 10), článek baterie za 3 a EMP nálož za 4 šrouby,
  - **boss** – po poražení nechá předmět zdarma nahoře v místnosti; poklop je níž a sestupuje se tlačítkem „vzít“ (F / RB), aby do něj robot nespadl omylem,
  - **vzácně** z rozbité bedny (1,5 %) nebo za vyčištění místnosti (2 %).
- **HUD:** články baterie (životy), šrouby, EMP nálože s proužkem nabíjení, název patra, minimapa v rámečku s ikonkami (lebka = boss, truhla = poklad, šroub = obchod), **živé statistiky** (kolik nepřátel robot zničil a jeho aktuální DPS) a ukazatel života bosse s jeho jménem.
- **Menu:** hlavní menu (s počtem pokusů a nejlepší známkou), pauza, obrazovka prohry a **Rekordy**.
- **Známky za pokus:** po zničení robota se postupně odhalí výsledky pokusu a ke každému známka **S / A / B / C / D**, nakonec velká celková známka (průměr). Když hráč překoná svůj rekord, u hodnoty svítí **REKORD!** a zahraje fanfárka.

| Hodnota | C od | B od | A od | S od |
|---|---|---|---|---|
| Patro | 2 | 3 | 5 | 7 |
| Zničeno nepřátel | 15 | 35 | 70 | 120 |
| Poškození | 40 | 120 | 300 | 600 |
| Nejvyšší DPS (poškození za sekundu, počítané za poslední 2 s) | 3,5 | 5 | 8 | 12 |
| Přesnost (kolik % střel trefí nepřítele) | 25 % | 35 % | 45 % | 60 % |

- **Rekordy** (tlačítko v hlavním menu): nejlepší pokus (nejhlubší patro, nejvíc zničených nepřátel, poškození, nejvyšší DPS, přesnost, nejdelší pokus, nejlepší známka) a součty za všechny pokusy (pokusy, zničení nepřátelé, poškození, poražení bossové, čas ve hře). Přesnost se do rekordů počítá až od 30 výstřelů v pokusu.
- **Vzhled menu (tovární řídicí deska):** tlačítka jsou nýtované plechy, které se při stisku zamáčknou (a cvaknou), nahoře a dole jedou žluto-černé výstražné pruhy, v rozích blikají lampy. Úvodní obrazovka má stěnu z plechů, trubku, ze které padají jiskry, dopravník a robota, který každé 4 s zamává; nápis SCRAPBOT občas zabliká jako neon. Minimapa má ocelový rám a „obrazovku“ s řádky, horní lišta výstražný pruh (menu_bg.gd).
- **Pohodlí:** když robot stojí u podstavce, ukáže se název a účinek předmětu. Předměty a zboží v obchodě se berou až tlačítkem **Vzít / koupit** (F / RB), takže je hráč omylem nekoupí, když jde kolem. Šrouby, baterie a nálože zdarma robot sebere, když přes ně projde. Nad zasaženým nepřítelem vyskočí číslo poškození. Pauza ukazuje ikony všech předmětů, patro a šrouby.
- **Hudba:** každé patro má vlastní smyčku, souboj s bossem rychlejší. Když boss padne, zmizí všechny jeho střely.
- **Nápověda ke Štítovému dronu:** když se střela poprvé odrazí od štítu, objeví se rada, jak ho porazit.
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

Všichni nepřátelé dědí ze společného skriptu `enemy.gd` (`extends Enemy`). Ten umí životy, zásah, odhození, blikání po objevení, výstřel a elitní verzi. Každý druh nepřítele si pak doplní jen svou funkci `think()`, tedy co má dělat každý snímek.

Bossové dědí ještě o stupeň výš z `boss.gd` (`extends Boss`, který sám dědí z `Enemy`). Ten přidává věci společné všem bossům: velké tělo, rozzuření pod polovinou životů, `pace()` (rychlost útoků podle rozzuření a kola pater), `extra()` (střely navíc v MK.II …) a pomocné útoky `ring()` (kruh střel), `fan()` (vějíř) a `summon()` (vyvolání pomocníka).

### Vzhled pater (`floor_theme.gd`)

Seznam čtyř pater: obrázky podlahy, zdí a ozdob, barva poletujících částic, nepřátelé s vahami (čím větší číslo, tím častější), boss a texty (úvodní věta, cíl, zpráva po poražení bosse). `room.gd` si podle čísla patra vezme správné patro a místnost z něj postaví; `floor_gen.gd` z něj losuje nepřátele.

### Fyzikální vrstvy

Každá věc patří do jedné vrstvy a „vidí“ jen některé další vrstvy. Díky tomu střela robota nezraní robota a střela nepřítele nezraní nepřítele.

| Vrstva | Co v ní je | Narazí do |
|---|---|---|
| 1 `steny` | zdi (i vnitřní), bedny, zavřené dveře | – |
| 2 `robot` | robot | zdi, jámy |
| 3 `nepratele` | nepřátelé a boss | zdi; pozemní i jámy (létající – drony a Jiskra – je přeletí) |
| 4 `strely_robota` | střely robota | zdi, nepřátelé |
| 5 `strely_nepratel` | střely nepřátel | zdi, robot |
| 6 `predmety` | věci na zemi, předměty | robot |
| 7 `jamy` | jámy v podlaze (střely je přeletí; robot s raketovými botami během letu taky) | – |

### Generování patra (`floor_gen.gd`)

1. Začne startovní místností uprostřed mřížky 7 × 7.
2. Náhodně přidává sousední místnosti, dokud jich není 9 + číslo patra (nejvýš 15). Nová místnost smí sousedit jen s jednou existující, takže nevzniknou kruhy ani shluky. Asi čtvrtina běžných místností je **velká** jako v Isaacovi: zabere 2 políčka vedle sebe (2 × 1), pod sebou (1 × 2) nebo 2 × 2. Všechna políčka velké místnosti ukazují v datech na tentýž slovník, takže hra najde místnost podle kteréhokoli z nich.
3. Najde slepé uličky (místnosti s jedněmi dveřmi). Nejvzdálenější od startu (aspoň 3 místnosti daleko) dostane bosse – jeho místnost je vždy velká, skoro vždy široká (na výšku jen v nouzi, protože tam by boss začínal mimo obrazovku). Další dvě malé slepé uličky se stanou pokladovou místností a obchodem.
4. Do běžných místností rozmístí bedny (každé políčko velké místnosti má své rozestavení) a nepřátele – čím dál od startu a čím hlubší patro, tím víc (nejvýš 8, ve velké místnosti 1,5× až 2× víc). Druh nepřítele losuje podle patra (`floor_theme.gd`), některé udělá elitní. Nepřátelé se nikdy neobjeví hned u dveří. Do každé místnosti přidá 3–6 ozdob na podlahu.
5. Vybere 6 předmětů pro patro: 2 do pokladu, 3 do obchodu a 1 pro bosse.

Patro je zatím jen slovník (`Dictionary`) s daty. Skutečná místnost se postaví (`room.gd`) až ve chvíli, kdy do ní robot vejde. Co se v ní změní (vyčištění, sebrané věci, rozbité bedny), se zapíše zpátky do dat, takže po návratu vypadá stejně.

### Průběh hry (`game.gd`)

Hra má čtyři stavy: **TITLE** (hlavní menu) → **PLAYING** (hraje se) ⇄ **PAUSED** (pauza) → **OVER** (robot zničen). Při průchodu dveřmi obrazovka krátce ztmavne, stará místnost zmizí, postaví se nová a robot se objeví u protějších dveří. Malá místnost (17 × 11 dlaždic) je celá vidět uprostřed obrazovky. Ve velké místnosti **kamera plynule sleduje robota**, ale nikdy neukáže nic mimo místnost (`_camera_target()`); horní lišta má pevné pozadí, aby pod ní posunutá místnost neprosvítala. Poklop za bossem vygeneruje nové patro s vyšším číslem a robota postaví do jeho startovní místnosti.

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
│   ├── floor_theme.gd       vzhled, nepřátelé a boss každého patra
│   ├── room.gd              jedna místnost: podlaha, zdi, dveře, bedny, nepřátelé, odměny
│   ├── player.gd            robot: pohyb, střelba, životy, účinky předmětů
│   ├── bullet.gd            střela robota i nepřátel (včetně samonavádění)
│   ├── lob.gd               hozená věc (pánev, plechovka): letí obloukem, po dopadu kruh střel
│   ├── paint_puddle.gd      kaluž barvy, která zpomalí robota
│   ├── emp.gd               EMP nálož
│   ├── crate.gd             bedna (rozstřílení, prasklina)
│   ├── pickup.gd            věci na zemi (baterie, šroub, EMP)
│   ├── item_pedestal.gd     podstavec s předmětem
│   ├── items.gd             seznam předmětů (název, popis, ikona)
│   ├── lang.gd              překlady (čeština → angličtina)
│   ├── hud.gd               horní lišta
│   ├── minimap.gd           minimapa
│   ├── menus.gd             hlavní menu, pauza, prohra se známkami, rekordy, nastavení, ovládání
│   ├── fx.gd                efekty: jiskry, výbuchy, plovoucí text
│   ├── settings.gd          (autoload) nastavení – jazyk, zvuk, okno, ovládání
│   ├── controls.gd          (autoload) ovládání – klávesnice a ovladač, přemapování, vibrace
│   ├── stats.gd             (autoload) statistiky pro hypotézy, známky a rekordy
│   ├── sfx.gd               (autoload) přehrávání zvuků
│   └── enemies/
│       ├── enemy.gd         společný základ všech nepřátel
│       ├── drone.gd         dron
│       ├── cart.gd          vozík
│       ├── turret.gd        věžička
│       ├── sprayer.gd       Stříkač
│       ├── bomber.gd        Sprejovka
│       ├── blob.gd          Tavenina
│       ├── ladle.gd         Licí robot
│       ├── shield_drone.gd  Štítový dron
│       ├── spark.gd         Jiskra
│       ├── boss.gd          společný základ bossů
│       ├── boss_forklift.gd boss Kladivo
│       ├── boss_painter.gd  boss Lakýrník
│       ├── boss_furnace.gd  boss Pec
│       └── boss_core.gd     boss Jádro
├── assets/
│   ├── sprites/             102 obrázků v pixel artu (z toho 26 animací)
│   └── sfx/                 20 zvukových efektů a 5 hudebních smyček (music_*.wav)
└── screenshoty/             obrázky do tohoto README (Godot je ignoruje díky .gdignore)
```

Soubory `.import` a `.uid` vytváří Godot sám. Patří do gitu a nemají se mazat.

## Jak něco upravit

| Co chci změnit | Kde |
|---|---|
| životy a rychlost nepřátel | `scripts/enemies/*.gd` (`hp`, `SPEED` …) |
| o kolik jsou nepřátelé silnější v dalším patře | `enemy.gd` → `_ready()` |
| kteří nepřátelé jsou v patře a jak často | `floor_theme.gd` → `"enemies"` |
| šance na elitního nepřítele | `floor_theme.gd` → `elite_chance()` |
| o kolik jsou bossové MK.II silnější | `boss.gd` → `pace()`, `extra()` |
| hranice známek | `stats.gd` → `LIMITS` |
| počet nepřátel v místnosti | `floor_gen.gd` → `_fill_normal()` |
| počet místností | `floor_gen.gd` → `room_count` v `generate()` |
| jak často je místnost velká | `floor_gen.gd` → `BIG_CHANCE` a `BIG_SHAPES` |
| rozložení zdí, jam a beden | `floor_gen.gd` → `LAYOUTS` (`.` podlaha, `#` zeď, `o` jáma, `x` bedna) |
| názvy, vzhled a úvodní věty pater | `floor_theme.gd` → `ALL` |
| doba nabíjení EMP | `player.gd` → `emp_recharge` |
| šance na vzácný předmět | `room.gd` → `RARE_ITEM_ROOM`, `RARE_ITEM_CRATE` |
| životy, rychlost a střelba robota | `player.gd` → `max_cells`, `speed`, `fire_delay`, `damage` |
| ceny v obchodě | `floor_gen.gd` → `_place_items()` |
| výdrž beden | `crate.gd` → `MAX_HP` |
| šance na šroub z bedny | `room.gd` → `break_crate()` |
| kolikrát se smí nabídnout stejný předmět | `items.gd` → `MAX_COPIES` |
| nový předmět | záznam v `items.gd` + účinek v `player.gd` → `apply_item()` + ikona v `assets/sprites/` + anglický název a popis v `lang.gd` |
| nový text v menu | česky v kódu + překlad do `lang.gd` → `EN` |
| výchozí klávesy a tlačítka | `controls.gd` → `DEFAULTS` |

## Garáž (úspěchy a vzhled robota)

V hlavním menu → **GARÁŽ**. Za splněné úspěchy se odemyká **jen vzhled** robota (na sílu nemá vliv, takže se nemění obtížnost). Každý hráč (1. i 2.) má svůj vzhled; tlačítkem se přepíná na další odemčenou možnost.

| Úspěch | Odměna |
|---|---|
| Poraz prvního bosse | barva Výstražná žlutá |
| Dojdi do Jádra (4. patro) | čepice Zlatá tykadla |
| Získej známku S | kov Zlato (hlava a ruce) |
| Najdi 3 tajné místnosti | barva Fialová |
| Poraz tajného bosse (PROTOTYP) | barva Prototyp (rudá) |
| Poraz celkem 10 bossů | čepice Koruna |
| Poraz bosse ve hře ve dvou | čepice Srdíčko |
| Znič celkem 1000 nepřátel | stopa Jiskry (za robotem létají jiskry v jeho barvě) |

- Když hráč úspěch splní během hry, objeví se nápis „Odemčeno v Garáži: …“ (po bossovi, na novém patře nebo po odhalení tajné místnosti); úspěchy z konce pokusu (známka, počet zničených) ukáže obrazovka konce.
- Odemčené úspěchy a vybraný vzhled se ukládají do `user://stats.cfg` (sekce `garage`), počty do sekce `stats` (`secrets_found`, `coop_boss_kills`).
- Kód: `scripts/garage.gd` (seznam úspěchů, barvy, přebarvení obrázku robota), obrazovka v `menus.gd` (`show_garage`). Čepice se kreslí přes hlavu jako další obrázek (`hats.png`) a nahradí anténu.

## Statistiky a hypotézy

Hra sama zapisuje data, která jsou potřeba k ověření [hypotéz z ideového plánu](../01-ideovy-plan/README.md#6-hypotézy).

**Kde data najdu:** `%APPDATA%\SCRAPBOT\` (složku otevře i tlačítko **Složka se statistikami** v pauze).

- `pokusy.csv` – jeden řádek = jeden pokus. Dá se otevřít v Excelu (oddělovač je středník).
- `stats.cfg` – souhrn: počet všech pokusů, kolikrát byl poražen boss, pokus, ve kterém byl boss poražen poprvé, nejhlubší patro, rekordy a součty za všechny pokusy.
- `pokusy_v01.csv`, `pokusy_v02.csv` … – data ze starších verzí. Když nová verze přidá do CSV sloupce, starý soubor odloží pod dalším volným číslem a začne nový, aby se v Excelu nepomíchaly sloupce.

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
| `zniceno` | kolik nepřátel robot zničil |
| `poskozeni` | kolik poškození robot způsobil |
| `max_dps` | nejvyšší poškození za sekundu (průměr za 2 s) |
| `presnost_pct` | kolik % střel trefilo nepřítele |
| `znamka` | celková známka pokusu (S/A/B/C/D) |

- **Hypotéza 1** (aspoň 3 pokusy za jedno hraní): nejvyšší hodnota `pokus_od_spusteni` při každém hraní.
- **Hypotéza 2** (boss poražený nejpozději ve 3. pokusu): hodnota `pokus` u prvního řádku, kde je `porazeni_bossove` aspoň 1.

> **Tip pro testování:** sloupec `pokus` počítá všechny pokusy na daném počítači. Když se u jednoho počítače vystřídá víc testerů, je potřeba před každým novým testerem složku `%APPDATA%\SCRAPBOT\` přejmenovat (nebo ji uschovat jinam), aby počítání začínalo znovu od 1.

## Známá omezení prototypu

- Hra ve dvou: 2. hráč si nemůže přemapovat klávesy; na notebooku bez numerické klávesnice potřebuje ovladač. V pauze jsou vidět jen předměty 1. hráče.
- Grafika a zvuky jsou prototypové, vygenerované skripty (viz [03 – Assety](../03-assety/README.md)).
