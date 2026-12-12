# Evil Dungeon Game (working title)

Turn-based roguelike deckbuilder on a tile grid. Team project for UAA CSCE A401, Fall 2026.
Godot 4.7, GDScript.

## Where things go

| Folder | What goes in it |
|---|---|
| `addons/` | Third-party editor plugins |
| `assets/` | Raw art, audio and fonts only. No scripts. |
| `autoload/` | Singletons (run state, save manager, content database) |
| `data/` | `.tres` content only: `cards/`, `enemies/`, `relics/`, `rooms/`, `tilesets/` |
| `entities/` | Things that stand on the board (player, enemies, objects), scene + script together |
| `scenes/` | Screens and UI pieces (menus, levels, card), scene + script together |
| `scripts/` | Code that has no scene: Resource classes (e.g. `CardData`, card effects), combat and run logic |

Rules of thumb:

- A script that belongs to a scene lives **next to that scene**.
- Any other script goes in `scripts/`.
- Adding a new card, enemy or relic should only add files under `data/` (plus art in `assets/`).
- Rooms go in `data/rooms/easy/`, `normal/`, `hard/` or `boss/`. The map uses easy rooms on floors 1-2, normal on 3-4, hard on 5-6, rest sites on floor 7 and the boss room at the top. Floors 3-5 can also have rest sites.
- Move or rename files in Godot's FileSystem dock, not in Explorer, so references update.

## Workflow

1. `git switch main` and `git pull`
2. `git switch -c feature/<short-name>`
3. Keep the change small and focused on one feature.
4. Run `gdlint scenes scripts entities autoload` (install with `pip install "gdtoolkit==4.*"`).
5. Push and open a pull request into `main`. Fill in the template, including the FR number.
6. Merge after one teammate approves. Never commit directly to `main`.

## Credits

### Fonts

Licensed under the [SIL Open Font License 1.1](https://openfontlicense.org); the full license is in each font's `OFL.txt`.

| Font | Folder | Copyright |
|---|---|---|
| [Cinzel](https://github.com/NDISCOVER/Cinzel) | `assets/fonts/Cinzel/` | 2020 The Cinzel Project Authors |
| [Crimson Text](https://github.com/googlefonts/Crimson) | `assets/fonts/Crimson_Text/` | 2010 The Crimson Text Project Authors |

### Icons

From [game-icons.net](https://game-icons.net), licensed under [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/).

| File | Icon | Author |
|---|---|---|
| `assets/art/ui/icons/card-burn.svg` | Card burn | Delapouite |
| `assets/art/ui/icons/card-draw.svg` | Card draw | Faithtoken |
| `assets/art/ui/icons/rolling-energy.svg` | Rolling energy | Lorc |
