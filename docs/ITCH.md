# Watra Mobile na itch.io

Wczesna wersja gry w przeglądarce na itch.io (plan: `docs/ROADMAP.md`, „Wydanie na itch.io”).

## Budowanie paczki (Claude w chmurze)

```bash
tools/build_web.sh
```

Paczkę buduje też `tools/publish_apk.sh` (po każdym scaleniu do main) i kładzie na gałęzi `apk` - autor pobiera ją
z https://github.com/slota145/Watra-Mobile/raw/apk/WatraMobile-web.zip .

Wynik: `build/WatraMobile-web.zip` (około 21 MB; `index.html` w głównym folderze paczki - tego wymaga itch.io).
Ustawienia eksportu: „Web - itch.io” w `export_presets.cfg` - wariant bez wielu wątków (działa bez
SharedArrayBuffer), bez map normalnych SpriteKiln (gra nie ma świateł 2D, paczka mniejsza o połowę).
W przeglądarce: obraz skalowany płynnie (`window/stretch/scale_mode.web="fractional"` w `project.godot`), żeby
wypełniał okno itch.io bez czarnych ramek (na telefonie zostaje skalowanie całkowite); przycisk „Aktualizuj”
wyłączony (`Updater`); zapis w przeglądarce (IndexedDB), także przy przejściu do innej karty.

## Obrazki na stronę

- Okładka: `python tools/itch_cover.py` (tło menu z logo, pas z grodem, powiększenie 2x bez rozmycia).
- Zrzuty: `SCRIPT=tools/itch_shots.gd tools/screenshot.sh <prefiks> <scena>`, sceny `grod`, `horda`, `ogien`,
  `zmij`, `kosciej`, `postac`, trzeci argument - język `pl`/`en` (postać na 30. poziomie z umiejętnościami i łupem, tłum, czary w ruchu) - gotowe
  w `docs/itch/`. Po większych zmianach wyglądu gry warto je zrobić od nowa.

## Wgranie na itch.io (autor, krok po kroku)

1. Załóż konto na https://itch.io (prawy górny róg: „Register”).
2. Kliknij strzałkę przy swoim nicku -> **„Upload new project”**.
3. Wypełnij:
   - **Title:** `Watra` (albo `Watra Mobile`)
   - **Project URL:** np. `watra` (adres będzie `twojnick.itch.io/watra`)
   - **Short description or tagline:** `Dopóki płonie ogień, Ostoja trwa / While the fire burns, Ostoja endures`
   - **Classification:** `Games`
   - **Kind of project:** **`HTML`** (ważne - gra w przeglądarce)
   - **Release status:** `In development`
   - **Pricing:** `No payments` (albo `$0 or donate`)
4. **Uploads:** „Upload files” -> wybierz `WatraMobile-web.zip` -> zaznacz **„This file will be played in the browser”**.
   Opcjonalnie dodaj też `WatraMobile.apk` (bez zaznaczania) - do pobrania na Androida.
5. **Embed options:**
   - **Viewport dimensions:** `450` x `800` (pionowo; mieści się na ekranie laptopa)
   - zaznacz **„Mobile friendly”**, orientacja **„Portrait”**
   - zaznacz **„Fullscreen button”**
   - **„Automatically start on page load”** - nie zaznaczaj (gra ładuje się po kliknięciu „Run game”)
   - **„SharedArrayBuffer support”** - nie zaznaczaj (niepotrzebne)
6. **Details:** opis (gotowy niżej), **Genre:** `Action` lub `Role Playing`, **Tags:** np. `pixel-art`,
   `dungeon-crawler`, `slavic`, `mythology`, `loot`, `bullet-hell`, `singleplayer` (bez `roguelike` - gra nim nie jest).
   Języki: polski i angielski.
7. **Cover image:** `docs/itch/okladka.png` (630x500). **Screenshots:** `docs/itch/zrzut_1_grod.png` …
   `zrzut_6_postac.png` w tej kolejności (gród, horda goblinów, Wulkaniczne równiny, Żmij Gorynycz, Wieża Kościeja,
   okno „Postać”) - napisy po polsku; ten sam zestaw z angielskimi napisami: `zrzut_en_1_grod.png` …
   `zrzut_en_6_postac.png`. Propozycja: najpierw angielskie (itch.io odwiedza głównie świat anglojęzyczny), po nich
   2-3 polskie, np. gród i Żmij. Pliki pobierzesz z GitHuba (folder `docs/itch`, plik -> przycisk „Download raw file”) albo
   z własnego klonu po `aktualizuj.ps1`.
8. **Community:** „Comments” - włączone, żeby gracze mogli pisać opinie.
9. **Visibility & access:** na początek **„Restricted”** (widzą tylko osoby z linkiem) albo **„Draft”** do sprawdzenia;
   gdy wszystko gra - **„Public”**.
10. „Save & view page” -> sprawdź, czy gra się uruchamia (pierwsze ładowanie kilka-kilkanaście sekund).

Nowa wersja gry: w „Edit game” usuń stary plik .zip i wgraj nowy (zaznacz znowu „played in the browser”).
Zapisy graczy zostają (są w przeglądarce, nie w paczce).

## Opis strony (do wklejenia)

**Polski**

> **Watra** - słowiański świat zalała Horda. Ostatnia osada, Ostoja, trwa dopóki płonie jej ogień - Watra.
>
> Schodź do lochów pełnych goblinów, topielców, szkieletów i dawnych bóstw, pokonuj bossów, zbieraj łup
> i rozpalaj Watrę coraz mocniej. Jedenaście broni z własnymi umiejętnościami, kamienie, aury, talizmany,
> 11 lochów i bezdenne Głębiny.
>
> Gra na telefon trzymany pionowo - steruje się jednym kciukiem. Na komputerze myszka działa jak palec.
>
> **To wczesna wersja** - bardzo chętnie przeczytam Twoją opinię w komentarzach:
> - Czy sterowanie jednym kciukiem jest wygodne?
> - Czy walka daje satysfakcję?
> - Co było niejasne na początku?
> - Czy chcesz grać dalej - i dlaczego?

**English**

> **Watra** - a Slavic world flooded by the Horde. The last settlement, Ostoja, endures as long as its fire burns -
> the Watra.
>
> Descend into dungeons full of goblins, drowners, skeletons and old gods, defeat bosses, collect loot and make
> the Watra burn ever brighter. Eleven weapons with their own skills, gems, auras, talismans, 11 dungeons and the
> bottomless Depths.
>
> Made for a phone held upright - play with one thumb. On a computer, the mouse works like a finger.
>
> **This is an early version** - I'd love to read your feedback in the comments:
> - Is one-thumb control comfortable?
> - Does the combat feel satisfying?
> - What was unclear at the start?
> - Do you want to keep playing - and why?
