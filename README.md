# LilyPond Drum Notation for REAPER

`LilyPond_Drum_Notation.lua` renders readable, compact drum notation from REAPER MIDI tracks inside a dockable `ReaImGui` window with live playhead tracking, click-to-seek, and export to `.pdf`, `.ly`, and `.png` through GNU LilyPond.

![LilyPond Drum Notation running in REAPER](LilyPond_Drums_screenshot.jpg)

## Watch the walkthrough video

Open [the tutorial video](lilypond_drums_tutorial.mp4) to see live score engraving, playhead scrolling, drum map switching, and file export inside REAPER.

## Check the repository layout

Keep `LilyPond_Drum_Notation.lua` and `drum_notation_core.lua` in the same folder:

```text
Reaper-LilyPond-Drum-Notation/
	LilyPond_Drum_Notation.lua
	drum_notation_core.lua
	LilyPond_Drums_screenshot.jpg
	lilypond_drums_tutorial.mp4
	LICENSE
	README.md
	tests/
		test_drum_notation.lua
```

Regenerate this file list from the repository root with `git ls-files`.

## Locate your REAPER Scripts and UserPlugins folders

Open your REAPER resource folder directly from inside REAPER by clicking **Options > Show REAPER resource path in explorer/finder...**. Default locations by operating system are listed below:

| Operating system | Default `Scripts` folder | Default `UserPlugins` folder |
| :--- | :--- | :--- |
| Windows | `%APPDATA%\REAPER\Scripts` | `%APPDATA%\REAPER\UserPlugins` |
| macOS | `~/Library/Application Support/REAPER/Scripts` | `~/Library/Application Support/REAPER/UserPlugins` |
| Linux | `~/.config/REAPER/Scripts` | `~/.config/REAPER/UserPlugins` |

## Install the dependencies

You need REAPER `6.80` or newer, GNU LilyPond `2.24` or newer, and the REAPER extensions listed below.

### Step 1: Install GNU LilyPond 2.24 or newer

LilyPond `2.24` or newer is required for the Cairo backend, activated with `-dbackend=cairo`, which renders PNG and PDF outputs directly without Ghostscript.

#### Windows

Install LilyPond from PowerShell with WinGet or Chocolatey:

```powershell
winget install --id LilyPond.LilyPond -e
```

```powershell
choco install lilypond
```

#### macOS

Install LilyPond with Homebrew:

```bash
brew install lilypond
```

Homebrew places `lilypond` in `/opt/homebrew/bin/lilypond` on Apple Silicon Macs or `/usr/local/bin/lilypond` on Intel Macs. The plugin checks both paths automatically even when REAPER launches from Finder or the Dock.

#### Linux

Install LilyPond with your distribution package manager if it ships version `2.24` or newer:

```bash
# Ubuntu 24.04 or Debian 13+
sudo apt update && sudo apt install lilypond

# Fedora
sudo dnf install lilypond

# Arch Linux
sudo pacman -S lilypond
```

Confirm the installed version with `lilypond --version`. If your distribution ships LilyPond `2.22` or older, such as Ubuntu 22.04 LTS, download the official `2.24` or newer Linux tarball from `lilypond.org/download.html`, unpack it to `~/.local/lilypond`, and symlink `~/.local/lilypond/bin/lilypond` into `~/.local/bin/lilypond`.

### Step 2: Install REAPER extensions via ReaPack

1. If ReaPack is not installed, download the build for your platform from `reapack.com` and place it in your `UserPlugins` folder:
	- Windows: `reaper_reapack-x64.dll`
	- macOS: `reaper_reapack-arm64.dylib` on Apple Silicon or `reaper_reapack-x86_64.dylib` on Intel
	- Linux: `reaper_reapack-x86_64.so` or `reaper_reapack-aarch64.so`
2. Restart REAPER. On macOS, if Gatekeeper blocks the extension on first launch, allow it in **System Settings > Privacy & Security** and restart REAPER.
3. Click **Extensions > ReaPack > Browse packages** and install these packages:
	- **ReaImGui: ReaScript binding for Dear ImGui** version `0.10` or newer, required for the dockable score UI.
	- **js_ReaScriptAPI: API functions for ReaScripts**, recommended for the native Save As file browser dialog on Windows, macOS, and Linux. Without it, the plugin falls back to a text input dialog.
	- **SWS/S&M Extension**, optional for opening exported PDF and PNG files automatically in your default system viewer. You can also download SWS from `sws-extension.org`.
4. Click **Apply** and restart REAPER.

## Install and load the plugin

### Clone into your default REAPER Scripts folder

Clone the repository into your REAPER `Scripts` directory so REAPER finds it immediately:

#### Windows PowerShell

```powershell
git clone https://github.com/Tlousky/Reaper-LilyPond-Drum-Notation.git "$env:APPDATA\REAPER\Scripts\Reaper-LilyPond-Drum-Notation"
```

#### macOS

```bash
git clone https://github.com/Tlousky/Reaper-LilyPond-Drum-Notation.git "$HOME/Library/Application Support/REAPER/Scripts/Reaper-LilyPond-Drum-Notation"
```

#### Linux

```bash
git clone https://github.com/Tlousky/Reaper-LilyPond-Drum-Notation.git "$HOME/.config/REAPER/Scripts/Reaper-LilyPond-Drum-Notation"
```

### Register and dock in REAPER

1. Open REAPER and press `?` to open the **Actions** window.
2. Click **New Action** and select **Load ReaScript...**.
3. Open `Reaper-LilyPond-Drum-Notation/LilyPond_Drum_Notation.lua` inside your `Scripts` folder.
4. Select `Script: LilyPond_Drum_Notation.lua` in the Action List and click **Run**.
5. To bind a keyboard shortcut, click **Add...** in **Shortcuts for selected action** and press your preferred key combination.
6. To dock the score panel, drag the **LilyPond Drum Notation** tab onto REAPER's bottom or side docker.

After the first run, `LilyPond_Drum_Notation.lua` calls `reaper.AddRemoveReaScript` so the action stays registered across restarts.

## Read the toolbar controls

The top toolbar selects the MIDI source, drum map, staff style, viewport mode, and export format:

| Control | Options | Effect |
| :--- | :--- | :--- |
| Track selector | **Auto (Active MIDI Editor / Drum Track)** or any project track | Picks the active MIDI Editor track, a detected drum track, or a pinned track |
| Scope selector | **Full Track** or **Selected Items** | Transcribes every audible MIDI item on the track, or only selected MIDI items |
| Map selector | **Auto (Track Names -> Preset)**, **SSD5 / SST5**, **General MIDI**, **Superior Drummer 3**, **Addictive Drums 2**, **GetGood Drums** | Maps MIDI note numbers and REAPER track note names to drum kit pieces |
| Style selector | **Compact Kit** or **PAS / Weinberg** | Chooses tight 1-ledger-line vertical spacing or the Percussive Arts Society layout |
| Voices selector | **Hands / Feet** or **Cymbals / Drums** | Assigns stems-up Voice 1 and stems-down Voice 2 by limb or by instrument family |
| View selector | **Wrapped Page** or **Horizontal Ribbon** | Renders multi-line vertical systems or one continuous horizontal strip |
| **-**, **100%**, **+** | `40%` to `250%` | Scales the rendered score texture, or resets zoom to `100%` |
| **Follow** | Checked or unchecked | Scrolls the score automatically to track REAPER's audible playhead during playback |
| **Dim** | Checked or unchecked | Tints the page warm parchment on a dark frame for dark REAPER themes |
| Export format selector | **PDF (.pdf)**, **PDF + .ly**, **LilyPond (.ly)**, **PNG (.png)** | Chooses whether saving writes an A4 PDF, both PDF and LilyPond source, LilyPond source only, or a single PNG image |
| **Save...** | Button | Opens a Save file browser dialog to pick the destination folder and filename |

## Navigate and play back the score

Use mouse and transport controls inside the score viewport:

- Press **Space** in REAPER to start playback. A red playhead tracks REAPER's latency-compensated audible position through `GetPlayPosition` across tempo and meter changes.
- Click any note or measure in the score viewport to move REAPER's edit and play cursor to that beat.
- Hold `Ctrl` on Windows or Linux, or `Cmd` on macOS, and roll the mouse wheel over the score to zoom in or out.
- Roll the mouse wheel during playback to inspect earlier or later bars. Automatic scrolling pauses for `2.5` seconds and then resumes following the playhead.

## Walk through common workflows

### Example 1: View and export a full multi-meter song track

Use **Full Track** and **Wrapped Page** for a complete song with meter changes and empty intro bars:

1. Open your project, such as `MySong.rpp`, in REAPER and run `Script: LilyPond_Drum_Notation.lua` from **Actions**.
2. Leave the track selector on **Auto (Active MIDI Editor / Drum Track)**. The plugin selects your drum track automatically when its name or VST instrument matches a drum kit.
3. Set Scope to **Full Track**, Map to **Auto (Track Names -> Preset)**, Style to **Compact Kit**, and View to **Wrapped Page**.
4. Wait for the status bar to finish engraving. Consecutive empty bars collapse into multi-measure rests, and odd meters such as `6/8`, `9/8`, `7/8`, `8/8`, and `10/8` beam automatically.
5. Choose **PDF (.pdf)** or **PDF + .ly** in the export format dropdown and click **Save...**.
6. Pick your destination folder and filename in the Save dialog and click **Save**.

### Example 2: Loop and edit a 4-bar drum fill

Use **Selected Items** and **Horizontal Ribbon** when writing a groove or fill inside REAPER's MIDI Editor:

1. Select one or two MIDI items on your drum track in REAPER's arrange view.
2. In **LilyPond Drum Notation**, switch Scope to **Selected Items** and View to **Horizontal Ribbon**.
3. Enable loop playback in REAPER and open the MIDI item in REAPER's MIDI Editor.
4. Add or move drum hits. After a `0.25` second pause in editing, LilyPond recompiles in the background and swaps the updated score image without interrupting audio playback.
5. Set snare note velocities to `45` or lower to engrave ghost notes inside parentheses.

### Example 3: Map a custom drum library with REAPER note names

When Map is set to **Auto (Track Names -> Preset)**, the plugin reads REAPER's per-track note names before falling back to preset pitch tables. You can map any custom sampler or electronic kit by loading a `.txt` note name file onto the track:

1. Create a text file named `Custom_Kit_Map.txt` with MIDI note numbers and descriptive names:

```text
# MIDI note name map
35 Kick Double
36 Kick Center
37 Snare Sidestick
38 Snare Center
40 Snare Rimshot
41 Floor Tom 2 Center
43 Floor Tom 1 Center
44 Hi-Hat Pedal
45 Xtra Rack Tom Center
47 Rack Tom 2 Center
48 Rack Tom 1 Center
50 Splash Edge
51 Ride Bow Tip
53 Ride Bell
55 Crash Left Edge
57 Crash Right Edge
60 Hi-Hat Shank Closed Tight
62 Hi-Hat Shank Loosen
71 Hi-Hat Tip Open 3
75 Cowbell
76 Clap
79 Tambourine Hit
93 China Tip
```

2. Open a MIDI item on that track in REAPER's MIDI Editor.
3. Click **File > Note/CC names > Load note/CC names from file...** and pick `Custom_Kit_Map.txt`.
4. Set the plugin's Map dropdown to **Auto (Track Names -> Preset)** to engrave every named pitch immediately.

The note-name parser also recognizes short `SST5` aliases, including `KC`, `KD`, `SC`, `SSd`, `SRim`, `SRimshot`, `FTom2C`, `FTom1C`, `RTomC`, `RTom2C`, `RTom1C`, `HHPed`, `HHClosed`, and `HHTip`.

### Example 4: Export and recompile LilyPond source

Use **LilyPond (.ly)** or **PDF + .ly** when you want to add rehearsal marks, sticking annotations, or custom layout tweaks in the `.ly` file:

1. Select **LilyPond (.ly)** or **PDF + .ly** in the export format dropdown and click **Save...**.
2. Pick a destination folder and filename, such as `MySong_Drums.ly`, and click **Save**.
3. Open the saved `.ly` file in a text editor to inspect or customize the two-voice drum staff:

```lilypond
\new DrumStaff <<
	\new DrumVoice {
		\voiceOne
		\drummode {
			\time 3,3,2 8/8 \tempo 4 = 200 <sn cymc>8 sn sn sn16 tomh tommh8 <rb hho> |
		}
	}
	\new DrumVoice {
		\voiceTwo
		\drummode {
			r8 bd16 bd bd8 bd16 bd bd8 bd16 bd |
		}
	}
>>
```

4. Recompile the edited `.ly` file to PDF from your terminal with LilyPond's Cairo backend:

```bash
lilypond -dbackend=cairo --pdf -o MySong_Drums MySong_Drums.ly
```

## Understand the Compact Kit staff positions

The default **Compact Kit** style keeps core kit pieces within `-4` to `+6` on the 5-line staff. Coordinates `-4, -2, 0, +2, +4` mark the five lines from bottom to top, and `-3, -1, +1, +3` mark the four inner spaces:

| Staff position | Location | Kit pieces and noteheads |
| :---: | :--- | :--- |
| `+7` | Space above 1st ledger line | Crash 2 (`⊗`), China (`x` with `>` accent) |
| `+6` | 1st ledger line above staff | Crash 1 (`⊗` circled cross) |
| `+5` | Space above top line | Hi-hat (`x`), Open hi-hat (`x` with `o`), Half-open hi-hat (`x` with `ø`), Splash (`◇`), Tambourine |
| `+4` | Line 5, top line | Ride bow (`x`), Ride bell (`◇` hollow diamond) |
| `+3` | Space 4 | High rack tom 1 (`●`), Cowbell (`△` triangle) |
| `+2` | Line 4 | Mid rack tom 2 (`●`) |
| `+1` | Space 3 | Snare (`●`), Ghost snare `(●)`, Rimshot (`●` with `>`), Sidestick (`x`), Clap (`/` slash) |
| `0` | Line 3, middle line | Extra or low-mid rack tom 3 (`●`) |
| `-1` | Space 2 | Floor tom 1 (`●`) |
| `-2` | Line 2 | Low floor tom 2 (`●`) |
| `-3` | Space 1, bottom space | Primary bass drum (`●`) |
| `-4` | Line 1, bottom line | Pedal hi-hat (`x`), Double bass drum 2 (`●`) |

## Run the standalone test suite

Verify drum maps, multi-meter engraving, coordinate sync accuracy, POSIX launcher generation, and all four export formats outside REAPER with Lua `5.4`:

```bash
lua tests/test_drum_notation.lua
```

To test against one of your own REAPER projects from the command line, pass the `.rpp` file path and optional track name:

```bash
lua tests/test_drum_notation.lua /path/to/MySong.rpp Drums
```

## Fix common problems

### LilyPond 2.24+ not detected

If you unpacked a portable LilyPond archive to a custom directory, point the plugin to your `lilypond` binary once from a one-line REAPER ReaScript:

```lua
-- Windows example
reaper.SetExtState("LilyPondDrumNotation", "lilypond_path", [[C:\Tools\lilypond-2.24.4\bin\lilypond.exe]], true)

-- macOS or Linux example
reaper.SetExtState("LilyPondDrumNotation", "lilypond_path", "/opt/lilypond/bin/lilypond", true)
```

### Wrong drum pieces appear on the staff

Addictive Drums 2, GetGood Drums, Steven Slate Drums 5, and Superior Drummer 3 assign different MIDI note numbers to cymbals and toms. Pick the matching preset in the **Map** dropdown, or load your drum library's `.txt` note name file in REAPER's MIDI Editor and set **Map** to **Auto (Track Names -> Preset)**.

### Playhead stops scrolling during playback

Rolling the mouse wheel inside the score viewport pauses automatic scrolling for `2.5` seconds so you can read ahead. Click anywhere on the score or toggle **Follow** off and back on to resume immediate tracking.
