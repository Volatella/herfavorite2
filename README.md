# Her Favorite

*A dark romance, in pixels.*

A 2D pixel-art visual experience for **Godot 4.3+**, adapted from the novel
*Her Favorite*: a soldier on the escort detail of a thousand-year-old sorceress,
the winter she chooses him, and what it makes of them both.

Snow, firelight, and a story you mostly cannot change. Sometimes you are given
choices and find the one you want struck through. Sometimes you walk behind her
for a very long time. Sometimes you are left alone in a room to look around,
and what you choose to notice there is remembered, and comes back later.
Near the end, the game asks you to do nothing at all.

## Playing

**Without Godot:** every push to `main` builds the game for Windows, Linux,
macOS and the web (see the **Actions** tab: open the latest *Build* run and
download `HerFavorite-windows`, `-linux`, `-macos` or `-web`). Pushing a tag
such as `v1.0` also attaches zipped builds to a GitHub Release.

- **Web:** once **Settings → Pages → Source** is set to *GitHub Actions*,
  the game plays in the browser at `https://<owner>.github.io/<repo>/`.
- **macOS:** the build is unsigned. Right-click the app and choose **Open**
  the first time.

**From source:**

1. Install [Godot 4.3](https://godotengine.org/download) or later (standard build, no C#).
2. Open Godot, choose **Import**, select this folder's `project.godot`.
3. Press **F5**.

| Key | Action |
|---|---|
| Space / Enter / click | Continue |
| A D or ← → | Walk (in walking scenes) |
| E | Act when prompted (open a door, wash her hair...) |
| Ctrl (hold) | Hurry: fast text, auto-advance |
| L or Tab | Text log |
| Esc | Pause menu: log, settings, title |

The game saves as you go, at every change of scene: **Continue** on the title
screen picks up where you left off. Chapters unlock as you reach them and can
be replayed. Settings: text speed, volume, auto-read, voices (a soft murmur under each speaker's
lines), screen shake, fullscreen.
Saves live in Godot's `user://` folder (`progress.cfg`, `settings.cfg`).

**Content:** blood, violence, death, and a relationship built on obsession,
possession and control. Intimate scenes are implied with fades and never shown.

## What's here

```
project.godot
scenes/Main.tscn            one node; everything else is built in code
scripts/main.gd             the story engine: staging, text, walking, choices, effects
scripts/story_parser.gd     reads the .story script
scripts/ambience.gd         procedural audio: room tone, weather, footsteps, voices, and a theme each
                            for Vola, Tobin and Holt (no audio files)
scripts/marks.gd            her ink, drawn pixel by pixel
scripts/pause_ctl.gd        opens the pause menu while the game is paused
shaders/dither_fade.gdshader  fades dissolve in ordered-dither steps
shaders/rim.gdshader        firelight and moonlight on the edges of characters
story/her_favorite.story    the whole game, as an editable script (18 chapters)
story/README_FORMAT.md      reference for the script format
tools/gen_art.py            generates every image in assets/
assets/bg|sprites|portraits|fx   generated pixel art
assets/fonts                VT323, Jacquard 12 (SIL OFL)
```

### Editing the story

Everything (dialogue, staging, lights, sound, walking scenes, choices) lives
in `story/her_favorite.story`. See `story/README_FORMAT.md`. A snippet:

```
@bg inn_bath
@fx steam 1.6
@amb water 0.3
@show vtub vola_tub 135 126
Vola[laugh]: Oh, look at you. Red to the ears.
@choice
* ~Gold.
* ~Power.
* ~You.
* I just wanted to see you.
@end
```

### Regenerating the art

All backgrounds, sprites and portraits come from one script, so the look can
be re-tuned in one place (palettes, dithering, lighting):

```bash
pip install pillow numpy
python3 tools/gen_art.py              # everything
python3 tools/gen_art.py bg red_room  # one background
```

### Building

`export_presets.cfg` holds the four presets. With Godot's 4.3 export templates
installed (Editor → Manage Export Templates), choose Project → Export, or:

```bash
godot --headless --path . --export-release "Web" export/web/index.html
```

`.github/workflows/build.yml` does the same for all four on GitHub.

### Testing

```bash
godot --headless --path . --import
godot --headless --path . -- --smoke                 # parse + run every command, check every asset
godot --path . -- --chapter=4 --shots=/tmp/s         # autoplay a chapter, saving screenshots
```
