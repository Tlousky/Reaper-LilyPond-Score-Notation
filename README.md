# REAPER LilyPond Score Notation

Live, playable multi-instrument sheet music engraving inside REAPER using GNU LilyPond 2.24+ and ReaImGui.

Forked from [Reaper-LilyPond-Drum-Notation](https://github.com/Tlousky/Reaper-LilyPond-Drum-Notation), this plugin expands live LilyPond engraving and 60 FPS playhead tracking to five dedicated instrument presets: **Drums**, **Guitar**, **Bass**, **Keyboards** (single and multi-track), and **Vocals** (with MIDI lyrics and harmony staves).

## Sample engravings

### Guitar: standard notation, 6-string tab, chord symbols, and fretboard diagrams

![Guitar score sample](docs/sample_guitar.png)

### Keyboards: 3-track multi-part arrangement (Grand Piano, Synth Lead, Moog Bass)

![Multi-part keyboard score sample](docs/sample_keyboards.png)

### Bass: 5-string staff and tablature

![Bass score sample](docs/sample_bass.png)

### Vocals: 2-part choir staff with aligned MIDI lyrics

![Vocal choir score sample](docs/sample_vocals.png)

### Custom Multi-Track: full band score (Guitar, Bass, Piano, Vocals, Drums)

![Custom full band score sample](docs/sample_full_band.png)

## Features

- **Instrument preset selector first in the toolbar.** Switch between `Drums`, `Guitar`, `Bass`, `Keyboards`, and `Vocals` before track selection, the `Custom Multi` toggle, scope, and instrument-specific controls.
- **Guitar Pro style single and multi-track guitar scores.** Combine octave treble clef (`treble_8`) and rhythmic tablature (`\tabFullNotation`) with a 4-fret hand-box Viterbi fretboard optimizer for natural, playable string assignments, stack multiple guitar tracks (for example Rhythm Guitar and Lead Guitar) in one score and export, and include automatic chord symbols (`ChordNames`), predefined fretboard diagrams (`FretBoards`), alternate tunings (Standard, Drop D, Eb Standard, Drop C, DADGAD, 7-String), Capo I to VII, palm mute spanners (`P.M.-------`), optional dead notes, and velocity accents.
- **Ample Metal and orchestral keyswitch filtering.** Auto-detects **Ample Metal Eclipse (AME)**, **Ample Metal Hellrazer (AMH)**, and **Ample Metal Ray5 (AMR)** from track FX (or configure manually in **Settings...**), mapping low velocities (`1-63`) and `D0` keyswitch passages to `P.M.-------` palm mute notation while ignoring non-playable keyswitch and FX trigger notes. Keyboard, vocal, and orchestral tracks also filter non-playable keyswitches below `A0` (MIDI `21`) by default.
- **Project-wide modulating key detection, triplets, and sustained ties.** Auto key detection scans all audible pitched tracks in the project with Pearson correlation and Viterbi smoothing to emit key signature changes at modulations. A 24-tick-per-quarter-note quantizer detects per-beat triplets (`\tuplet 3/2`) alongside straight 16th/32nd notes and carries sustained notes across moving shorter notes with per-note chord ties.
- **Custom multi-track mixed-instrument scores.** Enable the **Custom Multi** toggle in the toolbar on any preset to pick arbitrary MIDI tracks and assign each track its own instrument role (`Preset`, `Guitar`, `Bass`, `Piano`, `Treble`, `Bass Clef`, `Vocals`, or `Drums`) inside one synchronized score and export.
- **4-, 5-, and 6-string bass notation.** Combine `bass_8` clef with matching 4-, 5-, or 6-string tablature (Standard, Drop D, Eb Standard, 5-String BEADG, Drop A, 6-String BEADGC) plus optional chord symbols.
- **Multi-track and multi-part keyboards.** Select multiple MIDI tracks in one score and export them together as a labeled `StaffGroup` (`PianoStaff` grand staves and single-clef synth or bass parts with per-track staff mode overrides) or merge selected tracks into one unified grand staff with configurable split point (`F3`, `G3`, `C4`, `E4`).
- **Vocal lead sheets and harmony scores.** Auto-select treble, tenor (`treble_8`), or bass clef, disable instrumental beaming (`\autoBeamOff`), extract REAPER MIDI lyric events (`type 5`) into aligned `\lyricsto` blocks, and stack multiple vocal tracks in a `ChoirStaff`.
- **Compact drum notation.** Preserve all drum features from the original plugin: Compact Kit and PAS / Weinberg layouts, two-voice polyphony (`Hands / Feet` and `Cymbals / Drums`), and VST drum map presets (Auto, SSD5/SST5, General MIDI, Superior Drummer 3, Addictive Drums 2, GetGood Drums).
- **Live REAPER playback sync and click-to-seek.** A 60 FPS playhead tracks playback across wrapped pages and horizontal ribbons, scrolls automatically, and seeks REAPER on click.
- **Flexible Save As export.** Export `PDF (.pdf)`, `PDF + .ly`, `LilyPond (.ly)`, `PNG (.png)`, or **Guitar Pro ready `MIDI (.mid)`** (SMF Type 1 at 480 PPQ with tempo, time signature, key signature, REAPER project markers, GM program changes, Channel 10 GM-remapped drums, stripped keyswitches, `P.M.`/`X` text cues, and vocal lyrics) through a native Save As dialog.

## Repository layout

- `LilyPond_Score_Notation.lua`: Main REAPER ReaImGui script, multi-track MIDI collector, background compiler, playhead renderer, and Save As export dialog.
- `score_notation_core.lua`: Pure Lua multi-instrument transcriber, key detector, chord recognizer, lyric aligner, and sync coordinate parser.
- `tests/test_score_notation.lua`: Portable verification suite covering all five instrument presets, multi-track keyboards, vocal lyrics, and UI toolbar ordering.

## Prerequisites

Install these dependencies before loading the script in REAPER.

### 1. GNU LilyPond 2.24 or newer

The plugin uses LilyPond's Cairo backend (`-dbackend=cairo`) introduced in 2.24.

- **Windows**

  ```powershell
  winget install --id LilyPond.LilyPond -e
  ```

- **macOS**

  ```bash
  brew install lilypond
  ```

- **Linux**

  Debian 12+, Ubuntu 24.04+, Fedora, and Arch ship LilyPond 2.24+ in standard repositories:

  ```bash
  # Debian / Ubuntu 24.04+
  sudo apt update && sudo apt install lilypond

  # Fedora
  sudo dnf install lilypond

  # Arch Linux
  sudo pacman -S lilypond
  ```

  On older distributions such as Ubuntu 22.04 where `apt` installs LilyPond 2.22, download the official 2.24+ Linux tarball from https://lilypond.org/download.html and extract it to `~/.local/lilypond` or `/opt/lilypond`.

### 2. REAPER extensions via ReaPack

1. Install **ReaPack** from https://reapack.com/ if it is not installed yet.
2. In REAPER, open **Extensions -> ReaPack -> Browse packages**.
3. Install these packages and restart REAPER:
   - **ReaImGui: ReaScript binding for Dear ImGui** (required, version `0.10+`)
   - **js_ReaScriptAPI: API functions for ReaScripts** (recommended for the native Save As file browser. Without it, the plugin falls back to REAPER's text prompt)
   - **SWS/S&M Extension** (optional. Enables auto-opening exported PDF and PNG files)

## Installation

### Default REAPER Scripts folders

| Operating system | Default REAPER `Scripts` directory |
| --- | --- |
| Windows | `%APPDATA%\REAPER\Scripts\` |
| macOS | `~/Library/Application Support/REAPER/Scripts/` |
| Linux | `~/.config/REAPER/Scripts/` |

### Clone the repository

- **Windows (PowerShell)**

  ```powershell
  git clone https://github.com/Tlousky/Reaper-LilyPond-Score-Notation.git "$env:APPDATA\REAPER\Scripts\Reaper-LilyPond-Score-Notation"
  ```

- **macOS**

  ```bash
  git clone https://github.com/Tlousky/Reaper-LilyPond-Score-Notation.git "$HOME/Library/Application Support/REAPER/Scripts/Reaper-LilyPond-Score-Notation"
  ```

- **Linux**

  ```bash
  git clone https://github.com/Tlousky/Reaper-LilyPond-Score-Notation.git "$HOME/.config/REAPER/Scripts/Reaper-LilyPond-Score-Notation"
  ```

### Load the script in REAPER

1. Open the **Actions** list in REAPER (`?` key).
2. Click **New Action -> Load ReaScript...**
3. Select `LilyPond_Score_Notation.lua` inside the cloned folder.
4. Run `Script: LilyPond_Score_Notation.lua` and optionally bind a shortcut or dock the window.

Keep `score_notation_core.lua` in the same folder as `LilyPond_Score_Notation.lua`.

## Toolbar reference

### Row 1: instrument, tracks, scope, and preset options

1. **Instrument preset (first dropdown):** `Drums`, `Guitar`, `Bass`, `Keyboards`, `Vocals`.
2. **Track selector:**
   - Single-track presets (`Drums`, `Bass`) offer `Auto` (active MIDI Editor or best matching instrument track) or any pinned track.
   - Multi-track presets (`Guitar`, `Keyboards`, `Vocals`) open a checkbox list to combine multiple MIDI tracks into one score and export. Click **Auto Matching** to select all matching instrument tracks at once. In `Keyboards` mode, click the badge next to any checked track to cycle its staff mode between `Auto`, `Grand`, `Treble`, and `Bass`.
3. **Custom Multi checkbox:** Enables multi-track selection on any preset and shows a clickable per-track role badge (`Preset`, `Guitar`, `Bass`, `Piano`, `Treble`, `Bass Clef`, `Vocals`, `Drums`) next to every checked track for mixed-instrument full-band scores.
4. **Scope:** `Full Track`, `Selected Items`, or `Time Selection`.
5. **Preset options:**
   - **Drums:** Drum map (`Auto`, `SSD5 / SST5`, `General MIDI`, `Superior Drummer 3`, `Addictive Drums 2`, `GetGood Drums`), style (`Compact Kit`, `PAS / Weinberg`), and voices (`Hands / Feet`, `Cymbals / Drums`).
   - **Guitar:** View (`Staff + Tab`, `Tab Only`, `Staff Only`), tuning (`Standard`, `Drop D`, `Eb Standard`, `Drop C`, `DADGAD`, `7-String`), capo (`No Capo` to `Capo VII`), chords (`Chord Names`, `Chords + Fretboards`, `No Chords`), and key signature (`Key: Auto` or manual major/minor key).
   - **Bass:** View (`Staff + Tab`, `Tab Only`, `Staff Only`), tuning (`4-Str Standard`, `4-Str Drop D`, `4-Str Eb`, `5-Str Standard`, `5-Str Drop A`, `6-Str Standard`), chords (`Chord Names`, `No Chords`), and key signature.
   - **Keyboards:** Layout (`Multi-Part Staves`, `Merged Grand Staff`), split point (`Split F3`, `Split G3`, `Split C4`, `Split E4`), chords (`Chord Names`, `No Chords`), and key signature.
   - **Vocals:** Clef (`Auto Clef`, `Treble`, `Treble 8vb (Tenor)`, `Bass`), chords (`Chord Names`, `No Chords`), and key signature.

### Row 2: view, playback, and export

- **Layout:** `Wrapped Page` or `Horizontal Ribbon`.
- **Zoom:** `-`, `100%`, `+`, or `Ctrl + Scroll` (`Cmd + Scroll` on macOS).
- **Follow:** Smoothly scrolls the active system or playhead into view during playback.
- **Dim:** Darkens the score background and paper tint for low-light sessions.
- **Settings...:** Opens the configuration popup for Guitar/Bass VST articulation profiles (`Auto (Detect VST)`, `Ample Metal Guitar (AME / AMH)`, `Ample Metal Ray5 / Bass`, `Standard MIDI`, `Custom`), low-velocity articulation (`Palm Mute (P.M.)`, `Dead Note (X)`, or `None`), velocity thresholds, keyswitch/FX note filtering (`<= B0` for guitars, `<= G#0` for 5-string bass, `< A0` for keyboards/orchestral, `>= C7` high FX), `C0`/`D0` palm mute keyswitch tracking, quantization grid (`16th` / `32nd`), per-beat triplet detection (`\tuplet 3/2`), smart ergonomic tab fingering (Viterbi optimizer), and empty-measure compression.
- **Export format + Save...:** Choose `PDF (.pdf)`, `PDF + .ly`, `LilyPond (.ly)`, `PNG (.png)`, or `MIDI (.mid)` and click **Save...** to pick a destination file. When importing `.mid` into Guitar Pro 7/8, keep Tempo, Time Signatures, and Key Signatures import enabled.

## Workflows

### Guitar practice with chords and capo

1. Select **Guitar** in the first dropdown.
2. Pick your guitar MIDI track or keep `Auto`.
3. Set **View** to `Staff + Tab`, **Tuning** to `Drop D (DADGBE)`, **Capo** to `Capo II`, and **Chords** to `Chords + Fretboards`.
4. Set **Scope** to `Time Selection` to loop and practice a solo or chorus section with playhead tracking.

### Multi-track keyboard score and PDF export

1. Select **Keyboards** in the first dropdown.
2. Open the **Parts** dropdown and check `Grand Piano`, `Synth Lead`, and `Moog Bass` (or click **Auto Matching**).
3. Keep **Layout** on `Multi-Part Staves` so each instrument renders on its own labeled staff inside a `StaffGroup`, or switch to `Merged Grand Staff` to combine separate right-hand and left-hand tracks into one `PianoStaff`.
4. Select `PDF (.pdf)` and click **Save...** to export the combined multi-part score.

### Vocal lead sheet with MIDI lyrics

1. Add lyric events (`type 5`) inside REAPER's MIDI Editor on your vocal track. Use a trailing hyphen on syllables (for example `Sing-` followed by `ing`) to emit LilyPond lyric hyphens.
2. Select **Vocals** in the first dropdown.
3. Check additional backing harmony tracks in the **Parts** dropdown if you want a multi-part `ChoirStaff`.

## Running the verification suite

The test suite runs standalone with Lua 5.4 and LilyPond 2.24+ without opening REAPER:

```bash
lua tests/test_score_notation.lua
```

It compiles real LilyPond PNG and PDF scores for Drums, Guitar (Standard + Fretboards and Drop D + Capo II), 5-String Bass, 3-Track Multi-Part Keyboards, Merged Grand Staff Keyboards, and 2-Part Vocals with Lyrics, verifies zero compiler warnings, checks playhead sync roundtrip error, and validates UI toolbar ordering and Save As export.

## License

MIT. See [LICENSE](LICENSE).
