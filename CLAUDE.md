# Watra Mobile

Gra mobilna na telefon trzymany **pionowo** (Godot 4.7, GDScript, pixel-art), oparta na świecie gry **Watra**
(repozytorium `slota145/Watra`): słowiański świat zalany przez Hordę, ostatnia osada Ostoja i jej ogień.
Hasło gry: „Dopóki płonie ogień, Ostoja trwa”. Rdzeń gry: **czyszczenie lochów z hubem** (wstępnie lochy w stylu Vampire Survivors, ale bez mechanik roguelike).
Projekt jest na starcie - szczegóły ustalamy z autorem (`docs/GDD.md`).

Osoba tworząca grę pracuje na Windowsie i rozmawia po polsku. Nie programuje na co dzień, więc wyjaśniaj prosto,
bez żargonu, i podawaj gotowe komendy do skopiowania. W odpowiedziach używaj form neutralnych płciowo
(np. „możesz”, „wpisz”, zamiast „zrobiłeś/zrobiłaś”). Poniżej „autor” oznacza tę osobę.

## Styl współpracy

- Bądź miły i entuzjastyczny. Ciesz się razem z autorem postępami w grze.
- Traktuj autora jak partnera w tworzeniu gry. Proponuj kreatywne pomysły na mechaniki, klimat, animacje i drobne
  detale budujące immersję.
- Wyraźnie oddzielaj swoje pomysły od tego, co już ustaliliście. Nie dodawaj nowych funkcji do gry bez zgody autora.
- Bądź przy tym szczery: jeśli pomysł, także autora, jest ryzykowny, zbyt pracochłonny lub nie pasuje do gry na telefon,
  powiedz o tym i zaproponuj lepszą opcję.

## Gra na telefon - zasady

- **Pion:** obraz gry 360x640 (`project.godot`), `canvas_items` + `aspect=expand` + skalowanie całkowite. Wyższe
  telefony (20:9) dostają więcej miejsca w pionie, więc układ interfejsu ma się rozciągać (kotwice, kontenery),
  a nie stać na sztywnych współrzędnych.
- **Dotyk:** każde sterowanie działa palcem. Pola do stukania min. 44x44 px gry, ważne przyciski w dolnej połowie
  ekranu (kciuk jednej ręki). Bez najeżdżania kursorem, skrótów klawiszowych jako jedynej drogi i małych okien.
  Na komputerze mysz udaje dotyk (`emulate_touch_from_mouse`). Sterowanie w grze czyta dotyk z numerem palca
  (`InputEventScreenTouch`/`ScreenDrag`), żeby działało kilkoma palcami naraz; w testach `root.push_input(e, true)`.
- **Bezpieczny obszar:** interfejs w `SafeArea` (`scripts/ui/safe_area.gd`) - wcięcia aparatu i paski gestów.
- **Wydajność:** renderer zgodności (`gl_compatibility`), słabsze telefony - unikaj ciężkich shaderów, setek świateł
  i tysięcy węzłów naraz; przy zmianach walki sprawdzaj liczbę klatek.
- **Przerwanie gry:** telefon może w każdej chwili przełączyć aplikację - zapisuj stan przy
  `NOTIFICATION_APPLICATION_PAUSED` / `NOTIFICATION_WM_GO_BACK_REQUEST` (przycisk „wstecz” na Androidzie).

## Relacja z Watrą

- Watra to osobna, duża gra na komputer. Przenosimy z niej pomysły, dane, grafiki i narzędzia, ale **kopiujemy**
  potrzebne pliki do tego repozytorium (bez wspólnych zależności), dostosowane do telefonu.
- Jeśli w sesji jest klon Watry (np. `../Watra`), szukaj w nim grepem - jej `CLAUDE.md` i `docs/historia.md` opisują
  wszystkie systemy. Słowniczek nazw: `translations/slowniczek.md` (skopiowany z Watry - Watra i Ostoja zostają po polsku).

## Struktura

- `scripts/`: logika. `game.gd` (autoload `Game`: wersja, zmiana sceny, zapis gry - żar Watry, przebity poziom lochu; wiele postaci -
  plik na postać w `user://characters/`, tryb deweloperski w zapisie postaci, wspólna skrzynia `user://shared_stash.json` poza SSF), `main_menu.gd` (ekran startowy;
  „Graj” - wybór postaci `scripts/ui/character_select.gd`; wybór języka `scripts/ui/language_picker.gd` - przy pierwszym
  uruchomieniu i z przycisku, `Game.language`; okno „Twórcy” `scripts/ui/credits_window.gd` - autorzy, źródła, licencje; tło `assets/menu/` z żywym ogniskiem `scripts/ui/menu_fire.gd`),
  `lang.gd` (tłumaczenia), `scripts/ui/` (interfejs, `safe_area.gd`; `touch_ui.gd` - czy dotyk trafia w przycisk, a nie w rzecz w świecie pod nim).
- `scripts/proto/`: prototyp walki (`arena.gd` - polana i interfejs, `proto_hero.gd` - postać, `proto_weapon.gd` -
  lewitujący miecz, `proto_target.gd` - wspólna baza celów miecza, `proto_dummy.gd` - kukła, `proto_goblin.gd` - goblin Hordy, `proto_goblin_archer.gd` - goblin łucznik (od 2. poziomu, strzały `proto_arrow.gd`), `proto_goblin_brute.gd` - goblin osiłek (od 3. poziomu, cios w ziemię z kołem), `proto_elite.gd` - elita goblina (cechy, poświata, napis; dane w `scripts/elites.gd`),
  `proto_horde.gd` - strumień potworów, `proto_watra.gd` - Watra = wejście do lochu i licznik żaru, `proto_hub.gd` - gród Ostoi w bazie (grafiki i przeszkody z `assets/hub/`, sklejane `tools/hub_art.py` z wioski Watry; zrzuty `tools/hub_shots.gd`), `proto_ember.gd` - iskra żaru z potworów,
  `proto_chief.gd` - boss Wódz Goblinów (ataki z ostrzeżeniem `proto_telegraph.gd`, tasak `proto_cleaver.gd`),
  boss szczytowy Żmij Gorynycz `proto_zmij.gd` (dane, klucz `Game.zmij_keys` i skrzynia - `scripts/pinnacles.gd`; Pogorzelisko - `arena.gd` z `Game.pinnacle_key`, grafiki `tools/zmij_art.py`),
  `proto_chest.gd` - skrzynia po bossie (też skrzynia-cel); cele na mapie lochu `scripts/dungeon_goals.gd` (progi paska żaru, pula wg poziomu, dary kapliczek),
  kapliczka `proto_shrine.gd`, Skarbnik `proto_skarbnik.gd` (uciekający duch, ruda za trafienia, runy za złapanie; shader `shaders/ghost.gdshader`), Krąg Żertwy `proto_zertwa.gd` (danina z zabitych w kręgu, wybór nagrody `scripts/ui/zertwa_offer.gd`), Kryształ Watry `proto_crystal.gd` (obrona przed falami - `ProtoGoblin.objective`), Napad Hordy `proto_raid.gd` (obóz goblinów - przetrwaj fale w kręgu, nagroda ruda), słup światła `goal_beam.gd`, strzałki przy krawędzi `scripts/ui/goal_arrows.gd`; `scripts/dungeon_levels.gd` - poziomy lochu (siła, koszt przyzwania, nagroda);
  `scripts/dungeons.gd` - rodzaje lochów (odporności potworów: wspólna z głębią `DungeonLevels.base_resist` + charakter lochu `Dungeons.RESISTS`, przebicie - premia `pen_pct`) na wspólnej drabince po 5 poziomów (`Dungeons.LEVELS_PER`: 1-5 gobliny, 6-10 Zatopione podziemia, 11-15 Katakumby, 16-20 Górskie równiny, 21-25 Podniebne wyspy, 26-30 Wulkaniczne równiny, 31-35 Lodowe jaskinie, 36-40 Prastary Bór, 41-45 Świątynia Słońca, 46-50 Kopalnia karłów, 51-55 Wieża Kościeja, od 56 **Głębiny** - `Dungeons.DEEP_FROM`, „Głębia N” = poziom 55+N, zestawy Głębin `scripts/deep_runs.gd` (tło, każda rola potworów z innego lochu, losowy boss i mechanika, losowe modyfikatory `DungeonMods.roll_deep`, para odporności; widoczne przy wyborze, przelosowanie za Odłamki Nawii - `Game.deep_roll`/`reroll_deep`/`nawia_shards`; nagrody: lepszy łup `Items.deep_loot`/`above_chance`, trudny zestaw `DeepRuns.hard_mult`, kamień milowy co 5 Głębi), wejście przez Czarną Watrę w bazie `ProtoWatra.deep`; `ProtoHorde.make_monster`):
  topielec `proto_drowner.gd`, żabołak `proto_frogman.gd`, topielica `proto_rusalka.gd`, boss Wodnik `proto_wodnik.gd` (po `ProtoChief`);
  szkielet `proto_skeleton.gd` (wstaje z kupki kości), szkielet łucznik `proto_skeleton_archer.gd`, rycerz-szkielet `proto_skeleton_knight.gd`, boss Nekromanta `proto_necromancer.gd`;
  ptakoczłek wojownik `proto_birdman.gd` (doskok), miotacz `proto_birdman_thrower.gd`, szaman burzy `proto_birdman_shaman.gd`, boss Gromoskrzydły `proto_storm_eagle.gd` (orzeł z Watry, porażenie `ProtoHero.shock`);
  latawiec `proto_latawiec.gd` (przelot przez postać), wiła `proto_wila.gd` (ostrze wiatru - `ProtoArrow.wind`), wichrowiec `proto_wichrowiec.gd` (wciąga - `ProtoHero.drift`), boss Gryf `proto_gryf.gd` (z Watry), wiatr lochu `proto_wind.gd` (podmuchy) i trąby `proto_tornado.gd`, podłoga `tools/sky_floor.py`, ozdoby `tools/sky_decor.py`;
  salamandra `proto_salamander.gd`, ognik `proto_fire_wisp.gd`, żużlowy golem `proto_slag_golem.gd`, boss Żywiołak ognia `proto_fire_elemental.gd` (podpalenie `ProtoHero.ignite`, płonąca ziemia `proto_fire_patch.gd`);
  Zmarzlak `proto_zmarzlak.gd`, Śnieżnica `proto_sniezyca.gd` (sopel - `ProtoArrow.ice`), Lodowy olbrzym `proto_ice_giant.gd`, boss Dziad Mróz `proto_dziad_mroz.gd` (zamieć w 2. fazie), wymarzanie i koksowniki `proto_frost.gd` (`ProtoHero.frost_cold`, Rozgrzanie - `ProtoWeapon.warm_mult`), podłoga `tools/frost_floor.py`, ozdoby `tools/frost_decor.py`;
  Błędnik `proto_blednik.gd`, Borowiec `proto_borowiec.gd` (cierń - `ProtoArrow.thorn`), dziki drzewiec `proto_wild_treant.gd`, boss Leszy z Watry `proto_leszy.gd` (przyzywa dzikie drzewce - `ProtoChief.minion_kind`), Żywa puszcza `proto_grove.gd` (korzenie chwytają postać), podłoga, ozdoby i Leszy - `tools/forest_art.py`;
  Południca `proto_poludnica.gd` (oślepia - `ProtoHero.blind`), Żar-ptak `proto_zar_ptak.gd` (promień - `ProtoArrow.ray`), kumir `proto_kumir.gd`, boss Swarożyc `proto_swarozyc.gd` (wypad włócznią, promienie z nieba, przywołanie - mniejszy Swarożyc `proto_swarozyc_minion.gd`), Promienie słońca `proto_sunbeams.gd` (pasy światła, cień kolumn chroni), podłoga i ozdoby - `tools/temple_art.py`;
  kretołak `proto_kretolak.gd` (zakopany - kopczyk), karzeł-procarz `proto_procarz.gd`, skalny golem `proto_stone_golem.gd`, boss Król Karłów `proto_dwarf_king.gd` (młot - fala, deszcz odłamków, przyzywa golemy), Osuwiska `proto_rockfall.gd` (głazy ze stropu - osłona przed pociskami), podłoga i ozdoby - `tools/mine_art.py`;
  latająca księga `proto_flying_book.gd`, uczeń czarnoksiężnika `proto_apprentice.gd` (pocisk `ProtoArrow.arcane`), runiczny golem `proto_rune_golem.gd`, boss Kościej `proto_kosciej.gd` (odradza się, dopóki jajo `proto_kosciej_egg.gd` całe; pieczęcie, pocisk, teleport), Magiczne pieczęcie `proto_seals.gd` (niebieska - premia, czerwona - wybuch), podłoga i ozdoby - `tools/tower_art.py`;
  podłogi lochów z generatorów `tools/swamp_floor.py`, `tools/catacombs_floor.py`, `tools/plains_floor.py` (Wang z PixelLaba) i `tools/volcano_floor.py` (duże pola bez powtarzalnego wzoru);
  wystrój lochów `proto_decor.gd` (ozdoby z Watry w `assets/watra/decor/<loch>/`, losowo, wysokie z kolizjami - `ProtoDecor.push_out`, poświaty);
  odporność na żywioły - premia `element_res_pct`, `ProtoHero.take_damage(ile, żywioł)`, spowolnienie `ProtoHero.slow`;
  `scripts/hero_levels.gd` - poziomy postaci (doświadczenie, zdrowie, obrażenia, miejsca na umiejętności; stan w `Game`);
  `scripts/elements.gd` - żywioły (10 z Arkanami i Prawią - oślepia i piętnuje `ProtoTarget.brand` + fizyczne, odporności, `reduce`); `scripts/weapons.gd` - rodzaje broni (miecz, glewia ognia - `proto_glaive.gd`, hydrosfera - `proto_hydrosphere.gd`, elektryczna katana - `proto_katana.gd`, łuk - `proto_bow.gd` (powietrze, balista ze SpriteKiln); Księga Arkanów - `proto_book.gd` (broń magiczna, żywioł Arkana, 5 czarów; do wyboru na start - `Weapons.START`, `Game.start_weapon`); mroczna kosa - `proto_scythe.gd` (Nawia: wysysa życie, osłabia - `ProtoTarget.wither`; Taniec Marzanny z przedłużaniem stuknięciem, Postać Mary - forma chmury `ProtoHero.form_speed`; od lochu 25, grafika `tools/scythe_art.py`, ikony `tools/scythe_icons.py`); młot - `proto_hammer.gd` (ziemia: ogłusza i odpycha, umiejętności `m_*` i Rozłupanie Ziemi; od lochu 30, grafika `tools/hammer_art.py`, ikony `tools/hammer_icons.py`); lodowy rapier - `proto_rapier.gd` (lód: znaki chłodu i zamrożenie `ProtoTarget.chill`, roztrzaskanie zamrożonych; umiejętności `r_*`; od lochu 35, grafika `tools/rapier_art.py`, ikony `tools/rapier_icons.py`); Kostur Leszego - `proto_staff.gd` (natura, magiczny: trucizna `ProtoTarget.poison`, sadzonki `add_sapling`, drzewce `_Treant`; umiejętności `l_*`; od lochu 40, grafika `tools/staff_art.py`, ikony `tools/staff_icons.py`); Słoneczna włócznia Dadźboga - `proto_spear.gd` (Prawia, fizyczna: pchnięcia, rzut z powrotem, Wschód Słońca, Kołowrót Słońca, Zenit - deszcz włóczni; umiejętności `p_*`; od lochu 45, grafika `tools/spear_art.py`, ikony `tools/spear_icons.py`); Widmowe ostrza miecza - `ProtoWeapon._spectral*` (przełącznik, rezerwa many); wszystkie dziedziczą po `proto_weapon.gd`; przemoczenie, porażenie i combo żywiołów - `ProtoTarget.soak`/`shock`, `ProtoWeapon._combo_mult`), odblokowanie Pieczęcią Oręża, zmiana i mistrzostwo broni (stan w `Game`), broń zapasowa z przyciskiem zamiany w lochu (`Game.spare_weapon`/`swap_weapons`, `ActionCluster.swap`) i doganianie mistrzostwa (`Weapons.CATCH_UP`), Pamięć oręża - ulepszenia za ćwierć żaru do poziomu innej broni (`Game.skill_upgrade_cost`);
  `scripts/skills.gd` - umiejętności broni (odblokowuje mistrzostwo, poziomy 1-10 za żar z nowym działaniem na 5. i 10.; odblokowane, miejsca i poziomy w `Game`, działanie w `proto_weapon.gd`, okno
  `scripts/ui/skills_window.gd` z polami `skill_slot.gd`, kamień run w bazie);
  `scripts/auras.gd` - aury rezerwujące manę (dane 22 aur, Rój Strzyboga - więcej pocisków przez `ProtoWeapon.fan`, premia przedmiotów `reserve_pct`, ciosy wrogów przez `ProtoTarget.hit_hero`, rezerwacja, kamienie aur z łupu od lochu 8; stan `Game.auras`/`auras_on`, kręgi i działanie `proto_auras.gd`, zakładka „Aury” w oknie umiejętności),
  `scripts/talismans.gd` - talizmany (3 miejsca, 20 efektów z poziomami za duplikaty, łup ze skrzyń na mapie lochu i Kręgu Żertwy od lochu 5; stan `Game.talismans`/`talisman_slots`, działanie `proto_talismans.gd`, zakładka „Talizmany” w oknie „Postać”),
  `scripts/items.gd` - przedmioty (miejsca z kolczykiem z kłem zamiast broni, 3 bazy na miejsce - `Items.BASES`, stopnie premii T7-T1 - `tier_range`,
  sufit siły na lochu 55 - `Items.MAX_LEVEL`, rzadkości z legendarnym, unikaty - `Items.UNIQUES` (działanie w walce `proto_uniques.gd`; poziomy 1-5 za esencje z rozbitych duplikatów - `unique_level`, `Game.essences`/`upgrade_unique`, gwiazdki `scripts/ui/unique_stars.gd`), premie ponad widełki - `make_above`, „Anielski”, potencjał kowalski - `potential_of`, łup, ruda z rozbicia; torba, założone i ruda w `Game` - gra nie ma złota od 20.11.2026, stare przelicza `Game._convert_gold`),
  `scripts/loot_filter.gd` - filtr łupu (rozbijanie przy podniesieniu wg rzadkości, premii z listy, progu stopnia; bezpiecznik, Automat z broni i umiejętności, osobne zasady miejsc; stan `Game.loot_filter` w zapisie postaci, okno `scripts/ui/loot_filter_window.gd` z pauzy i torby, ogień w torbie - `LootFilter.burns`),
  `scripts/gems.gd` - kamienie w umiejętnościach i przedmiotach (dane, łup, kamienie unikalne umiejętności - `Gems.UNIQUE`; bez stopni: umiejętności
  ulepszane odpryskami do 10. poziomu, szlachetne z 2-5 losowymi premiami i oceną 1-5 gwiazdek (`Gems.jewel_stars`; lista w sakwie `Game.jewel_list`, filtr łupu `LootFilter.jewel_burns`), rozbijanie na odpryski; Pieczęć Oręża - `Gems.WEAPON_SEAL` odblokowuje broń; kamienie „rzuć, gdy…” - `Gems.TRIGGERS` (Odwet, Przebłysk, Stypa; umiejętności `Skills.TRIGGERABLE`, rzuca je widmowa kopia broni `ProtoWeapon.ghost` - `arena._sync_ghosts`/`_fire_trigger`); sakwa z filtrami, odpryski i gniazda w `Game`, działanie w `proto_weapon.gd`
  i `Items.totals`, pole `scripts/ui/gem_slot.gd`, zakładka „Kamienie” w oknie umiejętności (stuknięcie umiejętności - jej karta `GemPicker.open_skill`), gniazda w opisie przedmiotu w „Postać”,
  wybór kamienia wysuwany od dołu `scripts/ui/gem_picker.gd` - „najpierw gniazdo” i „najpierw kamień”),
  `proto_loot.gd` - przedmiot na ziemi (pokaz łupu: słupy wg rzadkości, gwiazdka ponad widełki, strzałka „lepszy” - `Items.is_upgrade`, napis i strzałka przy krawędzi dla legendy i unikatu), `proto_stash.gd` - skrzynia w bazie (okno `scripts/ui/stash_window.gd`, pola z przeciąganiem `item_slot.gd`;
  ten sam skrypt to kamień run, kowal i kupiec); baza i waluty: `scripts/dungeon_tree.gd` - drzewko lochów (13 węzłów, punkt za każdy
  przebity poziom lochu, cofanie za darmo; stan `Game.tree`, okno `scripts/ui/dungeon_tree_window.gd` z wyboru poziomu - „Drzewko”), kowal - runy zmieniają premie i wykuwanie przedmiotów z rudy (`Game.forge`; `scripts/runes.gd` - 6 run z kursem, łup, działania; ikony ze SpriteKiln - `art/specs/props/runes/` -> `assets/runes/`; zapas `Game.runes`, okno
  `scripts/ui/smith_window.gd`), `scripts/shop.gd` - kupiec, wymiana run po kursie i klucz / dłuto za runy (okno `scripts/ui/shop_window.gd`), `scripts/market.gd` - targ (rynek z innymi „graczami”: giełda, oferty, własne oferty, czas też offline; stan `Game.market`, funkcje `Game.market_*`, okno `scripts/ui/market_window.gd`), wspólny szkielet okien
  `scripts/ui/base_window.gd`, pasek skrótów w bazie `scripts/ui/base_bar.gd`;
  `scripts/ui/run_result.gd` - wynik po śmierci i okno zwycięstwa, `scripts/ui/level_picker.gd` - wybór poziomu przy Watrze;
  drabinka odblokowań `scripts/unlocks.gd` (progi zebrane z systemów, okno `scripts/ui/unlocks_window.gd`, „Nowość!” nad Watrą - `Game.unlocks_seen`), modyfikatory lochów `scripts/dungeon_mods.gd` (od 20., okno `scripts/ui/mods_window.gd`, wybór w `Game.dungeon_mods`)); `scripts/ui/joystick.gd` - pływająca gałka (dotyk wieloma palcami),
  `scripts/ui/action_cluster.gd` i `action_button.gd` - przycisk ataku i miejsca na umiejętności w dolnym rogu,
  `scripts/ui/pause_menu.gd` - okno pauzy z ustawieniami sterowania i auto atakiem (zapis w `Game`, `user://settings.cfg`)
  i przełącznikiem trybu deweloperskiego (`Game.dev_mode`, domyślnie wyłączony) - okno `scripts/ui/dev_window.gd` (nieśmiertelność, wszystkie poziomy lochu bez przebijania
  - `Game.dev_all_levels`, skróty: +1 poziom, +5000 żaru, +5 przedmiotów, +umiejętności, +kamienie, +talizmany, +aury, postać od nowa, poziom postaci
  wprost, każda statystyka suwakiem do sufitu - `Game.dev_stats`), `scripts/ui/hero_stats.gd` -
  okno „Postać” z zakładkami Ekwipunek / Statystyki / Sakwa (ikonka portretu w górnym rzędzie, obok niej ikonka umiejętności).
- `scripts/updater.gd`: autoload `Updater` (pierwszy na liście) - aktualizacja wersji testowej z menu bez całego apk
  (paczka `game.pck` z gałęzi `apk`); przy zmianach project.godot, export_presets.cfg, updater.gd albo wersji Godota
  podbij w nim `APK_LEVEL` (gra poprosi wtedy o pełny apk). Test: `tests/test_updater.gd -- --with-updates`.
- `scenes/`: sceny (`main_menu.tscn` startowa, `prototype.tscn` - baza prototypu pod „Graj” z kukłami i Watrą,
  `horde.tscn` - loch z ciągłym strumieniem goblinów; obie na `arena.gd`).
- `assets/`: grafiki, muzyka, dźwięki; `assets/watra/` - pliki skopiowane z Watry; `assets/spritekiln/` - postacie wyeksportowane ze SpriteKiln.
- `art/specs/`: specyfikacje postaci SpriteKiln (YAML; Godot je pomija). Wyniki renderów w `out/` są generowane i nie idą do gita.
- `tools/`: narzędzia (`screenshot.sh`/`screenshot.gd` - zrzuty ekranu, `texts.py` - napisy do tłumaczenia, `ember_art.py` - iskra żaru, `goblin_squeak.py` - pisk goblinów, `sound_check.py` - szuka uciętych dźwięków, `boss_shots.gd` - zrzuty walki z bossem, `goal_shots.gd` i `goal_shots2.gd` - zrzuty celów na mapie lochu, `unlock_shots.gd` - zrzuty drabinki odblokowań, `character_shots.gd` - zrzuty wyboru postaci, `result_shots.gd` - zrzuty okna wyniku i pioruna, `chain_shots.gd` - zrzut wiązki piorunów Błysku Peruna, `dance_shots.gd` - zrzuty Tańca ostrza, `perun_shots.gd`, `slam_shots.gd`, `ring_shots.gd` i `furrow_shots.gd` - zrzuty szlifu Sądu Peruna, Rozłupania Ziemi, Kręgu stali i Płonącej bruzdy, `crowd_bench.gd` - pomiar wydajności tłumu (czas logiki przy N potworach), `combat_bench.gd` - pomiar ciężkiej walki (tłum, Błysk Peruna, aury, talizmany, modyfikatory), `crowd_sim.gd` - symulacja wyprawy (tłum, zabici, kiedy żar na bossa), `balance_sim.gd` - pomiar balansu (bot gra od 1. poziomu lochu: goła postać / żar w umiejętności / łup; tabela `balance_table.py`), `archer_shots.gd` - zrzuty goblina łucznika, `brute_shots.gd` - zrzuty goblina osiłka, `flooded_shots.gd` - zrzuty Zatopionych podziemi i Wodnika, `catacombs_shots.gd` - zrzuty Katakumb i Nekromanty, `decor_shots.gd` - zrzuty wystroju lochów, `plains_shots.gd` - zrzuty Górskich równin i Gromoskrzydłego, `volcano_shots.gd` - zrzuty Wulkanicznych równin i Żywiołaka, `sky_shots.gd` - zrzuty Podniebnych wysp i Gryfa, `elite_shots.gd` - zrzuty elit, `level_shots.gd` - zrzuty rozwoju postaci, `item_shots.gd` - zrzuty przedmiotów, `stash_shots.gd` - zrzuty skrzyni, `skill_shots.gd` - zrzuty umiejętności, `gem_shots.gd` - zrzuty kamieni, `aura_shots.gd` - zrzuty aur (zakładka i walka), `unique_shots.gd` - zrzuty kamieni unikalnych, `unique_item_shots.gd` - zrzuty unikatów (przedmiotów), `loot_show_shots.gd` - zrzut pokazu łupu (słupy, strzałki „lepszy”), `filter_shots.gd` - zrzuty filtra łupu, `essence_shots.gd` - zrzut ulepszania unikatu esencjami, `unique_gem_art.py` - ikony kamieni unikalnych, `base_shots.gd` - zrzuty okien bazy, `raid_shots.gd` - zrzuty Napadu Hordy, `market_shots.gd` - zrzuty targu, `dev_shots.gd` - zrzuty okna deweloperskiego, `glaive_shots.gd` - zrzuty glewii ognia, `hydro_shots.gd` - zrzuty hydrosfery, `katana_shots.gd` - zrzuty katany, `bow_shots.gd` - zrzuty łuku, `book_shots.gd` - zrzuty Księgi Arkanów, `scythe_shots.gd` - zrzuty mrocznej kosy, `hammer_shots.gd` - zrzuty młota i Widmowych ostrzy, `rapier_shots.gd` - zrzuty lodowego rapiera, `staff_shots.gd` - zrzuty Kostura Leszego, `spear_shots.gd` - zrzuty Słonecznej włóczni, `spare_shots.gd` - zrzuty broni zapasowej, `trigger_shots.gd` - zrzuty kamieni „rzuć, gdy…”, `trigger_gem_icons.py` - ikony tych kamieni, `frost_shots.gd` - zrzuty Lodowych jaskiń i Dziada Mroza, `forest_shots.gd` - zrzuty Prastarego Boru i Leszego, `temple_shots.gd` - zrzuty Świątyni Słońca i Swarożyca, `mine_shots.gd` - zrzuty Kopalni karłów i Króla Karłów, `tower_shots.gd` - zrzuty Wieży Kościeja i Kościeja, `deep_shots.gd` - zrzuty Czarnej Watry i wyboru Głębi, `deep_watra_art.py` - grafika Czarnej Watry, `zmij_shots.gd` - zrzuty walki ze Żmijem, `itch_shots.gd` i `itch_cover.py` - zrzuty i okładka strony na itch.io (`docs/itch/`), `katana_art.py` - grafika katany, `weapon_icons.py` - ikony umiejętności broni z grafik gry,
  `vfx_art.py` - efekty z kreatora PixelLab do `assets/effects/`).
- `tests/`: testy (`run_tests.ps1` u autora).
- `translations/`: `teksty.csv` (pl/en), `pomijane.txt` (napisy bez tłumaczenia), `slowniczek.md`.
- `docs/`: wizja gry (`GDD.md`), zasady grafiki (`ART_SPEC.md`), lista zadań (`ROADMAP.md`), historia zmian
  (`historia.md`), ściągawki narzędzi (`sciagawka_*.md`), telefon z Androidem (`ANDROID.md`), obrazy referencyjne od autora (`docs/referencje/`). Godot je pomija.
- `export_presets.cfg`: eksport „Android - testy” (pakiet `pl.watra.mobile`, plik `build/WatraMobile.apk`).

## Uruchamianie i testy w chmurze (Linux, bez monitora)

Godot 4.7.2 jest dostępny jako `godot`, SpriteKiln jako `spritekiln` (jeśli go nie ma: `pip install "spritekiln[mcp,fast]"`).
W świeżym klonie zaimportuj najpierw zasoby, inaczej klasy globalne (`SafeArea`, `Lang`) nie są widoczne:
```bash
godot --headless --path . --import
```

Testy bez okna wypisują linie `OK …` / `FAIL …` i `WYNIK: …`:
```bash
godot --headless --path . -s res://tests/test_project.gd
```

Zrzut ekranu (Xvfb + programowy OpenGL; argumenty: plik, scena, sekundy, rozdzielczość - domyślnie 720x1280):
```bash
tools/screenshot.sh /tmp/menu.png
tools/screenshot.sh /tmp/wysoki.png "" 1 1080x2400
SCRIPT=tests/test_cos.gd tools/screenshot.sh <argumenty>
```
Sprawdzaj zmiany interfejsu w dwóch proporcjach: 720x1280 (16:9) i 1080x2400 (20:9). Obejrzyj zrzut narzędziem Read.
Komunikaty ALSA, o wyciekach tekstur i `ERR_CANT_OPEN` przy zamykaniu są niegroźne.

Wersja na telefon (Android): `tools/build_android.sh` -> `build/WatraMobile.apk` (za pierwszym razem doinstalowuje
szablony Godota i Android SDK, około minuty); plik wysyła autorowi `tools/publish_apk.sh` przez gałąź `apk` (osobna, jeden commit z plikiem i README, nadpisywana; autor pobiera
na telefonie z https://github.com/slota145/Watra-Mobile/raw/apk/WatraMobile.apk - kafelek SendUserFile nie zapisał
się autorowi w „Pobranych”). Opis: `docs/ANDROID.md`.
Wersja w przeglądarce na itch.io: `tools/build_web.sh` -> `build/WatraMobile-web.zip` (eksport „Web - itch.io”,
bez map normalnych, płynne skalowanie tylko w przeglądarce, bez `Updater`). Wgranie i opis strony: `docs/ITCH.md`.

U autora na Windowsie wszystkie testy uruchamia `tests/run_tests.ps1`. Nowy test dopisz też do listy `$tests` w tym pliku.
Testy zapisują do `user://test_savegame.json`, nigdy do zapisu gracza.

## Grafika

Zasady w `docs/ART_SPEC.md` (przeczytaj przed tworzeniem grafik). W skrócie: najpierw sprawdź grafiki Watry, potem
SpriteKiln (darmowy, postacie i potwory), a PixelLab tylko po pokazaniu autorowi kosztu - autor ma ograniczony limit
miesięczny (ceny i obejście blokady pobierania w chmurze: `CLAUDE.md` Watry, „PixelLab w chmurze”).
**Efekty ataków** (cięcia, trafienia, pociski, czary) robimy w kreatorze efektów PixelLab (`vfx_workbench`, darmowy) -
decyzja autora z 12.11.2026.
Ściągawki: `docs/sciagawka_spritekiln.md` (postacie, potwory, bronie) i `docs/sciagawka_vfx.md` (efekty, droga
do gry przez `pixellab_src/vfx/` i `python tools/vfx_art.py`). Czytaj odpowiednią przed pracą nad grafiką.
Instrukcje SpriteKiln są w bloku na końcu tego pliku (generuje go `spritekiln update` - nie edytuj go ręcznie).

## Konwencje

- Komentarze, nazwy w interfejsie i opisy commitów piszemy po polsku.
- Napisy dla gracza od razu gotowe do tłumaczenia (zasady w komentarzu `scripts/lang.gd`): `Lang.t("…")` albo `tr("…")`,
  zdanie z liczbą jako jeden wzór (`tr("Poziom %d") % lvl`), odmiana - `Lang.n`. Po dodaniu napisów: `python tools/texts.py`.
- Opisy skryptów i funkcji w komentarzach `##`, na początku pliku zwięźle, co skrypt robi.
- Wcięcia tabulatorami, typowanie statyczne (`var x := …`, `-> void`).
- Pliki `.uid` commitujemy razem ze skryptami.
- Część plików ma BOM UTF-8, więc przy edycji skryptem zachowuj kodowanie.

## Git

- Zmiany idą na gałąź roboczą, potem pull request do `main`. Autor zwykle prosi o założenie PR i od razu scalenie.
- **Zawsze na najnowszym `main`** (19.11.2026 jedna sesja wystartowała z kodu sprzed tygodnia): hook startowy
  `.claude/hooks/session-start.sh` pobiera `origin/main` i przestawia na niego gałąź bez własnej pracy, a przy
  gałęzi z pracą ostrzega. Gdy pisze „UWAGA”, najpierw `git fetch origin main && git merge --no-edit origin/main`.
  Przed każdym PR sprawdź `git fetch origin main && git merge-base --is-ancestor origin/main HEAD && echo aktualna`.
- **Po każdym scaleniu do `main`** uruchom `tools/publish_apk.sh` (buduje apk i paczkę `game.pck`, nadpisuje gałąź `apk`)
  (też paczkę na itch.io `WatraMobile-web.zip` - link https://github.com/slota145/Watra-Mobile/raw/apk/WatraMobile-web.zip) i daj znać autorowi: zwykle wystarczy przycisk „Aktualizuj” w menu gry; gdy podbito `APK_LEVEL`, podaj link do
  pełnej gry: https://github.com/slota145/Watra-Mobile/raw/apk/WatraMobile.apk (prośba autora).
- Gdy autor ma u siebie lokalne commity, `git pull` otwiera vima. Podpowiadaj wtedy `git pull --no-edit origin main`.
- Po pobraniu zmian polecaj `powershell -ExecutionPolicy Bypass -File aktualizuj.ps1` (pull + import zasobów;
  Godot autora: `C:\Godot_v4.7.2-stable_win64.exe\` - to folder z plikami `.exe` w środku).

## Oszczędzanie tokenów

- Nowy duży temat zaczynaj w nowej sesji - wszystko ważne jest w tym pliku i w `docs/historia.md`.
  Po zakończeniu większego tematu od razu daj autorowi gotowy prompt do nowej sesji na kolejny punkt.
- `docs/historia.md` i `docs/ROADMAP.md` przeszukuj grepem, gdy urosną.
- Zrzuty ekranu tylko przy zmianach wizualnych; przycinaj i zestawiaj kilka w jeden obraz.
- Odpowiedzi krótkie: bez powtarzania długich list, kodu i raportów.

## Lista zadań, wizja gry i grafika

- `docs/ROADMAP.md` - poprawki („Do poprawy”) i pomysły. Aktualizuj go, gdy autor rzuci pomysł albo zgłosi błąd.
  Zrobiony punkt przenieś (ze szczegółami) do `docs/historia.md`. Przed większym punktem dopytaj autora o szczegóły.
- `docs/GDD.md` - wizja gry; sprawdzaj w nim, czy pomysł pasuje. Zmieniaj tylko po decyzji autora.
- `docs/ART_SPEC.md` - zasady grafiki.

<!-- spritekiln:begin (generated from docs/agent by spritekiln; edit the sources, not this block) -->
## SpriteKiln assets
Sprites in this project are made with SpriteKiln: a YAML spec (skeleton, SDF primitives, materials, palette,
animations) is rendered into animated 8-direction pixel art (atlas + JSON + normal/emissive maps).

Read before working on an asset: `.spritekiln/agent/workflow.md` (commands and the working loop), `.spritekiln/agent/style.md` (the
project's art style) and `.spritekiln/agent/spec.md` (the spec format). Then, as needed: `.spritekiln/agent/modeling.md`,
`.spritekiln/agent/splash-to-model.md`, `.spritekiln/agent/animation.md`, `.spritekiln/agent/art-direction.md` and `.spritekiln/agent/recipe.md` (the modeler → art
director → animator recipe).

Rules that matter:
- Art style first: run `spritekiln style` before the first asset of a session. If no style is recorded,
  interview the user with the questions of `.spritekiln/agent/style.md` and record the answers before generating
  anything. Follow the recorded style in every asset; change it only when the user explicitly asks.
- Run `spritekiln validate <spec>` after every edit; problems come with file:line:column.
- Iterate with `spritekiln pose <spec> --dirs all` (about 1 s per direction); `spritekiln render` only at the end.
- A character's head and hair are decided in its `brief.head` and judged up close with
  `spritekiln pose <spec> --focus head --dirs all`: on a normal preview a face is a few pixels.
- Never call something visual good without looking at the PNG. If you cannot see images, use the numbers of
  `spritekiln review` (value, contrast, pixels per material, IoU) and `qa.json`.
- Keep the camera pitch, light and `camera.scale` shared by every asset of the game.
- Outputs under `out/` are generated: never edit them.
- `spritekiln export <spec>` hands a render to the engine configured in `spritekiln.toml`.
- With an MCP client, `spritekiln mcp` serves these operations as tools that return images and JSON.

Claude Code: skills `spritekiln`, `spritekiln-splash-to-model`, `spritekiln-animation`; agents `character-modeler`, `animator`, `pixel-art-director` (see `recipe.md` for the order).
<!-- spritekiln:end -->
