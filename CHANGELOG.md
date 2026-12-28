# Historia zmian

## 1.0.0 (28.12.2026)

Pierwsze publiczne wydanie portu **Bomb Defusal** na Nintendo Wii U.

### Dodane

- obsługa dwóch ekranów naraz: TV z planszą i bombą oraz GamePad z widokiem **BOMB KIT** w trakcie bomby,
- dotykowe przyciski GamePada: **COFNIJ / REWIND**, **RESTART**, **PAUZA / WZNÓW**,
- wybór trybu ekranu w Ustawieniach: **LUSTRO** oraz **DWA EKRANY** (domyślny), działający od razu także w pauzie,
- wybór języka w Ustawieniach: **ENGLISH / POLSKI**, obejmujący menu, HUD, bomby, autorów, „Jak grać”, pauzę i BOMB KIT,
- polskie znaki ą, ć, ę, ł, ń, ó, ś, ź, ż w czcionce gry,
- panoramiczny układ 16:9 na TV (426×240 skalowane ×3),
- zapis języka i trybu ekranu w `save.cfg` na karcie SD,
- nowa pikselowa ikona oraz ekrany startowe TV, GamePada i aplikacji z samym logo i bombą,
- ukrycie przełącznika trybu pełnoekranowego na Wii U.

### Bez zmian

- rozgrywka, 15 bomb kampanii, Nocna Zmiana, plansze, shadery, muzyka i dźwięki.

### Sprawdzone

- testy na PC: 3882 sprawdzenia, 0 błędów,
- pełny przebieg bomby 1/15 i przejście do bomby 2/15 z symulacją drugiego ekranu (`--wiiu-preview`),
- import, eksport paczki, budowa `.wuhb`, test dymny projektu i paczki.

### Do sprawdzenia na konsoli

- pierwsze uruchomienie na prawdziwym Wii U, wygląd TV i GamePada, dotyk przycisków BOMB KIT, dźwięk, polskie znaki i wydajność.

## Źródła

- Gra i oryginalne źródła: [pavloant/bomb-defusal](https://github.com/pavloant/bomb-defusal), autor: Paweł „nieGRAMotny”.
- Cafe Godot 4.7.2: [Maximized9182/cafe-godot](https://github.com/Maximized9182/cafe-godot).
- Szablon: [G2U-Template, template-2026.12.13](https://github.com/RandyGM/G2U-Template/releases/tag/template-2026.12.13).
