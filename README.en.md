# Bomb Defusal for Nintendo Wii U

[Polski](README.md) · **English**

[![Release](https://img.shields.io/github/v/release/multicolor-rgb/Bomb-Defusal-U?label=release&color=ff8a1f)](https://github.com/multicolor-rgb/Bomb-Defusal-U/releases/latest)
[![Project page](https://img.shields.io/badge/project%20page-GitHub%20Pages-ff8a1f)](https://multicolor-rgb.github.io/Bomb-Defusal-U/en/)
![Platform](https://img.shields.io/badge/platform-Nintendo%20Wii%20U-ff8a1f)

**An unofficial port of Bomb Defusal to Nintendo Wii U.** Step on every plate before the fuse runs out. The bomb is watching.

![Bomb Defusal for Nintendo Wii U](assets/poster.png)

[**Download the latest release**](https://github.com/multicolor-rgb/Bomb-Defusal-U/releases/latest) · [Project page (English)](https://multicolor-rgb.github.io/Bomb-Defusal-U/en/) · [Original game](https://github.com/pavloant/bomb-defusal)

## Thank you to the creator

A huge thank you to **Paweł "nieGRAMotny"** for creating **Bomb Defusal** and sharing the game and its source code in the [pavloant/bomb-defusal](https://github.com/pavloant/bomb-defusal) repository. This port would not exist without his work.

This project is an unofficial, fan-made port and is not affiliated with the original author.

## What's new in this version

Version **1.0.0** is the first public release of the port. The gameplay, levels, art and sound are the same as in the original. These features were added:

- **Two screens at once (TV + GamePad).** The TV shows the full widescreen view of the board and the bomb. In the menu and on the results screen, the GamePad mirrors the TV; during a bomb, it switches to **BOMB KIT**: a larger bomb, a big timer, rewind and plate counters, a hint, and three touch buttons.
- **Touch buttons on the GamePad:** **REWIND**, **RESTART** and **PAUSE / RESUME**. You can use them without putting the GamePad down.
- **Screen mode in Settings:** **MIRROR** (the GamePad mirrors the TV at all times) or **DUAL SCREEN** (the default, with BOMB KIT). Changes apply immediately, even during a bomb.
- **Language selection in Settings:** **ENGLISH / POLSKI**. The translation covers the menu, HUD, all bombs, credits, How to Play, pause and BOMB KIT on the GamePad. The Polish characters ą, ć, ę, ł, ń, ó, ś, ź, ż are drawn with extra glyphs added to the game font.
- **Wider picture on the TV:** the board and the bomb sit side by side in 16:9 widescreen (426×240 scaled ×3), instead of a square picture with side bars.
- **Settings saved on the SD card:** the language and screen mode are stored in `save.cfg` and restored on the next launch.
- **New icon and boot screens:** a pixel-art bomb icon and clean TV and GamePad boot screens with only the "BOMB DEFUSAL" logo and the bomb (no captions). The same screen replaces the Godot logo when the game starts.
- **Small console-specific changes:** the fullscreen toggle, which has no use on a console, is hidden on Wii U.

### What was not changed

- the 15 campaign bombs and Night Shift mode,
- the rules, boards, animations and shaders,
- the music, sound effects and visual style.

## Screenshots

| TV: main menu | TV: bomb in play |
| --- | --- |
| ![Main menu on the TV](assets/screenshots/tv-menu.png) | ![Board and bomb on the TV](assets/screenshots/tv-bomba.png) |

| GamePad: BOMB KIT | GamePad: pause |
| --- | --- |
| ![BOMB KIT view on the GamePad](assets/screenshots/gamepad-bomb-kit.png) | ![Pause on the GamePad](assets/screenshots/gamepad-pauza.png) |

| Settings in Polish (screen mode and language) | Results screen |
| --- | --- |
| ![Settings in Polish](assets/screenshots/settings-pl.png) | ![DEFUSED results screen](assets/screenshots/tv-wynik.png) |

## Installing on Wii U

You need a Wii U with **Aroma (Homebrew on Menu)** installed and an SD card.

1. Go to the [releases page](https://github.com/multicolor-rgb/Bomb-Defusal-U/releases/latest) and download **`BombDefusal-WiiU-sd-card.zip`**.
2. Unzip the archive and copy the `wiiu` folder to the root of your SD card. If the card already has a `wiiu` folder, merge their contents.
3. Insert the card, turn on the Wii U and select **Bomb Defusal** from the Aroma menu.

After copying, your SD card should contain these two files:

```text
sd:/wiiu/apps/BombDefusal.wuhb   (game, 23.9 MB)
sd:/wiiu/libs/cafeglsl.rpl       (shader library, 2.9 MB)
```

`cafeglsl.rpl` must stay on the card because the game uses its own shaders (bomb fire, move rewind, vignette, shockwave). Without it, those effects will not work.

If you prefer a manual install, `BombDefusal.wuhb` and `cafeglsl.rpl` are also attached separately to the release.

## Controls

| Action | GamePad / Pro Controller | Keyboard (PC) |
| --- | --- | --- |
| Move across plates, navigate the menu | D-pad | arrow keys / WASD |
| Confirm / select | A | Enter / Space |
| Back / cancel | B | Esc |
| Rewind the last move | X | Z / Backspace |
| Restart the board | Y | R |
| Pause | Plus (Start) | Esc / P |

On the GamePad touchscreen:

| Where / what | What it does |
| --- | --- |
| Menu, subpages and results screen (GamePad mirrors the TV) | touch works like a mouse on the TV |
| BOMB KIT: **REWIND** | rewinds the last move (inactive when there is nothing to rewind) |
| BOMB KIT: **RESTART** | restarts the current bomb from the beginning (hidden in Night Shift) |
| BOMB KIT: **PAUSE / RESUME** | opens and closes the pause menu on the TV; does nothing while Settings is open |

## How dual-screen mode works

- **In the menu, on subpages and on the results screen**, the GamePad always shows the same thing as the TV.
- **During a bomb**, in **DUAL SCREEN** mode the GamePad switches to BOMB KIT. The TV keeps showing the board and the bomb.
- **In MIRROR mode**, the GamePad mirrors the TV at all times and BOMB KIT is not enabled. Touch still works like a mouse.
- After a defusal or an explosion, the GamePad goes back to mirroring the TV, so the stars and the NEXT / RETRY / MENU buttons are visible on both screens.

## Status and caveats

- This is **test version 1.0.0**. It was built and tested on PC: the full project test suite passes (**3882 checks, 0 failures**), as does a full run of bomb 1/15 and the transition to bomb 2/15.
- **The porter has not yet run the game on a real Wii U.** The look of both screens, scaling, BOMB KIT touch buttons, sound, Polish characters and performance still need to be confirmed on the console.
- The unofficial Cafe Godot template is built automatically. If the game does not start, first check that `cafeglsl.rpl` is in `sd:/wiiu/libs/`.
- The best place to report problems and feedback is [Issues](https://github.com/multicolor-rgb/Bomb-Defusal-U/issues). Please say what happened and what the screens showed.

## Technical details

- **Engine:** [Cafe Godot](https://github.com/Maximized9182/cafe-godot) 4.7.2 (unofficial Godot port to Wii U, 4.7.2 branch, commit `1196abf`).
- **Export template:** [G2U-Template, release template-2026.12.13](https://github.com/RandyGM/G2U-Template/releases/tag/template-2026.12.13) (`godot.wiiu.template_debug.ppc32.rpx`, `cafeglsl.rpl`).
- **Exporter:** Godot 4.7.2 stable and `wuhbtool` from wut-tools (commit `b22de1a`, with the Cafe Godot patch).
- **Game source:** the [`game/`](game/) directory is a Godot 4 project with the port changes. Rebuilding for Wii U requires Cafe Godot 4.7.2 and the template above, not the regular Godot from the official website.
- **SHA-256 of `BombDefusal.wuhb`:** `ae4bd69aaca7b2c80d59ab7005065b4b9af221bedcc81bf16a5d61bdbecfceeb`
- **SHA-256 of `cafeglsl.rpl`:** `96cdcd130c51dae3475ceaa906cd38f17e947b61207d3956679c807034dff8ea`

### Trailer

The release also includes a 30-second trailer in 1920×1080 (`BombDefusal-WiiU-Trailer-1080p.mp4`): real gameplay from the Polish interface, captions and the GamePad view in BOMB KIT mode.

## Credits and licences

- **Bomb Defusal** (game, original code, art, sound and music): **Paweł "nieGRAMotny"** ([pavloant/bomb-defusal](https://github.com/pavloant/bomb-defusal)).
- **Wii U port and the changes described above:** [multicolor-rgb](https://github.com/multicolor-rgb).
- **Godot Engine:** MIT licence, Copyright (c) 2014–present Godot Engine contributors, Copyright (c) 2007–2014 Juan Linietsky, Ariel Manzur.
- **Cafe Godot:** MIT licence.
- **BoldPixels font:** Yūki (@YukiPixels), CC BY-SA 4.0.
- **Sound effects:** Kenney (CC0), with modifications described in the original credits.

The full list of sound and font sources is in [`game/CREDITS.md`](game/CREDITS.md).

The original repository does not include a licence file, so the rights to the original game and its assets remain with their authors. This port is unofficial and intended for playing on your own modified Wii U.
