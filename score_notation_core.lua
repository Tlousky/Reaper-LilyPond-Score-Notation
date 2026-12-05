local M = {}

M.INSTRUMENT_PRESETS = {
  { id = "drums",     label = "Drums" },
  { id = "guitar",    label = "Guitar" },
  { id = "bass",      label = "Bass" },
  { id = "keyboards", label = "Keyboards" },
  { id = "vocals",    label = "Vocals" },
}

M.PART_ROLES = {
  { id = "preset",    label = "Preset" },
  { id = "guitar",    label = "Guitar" },
  { id = "bass",      label = "Bass" },
  { id = "piano",     label = "Piano" },
  { id = "treble",    label = "Treble" },
  { id = "bass_clef", label = "Bass Clef" },
  { id = "vocals",    label = "Vocals" },
  { id = "drums",     label = "Drums" },
}

M.ARTICULATION_PROFILES = {
  { id = "auto",               label = "Auto (Detect VST)" },
  { id = "ample_metal_guitar", label = "Ample Metal Guitar (AME / AMH)" },
  { id = "ample_bass",         label = "Ample Metal Ray5 / Bass" },
  { id = "standard",           label = "Standard MIDI" },
  { id = "custom",             label = "Custom" },
}

M.LOW_VEL_MODES = {
  { id = "palm_mute", label = "Palm Mute (P.M.)" },
  { id = "dead_note", label = "Dead Note (X)" },
  { id = "off",       label = "None (Normal Notes)" },
}

M.GRID_OPTIONS = {
  { id = "16", label = "16th Notes" },
  { id = "32", label = "32nd Notes" },
}

M.GUITAR_VIEWS = {
  { id = "staff_tab",  label = "Staff + Tab" },
  { id = "tab_only",   label = "Tab Only" },
  { id = "staff_only", label = "Staff Only" },
}

M.GUITAR_TUNINGS = {
  { id = "standard",     label = "Standard (EADGBE)",     pitches = { 40, 45, 50, 55, 59, 64 } },
  { id = "drop_d",       label = "Drop D (DADGBE)",       pitches = { 38, 45, 50, 55, 59, 64 } },
  { id = "eb_standard",  label = "Eb Standard",           pitches = { 39, 44, 49, 54, 58, 63 } },
  { id = "drop_c",       label = "Drop C (CGCFAD)",       pitches = { 36, 43, 48, 53, 57, 62 } },
  { id = "dadgad",       label = "DADGAD",                pitches = { 38, 45, 50, 55, 57, 62 } },
  { id = "seven_string", label = "7-String (BEADGBE)",    pitches = { 35, 40, 45, 50, 55, 59, 64 } },
}

M.BASS_VIEWS = {
  { id = "staff_tab",  label = "Staff + Tab" },
  { id = "tab_only",   label = "Tab Only" },
  { id = "staff_only", label = "Staff Only" },
}

M.BASS_TUNINGS = {
  { id = "bass_4",        label = "4-Str Standard (EADG)",  pitches = { 28, 33, 38, 43 } },
  { id = "bass_4_drop_d", label = "4-Str Drop D (DADG)",    pitches = { 26, 33, 38, 43 } },
  { id = "bass_4_eb",     label = "4-Str Eb Standard",      pitches = { 27, 32, 37, 42 } },
  { id = "bass_5",        label = "5-Str Standard (BEADG)", pitches = { 23, 28, 33, 38, 43 } },
  { id = "bass_5_drop_a", label = "5-Str Drop A (AEADG)",   pitches = { 21, 28, 33, 38, 43 } },
  { id = "bass_6",        label = "6-Str Standard (BEADGC)", pitches = { 23, 28, 33, 38, 43, 48 } },
}

M.CAPO_OPTIONS = {
  { id = "0", label = "No Capo" },
  { id = "1", label = "Capo I" },
  { id = "2", label = "Capo II" },
  { id = "3", label = "Capo III" },
  { id = "4", label = "Capo IV" },
  { id = "5", label = "Capo V" },
  { id = "6", label = "Capo VI" },
  { id = "7", label = "Capo VII" },
}

M.CHORD_MODES_GUITAR = {
  { id = "names",      label = "Chord Names" },
  { id = "fretboards", label = "Chords + Fretboards" },
  { id = "off",        label = "No Chords" },
}

M.CHORD_MODES_BASIC = {
  { id = "names", label = "Chord Names" },
  { id = "off",   label = "No Chords" },
}

M.KB_LAYOUTS = {
  { id = "multi_part",  label = "Multi-Part Staves" },
  { id = "merge_grand", label = "Merged Grand Staff" },
}

M.SPLIT_OPTIONS = {
  { id = "53", label = "Split F3" },
  { id = "55", label = "Split G3" },
  { id = "60", label = "Split C4" },
  { id = "64", label = "Split E4" },
}

M.VOCAL_CLEFS = {
  { id = "auto",     label = "Auto Clef" },
  { id = "treble",   label = "Treble" },
  { id = "treble_8", label = "Treble 8vb (Tenor)" },
  { id = "bass",     label = "Bass" },
}

M.KEY_SIGNATURES = {
  { id = "auto", label = "Key: Auto" },
  { id = "C",    label = "C maj",  ly = "c \\major",   flats = false },
  { id = "G",    label = "G maj",  ly = "g \\major",   flats = false },
  { id = "D",    label = "D maj",  ly = "d \\major",   flats = false },
  { id = "A",    label = "A maj",  ly = "a \\major",   flats = false },
  { id = "E",    label = "E maj",  ly = "e \\major",   flats = false },
  { id = "F",    label = "F maj",  ly = "f \\major",   flats = true },
  { id = "Bb",   label = "Bb maj", ly = "bes \\major", flats = true },
  { id = "Eb",   label = "Eb maj", ly = "ees \\major", flats = true },
  { id = "Ab",   label = "Ab maj", ly = "aes \\major", flats = true },
  { id = "Am",   label = "A min",  ly = "a \\minor",   flats = false },
  { id = "Em",   label = "E min",  ly = "e \\minor",   flats = false },
  { id = "Bm",   label = "B min",  ly = "b \\minor",   flats = false },
  { id = "F#m",  label = "F# min", ly = "fis \\minor", flats = false },
  { id = "C#m",  label = "C# min", ly = "cis \\minor", flats = false },
  { id = "Dm",   label = "D min",  ly = "d \\minor",   flats = true },
  { id = "Gm",   label = "G min",  ly = "g \\minor",   flats = true },
  { id = "Cm",   label = "C min",  ly = "c \\minor",   flats = true },
  { id = "Fm",   label = "F min",  ly = "f \\minor",   flats = true },
}

local KEY_BY_ID = {}
for _, k in ipairs(M.KEY_SIGNATURES) do
  KEY_BY_ID[k.id] = k
end

local GUITAR_TUNING_BY_ID = {}
for _, t in ipairs(M.GUITAR_TUNINGS) do
  GUITAR_TUNING_BY_ID[t.id] = t
end

local BASS_TUNING_BY_ID = {}
for _, t in ipairs(M.BASS_TUNINGS) do
  BASS_TUNING_BY_ID[t.id] = t
end

M.KIT_PIECES = {
  hhp   = { ly_token = "hhp",   ly_symbol = "pedalhihat",       group = "foot",   compact = { "cross",          "#f",       -4 }, weinberg = { "cross",          "#f",      -5 } },
  bd2   = { ly_token = "bda",   ly_symbol = "acousticbassdrum", group = "foot",   compact = { "()",             "#f",       -4 }, weinberg = { "()",             "#f",      -4 } },
  bd    = { ly_token = "bd",    ly_symbol = "bassdrum",         group = "foot",   compact = { "()",             "#f",       -3 }, weinberg = { "()",             "#f",      -3 } },
  tomfl = { ly_token = "tomfl", ly_symbol = "lowfloortom",      group = "tom",    compact = { "()",             "#f",       -2 }, weinberg = { "()",             "#f",      -2 } },
  toml  = { ly_token = "toml",  ly_symbol = "lowtom",           group = "tom",    compact = { "()",             "#f",       -1 }, weinberg = { "()",             "#f",      -1 } },
  tomml = { ly_token = "tomml", ly_symbol = "lowmidtom",        group = "tom",    compact = { "()",             "#f",        0 }, weinberg = { "()",             "#f",       2 } },
  sn    = { ly_token = "sn",    ly_symbol = "snare",            group = "snare",  compact = { "()",             "#f",        1 }, weinberg = { "()",             "#f",       1 } },
  snp   = { ly_token = "sn",    ly_symbol = "snare",            group = "snare",  accent = true, compact = { "()", "#f",     1 }, weinberg = { "()",             "#f",       1 } },
  ss    = { ly_token = "ss",    ly_symbol = "sidestick",        group = "snare",  compact = { "cross",          "#f",        1 }, weinberg = { "cross",          "#f",       1 } },
  hc    = { ly_token = "hc",    ly_symbol = "handclap",         group = "snare",  compact = { "slash",          "#f",        1 }, weinberg = { "triangle",       "#f",       1 } },
  tommh = { ly_token = "tommh", ly_symbol = "himidtom",         group = "tom",    compact = { "()",             "#f",        2 }, weinberg = { "()",             "#f",       3 } },
  tomh  = { ly_token = "tomh",  ly_symbol = "hightom",          group = "tom",    compact = { "()",             "#f",        3 }, weinberg = { "()",             "#f",       4 } },
  cb    = { ly_token = "cb",    ly_symbol = "cowbell",          group = "aux",    compact = { "triangle",       "#f",        3 }, weinberg = { "triangle",       "#f",       3 } },
  cymr  = { ly_token = "cymr",  ly_symbol = "ridecymbal",       group = "cymbal", compact = { "cross",          "#f",        4 }, weinberg = { "cross",          "#f",       4 } },
  rb    = { ly_token = "rb",    ly_symbol = "ridebell",         group = "cymbal", compact = { "harmonic",       "#f",        4 }, weinberg = { "diamond",        "#f",       4 } },
  tamb  = { ly_token = "tamb",  ly_symbol = "tambourine",       group = "aux",    compact = { "harmonic-mixed", "#f",        5 }, weinberg = { "harmonic-mixed", "#f",       5 } },
  hh    = { ly_token = "hh",    ly_symbol = "hihat",            group = "cymbal", compact = { "cross",          "#f",        5 }, weinberg = { "cross",          "#f",       5 } },
  hhc   = { ly_token = "hhc",   ly_symbol = "closedhihat",      group = "cymbal", compact = { "cross",          "stopped",   5 }, weinberg = { "cross",          "stopped",  5 } },
  hho   = { ly_token = "hho",   ly_symbol = "openhihat",        group = "cymbal", compact = { "cross",          "open",      5 }, weinberg = { "cross",          "open",     5 } },
  hhho  = { ly_token = "hhho",  ly_symbol = "halfopenhihat",    group = "cymbal", compact = { "cross",          "halfopen",  5 }, weinberg = { "xcircle",        "#f",       5 } },
  cyms  = { ly_token = "cyms",  ly_symbol = "splashcymbal",     group = "cymbal", compact = { "harmonic",       "#f",        5 }, weinberg = { "diamond",        "#f",       6 } },
  cymc  = { ly_token = "cymc",  ly_symbol = "crashcymbal",      group = "cymbal", compact = { "xcircle",        "#f",        6 }, weinberg = { "cross",          "#f",       6 } },
  cymca = { ly_token = "cymca", ly_symbol = "crashcymbala",     group = "cymbal", compact = { "xcircle",        "#f",        7 }, weinberg = { "xcircle",        "#f",       6 } },
  cymch = { ly_token = "cymch", ly_symbol = "chinesecymbal",    group = "cymbal", compact = { "cross",          "accent",    7 }, weinberg = { "mensural",       "#f",       7 } },
}

local PIECE_SORT_ORDER = {
  "hhp", "bd2", "bd", "tomfl", "toml", "tomml",
  "sn", "snp", "ss", "hc",
  "tommh", "tomh", "cb",
  "cymr", "rb",
  "hh", "hhc", "hho", "hhho", "tamb", "cyms", "cymc", "cymca", "cymch",
}
local PIECE_RANK = {}
for idx, id in ipairs(PIECE_SORT_ORDER) do
  PIECE_RANK[id] = idx
end

M.DRUM_MAP_LIST = {
  { id = "auto", label = "Auto (Track Names -> Preset)" },
  { id = "ssd5", label = "SSD5 / SST5" },
  { id = "gm",   label = "General MIDI" },
  { id = "sd3",  label = "Superior Drummer 3" },
  { id = "ad2",  label = "Addictive Drums 2" },
  { id = "ggd",  label = "GetGood Drums" },
}

M.DRUM_MAPS = {
  ssd5 = {
    [12] = "tomfl", [14] = "toml",  [17] = "tommh", [19] = "tomh",
    [21] = "sn",    [22] = "hh",    [26] = "hh",
    [31] = "cymch", [32] = "cymch", [33] = "snp",   [34] = "ss",
    [35] = "bd2",   [36] = "bd",    [37] = "ss",    [38] = "sn",
    [39] = "ss",    [40] = "snp",   [41] = "tomfl", [42] = "hh",
    [43] = "toml",  [44] = "hhp",   [45] = "tomml", [46] = "hh",
    [47] = "tommh", [48] = "tomh",  [49] = "cyms",  [50] = "cyms",
    [51] = "cymr",  [52] = "cymr",  [53] = "rb",    [54] = "cymc",
    [55] = "cymc",  [56] = "cymca", [57] = "cymca", [58] = "cymr",
    [59] = "cymr",  [60] = "hh",    [61] = "hh",    [62] = "hhho",
    [63] = "hho",   [64] = "hho",   [65] = "hho",   [66] = "hh",
    [67] = "hh",    [68] = "hhho",  [69] = "hho",   [70] = "hho",
    [71] = "hho",   [72] = "hhp",   [73] = "hho",   [74] = "cb",
    [75] = "cb",    [76] = "hc",    [77] = "tamb",  [78] = "tamb",
    [79] = "tamb",  [81] = "cb",    [90] = "cyms",  [91] = "cymc",
    [92] = "cymca", [93] = "cymch",
  },
  gm = {
    [35] = "bd2",   [36] = "bd",    [37] = "ss",    [38] = "sn",
    [39] = "hc",    [40] = "snp",   [41] = "tomfl", [42] = "hh",
    [43] = "toml",  [44] = "hhp",   [45] = "tomml", [46] = "hho",
    [47] = "tommh", [48] = "tomh",  [49] = "cymc",  [50] = "tomh",
    [51] = "cymr",  [52] = "cymch", [53] = "rb",    [54] = "tamb",
    [55] = "cyms",  [56] = "cb",    [57] = "cymca", [59] = "cymr",
    [81] = "cb",
  },
  sd3 = {
    [22] = "hh",    [24] = "hhho",  [25] = "hho",   [26] = "hho",
    [30] = "rb",    [33] = "sn",    [35] = "bd2",   [36] = "bd",
    [37] = "ss",    [38] = "sn",    [39] = "hc",    [40] = "snp",
    [41] = "tomfl", [42] = "hh",    [43] = "toml",  [44] = "hhp",
    [45] = "tomml", [46] = "hho",   [47] = "tommh", [48] = "tomh",
    [49] = "cymc",  [51] = "cymr",  [52] = "cymch", [53] = "rb",
    [55] = "cyms",  [56] = "cb",    [57] = "cymca", [59] = "cymr",
    [61] = "hh",    [64] = "hho",
  },
  ad2 = {
    [36] = "bd",    [37] = "snp",   [38] = "sn",    [42] = "ss",
    [44] = "sn",    [47] = "cb",    [48] = "hhp",   [49] = "hh",
    [50] = "hh",    [51] = "hh",    [52] = "hh",    [53] = "hh",
    [54] = "hhho",  [55] = "hho",   [56] = "hho",   [57] = "hho",
    [58] = "hhp",   [60] = "cymr",  [61] = "rb",    [62] = "cymr",
    [65] = "tomfl", [67] = "toml",  [69] = "tommh", [71] = "tomh",
    [77] = "cymc",  [79] = "cymca", [81] = "cyms",
  },
  ggd = {
    [24] = "bd",    [25] = "bd2",   [26] = "sn",    [28] = "sn",
    [29] = "ss",    [30] = "tomh",  [31] = "tommh", [32] = "toml",
    [33] = "tomfl", [35] = "hh",    [36] = "hh",    [37] = "hhp",
    [38] = "hhho",  [39] = "hho",   [40] = "hho",   [48] = "cymc",
    [50] = "cymca", [52] = "cymr",  [53] = "rb",    [55] = "cyms",
    [57] = "cymch",
  },
}

local SHORT_ALIASES = {
  kc       = "bd",
  kd       = "bd2",
  sc       = "sn",
  ssd      = "ss",
  sslide   = "ss",
  srim     = "ss",
  srimshot = "snp",
  srimedge = "snp",
  ftom2c   = "tomfl",
  ftom1c   = "toml",
  rtomc    = "tomml",
  rtom2c   = "tommh",
  rtom1c   = "tomh",
  hhped    = "hhp",
  hhclosed = "hh",
  hhtip    = "hh",
}

function M.resolve_note_name(name)
  if not name or name == "" then return nil end
  local s = name:match("^%s*(.-)%s*$"):lower()
  if s == "" or s:match("^no%s+%d+$") then return nil end
  if SHORT_ALIASES[s] then return SHORT_ALIASES[s] end

  if s:find("footsplash", 1, true) then return "hho" end
  if s:find("hi-hat", 1, true) or s:find("hihat", 1, true) or s:find("hi hat", 1, true) or s:match("^hh") then
    if s:find("pedal", 1, true) or s:find("foot", 1, true) then return "hhp" end
    if s:find("loosen", 1, true) or s:find("half", 1, true) then return "hhho" end
    if s:find("open", 1, true) then return "hho" end
    return "hh"
  end

  if s:find("china", 1, true) then return "cymch" end
  if s:find("splash", 1, true) then return "cyms" end
  if s:find("crash", 1, true) then
    if s:find("right", 1, true) or s:find(" 2", 1, true) or s:find(" b", 1, true) then
      return "cymca"
    end
    return "cymc"
  end
  if s:find("ride", 1, true) then
    if s:find("bell", 1, true) then return "rb" end
    return "cymr"
  end
  if s:find("tamb", 1, true) then return "tamb" end
  if s:find("cowbell", 1, true) then return "cb" end
  if s:find("clap", 1, true) then return "hc" end

  if s:find("kick", 1, true) or s:find("bass drum", 1, true) then
    if s:find("double", 1, true) or s:find(" 2", 1, true) or s:find("left", 1, true) or s:find("acoustic", 1, true) then
      return "bd2"
    end
    return "bd"
  end

  if s:find("snare", 1, true) then
    if s:find("rimshot", 1, true) then return "snp" end
    if s:find("sidestick", 1, true) or s:find("rimclick", 1, true) or s:find("cross", 1, true) or s:find("side", 1, true) then
      return "ss"
    end
    return "sn"
  end
  if s:find("sidestick", 1, true) or s:find("cross stick", 1, true) then return "ss" end

  if s:find("tom", 1, true) then
    if s:find("floor", 1, true) then
      if s:find("2", 1, true) or s:find("low", 1, true) then return "tomfl" end
      return "toml"
    end
    if s:find("xtra", 1, true) or s:find("mid", 1, true) or s:find("3", 1, true) then
      return "tomml"
    end
    if s:find("2", 1, true) then return "tommh" end
    return "tomh"
  end

  return nil
end

function M.detect_fallback_preset(notes, fx_names)
  if fx_names then
    for _, fx in ipairs(fx_names) do
      local s = fx:lower()
      if s:find("ssd", 1, true) or s:find("slate", 1, true) then return "ssd5" end
      if s:find("superior", 1, true) or s:find("ezdrummer", 1, true) then return "sd3" end
      if s:find("addictive", 1, true) then return "ad2" end
      if s:find("ggd", 1, true) or s:find("getgood", 1, true) or s:find("kontakt", 1, true) then return "ggd" end
    end
  end
  if notes then
    for _, n in ipairs(notes) do
      if n.note_name and n.note_name ~= "" then
        local nl = n.note_name:lower()
        if nl:find("shank", 1, true) or nl:find("xtra rack", 1, true) or nl == "kc" or nl == "srimshot" then
          return "ssd5"
        end
      end
    end
  end
  return "gm"
end

function M.resolve_piece(note, map_id, fallback_preset)
  if map_id == "auto" or not map_id then
    local by_name = M.resolve_note_name(note.note_name)
    if by_name then return by_name end
    local preset = M.DRUM_MAPS[fallback_preset or "gm"] or M.DRUM_MAPS.gm
    return preset[note.pitch]
  end
  local preset = M.DRUM_MAPS[map_id]
  if preset and preset[note.pitch] then return preset[note.pitch] end
  return M.resolve_note_name(note.note_name)
end

local function is_voice_two(piece_id, voice_mode)
  local info = M.KIT_PIECES[piece_id]
  if not info then return false end
  if voice_mode == "cymbals_drums" then
    return info.group == "foot" or info.group == "snare" or info.group == "tom"
  end
  return info.group == "foot"
end

local DUR_TOKEN = {
  [32] = "1",
  [24] = "2.",
  [16] = "2",
  [12] = "4.",
  [8]  = "4",
  [6]  = "8.",
  [4]  = "8",
  [3]  = "16.",
  [2]  = "16",
  [1]  = "32",
}
local HIT_DURS = { 32, 24, 16, 12, 8, 6, 4, 3, 2, 1 }
local DRUM_HIT_DURS = { 16, 12, 8, 6, 4, 3, 2, 1 }
local SUB_REST_DURS = { 8, 4, 2, 1 }

local SHARP_NAMES = { "c", "cis", "d", "dis", "e", "f", "fis", "g", "gis", "a", "ais", "b" }
local FLAT_NAMES  = { "c", "des", "d", "ees", "e", "f", "ges", "g", "aes", "a", "bes", "b" }

function M.midi_to_ly_pitch(midi, prefer_flats)
  local p = math.max(12, math.min(108, math.floor((midi or 60) + 0.5)))
  local pc = (p % 12) + 1
  local oct = math.floor(p / 12) - 4
  local name = prefer_flats and FLAT_NAMES[pc] or SHARP_NAMES[pc]
  if oct > 0 then
    return name .. string.rep("'", oct)
  elseif oct < 0 then
    return name .. string.rep(",", -oct)
  end
  return name
end

local MAJOR_PROFILE = { 6.35, 2.23, 3.48, 2.33, 4.38, 4.09, 2.52, 5.19, 2.39, 3.66, 2.29, 2.88 }
local MINOR_PROFILE = { 6.33, 2.68, 3.52, 5.38, 2.60, 3.53, 2.54, 4.75, 3.98, 2.69, 3.34, 3.17 }

local PC_MAJOR_KEY = {
  [0]  = { id = "C",  ly = "c \\major",   flats = false },
  [1]  = { id = "Db", ly = "des \\major", flats = true },
  [2]  = { id = "D",  ly = "d \\major",   flats = false },
  [3]  = { id = "Eb", ly = "ees \\major", flats = true },
  [4]  = { id = "E",  ly = "e \\major",   flats = false },
  [5]  = { id = "F",  ly = "f \\major",   flats = true },
  [6]  = { id = "Gb", ly = "ges \\major", flats = true },
  [7]  = { id = "G",  ly = "g \\major",   flats = false },
  [8]  = { id = "Ab", ly = "aes \\major", flats = true },
  [9]  = { id = "A",  ly = "a \\major",   flats = false },
  [10] = { id = "Bb", ly = "bes \\major", flats = true },
  [11] = { id = "B",  ly = "b \\major",   flats = false },
}

local PC_MINOR_KEY = {
  [0]  = { id = "Cm",  ly = "c \\minor",   flats = true },
  [1]  = { id = "C#m", ly = "cis \\minor", flats = false },
  [2]  = { id = "Dm",  ly = "d \\minor",   flats = true },
  [3]  = { id = "Ebm", ly = "ees \\minor", flats = true },
  [4]  = { id = "Em",  ly = "e \\minor",   flats = false },
  [5]  = { id = "Fm",  ly = "f \\minor",   flats = true },
  [6]  = { id = "F#m", ly = "fis \\minor", flats = false },
  [7]  = { id = "Gm",  ly = "g \\minor",   flats = true },
  [8]  = { id = "G#m", ly = "gis \\minor", flats = false },
  [9]  = { id = "Am",  ly = "a \\minor",   flats = false },
  [10] = { id = "Bbm", ly = "bes \\minor", flats = true },
  [11] = { id = "Bm",  ly = "b \\minor",   flats = false },
}

local ALL_KEYS_24 = {}
for root = 0, 11 do
  local mj = PC_MAJOR_KEY[root]
  local mn = PC_MINOR_KEY[root]
  ALL_KEYS_24[#ALL_KEYS_24 + 1] = { key = mj, root = root, is_minor = false, fifths = (root * 7) % 12 }
  ALL_KEYS_24[#ALL_KEYS_24 + 1] = { key = mn, root = root, is_minor = true,  fifths = (((root + 3) % 12) * 7) % 12 }
end

local function normalize_profile(prof)
  local mean = 0
  for i = 1, 12 do mean = mean + prof[i] end
  mean = mean / 12.0
  local norm_sq = 0
  local out = {}
  for i = 1, 12 do
    local d = prof[i] - mean
    out[i] = d
    norm_sq = norm_sq + d * d
  end
  local denom = math.sqrt(norm_sq)
  if denom > 0 then
    for i = 1, 12 do out[i] = out[i] / denom end
  end
  return out
end

local NORM_MAJOR = normalize_profile(MAJOR_PROFILE)
local NORM_MINOR = normalize_profile(MINOR_PROFILE)

local function pearson_key_scores(hist)
  local mean = 0
  for i = 1, 12 do mean = mean + hist[i] end
  mean = mean / 12.0
  local var = 0
  local centered = {}
  for i = 1, 12 do
    local d = hist[i] - mean
    centered[i] = d
    var = var + d * d
  end
  local scores = {}
  if var < 1e-9 then
    for k = 1, 24 do scores[k] = 0.0 end
    return scores
  end
  local inv_sd = 1.0 / math.sqrt(var)
  for k = 1, 24 do
    local entry = ALL_KEYS_24[k]
    local prof = entry.is_minor and NORM_MINOR or NORM_MAJOR
    local root = entry.root
    local dot = 0
    for i = 0, 11 do
      dot = dot + centered[((root + i) % 12) + 1] * prof[i + 1]
    end
    scores[k] = dot * inv_sd
  end
  return scores
end

local function key_transition_penalty(k1, k2)
  if k1 == k2 then return 0.0 end
  local e1, e2 = ALL_KEYS_24[k1], ALL_KEYS_24[k2]
  if e1.root == e2.root then return 0.55 end
  local df = math.abs(e1.fifths - e2.fifths)
  if df > 6 then df = 12 - df end
  if df == 0 then return 0.50 end
  if df == 1 then return 0.70 end
  return 1.15
end

function M.detect_key(all_notes, key_sig_opt)
  if key_sig_opt and key_sig_opt ~= "auto" and KEY_BY_ID[key_sig_opt] then
    return KEY_BY_ID[key_sig_opt]
  end
  if not all_notes or #all_notes == 0 then
    return PC_MAJOR_KEY[0]
  end

  local hist = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
  local total = 0
  for _, n in ipairs(all_notes) do
    local pc = (math.floor((n.pitch or 60) + 0.5) % 12) + 1
    local dur = (n.end_qn and n.qn and n.end_qn > n.qn) and math.min(4.0, n.end_qn - n.qn) or 0.5
    hist[pc] = hist[pc] + dur
    total = total + dur
  end
  if total <= 0 then return PC_MAJOR_KEY[0] end

  local scores = pearson_key_scores(hist)
  local best_k = 1
  local best_s = scores[1]
  for k = 2, 24 do
    if scores[k] > best_s then
      best_s = scores[k]
      best_k = k
    end
  end
  return ALL_KEYS_24[best_k].key
end

function M.detect_key_map(measures, all_notes, key_sig_opt)
  local n_meas = measures and #measures or 0
  if key_sig_opt and key_sig_opt ~= "auto" and KEY_BY_ID[key_sig_opt] then
    local km = {}
    for i = 1, math.max(1, n_meas) do km[i] = KEY_BY_ID[key_sig_opt] end
    return km
  end
  if n_meas == 0 or not all_notes or #all_notes == 0 then
    local km = {}
    for i = 1, math.max(1, n_meas) do km[i] = PC_MAJOR_KEY[0] end
    return km
  end

  if n_meas <= 3 then
    local k = M.detect_key(all_notes, "auto")
    local km = {}
    for i = 1, n_meas do km[i] = k end
    return km
  end

  local WIN_BARS = 2
  local windows = {}
  local idx = 1
  while idx <= n_meas do
    local w_end = math.min(n_meas, idx + WIN_BARS - 1)
    windows[#windows + 1] = {
      m_start = idx,
      m_end = w_end,
      qn_start = measures[idx].qn_start,
      qn_end = measures[w_end].qn_end,
    }
    idx = w_end + 1
  end

  local win_scores = {}
  for w_idx, win in ipairs(windows) do
    local hist = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
    local total = 0
    for _, n in ipairs(all_notes) do
      local ns = n.qn or 0
      local ne = (n.end_qn and n.end_qn > ns) and n.end_qn or (ns + 0.5)
      if ne > win.qn_start + 1e-5 and ns < win.qn_end - 1e-5 then
        local a = math.max(ns, win.qn_start)
        local b = math.min(ne, win.qn_end)
        local dur = math.max(0.05, math.min(4.0, b - a))
        local pc = (math.floor((n.pitch or 60) + 0.5) % 12) + 1
        hist[pc] = hist[pc] + dur
        total = total + dur
      end
    end
    if total < 0.05 then
      local z = {}
      for k = 1, 24 do z[k] = 0.0 end
      win_scores[w_idx] = z
    else
      win_scores[w_idx] = pearson_key_scores(hist)
    end
  end

  local W = #windows
  local dp = {}
  local back = {}
  dp[1] = {}
  back[1] = {}
  for k = 1, 24 do
    dp[1][k] = win_scores[1][k]
    back[1][k] = 0
  end

  for w = 2, W do
    dp[w] = {}
    back[w] = {}
    for k = 1, 24 do
      local best_v = -math.huge
      local best_prev = 1
      for prev_k = 1, 24 do
        local v = dp[w - 1][prev_k] - key_transition_penalty(prev_k, k)
        if v > best_v then
          best_v = v
          best_prev = prev_k
        end
      end
      dp[w][k] = best_v + win_scores[w][k]
      back[w][k] = best_prev
    end
  end

  local best_last = 1
  for k = 2, 24 do
    if dp[W][k] > dp[W][best_last] then best_last = k end
  end

  local win_keys = {}
  local cur = best_last
  for w = W, 1, -1 do
    win_keys[w] = ALL_KEYS_24[cur].key
    cur = back[w][cur]
  end

  local key_map = {}
  for w, win in ipairs(windows) do
    for mi = win.m_start, win.m_end do
      key_map[mi] = win_keys[w]
    end
  end
  return key_map
end

local CHORD_TEMPLATES = {
  { suffix = "",      pcs = { 0, 4, 7 },     bonus = 1.2 },
  { suffix = ":m",    pcs = { 0, 3, 7 },     bonus = 1.2 },
  { suffix = ":7",    pcs = { 0, 4, 7, 10 }, bonus = 1.1 },
  { suffix = ":maj7", pcs = { 0, 4, 7, 11 }, bonus = 1.05 },
  { suffix = ":m7",   pcs = { 0, 3, 7, 10 }, bonus = 1.1 },
  { suffix = ":5",    pcs = { 0, 7 },        bonus = 0.85 },
  { suffix = ":sus4", pcs = { 0, 5, 7 },     bonus = 0.95 },
  { suffix = ":sus2", pcs = { 0, 2, 7 },     bonus = 0.95 },
  { suffix = ":dim",  pcs = { 0, 3, 6 },     bonus = 0.95 },
  { suffix = ":aug",  pcs = { 0, 4, 8 },     bonus = 0.90 },
}

function M.detect_chord_from_pitches(pitches, prefer_flats)
  if not pitches or #pitches < 2 then return nil end
  local pc_set = {}
  local pc_count = 0
  local bass_pitch = math.huge
  for _, p in ipairs(pitches) do
    local mp = math.floor(p + 0.5)
    if mp < bass_pitch then bass_pitch = mp end
    local pc = mp % 12
    if not pc_set[pc] then
      pc_set[pc] = true
      pc_count = pc_count + 1
    end
  end
  if pc_count < 2 then return nil end

  local bass_pc = bass_pitch % 12
  local best_score = -math.huge
  local best_root = 0
  local best_tpl = nil

  for root = 0, 11 do
    for _, tpl in ipairs(CHORD_TEMPLATES) do
      local matched = 0
      local tpl_map = {}
      for _, iv in ipairs(tpl.pcs) do
        local target_pc = (root + iv) % 12
        tpl_map[target_pc] = true
        if pc_set[target_pc] then
          matched = matched + 1
        end
      end
      if matched == #tpl.pcs then
        local extras = pc_count - matched
        local score = matched * 2.0 + tpl.bonus - extras * 1.4
        if root == bass_pc then
          score = score + 0.9
        end
        if score > best_score then
          best_score = score
          best_root = root
          best_tpl = tpl
        end
      end
    end
  end

  if not best_tpl or best_score < 2.2 then return nil end
  local names = prefer_flats and FLAT_NAMES or SHARP_NAMES
  local root_name = names[best_root + 1]
  local chord_str = root_name .. best_tpl.suffix
  if bass_pc ~= best_root and #best_tpl.pcs >= 3 then
    for _, iv in ipairs(best_tpl.pcs) do
      if (best_root + iv) % 12 == bass_pc then
        chord_str = chord_str .. "/" .. names[bass_pc + 1]
        break
      end
    end
  end
  return chord_str
end

local function beat_boundaries(num, denom, m_units)
  if denom == 8 then
    if num == 6 then return { 0, 12, 24 }, "3,3" end
    if num == 9 then return { 0, 12, 24, 36 }, "3,3,3" end
    if num == 12 then return { 0, 12, 24, 36, 48 }, "3,3,3,3" end
    if num == 7 then return { 0, 12, 20, 28 }, "3,2,2" end
    if num == 8 then return { 0, 12, 24, 32 }, "3,3,2" end
    if num == 10 then return { 0, 12, 24, 32, 40 }, "3,3,2,2" end
    if num == 5 then return { 0, 12, 20 }, "3,2" end
    if num == 11 then return { 0, 12, 24, 36, 44 }, "3,3,3,2" end
  end
  local step = 8
  if denom == 2 then step = 16
  elseif denom == 8 and (num % 3 == 0) then step = 12
  elseif denom >= 16 then step = 8 end
  local out = { 0 }
  local pos = step
  while pos < m_units do
    out[#out + 1] = pos
    pos = pos + step
  end
  out[#out + 1] = m_units
  return out, nil
end

local function next_beat_after(u, beats)
  for i = 1, #beats do
    if beats[i] > u then return beats[i] end
  end
  return beats[#beats]
end

local function emit_rest_span(tokens, a, b, beats, num, denom, rest_prefix)
  if a >= b then return end
  local rp = rest_prefix or "r"
  if denom == 4 and num == 4 then
    if a == 0 and b == 32 then tokens[#tokens + 1] = rp .. "1"; return end
    if a == 0 and b == 16 then tokens[#tokens + 1] = rp .. "2"; return end
    if a == 16 and b == 32 then tokens[#tokens + 1] = rp .. "2"; return end
    if a == 8 and b == 32 then
      tokens[#tokens + 1] = rp .. "4"
      tokens[#tokens + 1] = rp .. "2"
      return
    end
    if a == 0 and b == 24 then
      tokens[#tokens + 1] = rp .. "2"
      tokens[#tokens + 1] = rp .. "4"
      return
    end
  end

  local cur = a
  while cur < b do
    local nb = next_beat_after(cur, beats)
    local seg_end = math.min(b, nb)
    local len = seg_end - cur
    local is_full_beat = false
    for i = 1, #beats - 1 do
      if beats[i] == cur and beats[i + 1] == seg_end then
        is_full_beat = true
        break
      end
    end
    if is_full_beat and DUR_TOKEN[len] then
      tokens[#tokens + 1] = rp .. DUR_TOKEN[len]
    else
      local rem = len
      while rem > 0 do
        for _, d in ipairs(SUB_REST_DURS) do
          if d <= rem then
            tokens[#tokens + 1] = rp .. DUR_TOKEN[d]
            rem = rem - d
            break
          end
        end
      end
    end
    cur = seg_end
  end
end

local function find_measure_idx(measures, qn)
  local n = #measures
  if n == 0 then return nil end
  if qn < measures[1].qn_start then return 1 end
  local lo, hi = 1, n
  while lo <= hi do
    local mid = (lo + hi) // 2
    local m = measures[mid]
    if qn < m.qn_start - 1e-6 then
      hi = mid - 1
    elseif qn >= m.qn_end - 1e-6 then
      lo = mid + 1
    else
      return mid
    end
  end
  return math.min(math.max(lo, 1), n)
end

local function escape_ly_string(s)
  if not s then return "" end
  return (s:gsub("\\", "\\\\"):gsub('"', '\\"'))
end

local function format_drum_chord(pieces_map, ghost_vel)
  local ids = {}
  for id in pairs(pieces_map) do
    ids[#ids + 1] = id
  end
  if ids[#ids] and pieces_map.sn and pieces_map.snp then
    pieces_map.sn = nil
    ids = {}
    for id in pairs(pieces_map) do ids[#ids + 1] = id end
  end
  table.sort(ids, function(a, b)
    return (PIECE_RANK[a] or 99) < (PIECE_RANK[b] or 99)
  end)

  local has_accent = false
  local parts = {}
  for _, id in ipairs(ids) do
    local vel = pieces_map[id]
    local info = M.KIT_PIECES[id]
    if info.accent then has_accent = true end
    local tok = info.ly_token
    if id == "sn" and ghost_vel and vel <= ghost_vel then
      tok = "\\parenthesize " .. tok
    end
    parts[#parts + 1] = tok
  end

  local body
  if #parts == 1 and not parts[1]:find("^\\parenthesize") then
    body = parts[1]
  else
    body = "<" .. table.concat(parts, " ") .. ">"
  end
  return body, has_accent
end

local function emit_drum_voice_measure(events_by_u, m_units, beats, num, denom, ghost_vel)
  local us = {}
  for u in pairs(events_by_u) do us[#us + 1] = u end
  if #us == 0 then
    return "s32*" .. tostring(m_units)
  end
  table.sort(us)

  local tokens = {}
  if us[1] > 0 then
    emit_rest_span(tokens, 0, us[1], beats, num, denom)
  end

  for idx = 1, #us do
    local u = us[idx]
    local next_u = us[idx + 1] or m_units
    local clamp_end = math.min(next_u, next_beat_after(u, beats))
    local span = math.max(1, clamp_end - u)
    local hit_dur = 1
    for _, d in ipairs(DRUM_HIT_DURS) do
      if d <= span then
        hit_dur = d
        break
      end
    end
    local chord_str, has_accent = format_drum_chord(events_by_u[u], ghost_vel)
    local suffix = has_accent and "->" or ""
    tokens[#tokens + 1] = chord_str .. DUR_TOKEN[hit_dur] .. suffix
    local after_hit = u + hit_dur
    if after_hit < next_u then
      emit_rest_span(tokens, after_hit, next_u, beats, num, denom)
    end
  end

  return table.concat(tokens, " ")
end

local function emit_style_alist(style_key)
  local seen = {}
  local lines = {}
  for _, id in ipairs(PIECE_SORT_ORDER) do
    local info = M.KIT_PIECES[id]
    if not seen[info.ly_symbol] then
      seen[info.ly_symbol] = true
      local spec = info[style_key]
      lines[#lines + 1] = string.format("    (%-17s %-15s %-9s %d)", info.ly_symbol, spec[1], spec[2], spec[3])
    end
  end
  return table.concat(lines, "\n")
end

local NOTE_LABELS = { "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B" }

function M.midi_to_note_label(midi)
  local p = math.max(0, math.min(127, math.floor((midi or 0) + 0.5)))
  local oct = math.floor(p / 12) - 1
  return string.format("%s%d (%d)", NOTE_LABELS[(p % 12) + 1], oct, p)
end

function M.detect_articulation_profile(fx_names, is_bass)
  if fx_names then
    for _, fx in ipairs(fx_names) do
      local s = fx:lower()
      if s:find("ample metal ray", 1, true) or s:find("ample bass", 1, true)
        or s:find("amr", 1, true) or s:find("abp", 1, true) or s:find("abj", 1, true) then
        return "ample_bass"
      end
      if s:find("ample metal", 1, true) or s:find("ample guitar", 1, true)
        or s:find("eclipse", 1, true) or s:find("hellrazer", 1, true) or s:find("hellrazr", 1, true)
        or s:find("ame", 1, true) or s:find("amh", 1, true) then
        return is_bass and "ample_bass" or "ample_metal_guitar"
      end
    end
  end
  return "standard"
end

function M.resolve_articulation_config(opts, fx_names, is_bass)
  opts = opts or {}
  local prof = opts.art_profile or "auto"
  if prof == "auto" then
    prof = M.detect_articulation_profile(fx_names, is_bass)
  end

  if prof == "ample_metal_guitar" then
    return {
      profile_id = "ample_metal_guitar",
      low_vel_mode = "palm_mute",
      pm_vel_max = 63,
      dead_vel_max = 0,
      accent_vel_min = 120,
      filter_keyswitches = true,
      ks_max_pitch = 23,
      fx_min_pitch = 96,
      parse_ks_pm = true,
    }
  elseif prof == "ample_bass" then
    return {
      profile_id = "ample_bass",
      low_vel_mode = "palm_mute",
      pm_vel_max = 63,
      dead_vel_max = 0,
      accent_vel_min = 120,
      filter_keyswitches = true,
      ks_max_pitch = 20,
      fx_min_pitch = 88,
      parse_ks_pm = true,
    }
  elseif prof == "custom" then
    return {
      profile_id = "custom",
      low_vel_mode = opts.low_vel_mode or "palm_mute",
      pm_vel_max = tonumber(opts.pm_vel_max) or 63,
      dead_vel_max = tonumber(opts.dead_vel_max) or 0,
      accent_vel_min = tonumber(opts.accent_vel_min) or 116,
      filter_keyswitches = (opts.filter_keyswitches ~= false),
      ks_max_pitch = tonumber(opts.ks_max_pitch) or (is_bass and 20 or 23),
      fx_min_pitch = tonumber(opts.fx_min_pitch) or 96,
      parse_ks_pm = (opts.parse_ks_pm ~= false),
    }
  end

  return {
    profile_id = "standard",
    low_vel_mode = "off",
    pm_vel_max = 63,
    dead_vel_max = 0,
    accent_vel_min = 116,
    filter_keyswitches = false,
    ks_max_pitch = 23,
    fx_min_pitch = 96,
    parse_ks_pm = false,
  }
end

function M.preprocess_fretted_notes(notes, art_cfg)
  if not notes or #notes == 0 then return {} end
  art_cfg = art_cfg or M.resolve_articulation_config({}, nil, false)

  local sorted = {}
  for i, n in ipairs(notes) do sorted[i] = n end
  table.sort(sorted, function(a, b)
    if math.abs((a.qn or 0) - (b.qn or 0)) > 1e-6 then return (a.qn or 0) < (b.qn or 0) end
    return (a.pitch or 60) < (b.pitch or 60)
  end)

  local out = {}
  local ks_pm_active = false
  local ks_max = art_cfg.ks_max_pitch or 23
  local fx_min = art_cfg.fx_min_pitch or 96

  for _, n in ipairs(sorted) do
    local p = math.floor((n.pitch or 60) + 0.5)
    local is_ks = art_cfg.filter_keyswitches and (p <= ks_max)
    local is_fx = art_cfg.filter_keyswitches and (p >= fx_min)

    if is_ks then
      if art_cfg.parse_ks_pm then
        if p == 12 or (ks_max >= 24 and p == 24) then
          ks_pm_active = false
        elseif p == 14 or (ks_max >= 26 and p == 26) then
          ks_pm_active = true
        end
      end
    elseif not is_fx then
      local vel = n.vel or 90
      local is_dead = (art_cfg.dead_vel_max > 0 and vel <= art_cfg.dead_vel_max)
        or (art_cfg.low_vel_mode == "dead_note" and vel <= art_cfg.pm_vel_max)
      local is_pm = (not is_dead) and (
        ks_pm_active or (art_cfg.low_vel_mode == "palm_mute" and vel <= art_cfg.pm_vel_max)
      )
      local is_acc = (not is_dead) and (not is_pm) and (art_cfg.accent_vel_min <= 127 and vel >= art_cfg.accent_vel_min)
      out[#out + 1] = {
        qn = n.qn,
        end_qn = n.end_qn,
        pitch = n.pitch,
        vel = vel,
        chan = n.chan,
        note_name = n.note_name,
        is_pm = is_pm,
        is_dead = is_dead,
        is_accent = is_acc,
      }
    end
  end

  return out
end

function M.filter_non_fretted_notes(notes, opts)
  if not notes or #notes == 0 then return {} end
  opts = opts or {}
  if opts.filter_keyswitches == false then return notes end
  local is_custom = (opts.art_profile == "custom")
  local lo_cut = is_custom and (tonumber(opts.ks_max_pitch) or 20) or 20
  local hi_cut = is_custom and (tonumber(opts.fx_min_pitch) or 109) or 109
  local out = {}
  for _, n in ipairs(notes) do
    local p = math.floor((n.pitch or 60) + 0.5)
    if p > lo_cut and p < hi_cut then
      out[#out + 1] = n
    end
  end
  return out
end

local function generate_voicing_candidates(pitches, open_p, n_str, max_fret)
  local n_p = #pitches
  local cands = {}

  if n_p == 1 then
    local p = pitches[1]
    for s_idx = 1, n_str do
      local fret = p - open_p[s_idx]
      if fret >= 0 and fret <= max_fret then
        local ly_str = n_str - s_idx + 1
        local icost = (fret == 0) and -0.5 or (0.08 * fret + (fret > 15 and (fret - 15) * 0.35 or 0))
        cands[#cands + 1] = {
          map = { [p] = ly_str },
          frets = { [p] = fret },
          anchor = fret,
          avg_str = ly_str,
          all_open = (fret == 0),
          icost = icost,
        }
      end
    end
    return cands
  end

  local function search(idx, min_s, chosen_s, chosen_f, max_span)
    if idx > n_p then
      local min_f, max_f, sum_f, n_fretted = 99, -1, 0, 0
      local open_cnt = 0
      local map, frets = {}, {}
      local str_sum = 0
      local str_gaps = 0
      for k = 1, n_p do
        local p = pitches[k]
        local s_i = chosen_s[k]
        local f = chosen_f[k]
        local ly_str = n_str - s_i + 1
        map[p] = ly_str
        frets[p] = f
        str_sum = str_sum + ly_str
        if k > 1 then
          local gap = (chosen_s[k] - chosen_s[k - 1]) - 1
          if gap > 0 then str_gaps = str_gaps + gap end
        end
        if f == 0 then
          open_cnt = open_cnt + 1
        else
          if f < min_f then min_f = f end
          if f > max_f then max_f = f end
          sum_f = sum_f + f
          n_fretted = n_fretted + 1
        end
      end
      local span = (n_fretted >= 2) and (max_f - min_f) or 0
      local avg_f = (n_fretted > 0) and (sum_f / n_fretted) or 0
      local icost = 0.08 * avg_f
        + 0.75 * span
        + 4.5 * str_gaps
        - 0.45 * open_cnt
        + ((max_f > 15) and (max_f - 15) * 0.35 or 0)
      cands[#cands + 1] = {
        map = map,
        frets = frets,
        anchor = (n_fretted > 0) and ((min_f + max_f) * 0.5) or 0,
        avg_str = str_sum / n_p,
        all_open = (n_fretted == 0),
        icost = icost,
      }
      return
    end

    local p = pitches[idx]
    for s_idx = min_s, n_str - (n_p - idx) do
      local fret = p - open_p[s_idx]
      if fret >= 0 and fret <= max_fret then
        local ok = true
        if fret > 0 then
          for k = 1, idx - 1 do
            local pf = chosen_f[k]
            if pf > 0 then
              local lo = math.min(pf, fret)
              local hi = math.max(pf, fret)
              local lim = (lo >= 7) and (max_span + 1) or max_span
              if (hi - lo) > lim then
                ok = false
                break
              end
            end
          end
        end
        if ok then
          chosen_s[idx] = s_idx
          chosen_f[idx] = fret
          search(idx + 1, s_idx + 1, chosen_s, chosen_f, max_span)
        end
      end
    end
  end

  search(1, 1, {}, {}, 4)
  if #cands == 0 then
    search(1, 1, {}, {}, 7)
  end
  table.sort(cands, function(a, b) return a.icost < b.icost end)
  if #cands > 12 then
    local trimmed = {}
    for i = 1, 12 do trimmed[i] = cands[i] end
    return trimmed
  end
  return cands
end

function M.optimize_tab_fingerings(meas_slices, tuning_pitches, capo)
  local str_maps = {}
  if not tuning_pitches or #tuning_pitches == 0 then return str_maps end
  local n_str = #tuning_pitches
  local cap = tonumber(capo) or 0
  local open_p = {}
  for i = 1, n_str do open_p[i] = tuning_pitches[i] + cap end

  local flat = {}
  for mi = 1, #meas_slices do
    for _, sl in ipairs(meas_slices[mi]) do
      flat[#flat + 1] = sl
    end
  end
  if #flat == 0 then return str_maps end

  -- Expand each voicing into (voicing, hand_pos) states where hand_pos is the index-finger fret
  -- covering a natural 4-fret box [hand_pos, hand_pos + 3] with zero arm movement.
  local all_states = {}
  for i, sl in ipairs(flat) do
    local cands = generate_voicing_candidates(sl.pitches, open_p, n_str, 24)
    local states = {}
    for _, c in ipairs(cands) do
      if c.all_open then
        states[#states + 1] = { cand = c, pos = 0 }
      else
        local min_f, max_f = 99, 0
        for _, f in pairs(c.frets) do
          if f > 0 then
            if f < min_f then min_f = f end
            if f > max_f then max_f = f end
          end
        end
        local lo_pos = math.max(1, max_f - 3)
        local hi_pos = math.min(19, min_f)
        if lo_pos > hi_pos then
          states[#states + 1] = { cand = c, pos = math.max(1, min_f) }
        else
          for pos = lo_pos, hi_pos do
            states[#states + 1] = { cand = c, pos = pos }
          end
        end
      end
    end
    if #states == 0 then
      states[1] = { cand = { map = {}, frets = {}, anchor = 0, avg_str = n_str * 0.5, all_open = true, icost = 0 }, pos = 0 }
    end
    all_states[i] = states
  end

  local dp = {}
  local back = {}
  dp[1] = {}
  back[1] = {}
  for j, st in ipairs(all_states[1]) do
    dp[1][j] = st.cand.icost
    back[1][j] = 0
  end

  for i = 2, #flat do
    local prev_sl = flat[i - 1]
    local prev_states = all_states[i - 1]
    local cur_states = all_states[i]
    dp[i] = {}
    back[i] = {}

    for j, sb in ipairs(cur_states) do
      local cb = sb.cand
      local best_cost = math.huge
      local best_k = 1
      for k, sa in ipairs(prev_states) do
        local ca = sa.cand
        local s_dist = math.abs(cb.avg_str - ca.avg_str)
        local tcost
        if cb.all_open then
          tcost = 0.2 * s_dist
        else
          local pos_shift = (sa.pos == 0) and 0.0 or math.abs(sb.pos - sa.pos)
          local skip_pen = (s_dist > 1.0) and (1.1 * (s_dist - 1.0)) or 0.0
          -- Staying inside the exact same 4-fret box (pos_shift == 0) has ZERO arm shift cost!
          tcost = 2.4 * pos_shift + 0.25 * s_dist + skip_pen
        end
        if prev_sl.tie_pitches then
          for p in pairs(prev_sl.tie_pitches) do
            if ca.map[p] and cb.map[p] and ca.map[p] ~= cb.map[p] then
              tcost = tcost + 50.0
            end
          end
        end
        local total = dp[i - 1][k] + tcost + cb.icost
        if total < best_cost then
          best_cost = total
          best_k = k
        end
      end
      dp[i][j] = best_cost
      back[i][j] = best_k
    end
  end

  local best_last = 1
  local N = #flat
  for j = 2, #all_states[N] do
    if dp[N][j] < dp[N][best_last] then best_last = j end
  end

  local cur = best_last
  for i = N, 1, -1 do
    local chosen = all_states[i][cur]
    if chosen and chosen.cand and chosen.cand.map then
      str_maps[flat[i]] = chosen.cand.map
    end
    cur = back[i][cur]
  end

  return str_maps
end

local TICKS_DUR_TOKEN = {
  [96] = "1",
  [72] = "2.",
  [48] = "2",
  [36] = "4.",
  [24] = "4",
  [18] = "8.",
  [12] = "8",
  [9]  = "16.",
  [6]  = "16",
  [3]  = "32",
}
local TICKS_HIT_DURS = { 96, 72, 48, 36, 24, 18, 12, 9, 6, 3 }
local TRIPLET_DUR_TOKEN = { [24] = "4.", [16] = "4", [8] = "8" }
local TRIPLET_DURS = { 16, 8 }

local function format_pitched_chord(pitches, prefer_flats, tie_pitches, str_map, all_tied)
  if #pitches == 1 then
    local p = pitches[1]
    local s = M.midi_to_ly_pitch(p, prefer_flats)
    local post = ""
    if str_map and str_map[p] then post = "\\" .. tostring(str_map[p]) end
    local has_tie = all_tied or (tie_pitches and tie_pitches[p])
    if has_tie then post = post .. "~" end
    return s, post
  end
  local parts = {}
  for _, p in ipairs(pitches) do
    local s = M.midi_to_ly_pitch(p, prefer_flats)
    if str_map and str_map[p] then s = s .. "\\" .. tostring(str_map[p]) end
    if (not all_tied) and tie_pitches and tie_pitches[p] then
      s = s .. "~"
    end
    parts[#parts + 1] = s
  end
  return "<" .. table.concat(parts, " ") .. ">", all_tied and "~" or ""
end

local function emit_rest_span_ticks(tokens, a, b, beats_u, num, denom)
  if a >= b then return end
  local ua = math.floor(a / 3 + 0.5)
  local ub = math.floor(b / 3 + 0.5)
  if ub > ua then
    emit_rest_span(tokens, ua, ub, beats_u, num, denom)
  end
end

local function emit_pitched_span_ticks(tokens, sl, a, b, beats_t, m_ticks, prefer_flats, str_map, accent_first, dead_note, pm_mark)
  local cur = a
  local is_first = true
  while cur < b do
    local nb = next_beat_after(cur, beats_t)
    local seg_end = math.min(b, nb)
    if cur == 0 and b == m_ticks and TICKS_DUR_TOKEN[b] then
      seg_end = b
    elseif cur == 0 and b == 48 and m_ticks == 96 then
      seg_end = 48
    elseif cur == 48 and b == 96 and m_ticks == 96 then
      seg_end = 96
    end
    local rem = seg_end - cur
    while rem > 0 do
      local chosen = 3
      for _, d in ipairs(TICKS_HIT_DURS) do
        if d <= rem then
          chosen = d
          break
        end
      end
      local is_last_chunk = (cur + chosen >= b)
      local body, outer_tie = format_pitched_chord(
        sl.pitches, prefer_flats, is_last_chunk and sl.tie_pitches or nil, str_map, not is_last_chunk
      )
      local prefix = (dead_note and is_first) and "\\deadNote " or ""
      local accent = (accent_first and is_first) and "->" or ""
      local pm_suffix = ""
      if is_first and pm_mark then
        if pm_mark == "single" then
          pm_suffix = '^\\markup { \\bold \\fontsize #-2 "P.M." }'
        elseif pm_mark == "start" then
          pm_suffix = "\\startTextSpan"
        elseif pm_mark == "stop" then
          pm_suffix = "\\stopTextSpan"
        end
      end
      tokens[#tokens + 1] = prefix .. body .. TICKS_DUR_TOKEN[chosen] .. accent .. pm_suffix .. outer_tie
      cur = cur + chosen
      rem = rem - chosen
      is_first = false
    end
  end
end

local function emit_triplet_beat_tokens(tokens, b0, b1, beat_slices, prefer_flats, str_maps, pm_marks, allow_dead, allow_accents)
  if #beat_slices == 0 then
    tokens[#tokens + 1] = "r4"
    return
  end
  local inner = {}
  local cur = b0
  local function emit_trip_rest(ra, rb)
    local rem = rb - ra
    while rem >= 8 do
      if rem >= 16 and ra == b0 then
        inner[#inner + 1] = "r4"
        rem = rem - 16
        ra = ra + 16
      else
        inner[#inner + 1] = "r8"
        rem = rem - 8
        ra = ra + 8
      end
    end
  end

  for _, sl in ipairs(beat_slices) do
    if sl.a > cur then
      emit_trip_rest(cur, sl.a)
    end
    local span = sl.b - sl.a
    local is_dead = allow_dead and sl.is_onset and (sl.is_dead == true)
    local is_acc = allow_accents and sl.is_onset and (
      (sl.is_accent ~= nil and sl.is_accent) or (sl.is_accent == nil and sl.max_vel >= 116)
    )
    local pm_mark = pm_marks and pm_marks[sl] or nil
    local smap = str_maps and str_maps[sl] or nil

    local rem = span
    local is_first = true
    while rem >= 8 do
      local chosen = (rem == 24) and 24 or ((rem >= 16) and 16 or 8)
      local is_last_chunk = (rem - chosen < 8)
      local body, outer_tie = format_pitched_chord(
        sl.pitches, prefer_flats, is_last_chunk and sl.tie_pitches or nil, smap, not is_last_chunk
      )
      local prefix = (is_dead and is_first) and "\\deadNote " or ""
      local accent = (is_acc and is_first) and "->" or ""
      local pm_suffix = ""
      if is_first and pm_mark then
        if pm_mark == "single" then
          pm_suffix = '^\\markup { \\bold \\fontsize #-2 "P.M." }'
        elseif pm_mark == "start" then
          pm_suffix = "\\startTextSpan"
        elseif pm_mark == "stop" then
          pm_suffix = "\\stopTextSpan"
        end
      end
      inner[#inner + 1] = prefix .. body .. TRIPLET_DUR_TOKEN[chosen] .. accent .. pm_suffix .. outer_tie
      rem = rem - chosen
      is_first = false
    end
    cur = sl.b
  end
  if cur < b1 then
    emit_trip_rest(cur, b1)
  end
  tokens[#tokens + 1] = "\\tuplet 3/2 { " .. table.concat(inner, " ") .. " }"
end

local function quantize_pitched_stream(m_specs, notes, grid_div, opts)
  opts = opts or {}
  local n_meas = #m_specs
  local m_offsets = {}
  local m_ticks_list = {}
  local beats_t_list = {}
  local total_ticks = 0
  for i = 1, n_meas do
    m_offsets[i] = total_ticks
    local mt = m_specs[i].m_units * 3
    m_ticks_list[i] = mt
    local bt = {}
    for k, b in ipairs(m_specs[i].beats) do bt[k] = b * 3 end
    beats_t_list[i] = bt
    total_ticks = total_ticks + mt
  end

  local step_s = (grid_div == 32) and 3 or 6
  local detect_triplets = (opts.detect_triplets ~= false)
  local beat_is_triplet = {}
  for mi = 1, n_meas do beat_is_triplet[mi] = {} end

  -- Pass 1: Collect raw fractional tick onsets per beat and choose straight vs triplet grid
  local beat_onsets = {}
  for _, n in ipairs(notes or {}) do
    local mi = find_measure_idx(opts.measures, n.qn)
    if mi then
      local ms = m_specs[mi]
      local qn_len = ms.spec.qn_end - ms.spec.qn_start
      local raw_t = (qn_len > 1e-6) and (((n.qn - ms.spec.qn_start) / qn_len) * m_ticks_list[mi]) or 0
      if detect_triplets then
        local bt = beats_t_list[mi]
        for bi = 1, #bt - 1 do
          local b0, b1 = bt[bi], bt[bi + 1]
          if (b1 - b0) == 24 and raw_t >= b0 - 1.5 and raw_t < b1 - 1.5 then
            local key = mi * 64 + bi
            local arr = beat_onsets[key]
            if not arr then arr = {}; beat_onsets[key] = arr end
            arr[#arr + 1] = math.max(0, math.min(24, raw_t - b0))
            break
          end
        end
      end
    end
  end

  if detect_triplets then
    for key, arr in pairs(beat_onsets) do
      local mi = math.floor(key / 64)
      local bi = key % 64
      local err_s, err_t, trip_hits = 0, 0, 0
      for _, rel in ipairs(arr) do
        local qs = math.floor(rel / step_s + 0.5) * step_s
        local qt = math.floor(rel / 8 + 0.5) * 8
        err_s = err_s + math.abs(rel - qs)
        err_t = err_t + math.abs(rel - qt)
        if qt == 8 or qt == 16 then trip_hits = trip_hits + 1 end
      end
      if trip_hits >= 1 and (err_t + 0.85) < err_s then
        beat_is_triplet[mi][bi] = true
      end
    end
  end

  local function snap_tick(mi, raw_t)
    local bt = beats_t_list[mi]
    local mt = m_ticks_list[mi]
    local clamped = math.max(0, math.min(mt, raw_t))
    for bi = 1, #bt - 1 do
      local b0, b1 = bt[bi], bt[bi + 1]
      if clamped >= b0 and clamped <= b1 then
        local st = beat_is_triplet[mi][bi] and 8 or ((m_specs[mi].m_units % 2 ~= 0) and 3 or step_s)
        local rel = clamped - b0
        local q = math.floor(rel / st + 0.5) * st
        return b0 + math.min(b1 - b0, q), st
      end
    end
    local q = math.floor(clamped / step_s + 0.5) * step_s
    return math.min(mt, q), step_s
  end

  -- Pass 2: Snap every note start & end to its beat's grid (straight or triplet)
  local snapped = {}
  local bound_set = {}
  for mi = 1, n_meas do
    bound_set[m_offsets[mi]] = true
    bound_set[m_offsets[mi] + m_ticks_list[mi]] = true
    local bt = beats_t_list[mi]
    local has_trip = false
    for bi = 1, #bt - 1 do
      if beat_is_triplet[mi][bi] then has_trip = true; break end
    end
    if has_trip then
      for bi = 1, #bt do
        bound_set[m_offsets[mi] + bt[bi]] = true
      end
    end
  end

  for _, n in ipairs(notes or {}) do
    local mi = find_measure_idx(opts.measures, n.qn)
    if mi then
      local ms = m_specs[mi]
      local qn_len = ms.spec.qn_end - ms.spec.qn_start
      local raw_t = (qn_len > 1e-6) and (((n.qn - ms.spec.qn_start) / qn_len) * m_ticks_list[mi]) or 0
      local st_local, st_step = snap_tick(mi, raw_t)
      local start_g = m_offsets[mi] + st_local
      if start_g >= total_ticks then
        start_g = math.max(0, total_ticks - st_step)
      end

      local end_qn = (n.end_qn and n.end_qn > n.qn) and n.end_qn or (n.qn + 0.25)
      local end_mi = find_measure_idx(opts.measures, end_qn) or mi
      local ems = m_specs[end_mi]
      local eqlen = ems.spec.qn_end - ems.spec.qn_start
      local eraw = (eqlen > 1e-6) and (((end_qn - ems.spec.qn_start) / eqlen) * m_ticks_list[end_mi]) or m_ticks_list[end_mi]
      local et_local = snap_tick(end_mi, eraw)
      local end_g = math.min(total_ticks, m_offsets[end_mi] + et_local)
      if end_g <= start_g then
        end_g = math.min(total_ticks, start_g + st_step)
      end

      local p = math.floor((n.pitch or 60) + 0.5)
      if opts.min_pitch and p < opts.min_pitch then
        while p < opts.min_pitch do p = p + 12 end
      end

      snapped[#snapped + 1] = {
        start_g = start_g,
        end_g = end_g,
        pitch = p,
        vel = n.vel or 90,
        qn = n.qn,
        is_pm = n.is_pm,
        is_dead = n.is_dead,
        is_accent = n.is_accent,
      }
      bound_set[start_g] = true
      bound_set[end_g] = true
    end
  end

  local bounds = {}
  for t in pairs(bound_set) do bounds[#bounds + 1] = t end
  table.sort(bounds)

  local meas_slices = {}
  for i = 1, n_meas do meas_slices[i] = {} end
  meas_slices.triplet_beats = beat_is_triplet
  meas_slices.beats_t_list = beats_t_list
  meas_slices.m_ticks_list = m_ticks_list

  local onset_events = {}
  local cur_mi = 1
  for bi = 1, #bounds - 1 do
    local t0, t1 = bounds[bi], bounds[bi + 1]
    if t1 > t0 then
      while cur_mi < n_meas and t0 >= m_offsets[cur_mi] + m_ticks_list[cur_mi] do
        cur_mi = cur_mi + 1
      end
      local ms_start = m_offsets[cur_mi]
      local pitches_map = {}
      local tie_pitches = {}
      local any_onset = false
      local max_vel = 0
      local is_pm, is_dead, is_acc = false, false, false
      local onset_qn = nil

      for _, n in ipairs(snapped) do
        if n.start_g <= t0 and n.end_g >= t1 then
          pitches_map[n.pitch] = true
          if n.end_g > t1 then
            tie_pitches[n.pitch] = true
          end
          if n.start_g == t0 then
            any_onset = true
            onset_qn = onset_qn or n.qn
            if n.vel > max_vel then max_vel = n.vel end
            if n.is_pm then is_pm = true end
            if n.is_dead then is_dead = true end
            if n.is_accent then is_acc = true end
          elseif n.vel > max_vel then
            max_vel = n.vel
          end
        end
      end

      local plist = {}
      for p in pairs(pitches_map) do plist[#plist + 1] = p end
      if #plist > 0 then
        table.sort(plist)
        local sl = {
          a = t0 - ms_start,
          b = t1 - ms_start,
          pitches = plist,
          tie_pitches = tie_pitches,
          max_vel = max_vel,
          is_onset = any_onset,
          qn = onset_qn or m_specs[cur_mi].spec.qn_start,
          is_pm = is_pm,
          is_dead = is_dead,
          is_accent = is_acc,
        }
        meas_slices[cur_mi][#meas_slices[cur_mi] + 1] = sl
        if any_onset then
          onset_events[#onset_events + 1] = sl
        end
      end
    end
  end

  return meas_slices, onset_events
end

local function compute_pm_marks(meas_slices)
  local marks = {}
  local run = {}
  local has_span = false

  local function flush_run()
    if #run == 1 then
      marks[run[1]] = "single"
    elseif #run >= 2 then
      marks[run[1]] = "start"
      marks[run[#run]] = "stop"
      has_span = true
    end
    run = {}
  end

  for mi = 1, #meas_slices do
    local slices = meas_slices[mi]
    if #slices == 0 then
      flush_run()
    else
      for _, sl in ipairs(slices) do
        if sl.is_onset then
          if sl.is_pm then
            run[#run + 1] = sl
          else
            flush_run()
          end
        end
      end
    end
  end
  flush_run()
  return marks, has_span
end

local PM_LAYOUT_CTX = [[
  \context {
    \Voice
    \override TextSpanner.style = #'dashed-line
    \override TextSpanner.font-shape = #'upright
    \override TextSpanner.dash-period = #0.8
    \override TextSpanner.dash-fraction = #0.5
    \override TextSpanner.bound-details.left.text = \markup { \bold \fontsize #-2 "P.M. " }
    \override TextSpanner.bound-details.left.stencil-align-dir-y = #CENTER
    \override TextSpanner.bound-details.right.text = \markup { \draw-line #'(0 . -0.8) }
    \override TextSpanner.bound-details.right.padding = #-0.2
    \override TextSpanner.bound-details.right.attach-dir = #RIGHT
  }
]]

local function emit_pitched_measures(m_specs, meas_slices, opts)
  local allow_dead = opts.allow_dead_notes
  local allow_accents = opts.allow_accents
  local emit_pm = opts.emit_palm_mute
  local str_maps = opts.str_maps
  local key_map = opts.key_map
  local fallback_key = opts.key_ly and { id = opts.key_ly, ly = opts.key_ly, flats = opts.prefer_flats } or nil
  local pm_marks, has_pm_span = nil, false
  if emit_pm then
    pm_marks, has_pm_span = compute_pm_marks(meas_slices)
  end

  local lines = {}
  local cur_num, cur_denom, cur_tempo, cur_key_id = nil, nil, nil, nil
  local active_bars = 0
  local triplet_beats = meas_slices.triplet_beats or {}

  local function key_for_bar(mi)
    if key_map and key_map[mi] then return key_map[mi] end
    if key_map and key_map[1] then return key_map[1] end
    return fallback_key
  end

  local function directives(ms, mi)
    local dirs = {}
    local k_info = key_for_bar(mi)
    if k_info and k_info.id ~= cur_key_id then
      dirs[#dirs + 1] = "\\key " .. k_info.ly
      cur_key_id = k_info.id
    end
    if ms.spec.num ~= cur_num or ms.spec.denom ~= cur_denom then
      if ms.beat_struct then
        dirs[#dirs + 1] = string.format("\\time %s %d/%d", ms.beat_struct, ms.spec.num, ms.spec.denom)
      else
        dirs[#dirs + 1] = string.format("\\time %d/%d", ms.spec.num, ms.spec.denom)
      end
      cur_num, cur_denom = ms.spec.num, ms.spec.denom
    end
    if opts.emit_tempo then
      local bpm = math.floor((ms.spec.tempo or 120) + 0.5)
      if not cur_tempo or math.abs((ms.spec.tempo or 120) - cur_tempo) >= 0.5 then
        dirs[#dirs + 1] = string.format("\\tempo 4 = %d", bpm)
        cur_tempo = ms.spec.tempo or 120
      end
    end
    if #dirs > 0 then return table.concat(dirs, " ") .. " " end
    return ""
  end

  local n_meas = #m_specs
  local i = 1
  while i <= n_meas do
    local ms = m_specs[i]
    local slices = meas_slices[i]
    local k_info = key_for_bar(i)
    local bar_flats = k_info and k_info.flats or opts.prefer_flats

    if #slices == 0 and opts.compress_rests and opts.can_compress_bar and opts.can_compress_bar[i] then
      local run_num, run_denom = ms.spec.num, ms.spec.denom
      local run_tempo = ms.spec.tempo or 120
      local run_key = k_info and k_info.id or ""
      local run_units = ms.m_units
      local run_len = 1
      while (i + run_len) <= n_meas do
        local nxt = m_specs[i + run_len]
        local nxt_k = key_for_bar(i + run_len)
        if #meas_slices[i + run_len] > 0 or not opts.can_compress_bar[i + run_len] then break end
        if nxt.spec.num ~= run_num or nxt.spec.denom ~= run_denom then break end
        if (nxt_k and nxt_k.id or "") ~= run_key then break end
        if math.abs((nxt.spec.tempo or 120) - run_tempo) >= 0.5 then break end
        run_len = run_len + 1
      end
      local prefix = directives(ms, i)
      local mult = (run_len > 1) and ("*" .. tostring(run_len)) or ""
      lines[#lines + 1] = string.format("%sR32*%d%s |", prefix, run_units, mult)
      active_bars = active_bars + 1
      i = i + run_len
    else
      local prefix = directives(ms, i)
      if #slices == 0 then
        lines[#lines + 1] = string.format("%sR32*%d |", prefix, ms.m_units)
      else
        local tokens = {}
        local m_ticks = ms.m_units * 3
        local beats_t = {}
        for k, b in ipairs(ms.beats) do beats_t[k] = b * 3 end
        local tb = triplet_beats[i] or {}
        local has_any_trip = false
        for _ in pairs(tb) do has_any_trip = true; break end

        if not has_any_trip then
          local cursor = 0
          for _, sl in ipairs(slices) do
            if sl.a > cursor then
              emit_rest_span_ticks(tokens, cursor, sl.a, ms.beats, ms.spec.num, ms.spec.denom)
            end
            local is_dead = allow_dead and sl.is_onset and (sl.is_dead == true)
            local is_acc = allow_accents and sl.is_onset and (
              (sl.is_accent ~= nil and sl.is_accent) or (sl.is_accent == nil and sl.max_vel >= 116)
            )
            local pm_mark = (emit_pm and pm_marks) and pm_marks[sl] or nil
            local smap = str_maps and str_maps[sl] or nil
            emit_pitched_span_ticks(tokens, sl, sl.a, sl.b, beats_t, m_ticks, bar_flats, smap, is_acc, is_dead, pm_mark)
            cursor = sl.b
          end
          if cursor < m_ticks then
            emit_rest_span_ticks(tokens, cursor, m_ticks, ms.beats, ms.spec.num, ms.spec.denom)
          end
        else
          local sl_idx = 1
          for bi = 1, #beats_t - 1 do
            local b0, b1 = beats_t[bi], beats_t[bi + 1]
            local beat_sls = {}
            while sl_idx <= #slices and slices[sl_idx].a < b1 do
              beat_sls[#beat_sls + 1] = slices[sl_idx]
              sl_idx = sl_idx + 1
            end
            if tb[bi] then
              emit_triplet_beat_tokens(tokens, b0, b1, beat_sls, bar_flats, str_maps, pm_marks, allow_dead, allow_accents)
            else
              local cursor = b0
              for _, sl in ipairs(beat_sls) do
                if sl.a > cursor then
                  emit_rest_span_ticks(tokens, cursor, sl.a, ms.beats, ms.spec.num, ms.spec.denom)
                end
                local is_dead = allow_dead and sl.is_onset and (sl.is_dead == true)
                local is_acc = allow_accents and sl.is_onset and (
                  (sl.is_accent ~= nil and sl.is_accent) or (sl.is_accent == nil and sl.max_vel >= 116)
                )
                local pm_mark = (emit_pm and pm_marks) and pm_marks[sl] or nil
                local smap = str_maps and str_maps[sl] or nil
                emit_pitched_span_ticks(tokens, sl, sl.a, sl.b, beats_t, m_ticks, bar_flats, smap, is_acc, is_dead, pm_mark)
                cursor = sl.b
              end
              if cursor < b1 then
                emit_rest_span_ticks(tokens, cursor, b1, ms.beats, ms.spec.num, ms.spec.denom)
              end
            end
          end
        end
        lines[#lines + 1] = prefix .. table.concat(tokens, " ") .. " |"
      end
      active_bars = active_bars + 1
      i = i + 1
    end
  end

  return table.concat(lines, "\n      "), active_bars, has_pm_span
end

local function build_chord_track_ly(m_specs, all_notes, can_compress_bar, opts)
  local prefer_flats = opts.prefer_flats
  local lines = {}
  local n_meas = #m_specs
  local i = 1

  while i <= n_meas do
    local ms = m_specs[i]
    if opts.compress_rests and can_compress_bar and can_compress_bar[i] then
      local run_num, run_denom = ms.spec.num, ms.spec.denom
      local run_tempo = ms.spec.tempo or 120
      local run_units = ms.m_units
      local run_len = 1
      while (i + run_len) <= n_meas do
        local nxt = m_specs[i + run_len]
        if not can_compress_bar[i + run_len] then break end
        if nxt.spec.num ~= run_num or nxt.spec.denom ~= run_denom then break end
        if math.abs((nxt.spec.tempo or 120) - run_tempo) >= 0.5 then break end
        run_len = run_len + 1
      end
      local mult = (run_len > 1) and ("*" .. tostring(run_len)) or ""
      lines[#lines + 1] = string.format("s32*%d%s |", run_units, mult)
      i = i + run_len
    else
      local tokens = {}
      local beats = ms.beats
      local qn_s = ms.spec.qn_start
      local qn_len = ms.spec.qn_end - qn_s
      local segs = {}
      if #beats >= 4 and ms.m_units == 32 then
        segs = { { 0, 16 }, { 16, 32 } }
      else
        segs = { { 0, ms.m_units } }
      end
      for _, seg in ipairs(segs) do
        local a, b = seg[1], seg[2]
        local seg_qn_a = qn_s + (a / ms.m_units) * qn_len
        local seg_qn_b = qn_s + (b / ms.m_units) * qn_len
        local pitches = {}
        for _, n in ipairs(all_notes) do
          local ne = (n.end_qn and n.end_qn > n.qn) and n.end_qn or (n.qn + 0.25)
          if n.qn < seg_qn_b - 1e-4 and ne > seg_qn_a + 1e-4 then
            pitches[#pitches + 1] = n.pitch
          end
        end
        local chord = M.detect_chord_from_pitches(pitches, prefer_flats)
        local dur_len = b - a
        local dur_tok = DUR_TOKEN[dur_len] or ("32*" .. tostring(dur_len))
        if chord then
          local root, rest = chord:match("^([a-g][ei]?s?)(.*)$")
          tokens[#tokens + 1] = (root or chord) .. dur_tok .. (rest or "")
        else
          tokens[#tokens + 1] = "s" .. dur_tok
        end
      end
      lines[#lines + 1] = table.concat(tokens, " ") .. " |"
      i = i + 1
    end
  end

  return table.concat(lines, "\n      ")
end

local function build_lyrics_ly(events, lyrics)
  if not lyrics or #lyrics == 0 or not events or #events == 0 then
    return nil
  end
  local sorted_lyr = {}
  for _, l in ipairs(lyrics) do
    if l.text and l.text:match("%S") then
      sorted_lyr[#sorted_lyr + 1] = { qn = l.qn or 0, text = l.text }
    end
  end
  if #sorted_lyr == 0 then return nil end
  table.sort(sorted_lyr, function(a, b) return a.qn < b.qn end)

  local out = {}
  local l_idx = 1
  for _, ev in ipairs(events) do
    local matched = nil
    while l_idx <= #sorted_lyr and sorted_lyr[l_idx].qn < ev.qn - 0.35 do
      l_idx = l_idx + 1
    end
    if l_idx <= #sorted_lyr and math.abs(sorted_lyr[l_idx].qn - ev.qn) <= 0.35 then
      matched = sorted_lyr[l_idx].text
      l_idx = l_idx + 1
    end
    if matched then
      local trimmed = matched:match("^%s*(.-)%s*$")
      local has_hyphen = trimmed:sub(-1) == "-"
      if has_hyphen then
        trimmed = trimmed:sub(1, -2):match("^%s*(.-)%s*$")
      end
      if trimmed == "" then
        out[#out + 1] = "_"
      else
        out[#out + 1] = '"' .. escape_ly_string(trimmed) .. '"'
        if has_hyphen then
          out[#out + 1] = "--"
        end
      end
    else
      out[#out + 1] = "_"
    end
  end

  return table.concat(out, " ")
end

local function format_string_tuning(pitches, capo, prefer_flats)
  local shifted = {}
  local cap = tonumber(capo) or 0
  for _, p in ipairs(pitches) do
    shifted[#shifted + 1] = M.midi_to_ly_pitch(p + cap, prefer_flats)
  end
  return "\\stringTuning <" .. table.concat(shifted, " ") .. ">"
end

local function detect_vocal_clef(notes, clef_opt)
  if clef_opt and clef_opt ~= "auto" then return clef_opt end
  if not notes or #notes == 0 then return "treble" end
  local ps = {}
  for _, n in ipairs(notes) do ps[#ps + 1] = n.pitch or 60 end
  table.sort(ps)
  local med = ps[math.ceil(#ps * 0.5)] or 60
  if med < 48 then return "bass" end
  if med < 57 then return "treble_8" end
  return "treble"
end

local function shorten_name(name)
  local s = (name or "Part"):match("^%s*(.-)%s*$")
  if #s <= 8 then return s end
  return s:sub(1, 7) .. "."
end

function M.compute_safe_layout(measures, active_bar_count, opts)
  local staff_size = opts.staff_size or 18
  local dpi = opts.dpi or 175
  local paper_w = opts.paper_width_mm or 210
  local layout_mode = opts.layout_mode or "wrapped"
  local has_header = opts.for_pdf_export or opts.show_header
  local staff_mult = math.max(1.0, opts.staff_count or 1.0)
  local paginated = false

  if not opts.for_pdf_export then
    if layout_mode == "ribbon" then
      local bars = math.max(1, active_bar_count)
      paper_w = math.max(180, bars * 50)
      local est_px_w = (paper_w / 25.4) * dpi
      if est_px_w > 7600 then
        dpi = math.max(72, math.floor(7600 * 25.4 / paper_w))
      end
    else
      local bars_per_sys = (staff_mult >= 2.5) and 2.5 or 3.0
      local est_systems = math.max(1, math.ceil(active_bar_count / bars_per_sys))
      local ss_mm = (staff_size / 4.0) * (25.4 / 72.27)
      local est_h_mm = (has_header and 28 or 12) + est_systems * ((11.5 * staff_mult + 6.5) * ss_mm)
      local est_px_h = (est_h_mm / 25.4) * dpi
      if active_bar_count > 24 or est_px_h > 3600 then
        paginated = true
        dpi = math.min(dpi, 170)
      end
    end
  end

  return {
    staff_size = staff_size,
    dpi = dpi,
    paper_width_mm = paper_w,
    paginated = paginated,
    top_margin_mm = has_header and 12 or 4,
    bottom_margin_mm = has_header and 12 or 4,
    left_margin_mm = has_header and 12 or 6,
    right_margin_mm = has_header and 12 or 6,
  }
end

local function normalize_parts(parts_or_notes, opts)
  if not parts_or_notes or #parts_or_notes == 0 then
    return { { id = "part_1", name = opts.subtitle or "Part 1", notes = {}, lyrics = {}, fx_names = opts.fx_names or {} } }
  end
  if parts_or_notes[1].pitch ~= nil or parts_or_notes[1].qn ~= nil then
    return { { id = "part_1", name = opts.subtitle or "Part 1", notes = parts_or_notes, lyrics = opts.lyrics or {}, fx_names = opts.fx_names or {} } }
  end
  return parts_or_notes
end

local function build_sync_blocks(emit_sync)
  if not emit_sync then return "", "", "" end
  local sync_scheme = [[
#(define (emit-col-sync grob)
  (let* ((sys (ly:grob-system grob))
         (when (ly:grob-property grob 'when #f)))
    (if (and sys (ly:moment? when))
        (let* ((num (ly:moment-main-numerator when))
               (den (ly:moment-main-denominator when))
               (x (ly:grob-relative-coordinate grob sys X))
               (nonmus (if (eq? #t (ly:grob-property grob 'non-musical)) 1 0)))
          (ly:message "SYNC_X\t~a\t~a\t~a\t~a\t~a"
                      (object-address sys) num den x nonmus)))))
]]
  local paper_sync = [[
  oddHeaderMarkup = ##f
  evenHeaderMarkup = ##f
  oddFooterMarkup = ##f
  evenFooterMarkup = ##f
  page-post-process =
  #(lambda (layout pages)
     (let ((idx 0) (pidx 0))
       (for-each
         (lambda (page)
           (set! pidx (+ pidx 1))
           (let ((lines (ly:prob-property page 'lines '()))
                 (confs (ly:prob-property page 'configuration '())))
             (for-each
               (lambda (line conf)
                 (let ((sys (ly:prob-property line 'system-grob #f)))
                   (if (ly:grob? sys)
                       (let* ((xoff (ly:prob-property line 'x-offset 0.0))
                              (yext (ly:grob-extent sys sys Y)))
                         (set! idx (+ idx 1))
                         (ly:message "SYNC_SYS\t~a\t~a\t~a\t~a\t~a\t~a\t~a"
                                     pidx idx (object-address sys) xoff conf (car yext) (cdr yext))))))
               lines confs)))
         pages)))
]]
  local layout_sync = [[
    \override PaperColumn.after-line-breaking = #emit-col-sync
    \override NonMusicalPaperColumn.after-line-breaking = #emit-col-sync
]]
  return sync_scheme, paper_sync, layout_sync
end

local function wrap_lilypond_document(body_ly, geom, extra_preamble, extra_layout_ctx, opts)
  local emit_sync = (not opts.for_pdf_export) and (opts.emit_sync ~= false)
  local sync_scheme, paper_sync, layout_sync = build_sync_blocks(emit_sync)

  local page_breaking_str
  local paper_size_str
  if opts.for_pdf_export then
    paper_size_str = "  #(set-paper-size \"a4\")\n"
    page_breaking_str = ""
  elseif (opts.layout_mode or "wrapped") == "ribbon" then
    paper_size_str = string.format("  paper-width = %d\\mm\n", geom.paper_width_mm)
    page_breaking_str = "  page-breaking = #ly:one-line-auto-height-breaking\n"
  elseif geom.paginated then
    paper_size_str = "  #(set-paper-size \"a4\")\n"
    page_breaking_str = ""
  else
    paper_size_str = string.format("  paper-width = %d\\mm\n", geom.paper_width_mm)
    page_breaking_str = "  page-breaking = #ly:one-page-breaking\n"
  end

  local header_block = ""
  if opts.for_pdf_export or opts.show_header then
    header_block = string.format([[
\header {
  title = "%s"
  subtitle = "%s"
  tagline = ##f
}
]], escape_ly_string(opts.title or "Score"), escape_ly_string(opts.subtitle or ""))
  end

  local indent_mm = opts.indent_mm or 0
  local short_indent_mm = opts.short_indent_mm or 0
  local sys_spacing_str = (opts.for_pdf_export or geom.paginated) and "" or
    "  system-system-spacing = #'((basic-distance . 12) (minimum-distance . 8) (padding . 3.0) (stretchability . 6))\n"

  return string.format([[
\version "2.24.4"
#(set-global-staff-size %d)
%s
%s%s\paper {
%s  top-margin = %d\mm
  bottom-margin = %d\mm
  left-margin = %d\mm
  right-margin = %d\mm
  indent = %d\mm
  short-indent = %d\mm
  tagline = ##f
  print-page-number = %s
  ragged-last-bottom = ##t
%s%s%s}

\layout {
  \context {
    \Score
    \compressEmptyMeasures
    currentBarNumber = #%d
    barNumberVisibility = #all-bar-numbers-visible
    \override BarNumber.break-visibility = ##(#f #t #t)
    \override BarNumber.self-alignment-X = #RIGHT
    \override BarNumber.padding = #2.0
    \override BarNumber.font-size = #-1.5
    \override MetronomeMark.font-size = #-1
%s  }
%s}

\score {
%s
  \layout { }
}
]],
    geom.staff_size,
    extra_preamble or "",
    sync_scheme,
    header_block,
    paper_size_str,
    geom.top_margin_mm,
    geom.bottom_margin_mm,
    geom.left_margin_mm,
    geom.right_margin_mm,
    indent_mm,
    short_indent_mm,
    opts.for_pdf_export and "##t" or "##f",
    sys_spacing_str,
    page_breaking_str,
    paper_sync,
    opts.first_bar_num or 1,
    layout_sync,
    extra_layout_ctx or "",
    body_ly
  )
end

local function build_drums_lilypond(measures, part, opts)
  local notes = part.notes or {}
  local map_id = opts.map_id or "auto"
  local style_key = (opts.style == "weinberg" or opts.drum_style == "weinberg") and "weinberg" or "compact"
  local voice_mode = opts.voice_mode or "hands_feet"
  local grid_div = (opts.grid_div == 32) and 32 or 16
  local ghost_vel = opts.ghost_vel or 45
  local compress_rests = (opts.compress_rests ~= false)
  local fallback = M.detect_fallback_preset(notes, part.fx_names or opts.fx_names)

  local n_meas = #measures
  local m_data = {}
  for i = 1, n_meas do
    local m = measures[i]
    local m_units = math.max(1, math.floor((m.qn_end - m.qn_start) * 8.0 + 0.5))
    local beats, beat_struct = beat_boundaries(m.num, m.denom, m_units)
    m_data[i] = {
      spec = m,
      m_units = m_units,
      beats = beats,
      beat_struct = beat_struct,
      v1 = {},
      v2 = {},
      has_hits = false,
    }
  end

  for _, note in ipairs(notes) do
    local piece_id = M.resolve_piece(note, map_id, fallback)
    if piece_id and M.KIT_PIECES[piece_id] then
      local mi = find_measure_idx(measures, note.qn)
      if mi then
        local md = m_data[mi]
        local step = (grid_div == 32 or (md.m_units % 2 ~= 0)) and 1 or 2
        local qn_len = md.spec.qn_end - md.spec.qn_start
        local raw_u = (qn_len > 1e-6) and (((note.qn - md.spec.qn_start) / qn_len) * md.m_units) or 0
        local u = math.floor(raw_u / step + 0.5) * step
        if u < 0 then u = 0 end
        if u >= md.m_units then
          if mi < n_meas then
            mi = mi + 1
            md = m_data[mi]
            u = 0
          else
            u = md.m_units - step
          end
        end
        local target_v = is_voice_two(piece_id, voice_mode) and md.v2 or md.v1
        local bucket = target_v[u]
        if not bucket then
          bucket = {}
          target_v[u] = bucket
        end
        local vel = note.vel or 90
        if not bucket[piece_id] or vel > bucket[piece_id] then
          bucket[piece_id] = vel
        end
        md.has_hits = true
      end
    end
  end

  local v1_lines, v2_lines = {}, {}
  local cur_num, cur_denom, cur_tempo = nil, nil, nil
  local active_bar_count = 0

  local function header_directives(spec, beat_struct)
    local dirs = {}
    if spec.num ~= cur_num or spec.denom ~= cur_denom then
      if beat_struct then
        dirs[#dirs + 1] = string.format("\\time %s %d/%d", beat_struct, spec.num, spec.denom)
      else
        dirs[#dirs + 1] = string.format("\\time %d/%d", spec.num, spec.denom)
      end
      cur_num, cur_denom = spec.num, spec.denom
    end
    local bpm = math.floor((spec.tempo or 120) + 0.5)
    if not cur_tempo or math.abs((spec.tempo or 120) - cur_tempo) >= 0.5 then
      dirs[#dirs + 1] = string.format("\\tempo 4 = %d", bpm)
      cur_tempo = spec.tempo or 120
    end
    if #dirs > 0 then return table.concat(dirs, " ") .. " " end
    return ""
  end

  local idx = 1
  while idx <= n_meas do
    local md = m_data[idx]
    if not md.has_hits and compress_rests then
      local run_num, run_denom = md.spec.num, md.spec.denom
      local run_tempo = md.spec.tempo or 120
      local run_units = md.m_units
      local run_len = 1
      while (idx + run_len) <= n_meas do
        local nxt = m_data[idx + run_len]
        if nxt.has_hits then break end
        if nxt.spec.num ~= run_num or nxt.spec.denom ~= run_denom then break end
        if math.abs((nxt.spec.tempo or 120) - run_tempo) >= 0.5 then break end
        run_len = run_len + 1
      end
      local prefix = header_directives(md.spec, md.beat_struct)
      local mult = (run_len > 1) and ("*" .. tostring(run_len)) or ""
      v1_lines[#v1_lines + 1] = string.format("%s\\oneVoice R32*%d%s \\voiceOne |", prefix, run_units, mult)
      v2_lines[#v2_lines + 1] = string.format("s32*%d%s |", run_units, mult)
      active_bar_count = active_bar_count + 1
      idx = idx + run_len
    else
      local prefix = header_directives(md.spec, md.beat_struct)
      if not md.has_hits then
        v1_lines[#v1_lines + 1] = string.format("%s\\oneVoice R32*%d \\voiceOne |", prefix, md.m_units)
        v2_lines[#v2_lines + 1] = string.format("s32*%d |", md.m_units)
      else
        local s1 = emit_drum_voice_measure(md.v1, md.m_units, md.beats, md.spec.num, md.spec.denom, ghost_vel)
        local s2 = emit_drum_voice_measure(md.v2, md.m_units, md.beats, md.spec.num, md.spec.denom, ghost_vel)
        v1_lines[#v1_lines + 1] = prefix .. s1 .. " |"
        v2_lines[#v2_lines + 1] = s2 .. " |"
      end
      active_bar_count = active_bar_count + 1
      idx = idx + 1
    end
  end

  local geom = M.compute_safe_layout(measures, active_bar_count, {
    staff_size = opts.staff_size or 18,
    dpi = opts.dpi or 175,
    paper_width_mm = opts.paper_width_mm or 210,
    layout_mode = opts.layout_mode,
    for_pdf_export = opts.for_pdf_export,
    show_header = opts.show_header,
    staff_count = 1.0,
  })
  geom.score_start_qn = measures[1].qn_start
  geom.score_end_qn = measures[n_meas].qn_end

  local preamble = string.format([[
#(define custom-kit-style
  '(
%s
  ))
]], emit_style_alist(style_key))

  local layout_ctx = [[
  \context {
    \DrumStaff
    \consists "Merge_rests_engraver"
    drumStyleTable = #(alist->hash-table custom-kit-style)
    \override Stem.details.beamed-lengths = #'(3.2 3.2 3.4)
  }
]]

  local body = string.format([[
  \new DrumStaff <<
    \new DrumVoice {
      \voiceOne
      \drummode {
      %s
      }
    }
    \new DrumVoice {
      \voiceTwo
      \drummode {
      %s
      }
    }
  >>]], table.concat(v1_lines, "\n      "), table.concat(v2_lines, "\n      "))

  local doc_opts = {
    for_pdf_export = opts.for_pdf_export,
    emit_sync = opts.emit_sync,
    show_header = opts.show_header,
    layout_mode = opts.layout_mode,
    title = opts.title or "Drum Score",
    subtitle = opts.subtitle or part.name or "",
    first_bar_num = measures[1].index or 1,
  }
  return wrap_lilypond_document(body, geom, preamble, layout_ctx, doc_opts), geom
end

local function build_measure_specs(measures)
  local m_specs = {}
  for i = 1, #measures do
    local m = measures[i]
    local m_units = math.max(1, math.floor((m.qn_end - m.qn_start) * 8.0 + 0.5))
    local beats, beat_struct = beat_boundaries(m.num, m.denom, m_units)
    m_specs[i] = {
      spec = m,
      m_units = m_units,
      beats = beats,
      beat_struct = beat_struct,
    }
  end
  return m_specs
end

local function build_fretted_lilypond(measures, parts, opts, is_bass)
  local grid_div = (opts.grid_div == 32) and 32 or 16
  local compress_rests = (opts.compress_rests ~= false)
  local m_specs = build_measure_specs(measures)

  local all_notes = {}
  local cleaned_by_part = {}
  for p_idx, p in ipairs(parts) do
    local art_cfg = M.resolve_articulation_config(opts, p.fx_names or opts.fx_names, is_bass)
    local cleaned = M.preprocess_fretted_notes(p.notes or {}, art_cfg)
    cleaned_by_part[p_idx] = cleaned
    for _, n in ipairs(cleaned) do
      all_notes[#all_notes + 1] = n
    end
  end

  local key_map = opts.key_map or M.detect_key_map(measures, all_notes, opts.key_sig)
  local key_info = key_map[1] or M.detect_key(all_notes, opts.key_sig)
  local prefer_flats = key_info.flats

  local tuning_spec = is_bass
    and (BASS_TUNING_BY_ID[opts.bass_tuning or "bass_4"] or M.BASS_TUNINGS[1])
    or  (GUITAR_TUNING_BY_ID[opts.guitar_tuning or "standard"] or M.GUITAR_TUNINGS[1])
  local capo = is_bass and 0 or (tonumber(opts.capo) or 0)
  local view = is_bass and (opts.bass_view or "staff_tab") or (opts.guitar_view or "staff_tab")
  local chords_mode = opts.chords_mode or (is_bass and "off" or "names")
  local min_tab_pitch = tuning_spec.pitches[1] + capo

  local can_compress = {}
  for i = 1, #m_specs do can_compress[i] = true end

  local part_data = {}
  for p_idx, p in ipairs(parts) do
    local pnotes = cleaned_by_part[p_idx]
    local staff_slices = quantize_pitched_stream(m_specs, pnotes, grid_div, {
      measures = measures,
      detect_triplets = opts.detect_triplets,
    })
    local tab_slices = (capo > 0)
      and quantize_pitched_stream(m_specs, pnotes, grid_div, {
        measures = measures,
        min_pitch = min_tab_pitch,
        detect_triplets = opts.detect_triplets,
      })
      or staff_slices
    for i = 1, #m_specs do
      if #staff_slices[i] > 0 then can_compress[i] = false end
    end
    local tab_str_maps = (opts.smart_tab_fingering ~= false)
      and M.optimize_tab_fingerings(tab_slices, tuning_spec.pitches, capo)
      or nil
    part_data[p_idx] = {
      part = p,
      staff_slices = staff_slices,
      tab_slices = tab_slices,
      tab_str_maps = tab_str_maps,
    }
  end

  local staff_blocks = {}
  local staff_count = 0
  local active_bars = #m_specs

  if chords_mode == "names" or chords_mode == "fretboards" then
    local chord_ly = build_chord_track_ly(m_specs, all_notes, can_compress, {
      prefer_flats = prefer_flats,
      compress_rests = compress_rests,
    })
    staff_blocks[#staff_blocks + 1] = string.format([[
    \new ChordNames {
      \set chordChanges = ##t
      \chordmode {
      %s
      }
    }]], chord_ly)
    staff_count = staff_count + 0.45
    if (not is_bass) and chords_mode == "fretboards" then
      staff_blocks[#staff_blocks + 1] = string.format([[
    \new FretBoards {
      \set chordChanges = ##t
      \chordmode {
      %s
      }
    }]], chord_ly)
      staff_count = staff_count + 0.85
    end
  end

  local tuning_ly = format_string_tuning(tuning_spec.pitches, capo, prefer_flats)
  local clef_name = is_bass and "bass_8" or "treble_8"
  local show_names = (#parts > 1)
  local any_pm_span = false

  for p_idx, pd in ipairs(part_data) do
    local emit_tempo = (p_idx == 1)
    local staff_ly, ab, pm_s = emit_pitched_measures(m_specs, pd.staff_slices, {
      prefer_flats = prefer_flats,
      allow_dead_notes = true,
      allow_accents = true,
      emit_palm_mute = (view ~= "tab_only"),
      key_map = key_map,
      key_ly = key_info.ly,
      emit_tempo = emit_tempo,
      compress_rests = compress_rests,
      can_compress_bar = can_compress,
    })
    if pm_s then any_pm_span = true end
    if p_idx == 1 then active_bars = ab end

    local tab_ly, _, pm_t = emit_pitched_measures(m_specs, pd.tab_slices, {
      prefer_flats = prefer_flats,
      allow_dead_notes = true,
      allow_accents = true,
      emit_palm_mute = (view == "tab_only"),
      str_maps = pd.tab_str_maps,
      key_map = key_map,
      key_ly = key_info.ly,
      emit_tempo = (view == "tab_only" and emit_tempo),
      compress_rests = compress_rests,
      can_compress_bar = can_compress,
    })
    if pm_t then any_pm_span = true end

    local label = pd.part.name or (is_bass and ("Bass " .. p_idx) or ("Guitar " .. p_idx))
    local inst_with = show_names and string.format(
      '\n        instrumentName = "%s"\n        shortInstrumentName = "%s"\n      ',
      escape_ly_string(label),
      escape_ly_string(shorten_name(label))
    ) or ""

    local group_staves = {}
    if view == "staff_tab" or view == "staff_only" then
      local s_with = (view == "staff_only" and show_names)
        and (inst_with .. "        \\omit StringNumber\n      ")
        or "\n        \\omit StringNumber\n      "
      group_staves[#group_staves + 1] = string.format([[
      \new Staff \with {%s} {
        \clef "%s"
      %s
      }]], s_with, clef_name, staff_ly)
      staff_count = staff_count + 1.0
    end

    if view == "staff_tab" or view == "tab_only" then
      local t_with = (view == "tab_only" and show_names)
        and (inst_with .. "        stringTunings = " .. tuning_ly .. "\n      ")
        or ("\n        stringTunings = " .. tuning_ly .. "\n      ")
      group_staves[#group_staves + 1] = string.format([[
      \new TabStaff \with {%s} {
        \tabFullNotation
      %s
      }]], t_with, tab_ly)
      staff_count = staff_count + 1.15
    end

    if #group_staves > 1 then
      staff_blocks[#staff_blocks + 1] = string.format(
        "    \\new StaffGroup \\with {%s} <<\n%s\n    >>",
        inst_with, table.concat(group_staves, "\n")
      )
    else
      staff_blocks[#staff_blocks + 1] = group_staves[1]
    end
  end

  local body = "  <<\n" .. table.concat(staff_blocks, "\n") .. "\n  >>"
  local preamble = ((not is_bass) and chords_mode == "fretboards")
    and '\\include "predefined-guitar-fretboards.ly"\n'
    or ""

  local part_names = {}
  for _, p in ipairs(parts) do part_names[#part_names + 1] = p.name or (is_bass and "Bass" or "Guitar") end
  local subtitle_parts = { table.concat(part_names, ", "), tuning_spec.label }
  if capo > 0 then
    local capo_lbl = M.CAPO_OPTIONS[capo + 1] and M.CAPO_OPTIONS[capo + 1].label or ("Capo " .. capo)
    subtitle_parts[#subtitle_parts + 1] = capo_lbl
  end

  local geom = M.compute_safe_layout(measures, active_bars, {
    staff_size = opts.staff_size or (show_names and 16 or 18),
    dpi = opts.dpi or 175,
    paper_width_mm = opts.paper_width_mm or 210,
    layout_mode = opts.layout_mode,
    for_pdf_export = opts.for_pdf_export,
    show_header = opts.show_header,
    staff_count = staff_count,
  })
  geom.score_start_qn = measures[1].qn_start
  geom.score_end_qn = measures[#measures].qn_end

  local doc_opts = {
    for_pdf_export = opts.for_pdf_export,
    emit_sync = opts.emit_sync,
    show_header = opts.show_header or (capo > 0 and opts.for_pdf_export),
    layout_mode = opts.layout_mode,
    title = opts.title or (is_bass and "Bass Score" or "Guitar Score"),
    subtitle = table.concat(subtitle_parts, " | "),
    first_bar_num = measures[1].index or 1,
    indent_mm = show_names and 18 or 0,
    short_indent_mm = show_names and 12 or 0,
  }

  local layout_ctx = any_pm_span and PM_LAYOUT_CTX or ""
  return wrap_lilypond_document(body, geom, preamble, layout_ctx, doc_opts), geom
end

local function build_keyboards_lilypond(measures, parts, opts)
  local grid_div = (opts.grid_div == 32) and 32 or 16
  local compress_rests = (opts.compress_rests ~= false)
  local split_pitch = tonumber(opts.split_pitch) or 60
  local kb_layout = opts.kb_layout or "multi_part"
  local chords_mode = opts.chords_mode or "off"
  local m_specs = build_measure_specs(measures)

  local all_notes = {}
  local filtered_parts = {}
  for idx_p, p in ipairs(parts) do
    local fnotes = M.filter_non_fretted_notes(p.notes or {}, opts)
    filtered_parts[idx_p] = {
      id = p.id,
      name = p.name,
      notes = fnotes,
      lyrics = p.lyrics,
      fx_names = p.fx_names,
      staff_mode = p.staff_mode,
    }
    for _, n in ipairs(fnotes) do
      all_notes[#all_notes + 1] = n
    end
  end

  local key_map = opts.key_map or M.detect_key_map(measures, all_notes, opts.key_sig)
  local key_info = key_map[1] or M.detect_key(all_notes, opts.key_sig)
  local prefer_flats = key_info.flats

  local effective_parts = filtered_parts
  if kb_layout == "merge_grand" and #filtered_parts > 1 then
    local names = {}
    for _, p in ipairs(filtered_parts) do names[#names + 1] = p.name or "Keys" end
    effective_parts = {
      {
        id = "merged_kb",
        name = table.concat(names, " + "),
        notes = all_notes,
        staff_mode = "grand",
      },
    }
  end

  local part_streams = {}
  local can_compress = {}
  for i = 1, #m_specs do can_compress[i] = true end

  for p_idx, p in ipairs(effective_parts) do
    local pnotes = p.notes or {}
    local rh_notes, lh_notes = {}, {}
    for _, n in ipairs(pnotes) do
      if (n.pitch or 60) >= split_pitch then
        rh_notes[#rh_notes + 1] = n
      else
        lh_notes[#lh_notes + 1] = n
      end
    end

    local mode = p.staff_mode or "auto"
    local is_grand = (mode == "grand")
      or (#effective_parts == 1 and mode == "auto")
      or (mode == "auto" and #rh_notes > 0 and #lh_notes > 0)

    local entry = {
      part = p,
      is_grand = is_grand,
      single_clef = (mode == "bass" or (mode == "auto" and #rh_notes == 0 and #lh_notes > 0)) and "bass" or "treble",
    }

    if is_grand then
      entry.rh_slices = quantize_pitched_stream(m_specs, rh_notes, grid_div, { measures = measures, detect_triplets = opts.detect_triplets })
      entry.lh_slices = quantize_pitched_stream(m_specs, lh_notes, grid_div, { measures = measures, detect_triplets = opts.detect_triplets })
      for i = 1, #m_specs do
        if #entry.rh_slices[i] > 0 or #entry.lh_slices[i] > 0 then
          can_compress[i] = false
        end
      end
    else
      entry.single_slices = quantize_pitched_stream(m_specs, pnotes, grid_div, { measures = measures, detect_triplets = opts.detect_triplets })
      for i = 1, #m_specs do
        if #entry.single_slices[i] > 0 then
          can_compress[i] = false
        end
      end
    end

    part_streams[p_idx] = entry
  end

  local staff_blocks = {}
  local staff_count = 0
  local active_bars = #m_specs

  if chords_mode == "names" then
    local chord_ly = build_chord_track_ly(m_specs, all_notes, can_compress, {
      prefer_flats = prefer_flats,
      compress_rests = compress_rests,
    })
    staff_blocks[#staff_blocks + 1] = string.format([[
    \new ChordNames {
      \set chordChanges = ##t
      \chordmode {
      %s
      }
    }]], chord_ly)
    staff_count = staff_count + 0.45
  end

  local show_names = (#effective_parts > 1)
  local inner_staves = {}

  for p_idx, entry in ipairs(part_streams) do
    local emit_tempo = (p_idx == 1)
    local inst_with = show_names and string.format(
      '\n        instrumentName = "%s"\n        shortInstrumentName = "%s"\n      ',
      escape_ly_string(entry.part.name or ("Keys " .. p_idx)),
      escape_ly_string(shorten_name(entry.part.name or ("K" .. p_idx)))
    ) or ""

    if entry.is_grand then
      local rh_ly, ab = emit_pitched_measures(m_specs, entry.rh_slices, {
        prefer_flats = prefer_flats,
        allow_accents = true,
        key_map = key_map,
        key_ly = key_info.ly,
        emit_tempo = emit_tempo,
        compress_rests = compress_rests,
        can_compress_bar = can_compress,
      })
      if p_idx == 1 then active_bars = ab end
      local lh_ly = select(1, emit_pitched_measures(m_specs, entry.lh_slices, {
        prefer_flats = prefer_flats,
        allow_accents = true,
        key_map = key_map,
        key_ly = key_info.ly,
        emit_tempo = false,
        compress_rests = compress_rests,
        can_compress_bar = can_compress,
      }))
      inner_staves[#inner_staves + 1] = string.format([[
      \new PianoStaff \with {%s} <<
        \new Staff {
          \clef "treble"
      %s
        }
        \new Staff {
          \clef "bass"
      %s
        }
      >>]], inst_with, rh_ly, lh_ly)
      staff_count = staff_count + 2.0
    else
      local s_ly, ab = emit_pitched_measures(m_specs, entry.single_slices, {
        prefer_flats = prefer_flats,
        allow_accents = true,
        key_map = key_map,
        key_ly = key_info.ly,
        emit_tempo = emit_tempo,
        compress_rests = compress_rests,
        can_compress_bar = can_compress,
      })
      if p_idx == 1 then active_bars = ab end
      inner_staves[#inner_staves + 1] = string.format([[
      \new Staff \with {%s} {
        \clef "%s"
      %s
      }]], inst_with, entry.single_clef, s_ly)
      staff_count = staff_count + 1.0
    end
  end

  if #inner_staves > 1 then
    staff_blocks[#staff_blocks + 1] = "    \\new StaffGroup <<\n" .. table.concat(inner_staves, "\n") .. "\n    >>"
  else
    staff_blocks[#staff_blocks + 1] = inner_staves[1]
  end

  local body = "  <<\n" .. table.concat(staff_blocks, "\n") .. "\n  >>"
  local geom = M.compute_safe_layout(measures, active_bars, {
    staff_size = opts.staff_size or (show_names and 16 or 18),
    dpi = opts.dpi or 175,
    paper_width_mm = opts.paper_width_mm or 210,
    layout_mode = opts.layout_mode,
    for_pdf_export = opts.for_pdf_export,
    show_header = opts.show_header,
    staff_count = staff_count,
  })
  geom.score_start_qn = measures[1].qn_start
  geom.score_end_qn = measures[#measures].qn_end

  local part_names = {}
  for _, p in ipairs(parts) do part_names[#part_names + 1] = p.name or "Keys" end

  local doc_opts = {
    for_pdf_export = opts.for_pdf_export,
    emit_sync = opts.emit_sync,
    show_header = opts.show_header,
    layout_mode = opts.layout_mode,
    title = opts.title or "Keyboard Score",
    subtitle = opts.subtitle or table.concat(part_names, ", "),
    first_bar_num = measures[1].index or 1,
    indent_mm = show_names and 18 or 0,
    short_indent_mm = show_names and 12 or 0,
  }

  return wrap_lilypond_document(body, geom, "", "", doc_opts), geom
end

local function build_vocals_lilypond(measures, parts, opts)
  local grid_div = (opts.grid_div == 32) and 32 or 16
  local compress_rests = (opts.compress_rests ~= false)
  local chords_mode = opts.chords_mode or "off"
  local vocal_clef_opt = opts.vocal_clef or "auto"
  local m_specs = build_measure_specs(measures)

  local all_notes = {}
  local filtered_v_parts = {}
  for idx_p, p in ipairs(parts) do
    local fnotes = M.filter_non_fretted_notes(p.notes or {}, opts)
    filtered_v_parts[idx_p] = {
      id = p.id,
      name = p.name,
      notes = fnotes,
      lyrics = p.lyrics,
      fx_names = p.fx_names,
    }
    for _, n in ipairs(fnotes) do
      all_notes[#all_notes + 1] = n
    end
  end

  local key_map = opts.key_map or M.detect_key_map(measures, all_notes, opts.key_sig)
  local key_info = key_map[1] or M.detect_key(all_notes, opts.key_sig)
  local prefer_flats = key_info.flats

  local can_compress = {}
  for i = 1, #m_specs do can_compress[i] = true end

  local part_data = {}
  for p_idx, p in ipairs(filtered_v_parts) do
    local slices, events = quantize_pitched_stream(m_specs, p.notes or {}, grid_div, {
      measures = measures,
      detect_triplets = opts.detect_triplets,
    })
    for i = 1, #m_specs do
      if #slices[i] > 0 then can_compress[i] = false end
    end
    part_data[p_idx] = {
      part = p,
      slices = slices,
      events = events,
      clef = detect_vocal_clef(p.notes, vocal_clef_opt),
      lyrics_ly = build_lyrics_ly(events, p.lyrics),
    }
  end

  local staff_blocks = {}
  local staff_count = 0
  local active_bars = #m_specs

  if chords_mode == "names" then
    local chord_ly = build_chord_track_ly(m_specs, all_notes, can_compress, {
      prefer_flats = prefer_flats,
      compress_rests = compress_rests,
    })
    staff_blocks[#staff_blocks + 1] = string.format([[
    \new ChordNames {
      \set chordChanges = ##t
      \chordmode {
      %s
      }
    }]], chord_ly)
    staff_count = staff_count + 0.45
  end

  local show_names = (#parts > 1)
  local inner_staves = {}

  for p_idx, pd in ipairs(part_data) do
    local v_ly, ab = emit_pitched_measures(m_specs, pd.slices, {
      prefer_flats = prefer_flats,
      allow_accents = true,
      key_map = key_map,
      key_ly = key_info.ly,
      emit_tempo = (p_idx == 1),
      compress_rests = compress_rests,
      can_compress_bar = can_compress,
    })
    if p_idx == 1 then active_bars = ab end
    local v_id = "vocal_" .. tostring(p_idx)
    local inst_with = show_names and string.format(
      '\n        instrumentName = "%s"\n        shortInstrumentName = "%s"\n      ',
      escape_ly_string(pd.part.name or ("Vocal " .. p_idx)),
      escape_ly_string(shorten_name(pd.part.name or ("V" .. p_idx)))
    ) or ""

    local lyrics_block = ""
    if pd.lyrics_ly then
      lyrics_block = string.format('\n      \\new Lyrics \\lyricsto "%s" {\n        %s\n      }', v_id, pd.lyrics_ly)
      staff_count = staff_count + 0.45
    end

    inner_staves[#inner_staves + 1] = string.format([[
      \new Staff \with {%s} {
        \clef "%s"
        \new Voice = "%s" {
          \autoBeamOff
      %s
        }
      }%s]], inst_with, pd.clef, v_id, v_ly, lyrics_block)
    staff_count = staff_count + 1.0
  end

  if #inner_staves > 1 then
    staff_blocks[#staff_blocks + 1] = "    \\new ChoirStaff <<\n" .. table.concat(inner_staves, "\n") .. "\n    >>"
  else
    staff_blocks[#staff_blocks + 1] = inner_staves[1]
  end

  local body = "  <<\n" .. table.concat(staff_blocks, "\n") .. "\n  >>"
  local geom = M.compute_safe_layout(measures, active_bars, {
    staff_size = opts.staff_size or (show_names and 16 or 18),
    dpi = opts.dpi or 175,
    paper_width_mm = opts.paper_width_mm or 210,
    layout_mode = opts.layout_mode,
    for_pdf_export = opts.for_pdf_export,
    show_header = opts.show_header,
    staff_count = staff_count,
  })
  geom.score_start_qn = measures[1].qn_start
  geom.score_end_qn = measures[#measures].qn_end

  local part_names = {}
  for _, p in ipairs(parts) do part_names[#part_names + 1] = p.name or "Vocal" end

  local doc_opts = {
    for_pdf_export = opts.for_pdf_export,
    emit_sync = opts.emit_sync,
    show_header = opts.show_header,
    layout_mode = opts.layout_mode,
    title = opts.title or "Vocal Score",
    subtitle = opts.subtitle or table.concat(part_names, ", "),
    first_bar_num = measures[1].index or 1,
    indent_mm = show_names and 18 or 0,
    short_indent_mm = show_names and 12 or 0,
  }

  return wrap_lilypond_document(body, geom, "", "", doc_opts), geom
end

local function quantize_drum_part(measures, part, opts)
  local notes = part.notes or {}
  local map_id = opts.map_id or "auto"
  local voice_mode = opts.voice_mode or "hands_feet"
  local grid_div = (opts.grid_div == 32) and 32 or 16
  local fallback = M.detect_fallback_preset(notes, part.fx_names or opts.fx_names)

  local n_meas = #measures
  local m_data = {}
  for i = 1, n_meas do
    local m = measures[i]
    local m_units = math.max(1, math.floor((m.qn_end - m.qn_start) * 8.0 + 0.5))
    local beats, beat_struct = beat_boundaries(m.num, m.denom, m_units)
    m_data[i] = {
      spec = m,
      m_units = m_units,
      beats = beats,
      beat_struct = beat_struct,
      v1 = {},
      v2 = {},
      has_hits = false,
    }
  end

  for _, note in ipairs(notes) do
    local piece_id = M.resolve_piece(note, map_id, fallback)
    if piece_id and M.KIT_PIECES[piece_id] then
      local mi = find_measure_idx(measures, note.qn)
      if mi then
        local md = m_data[mi]
        local step = (grid_div == 32 or (md.m_units % 2 ~= 0)) and 1 or 2
        local qn_len = md.spec.qn_end - md.spec.qn_start
        local raw_u = (qn_len > 1e-6) and (((note.qn - md.spec.qn_start) / qn_len) * md.m_units) or 0
        local u = math.floor(raw_u / step + 0.5) * step
        if u < 0 then u = 0 end
        if u >= md.m_units then
          if mi < n_meas then
            mi = mi + 1
            md = m_data[mi]
            u = 0
          else
            u = md.m_units - step
          end
        end
        local target_v = is_voice_two(piece_id, voice_mode) and md.v2 or md.v1
        local bucket = target_v[u]
        if not bucket then
          bucket = {}
          target_v[u] = bucket
        end
        local vel = note.vel or 90
        if not bucket[piece_id] or vel > bucket[piece_id] then
          bucket[piece_id] = vel
        end
        md.has_hits = true
      end
    end
  end

  return m_data
end

local function emit_drum_part_voices(m_data, can_compress, emit_tempo, opts)
  local ghost_vel = opts.ghost_vel or 45
  local compress_rests = (opts.compress_rests ~= false)
  local n_meas = #m_data
  local v1_lines, v2_lines = {}, {}
  local cur_num, cur_denom, cur_tempo = nil, nil, nil
  local active_bars = 0

  local function header_directives(spec, beat_struct)
    local dirs = {}
    if spec.num ~= cur_num or spec.denom ~= cur_denom then
      if beat_struct then
        dirs[#dirs + 1] = string.format("\\time %s %d/%d", beat_struct, spec.num, spec.denom)
      else
        dirs[#dirs + 1] = string.format("\\time %d/%d", spec.num, spec.denom)
      end
      cur_num, cur_denom = spec.num, spec.denom
    end
    if emit_tempo then
      local bpm = math.floor((spec.tempo or 120) + 0.5)
      if not cur_tempo or math.abs((spec.tempo or 120) - cur_tempo) >= 0.5 then
        dirs[#dirs + 1] = string.format("\\tempo 4 = %d", bpm)
        cur_tempo = spec.tempo or 120
      end
    end
    if #dirs > 0 then return table.concat(dirs, " ") .. " " end
    return ""
  end

  local idx = 1
  while idx <= n_meas do
    local md = m_data[idx]
    if not md.has_hits and compress_rests and can_compress[idx] then
      local run_num, run_denom = md.spec.num, md.spec.denom
      local run_tempo = md.spec.tempo or 120
      local run_units = md.m_units
      local run_len = 1
      while (idx + run_len) <= n_meas do
        local nxt = m_data[idx + run_len]
        if nxt.has_hits or not can_compress[idx + run_len] then break end
        if nxt.spec.num ~= run_num or nxt.spec.denom ~= run_denom then break end
        if math.abs((nxt.spec.tempo or 120) - run_tempo) >= 0.5 then break end
        run_len = run_len + 1
      end
      local prefix = header_directives(md.spec, md.beat_struct)
      local mult = (run_len > 1) and ("*" .. tostring(run_len)) or ""
      v1_lines[#v1_lines + 1] = string.format("%s\\oneVoice R32*%d%s \\voiceOne |", prefix, run_units, mult)
      v2_lines[#v2_lines + 1] = string.format("s32*%d%s |", run_units, mult)
      active_bars = active_bars + 1
      idx = idx + run_len
    else
      local prefix = header_directives(md.spec, md.beat_struct)
      if not md.has_hits then
        v1_lines[#v1_lines + 1] = string.format("%s\\oneVoice R32*%d \\voiceOne |", prefix, md.m_units)
        v2_lines[#v2_lines + 1] = string.format("s32*%d |", md.m_units)
      else
        local s1 = emit_drum_voice_measure(md.v1, md.m_units, md.beats, md.spec.num, md.spec.denom, ghost_vel)
        local s2 = emit_drum_voice_measure(md.v2, md.m_units, md.beats, md.spec.num, md.spec.denom, ghost_vel)
        v1_lines[#v1_lines + 1] = prefix .. s1 .. " |"
        v2_lines[#v2_lines + 1] = s2 .. " |"
      end
      active_bars = active_bars + 1
      idx = idx + 1
    end
  end

  return table.concat(v1_lines, "\n      "), table.concat(v2_lines, "\n      "), active_bars
end

local function resolve_part_role(part, global_inst)
  local r = part.instrument
  if r and r ~= "" and r ~= "preset" then
    return r
  end
  if global_inst == "keyboards" then
    if part.staff_mode == "treble" then return "treble" end
    if part.staff_mode == "bass" then return "bass_clef" end
    return "piano"
  end
  return global_inst or "drums"
end

local function build_custom_multi_lilypond(measures, parts, opts)
  local grid_div = (opts.grid_div == 32) and 32 or 16
  local compress_rests = (opts.compress_rests ~= false)
  local split_pitch = tonumber(opts.split_pitch) or 60
  local chords_mode = opts.chords_mode or "off"
  local global_inst = opts.instrument or "guitar"
  local m_specs = build_measure_specs(measures)

  local pitched_notes = {}
  local has_drums = false
  local has_guitar = false
  local prepared = {}
  local can_compress = {}
  for i = 1, #m_specs do can_compress[i] = true end

  local gtr_tuning = GUITAR_TUNING_BY_ID[opts.guitar_tuning or "standard"] or M.GUITAR_TUNINGS[1]
  local bass_tuning = BASS_TUNING_BY_ID[opts.bass_tuning or "bass_4"] or M.BASS_TUNINGS[1]
  local capo = tonumber(opts.capo) or 0

  for p_idx, p in ipairs(parts) do
    local role = resolve_part_role(p, global_inst)
    local pnotes = p.notes or {}
    local entry = { part = p, role = role }

    if role == "drums" then
      has_drums = true
      entry.drum_data = quantize_drum_part(measures, p, opts)
      for i = 1, #m_specs do
        if entry.drum_data[i].has_hits then can_compress[i] = false end
      end
    else
      if role == "guitar" then
        has_guitar = true
        local art_cfg = M.resolve_articulation_config(opts, p.fx_names or opts.fx_names, false)
        local cleaned = M.preprocess_fretted_notes(pnotes, art_cfg)
        for _, n in ipairs(cleaned) do pitched_notes[#pitched_notes + 1] = n end
        entry.staff_slices = quantize_pitched_stream(m_specs, cleaned, grid_div, { measures = measures, detect_triplets = opts.detect_triplets })
        local min_p = gtr_tuning.pitches[1] + capo
        entry.tab_slices = (capo > 0)
          and quantize_pitched_stream(m_specs, cleaned, grid_div, { measures = measures, min_pitch = min_p, detect_triplets = opts.detect_triplets })
          or entry.staff_slices
        entry.tab_str_maps = (opts.smart_tab_fingering ~= false)
          and M.optimize_tab_fingerings(entry.tab_slices, gtr_tuning.pitches, capo)
          or nil
        for i = 1, #m_specs do
          if #entry.staff_slices[i] > 0 then can_compress[i] = false end
        end
      elseif role == "bass" then
        local art_cfg = M.resolve_articulation_config(opts, p.fx_names or opts.fx_names, true)
        local cleaned = M.preprocess_fretted_notes(pnotes, art_cfg)
        for _, n in ipairs(cleaned) do pitched_notes[#pitched_notes + 1] = n end
        entry.staff_slices = quantize_pitched_stream(m_specs, cleaned, grid_div, { measures = measures, detect_triplets = opts.detect_triplets })
        entry.tab_slices = entry.staff_slices
        entry.tab_str_maps = (opts.smart_tab_fingering ~= false)
          and M.optimize_tab_fingerings(entry.tab_slices, bass_tuning.pitches, 0)
          or nil
        for i = 1, #m_specs do
          if #entry.staff_slices[i] > 0 then can_compress[i] = false end
        end
      elseif role == "piano" or role == "keyboards" then
        local cleaned = M.filter_non_fretted_notes(pnotes, opts)
        for _, n in ipairs(cleaned) do pitched_notes[#pitched_notes + 1] = n end
        local rh_notes, lh_notes = {}, {}
        for _, n in ipairs(cleaned) do
          if (n.pitch or 60) >= split_pitch then
            rh_notes[#rh_notes + 1] = n
          else
            lh_notes[#lh_notes + 1] = n
          end
        end
        entry.rh_slices = quantize_pitched_stream(m_specs, rh_notes, grid_div, { measures = measures, detect_triplets = opts.detect_triplets })
        entry.lh_slices = quantize_pitched_stream(m_specs, lh_notes, grid_div, { measures = measures, detect_triplets = opts.detect_triplets })
        for i = 1, #m_specs do
          if #entry.rh_slices[i] > 0 or #entry.lh_slices[i] > 0 then can_compress[i] = false end
        end
      else
        local cleaned = M.filter_non_fretted_notes(pnotes, opts)
        for _, n in ipairs(cleaned) do pitched_notes[#pitched_notes + 1] = n end
        local slices, events = quantize_pitched_stream(m_specs, cleaned, grid_div, { measures = measures, detect_triplets = opts.detect_triplets })
        entry.slices = slices
        entry.events = events
        for i = 1, #m_specs do
          if #slices[i] > 0 then can_compress[i] = false end
        end
      end
    end

    prepared[p_idx] = entry
  end

  local key_map = opts.key_map or M.detect_key_map(measures, pitched_notes, opts.key_sig)
  local key_info = key_map[1] or M.detect_key(pitched_notes, opts.key_sig)
  local prefer_flats = key_info.flats
  local staff_blocks = {}
  local staff_count = 0
  local active_bars = #m_specs

  if (chords_mode == "names" or chords_mode == "fretboards") and #pitched_notes > 0 then
    local chord_ly = build_chord_track_ly(m_specs, pitched_notes, can_compress, {
      prefer_flats = prefer_flats,
      compress_rests = compress_rests,
    })
    staff_blocks[#staff_blocks + 1] = string.format([[
    \new ChordNames {
      \set chordChanges = ##t
      \chordmode {
      %s
      }
    }]], chord_ly)
    staff_count = staff_count + 0.45
    if has_guitar and chords_mode == "fretboards" then
      staff_blocks[#staff_blocks + 1] = string.format([[
    \new FretBoards {
      \set chordChanges = ##t
      \chordmode {
      %s
      }
    }]], chord_ly)
      staff_count = staff_count + 0.85
    end
  end

  local show_names = (#parts > 1)
  local gtr_tuning_ly = format_string_tuning(gtr_tuning.pitches, capo, prefer_flats)
  local bass_tuning_ly = format_string_tuning(bass_tuning.pitches, 0, prefer_flats)
  local gtr_view = opts.guitar_view or "staff_tab"
  local bass_view = opts.bass_view or "staff_tab"
  local any_pm_span = false

  for p_idx, entry in ipairs(prepared) do
    local emit_tempo = (p_idx == 1)
    local label = entry.part.name or ("Part " .. p_idx)
    local inst_with = show_names and string.format(
      '\n        instrumentName = "%s"\n        shortInstrumentName = "%s"\n      ',
      escape_ly_string(label),
      escape_ly_string(shorten_name(label))
    ) or ""
    local role = entry.role

    if role == "drums" then
      local v1, v2, ab = emit_drum_part_voices(entry.drum_data, can_compress, emit_tempo, opts)
      if p_idx == 1 then active_bars = ab end
      staff_blocks[#staff_blocks + 1] = string.format([[
    \new DrumStaff \with {%s} <<
      \new DrumVoice {
        \voiceOne
        \drummode {
      %s
        }
      }
      \new DrumVoice {
        \voiceTwo
        \drummode {
      %s
        }
      }
    >>]], inst_with, v1, v2)
      staff_count = staff_count + 1.0
    elseif role == "guitar" or role == "bass" then
      local is_b = (role == "bass")
      local vw = is_b and bass_view or gtr_view
      local clef = is_b and "bass_8" or "treble_8"
      local t_ly = is_b and bass_tuning_ly or gtr_tuning_ly

      local s_ly, ab, pm_s = emit_pitched_measures(m_specs, entry.staff_slices, {
        prefer_flats = prefer_flats,
        allow_dead_notes = true,
        allow_accents = true,
        emit_palm_mute = (vw ~= "tab_only"),
        key_map = key_map,
        key_ly = key_info.ly,
        emit_tempo = emit_tempo,
        compress_rests = compress_rests,
        can_compress_bar = can_compress,
      })
      if pm_s then any_pm_span = true end
      if p_idx == 1 then active_bars = ab end
      local tab_ly, _, pm_t = emit_pitched_measures(m_specs, entry.tab_slices, {
        prefer_flats = prefer_flats,
        allow_dead_notes = true,
        allow_accents = true,
        emit_palm_mute = (vw == "tab_only"),
        str_maps = entry.tab_str_maps,
        key_map = key_map,
        key_ly = key_info.ly,
        emit_tempo = (vw == "tab_only" and emit_tempo),
        compress_rests = compress_rests,
        can_compress_bar = can_compress,
      })
      if pm_t then any_pm_span = true end

      local gs = {}
      if vw == "staff_tab" or vw == "staff_only" then
        local sw = (vw == "staff_only" and show_names)
          and (inst_with .. "        \\omit StringNumber\n      ")
          or "\n        \\omit StringNumber\n      "
        gs[#gs + 1] = string.format([[
      \new Staff \with {%s} {
        \clef "%s"
      %s
      }]], sw, clef, s_ly)
        staff_count = staff_count + 1.0
      end
      if vw == "staff_tab" or vw == "tab_only" then
        local tw = (vw == "tab_only" and show_names)
          and (inst_with .. "        stringTunings = " .. t_ly .. "\n      ")
          or ("\n        stringTunings = " .. t_ly .. "\n      ")
        gs[#gs + 1] = string.format([[
      \new TabStaff \with {%s} {
        \tabFullNotation
      %s
      }]], tw, tab_ly)
        staff_count = staff_count + 1.15
      end
      if #gs > 1 then
        staff_blocks[#staff_blocks + 1] = string.format(
          "    \\new StaffGroup \\with {%s} <<\n%s\n    >>", inst_with, table.concat(gs, "\n"))
      else
        staff_blocks[#staff_blocks + 1] = gs[1]
      end
    elseif role == "piano" or role == "keyboards" then
      local rh_ly, ab = emit_pitched_measures(m_specs, entry.rh_slices, {
        prefer_flats = prefer_flats,
        allow_accents = true,
        key_map = key_map,
        key_ly = key_info.ly,
        emit_tempo = emit_tempo,
        compress_rests = compress_rests,
        can_compress_bar = can_compress,
      })
      if p_idx == 1 then active_bars = ab end
      local lh_ly = select(1, emit_pitched_measures(m_specs, entry.lh_slices, {
        prefer_flats = prefer_flats,
        allow_accents = true,
        key_map = key_map,
        key_ly = key_info.ly,
        emit_tempo = false,
        compress_rests = compress_rests,
        can_compress_bar = can_compress,
      }))
      staff_blocks[#staff_blocks + 1] = string.format([[
    \new PianoStaff \with {%s} <<
      \new Staff {
        \clef "treble"
      %s
      }
      \new Staff {
        \clef "bass"
      %s
      }
    >>]], inst_with, rh_ly, lh_ly)
      staff_count = staff_count + 2.0
    elseif role == "vocals" then
      local v_ly, ab = emit_pitched_measures(m_specs, entry.slices, {
        prefer_flats = prefer_flats,
        allow_accents = true,
        key_map = key_map,
        key_ly = key_info.ly,
        emit_tempo = emit_tempo,
        compress_rests = compress_rests,
        can_compress_bar = can_compress,
      })
      if p_idx == 1 then active_bars = ab end
      local v_id = "vocal_" .. tostring(p_idx)
      local clef = detect_vocal_clef(entry.part.notes, opts.vocal_clef or "auto")
      local lyr = build_lyrics_ly(entry.events, entry.part.lyrics)
      local lyr_block = lyr
        and string.format('\n    \\new Lyrics \\lyricsto "%s" {\n      %s\n    }', v_id, lyr)
        or ""
      if lyr then staff_count = staff_count + 0.45 end
      staff_blocks[#staff_blocks + 1] = string.format([[
    \new Staff \with {%s} {
      \clef "%s"
      \new Voice = "%s" {
        \autoBeamOff
      %s
      }
    }%s]], inst_with, clef, v_id, v_ly, lyr_block)
      staff_count = staff_count + 1.0
    else
      local clef = (role == "bass_clef") and "bass" or "treble"
      local s_ly, ab = emit_pitched_measures(m_specs, entry.slices, {
        prefer_flats = prefer_flats,
        allow_accents = true,
        key_map = key_map,
        key_ly = key_info.ly,
        emit_tempo = emit_tempo,
        compress_rests = compress_rests,
        can_compress_bar = can_compress,
      })
      if p_idx == 1 then active_bars = ab end
      staff_blocks[#staff_blocks + 1] = string.format([[
    \new Staff \with {%s} {
      \clef "%s"
      %s
    }]], inst_with, clef, s_ly)
      staff_count = staff_count + 1.0
    end
  end

  local preamble_parts = {}
  local layout_ctx = ""
  if has_guitar and chords_mode == "fretboards" then
    preamble_parts[#preamble_parts + 1] = '\\include "predefined-guitar-fretboards.ly"'
  end
  if has_drums then
    local style_key = (opts.style == "weinberg" or opts.drum_style == "weinberg") and "weinberg" or "compact"
    preamble_parts[#preamble_parts + 1] = string.format(
      "#(define custom-kit-style\n  '(\n%s\n  ))", emit_style_alist(style_key))
    layout_ctx = [[
  \context {
    \DrumStaff
    \consists "Merge_rests_engraver"
    drumStyleTable = #(alist->hash-table custom-kit-style)
    \override Stem.details.beamed-lengths = #'(3.2 3.2 3.4)
  }
]]
  end
  if any_pm_span then
    layout_ctx = layout_ctx .. PM_LAYOUT_CTX
  end

  local body = "  <<\n" .. table.concat(staff_blocks, "\n") .. "\n  >>"
  local geom = M.compute_safe_layout(measures, active_bars, {
    staff_size = opts.staff_size or (show_names and 15 or 18),
    dpi = opts.dpi or 175,
    paper_width_mm = opts.paper_width_mm or 210,
    layout_mode = opts.layout_mode,
    for_pdf_export = opts.for_pdf_export,
    show_header = opts.show_header,
    staff_count = staff_count,
  })
  geom.score_start_qn = measures[1].qn_start
  geom.score_end_qn = measures[#measures].qn_end

  local part_names = {}
  for _, p in ipairs(parts) do part_names[#part_names + 1] = p.name or "Part" end

  local doc_opts = {
    for_pdf_export = opts.for_pdf_export,
    emit_sync = opts.emit_sync,
    show_header = opts.show_header,
    layout_mode = opts.layout_mode,
    title = opts.title or "Multi-Track Score",
    subtitle = opts.subtitle or table.concat(part_names, ", "),
    first_bar_num = measures[1].index or 1,
    indent_mm = show_names and 18 or 0,
    short_indent_mm = show_names and 12 or 0,
  }

  local preamble = (#preamble_parts > 0) and (table.concat(preamble_parts, "\n") .. "\n") or ""
  return wrap_lilypond_document(body, geom, preamble, layout_ctx, doc_opts), geom
end

function M.build_lilypond(measures, parts_or_notes, opts)
  opts = opts or {}
  if not measures or #measures == 0 then
    measures = { { index = 1, qn_start = 0, qn_end = 4, num = 4, denom = 4, tempo = 120 } }
  end
  local parts = normalize_parts(parts_or_notes, opts)
  local inst = opts.instrument or "drums"

  local has_custom_role = false
  for _, p in ipairs(parts) do
    if p.instrument and p.instrument ~= "" and p.instrument ~= "preset" and p.instrument ~= inst then
      has_custom_role = true
      break
    end
  end
  if has_custom_role or (inst == "drums" and #parts > 1) then
    return build_custom_multi_lilypond(measures, parts, opts)
  end

  if inst == "guitar" then
    return build_fretted_lilypond(measures, parts, opts, false)
  elseif inst == "bass" then
    return build_fretted_lilypond(measures, parts, opts, true)
  elseif inst == "keyboards" then
    return build_keyboards_lilypond(measures, parts, opts)
  elseif inst == "vocals" then
    return build_vocals_lilypond(measures, parts, opts)
  end
  return build_drums_lilypond(measures, parts[1], opts)
end

function M.parse_sync_log(log_text, geom, page_heights, page_gap_px)
  geom = geom or {}
  local staff_size = geom.staff_size or 18
  local dpi = geom.dpi or 175
  local left_mm = geom.left_margin_mm or 6
  local top_mm = geom.top_margin_mm or 4
  local start_qn = geom.score_start_qn or 0
  local gap = page_gap_px or 8

  local ss_mm = (staff_size / 4.0) * (25.4 / 72.27)
  local px_per_mm = dpi / 25.4
  local ss_px = ss_mm * px_per_mm
  local left_px = left_mm * px_per_mm
  local top_px = top_mm * px_per_mm
  local default_page_h = 297.0 * px_per_mm

  local function page_y_offset(pidx)
    if pidx <= 1 then return 0.0 end
    local acc = 0.0
    for p = 1, pidx - 1 do
      local ph = (page_heights and page_heights[p]) or default_page_h
      acc = acc + ph + gap
    end
    return acc
  end

  local sys_by_addr = {}
  local systems = {}
  local raw_cols = {}

  for line in (log_text or ""):gmatch("[^\r\n]+") do
    if line:sub(1, 9) == "SYNC_SYS\t" then
      local pidx_s, idx_s, addr, xoff_s, conf_s, y0_s, y1_s =
        line:match("^SYNC_SYS\t(%d+)\t(%d+)\t(%S+)\t(%S+)\t(%S+)\t(%S+)\t(%S+)")
      if not pidx_s then
        pidx_s = "1"
        idx_s, addr, xoff_s, conf_s, y0_s, y1_s =
          line:match("^SYNC_SYS\t(%d+)\t(%S+)\t(%S+)\t(%S+)\t(%S+)\t(%S+)")
      end
      if idx_s then
        local pidx = tonumber(pidx_s) or 1
        local idx = tonumber(idx_s)
        local xoff = tonumber(xoff_s) or 0
        local conf = tonumber(conf_s) or 0
        local y0 = tonumber(y0_s) or -10
        local y1 = tonumber(y1_s) or 0
        local y_ref = page_y_offset(pidx) + top_px + conf * ss_px
        local sys = {
          page = pidx,
          sid = idx,
          addr = addr,
          xoff_px = left_px + xoff * ss_px,
          y_top_px = y_ref - y1 * ss_px,
          y_bot_px = y_ref - y0 * ss_px,
          cols = {},
        }
        systems[#systems + 1] = sys
        sys_by_addr[addr] = sys
      end
    elseif line:sub(1, 7) == "SYNC_X\t" then
      local addr, num_s, den_s, x_s, nonmus_s =
        line:match("^SYNC_X\t(%S+)\t(%-?%d+)\t(%d+)\t(%S+)\t(%d+)")
      if addr then
        raw_cols[#raw_cols + 1] = {
          addr = addr,
          num = tonumber(num_s),
          den = tonumber(den_s),
          x_rel = tonumber(x_s) or 0,
          nonmus = tonumber(nonmus_s) == 1,
        }
      end
    end
  end

  table.sort(systems, function(a, b) return a.sid < b.sid end)

  for _, rc in ipairs(raw_cols) do
    local sys = sys_by_addr[rc.addr]
    if sys and rc.den and rc.den > 0 then
      local qn = start_qn + (rc.num / rc.den) * 4.0
      local x_px = sys.xoff_px + rc.x_rel * ss_px
      sys.cols[#sys.cols + 1] = { qn = qn, x_px = x_px, nonmus = rc.nonmus }
    end
  end

  for _, sys in ipairs(systems) do
    table.sort(sys.cols, function(a, b)
      if math.abs(a.qn - b.qn) > 1e-6 then return a.qn < b.qn end
      return a.x_px < b.x_px
    end)

    local max_qn = sys.cols[#sys.cols] and sys.cols[#sys.cols].qn or start_qn
    local min_qn = sys.cols[1] and sys.cols[1].qn or start_qn

    local dedup = {}
    for _, c in ipairs(sys.cols) do
      local prev = dedup[#dedup]
      if prev and math.abs(prev.qn - c.qn) < 1e-5 then
        local is_end = math.abs(c.qn - max_qn) < 1e-5 and (max_qn > min_qn + 1e-5)
        if is_end then
          if c.x_px > prev.x_px then dedup[#dedup] = c end
        else
          if (not c.nonmus and prev.nonmus) or (c.nonmus == prev.nonmus and c.x_px > prev.x_px) then
            dedup[#dedup] = c
          end
        end
      else
        dedup[#dedup + 1] = c
      end
    end

    sys.cols = dedup
    sys.qn_start = dedup[1] and dedup[1].qn or start_qn
    sys.qn_end = dedup[#dedup] and dedup[#dedup].qn or sys.qn_start
    sys.x_min_px = dedup[1] and dedup[1].x_px or sys.xoff_px
    sys.x_max_px = dedup[#dedup] and dedup[#dedup].x_px or sys.xoff_px
  end

  for i = 1, #systems - 1 do
    if systems[i].qn_end < systems[i + 1].qn_start - 1e-5 then
      systems[i].qn_end = systems[i + 1].qn_start
    end
  end

  return {
    systems = systems,
    score_start_qn = start_qn,
    score_end_qn = geom.score_end_qn or (systems[#systems] and systems[#systems].qn_end or start_qn),
    dpi = dpi,
  }
end

function M.qn_to_pixel(sync_map, qn)
  if not sync_map or not sync_map.systems or #sync_map.systems == 0 then return nil end
  local systems = sync_map.systems
  local target_sys = systems[#systems]

  if qn <= systems[1].qn_start then
    target_sys = systems[1]
    return {
      sid = target_sys.sid,
      x_px = target_sys.cols[1] and target_sys.cols[1].x_px or target_sys.x_min_px,
      y_top_px = target_sys.y_top_px,
      y_bot_px = target_sys.y_bot_px,
    }
  end

  for i = 1, #systems do
    local s = systems[i]
    local is_last = (i == #systems)
    if (qn >= s.qn_start - 1e-6) and (qn < s.qn_end - 1e-6 or is_last) then
      target_sys = s
      break
    end
  end

  local cols = target_sys.cols
  if #cols == 0 then
    return {
      sid = target_sys.sid,
      x_px = target_sys.x_min_px,
      y_top_px = target_sys.y_top_px,
      y_bot_px = target_sys.y_bot_px,
    }
  end
  if #cols == 1 or qn <= cols[1].qn then
    return {
      sid = target_sys.sid,
      x_px = cols[1].x_px,
      y_top_px = target_sys.y_top_px,
      y_bot_px = target_sys.y_bot_px,
    }
  end
  if qn >= cols[#cols].qn then
    return {
      sid = target_sys.sid,
      x_px = cols[#cols].x_px,
      y_top_px = target_sys.y_top_px,
      y_bot_px = target_sys.y_bot_px,
    }
  end

  local lo, hi = 1, #cols - 1
  while lo <= hi do
    local mid = (lo + hi) // 2
    if qn < cols[mid].qn then
      hi = mid - 1
    elseif qn > cols[mid + 1].qn then
      lo = mid + 1
    else
      lo = mid
      break
    end
  end
  local idx = math.min(math.max(lo, 1), #cols - 1)
  local c0, c1 = cols[idx], cols[idx + 1]
  local dq = c1.qn - c0.qn
  local t = (dq > 1e-6) and ((qn - c0.qn) / dq) or 0.0
  local x_px = c0.x_px + t * (c1.x_px - c0.x_px)

  return {
    sid = target_sys.sid,
    x_px = x_px,
    y_top_px = target_sys.y_top_px,
    y_bot_px = target_sys.y_bot_px,
  }
end

function M.pixel_to_qn(sync_map, x_px, y_px)
  if not sync_map or not sync_map.systems or #sync_map.systems == 0 then return nil end
  local systems = sync_map.systems
  local best_sys = systems[1]
  local best_dist = math.huge

  for _, s in ipairs(systems) do
    local d = 0
    if y_px < s.y_top_px then
      d = s.y_top_px - y_px
    elseif y_px > s.y_bot_px then
      d = y_px - s.y_bot_px
    end
    if d < best_dist then
      best_dist = d
      best_sys = s
    end
  end

  local cols = best_sys.cols
  if #cols == 0 then return best_sys.qn_start end
  if #cols == 1 or x_px <= cols[1].x_px then return cols[1].qn end
  if x_px >= cols[#cols].x_px then return cols[#cols].qn end

  for i = 1, #cols - 1 do
    local c0, c1 = cols[i], cols[i + 1]
    if x_px >= c0.x_px and x_px <= c1.x_px then
      local dx = c1.x_px - c0.x_px
      local t = (dx > 1e-6) and ((x_px - c0.x_px) / dx) or 0.0
      return c0.qn + t * (c1.qn - c0.qn)
    end
  end

  return cols[#cols].qn
end

local KEY_MIDI_SIG = {
  C = { 0, 0 }, G = { 1, 0 }, D = { 2, 0 }, A = { 3, 0 }, E = { 4, 0 }, B = { 5, 0 },
  Gb = { -6, 0 }, Db = { -5, 0 }, Ab = { -4, 0 }, Eb = { -3, 0 }, Bb = { -2, 0 }, F = { -1, 0 },
  Am = { 0, 1 }, Em = { 1, 1 }, Bm = { 2, 1 }, ["F#m"] = { 3, 1 }, ["C#m"] = { 4, 1 }, ["G#m"] = { 5, 1 },
  Ebm = { -6, 1 }, Bbm = { -5, 1 }, Fm = { -4, 1 }, Cm = { -3, 1 }, Gm = { -2, 1 }, Dm = { -1, 1 },
}

local PIECE_TO_GM_MIDI = {
  bd = 36, bd2 = 35, sn = 38, snp = 40, ss = 37, hc = 39,
  hh = 42, hhc = 42, hho = 46, hhho = 46, hhp = 44,
  tomh = 48, tommh = 47, tomml = 45, toml = 43, tomfl = 41,
  cymc = 49, cymca = 57, cymr = 51, rb = 53, cyms = 55, cymch = 52,
  cb = 56, tamb = 54,
}

local function encode_vlq(v)
  v = math.max(0, math.floor(v + 0.5))
  local bytes = { v & 0x7F }
  v = v >> 7
  while v > 0 do
    bytes[#bytes + 1] = (v & 0x7F) | 0x80
    v = v >> 7
  end
  local out = {}
  for i = #bytes, 1, -1 do out[#out + 1] = string.char(bytes[i]) end
  return table.concat(out)
end

local function midi_meta_event(meta_type, data_bytes)
  return string.char(0xFF, meta_type) .. encode_vlq(#data_bytes) .. data_bytes
end

local function pack_midi_track(events)
  table.sort(events, function(a, b)
    if a.tick ~= b.tick then return a.tick < b.tick end
    if a.order ~= b.order then return a.order < b.order end
    return (a.seq or 0) < (b.seq or 0)
  end)
  local body = {}
  local last_tick = 0
  for _, ev in ipairs(events) do
    local dt = math.max(0, ev.tick - last_tick)
    body[#body + 1] = encode_vlq(dt) .. ev.bytes
    last_tick = ev.tick
  end
  body[#body + 1] = "\0\xFF\x2F\0"
  local track_bytes = table.concat(body)
  return "MTrk" .. string.pack(">I4", #track_bytes) .. track_bytes
end

local function choose_gm_program(role, part_name, art_cfg)
  local nl = (part_name or ""):lower()
  if role == "guitar" then
    if nl:find("acoust", 1, true) or nl:find("nylon", 1, true) then return 25 end
    if nl:find("clean", 1, true) or nl:find("jazz", 1, true) then return 27 end
    if (art_cfg and art_cfg.profile_id == "ample_metal_guitar") or nl:find("metal", 1, true) or nl:find("dist", 1, true) or nl:find("lead", 1, true) then
      return 30
    end
    return 29
  elseif role == "bass" then
    if (art_cfg and art_cfg.profile_id == "ample_bass") or nl:find("pick", 1, true) or nl:find("metal", 1, true) then
      return 34
    end
    if nl:find("synth", 1, true) or nl:find("moog", 1, true) then return 38 end
    return 33
  elseif role == "vocals" then
    return 52
  elseif role == "piano" or role == "keyboards" or role == "treble" or role == "bass_clef" then
    if nl:find("rhodes", 1, true) or nl:find("ep", 1, true) or nl:find("electric piano", 1, true) then return 4 end
    if nl:find("organ", 1, true) then return 16 end
    if nl:find("violin", 1, true) then return 40 end
    if nl:find("cello", 1, true) then return 42 end
    if nl:find("string", 1, true) then return 48 end
    if nl:find("pad", 1, true) then return 88 end
    if nl:find("synth", 1, true) or nl:find("lead", 1, true) then return 81 end
    return 0
  end
  return 0
end

local function denom_to_power(denom)
  local d = tonumber(denom) or 4
  if d == 1 then return 0 end
  if d == 2 then return 1 end
  if d == 4 then return 2 end
  if d == 8 then return 3 end
  if d == 16 then return 4 end
  if d == 32 then return 5 end
  return 2
end

function M.build_midi(measures, parts_or_notes, opts)
  opts = opts or {}
  if not measures or #measures == 0 then
    measures = { { index = 1, qn_start = 0, qn_end = 4, num = 4, denom = 4, tempo = 120 } }
  end
  local parts = normalize_parts(parts_or_notes, opts)
  local global_inst = opts.instrument or "guitar"
  local PPQ = 480
  local score_start_qn = measures[1].qn_start
  local score_end_qn = measures[#measures].qn_end

  local function qn_to_tick(qn)
    return math.max(0, math.floor(((qn - score_start_qn) * PPQ) + 0.5))
  end

  -- Pre-filter pitched notes across all parts for key map when not already supplied
  local all_pitched_notes = {}
  local prepared_parts = {}
  for p_idx, p in ipairs(parts) do
    local role = resolve_part_role(p, global_inst)
    local pnotes = p.notes or {}
    local art_cfg = nil
    local cleaned = pnotes
    if role == "guitar" or role == "bass" then
      art_cfg = M.resolve_articulation_config(opts, p.fx_names or opts.fx_names, role == "bass")
      cleaned = M.preprocess_fretted_notes(pnotes, art_cfg)
      for _, n in ipairs(cleaned) do all_pitched_notes[#all_pitched_notes + 1] = n end
    elseif role ~= "drums" then
      cleaned = M.filter_non_fretted_notes(pnotes, opts)
      for _, n in ipairs(cleaned) do all_pitched_notes[#all_pitched_notes + 1] = n end
    end
    prepared_parts[p_idx] = {
      part = p,
      role = role,
      art_cfg = art_cfg,
      notes = cleaned,
    }
  end

  local key_map = opts.key_map or M.detect_key_map(measures, all_pitched_notes, opts.key_sig)

  -- Track 0: Conductor Track (Title, Tempo, Time Signatures, Key Signatures, Project Markers)
  local cond_events = {}
  local seq = 0
  local function add_ev(list, tick, order, bytes)
    seq = seq + 1
    list[#list + 1] = { tick = tick, order = order, seq = seq, bytes = bytes }
  end

  local title = opts.title or "Score"
  add_ev(cond_events, 0, 0, midi_meta_event(0x03, title))

  local cur_num, cur_denom, cur_tempo, cur_key_id = nil, nil, nil, nil
  for mi, m in ipairs(measures) do
    local tick = qn_to_tick(m.qn_start)
    if m.num ~= cur_num or m.denom ~= cur_denom then
      local ts_bytes = string.char(m.num & 0xFF, denom_to_power(m.denom), 24, 8)
      add_ev(cond_events, tick, 1, midi_meta_event(0x58, ts_bytes))
      cur_num, cur_denom = m.num, m.denom
    end
    local bpm = math.max(20, math.min(400, m.tempo or 120))
    if not cur_tempo or math.abs(bpm - cur_tempo) >= 0.25 then
      local us = math.floor(60000000.0 / bpm + 0.5)
      local t_bytes = string.char((us >> 16) & 0xFF, (us >> 8) & 0xFF, us & 0xFF)
      add_ev(cond_events, tick, 1, midi_meta_event(0x51, t_bytes))
      cur_tempo = bpm
    end
    local k_info = (key_map and (key_map[mi] or key_map[1])) or nil
    if k_info and k_info.id ~= cur_key_id then
      local sig = KEY_MIDI_SIG[k_info.id] or { 0, 0 }
      local ks_bytes = string.char(sig[1] & 0xFF, sig[2] & 0xFF)
      add_ev(cond_events, tick, 1, midi_meta_event(0x59, ks_bytes))
      cur_key_id = k_info.id
    end
  end

  for _, mk in ipairs(opts.markers or {}) do
    if mk.qn and mk.qn >= score_start_qn - 1e-4 and mk.qn <= score_end_qn + 1e-4 and mk.name and mk.name ~= "" then
      add_ev(cond_events, qn_to_tick(mk.qn), 2, midi_meta_event(0x06, mk.name))
    end
  end

  local track_chunks = { pack_midi_track(cond_events) }

  -- Instrument tracks (Track 1..N)
  local next_ch = 0
  local function alloc_channel(is_drums)
    if is_drums then return 9 end
    if next_ch == 9 then next_ch = 10 end
    local ch = next_ch
    next_ch = (next_ch + 1) % 16
    if next_ch == 9 then next_ch = 10 end
    return ch
  end

  local grid_div = (opts.grid_div == 32) and 32 or 16
  local q_step_ticks = (grid_div == 32) and (PPQ // 8) or (PPQ // 4)

  for p_idx, entry in ipairs(prepared_parts) do
    local role = entry.role
    local p = entry.part
    local is_drums = (role == "drums")
    local ch = alloc_channel(is_drums)
    local tr_events = {}

    local track_label = p.name or ("Track " .. tostring(p_idx))
    local inst_label = track_label
    if role == "guitar" then
      local t_spec = GUITAR_TUNING_BY_ID[opts.guitar_tuning or "standard"] or M.GUITAR_TUNINGS[1]
      local cap = tonumber(opts.capo) or 0
      inst_label = track_label .. " [" .. t_spec.label .. (cap > 0 and (", Capo " .. cap) or "") .. "]"
    elseif role == "bass" then
      local t_spec = BASS_TUNING_BY_ID[opts.bass_tuning or "bass_4"] or M.BASS_TUNINGS[1]
      inst_label = track_label .. " [" .. t_spec.label .. "]"
    end

    add_ev(tr_events, 0, 0, midi_meta_event(0x03, track_label))
    add_ev(tr_events, 0, 1, midi_meta_event(0x04, inst_label))
    if not is_drums then
      local prog = choose_gm_program(role, track_label, entry.art_cfg)
      add_ev(tr_events, 0, 3, string.char(0xC0 | ch, prog & 0x7F))
    end

    if is_drums then
      local fallback = M.detect_fallback_preset(entry.notes, p.fx_names or opts.fx_names)
      local map_id = opts.map_id or "auto"
      for _, n in ipairs(entry.notes) do
        if n.qn >= score_start_qn - 1e-4 and n.qn <= score_end_qn + 1e-4 then
          local piece = M.resolve_piece(n, map_id, fallback)
          local gm_pitch = (piece and PIECE_TO_GM_MIDI[piece]) or math.max(0, math.min(127, math.floor((n.pitch or 36) + 0.5)))
          local vel = math.max(1, math.min(127, math.floor((n.vel or 96) + 0.5)))
          local t_on = qn_to_tick(n.qn)
          local t_off = t_on + (PPQ // 4)
          add_ev(tr_events, t_on, 6, string.char(0x90 | ch, gm_pitch & 0x7F, vel))
          add_ev(tr_events, t_off, 4, string.char(0x80 | ch, gm_pitch & 0x7F, 0))
        end
      end
    else
      local sorted_notes = {}
      for i, n in ipairs(entry.notes) do sorted_notes[i] = n end
      table.sort(sorted_notes, function(a, b)
        if math.abs((a.qn or 0) - (b.qn or 0)) > 1e-6 then return (a.qn or 0) < (b.qn or 0) end
        return (a.pitch or 60) < (b.pitch or 60)
      end)

      local in_pm = false
      for _, n in ipairs(sorted_notes) do
        if n.qn >= score_start_qn - 1e-4 and n.qn <= score_end_qn + 1e-4 then
          local pitch = math.max(0, math.min(127, math.floor((n.pitch or 60) + 0.5)))
          local vel = math.max(1, math.min(127, math.floor((n.vel or 90) + 0.5)))
          if n.is_accent and vel < 120 then vel = 122 end

          local raw_on = qn_to_tick(n.qn)
          local raw_end = qn_to_tick((n.end_qn and n.end_qn > n.qn) and n.end_qn or (n.qn + 0.25))
          local t_on = math.floor(raw_on / q_step_ticks + 0.5) * q_step_ticks
          local t_dur = math.max(q_step_ticks, math.floor((raw_end - raw_on) / q_step_ticks + 0.5) * q_step_ticks)

          if n.is_dead then
            t_dur = math.max(30, math.floor(t_dur * 0.25))
            add_ev(tr_events, t_on, 5, midi_meta_event(0x01, "X"))
          elseif n.is_pm then
            t_dur = math.max(60, math.floor(t_dur * 0.70))
            if not in_pm then
              add_ev(tr_events, t_on, 5, midi_meta_event(0x01, "P.M."))
              in_pm = true
            end
          else
            if in_pm then
              add_ev(tr_events, t_on, 5, midi_meta_event(0x01, "Open"))
              in_pm = false
            end
          end

          add_ev(tr_events, t_on, 6, string.char(0x90 | ch, pitch, vel))
          add_ev(tr_events, t_on + t_dur, 4, string.char(0x80 | ch, pitch, 0))
        end
      end

      for _, l in ipairs(p.lyrics or {}) do
        if l.qn and l.qn >= score_start_qn - 1e-4 and l.qn <= score_end_qn + 1e-4 and l.text and l.text ~= "" then
          add_ev(tr_events, qn_to_tick(l.qn), 5, midi_meta_event(0x05, l.text))
        end
      end
    end

    track_chunks[#track_chunks + 1] = pack_midi_track(tr_events)
  end

  local header = "MThd"
    .. string.pack(">I4", 6)
    .. string.pack(">I2", 1)
    .. string.pack(">I2", #track_chunks)
    .. string.pack(">I2", PPQ)

  return header .. table.concat(track_chunks)
end

return M
