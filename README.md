# TrenApp

Mobilní aplikace pro komunikaci a sledování tréninků ve sportovním oddíle. Projekt je vytvořen jako závěrečná maturitní práce pro obor Informační technologie.

## 1. Popis projektu

TrenApp propojuje trenéry a hráče sportovního oddílu v jedné aplikaci. Trenér si v aplikaci založí tým, pozve do něj hráče pomocí krátkého kódu a následně zadává tréninky na konkrétní den a čas – buď společné pro celý tým, nebo individuální pro jednotlivé hráče.

Hráčům se zadané tréninky zobrazí v kalendáři. U společného tréninku hráč odpoví, jestli přijde (**BUDU / NEBUDU**), u individuálního tréninku se sleduje, jestli ho splnil. Hráči si navíc mohou zaznamenávat běžecké tréninky pomocí GPS a aplikace jim notifikací připomíná nadcházející akce.

Cílem projektu je nahradit roztříštěnou komunikaci přes různé chaty a tabulky jedním přehledným nástrojem, který může využít libovolný menší sportovní klub nebo oddíl.

Aplikace je postavena na frameworku Flutter a jako backend využívá služby Firebase (autentizace a databáze Cloud Firestore).

## 2. Hlavní funkce

### Uživatel (bez týmu)

Uživatel může:

- vytvořit účet pomocí jména, e-mailu a hesla,
- přihlásit se e-mailem nebo účtem Google (jméno se převezme z Google účtu),
- změnit své jméno, které se ostatním zobrazuje místo e-mailu,
- přepnout vzhled aplikace na světlý nebo tmavý režim (nebo podle nastavení telefonu),
- založit nový tým (stane se jeho trenérem),
- připojit se k existujícímu týmu pomocí kódu (stane se hráčem),
- odhlásit se,
- smazat svůj účet i se svými daty (správce týmu musí nejdřív předat vedení, nebo tým zrušit).

### Hráč

Hráč může:

- zobrazit seznam svých týmů,
- zobrazit soupisku týmu,
- zobrazit své tréninky v kalendáři,
- u společného tréninku odpovědět **BUDU / NEBUDU**,
- označit individuální trénink jako splněný,
- dostávat připomínky – hodinu před tréninkem nebo zápasem a den předem, když ještě neodpověděl BUDU / NEBUDU,
- na obrazovce Oznámení vidět akce ze všech týmů, na které ještě neodpověděl, a program na dnes a zítra,
- zaznamenat běžecký trénink pomocí GPS,
- prohlížet minulé tréninky v kalendáři (svoje odpovědi, splněné tréninky a zaznamenané běhy).

### Trenér

Trenér má rozšířená oprávnění v rámci svého týmu:

- zobrazit a sdílet pozvánkový kód týmu,
- odebírat hráče z týmu,
- zadávat společné tréninky pro celý tým (den, čas, místo, popis),
- zadávat individuální tréninky pro vybrané hráče (nebo všechny najednou),
- zadávat zápasy celého týmu,
- upravovat a rušit zadané tréninky a zápasy,
- vidět, kdo na společný trénink nebo zápas přijde a kdo ne,
- sledovat plnění individuálních tréninků,
- vidět zaznamenané běhy hráčů (mapa trasy, čas, vzdálenost, tempo),
- dostávat připomínku hodinu před společným tréninkem nebo zápasem.

### Správce týmu

Kdo tým založí, stane se jeho správcem. Správce má všechna oprávnění trenéra a navíc může:

- povyšovat hráče na trenéry a trenéry měnit na hráče nebo odebírat z týmu,
- předat vedení týmu jinému členovi (hráč se tím zároveň stane trenérem),
- vytvořit nový pozvánkový kód (starý přestane platit),
- zrušit celý tým.

## 3. Týmy a role

Uživatel může být členem libovolného počtu týmů a v každém z nich může mít jinou roli. Role se proto neukládá k uživateli globálně, ale vždy ve vazbě na konkrétní tým.

- **Správce** – kdo tým založil, nebo komu bylo vedení předáno. Každý tým má právě jednoho správce a ten je vždy zároveň trenérem.
- **Trenér** – zadává tréninky a spravuje hráče. Trenéra jmenuje správce.
- **Hráč** – běžný člen týmu. Každý, kdo se připojí pomocí kódu, je nejprve hráčem.

Pravidla týmů:

- název týmu musí být unikátní – nerozlišují se mezery navíc ani velká a malá písmena A–Z (písmena s diakritikou se rozlišují, „ČEZ“ a „čez“ jsou dva týmy); hlídá to přímo databáze, protože upravený název je zároveň ID dokumentu týmu,
- k týmu se jde připojit jen se správným pozvánkovým kódem – kód ověřují bezpečnostní pravidla, samotná znalost ID týmu nestačí,
- každý tým má unikátní osmimístný pozvánkový kód (bez snadno zaměnitelných znaků jako 0/O nebo 1/I),
- správce může kód kdykoli vyměnit za nový – starý kód přestane platit a nikdo se s ním už nepřipojí (hodí se, když kód unikne, nebo když se odebraný hráč nemá mít jak vrátit); členové týmu v něm zůstanou,
- správce týmu nelze změnit na hráče ani odebrat – tým tak nikdy nezůstane bez někoho, kdo ho spravuje,
- správce může vedení předat jinému členovi týmu (původní správce zůstane trenérem),
- zrušit tým může jen správce.

## 4. Tréninky

Tréninky zadává trenér. Každý trénink je naplánovaný na konkrétní den a čas a je jednoho ze dvou druhů:

- **Společný trénink** – platí pro celý tým (např. týmový trénink na hřišti).
- **Individuální trénink** – zadaný vybraným hráčům (např. běh, posilování). Trenér při zadávání zaškrtne buď všechny hráče, nebo jen ty, pro které má trénink platit. Kalendář se tak může pro každého hráče lišit.

Stejným formulářem zadává trenér i **zápas** (třetí volba vedle Společný / Individuální). Zápas funguje stejně jako společný trénink – platí pro celý tým a hráči odpovídají BUDU / NEBUDU –, jen se u něj nevybírá typ tréninku. V kalendáři má vlastní oranžový štítek **Zápas** a ikonu poháru, aby byl na první pohled odlišený od tréninků.

Každý trénink obsahuje:

- druh (společný / individuální),
- název,
- typ tréninku,
- datum,
- čas začátku (a případně konce),
- místo (u společného tréninku),
- popis / zadání od trenéra,
- hráče, kterým je určen (u individuálního tréninku).

Typy tréninků:

- Běh
- Silový trénink
- Technický trénink
- Regenerace
- Ostatní

Typy tréninků bude možné v budoucnu rozšířit podle potřeby.

## 5. Kalendář a účast

Všechny tréninky se hráčům zobrazí v kalendáři – společné tréninky celého týmu i individuální tréninky zadané přímo jim. Hráč tak má na jednom místě přehled, co ho v jaký den čeká.

Detail týmu má tři záložky:

- **Přehled** – hlavička týmu (role, počet hráčů a trenérů, u trenéra pozvánkový kód), nejbližší akce s odpočtem („za 2 h 15 min“) a tlačítky BUDU / NEBUDU, tři čísla za tento týden (počet akcí, u trenéra potvrzená účast v %, u hráče počet odpovědí, a splněné individuální tréninky) a další nejbližší akce.
- **Kalendář** – týdenní pás Po–Ne s barevnými tečkami za akce (indigo = společný trénink, zelenomodrá = individuální, oranžová = zápas), filtr podle druhu akce a časová osa celého týdne. Šipkami se přepíná týden (i do minulosti), klepnutí na den posune časovou osu na ten den.
- **Tým** – soupiska rozdělená na trenéry a hráče a u trenéra karta s pozvánkovým kódem.

Trenér přidává tréninky a zápasy tlačítkem **Přidat** na Přehledu a v Kalendáři.

### Společný trénink – docházka

U společného tréninku hráč odpovídá, jestli přijde:

- **BUDU** – hráč na trénink přijde.
- **NEBUDU** – hráč na trénink nepřijde.

Dokud hráč neodpoví, je u něj trénink označený jako **bez odpovědi**. Trenér u každého společného tréninku vidí, kolik hráčů a kteří konkrétně přijdou, nepřijdou nebo ještě neodpověděli.

### Individuální trénink – plnění

Individuální trénink má jeden ze stavů:

- **Naplánovaný** – trénink čeká na splnění.
- **Splněný** – hráč trénink odcvičil.
- **Nesplněný** – termín tréninku uplynul a trénink nebyl splněn.

Individuální trénink jde splnit do konce dne, na který je zadaný. Hráč ho označí jako splněný ručně, u tréninku typu **Běh** je navíc tlačítko **Začít běh**, které otevře obrazovku pro záznam běhu pomocí GPS (podobně jako aplikace Adidas Running). Trenér tak má přehled o tom, jak jednotliví hráči plní zadané tréninky.

### Záznam běhu (GPS)

```
[Start] → BĚŽÍ: čas, vzdálenost, tempo   [Pauza] [Ukončit]
          PAUZA: hodnoty stojí           [Pokračovat] [Ukončit]
          DOKONČENO: souhrn              [Zahodit] [Uložit běh]
```

- Aplikace měří **aktivní čas** (bez pauz), **vzdálenost** a průměrné **tempo** (např. „5:27 /km“). Body s přesností horší než 25 m zahazuje, protože GPS občas „skáče“.
- Běh se zaznamenává i se **zhasnutým displejem**: na Androidu běží služba na popředí s notifikací „Záznam běhu“.
- Po **pauze** začíná nový úsek a vzdálenost přes pauzu se nepočítá.
- Funguje i **bez internetu**: GPS signál internet nepotřebuje. Uložený běh se zapíše do telefonu (offline cache Firestore) a sám se odešle, až bude připojení. Trénink se hned přepne na „Splněný“.
- Rozběhnutý běh je do uložení jen v paměti. Když aplikace spadne, běh se ztratí.
- **Trenér** v detailu tréninku klepne na hráče a uvidí **mapu trasy** (OpenStreetMap) a údaje o běhu.
- **Hráč** vidí svůj běh přímo v detailu tréninku.
- **Zrušit splnění** smaže i záznam běhu.
- Ruční „Splněno“ zůstává, např. pro běh bez telefonu.

### Připomínky (notifikace)

Aplikace připomíná nadcházející akce notifikací v telefonu (jen Android):

- **Hodinu před začátkem** tréninku nebo zápasu – např. „Za hodinu: Trénink“ s časem, názvem týmu a místem. Hráči nepřijde, když odpověděl NEBUDU nebo už individuální trénink splnil. Trenér ji dostane u společných tréninků a zápasů svého týmu.
- **Den před** společným tréninkem nebo zápasem, na který hráč ještě neodpověděl – „Zítra: Trénink … přijdeš? Odpověz BUDU / NEBUDU.“

Jak to funguje:

- Notifikace plánuje přímo telefon (lokální notifikace), aplikace k tomu nepotřebuje server ani push zprávy. Dokud je uživatel přihlášený a aplikace běží, sleduje jeho týmy a nadcházející akce a po každé změně (nová nebo přesunutá akce, odpověď, splnění, odchod z týmu) připomínky naplánuje znovu. Když hráč odpoví BUDU / NEBUDU, připomínka „den předem“ se tak sama zruší.
- Naplánované připomínky zobrazí Android i se zavřenou aplikací, bez internetu i po restartu telefonu. Najednou se plánuje nejvýše 50 nejbližších připomínek.
- Při prvním přihlášení se Android 13+ zeptá, jestli smí aplikace posílat notifikace. Oba druhy připomínek jdou v nastavení telefonu vypnout zvlášť (kanály „Začátek akce“ a „Chybějící odpověď“).
- Po odhlášení (i po smazání účtu) se všechny připomínky zruší, aby nechodily dalšímu uživateli telefonu.
- Omezení: o akci, kterou trenér přidá, když má hráč aplikaci zavřenou, se hráčův telefon dozví až při dalším otevření aplikace. Okamžité upozornění by vyžadovalo push notifikace (Firebase Cloud Messaging) a serverovou funkci, která by je odesílala.

### Obrazovka Oznámení

Záložka **Oznámení** ve spodní liště ukazuje akce ze všech týmů uživatele, na které připomínky upozorňují:

- **Čeká na tvou odpověď** – všechny nadcházející společné tréninky a zápasy, na které hráč ještě neodpověděl. BUDU / NEBUDU jde zvolit přímo na kartě a akce se pak přesune do „Dnes a zítra“, nebo zmizí.
- **Dnes a zítra** – ostatní akce na dnešek a zítřek, které ještě neskončily (individuální trénink z rána jde splnit až do konce dne). Trenér tu u svých akcí vidí souhrn odpovědí.

Karty jsou stejné jako v kalendáři, navíc mají nahoře den a název týmu. Klepnutí otevře detail akce. Akce ze všech týmů načítá `TrainingService.streamMyUpcoming()` – stejný stream používá i plánování připomínek, takže obrazovka a notifikace ukazují vždy totéž.

## 6. Technologie

Projekt je vytvořen pomocí těchto technologií:

### Aplikace

- Dart
- Flutter
- Material Design 3

### Backend

- Firebase Authentication (e-mail/heslo, Google Sign-In)
- Cloud Firestore
- Firestore Security Rules

### GPS a mapy

- geolocator – poloha zařízení a služba na popředí pro záznam se zhasnutým displejem
- flutter_map + latlong2 – mapa trasy běhu s podkladem OpenStreetMap (bez API klíče)

### Notifikace

- flutter_local_notifications – připomínky tréninků naplánované přímo v telefonu
- timezone – čas naplánované notifikace

### Vzhled

- Material Design 3 – vlastní světlé a tmavé téma v jednom souboru (`lib/theme/app_theme.dart`)
- shared_preferences – zapamatování zvoleného režimu (světlý / tmavý / podle systému) v telefonu

### Další technologie

- connectivity_plus – zjištění, jestli je telefon připojený (pruh „Jste offline“)
- Firebase CLI
- FlutterFire CLI

## 7. Struktura projektu

```
TrenApp/
│
├── pubspec.yaml
├── README.md
├── .gitignore
├── analysis_options.yaml
│
├── firebase.json
├── .firebaserc
├── firestore.rules
├── firestore.indexes.json
│
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart        (generuje FlutterFire CLI, není v gitu)
│   │
│   ├── screens/
│   │   ├── root_gate.dart           – rozcestník podle stavu přihlášení
│   │   ├── login_screen.dart        – přihlášení a registrace
│   │   ├── name_setup_screen.dart   – zadání jména po prvním přihlášení
│   │   ├── team_setup_screen.dart   – založení týmu / připojení kódem
│   │   ├── home_screen.dart         – přehled týmů uživatele
│   │   ├── team_detail_screen.dart  – detail týmu se záložkami Přehled / Kalendář / Tým
│   │   ├── team_overview_tab.dart   – záložka Přehled (nejbližší akce, čísla za týden)
│   │   ├── team_calendar_tab.dart   – záložka Kalendář (týdenní pás a časová osa)
│   │   ├── team_roster_tab.dart     – záložka Tým (soupiska a správa členů)
│   │   ├── training_detail_screen.dart – detail tréninku a přehled odpovědí
│   │   ├── training_form_screen.dart – zadání / úprava tréninku (trenér)
│   │   ├── run_screen.dart          – záznam běhu přes GPS
│   │   ├── run_detail_screen.dart   – mapa trasy a údaje o běhu
│   │   ├── notifications_screen.dart – oznámení (akce bez odpovědi, dnes a zítra)
│   │   ├── account_settings_screen.dart – nastavení účtu (jméno, heslo, vzhled, odhlášení)
│   │   └── delete_account_dialog.dart – smazání účtu (upozornění pro správce týmu)
│   │
│   ├── services/
│   │   ├── auth_service.dart        – přihlášení, registrace, správa účtu
│   │   ├── team_service.dart        – práce s týmy a členy
│   │   ├── training_service.dart    – tréninky a odpovědi hráčů
│   │   ├── run_service.dart         – běh: oprávnění k poloze, GPS, uložení
│   │   ├── run_tracker.dart         – výpočet času, vzdálenosti a trasy běhu
│   │   ├── reminder_service.dart    – připomínky tréninků (notifikace v telefonu)
│   │   └── network_status.dart      – sledování připojení (offline / online)
│   │
│   ├── theme/
│   │   └── app_theme.dart           – barvy, světlé a tmavé téma, volba režimu
│   │
│   ├── utils/
│   │   ├── date_format.dart         – české formátování data a času, odpočet do akce
│   │   ├── plural.dart              – české tvary slov podle počtu (1 hráč, 2 hráči, 5 hráčů)
│   │   ├── run_format.dart          – formátování času, vzdálenosti a tempa běhu
│   │   ├── error_text.dart          – české chybové hlášky pro uživatele
│   │   └── firestore_write.dart     – čekání na potvrzení zápisu (i bez internetu)
│   │
│   └── widgets/
│       ├── account_actions.dart     – tlačítko odhlášení v horní liště
│       ├── app_bottom_bar.dart      – spodní navigační lišta (Domů, Oznámení, Účet)
│       ├── offline_banner.dart      – pruh „Jste offline“ nad spodní lištou
│       ├── training_widgets.dart    – karta tréninku, BUDU / NEBUDU, stavy
│       ├── week_strip.dart          – týdenní pás s tečkami za akce
│       ├── run_widgets.dart         – mapa trasy a údaje o běhu
│       ├── common.dart              – nadpis sekce, ikona role, potvrzovací dialog
│       └── empty_state.dart         – prázdný stav obrazovky (ikona, nadpis, text)
│
├── test/                        – testy aplikace (flutter test)
│
├── firestore_tests/             – testy bezpečnostních pravidel (Firebase Emulator)
│
├── android/
├── ios/                         (bez nastavení Firebase – aplikace je pro Android)
└── web/
```

## 8. Databázový model

Aplikace využívá dokumentovou databázi Cloud Firestore. Data jsou uložena v kolekcích a podkolekcích.

### users/{uid}

Uživatel systému.

Obsahuje:

- jméno (zobrazuje se v aplikaci místo e-mailu)
- datum registrace

E-mail se sem neukládá – přihlášení i obnova hesla používají e-mail z účtu ve Firebase Authentication. Profil `users/{uid}` čte jen uživatel sám – ostatním se jméno zobrazuje z kopie na soupisce týmu.

Při smazání účtu se smaže profil, členství ve všech týmech (soupiska i přehled týmů) a záznamy běhů. Odpovědi BUDU / NEBUDU v trénincích zůstanou, ale nikde se neukazují – aplikace počítá jen odpovědi současných členů týmu.

### users/{uid}/teams/{teamId}

Přehled týmů daného uživatele (pro rychlé načtení na hlavní obrazovce).

Obsahuje:

- ID týmu
- název týmu
- roli uživatele v týmu
- pozvánkový kód (pouze u trenéra – dostane ho zakladatel týmu, každý povýšený trenér a při výměně kódu všichni trenéři)
- datum připojení

### teams/{teamId}

Tým. ID dokumentu je upravený název týmu (bez mezer navíc, písmena A–Z malá), např. „SFC Praha“ → `sfc praha` – díky tomu databáze sama hlídá, že dva týmy nemají stejný název.

Obsahuje:

- název
- pozvánkový kód
- správce (`ownerUid`) – kdo tým aktuálně vede (po založení ten, kdo tým založil)
- datum vytvoření

### teams/{teamId}/members/{uid}

Soupiska týmu.

Obsahuje:

- ID uživatele
- jméno (kopie z users/{uid}, při změně jména se aktualizuje ve všech týmech)
- roli (trenér / hráč)
- u hráče kód, kterým se připojil (`joinCode`) – pravidla ho při připojení porovnají s kódem týmu
- datum připojení

E-mail se do soupisky neukládá – soupisku čtou všichni členové týmu a pravidla nejdou omezit na jednotlivá pole dokumentu.

### team_codes/{code}

Mapování pozvánkového kódu na tým. ID dokumentu je přímo kód, díky čemuž se k týmu může připojit i uživatel, který zatím není jeho členem.

Obsahuje:

- ID týmu
- název týmu

### teams/{teamId}/trainings/{trainingId}

Trénink zadaný trenérem.

Obsahuje:

- druh (`team` – společný / `individual` – individuální)
- název
- typ tréninku (`run`, `strength`, `technique`, `recovery`, `other`), u zápasu `match` – zápas je vždy druhu `team`, což hlídají i bezpečnostní pravidla
- datum a čas začátku / konce
- místo (pouze u společného tréninku)
- popis
- seznam hráčů, kterým je trénink zadaný (pouze u individuálního tréninku)
- odpovědi hráčů – mapa `uid -> odpověď`: `yes` / `no` (BUDU / NEBUDU u společného tréninku) nebo `done` (splněno u individuálního tréninku)
- autora (trenéra)
- datum vytvoření

Odpovědi jsou přímo v dokumentu tréninku, aby trenér viděl přehled účasti celého kalendáře bez dalšího čtení pro každý trénink. Bezpečnostní pravidla hráči dovolí změnit jen jeho vlastní odpověď. Stav individuálního tréninku se neukládá zvlášť – „splněný“ je odpověď `done`, „nesplněný“ znamená, že den tréninku uplynul bez splnění.

Hráč smí číst jen společné tréninky a individuální tréninky zadané jemu. Aplikace proto pro hráče posílá dva dotazy (podle druhu tréninku a podle seznamu hráčů), které potřebují složené indexy definované v `firestore.indexes.json`.

### teams/{teamId}/trainings/{trainingId}/runs/{uid}

GPS záznam běhu hráče. ID dokumentu je uid hráče, takže na jeden trénink má hráč nejvýš jeden běh – nový přepíše starý.

Obsahuje:

- začátek a konec běhu (`startedAt`, `endedAt`)
- aktivní čas bez pauz v sekundách (`durationSeconds`)
- vzdálenost v metrech (`distanceMeters`)
- body trasy (`points`) – seznam `{lat, lng, t, s}`, kde `t` jsou sekundy aktivního času od startu a `s` číslo úseku (0, 1, 2… po každé pauze)

Firestore nepodporuje pole polí, proto jsou úseky trasy jeden plochý seznam bodů s číslem úseku, ne seznam seznamů. Hodina běhu je zhruba 2 000 bodů (asi 100 KB), limit dokumentu je 1 MB. Běh se ukládá v jedné dávce spolu s odpovědí `done` v tréninku. Při smazání tréninku nebo týmu aplikace běhy maže sama, protože Firestore podkolekce automaticky nemaže.

Běh vidí jen hráč sám a trenéři týmu. Uložit ho smí jen hráč, kterému je trénink zadaný. Trenér v seznamu hráčů běhy předem nenačítá (každý nese celou trasu), načte se až ten, na který klepne.

## 9. Uživatelské role

Aplikace využívá systém oprávnění vázaný na konkrétní tým.

```
  založí tým ───────────────▶ Správce   (v týmu právě jeden, vždy i trenér)
  připojí se kódem ─────────▶ Hráč
  správce povýší hráče ─────▶ Trenér
  správce předá vedení ─────▶ nový Správce (původní zůstane trenérem)
```

| Oprávnění | Správce | Trenér | Hráč |
|---|:---:|:---:|:---:|
| vidět soupisku a kalendář | ✓ | ✓ | ✓ |
| odpovídat BUDU / NEBUDU, plnit individuální tréninky | – | – | ✓ |
| zaznamenat běh přes GPS a vidět svůj běh | – | – | ✓ |
| zadávat, upravovat a rušit tréninky, vidět účast | ✓ | ✓ | – |
| vidět běhy hráčů (mapa trasy, čas, tempo) | ✓ | ✓ | – |
| sdílet pozvánkový kód, odebírat hráče | ✓ | ✓ | – |
| jmenovat trenéry, měnit je na hráče a odebírat | ✓ | – | – |
| předat vedení týmu, vytvořit nový kód, zrušit tým | ✓ | – | – |

Hráč nemá přístup ke správě týmu, nemůže zadávat tréninky a nevidí individuální tréninky ostatních hráčů. Všechna oprávnění vynucují Firestore Security Rules a ověřují je automatické testy (kapitola 16).

## 10. Hlavní obrazovka

Po přihlášení je uživatel přesměrován podle svého stavu:

- nepřihlášený uživatel → přihlašovací obrazovka,
- přihlášený uživatel bez jména → zadání jména,
- přihlášený uživatel → přehled týmů (uživatel bez týmu tam vidí výzvu a tlačítkem **Přidat tým** založí tým nebo se připojí kódem).

Hlavní obrazovka (**Domů**) zobrazuje:

- pozdrav se jménem uživatele a počtem jeho týmů,
- seznam týmů uživatele a jeho roli v nich (trenér vidí i pozvánkový kód, který jde jedním klepnutím zkopírovat),
- tlačítko **Přidat tým** (založení týmu nebo připojení kódem).

Klepnutím na tým se otevře jeho detail se záložkami Přehled / Kalendář / Tým (kapitola 5) – tam je nejbližší akce, u trenéra počty odpovědí a plnění individuálních tréninků. Akce ze všech týmů, na které hráč ještě neodpověděl, ukazuje obrazovka **Oznámení**.

Spodní lišta přepíná mezi obrazovkami **Domů**, **Oznámení** a **Účet** (nastavení účtu). Bez připojení k internetu se nad ní ukáže pruh „Jste offline“ – aplikace pak ukazuje data uložená v telefonu a změny odešle po připojení.

## 11. Statistiky

Aplikace zobrazuje základní statistiky na záložce **Přehled** v detailu týmu – tři čísla za aktuální týden:

- **počet akcí** v týdnu,
- **trenér:** potvrzená účast v % (kolik odpovědí BUDU ze všech možných u společných akcí), **hráč:** na kolik společných akcí už odpověděl,
- **splněné individuální tréninky** (trenér za všechny hráče, hráč svoje).

U každého zaznamenaného běhu aplikace ukazuje aktivní čas, vzdálenost a průměrné tempo. Podrobnější statistiky (docházka jednotlivých hráčů, měsíční přehledy, celková uběhnutá vzdálenost, grafy) zatím nejsou – jsou v kapitole 18 Možná rozšíření.

## 12. Komunikace

Komunikace mezi trenérem a hráči probíhá přímo přes tréninky:

- trenér zadá akci s časem, místem a popisem a hráči ji hned uvidí v kalendáři (změny se zobrazují v reálném čase přes Firestore streamy),
- hráč odpoví BUDU / NEBUDU nebo označí trénink jako splněný a trenér hned vidí, kdo přijde, kdo ne a kdo ještě neodpověděl,
- aplikace hráčům připomíná akce notifikací (hodinu předem, den předem bez odpovědi) a obrazovka Oznámení ukazuje, na co ještě neodpověděli.

Chat (psaní zpráv mezi trenérem a hráči) v aplikaci zatím není – je v kapitole 18 Možná rozšíření.

## 13. Firebase

Aplikace nemá vlastní server – veškerou logiku na straně backendu zajišťují služby Firebase.

- **Firebase Authentication** – registrace a přihlášení uživatelů,
- **Cloud Firestore** – ukládání dat a jejich synchronizace v reálném čase,
- **Firestore Security Rules** – kontrola oprávnění přímo na straně databáze.

Příklad dokumentu člena týmu:

```json
{
    "uid": "a1B2c3D4",
    "name": "Jan Novák",
    "role": "player",
    "joinedAt": "2026-09-15T18:30:00Z"
}
```

## 14. Bezpečnost

Aplikace obsahuje základní bezpečnostní prvky:

- přihlašování uživatelů přes Firebase Authentication,
- bezpečné ukládání hesel (zajišťuje Firebase),
- oprávnění vynucená Firestore Security Rules, nikoli jen v aplikaci,
- přístup k datům týmu pouze pro jeho členy,
- úpravy týmu a soupisky pouze pro trenéry,
- zákaz hromadného vypsání pozvánkových kódů; připojení k týmu jen se správným kódem ověřeným pravidly,
- správce může kód vyměnit za nový, když unikne – starý kód přestane platit (i pro odebrané hráče, kteří ho znají),
- ochrana správce týmu před odebráním nebo degradací; předat vedení a zrušit tým smí jen správce,
- trenér smí jinému členovi smazat záznam v přehledu týmů jen spolu s jeho členstvím – nemůže tak nikomu (ani správci) tým „schovat“,
- profil uživatele (`users/{uid}`) čte jen on sám – seznam všech uživatelů aplikace nejde vypsat,
- smazání účtu je potřeba potvrdit heslem nebo výběrem Google účtu; s účtem se smažou i jeho data (profil, členství v týmech, záznamy běhů) a správce týmu musí vedení nejdřív předat, nebo tým zrušit – tým tak nezůstane bez správce,
- název týmu nejde po založení měnit,
- validace vstupních údajů v aplikaci i v pravidlech (např. jméno musí být text o 1–40 znacích – jinak by šlo uložit třeba číslo a ostatním členům by se detail týmu nezobrazil).

## 15. Instalace

### Požadavky

Pro spuštění projektu je potřeba:

- Flutter SDK (Dart 3.12 nebo novější)
- Git
- Android Studio (Android SDK a emulátor) – aplikace je určená pro Android
- Firebase projekt
- Firebase CLI a FlutterFire CLI

### Klonování projektu

```
git clone https://github.com/matejko4/TrenApp.git
cd TrenApp
```

### Instalace závislostí

```
flutter pub get
```

### Napojení na Firebase

Soubory `lib/firebase_options.dart` a `android/app/google-services.json` nejsou součástí repozitáře, je potřeba je vygenerovat:

```
dart pub global activate flutterfire_cli
flutterfire configure
```

### Podpisový klíč (Google přihlášení)

Přihlášení přes Google funguje jen pro aplikaci podepsanou klíčem, jehož otisk SHA-1 je zaregistrovaný ve Firebase (Nastavení projektu → Android aplikace → otisky). Aby byl otisk na každém počítači stejný, podepisuje se aplikace společným klíčem `android/app/trenapp.keystore`, jehož cestu a hesla obsahuje `android/key.properties`:

```
storePassword=<heslo ke klíči>
keyPassword=<heslo k aliasu>
keyAlias=<alias>
storeFile=trenapp.keystore
```

Klíč ani `key.properties` nejsou v repozitáři (viz `android/.gitignore`) a nesmí se nikdy nahrát na GitHub. Na nový počítač se po naklonování projektu nakopírují ze zálohy (např. flashdisku) spolu se soubory Firebase:

| Soubor | Umístění v projektu |
|---|---|
| `trenapp.keystore` | `android/app/` |
| `key.properties` | `android/` |
| `google-services.json` | `android/app/` |
| `firebase_options.dart` | `lib/` |

Když `key.properties` chybí, aplikace se podepíše výchozím debug klíčem daného počítače – sestaví se, ale Google přihlášení na ní fungovat nebude.

### Nasazení bezpečnostních pravidel a indexů

```
firebase deploy --only firestore
```

Nasadí bezpečnostní pravidla (`firestore.rules`) i složené indexy (`firestore.indexes.json`), které potřebuje kalendář tréninků. Vytvoření indexů může po nasazení trvat několik minut.

### Spuštění aplikace

```
flutter run
```

Aplikace se spustí na připojeném zařízení nebo emulátoru.

## 16. Testování

Projekt se testuje ručně na telefonu nebo emulátoru a automatickými testy.

Ručně se testují tyto scénáře:

- registrace uživatele (včetně jména),
- změna jména a jeho zobrazení na soupisce týmu,
- přihlášení e-mailem a účtem Google,
- odhlášení,
- smazání účtu (i upozornění pro správce týmu),
- založení týmu,
- připojení k týmu pomocí kódu,
- změna role člena,
- odebrání člena a zrušení týmu,
- oprávnění jednotlivých rolí (Firestore Security Rules),
- zadání společného a individuálního tréninku a zápasu,
- zobrazení tréninků v kalendáři,
- odpověď BUDU / NEBUDU a přehled účasti u trenéra,
- připomínky hodinu před akcí a den předem bez odpovědi (i jejich zrušení po odpovědi a po odhlášení),
- obrazovka Oznámení (akce bez odpovědi ze všech týmů, program na dnes a zítra),
- změna stavu individuálního tréninku (naplánovaný / splněný / nesplněný),
- záznam GPS tréninku a zobrazení trasy u trenéra,
- práce bez internetu (pruh „Jste offline“, odeslání změn po připojení).

### Automatické testy

Projekt má dvě sady automatických testů.

**Testy bezpečnostních pravidel** (`firestore_tests/rules.test.js`, 81 testů) ověřují `firestore.rules` proti lokálnímu Firebase Emulatoru – skutečná databáze se nepoužívá. Každý test provede jednu operaci jako konkrétní uživatel (správce, trenér, hráč, nečlen týmu, nepřihlášený) a ověří, že ji pravidla povolí, nebo zamítnou. Pokrývají například:

- hráč si nemůže sám změnit roli na trenéra ani se připojit rovnou jako trenér,
- bez správného kódu se do týmu nikdo nepřipojí – ani odebraný hráč, který ID týmu zná,
- druhý tým se stejným názvem nejde založit a ID týmu musí odpovídat jeho názvu,
- trenéry jmenuje, mění na hráče a odebírá jen správce; trenér smí odebrat jen hráče,
- správce týmu nejde změnit na hráče ani odebrat; vedení předá a tým zruší jen on,
- vedení jde předat jen členovi týmu, který je (nebo se stejnou dávkou stane) trenérem,
- název týmu nejde po založení přepsat a kód ani správce nezmění jinak než výměnou i v `team_codes`,
- profil uživatele přečte a smaže jen on sám,
- člen smí z týmu odejít sám (smazání účtu), správce až po předání vedení,
- nečlen nevidí tým, soupisku ani tréninky; pozvánkové kódy nejde hromadně vypsat,
- tým se zakládá v jedné dávce (tým, kód, členství správce) a kód nejde vytvořit pro cizí tým,
- hráč vidí jen společné tréninky a individuální tréninky zadané jemu; zápas jde zadat jen pro celý tým,
- hráč smí změnit jen svou odpověď (BUDU / NEBUDU u společného, splněno u individuálního tréninku),
- běh uloží jen hráč, kterému je trénink zadaný, s platnými údaji (celá čísla, časy, seznam bodů); vidí ho jen on a trenéři; „Zrušit splnění“, smazání tréninku i zrušení týmu smažou i běhy,
- založení týmu, připojení kódem, změna role, odebrání člena i zrušení týmu projdou ve stejné podobě, v jaké je zapisuje aplikace.

Spuštění (potřebuje Node.js, Javu 21+ a Firebase CLI; první spuštění stáhne emulátor):

```
cd firestore_tests
npm install
npm test
```

**Testy aplikace** (`test/`) ověřují logiku bez připojení k Firebase: formátování data a času, stavy tréninku (naplánovaný / splněný / nesplněný, do kdy jde odpovídat) a souhrn odpovědí, který vidí trenér v kalendáři, a záznam běhu – výpočet aktivního času bez pauz, vzdálenosti po úsecích, zahazování nepřesných bodů GPS a formátování času, vzdálenosti a tempa. Dále týdenní pás v kalendáři (tečky za akce, přepínání týdnů), odpočet do akce („za 2 h 15 min“), české tvary slov podle počtu („1 hráč / 2 hráči / 5 hráčů“), připomínky – komu a kdy se naplánují (po odpovědi NEBUDU nebo splnění už ne, trenér jen hodinu předem) a jaký mají text – a rozdělení akcí na obrazovce Oznámení („Čeká na tvou odpověď“ / „Dnes a zítra“).

```
flutter test
```

## 17. Cíl projektu

Hlavním cílem projektu je vytvořit funkční mobilní aplikaci, která usnadní komunikaci a plánování tréninků ve sportovním oddíle.

Projekt má zároveň demonstrovat znalosti získané během studia oboru Informační technologie, především:

- programování,
- objektově orientovaného programování,
- vývoje mobilních aplikací,
- databází (NoSQL),
- cloudových služeb,
- práce s geolokací,
- verzovacích systémů,
- základů kybernetické bezpečnosti.

## 18. Možná rozšíření

Funkce, které v aktuální verzi nejsou a o které by šlo aplikaci rozšířit:

- chat týmu – zprávy mezi trenérem a hráči v reálném čase,
- podrobnější statistiky – docházka jednotlivých hráčů, měsíční přehledy,statistiky v profilu hráče, porovnání hráčů, grafy,
- push notifikace (např. o novém tréninku hned po zadání) – připomínky hodinu předem a chybějící odpovědi už aplikace plánuje přímo v telefonu,
- opakované tréninky (např. každé úterý a čtvrtek),
- důvod omluvy u odpovědi NEBUDU,
- profilové fotky,
- export tréninků do GPX / CSV,
- propojení s chytrými hodinkami,
- verze pro iOS,
- více jazyků.

## 19. Harmonogram

### Září

- analýza požadavků
- návrh aplikace
- návrh databáze
- vytvoření Flutter projektu a napojení na Firebase
- registrace a přihlášení (e-mail, Google)
- systém týmů a rolí
- správa členů týmu

### Říjen

- zadávání společných a individuálních tréninků
- kalendář tréninků
- odpovědi BUDU / NEBUDU a přehled účasti
- stavy individuálních tréninků

### Listopad

- GPS záznam běžeckého tréninku
- zobrazení trasy na mapě
- chat týmu – nestihl se, přesunut do možných rozšíření (kapitola 18)
- hlavní obrazovka
- statistiky – hotová jen základní čísla za týden na Přehledu týmu (kapitola 11)
- testování

### Prosinec

- opravy chyb
- optimalizace
- dokončení vzhledu
- dokumentace
- uživatelská příručka
- příprava prezentace a obhajoby

## 20. Výsledek

Výsledkem projektu je mobilní aplikace pro Android, která sportovnímu oddílu umožňuje spravovat týmy a role jejich členů, plánovat společné i individuální tréninky a zápasy v kalendáři, sledovat docházku a plnění tréninků, zaznamenávat běhy přes GPS a připomínat hráčům nadcházející akce. Funguje i bez internetu – změny se odešlou po připojení.

Aplikace je použitelná například pro školní sportovní kroužek nebo menší sportovní klub.

## 21. Zdroje a dokumentace

Při vývoji aplikace jsem vycházel z oficiálních dokumentací a návodů.

### Flutter a Dart

- [Flutter – dokumentace](https://docs.flutter.dev) – základ celé aplikace
- [Flutter – nastavení vývoje pro Android](https://docs.flutter.dev/platform-integration/android/setup)
- [Flutter Cookbook](https://docs.flutter.dev/cookbook) – hotové ukázky běžných úloh (formuláře, navigace, seznamy)
- [Flutter – navigace mezi obrazovkami](https://docs.flutter.dev/ui/navigation) – `Navigator.push`, `pushAndRemoveUntil`
- [Flutter – Material widgety](https://docs.flutter.dev/ui/widgets/material) – `Scaffold`, `AppBar`, `ListTile`, `AlertDialog`
- [Flutter – internacionalizace](https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization) – české texty systémových widgetů (výběr data a času)
- [StreamBuilder (API)](https://api.flutter.dev/flutter/widgets/StreamBuilder-class.html) – živé zobrazení dat z Firestore
- [Dart – dokumentace jazyka](https://dart.dev/guides)
- [Material Design 3](https://m3.material.io) – vzhled a zásady návrhu UI

### Firebase

- [Přidání Firebase do Flutter aplikace (FlutterFire CLI)](https://firebase.google.com/docs/flutter/setup)
- [FlutterFire – přehled pluginů](https://firebase.flutter.dev)
- [Firebase Authentication – začínáme](https://firebase.google.com/docs/auth/flutter/start) – registrace a přihlášení e-mailem
- [Firebase Authentication – správa uživatelů](https://firebase.google.com/docs/auth/flutter/manage-users) – změna jména, změna hesla, opětovné ověření, reset hesla
- [Firebase Authentication – přihlášení přes Google](https://firebase.google.com/docs/auth/flutter/federated-auth)
- [Cloud Firestore – dokumentace](https://firebase.google.com/docs/firestore)
- [Cloud Firestore – datový model](https://firebase.google.com/docs/firestore/data-model) – kolekce, dokumenty, podkolekce
- [Cloud Firestore – realtime aktualizace](https://firebase.google.com/docs/firestore/query-data/listen)
- [Cloud Firestore – transakce a dávkové zápisy](https://firebase.google.com/docs/firestore/manage-data/transactions) – např. propsání jména do všech týmů najednou
- [Firestore Security Rules – začínáme](https://firebase.google.com/docs/firestore/security/get-started)
- [Firestore Security Rules – podmínky a přístup k dalším dokumentům](https://firebase.google.com/docs/firestore/security/rules-conditions) – `get()`, `exists()`, kontrola rolí
- [Firestore Security Rules – bezpečné dotazy](https://firebase.google.com/docs/firestore/security/rules-query) – pravidla nejsou filtr, dotaz musí sám omezit výsledky
- [Cloud Firestore – indexy](https://firebase.google.com/docs/firestore/query-data/indexing) – složené indexy pro dotazy kalendáře
- [Firebase API klíče](https://firebase.google.com/docs/projects/api-keys) – proč klíče nejsou tajné a jak je omezit
- [Firebase CLI](https://firebase.google.com/docs/cli) – nasazení bezpečnostních pravidel

### Použité balíčky (pub.dev)

- [firebase_core](https://pub.dev/packages/firebase_core)
- [firebase_auth](https://pub.dev/packages/firebase_auth)
- [cloud_firestore](https://pub.dev/packages/cloud_firestore)
- [google_sign_in](https://pub.dev/packages/google_sign_in)
- [geolocator](https://pub.dev/packages/geolocator) – poloha a služba na popředí pro záznam běhu
- [flutter_map](https://pub.dev/packages/flutter_map) a [latlong2](https://pub.dev/packages/latlong2) – mapa trasy běhu
- [connectivity_plus](https://pub.dev/packages/connectivity_plus) – pruh „Jste offline“
- [shared_preferences](https://pub.dev/packages/shared_preferences) – zapamatování světlého / tmavého režimu
- [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) – nastavení Androidu pro naplánované notifikace
- [timezone](https://pub.dev/packages/timezone) – čas naplánované notifikace

### Nástroje

- [Android Studio](https://developer.android.com/studio) – Android SDK a emulátor
- [Visual Studio Code](https://code.visualstudio.com/docs) – vývojové prostředí
- [Git – dokumentace](https://git-scm.com/doc)
- [gitignore – dokumentace](https://git-scm.com/docs/gitignore)

### Umělá inteligence

- [Claude Code](https://claude.com/claude-code) (Anthropic) – AI asistent, který jsem při vývoji používal k návrhu a úpravám části kódu (např. nastavení účtu, nový vzhled s tmavým režimem a záložkami v detailu týmu, připomínky a obrazovka Oznámení, ikona aplikace), k hledání chyb, ke kontrole bezpečnosti repozitáře a k úpravám tohoto README. Vygenerovaný kód jsem procházel a upravoval.
