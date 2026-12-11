# Her Favorite

*A dark romance, in pixels.*

A 2D pixel-art visual experience for **Godot 4.3+**, adapted from the novel
*Her Favorite*: a soldier on the escort detail of a thousand-year-old sorceress,
the winter she chooses him, and what it makes of them both.

Snow, firelight, and a story you mostly cannot change. Sometimes you are given
choices and find the one you want struck through. Sometimes you walk behind her
for a very long time. Near the end, the game asks you to do nothing at all.

## Playing

1. Install [Godot 4.3](https://godotengine.org/download) or later (standard build, no C#).
2. Open Godot, choose **Import**, select this folder's `project.godot`.
3. Press **F5**.

| Key | Action |
|---|---|
| Space / Enter / click | Continue |
| A D or ← → | Walk (in walking scenes) |
| E | Act when prompted (open a door, wash her hair...) |
| Ctrl (hold) | Hurry: fast text, auto-advance |
| Esc | Back to title |

Chapters unlock as you reach them and can be replayed from the title screen.
Progress is saved to Godot's `user://progress.cfg`.

**Content:** blood, violence, death, and a relationship built on obsession,
possession and control. Intimate scenes are implied with fades and never shown.

## What's here

```
project.godot
scenes/Main.tscn            one node; everything else is built in code
scripts/main.gd             the story engine: staging, text, walking, choices, effects
scripts/story_parser.gd     reads the .story script
scripts/ambience.gd         procedural audio: wind, fire, heartbeat, choir... (no audio files)
scripts/marks.gd            her ink, drawn pixel by pixel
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

### Testing

```bash
godot --headless --path . --import
godot --headless --path . -- --smoke                 # parse + run every command, check every asset
godot --path . -- --chapter=4 --shots=/tmp/s         # autoplay a chapter, saving screenshots
```
