# The `.story` format

`her_favorite.story` is the entire game, written as plain text. The engine
(`scripts/main.gd`) reads it top to bottom. Edit it and press Play; nothing
needs compiling.

## Lines

| Line | Meaning |
|---|---|
| `# ...` | Comment |
| `> text` | Narration |
| `~ text` | An interior voice (rendered red and italic). Used for Vola's point of view |
| `Name: text` | Spoken line. A portrait is shown if one exists for `Name` |
| `Name[mood]: text` | Spoken line with a portrait variant, e.g. `Vola[laugh]` uses `portraits/vola_laugh.png` |

Long lines are split into pages automatically at sentence boundaries.
BBCode works inside text: `[i]`, `[color=#ff0000]`, `[shake rate=10 level=5]`, `[wave]`.

## Structure

```
@chapter Chapter One | The Storm      # chapter card; also unlocks it in the Chapters menu

@choice
* An option
  lines that play if it is chosen
* ~A locked option                     # shown struck through: the thing he cannot say
@end

@walk player=tobin_coat with=holt@34,vola_coat@78 layers=storm_far:0.25,storm_near:1 length=900 ground=150 speed=30 fade=1 hint="..."
@at 120                                 # distance walked, in pixels
> lines and commands that fire at that point, without stopping the walk
@endwalk
```

`with=` lists companions as `sprite@offset[@yoffset]`. They keep pace with the player.
`layers=` lists background images and their parallax factor (1 = moves with the world).

## Commands

| Command | Effect |
|---|---|
| `@bg name [keep] [fade=0.8]` | Change background. Clears actors, glows and fires unless `keep`. `fade=0` stays black until an explicit `@fade in` |
| `@bg far near` | Two or more names: static layered background |
| `@show id sprite x y [left] [fade=0.5] [z=n]` | Place a character (x, y = their feet) |
| `@hide id [fade=0.5]` | Remove a character |
| `@sprite id sprite` | Swap a character's sprite (change of clothes, blood, fire) |
| `@face id left/right` | Turn a character |
| `@move id x seconds [glide]` | Walk a character to x (`glide`: no walk cycle) |
| `@glow id x y #color radius [a=0.5] [flicker]` | Additive light |
| `@unglow id [fade=0.6]` | Remove a light |
| `@fire id x y [size]` | Particle flame plus its light. `@unfire [id]` puts it out |
| `@fx kind intensity` | Screen weather: `snow`, `snow_soft`, `embers`, `sparks`, `ash`, `steam`, `motes`, `runes`. `@fx kind 0` stops it, `@fx none` clears all |
| `@amb layer volume [fade]` | Ambience: `wind fire drone heart water crowd rumble choir room drip`. Music: `theme` (music-box lullaby), `vola` (harp, Phrygian, bowed chords), `tobin` (flute, F major), `holt` (slow bowed hymn). `@amb off [fade]` |
| `@steps material` | Footstep sound: `snow wood stone carpet`, or `none`. Chosen automatically from the background; set it to override |
| `@rim #color left/right amount` | Coloured edge light on every character, from one side (`@rim off`). Chosen automatically from the background |
| `@pan x seconds [wait]` | Slide the camera to x on a wide background |
| `@cg name [fade] [pan=seconds]` | A full-screen illustration over everything but the text (`@cg off [fade]`). With `pan=`, a wide image scrolls across |
| `@bpm n` | Heartbeat tempo |
| `@sfx boom/burst/bell/hiss/tick/select` | One-shot sound |
| `@tint #color [seconds]` | Colour-grade the world |
| `@vignette alpha [seconds]` | Darken the edges |
| `@shake strength seconds` | Screen shake |
| `@flash #color seconds [a=0.85]` | Full-screen flash |
| `@fade out/in seconds [#color]` | Fade to or from a colour |
| `@wait seconds` | Pause |
| `@title text [hold=s]` | Large centred text |
| `@whisper text` | A word that appears somewhere on screen, trembling, and fades |
| `@prompt text` | Wait for the player to press E |
| `@mash n text` | Press E repeatedly to fill a meter |
| `@resist text` | A meter the player cannot win; it always drains |
| `@still seconds text` | The player must press nothing for that long; any key restarts the count |
| `@marks show/draw/glow/hide ...` | The ink: `show p`, `draw to seconds [wait]`, `glow amount seconds` |
| `@breaths n` / `@breaths off` | Vola's breath counter in the corner |
| `@portrait Name key` | Change a speaker's default portrait |
| `@hidebox` | Hide the text box |
| `@credits` | Roll credits |

## Exploring

A room the player walks around in, looking at things. Put it after the
scene is staged; the actor named in `actor=` becomes the player.

```
@explore actor=tobin min=24 max=300 count=inn_looked hint="A D to move     E to look"
@spot bett 80 "The girl by the fire"
> Lines that run when the player presses E here.
@set bett
@spot bench 122 "Sit down with her coat" exit
> An exit spot ends the exploration after its lines run.
@endexplore
```

| | |
|---|---|
| `actor=id` | An actor already on stage to control (or `player=sprite x=60 ground=162` to make one) |
| `min= max=` | How far the player can walk; wide backgrounds scroll |
| `count=flag` | Keeps the number of (non-exit) spots looked at in that flag |
| `@spot id x "label" [exit]` | A spot. Looking at it also sets the flag `seen_<id>` |

Spot lines can hold anything, including `@choice`.

## Flags

Remembered across the whole play-through and saved with it.

| | |
|---|---|
| `@set flag [value]` | Set a flag (default 1) |
| `@add flag [n]` | Add to a flag |
| `@if cond` ... `@else` ... `@endif` | `cond` is `flag`, `!flag`, or `flag>=n` (also `<= == > <`) |

Flags in this story: `coat_held` / `coat_folded`, `bett`, `inn_looked`,
`hall_looked`, `seen_young`, `holt_flask`, `seen_window`, `seen_door`,
`seen_wall`, `seen_king`, `aldric_flask`. None of them changes the ending;
they change what is noticed on the way to it.
