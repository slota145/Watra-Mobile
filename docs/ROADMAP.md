# Watra Mobile - lista zadań

Zgłoszone poprawki i pomysły do zrobienia. Zrobiony punkt przenosimy (ze szczegółami) do `docs/historia.md`.
Przed rozpoczęciem większego punktu dopytujemy autora o szczegóły - to luźne pomysły, a nie gotowe projekty.

## Do poprawy

Poprawki z pierwszej uczciwej wyprawy (17.11.2026) zrobione - szczegóły w `docs/historia.md`. Do oceny na telefonie:
tempo poziomów, trudność (siła +20%/poziom, obrażenia x1,5, gęściej, bossowie x1,5 zdrowia i obrażeń, nietykalność po trafieniu 0,1 s zamiast 0,35 s; awans +8% obrażeń, wspólna odporność potworów z głębią do 55% i premia „Przebicie odporności”, lochy ±20% na żywioły; koszty many x1,5 i +12% za poziom umiejętności, mana z przedmiotów liniowo, „Mana za zabicie”), Młynek trzymany, ilość kamieni, piorun.

## Najbliższe kroki

0. Prototyp walki oceniony na telefonie (12.11.2026): gra się przyjemnie, ataki satysfakcjonujące, Wojciech w sam raz,
   tempo ataku celowo wolne - będzie co przyspieszać (szybkość ataku jako nagroda za rozwój).
   Wcześniej: **Ocena prototypu walki** (`scenes/prototype.tscn`): czy lewitujący miecz i gest się podobają, tempo ataku, zasięg,
   wielkość postaci na ekranie telefonu; efekt cięcia z Watry już jest; do decyzji efekt trafienia (kreator efektów PixelLab).

0b. Pierwszy potwór i Horda (12.11.2026, szczegóły w `docs/historia.md`): goblin ze SpriteKiln, baza z Watrą,
   loch z ciągłym strumieniem goblinów, pasek zdrowia, licznik, okno wyniku. Do oceny na telefonie: tempo strumienia,
   obrażenia, czytelność goblinów w tłumie. Oceniony na telefonie: działa i bardzo się podoba.
   Iskry żaru z goblinów dla Watry (12.11.2026) - na co wydawać żar: ustalone (punkt „Baza: żar i złoto” niżej).
   Boss i poziomy lochu (12.11.2026): Wódz Goblinów za pełny pasek żaru, skrzynia, odblokowanie następnego poziomu.

1. **Wizja gry:** rdzeń ustalony (lochy + hub, może jak Vampire Survivors bez roguelike) - czekamy na pierwsze pomysły
   autora i odpowiedzi na pytania z `docs/GDD.md` („Do ustalenia”) - od nich zależy cała reszta.
2. ~~Styl grafiki~~ - zrobione 12.11.2026 (`docs/ART_SPEC.md`).
3. **Pierwsza wersja na telefon:** eksport na Androida (`docs/ANDROID.md`) i sprawdzenie, czy menu dobrze wygląda
   na telefonie autora (wcięcie aparatu, pasek gestów).
4. **Prototyp rozgrywki:** najmniejsza grywalna pętla wybrana w punkcie 1 (jedna postać, jeden rodzaj potwora,
   sterowanie dotykiem).
5. **Interfejs dotykowy:** wspólny styl przycisków (duże pola do stukania, min. 44 px gry), wibracje przy trafieniu.

## Wydanie na itch.io (plan autora z 15.12.2026)

Wczesna wersja gry na itch.io, żeby zebrać opinie graczy. Kolejność do ustalenia; każdy punkt to osobna sesja.

- [x] **Wybór języka na starcie** i **pełne tłumaczenie** - zrobione 15.12.2026 (`docs/historia.md`).
- [x] **Twórcy (credits)** i **tryb deweloperski w opcjach** - zrobione 15.12.2026 (`docs/historia.md`).
- [x] **Ładne menu główne** - zrobione 15.12.2026 (`docs/historia.md`).
- [ ] **Ładny hub (baza):** przed udostępnieniem (prośba autora 15.12.2026) - szczegóły do ustalenia z autorem.
  Watra ma 196 grafik wioski (`assets/village/`: chaty, kuźnia, kaplica, palisada z wieżami, stragany, drobiazgi).
- [ ] **Przegląd balansu** (prośba autora 15.12.2026): początek nie za trudny, a później postać bez przedmiotów,
  kamieni itp. nie może przechodzić lochów. Pomiary botem `tools/balance_sim.gd` (tabela `tools/balance_table.py`);
  zmiany liczb dopiero po pokazaniu autorowi wyników.
  **Pomiar 15.12.2026** (bot = przeciętny gracz, do 4 prób na poziom; „łup” = zakłada lepsze przedmioty, żar w
  umiejętności, talizmany i aury, bez kamieni, kowala i targu): goła postać utyka na 5. (łuk, księga) i 6. (miecz)
  poziomie; z łupem miecz dochodzi do 7.-10., łuk do 11.-15., księga do 15. Poziomy 1-3 przechodzą wszyscy za
  pierwszym razem (wyprawa 3,5-4,5 min). Miecz bije bossów ok. 2x dłużej niż łuk i księga (L5: 94 s / 62 s / 70 s,
  Wodnik L6: 166 s / 58 s / 68 s) i ma najmniej zapasu zdrowia. Poziom postaci rośnie wolniej niż loch (loch 15 -
  postać 12-14). Bot nie zna specjalnych ataków bossów od Katakumb w górę, więc ściany od 12. poziomu są zawyżone.
  **Decyzje autora (15.12.2026):** miecz +25% zwykłym cięciem w bossów i elity, Wodnik mniej zdrowia (800 -> 680)
  - zrobione (`docs/historia.md`); gołej postaci nie zmieniamy. Autor przechodzi 1. poziom w 2-3 min (bot ~4 min),
  więc bot gra ostrożniej niż gracz. Do zrobienia dalej: nauczyć bota ataków bossów od Katakumb w górę i zmierzyć
  późniejsze lochy (np. z `postac=` i gotowym ekwipunkiem).
- [x] **Ucięte dźwięki** - zrobione 15.12.2026 (`docs/historia.md`); do sprawdzenia na telefonie przez autora.
- [x] **Wersja w przeglądarce** - zrobione 15.12.2026 (`docs/historia.md`, instrukcja `docs/ITCH.md`).
- [x] ~~**Opinie i pomysły z gry**~~ - rezygnacja (decyzja autora 15.12.2026): gracze piszą w komentarzach na
  stronie itch.io (opis strony w `docs/ITCH.md` o to prosi).
- [ ] **Strona na itch.io:** zrzuty ekranu, okładka 630x500, opis pl/en, pytania do graczy, plik .zip do wgrania,
  instrukcja dla autora krok po kroku.

## Pomysły autora (do zrobienia)

- [ ] **Broń zapasowa i doganianie mistrzostwa (zrobione 26.11.2026, `docs/historia.md`; do oceny na telefonie: czy
  x3 doganiania nie za szybko / za wolno, miejsce i wielkość przycisku zamiany, odnowienie 1 s, czy 100% mistrzostwa
  dla zapasowej nie za dużo):** problem autora - nowa broń zaczyna od mistrzostwa 1, więc trzeba się cofać w rozwoju.
  Odrzucone: dwie bronie naraz z 2-4 dodatkowymi miejscami (ciasno pod kciukiem, nie rozwiązuje kolejnych broni) i gacha
  (rozwiązuje odblokowanie, a nie poziomy; losowość frustruje). Tańsze ulepszanie żarem - Pamięć oręża (zrobiona
  26.11.2026: ćwierć ceny do poziomu najlepszej umiejętności innej broni; do oceny, czy nie za tanio).
- [ ] **Kamienie „rzuć, gdy…” (zrobione 26.11.2026, `docs/historia.md`; do oceny na telefonie: siła 50-80%, przerwa
  1,5-0,5 s, próg Odwetu 15% zdrowia, czy widmowa kopia broni jest czytelna, czy nie za dużo efektów przy Stypie
  w tłumie; katana - Sąd Peruna rzucany od razu w pełni naładowany).**
- [ ] **Głębiny (zrobione 26.11.2026 - krok 1-3: zestawy z mieszanymi potworami, losowym bossem i mechaniką,
  przelosowanie za Odłamki Nawii, lepszy łup, kamienie milowe; `docs/historia.md`; do oceny na telefonie - Czarna
  Watra, zestawy, ile odłamków wpada i ile kosztuje przelosowanie, czy łup w Głębinach cieszy):** zwykłe lochy 1-55 (11 lochów
  po 5 poziomów, bez drugiego kręgu), po pokonaniu bossa na 55 wyraźna chwila „Otwierają się Głębiny”. **Osobny obiekt
  w bazie** (decyzja autora) prowadzi do Głębin: własna numeracja (Głębia 1, 2, 3...; w środku siła jak poziomy 56+),
  każde wejście - losowy loch; później losowy zestaw potworów i losowy boss. Do przemyślenia: sufit siły przedmiotów
  (`Items.MAX_LEVEL` 40 -> 55?), zapis (osobny rekord Głębin, przeliczenie starych zapisów ponad 55), drabinka
  odblokowań, drzewko lochów, modyfikatory. Kolejność (decyzja autora): najpierw lochy Ziemi i Arkanów, potem Głębiny.

- [ ] **Loch Ziemi - Kopalnia karłów (zrobiony 26.11.2026, `docs/historia.md`; do oceny na telefonie - siła kretołaków spod ziemi, częstość głazów, Król Karłów):** poziomy 46-50, odporny na ziemię,
  wrażliwy na powietrze. Kretołak (szybki, spod ziemi), karzeł-procarz (kamienie), skalny golem (silny); boss Król
  Karłów Kowal (młot i kowadło: fala, deszcz odłamków, przywołuje golemy); mechanika Osuwiska (głazy ze stropu
  w zapowiedzianych miejscach, zostają chwilę jako osłona przed pociskami).

- [ ] **Loch Arkanów - Wieża Kościeja (zrobiony 26.11.2026, `docs/historia.md`; do oceny na telefonie - siła wybuchu pieczęci, czy kolory pieczęci są czytelne, jajo Kościeja):** poziomy 51-55 (ostatni przed
  Głębinami), odporny na Arkana, wrażliwy na Prawię. Latająca księga (szybka, gryzie), uczeń czarnoksiężnika
  (magiczne pociski), runiczny golem (silny); boss Kościej Nieśmiertelny (śmierć w igle w jajku - trzeba zniszczyć jajo,
  inaczej się odradza; pieczęcie, teleport); mechanika Magiczne pieczęcie (niebieska - premia, czerwona - wybuch).

- **Młot - broń ziemi i Widmowe ostrza miecza (21.11.2026):** zrobione (szczegóły w `docs/historia.md`). Do oceny na
  telefonie: siła i tempo uderzeń młota, rzut (odbicia), skok (czy nie wrzuca w tłum za daleko), trzęsienie (koszt many,
  spowolnienie postaci), czy ostrza miecza nie są za słabe/za mocne, rezerwacja 25% many, kamienie unikalne.

- **Zasada (decyzja autora 25.11.2026): każdy żywioł ma co najmniej 2 bronie - magiczną i fizyczną.** Stan na dziś:
  ogień - glewia (fizyczna), brak magicznej; woda - hydrosfera (magiczna), brak fizycznej; lód - brak obu; Grom - katana
  (fizyczna), brak magicznej; ziemia - młot (fizyczny), brak magicznej; powietrze - łuk (fizyczny), brak magicznej;
  natura - brak obu; Nawia - kosa (fizyczna), brak magicznej; Arkana - księga (magiczna), brak fizycznej; Prawia -
  włócznia (fizyczna), brak magicznej.
  Fizyczne - miecz (bez żywiołu).

- [ ] **Loch natury - Prastary Bór (zrobiony 25.11.2026, `docs/historia.md`; do oceny na telefonie: Żywa puszcza, siła duchów lasu i Leszego):** poziomy **36-40** (drugi krąg od 41),
  żywioł natura (odporność na naturę, wrażliwość na ogień - propozycja Claude). Klimat **Prastary Bór** (grafiki
  z Prastarego Lasu Watry: ogromne dęby, omszałe głazy, świecące grzyby, menhiry). **Boss Leszy z Watry** (gotowy arkusz
  i ataki: korzenie, przebudzenie drzewców, wir liści - dopasowane do telefonu). **Potwory - duchy lasu** (SpriteKiln):
  Błędnik (zwykły - szybki ognik-duch), Borowiec (strzelający - łuk z cierni), dziki drzewiec Leszego (silny, inny niż
  drzewce z Kostura Leszego). **Mechanika Żywa puszcza:** co kilka sekund pod postacią zapowiedź i z ziemi wyskakują
  korzenie, które na chwilę ją unieruchamiają - trzeba się ruszać.

- [ ] **Kostur Leszego - pierwsza broń natury, magiczna (zrobiony 25.11.2026, `docs/historia.md`; do oceny na telefonie: siła trucizny, sadzonki, drzewce, płynność przy pełnych limitach):**
  natura truje - trucizna kumuluje się z każdym trafieniem (do zrobienia razem z kosturem, jak znaki chłodu lodu).
  Mechanika **sadzonek**: dwie umiejętności je zostawiają, dwie z nich korzystają, ale ich nie zużywają.
  - **Zwykły atak** (Claude: „Biegnące Korzenie”): korzenie wystrzeliwują z ziemi i przebijają kilku wrogów po kolei
    (jak łańcuch błyskawic, ale korzenny); kamień unikalny - wróg zabity korzeniami może zostawić sadzonkę.
  - **Strzał nasionem** (Claude: „Żołądź Leszego”): rani każdego trafionego, na końcu zostaje sadzonka; kamień
    unikalny - sadzonka to mięsożerna roślina atakująca pobliskich wrogów.
  - **Oplątanie** (Claude: „Uścisk Boru”): łapie kilku losowych wrogów w promieniu od postaci cierniowymi korzeniami;
    wróg z 50% zdrowia lub mniej zostaje wciągnięty pod ziemię i w tym miejscu wyrasta sadzonka; przynajmniej jeden
    zawsze zostaje wciągnięty (nie elita ani boss); kamień unikalny - cierniowa sadzonka, która strzela cierniami.
  - **Zarodniki** (Claude: „Pylenie Mchu”): wybuch trujących zarodników wokół postaci i wokół każdej sadzonki
    (każdego rodzaju) - obrażenia i zatrucie; kamień unikalny - zatruci wrogowie po śmierci wybuchają zarodnikami.
  - **Przyzwanie** (autor: drzewce albo chodzące ciernie; Claude poleca drzewce - „Strażnicy Boru”): jeden przy
    postaci i po jednym przy każdej sadzonce, atakują wrogów; kamień unikalny - drzewce oplatają wrogów korzeniami.
  - Ustalone 25.11.2026: nazwy z propozycji Claude, przyzwanie to **drzewce** („Strażnicy Boru”), za darmo od
    **lochu 40**, trucizna jako znaki kumulujące się z trafieniami. Limity większe, niż proponował Claude (autor:
    „żeby gracz poczuł się jak pasterz drzew, a nie jego podróbka”): **najwyżej 12 sadzonek** (najstarsza więdnie),
    życie ok. **25 s**; drzewce na czas (ok. **12 s**), **najwyżej 10 naraz** - sprawdzić liczbę klatek na telefonie
    (`tools/combat_bench.gd`). Grafika kostura - generator, drzewiec - SpriteKiln, efekty z kreatora.

- [ ] **Loch mrozu - Lodowe jaskinie (zrobiony 25.11.2026, `docs/historia.md`; do oceny na telefonie: tempo wymarzania, koksowniki, siła potworów i Dziada Mroza):** poziomy **31-35** na drabince
  (`Dungeons.ORDER` po Wulkanicznych równinach; drugi krąg od 36), żywioł lód (odporność na lód, wrażliwość na ogień -
  propozycja Claude). Klimat: **lodowe jaskinie** - niebieski, błyszczący lód, sople, zamarznięte wodospady, kryształy,
  uwięzieni w lodzie wojownicy. **Potwory - duchy zimy:** Zmarzlak (zwykły, zamarznięty trup wojownika), Śnieżnica
  (strzelająca - mroźna wiła rzuca soplami), Lodowy olbrzym (silny - uderza w ziemię, zamraża). **Boss: Dziad Mróz** -
  stary duch zimy z lodową brodą i laską: mroźne tchnienie stożkiem, deszcz sopli z zapowiedzią, lodowe kolce z ziemi,
  w drugiej fazie zamieć. **Mechanika: wymarzanie i ogniska** - postać powoli zbiera chłód i jest coraz wolniejsza,
  płonące koksowniki w lochu ją rozgrzewają i dają premię („Dopóki płonie ogień”). **Marzanna nie jest bossem tego
  lochu** - będzie bossem szczytowym. Grafiki: potwory i boss w SpriteKiln (za darmo), podłoga i ozdoby generatorami
  (jak `tools/sky_floor.py`, `tools/sky_decor.py`), efekty z kreatora; lodowe efekty Watry (`ice_shatter`,
  `frost_lance`, `legend_winter_breath`) do sprawdzenia. Wzór: Podniebne wyspy w `docs/historia.md` (21.11.2026).

- [ ] **Poprawki lodowego rapiera (uwagi autora po teście 25.11.2026; zrobione - `docs/historia.md`; do oceny na telefonie: szansa riposty 35%, Rój Sopli, rozmiar cięcia i efektów):**
  - Riposta Morozka: stawiamy na ziemi krąg na jakiś czas; stojąc w nim, postać ma szansę na ripostę, gdy dosięgnie
    ją atak wroga; kamień unikalny zwiększa szansę, a wróg trafiony ripostą od razu zamarza.
  - Zwykły atak w cyklu: pchnięcie, krótkie proste cięcie w prawo, pchnięcie, cięcie w lewo i tak w kółko.
  - Wypad doskakuje do (oddalonego?) wroga i postać zatrzymuje się przed nim.
  - Grad Pchnięć: kamień unikalny - w trakcie gradu kolce lodu lecą w losowych wrogów.
  - Lodowy Kwiat do wymiany: aura (każde trafienie wystrzeliwuje sople w losowych wrogów) albo przyzwana za postacią
    chmura lodowych kolców, które lecą w losowych wrogów.
  - Nowe, ładne efekty z kreatora dla każdej umiejętności rapiera.
  - Decyzje autora (ankieta 25.11.2026): zamiast Lodowego Kwiatu **chmura kolców** za postacią (na czas, ok. 8 s,
    potem odnowienie); wypad w stronę gałki do pierwszego wroga na drodze, bez gałki do najdalszego w zasięgu
    (zatrzymanie przed wrogiem i pchnięcie); kamień Gradu - **lecące** kolce w losowych wrogów.

- [ ] **Lodowy rapier (zrobiony 25.11.2026, `docs/historia.md`; do oceny na telefonie: tempo pchnięć, 4 znaki chłodu do zamrożenia, roztrzaskanie, siła zasłony, przebarwione efekty), potem loch lodu (do zrobienia):** pierwsza broń lodu - lodowy rapier (fizyczna);
  następnie loch lodu na drabince (31-35, przed kolejnym kręgiem). Ustalone 25.11.2026: za darmo od **lochu 35**;
  wygląd - cienka klinga z przezroczystego, bladoniebieskiego lodu, srebrny kosz rękojeści, efekty biało-błękitne
  z kryształkami i mgiełką mrozu; lód spowalnia i po kilku trafieniach zamraża, a **roztrzaskanie**: zamrożony wróg
  trafiony rapierem pęka i rani sąsiadów. 5 umiejętności (każda z nowym działaniem na 5. i 10. poziomie i kamieniem
  unikalnym, jak inne bronie):
  - **Pchnięcie Szronu** (zwykły atak): szybkie, długie pchnięcie w linię; 5. - co 3. pchnięcie przebija na wylot,
    10. - w miejscu trafienia lodowy kolec;
  - **Wypad** (doskok): błyskawiczny wypad naprzód przez wrogów, zostawia ścieżkę szronu (spowalnia);
  - **Riposta Morozka** (parada): krótka zasłona - ciosy wrogów odbite, potem kontra: mróz zamraża wszystkich wokół;
  - **Grad Pchnięć** (trzymany): seria błyskawicznych pchnięć w stożek, każde dokłada chłodu;
  - **Lodowy Kwiat**: rapier wbija się w ziemię, dookoła wyrastają kryształy; zamrożeni pękają.

- [ ] **Loch światła - Świątynia Słońca (zrobiony 26.11.2026, `docs/historia.md`; do oceny na telefonie):** siła
  Południc (oślepienie 25% na 1,5 s), Żar-ptaków i kumirów, Promienie słońca (czy zapowiedź i cienie kolumn są
  czytelne, czy nie za częste - co 6-9 s), Swarożyc (wypad, promienie z nieba, przywołanie sług).

- [ ] **Żywioł Prawia i Słoneczna włócznia Dadźboga (zrobione 25-26.11.2026, `docs/historia.md`; do oceny na
  telefonie):** 20% chybień oślepionych, leczenie 3%/max 5, siła i tempo pchnięć, zasięg Rzutu, Kołowrót (czy dwa
  obroty i pierścień czytają się dobrze), Zenit (czy deszcz włóczni nie zasłania wrogów), kamienie unikalne, Katakumby
  wrażliwe na Prawię. Później: **Swarożyce** - pomysł autora z 3 aniołami jako kamień unikalny Zenitu (3 świetliści
  wojownicy tną włóczniami dookoła; nowe postacie w SpriteKiln); broń magiczna Prawii.

- **Duże pomysły autora (19.11.2026) - kolejność proponowana przez Claude, do potwierdzenia:**
  1. ~~**Aury rezerwujące manę**~~ - zrobione 19.11.2026 (krok 1: 8 aur, krok 2: pozostałe 13 i premia przedmiotów
     „mniejsza rezerwacja many”; szczegóły w `docs/historia.md`). Do oceny na telefonie: siła aur, rezerwacja, szanse
     kamieni aur (25% skrzynia Wodza, 12% skrzynia na mapie lochu, od lochu 8).
  2. ~~**3 miejsca na przedmioty specjalne**~~ - zrobione 19.11.2026 jako **talizmany** (10 efektów, poziomy 1-10 za
     duplikaty, skrzynie na mapie lochu i Krąg Żertwy od lochu 5; szczegóły w `docs/historia.md`). Do oceny na
     telefonie: siła i szanse efektów, jak często wypadają. Pomysły na kolejne efekty (z legend Watry): echo (Kieł Alfy),
     jad (Pierścień Królowej), pajączki z zabitych (Jedwabny Kokon), strach (Róg Biesa), ślad piorunów przy skoku.
  2b. ~~**Nowości z Path of Exile**~~ - zrobione 20.11.2026 (10 kamieni wspierających i 10 talizmanów, szczegóły
     w `docs/historia.md`). Do oceny na telefonie: siła, czy nie za dużo naraz w łupie.
  3. ~~**Drzewko lochów zamiast ulepszeń lochów**~~ - zrobione 20.11.2026 (13 węzłów w 4 gałęziach, punkt za przebity
     poziom lochu, szczegóły w `docs/historia.md`). Do oceny na telefonie: siła węzłów, czy Wędrowne cele nie za częste.
  4. ~~**Bez złota - waluta-przedmioty jak orby w PoE**~~ - zrobione 20.11.2026 w 3 krokach (runy i kowal; złoto
     zastąpione rudą, wymianą run, Pieczęcią Oręża i zakładkami za lochy; Napad Hordy i wykuwanie z rudy - szczegóły
     i ustalenia w `docs/historia.md`). Do oceny na telefonie: jak często wypadają runy, ile rudy na wyprawę, kurs
     wymiany u kupca, koszty kamieni w odpryskach x3, szansa Pieczęci Oręża 3%, Napad Hordy (45 s, 3 strony, 6-10 rudy),
     wykuwanie za 20 rudy. W przyszłości (autor): więcej rodzajów rudy, różne rodzaje drewna i wiele rodzajów
     magicznego pyłu.
  5. ~~**Symulowany rynek**~~ - zrobiony 20.11.2026 jako targ w bazie (szczegóły w `docs/historia.md`). Do oceny na
     telefonie: tempo rynku (chwila co 10 min, offline do 12 h), ceny bazowe na giełdzie, jak szybko schodzą własne
     oferty, czy pasek skrótów w dwóch kolumnach jest wygodny.
  - ~~**Księga Arkanów**~~ - zrobiona 21.11.2026 (szczegóły w `docs/historia.md`; do oceny na telefonie: siła czarów,
    koszt many promienia, rezerwacja kul, czy efekty nie zasłaniają wrogów, wybór broni na start). Ustalenia z ankiety: broń magiczna, nowy żywioł **Arkana** (fioletowo-białe efekty,
    działanie: trafienia wysysają manę), nowe premie przedmiotów „+% obrażeń magicznych” (cała broń magiczna: księga
    i hydrosfera) i „+% szybkości rzucania” (broń magiczna przyspiesza tylko od niej, reszta - od szybkości ataku).
    Wybór broni na start nowej postaci: miecz, łuk albo księga; dwie niewybrane odblokowują się na 5. poziomie lochu
    (stare postacie: księga od lochu 5). Czary: Pociski Arkanów (zwykły atak - 3 pociski po łuku / chaotycznie w losowych
    wrogów, jeden w najbliższego; ogon wygina się po torze - rysowany w grze; unikalny: z trafionego 3 odłamki w pobliskich),
    Krąg Mocy (krąg pod postacią, obrażenia obszarowe; unikalny: krąg zostaje i daje siłę czarów i +pociski),
    Kule Arkanów (aura rezerwująca manę - kule krążą wokół postaci, obrót od szybkości rzucania, wielkość i promień od
    obszaru, 10. poziom +1-2 kule; unikalny: druga orbita w drugą stronę), Promień Arkanów (trzymany - w najbliższego,
    obszar wokół celu; unikalny: od postaci emanuje magia), Pieczęcie Wybuchu (kręgi pod kilkoma wrogami, po chwili
    wybuch; unikalny: kręgi łączy raniąca wiązka). Efekty z kreatora PixelLab. Wszystko w jednym PR.
  - **Przebudowa przedmiotów (pomysły autora i ankieta 21.11.2026 - ustalone, do zrobienia w kilku PR):**
    Przegląd innych H&S: PoE (tiery wg poziomu przedmiotu, unikaty z wąskimi widełkami), Diablo 4 (Greater Affix -
    premia ponad widełki ze znaczkiem), Last Epoch (T1-T7, najwyższe tylko z łupu, potencjał kowalski), Diablo 2 (bazy).
    - **Sufit siły:** najlepszy tier premii możliwy od **lochu 40**; głębiej rośnie tylko szansa na rzadkie rzeczy
      (legendy, unikaty, premie ponad widełki), a nie liczby. Uwaga: potwory 40+ też muszą rosnąć wolniej (symulacja).
    - **Tiery:** 7 (T1 najlepszy), mały kolorowy znaczek T1-T7 przy premii; szersze widełki.
    - **Liczba premii:** magiczny 1-2, rzadki 3-5, **legendarny zawsze 6** (bardzo rzadki, ok. 0,5% łupu, częściej
      głębiej, pomarańczowy, słup światła).
    - **Ponad widełki:** każda premia z łupu ma 3% szansy na wartość do +30% ponad najlepszy tier (od lochu 40 częściej,
      do 5%) - specjalna ramka i znaczek; **wszystkie** premie ponad - inna ramka i przedrostek **„Anielski”**.
      Runy: tylko nowa, bardzo rzadka **Runa Bogów** podnosi jedną premię ponad widełki (zwykłe runy nigdy).
    - **Potencjał kowalski:** każdy przedmiot 15-25 punktów, runy go zużywają (Szlif 1 ... Pieczęć 4), bez potencjału -
      koniec przeróbek; plus bardzo, bardzo rzadka runa, która przywraca potencjał.
    - **Bazy:** 3 na każde miejsce, każda z własną stałą cechą (np. hełm: zdrowie / mana / odporność; pierścień rubinowy /
      szafirowy / złoty); przy wykuwaniu wybór miejsca i bazy.
    - **Nowe premie:** +poziom umiejętności („+1 do poziomu X”, „+1 do wszystkich umiejętności broni”), rodzaje
      umiejętności (+% obrażeń pocisków / obszarowych / czarów / wręcz / przywołań i aur, szybkość pocisków, czas trwania),
      warunkowe i łup („przeciw podpalonym”, „przy pełnym zdrowiu”, „po zabiciu: szybkość”, % rzadkości i ilości łupu,
      % rudy). Bez osobnych premii na każdy żywioł.
    - **Unikaty:** stałe statystyki (wąskie widełki), mocno zmieniają działanie postaci albo umiejętności; na start **6**
      (zaakceptowane 21.11.2026, po jednym na miejsce, każdy ze stałą cechą swojej bazy): Oko Licha (kolczyk - bez
      krytyków, co 4. trafienie x3, +10-14% szybkości ataku i rzucania), Korona Czarnoboga (hełm - umiejętności i aury
      za zdrowie zamiast many, +35-40% obrażeń, +15-20% zdrowia), Ostatnia Warownia (zbroja - za wroga blisko +2%
      obrażeń i +1% odporności, do 20 wrogów, -20% ruchu), Ślady Swaroga (buty - płonący ślad 2 s, 25-30% obrażeń broni
      na sekundę i podpalenie, +8-10% ruchu, -15% zdrowia), Pierścień Strzyboga (pierścień - pocisk przy pierwszym
      trafieniu dzieli się na 3 odłamki, -25% obrażeń pocisków), Zwierciadło Mokoszy (amulet - umiejętność poza zwykłym
      atakiem powtarza się po 0,4 s z 55-60% siły, koszt many x1,8). Ankieta: kowal nie przerabia unikatów wcale,
      kolor złoto-brązowy ze słupem światła, szansa 0,2% od lochu 10 rosnąca do 0,5% na lochu 40; później najlepsze
      z bossów szczytowych.
    - **Stare przedmioty:** przeliczone na nowe (najbliższy tier, domyślna baza, pełny potencjał kowalski).
    - ~~Esencja z duplikatów unikatów~~ (zrobiona 21.11.2026 - poziomy unikatów 1-5, `docs/historia.md`; do oceny:
      +10% na poziom, koszt 1-2-3-4). Nazwa legendy i unikatu nad nim na ziemi - odrzucona na razie 21.11.2026.
    - Kolejność PR: (1) ~~tiery, sufit, widełki, bazy, nowe premie, przeliczenie starych~~ (zrobione 21.11.2026,
      `docs/historia.md`; do oceny na telefonie: wzrost potworów po lochu 40, ceny i szanse T1-T7); (2) ~~legendarne, ponad widełki,
      „Anielski”, Runa Bogów, potencjał kowalski~~ (zrobione 21.11.2026; do oceny: szansa na legendę 0,5-1,5%, koszty
      run w potencjale); (3) ~~6 unikatów~~ (zrobione 21.11.2026; do oceny: siła każdego, czy 0,2-0,5% nie za rzadko,
      własne ikony unikatów); (4) ~~pokaz łupu~~ (zrobione 21.11.2026; do oceny: czy słupy nie za słabe / za mocne,
      głośność dźwięków, czy strzałka „lepszy” dobrze trafia).
  - **Nowe bronie:** ~~łuk~~ (zrobiony 20.11.2026, `docs/historia.md`), ~~broń magiczna~~ i ~~wybór broni na start~~ (Księga Arkanów, 21.11.2026). Każda broń to duża
    praca (5 umiejętności, efekty, kamienie unikalne) - po jednej.
  - **Mroczna kosa (ustalenia z autorem 21.11.2026, w 2 PR):** żywioł **Nawia** (trafienia wysysają trochę życia,
    trafiony wróg 2 s zadaje mniej obrażeń), za darmo od **lochu 25**. Efekty **czarno-białe, więcej czerni** (czarne
    cięcia z białymi brzegami i iskrami - czytelne na ciemnych podłogach), cięcia gasną powoli (efekt na wiele klatek).
    Umiejętności (pomysły autora poza Żniwem):
    - **Żniwo** (zwykły atak): szeroki zamach łukiem; 5. - co trzeci pełny obrót, 10. - smuga Nawii; unikalny - po
      15 trafieniach fala Nawii dookoła.
    - **Taniec Marzanny** (jak Violation z BDO): kilka kroków naprzód z kosą wirującą nad głową; ponowne stuknięcie
      płynnie przedłuża (drugi raz szybciej, kierunek z gałki); ostatni cios (drugiego użycia albo pierwszego, gdy nie
      przedłużono) - cięcie po skosie, które odpycha. 5. - wir +30%, 10. - końcowe cięcie zostawia raniącą smugę;
      unikalny - przy końcowym cięciu wylatuje **wirujące** ostrze, które przez kilka sekund leci od wroga do wroga,
      na końcu wybucha.
    - **Pokos** (ładowany): cios w stożek ze ściętym czubkiem, im dłużej trzymany, tym większy obszar i obrażenia;
      5. - ładuje się o 1/3 szybciej, 10. - pełne naładowanie ogłusza; unikalny - w stożku wybucha Nawia rzędami,
      kolejne wybuchy idą **od prawej do lewej względem postaci**.
    - **Postać Mary** (jak śmierciożercy z Harry'ego Pottera): postać zmienia się w chmurę mgły sterowaną gałką
      (szybka), za nią długi czarny ogon wyginający się za ruchem, z cząsteczkami; trafieni wrogowie dostają klątwę,
      po końcu formy pod każdym przeklętym wybuch. 2,5 s, nietykalna, drugie stuknięcie kończy wcześniej (propozycje
      Claude bez sprzeciwu autora). 5. - dłużej, 10. - wybuch klątwy rani też wrogów obok; unikalny - dwie dodatkowe
      chmury same latają po lochu i namierzają wrogów.
    - **Cięcie Światowida**: 4 cięcia układają się w kwadrat dookoła postaci, po chwili wybuchają na zewnątrz;
      5. - wybuch +30%, 10. - wybuch dwa razy; unikalny - 3 dodatkowe kosy: 4 takie kwadraty (2x2) dookoła postaci.
    - PR 1: ~~kosa, Nawia, Żniwo, Pokos, Światowid~~ (zrobione 21.11.2026, `docs/historia.md`); PR 2: ~~Taniec
      Marzanny, Postać Mary~~ (zrobione 21.11.2026; do oceny: okno przedłużania tańca, czas i szybkość Mary).
  - **Rzadki przedmiot odblokowujący dowolną broń za darmo** - mały, można dorzucić przy okazji.
  - ~~**Filtr łupu**~~ - zrobiony 21.11.2026 (szczegóły w `docs/historia.md`; do oceny na telefonie: próg Automatu,
    lista premii Automatu, czytelność okna). Filtr dla kamieni szlachetnych - zrobiony 27.11.2026 (ocena 1-5 gwiazdek
    zamiast stopni; do oceny na telefonie: progi gwiazdek, czy wysokie lochy nie dają za słabych ocen).

- **Boss w lochu (12.11.2026):** zrobione (szczegóły w `docs/historia.md`); do oceny na telefonie: czas zapełniania
  paska (100 żaru), trudność Wodza, czytelność ostrzeżeń. Model, animacje i efekty
  Wodza gotowe; skrzynia daje żar i 3 przedmioty.

- **Rozwój postaci (12.11.2026):** poziomy doświadczenia, auto atak i skróty deweloperskie (+1 poziom, +100 żaru,
  postać od nowa) zrobione (szczegóły w `docs/historia.md`). Do oceny na telefonie: tempo awansów (krzywa w
  `HeroLevels`), czy Wódz robi się łatwiejszy. Pasek many i okno „Postać” ze statystykami zrobione - manę zużyją umiejętności.
  Przedmioty zrobione (12.11.2026, szczegóły w `docs/historia.md`). Do oceny na telefonie: szansa łupu z goblinów (2,5%),
  siła premii, ceny, czytelność okna na 16:9 (przewija się). Na co wydawać złoto - do ustalenia (kowal, sklep?).
  Umiejętności miecza zrobione (12.11.2026, szczegóły w `docs/historia.md`). Do oceny na telefonie: koszty many
  i odnowienia, siła Młynka/Rzutu/Rozłupania, czy auto atak z Młynkiem nie jest za mocny, ceny (100-1500 zł).
  Mgnienie działa jak w Watrze; „wirujące Mgnienie” (skoki w trakcie Młynka) - autor jeszcze nie wie, czy w tę stronę.
  Kamienie w umiejętnościach i ekwipunku zrobione (12.11.2026, szczegóły w `docs/historia.md`). Do oceny na telefonie:
  szanse łupu (goblin 1,2%, skrzynia 80% + 30%, klucz 4-15%, dłuto 6-20%), siła kamieni (Żar, Piorun, Mnożenie),
  czytelność gniazd w oknach, czy Szron i Żar dobrze widać na goblinach (znaczki rysowane w kodzie - może efekty z kreatora).
  Poziomy umiejętności zrobione (13.11.2026, szczegóły w `docs/historia.md`). Do oceny na telefonie: ceny ulepszeń
  (40-200 zł x poziom), czy +10% obrażeń na poziom jest odczuwalne, czy nowe działania z 5. i 10. poziomu są widoczne
  i nie za mocne (wybuch Młynka, drugi miecz Rzutu, wir po Mgnieniu - efekty pożyczone z innych umiejętności).
  Kamienie unikalne (po jednym na umiejętność) i Mgnienie z odnowieniem zrobione (13.11.2026, szczegóły w
  `docs/historia.md`). Do oceny na telefonie: szansa łupu (3-8% ze skrzyni Wodza od 5. poziomu), czy Młynek bez
  odnowienia nie jest za mocny (mana 1/3 kosztu na sekundę), siła fal Rozłupania i fali cięcia.
  Mgnienie jak Flicker Strike i trudniejsze głębokie lochy zrobione (13.11.2026). Do oceny na telefonie: czy 2 many za
  zabicie skokiem to dobry zwrot, czy 70 potworów naraz nie zwalnia telefonu, czy krzywa siły (100. poziom x113) pasuje.
  Później może: więcej kamieni unikalnych na umiejętność (autor: „na razie po jednym”).
  Kamienie bez stopni (ulepszanie złotem i odpryskami, szlachetne z 2-5 premiami, sprzedaż i rozbijanie, sakwa
  z filtrami) zrobione 15.11.2026 (szczegóły w `docs/historia.md`). Do oceny na telefonie: ceny ulepszeń (80-1700 zł
  za poziom, 2-20 odprysków) wobec złota z lochów, siła 10. poziomu, czy szlachetne nie są za słabe/za mocne
  (premia x0,6 przedmiotu), wygoda zaznaczania kilku w sakwie.

- **Drugi loch - Zatopione podziemia (15.11.2026):** zrobiony (szczegóły w `docs/historia.md`). Do oceny na telefonie:
  siła topielców, żabołaków i topielic wobec goblinów 11+, czy przemoczenie i lód nie spowalniają za mocno, ataki
  Wodnika (czy fala/wir/krople są czytelne i do uniknięcia), podłoże (płycizna z liliami - czy potwory dobrze widać).
  Wystrój lochów (ozdoby z Watry, poświaty) zrobiony 15.11.2026 - do oceny: gęstość ozdób, czy nie zasłaniają potworów.
- **Trzeci loch - Katakumby (15.11.2026):** zrobiony (szczegóły w `docs/historia.md`). Do oceny na telefonie: czy
  wstawanie szkieletów jest czytelne i nie irytujące, siła rycerzy, ataki Nekromanty (krąg z luką, wiązka).
- **Czwarty loch - Górskie równiny (15.11.2026):** zrobiony (szczegóły w `docs/historia.md`). Do oceny: doskoki
  wojowników, porażenie, ataki Gromoskrzydłego.
- **Piąty loch - Wulkaniczne równiny (15.11.2026):** zrobiony (szczegóły w `docs/historia.md`). Do oceny: podpalenie,
  płonąca ziemia, czytelność salamander na bazalcie, ilość lawy na podłożu, ataki Żywiołaka. Dalej (autor: po jednej
  krainie na żywioł broni) - kolejne lochy dla nowych broni; potem Pajęcze korzenie / Oblężony gród.
- **Drabinka lochów po 5 poziomów (21.11.2026):** zrobiona (szczegóły w `docs/historia.md`). Do oceny na telefonie:
  czy lochy nie zmieniają się za szybko, czy drugi krąg (te same lochy, silniejsze potwory) nie nudzi.
- **Szósty loch - Podniebne wyspy (21.11.2026):** zrobiony (ustalenia i szczegóły w `docs/historia.md`). Do oceny na
  telefonie: siła wiatru (czy podmuch nie irytuje), liczba i siła trąb, czy jasne wiły i latawce widać na mgle, przelot
  latawców, wciąganie wichrowców, ataki Gryfa (zwłaszcza trąby w pościgu razem z wędrownymi).

- **Baza: żar i złoto (12.11.2026):** zrobione (szczegóły w `docs/historia.md`). Do oceny na telefonie: ceny ulepszeń
  i ich odczuwalność (czy +10% potworów widać), ceny kowala i kupca (przedmioty u kupca tanie wobec klucza),
  czy pasek skrótów nie zasłania widoku na 16:9.

- **Czytelniejsze okno „Postać” i kamienie (13.11.2026):** zrobione (szczegóły w `docs/historia.md`). Do oceny na
  telefonie: czy zakładki i wybór kamienia są wygodne, czy opisy pod gniazdami są czytelne (czcionka 9 px).
  Do decyzji później: krótsze porównanie przedmiotów (tylko zmieniające się liczby ze strzałkami).

- **Więcej statystyk na przedmiotach (13.11.2026):** zrobione, także drugi rzut - obszar umiejętności, unik, zasięg
  zbierania, więcej żaru (szczegóły w `docs/historia.md`). Do oceny na telefonie: czy unik 2-4% na przedmiot jest
  odczuwalny, czy +żar nie skraca za bardzo drogi do Wodza. Na później: nowe premie w kamieniach.

- **Elektryczna katana, znak przemoczenia, combo wody z Gromem i lodem (15.11.2026):** zrobione (szczegóły
  w `docs/historia.md`). Katana przebudowana tego samego dnia (szermierka zamiast czarów: Taniec ostrza, Riposta,
  ładowany Sąd Peruna, Błysk Peruna). Do oceny na telefonie: tempo i siła cięcia katany wobec miecza, czy porażenie
  (+15%) i przeskok pioruna są odczuwalne, czy Taniec ostrza nie wrzuca w tłum, czas gardy Riposty (3 s), ładowanie
  Sądu Peruna (1,5 s, 60-200 px), czy krople przemoczenia widać w tłumie, siła combo (+30%, zamrożenie Szronem).
  Kamienie unikalne katany zrobione 15.11.2026 - do oceny ich siła (łuk 50%, łańcuch kontr 50% do 12 wrogów,
  2-6 pełzających piorunów po 60%). Później: dźwięk pioruna.
  Krąg stali (nowa umiejętność miecza zamiast Mgnienia) zrobiony 15.11.2026 - do oceny na telefonie: siła i czas
  kręgu (3 miecze, 6 s, 0,6 siły), czy widmowe miecze widać w tłumie. Kamień unikalny (Wiecznej Stali, krąg bez
  końca za 6 many/s) zrobiony 15.11.2026 - do oceny koszt many na sekundę.

- **Hydrosfera: Wodny Strażnik i kamienie unikalne (14.11.2026):** zrobione (szczegóły w `docs/historia.md`). Ocenione
  przez autora 15.11.2026: Strażnik, kamienie i liczba fal na ekranie w sam raz.

- **Hydrosfera (14.11.2026):** zrobiona (szczegóły w `docs/historia.md`). Balans (siła, Wir, Gejzery, Strażnik,
  kamienie unikalne, cena 4500 zł) oceniony przez autora 15.11.2026: w sam raz. Znak przemoczenia i combo z Gromem
  i lodem zrobione 15.11.2026.

- **Glewia ognia i kolczyk z kłem (13.11.2026):** zrobione (szczegóły w `docs/historia.md`). Balans glewii (siła,
  zasięg, podpalenie, kamienie unikalne, efekty, cena 3000 zł i próg Wodza 10) oceniony przez autora 15.11.2026: w sam
  raz. Wcześniej do oceny na telefonie:
  siła i zasięg umiejętności glewii wobec miecza, czy podpalenie jest odczuwalne, nowe działania 5. i 10. poziomu
  (propozycje Claude), cena 3000 zł i próg Wodza 10, czy płonący krąg i pas ognia nie zasłaniają wrogów, liczba klatek
  w Tańcu płomieni z ogniem na ziemi. Po poprawkach 14.11.2026 (Płonąca bruzda zamiast doskoku, nowy Taniec, zwężona
  smuga pchnięcia): czy wachlarz bruzdy trafia, czy seria cięć tańca czyta się na telefonie. Kamienie unikalne glewii zrobione 14.11.2026 - do oceny ich siła (Ognisty Deszcz 3x60%,
  Rykoszet 3 odbicia). Własne ikony glewii zrobione 14.11.2026 (do oceny na telefonie). Później:
  kolor liczb obrażeń od ognia.

- **Żywioły i wiele broni (13.11.2026):** etap 1 zrobiony - fundament żywiołów, mistrzostwo broni odblokowuje
  umiejętności, żar ulepsza umiejętności, złoto - drzewko lochów za punkty z przebitych poziomów (szczegóły i decyzje w `docs/historia.md`).
  Do oceny na telefonie (balans): ceny ulepszeń umiejętności w żarze (te same liczby co dawniej w złocie) i ulepszeń
  lochów w złocie (te same co dawniej w żarze), czy złota i żaru starcza; czy napis „Nowa umiejętność” jest widoczny.
  Dalej: kolejne bronie po jednej, każda dopracowana, z działaniem swojego żywiołu (Elements.EFFECTS): łuk, hydrosfera (zrobiona),
  mroczna kosa, ostrza na łańcuchach, księgi żywiołów, sztylety powietrza, glewia ognia (zrobiona), lodowy rapier,
  elektryczna katana (zrobiona 15.11.2026), kostur nekromancji; zmiana broni w bazie i kupno za złoto przed progiem (`Weapons.unlock`, `price`);
  kamienie dodające mieczowi żywioł; później odporności bohatera i potwory bijące żywiołami. Do decyzji: światło.

- **Cele na mapie lochu za żar (pomysł z Dwarven Realms, decyzja autora 16.11.2026):** przy progach paska przyzwania
  25/50/75% `DungeonLevels.summon_cost` na mapie pojawia się cel (losowy z puli, bez powtórek w jednym zejściu), żeby
  między falami było dokąd biec. Ustalone z autorem (ankieta 16.11.2026) - wszystkie 5 celów:
  - skrzynia (stań przy niej 1,5 s - przedmiot albo kamienie, mniej niż skrzynia Wodza),
  - kapliczka (dar bóstwa na 60 s: Perun obrażenia, Swaróg szybkość ataku, Mokosz leczenie, Weles łup),
  - Skarbnik - uciekający złocisty duch górnika, trafienia wybijają złoto, po 15 s znika (nie Ultimatum z Watry) - zrobiony,
  - Krąg Żertwy - zabij 80 potworów w kręgu, krąg sam wypuszcza paczki potworów (na razie te same co w lochu, kiedyś
    może własne); nagroda: wybór 1 z 3 (przedmiot / kamień / żar), kiedyś może unikalny łup,
  - Kryształ Watry - obroń przez 20-30 s, nagroda kamienie i odpryski.
  Skrzynia i kapliczka zrobione 16.11.2026 (szczegóły w `docs/historia.md`) - do oceny na telefonie: czy strzałki
  i słup światła są czytelne, 1,5 s przy skrzyni w tłumie, siła darów, łup skrzyni. Skarbnik zrobiony 16.11.2026 - do oceny: czy da się go złapać
  (8 trafień w 15 s), ile złota daje, czy widać go w tłumie. Krąg Żertwy i Kryształ Watry zrobione 16.11.2026 -
  do oceny: 80 daniny w 75 s, czy krąg jest czytelny w tłumie, zdrowie kryształu (600 x siła poziomu), nagrody.
  Na później: unikalne potwory Żertwy i unikalny łup (pomysły autora), Uroczysko z Watry.
  Niezrobiony cel zostaje po przyzwaniu Wodza. Pula rośnie z głębokością co 5 albo 10 poziomów (propozycja Claude:
  skrzynia od 1., kapliczka od 5., Skarbnik od 10., Żertwa od 15., Kryształ od 20.). Wskazanie: strzałka z ikoną
  przy krawędzi ekranu, napis i dźwięk przy pojawieniu się, słup światła nad celem; cel najwyżej ~1,5 ekranu od postaci. Mechaniki i grafiki do przeniesienia z Watry: `scripts/dungeons.gd` (`MECHANICS`), `dungeon_chest.gd`,
  `dungeon_shrine.gd`, `skarbnik.gd`, `zertwa.gd`, `watra_crystal.gd` (Uroczysko na później).
  Drabinka odblokowań zrobiona 16.11.2026 (tylko pokazuje istniejące progi; szczegóły w `docs/historia.md`).
  Modyfikatory lochów zrobione 16.11.2026 (od 20. poziomu, 4 na start) - do oceny na telefonie: czy premie są warte
  utrudnień, czy Krwawy księżyc i Żarliwa Horda razem nie są za trudne.
  Klucze z bossów do specjalnych lochów (np. do Żmija Gorynycza): decyzja autora - rzadko ze skrzyni bossa; do zrobienia
  razem z Żmijem (punkt niżej).

- **Wiele postaci (pomysł autora 16.11.2026):** zrobione (szczegóły w `docs/historia.md`). Do oceny na telefonie: czy
  stara postać przeszła bez strat, wygoda kart i formularza (klawiatura), wspólna skrzynia między postaciami.

- ~~**Boss szczytowy: Żmij Gorynycz**~~ (zrobiony 22.11.2026, `docs/historia.md`; do oceny: siła, szansa 5% na klucz,
  klucz zużywany dopiero po zwycięstwie, unikaty Kieł i Łuska Gorynycza). Kolejni bossowie szczytowi - do ustalenia;
  **Marzanna ma być jednym z bossów szczytowych** (decyzja autora 25.11.2026 - nie boss lochu mrozu).

## Pomysły (luźne, od Claude - czekają na decyzję autora)

- Watra jako „serce” ekranu startowego: animowany ogień, który przygasa, gdy długo nie grasz, i rozpala się po powrocie.
- Postęp offline: robotnicy Ostoi zbierają drewno i kamień, gdy telefon leży w kieszeni (jak obozy w BDO).
- Wspólne dane z Watrą (nazwy przedmiotów, potworów, słowniczek tłumaczeń), żeby obie gry trzymały ten sam świat.
- Przedmioty: lewitujący miecz wygląda jak założona broń (stalowy, runiczny…); legendy z bossów; nazwy rzadkich
  przedmiotów składane z dwóch słów (jak w Watrze); kropka „nowe” na przycisku „Menu”, gdy w torbie jest nowy łup;
  porównanie z założonym przedmiotem także na ziemi (strzałka w górę nad lepszym).
