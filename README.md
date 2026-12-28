# Bomb Defusal na Nintendo Wii U

[![Wydanie](https://img.shields.io/github/v/release/multicolor-rgb/Bomb-Defusal-U?label=wydanie&color=ff8a1f)](https://github.com/multicolor-rgb/Bomb-Defusal-U/releases/latest)
[![Strona projektu](https://img.shields.io/badge/strona-GitHub%20Pages-ff8a1f)](https://multicolor-rgb.github.io/Bomb-Defusal-U/)
![Platforma](https://img.shields.io/badge/platforma-Nintendo%20Wii%20U-ff8a1f)

**Nieoficjalny port gry Bomb Defusal na Nintendo Wii U.** Stąpaj po wszystkich płytkach, zanim spali się lont. Bomba patrzy.

![Bomb Defusal na Nintendo Wii U](assets/poster.png)

[**Pobierz najnowsze wydanie**](https://github.com/multicolor-rgb/Bomb-Defusal-U/releases/latest) · [Strona projektu](https://multicolor-rgb.github.io/Bomb-Defusal-U/) · [Oryginalna gra](https://github.com/pavloant/bomb-defusal)

## Podziękowania dla twórcy

Serdeczne podziękowania dla **Pawła (nieGRAMotny)** za stworzenie **Bomb Defusal** i udostępnienie gry oraz jej kodu w repozytorium [pavloant/bomb-defusal](https://github.com/pavloant/bomb-defusal). Bez jego pracy ten port by nie powstał.

Ten projekt jest nieoficjalnym, fanowskim portem i nie jest powiązany z autorem oryginału.

## Co zostało dodane w tej wersji

Wersja **1.0.0** to pierwsze publiczne wydanie portu. Sama rozgrywka, plansze, grafika i dźwięk są takie jak w oryginale. Doszły:

- **Dwa ekrany naraz (TV + GamePad).** TV pokazuje pełną panoramę planszy i bomby. GamePad w menu i na ekranie wyniku kopiuje obraz z TV, a w trakcie bomby przechodzi w widok **BOMB KIT**: powiększona bomba, duży licznik czasu, liczba cofnięć i płyt, podpowiedź oraz trzy dotykowe przyciski.
- **Dotykowe przyciski na GamePadzie:** **COFNIJ / REWIND**, **RESTART** i **PAUZA / WZNÓW**. Działają bez odkładania GamePada.
- **Tryb ekranu w Ustawieniach:** **LUSTRO** (GamePad przez cały czas kopiuje TV) albo **DWA EKRANY** (domyślny, z BOMB KIT). Zmiana działa od razu, także w trakcie bomby.
- **Język do wyboru w Ustawieniach:** **ENGLISH / POLSKI**. Tłumaczenie obejmuje menu, HUD, wszystkie bomby, autorów, „Jak grać”, pauzę i BOMB KIT na GamePadzie. Polskie znaki ą, ć, ę, ł, ń, ó, ś, ź, ż są rysowane specjalnie dodanymi znakami w czcionce gry.
- **Szerszy obraz na TV:** plansza i bomba stoją obok siebie w panoramie 16:9 (426×240 skalowane ×3), zamiast kwadratowego obrazu z pasami.
- **Zapis ustawień na karcie SD:** język i tryb ekranu zapisują się w `save.cfg` i wracają po ponownym uruchomieniu.
- **Nowa ikona i ekrany startowe:** pikselowa ikona z bombą oraz czyste plansze startowe TV i GamePada z samym logo „BOMB DEFUSAL” i bombą (bez podpisów). Ta sama plansza zastępuje logo Godota przy uruchamianiu gry.
- **Drobne zmiany pod konsolę:** na Wii U ukryto przełącznik trybu pełnoekranowego, który na konsoli nie ma zastosowania.

### Czego nie zmieniono

- 15 bomb w kampanii i tryb Nocnej Zmiany,
- zasady, plansze, animacje i shadery,
- muzyka, dźwięki i styl graficzny.

## Zrzuty ekranu

| TV: menu główne | TV: bomba w trakcie gry |
| --- | --- |
| ![Menu główne na TV](assets/screenshots/tv-menu.png) | ![Plansza i bomba na TV](assets/screenshots/tv-bomba.png) |

| GamePad: BOMB KIT | GamePad: pauza |
| --- | --- |
| ![Widok BOMB KIT na GamePadzie](assets/screenshots/gamepad-bomb-kit.png) | ![Pauza na GamePadzie](assets/screenshots/gamepad-pauza.png) |

| Ustawienia po polsku (tryb ekranu i język) | Ekran wyniku |
| --- | --- |
| ![Ustawienia po polsku](assets/screenshots/settings-pl.png) | ![Ekran DEFUSED](assets/screenshots/tv-wynik.png) |

## Instalacja na Wii U

Potrzebujesz Wii U z zainstalowanym **Aroma (Homebrew on Menu)** oraz karty SD.

1. Wejdź na [stronę wydań](https://github.com/multicolor-rgb/Bomb-Defusal-U/releases/latest) i pobierz **`BombDefusal-WiiU-sd-card.zip`**.
2. Rozpakuj archiwum i skopiuj folder `wiiu` na główny katalog karty SD. Jeśli karta ma już folder `wiiu`, połącz zawartość.
3. Po włożeniu karty uruchom Wii U i wybierz **Bomb Defusal** z menu Aroma.

Po skopiowaniu na karcie powinny być dwa pliki:

```text
sd:/wiiu/apps/BombDefusal.wuhb   (gra, 23,9 MB)
sd:/wiiu/libs/cafeglsl.rpl       (biblioteka shaderów, 2,9 MB)
```

`cafeglsl.rpl` musi zostać na karcie, bo gra używa własnych shaderów (ogień bomby, cofnięcie ruchu, winieta, fala uderzeniowa). Bez niego efekty nie zadziałają.

Jeśli wolisz instalować ręcznie, `BombDefusal.wuhb` i `cafeglsl.rpl` są też załączone osobno do wydania.

## Sterowanie

| Akcja | GamePad / Pro Controller | Klawiatura (PC) |
| --- | --- | --- |
| Ruch po płytkach, nawigacja w menu | D-pad | strzałki / WASD |
| Zatwierdź / wybierz | A | Enter / spacja |
| Wstecz / anuluj | B | Esc |
| Cofnij ostatni ruch | X | Z / Backspace |
| Restart planszy | Y | R |
| Pauza | Plus (Start) | Esc / P |

Na ekranie dotykowym GamePada:

| Gdzie / co | Działanie |
| --- | --- |
| Menu, podstrony i ekran wyniku (GamePad kopiuje TV) | dotyk działa jak mysz na TV |
| BOMB KIT: **COFNIJ** | cofa ostatni ruch (nieaktywny, gdy nie ma czego cofać) |
| BOMB KIT: **RESTART** | zaczyna bieżącą bombę od nowa (w Nocnej Zmianie ukryty) |
| BOMB KIT: **PAUZA / WZNÓW** | otwiera i zamyka pauzę na TV; przy otwartych Ustawieniach nic nie robi |

## Jak działa tryb dwóch ekranów

- **W menu, na podstronach i na ekranie wyniku** GamePad zawsze pokazuje to samo co TV.
- **W trakcie bomby** w trybie **DWA EKRANY** GamePad przechodzi w BOMB KIT. TV zostaje przy planszy i bombie.
- **W trybie LUSTRO** GamePad przez cały czas kopiuje TV, a BOMB KIT nie jest włączany. Dotyk nadal działa jak mysz.
- Po rozbrojeniu lub wybuchu GamePad wraca do kopiowania TV, więc gwiazdki i przyciski NEXT / RETRY / MENU widać na obu ekranach.

## Status i zastrzeżenia

- To **wersja testowa 1.0.0**. Została zbudowana i sprawdzona na PC: pełny zestaw testów projektu przechodzi (**3882 sprawdzenia, 0 błędów**), podobnie jak test pełnego przebiegu bomby 1/15 i przejścia do bomby 2/15.
- **Gra nie była uruchamiana na prawdziwym Wii U przez autora portu.** Na sprzęcie trzeba jeszcze potwierdzić wygląd obu ekranów, skalowanie, dotyk przycisków BOMB KIT, dźwięk, polskie znaki i wydajność.
- Nieoficjalny szablon Cafe Godot jest budowany automatycznie. Jeśli gra się nie uruchomi, najpierw sprawdź, czy `cafeglsl.rpl` leży w `sd:/wiiu/libs/`.
- Problemy i uwagi najlepiej zgłaszać w [Issues](https://github.com/multicolor-rgb/Bomb-Defusal-U/issues), podając co się stało i co pokazały ekrany.

## Szczegóły techniczne

- **Silnik:** [Cafe Godot](https://github.com/Maximized9182/cafe-godot) 4.7.2 (nieoficjalny port Godota na Wii U, gałąź 4.7.2, commit `1196abf`).
- **Szablon eksportu:** [G2U-Template, wydanie template-2026.12.13](https://github.com/RandyGM/G2U-Template/releases/tag/template-2026.12.13) (`godot.wiiu.template_debug.ppc32.rpx`, `cafeglsl.rpl`).
- **Eksporter:** Godot 4.7.2 stable oraz `wuhbtool` z wut-tools (commit `b22de1a`, łatka z Cafe Godot).
- **Źródła gry:** katalog [`game/`](game/) to projekt Godota 4 z poprawkami portu. Do ponownej budowy na Wii U potrzebny jest Cafe Godot 4.7.2 i powyższy szablon, a nie zwykły Godot z oficjalnej strony.
- **SHA-256 pliku `BombDefusal.wuhb`:** `ae4bd69aaca7b2c80d59ab7005065b4b9af221bedcc81bf16a5d61bdbecfceeb`
- **SHA-256 pliku `cafeglsl.rpl`:** `96cdcd130c51dae3475ceaa906cd38f17e947b61207d3956679c807034dff8ea`

### Zwiastun

W wydaniu jest też 30-sekundowy zwiastun w rozdzielczości 1920×1080 (`BombDefusal-WiiU-Trailer-1080p.mp4`): prawdziwy gameplay z polskiego interfejsu, napisy i widok GamePada w trybie BOMB KIT.

## Twórcy i licencje

- **Bomb Defusal** (gra, oryginalny kod, grafika, dźwięk i muzyka): **Paweł „nieGRAMotny”** ([pavloant/bomb-defusal](https://github.com/pavloant/bomb-defusal)).
- **Port na Wii U i zmiany opisane wyżej:** [multicolor-rgb](https://github.com/multicolor-rgb).
- **Godot Engine:** licencja MIT, Copyright (c) 2014–present Godot Engine contributors, Copyright (c) 2007–2014 Juan Linietsky, Ariel Manzur.
- **Cafe Godot:** licencja MIT.
- **Czcionka BoldPixels:** Yūki (@YukiPixels), CC BY-SA 4.0.
- **Dźwięki:** Kenney (CC0), z przeróbkami opisanymi w oryginalnych kredytach.

Pełna lista źródeł dźwięków i czcionek znajduje się w [`game/CREDITS.md`](game/CREDITS.md).

Oryginalne repozytorium nie zawiera pliku licencji, więc prawa do oryginalnej gry i jej zasobów należą do ich autorów. Ten port jest nieoficjalny i służy do grania na własnym, zmodyfikowanym Wii U.

## English summary

**Bomb Defusal for Nintendo Wii U** is an unofficial fan port of [nieGRAMotny's puzzle game](https://github.com/pavloant/bomb-defusal). Huge thanks to the creator for making the game and its source available.

What is new in 1.0.0:

- TV + GamePad dual-screen mode: the TV shows the board and bomb, while the GamePad becomes a **BOMB KIT** with a bigger bomb, timer, rewind and plate counters, hint, and touch buttons (REWIND, RESTART, PAUSE).
- **MIRROR** screen mode in Settings: the GamePad clones the TV at all times.
- **English / Polish** language switch in Settings, including the GamePad view.
- Widescreen 16:9 TV layout, new icon, clean TV/GamePad boot screens showing only the logo and bomb, and settings saved on the SD card.

Download the latest release, unzip the SD-card package, copy the `wiiu` folder to the root of your SD card and launch the game from Aroma. `sd:/wiiu/libs/cafeglsl.rpl` is required. The build was tested on PC (3882 checks, 0 failures) but has not yet been run on real Wii U hardware by the porter. See [Releases](https://github.com/multicolor-rgb/Bomb-Defusal-U/releases/latest) and the [project page](https://multicolor-rgb.github.io/Bomb-Defusal-U/).
