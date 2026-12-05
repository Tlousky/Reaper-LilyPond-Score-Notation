local info = debug.getinfo(1, "S")
local this_file = info and info.source and info.source:sub(2) or ""
local tests_dir = this_file:match("^(.*)[/\\][^/\\]+$") or "."
local root_dir = tests_dir:match("^(.*)[/\\][^/\\]+$") or "."
package.path = root_dir .. "/?.lua;" .. package.path

local core = require("score_notation_core")

local SEP = package.config:sub(1, 1)
local IS_WINDOWS = (SEP == "\\")

local function sh_quote(s)
  return "'" .. tostring(s):gsub("'", "'\\''") .. "'"
end

local function file_exists(path)
  if not path or path == "" then return false end
  local f = io.open(path, "rb")
  if f then f:close(); return true end
  return false
end

local function read_all(path)
  local f = io.open(path, "rb")
  if not f then return nil end
  local data = f:read("*a")
  f:close()
  return data
end

local function write_all(path, content)
  local f = io.open(path, "wb")
  if not f then return false end
  f:write(content)
  f:close()
  return true
end

local function ensure_dir(dir_path)
  if IS_WINDOWS then
    os.execute('if not exist "' .. dir_path .. '" mkdir "' .. dir_path .. '"')
  else
    os.execute("mkdir -p " .. sh_quote(dir_path))
  end
end

local function first_line_from_cmd(cmd)
  local p = io.popen(cmd)
  if not p then return nil end
  local line = p:read("*l")
  p:close()
  if line then
    line = line:match("^%s*(.-)%s*$")
    if line ~= "" then return line end
  end
  return nil
end

local function find_lilypond()
  local env = os.getenv("LILYPOND_EXE")
  if file_exists(env) then return env end

  if IS_WINDOWS then
    local local_app = os.getenv("LOCALAPPDATA") or ""
    if local_app ~= "" then
      local found = first_line_from_cmd(
        'dir /b /s "' .. local_app .. '\\Microsoft\\WinGet\\Packages\\*lilypond.exe" 2>nul')
      if file_exists(found) then return found end
    end
    local win_candidates = {
      "C:\\Program Files\\LilyPond\\usr\\bin\\lilypond.exe",
      "C:\\Program Files\\LilyPond\\bin\\lilypond.exe",
      "C:\\ProgramData\\chocolatey\\bin\\lilypond.exe",
    }
    for _, c in ipairs(win_candidates) do
      if file_exists(c) then return c end
    end
    local w = first_line_from_cmd("where lilypond.exe 2>nul")
    if file_exists(w) then return w end
  else
    local home = os.getenv("HOME") or ""
    local posix_candidates = {
      "/opt/homebrew/bin/lilypond",
      "/usr/local/bin/lilypond",
      "/opt/local/bin/lilypond",
      "/usr/bin/lilypond",
      "/snap/bin/lilypond",
      home .. "/.local/bin/lilypond",
      "/Applications/LilyPond.app/Contents/Resources/bin/lilypond",
    }
    for _, c in ipairs(posix_candidates) do
      if file_exists(c) then return c end
    end
    local w = first_line_from_cmd("command -v lilypond 2>/dev/null")
    if file_exists(w) then return w end
  end
  return nil
end

local LILYPOND_EXE = find_lilypond()
assert(LILYPOND_EXE, "LilyPond 2.24+ executable not found. Install LilyPond or set LILYPOND_EXE.")

local OUT_DIR = tests_dir .. SEP .. "out"
ensure_dir(OUT_DIR)

local function read_png_size(path)
  local data = read_all(path)
  if not data or #data < 24 then return nil, nil end
  if data:sub(1, 8) ~= "\137PNG\r\n\26\n" then return nil, nil end
  local w = string.unpack(">I4", data, 17)
  local h = string.unpack(">I4", data, 21)
  return w, h
end

local function compile_ly(name, ly_code, flags, ext)
  local ly_path = OUT_DIR .. SEP .. name .. ".ly"
  local out_prefix = OUT_DIR .. SEP .. name
  local log_path = OUT_DIR .. SEP .. name .. ".log"
  local target_path = out_prefix .. ext

  os.remove(target_path)
  os.remove(log_path)
  assert(write_all(ly_path, ly_code), "Failed to write " .. ly_path)

  local t0 = os.clock()
  local ok
  if IS_WINDOWS then
    local cmd_path = OUT_DIR .. SEP .. name .. "_run.cmd"
    local cmd_body = table.concat({
      "@echo off",
      "set GIO_USE_VFS=local",
      string.format('"%s" %s -o "%s" "%s" > "%s" 2>&1', LILYPOND_EXE, flags, out_prefix, ly_path, log_path),
      "exit /b %ERRORLEVEL%",
      "",
    }, "\r\n")
    assert(write_all(cmd_path, cmd_body))
    ok = os.execute('cmd.exe /D /C ""' .. cmd_path .. '""')
    os.remove(cmd_path)
  else
    local cmd = string.format("GIO_USE_VFS=local %s %s -o %s %s > %s 2>&1",
      sh_quote(LILYPOND_EXE), flags, sh_quote(out_prefix), sh_quote(ly_path), sh_quote(log_path))
    ok = os.execute(cmd)
  end
  local dt = os.clock() - t0
  local log_text = read_all(log_path) or ""

  assert(ok == true or ok == 0,
    string.format("LilyPond failed for %s:\n%s", name, log_text))
  assert(file_exists(target_path),
    string.format("Expected output %s missing:\n%s", target_path, log_text))
  return target_path, log_text, dt
end

local function count_warnings(log_text)
  local n = 0
  for line in (log_text or ""):gmatch("[^\r\n]+") do
    if line:find("warning:", 1, true) or line:find("error:", 1, true) then
      n = n + 1
    end
  end
  return n
end

local function verify_sync_roundtrip(sync_map, measures, w, h, label)
  assert(#sync_map.systems >= 1, label .. ": expected >= 1 system")
  local max_err = 0
  for _, m in ipairs(measures) do
    local p = core.qn_to_pixel(sync_map, m.qn_start)
    assert(p, label .. ": qn_to_pixel nil at bar " .. m.index)
    assert(p.x_px >= 0 and p.x_px <= w + 15, string.format("%s: x_px %.1f out of [0, %d]", label, p.x_px, w))
    assert(p.y_top_px >= -20 and p.y_bot_px <= h + 20, string.format("%s: y [%.1f, %.1f] out of [0, %d]", label, p.y_top_px, p.y_bot_px, h))
    local rt = core.pixel_to_qn(sync_map, p.x_px, (p.y_top_px + p.y_bot_px) * 0.5)
    local err = math.abs(rt - m.qn_start)
    if err > max_err then max_err = err end
  end
  assert(max_err < 0.05, string.format("%s: sync roundtrip error %.4f QN too high", label, max_err))
  return max_err
end

local function make_measures(count, num, denom, tempo)
  num = num or 4
  denom = denom or 4
  tempo = tempo or 120
  local bar_qn = num * (4.0 / denom)
  local ms = {}
  for i = 1, count do
    ms[i] = {
      index = i,
      qn_start = (i - 1) * bar_qn,
      qn_end = i * bar_qn,
      num = num,
      denom = denom,
      tempo = tempo,
    }
  end
  return ms
end

print("Using LilyPond: " .. LILYPOND_EXE)
print("=== 1. Pitch, Key Detection & Chord Detection Unit Checks ===")

assert(core.midi_to_ly_pitch(60, false) == "c'", "MIDI 60 must be c'")
assert(core.midi_to_ly_pitch(40, false) == "e,", "MIDI 40 must be e,")
assert(core.midi_to_ly_pitch(28, false) == "e,,", "MIDI 28 must be e,,")
assert(core.midi_to_ly_pitch(63, true) == "ees'", "MIDI 63 flat must be ees'")
assert(core.midi_to_ly_pitch(66, false) == "fis'", "MIDI 66 sharp must be fis'")

assert(core.detect_chord_from_pitches({ 48, 52, 55 }, false) == "c", "C major failed")
assert(core.detect_chord_from_pitches({ 45, 48, 52 }, false) == "a:m", "A minor failed")
assert(core.detect_chord_from_pitches({ 43, 47, 50, 53 }, false) == "g:7", "G7 failed")
assert(core.detect_chord_from_pitches({ 40, 47 }, false) == "e:5", "E5 power chord failed")
assert(core.detect_chord_from_pitches({ 52, 55, 60 }, false) == "c/e", "C/E slash chord failed")

local g_maj_notes = {
  { qn = 0, end_qn = 1, pitch = 67 },
  { qn = 1, end_qn = 2, pitch = 71 },
  { qn = 2, end_qn = 3, pitch = 74 },
  { qn = 3, end_qn = 4, pitch = 66 },
  { qn = 4, end_qn = 6, pitch = 67 },
}
local det_key = core.detect_key(g_maj_notes, "auto")
assert(det_key.id == "G", "Expected G major auto-detect, got " .. tostring(det_key.id))
print("[PASS] Pitch conversion, Krumhansl key detection (G maj), and chord recognition verified")

print("\n=== 2. Drums Preset Verification ===")
do
  local ms = make_measures(4, 4, 4, 120)
  local notes = {}
  for bar = 0, 3 do
    local b0 = bar * 4.0
    for step = 0, 7 do
      notes[#notes + 1] = { qn = b0 + step * 0.5, pitch = (step == 0 and bar == 0) and 49 or 42, vel = 95 }
    end
    notes[#notes + 1] = { qn = b0 + 0.0, pitch = 36, vel = 112 }
    notes[#notes + 1] = { qn = b0 + 1.0, pitch = 38, vel = 108 }
    notes[#notes + 1] = { qn = b0 + 2.5, pitch = 36, vel = 105 }
    notes[#notes + 1] = { qn = b0 + 3.0, pitch = 38, vel = 110 }
    notes[#notes + 1] = { qn = b0 + 3.75, pitch = 38, vel = 32 }
  end
  local ly, geom = core.build_lilypond(ms, { { id = "d1", name = "Drums", notes = notes } }, {
    instrument = "drums",
    map_id = "gm",
    drum_style = "compact",
    voice_mode = "hands_feet",
    layout_mode = "wrapped",
    dpi = 170,
  })
  local png, log, dt = compile_ly("test_drums", ly, "-dbackend=cairo --png -dresolution=" .. geom.dpi, ".png")
  local w, h = read_png_size(png)
  assert(w and w > 400 and h > 100)
  assert(count_warnings(log) == 0, "Drums warnings:\n" .. log)
  local sm = core.parse_sync_log(log, geom)
  local err = verify_sync_roundtrip(sm, ms, w, h, "Drums")
  print(string.format("[PASS] Drums Compact Kit PNG: %.2fs, %dx%d px, zero warnings, max_sync_err=%.5f QN", dt, w, h, err))
end

print("\n=== 3. Guitar Preset Verification (Staff+Tab, Chords+Fretboards, Drop D + Capo II, 7-String) ===")
do
  local ms = make_measures(4, 4, 4, 110)
  local gtr_notes = {
    -- Bar 1: Em chord arpeggio + strum
    { qn = 0.0, end_qn = 2.0, pitch = 40, vel = 100 },
    { qn = 0.0, end_qn = 2.0, pitch = 47, vel = 95 },
    { qn = 0.0, end_qn = 2.0, pitch = 52, vel = 95 },
    { qn = 0.0, end_qn = 2.0, pitch = 55, vel = 95 },
    { qn = 2.0, end_qn = 2.5, pitch = 59, vel = 90 },
    { qn = 2.5, end_qn = 3.0, pitch = 64, vel = 120 }, -- accent
    { qn = 3.0, end_qn = 3.5, pitch = 55, vel = 28 },  -- dead note
    { qn = 3.5, end_qn = 4.0, pitch = 52, vel = 90 },
    -- Bar 2: C major chord sustained across barline into bar 3
    { qn = 4.0, end_qn = 9.0, pitch = 48, vel = 96 },
    { qn = 4.0, end_qn = 9.0, pitch = 52, vel = 96 },
    { qn = 4.0, end_qn = 9.0, pitch = 55, vel = 96 },
    { qn = 4.0, end_qn = 9.0, pitch = 60, vel = 96 },
    -- Bar 3 beat 2: G major
    { qn = 9.0, end_qn = 12.0, pitch = 43, vel = 100 },
    { qn = 9.0, end_qn = 12.0, pitch = 47, vel = 95 },
    { qn = 9.0, end_qn = 12.0, pitch = 50, vel = 95 },
    { qn = 9.0, end_qn = 12.0, pitch = 55, vel = 95 },
    -- Bar 4: D major
    { qn = 12.0, end_qn = 16.0, pitch = 50, vel = 100 },
    { qn = 12.0, end_qn = 16.0, pitch = 57, vel = 95 },
    { qn = 12.0, end_qn = 16.0, pitch = 62, vel = 95 },
    { qn = 12.0, end_qn = 16.0, pitch = 66, vel = 95 },
  }

  local ly, geom = core.build_lilypond(ms, { { id = "g1", name = "Acoustic Guitar", notes = gtr_notes } }, {
    instrument = "guitar",
    guitar_view = "staff_tab",
    guitar_tuning = "standard",
    capo = 0,
    chords_mode = "fretboards",
    key_sig = "auto",
    art_profile = "custom",
    low_vel_mode = "dead_note",
    pm_vel_max = 32,
    layout_mode = "wrapped",
    dpi = 170,
  })
  assert(ly:find("predefined%-guitar%-fretboards%.ly"), "Expected fretboard include")
  assert(ly:find("\\new ChordNames"), "Expected ChordNames context")
  assert(ly:find("\\new FretBoards"), "Expected FretBoards context")
  assert(ly:find("\\clef \"treble_8\""), "Expected treble_8 clef")
  assert(ly:find("\\tabFullNotation"), "Expected tabFullNotation")
  assert(ly:find("\\deadNote"), "Expected deadNote for low velocity")

  local png, log, dt = compile_ly("test_guitar_fretboards", ly, "-dbackend=cairo --png -dresolution=" .. geom.dpi, ".png")
  local w, h = read_png_size(png)
  assert(w and w > 400 and h > 200)
  assert(count_warnings(log) == 0, "Guitar Staff+Tab+Fretboards warnings:\n" .. log)
  local sm = core.parse_sync_log(log, geom)
  local err = verify_sync_roundtrip(sm, ms, w, h, "Guitar")
  print(string.format("[PASS] Guitar Staff+Tab+Chords+Fretboards PNG: %.2fs, %dx%d px, zero warnings, max_sync_err=%.5f QN", dt, w, h, err))

  -- Drop D + Capo II (physically playable Capo II chords: F#m, D, A, E)
  local capo_notes = {
    { qn = 0.0, end_qn = 4.0, pitch = 42, vel = 100 }, -- F#2
    { qn = 0.0, end_qn = 4.0, pitch = 49, vel = 95 },  -- C#3
    { qn = 0.0, end_qn = 4.0, pitch = 54, vel = 95 },  -- F#3
    { qn = 0.0, end_qn = 4.0, pitch = 57, vel = 95 },  -- A3
    { qn = 4.0, end_qn = 8.0, pitch = 45, vel = 100 }, -- A2
    { qn = 4.0, end_qn = 8.0, pitch = 52, vel = 95 },  -- E3
    { qn = 4.0, end_qn = 8.0, pitch = 57, vel = 95 },  -- A3
    { qn = 4.0, end_qn = 8.0, pitch = 61, vel = 95 },  -- C#4
    { qn = 8.0, end_qn = 12.0, pitch = 40, vel = 100 }, -- E2 (open low string in Drop D + Capo II)
    { qn = 8.0, end_qn = 12.0, pitch = 47, vel = 95 },  -- B2
    { qn = 8.0, end_qn = 12.0, pitch = 52, vel = 95 },  -- E3
    { qn = 8.0, end_qn = 12.0, pitch = 59, vel = 95 },  -- B3
    { qn = 12.0, end_qn = 16.0, pitch = 45, vel = 100 },
    { qn = 12.0, end_qn = 16.0, pitch = 52, vel = 95 },
    { qn = 12.0, end_qn = 16.0, pitch = 57, vel = 95 },
    { qn = 12.0, end_qn = 16.0, pitch = 61, vel = 95 },
  }
  local ly_capo, geom_capo = core.build_lilypond(ms, { { id = "g2", name = "Lead Guitar", notes = capo_notes } }, {
    instrument = "guitar",
    guitar_view = "staff_tab",
    guitar_tuning = "drop_d",
    capo = 2,
    chords_mode = "names",
    for_pdf_export = true,
  })
  assert(ly_capo:find("Capo II", 1, true), "Expected Capo II in subtitle")
  local pdf_capo, log_capo, dt_capo = compile_ly("test_guitar_capo", ly_capo, "-dbackend=cairo --pdf", ".pdf")
  assert(count_warnings(log_capo) == 0, "Guitar Drop D + Capo II warnings:\n" .. log_capo)
  print(string.format("[PASS] Guitar Drop D + Capo II PDF: %.2fs, %d bytes, zero warnings", dt_capo, #(read_all(pdf_capo) or "")))
end

print("\n=== 4. Bass Preset Verification (4-String & 5-String Staff+Tab) ===")
do
  local ms = make_measures(4, 4, 4, 100)
  local bass_notes = {
    { qn = 0.0, end_qn = 1.0, pitch = 28, vel = 105 }, -- E1
    { qn = 1.0, end_qn = 2.0, pitch = 31, vel = 95 },  -- G1
    { qn = 2.0, end_qn = 3.0, pitch = 33, vel = 100 }, -- A1
    { qn = 3.0, end_qn = 4.0, pitch = 35, vel = 90 },  -- B1
    { qn = 4.0, end_qn = 6.0, pitch = 23, vel = 110 }, -- Low B0 (5-string)
    { qn = 6.0, end_qn = 8.0, pitch = 28, vel = 100 },
    { qn = 8.0, end_qn = 12.0, pitch = 33, vel = 95 },
    { qn = 12.0, end_qn = 16.0, pitch = 28, vel = 100 },
  }
  local ly, geom = core.build_lilypond(ms, { { id = "b1", name = "5-String Bass", notes = bass_notes } }, {
    instrument = "bass",
    bass_view = "staff_tab",
    bass_tuning = "bass_5",
    chords_mode = "off",
    layout_mode = "wrapped",
    dpi = 170,
  })
  assert(ly:find("\\clef \"bass_8\""), "Expected bass_8 clef")
  assert(ly:find("b,,,"), "Expected 5-string low B0 tuning")
  local png, log, dt = compile_ly("test_bass_5str", ly, "-dbackend=cairo --png -dresolution=" .. geom.dpi, ".png")
  local w, h = read_png_size(png)
  assert(w and w > 400 and h > 150)
  assert(count_warnings(log) == 0, "Bass 5-string warnings:\n" .. log)
  local sm = core.parse_sync_log(log, geom)
  local err = verify_sync_roundtrip(sm, ms, w, h, "Bass")
  print(string.format("[PASS] Bass 5-String Staff+Tab PNG: %.2fs, %dx%d px, zero warnings, max_sync_err=%.5f QN", dt, w, h, err))
end

print("\n=== 5. Keyboards Multi-Track & Multi-Part Verification ===")
do
  local ms = make_measures(4, 4, 4, 96)
  local piano_notes = {
    -- LH bass + RH chords across split C4 (60)
    { qn = 0.0, end_qn = 4.0, pitch = 48, vel = 90 },
    { qn = 0.0, end_qn = 4.0, pitch = 55, vel = 85 },
    { qn = 0.0, end_qn = 2.0, pitch = 60, vel = 92 },
    { qn = 0.0, end_qn = 2.0, pitch = 64, vel = 92 },
    { qn = 0.0, end_qn = 2.0, pitch = 67, vel = 92 },
    { qn = 2.0, end_qn = 4.0, pitch = 62, vel = 88 },
    { qn = 2.0, end_qn = 4.0, pitch = 65, vel = 88 },
    { qn = 2.0, end_qn = 4.0, pitch = 69, vel = 88 },
    { qn = 4.0, end_qn = 8.0, pitch = 45, vel = 90 },
    { qn = 4.0, end_qn = 8.0, pitch = 60, vel = 90 },
    { qn = 4.0, end_qn = 8.0, pitch = 64, vel = 90 },
    { qn = 4.0, end_qn = 8.0, pitch = 69, vel = 90 },
  }
  local synth_lead = {
    { qn = 0.0, end_qn = 1.0, pitch = 72, vel = 100 },
    { qn = 1.0, end_qn = 2.0, pitch = 74, vel = 100 },
    { qn = 2.0, end_qn = 4.0, pitch = 76, vel = 100 },
    { qn = 4.0, end_qn = 6.0, pitch = 79, vel = 105 },
    { qn = 6.0, end_qn = 8.0, pitch = 76, vel = 95 },
  }
  local synth_bass = {
    { qn = 0.0, end_qn = 4.0, pitch = 36, vel = 100 },
    { qn = 4.0, end_qn = 8.0, pitch = 33, vel = 100 },
  }

  local kb_parts = {
    { id = "k1", name = "Grand Piano", notes = piano_notes, staff_mode = "auto" },
    { id = "k2", name = "Synth Lead",  notes = synth_lead,  staff_mode = "auto" },
    { id = "k3", name = "Moog Bass",   notes = synth_bass,  staff_mode = "auto" },
  }

  local ly, geom = core.build_lilypond(ms, kb_parts, {
    instrument = "keyboards",
    kb_layout = "multi_part",
    split_pitch = 60,
    chords_mode = "names",
    layout_mode = "wrapped",
    dpi = 170,
  })
  assert(ly:find("\\new StaffGroup"), "Expected StaffGroup for multi-part keyboards")
  assert(ly:find("\\new PianoStaff"), "Expected PianoStaff for Grand Piano")
  assert(ly:find('instrumentName = "Grand Piano"', 1, true), "Expected Grand Piano label")
  assert(ly:find('instrumentName = "Synth Lead"', 1, true), "Expected Synth Lead label")
  assert(ly:find('instrumentName = "Moog Bass"', 1, true), "Expected Moog Bass label")

  local png, log, dt = compile_ly("test_keyboards_multipart", ly, "-dbackend=cairo --png -dresolution=" .. geom.dpi, ".png")
  local w, h = read_png_size(png)
  assert(w and w > 400 and h > 250)
  assert(count_warnings(log) == 0, "Keyboards multi-part PNG warnings:\n" .. log)
  local sm = core.parse_sync_log(log, geom)
  local err = verify_sync_roundtrip(sm, ms, w, h, "Keyboards Multi-Part")
  print(string.format("[PASS] Keyboards 3-Track Multi-Part PNG: %.2fs, %dx%d px, zero warnings, max_sync_err=%.5f QN", dt, w, h, err))

  local ly_pdf = core.build_lilypond(ms, kb_parts, {
    instrument = "keyboards",
    kb_layout = "multi_part",
    split_pitch = 60,
    chords_mode = "names",
    for_pdf_export = true,
    title = "Multi-Part Keyboard Arrangement",
  })
  local pdf, log_pdf, dt_pdf = compile_ly("test_keyboards_multipart_pdf", ly_pdf, "-dbackend=cairo --pdf", ".pdf")
  assert(count_warnings(log_pdf) == 0, "Keyboards multi-part PDF warnings:\n" .. log_pdf)
  print(string.format("[PASS] Keyboards 3-Track Multi-Part PDF: %.2fs, %d bytes, zero warnings", dt_pdf, #(read_all(pdf) or "")))

  -- Merged Grand Staff mode
  local ly_merge = core.build_lilypond(ms, kb_parts, {
    instrument = "keyboards",
    kb_layout = "merge_grand",
    split_pitch = 60,
    for_pdf_export = true,
  })
  assert(not ly_merge:find("\\new StaffGroup"), "Merged Grand should not wrap in StaffGroup")
  assert(ly_merge:find("\\new PianoStaff"), "Merged Grand must use PianoStaff")
  local _, log_m, dt_m = compile_ly("test_keyboards_merged", ly_merge, "-dbackend=cairo --pdf", ".pdf")
  assert(count_warnings(log_m) == 0, "Keyboards merged warnings:\n" .. log_m)
  print(string.format("[PASS] Keyboards Merged Grand Staff PDF: %.2fs, zero warnings", dt_m))
end

print("\n=== 6. Vocals Preset Verification (Lead Sheet + Lyrics + ChoirStaff) ===")
do
  local ms = make_measures(2, 4, 4, 108)
  local lead_vox = {
    { qn = 0.0, end_qn = 1.0, pitch = 64, vel = 95 },
    { qn = 1.0, end_qn = 2.0, pitch = 67, vel = 98 },
    { qn = 2.0, end_qn = 3.0, pitch = 69, vel = 100 },
    { qn = 3.0, end_qn = 4.0, pitch = 67, vel = 95 },
    { qn = 4.0, end_qn = 6.0, pitch = 64, vel = 92 },
    { qn = 6.0, end_qn = 8.0, pitch = 60, vel = 90 },
  }
  local lead_lyrics = {
    { qn = 0.0, text = "Sing-" },
    { qn = 1.0, text = "ing" },
    { qn = 2.0, text = "in" },
    { qn = 3.0, text = "the" },
    { qn = 4.0, text = "moon-" },
    { qn = 6.0, text = "light" },
  }
  local harmony_vox = {
    { qn = 0.0, end_qn = 1.0, pitch = 60, vel = 85 },
    { qn = 1.0, end_qn = 2.0, pitch = 64, vel = 85 },
    { qn = 2.0, end_qn = 3.0, pitch = 65, vel = 85 },
    { qn = 3.0, end_qn = 4.0, pitch = 64, vel = 85 },
    { qn = 4.0, end_qn = 6.0, pitch = 60, vel = 85 },
    { qn = 6.0, end_qn = 8.0, pitch = 55, vel = 85 },
  }

  local ly, geom = core.build_lilypond(ms, {
    { id = "v1", name = "Lead Vocal", notes = lead_vox, lyrics = lead_lyrics },
    { id = "v2", name = "Harmony",    notes = harmony_vox, lyrics = lead_lyrics },
  }, {
    instrument = "vocals",
    vocal_clef = "auto",
    chords_mode = "off",
    layout_mode = "wrapped",
    dpi = 170,
  })
  assert(ly:find("\\new ChoirStaff"), "Expected ChoirStaff for multi-track vocals")
  assert(ly:find("\\autoBeamOff"), "Expected autoBeamOff for vocals")
  assert(ly:find("\\lyricsto \"vocal_1\""), "Expected lyricsto vocal_1")
  assert(ly:find('"Sing" -- "ing"', 1, true), "Expected hyphenated lyrics")

  local png, log, dt = compile_ly("test_vocals_choir", ly, "-dbackend=cairo --png -dresolution=" .. geom.dpi, ".png")
  local w, h = read_png_size(png)
  assert(w and w > 400 and h > 150)
  assert(count_warnings(log) == 0, "Vocals ChoirStaff warnings:\n" .. log)
  local sm = core.parse_sync_log(log, geom)
  local err = verify_sync_roundtrip(sm, ms, w, h, "Vocals")
  print(string.format("[PASS] Vocals 2-Part ChoirStaff + Lyrics PNG: %.2fs, %dx%d px, zero warnings, max_sync_err=%.5f QN", dt, w, h, err))
end

print("\n=== 7. UI Toolbar Ordering, Multi-Track Keyboards & Export Dialog Harness ===")
do
  local function make_ui_harness(opts)
    local ext_state = {
      lilypond_path = opts.lilypond_path or LILYPOND_EXE,
      instrument = opts.instrument or "guitar",
      custom_multi_track = opts.custom_multi_track or "0",
      export_format = opts.export_format or "pdf",
      scope = opts.scope or "track",
    }
    local exec_calls = {}
    local combo_order = {}
    local tracks = {
      { name = "Grand Piano", guid = "{GUID-PIANO}", notes = {
        { s = 0, e = 960, p = 48, v = 90 }, { s = 0, e = 960, p = 64, v = 95 },
      }},
      { name = "Synth Lead", guid = "{GUID-SYNTH}", notes = {
        { s = 0, e = 480, p = 72, v = 100 }, { s = 480, e = 960, p = 76, v = 100 },
      }},
    }

    local mock_imgui = setmetatable({
      ImageFlags_NoErrors = 0,
      WindowFlags_HorizontalScrollbar = 1,
      WindowFlags_None = 0,
      ChildFlags_Borders = 1,
      Col_ChildBg = 1,
      HoveredFlags_ChildWindows = 1,
      Mod_Ctrl = 1,
      Mod_Super = 2,
      Cond_FirstUseEver = 1,
      ConfigFlags_DockingEnable = 1,
      CreateContext = function() return {} end,
      SetNextWindowSize = function() end,
      Begin = function() return true, true end,
      End = function() end,
      SetNextItemWidth = function() end,
      BeginCombo = function(_, label)
        combo_order[#combo_order + 1] = label
        if opts.open_multi_tracks and label == "##tracks_multi" then return true end
        return false
      end,
      EndCombo = function() end,
      Selectable = function() return false end,
      SetItemDefaultFocus = function() end,
      Separator = function() end,
      SameLine = function() end,
      SmallButton = function() return false end,
      Button = function(_, label)
        if label == "Auto Matching" and opts.click_auto_matching then
          opts.click_auto_matching = false
          return true
        end
        if label == "Save..." and opts.click_save then
          opts.click_save = false
          return true
        end
        return false
      end,
      Checkbox = function(_, _, val) return false, val end,
      TextDisabled = function() end,
      TextColored = function() end,
      PushStyleColor = function() end,
      PopStyleColor = function() end,
      BeginChild = function() return false end,
      EndChild = function() end,
      Spacing = function() end,
    }, { __index = function() return function() return false end end })

    package.loaded["imgui"] = function() return mock_imgui end
    local deferred = nil

    _G.reaper = {
      ImGui_GetBuiltinPath = function() return tests_dir end,
      GetExtState = function(_, k) return ext_state[k] or "" end,
      SetExtState = function(_, k, v) ext_state[k] = v end,
      GetResourcePath = function() return OUT_DIR end,
      file_exists = file_exists,
      RecursiveCreateDirectory = ensure_dir,
      time_precise = os.clock,
      CountTracks = function() return #tracks end,
      GetTrack = function(_, idx) return tracks[idx + 1] end,
      GetSelectedTrack = function() return tracks[1] end,
      GetTrackName = function(tr) return true, tr.name end,
      GetTrackGUID = function(tr) return tr.guid end,
      GetTrackMIDINoteNameEx = function() return "" end,
      ValidatePtr2 = function() return true end,
      TrackFX_GetCount = function() return 0 end,
      CountTrackMediaItems = function() return 1 end,
      GetTrackMediaItem = function(tr) return { track = tr } end,
      GetActiveTake = function(it) return { track = it.track } end,
      TakeIsMIDI = function() return true end,
      GetMediaItemInfo_Value = function(_, k)
        if k == "B_MUTE" then return 0 end
        if k == "D_POSITION" then return 0.0 end
        if k == "D_LENGTH" then return 4.0 end
        return 1
      end,
      GetMediaTrackInfo_Value = function() return 1 end,
      MIDI_GetTrackHash = function() return true, "h1" end,
      CountTempoTimeSigMarkers = function() return 0 end,
      TimeMap_GetMeasureInfo = function(_, idx)
        if idx >= 2 then return false end
        return true, idx * 4.0, (idx + 1) * 4.0, 4, 4, 120
      end,
      TimeMap2_timeToQN = function(_, t) return t * 2.0 end,
      MIDI_CountEvts = function(tk) return true, #tk.track.notes, 0, 0 end,
      MIDI_GetNote = function(tk, idx)
        local n = tk.track.notes[idx + 1]
        return true, false, false, n.s, n.e, 0, n.p, n.v
      end,
      MIDI_GetProjQNFromPPQPos = function(_, ppq) return ppq / 480.0 end,
      GetProjectLength = function() return 4.0 end,
      GetProjectName = function() return "DemoProject.rpp" end,
      EnumProjects = function() return nil, OUT_DIR .. SEP .. "DemoProject.rpp" end,
      JS_Dialog_BrowseForSaveFile = opts.browse_fn,
      ExecProcess = function(cmd)
        exec_calls[#exec_calls + 1] = cmd
        if not opts.skip_exec then
          os.execute(cmd)
        end
        return "0\n"
      end,
      defer = function(fn) deferred = fn end,
    }

    local chunk, err = loadfile(root_dir .. SEP .. "LilyPond_Score_Notation.lua")
    assert(chunk, "Failed to load LilyPond_Score_Notation.lua: " .. tostring(err))
    chunk()

    return {
      step = function() if deferred then deferred() end end,
      combo_order = combo_order,
      exec_calls = exec_calls,
    }
  end

  -- Test toolbar dropdown order: ##instrument MUST be first before track picker and ##scope!
  local h1 = make_ui_harness({ instrument = "guitar", skip_exec = true })
  h1.step()
  assert(h1.combo_order[1] == "##instrument", "First dropdown must be ##instrument, got " .. tostring(h1.combo_order[1]))
  assert(h1.combo_order[2] == "##tracks_multi", "Guitar must default to multi-track picker ##tracks_multi, got " .. tostring(h1.combo_order[2]))
  assert(h1.combo_order[3] == "##scope", "Third dropdown must be ##scope, got " .. tostring(h1.combo_order[3]))
  print("[PASS] Toolbar order verified: Preset (##instrument) -> Guitar Multi-Track (##tracks_multi) -> Scope (##scope)")

  local h_drums = make_ui_harness({ instrument = "drums", skip_exec = true })
  h_drums.step()
  assert(h_drums.combo_order[1] == "##instrument" and h_drums.combo_order[2] == "##track",
    "Drums without Custom Multi should use single-track ##track")
  local h_drums_cm = make_ui_harness({ instrument = "drums", custom_multi_track = "1", skip_exec = true })
  h_drums_cm.step()
  assert(h_drums_cm.combo_order[1] == "##instrument" and h_drums_cm.combo_order[2] == "##tracks_multi",
    "Drums with Custom Multi ON must switch to ##tracks_multi")
  print("[PASS] Custom Multi toggle verified: Drums switches ##track -> ##tracks_multi when enabled")

  -- Test Keyboards multi-track selection + LilyPond (.ly) export containing BOTH tracks
  local ly_out = OUT_DIR .. SEP .. "MultiTrackKeysExport.ly"
  os.remove(ly_out)
  local saved_once = false
  local h3 = make_ui_harness({
    instrument = "keyboards",
    export_format = "ly",
    open_multi_tracks = true,
    click_auto_matching = true,
    click_save = true,
    skip_exec = true,
    browse_fn = function()
      saved_once = true
      return 1, ly_out
    end,
  })
  h3.step()
  assert(saved_once and file_exists(ly_out), "Expected MultiTrackKeysExport.ly to be written")
  local ly_out_content = read_all(ly_out) or ""
  assert(ly_out_content:find("\\new PianoStaff"), "Exported keyboard .ly must contain PianoStaff")
  print("[PASS] Keyboards UI multi-track + Save As (.ly) verified")

  -- Test MIDI (.mid) UI export writes valid SMF Type 1 synchronously with zero LilyPond spawns
  local mid_out = OUT_DIR .. SEP .. "UIExportDemo.mid"
  os.remove(mid_out)
  local saved_mid = false
  local h_mid = make_ui_harness({
    instrument = "keyboards",
    export_format = "midi",
    click_save = true,
    skip_exec = true,
    browse_fn = function()
      saved_mid = true
      return 1, mid_out
    end,
  })
  h_mid.step()
  assert(saved_mid and file_exists(mid_out), "Expected UIExportDemo.mid to be written synchronously")
  local mid_data = read_all(mid_out) or ""
  assert(mid_data:sub(1, 4) == "MThd", "UI-exported MIDI must start with MThd")
  print("[PASS] UI Save As MIDI (.mid) verified synchronously")

  -- Cleanup globals
  _G.reaper = nil
  package.loaded["imgui"] = nil
end

print("\n=== 8. Multi-Track Guitar & Custom Full-Band Mixed-Instrument Score Verification ===")
do
  local ms = make_measures(4, 4, 4, 118)
  local rhythm_gtr = {
    { qn = 0.0, end_qn = 4.0, pitch = 40, vel = 96 },
    { qn = 0.0, end_qn = 4.0, pitch = 47, vel = 96 },
    { qn = 0.0, end_qn = 4.0, pitch = 52, vel = 96 },
    { qn = 4.0, end_qn = 8.0, pitch = 48, vel = 96 },
    { qn = 4.0, end_qn = 8.0, pitch = 55, vel = 96 },
    { qn = 4.0, end_qn = 8.0, pitch = 60, vel = 96 },
    { qn = 8.0, end_qn = 12.0, pitch = 43, vel = 96 },
    { qn = 8.0, end_qn = 12.0, pitch = 47, vel = 96 },
    { qn = 8.0, end_qn = 12.0, pitch = 50, vel = 96 },
  }
  local lead_gtr = {
    { qn = 0.0, end_qn = 1.0, pitch = 64, vel = 105 },
    { qn = 1.0, end_qn = 2.0, pitch = 67, vel = 105 },
    { qn = 2.0, end_qn = 4.0, pitch = 71, vel = 110 },
    { qn = 4.0, end_qn = 6.0, pitch = 72, vel = 105 },
    { qn = 6.0, end_qn = 8.0, pitch = 71, vel = 100 },
    { qn = 8.0, end_qn = 12.0, pitch = 67, vel = 105 },
  }

  -- 8A: 2-Track Guitar Score (Rhythm + Lead)
  local ly_2g, geom_2g = core.build_lilypond(ms, {
    { id = "g_rhy", name = "Rhythm Guitar", notes = rhythm_gtr },
    { id = "g_led", name = "Lead Guitar",   notes = lead_gtr },
  }, {
    instrument = "guitar",
    guitar_view = "staff_tab",
    guitar_tuning = "standard",
    chords_mode = "names",
    layout_mode = "wrapped",
    dpi = 170,
  })
  assert(ly_2g:find('instrumentName = "Rhythm Guitar"', 1, true), "Expected Rhythm Guitar label")
  assert(ly_2g:find('instrumentName = "Lead Guitar"', 1, true), "Expected Lead Guitar label")
  local png_2g, log_2g, dt_2g = compile_ly("test_guitar_multitrack", ly_2g, "-dbackend=cairo --png -dresolution=" .. geom_2g.dpi, ".png")
  local w_2g, h_2g = read_png_size(png_2g)
  assert(w_2g and w_2g > 400 and h_2g > 250)
  assert(count_warnings(log_2g) == 0, "Multi-Track Guitar warnings:\n" .. log_2g)
  local sm_2g = core.parse_sync_log(log_2g, geom_2g)
  local err_2g = verify_sync_roundtrip(sm_2g, ms, w_2g, h_2g, "Multi-Track Guitar")
  print(string.format("[PASS] Multi-Track 2-Guitar Staff+Tab PNG: %.2fs, %dx%d px, zero warnings, max_sync_err=%.5f QN", dt_2g, w_2g, h_2g, err_2g))

  -- 8B: Custom Mixed-Instrument Full Band Score (Guitar + Bass + Piano + Vocals + Drums)
  local band_parts = {
    { id = "p1", name = "Lead Guitar", instrument = "guitar", notes = lead_gtr },
    { id = "p2", name = "Bass",        instrument = "bass",   notes = {
      { qn = 0.0, end_qn = 4.0, pitch = 28, vel = 100 },
      { qn = 4.0, end_qn = 8.0, pitch = 36, vel = 100 },
      { qn = 8.0, end_qn = 12.0, pitch = 31, vel = 100 },
    }},
    { id = "p3", name = "Piano",       instrument = "piano",  notes = {
      { qn = 0.0, end_qn = 4.0, pitch = 40, vel = 88 },
      { qn = 0.0, end_qn = 4.0, pitch = 64, vel = 90 },
      { qn = 0.0, end_qn = 4.0, pitch = 67, vel = 90 },
      { qn = 4.0, end_qn = 8.0, pitch = 48, vel = 88 },
      { qn = 4.0, end_qn = 8.0, pitch = 60, vel = 90 },
      { qn = 4.0, end_qn = 8.0, pitch = 64, vel = 90 },
    }},
    { id = "p4", name = "Vocals",      instrument = "vocals", notes = {
      { qn = 0.0, end_qn = 2.0, pitch = 64, vel = 95 },
      { qn = 2.0, end_qn = 4.0, pitch = 67, vel = 95 },
      { qn = 4.0, end_qn = 8.0, pitch = 60, vel = 95 },
    }, lyrics = {
      { qn = 0.0, text = "Full" },
      { qn = 2.0, text = "band" },
      { qn = 4.0, text = "score" },
    }},
    { id = "p5", name = "Drums",       instrument = "drums",  notes = {
      { qn = 0.0, pitch = 36, vel = 110 }, { qn = 0.0, pitch = 42, vel = 90 },
      { qn = 1.0, pitch = 38, vel = 105 }, { qn = 1.0, pitch = 42, vel = 90 },
      { qn = 2.0, pitch = 36, vel = 110 }, { qn = 2.0, pitch = 42, vel = 90 },
      { qn = 3.0, pitch = 38, vel = 105 }, { qn = 3.0, pitch = 42, vel = 90 },
    }},
  }

  local ly_band, geom_band = core.build_lilypond(ms, band_parts, {
    instrument = "guitar",
    guitar_view = "staff_tab",
    bass_view = "staff_tab",
    map_id = "gm",
    chords_mode = "names",
    layout_mode = "wrapped",
    dpi = 170,
  })
  assert(ly_band:find("\\new TabStaff"), "Full band score must contain TabStaff")
  assert(ly_band:find("\\new PianoStaff"), "Full band score must contain PianoStaff")
  assert(ly_band:find("\\new DrumStaff"), "Full band score must contain DrumStaff")
  assert(ly_band:find("\\new Lyrics"), "Full band score must contain Lyrics")

  local png_b, log_b, dt_b = compile_ly("test_custom_full_band", ly_band, "-dbackend=cairo --png -dresolution=" .. geom_band.dpi, ".png")
  local w_b, h_b = read_png_size(png_b)
  assert(w_b and w_b > 400 and h_b > 400)
  assert(count_warnings(log_b) == 0, "Custom Full Band PNG warnings:\n" .. log_b)
  local sm_b = core.parse_sync_log(log_b, geom_band)
  local err_b = verify_sync_roundtrip(sm_b, ms, w_b, h_b, "Custom Full Band")
  print(string.format("[PASS] Custom Full-Band 5-Instrument PNG: %.2fs, %dx%d px, zero warnings, max_sync_err=%.5f QN", dt_b, w_b, h_b, err_b))

  local ly_bpdf = core.build_lilypond(ms, band_parts, {
    instrument = "guitar",
    guitar_view = "staff_tab",
    bass_view = "staff_tab",
    map_id = "gm",
    chords_mode = "names",
    for_pdf_export = true,
    title = "Custom Full Band Score",
  })
  local pdf_b, log_bpdf, dt_bpdf = compile_ly("test_custom_full_band_pdf", ly_bpdf, "-dbackend=cairo --pdf", ".pdf")
  assert(count_warnings(log_bpdf) == 0, "Custom Full Band PDF warnings:\n" .. log_bpdf)
  print(string.format("[PASS] Custom Full-Band 5-Instrument PDF: %.2fs, %d bytes, zero warnings", dt_bpdf, #(read_all(pdf_b) or "")))
end

print("\n=== 9. Ample Metal (Eclipse / Hellrazer / Ray5) Articulation & Keyswitch Verification ===")
do
  assert(core.detect_articulation_profile({ "VST3i: Ample Metal Eclipse (Ample Sound)" }, false) == "ample_metal_guitar")
  assert(core.detect_articulation_profile({ "VST3i: Ample Metal Hellrazer (Ample Sound)" }, false) == "ample_metal_guitar")
  assert(core.detect_articulation_profile({ "VST3i: Ample Metal Ray5 (Ample Sound)" }, true) == "ample_bass")
  assert(core.detect_articulation_profile({ "VSTi: ReaSynth" }, false) == "standard")

  local ms = make_measures(2, 4, 4, 140)
  -- Metal riff with Ample keyswitches (C0=12 Sus, D0=14 PM, F0=17 HP, C7=96 FX noise) + vel<=63 PM chugs + open accents
  local ame_notes = {
    { qn = 0.0, end_qn = 0.25, pitch = 12, vel = 100 }, -- C0 Sustain KS (must be ignored)
    { qn = 0.0, end_qn = 0.5,  pitch = 40, vel = 45 },  -- Low E2 PM chug (vel <= 63)
    { qn = 0.5, end_qn = 1.0,  pitch = 40, vel = 48 },  -- Low E2 PM chug
    { qn = 1.0, end_qn = 1.5,  pitch = 40, vel = 50 },  -- Low E2 PM chug
    { qn = 1.5, end_qn = 2.0,  pitch = 43, vel = 110 }, -- G2 open sustain
    { qn = 2.0, end_qn = 2.25, pitch = 14, vel = 100 }, -- D0 Palm Mute KS (must be ignored + activate PM)
    { qn = 2.0, end_qn = 2.5,  pitch = 40, vel = 105 }, -- High vel but under D0 KS -> PM!
    { qn = 2.5, end_qn = 3.0,  pitch = 40, vel = 105 }, -- High vel under D0 KS -> PM!
    { qn = 3.0, end_qn = 3.25, pitch = 12, vel = 100 }, -- C0 Sustain KS (back to open)
    { qn = 3.0, end_qn = 4.0,  pitch = 45, vel = 124 }, -- A2 accented open
    { qn = 3.5, end_qn = 4.0,  pitch = 96, vel = 90 },  -- C7 pick scrape FX (must be ignored)
    -- Bar 2: single isolated PM + open power chord
    { qn = 4.0, end_qn = 4.5,  pitch = 40, vel = 30 },  -- Single isolated PM (must NOT become \deadNote!)
    { qn = 4.5, end_qn = 6.0,  pitch = 40, vel = 115 },
    { qn = 4.5, end_qn = 6.0,  pitch = 47, vel = 115 },
    { qn = 6.0, end_qn = 8.0,  pitch = 42, vel = 115 },
    { qn = 6.0, end_qn = 8.0,  pitch = 49, vel = 115 },
  }

  local ly_ame, geom_ame = core.build_lilypond(ms, {
    { id = "ame1", name = "Ample Metal Eclipse", notes = ame_notes, fx_names = { "VST3i: Ample Metal Eclipse (Ample Sound)" } },
  }, {
    instrument = "guitar",
    guitar_view = "staff_tab",
    guitar_tuning = "standard",
    art_profile = "auto",
    chords_mode = "off",
    layout_mode = "wrapped",
    dpi = 170,
  })
  assert(not ly_ame:find("\\deadNote"), "Ample Metal Eclipse low vel must emit P.M., not \\deadNote")
  assert(ly_ame:find("\\startTextSpan"), "Expected P.M. text spanner start")
  assert(ly_ame:find("\\stopTextSpan"), "Expected P.M. text spanner stop")
  assert(ly_ame:find('"P.M."', 1, true), "Expected isolated P.M. markup on single muted note")
  assert(not ly_ame:find("c,,,"), "Keyswitch C0 (12) must be filtered out")
  assert(not ly_ame:find("d,,,"), "Keyswitch D0 (14) must be filtered out")

  local png_ame, log_ame, dt_ame = compile_ly("test_ample_metal_guitar", ly_ame, "-dbackend=cairo --png -dresolution=" .. geom_ame.dpi, ".png")
  local w_ame, h_ame = read_png_size(png_ame)
  assert(w_ame and w_ame > 400 and h_ame > 150)
  assert(count_warnings(log_ame) == 0, "Ample Metal Guitar warnings:\n" .. log_ame)
  local sm_ame = core.parse_sync_log(log_ame, geom_ame)
  local err_ame = verify_sync_roundtrip(sm_ame, ms, w_ame, h_ame, "Ample Metal Guitar")
  print(string.format("[PASS] Ample Metal Eclipse Auto-Detect + P.M. Spanner + KS Filter PNG: %.2fs, %dx%d px, zero warnings, max_sync_err=%.5f QN", dt_ame, w_ame, h_ame, err_ame))

  -- Ample Metal Ray5: keyswitch C0=12 filtered, playable B0=23 PRESERVED!
  local amr_notes = {
    { qn = 0.0, end_qn = 0.25, pitch = 12, vel = 100 }, -- C0 KS (ignored)
    { qn = 0.0, end_qn = 1.0,  pitch = 23, vel = 50 },  -- Playable Low B0 PM!
    { qn = 1.0, end_qn = 2.0,  pitch = 23, vel = 55 },  -- Playable Low B0 PM!
    { qn = 2.0, end_qn = 4.0,  pitch = 28, vel = 105 }, -- E1 open
  }
  local ly_amr, geom_amr = core.build_lilypond(ms, {
    { id = "amr1", name = "Ample Metal Ray5", notes = amr_notes, fx_names = { "VST3i: Ample Metal Ray5 (Ample Sound)" } },
  }, {
    instrument = "bass",
    bass_view = "staff_tab",
    bass_tuning = "bass_5",
    art_profile = "auto",
    chords_mode = "off",
    layout_mode = "wrapped",
    dpi = 170,
  })
  assert(ly_amr:find("b,,,"), "Playable Low B0 (23) must be preserved on Ample Metal Ray5")
  assert(not ly_amr:find("c,,,"), "Keyswitch C0 (12) must be filtered out on Ample Metal Ray5")
  assert(ly_amr:find("\\startTextSpan"), "Expected P.M. spanner on Ample Metal Ray5")
  local png_amr, log_amr, dt_amr = compile_ly("test_ample_metal_ray5", ly_amr, "-dbackend=cairo --png -dresolution=" .. geom_amr.dpi, ".png")
  assert(count_warnings(log_amr) == 0, "Ample Metal Ray5 warnings:\n" .. log_amr)
  print(string.format("[PASS] Ample Metal Ray5 (B0 preserved, C0 KS filtered, P.M. spanner) PNG: %.2fs, zero warnings", dt_amr))
end

print("\n=== 10. GitHub Issues #1-#4 & Viterbi Ergonomic Tab Verification ===")
do
  -- Issue #1: Modulating key detection (C major progression bars 1-4 -> A major progression bars 5-8)
  local ms8 = make_measures(8, 4, 4, 120)
  local mod_notes = {}
  local c_prog = { { 48, 55, 60, 64 }, { 53, 60, 65, 69 }, { 55, 59, 62, 67 }, { 48, 52, 55, 60 } }
  for bar = 0, 3 do
    for _, p in ipairs(c_prog[bar + 1]) do
      mod_notes[#mod_notes + 1] = { qn = bar * 4, end_qn = bar * 4 + 4.0, pitch = p, vel = 95 }
    end
  end
  local a_prog = { { 45, 52, 57, 61 }, { 50, 57, 62, 66 }, { 52, 56, 59, 64 }, { 45, 49, 52, 57 } }
  for bar = 4, 7 do
    for _, p in ipairs(a_prog[bar - 3]) do
      mod_notes[#mod_notes + 1] = { qn = bar * 4, end_qn = bar * 4 + 4.0, pitch = p, vel = 95 }
    end
  end
  local km = core.detect_key_map(ms8, mod_notes, "auto")
  assert(km[1].id == "C", "Expected bar 1 in C major, got " .. tostring(km[1].id))
  assert(km[7].id == "A", "Expected bar 7 in A major, got " .. tostring(km[7].id))
  local ly_mod, geom_mod = core.build_lilypond(ms8, { { id = "m1", name = "Piano", notes = mod_notes } }, {
    instrument = "keyboards",
    key_sig = "auto",
    layout_mode = "wrapped",
    dpi = 170,
  })
  assert(ly_mod:find("\\key c \\major", 1, true), "Expected initial \\key c \\major")
  assert(ly_mod:find("\\key a \\major", 1, true), "Expected modulated \\key a \\major")
  local _, log_mod, dt_mod = compile_ly("test_issue1_modulation", ly_mod, "-dbackend=cairo --png -dresolution=" .. geom_mod.dpi, ".png")
  assert(count_warnings(log_mod) == 0, "Issue #1 modulation warnings:\n" .. log_mod)
  print(string.format("[PASS] Issue #1: Windowed Viterbi key modulation (C -> A maj) PNG: %.2fs, zero warnings", dt_mod))

  -- Issue #2: Per-beat triplet detection vs straight 16ths
  local ms2 = make_measures(2, 4, 4, 110)
  local trip_notes = {
    -- Beat 1: triplet 8ths
    { qn = 0.0,       end_qn = 0.33,      pitch = 60, vel = 95 },
    { qn = 1.0 / 3.0, end_qn = 0.66,      pitch = 62, vel = 95 },
    { qn = 2.0 / 3.0, end_qn = 0.99,      pitch = 64, vel = 95 },
    -- Beat 2: straight 16ths
    { qn = 1.00,      end_qn = 1.25,      pitch = 65, vel = 95 },
    { qn = 1.25,      end_qn = 1.50,      pitch = 67, vel = 95 },
    { qn = 1.50,      end_qn = 1.75,      pitch = 65, vel = 95 },
    { qn = 1.75,      end_qn = 2.00,      pitch = 64, vel = 95 },
    -- Beat 3: triplet 8ths
    { qn = 2.0,       end_qn = 2.33,      pitch = 62, vel = 95 },
    { qn = 2 + 1/3,   end_qn = 2.66,      pitch = 64, vel = 95 },
    { qn = 2 + 2/3,   end_qn = 2.99,      pitch = 67, vel = 95 },
    -- Beat 4: quarter note
    { qn = 3.0,       end_qn = 4.0,       pitch = 72, vel = 100 },
  }
  local ly_trip, geom_trip = core.build_lilypond(ms2, { { id = "t1", name = "Lead", notes = trip_notes } }, {
    instrument = "vocals",
    detect_triplets = true,
    layout_mode = "wrapped",
    dpi = 170,
  })
  assert(ly_trip:find("\\tuplet 3/2 {", 1, true), "Issue #2: Expected \\tuplet 3/2 for triplet beats")
  assert(ly_trip:find("f'16 g'16 f'16 e'16", 1, true), "Issue #2: Beat 2 must remain straight 16ths")
  local png_t, log_t, dt_t = compile_ly("test_issue2_triplets", ly_trip, "-dbackend=cairo --png -dresolution=" .. geom_trip.dpi, ".png")
  local wt, ht = read_png_size(png_t)
  assert(count_warnings(log_t) == 0, "Issue #2 triplets warnings:\n" .. log_t)
  local sm_t = core.parse_sync_log(log_t, geom_trip)
  local err_t = verify_sync_roundtrip(sm_t, ms2, wt, ht, "Issue #2 Triplets")
  print(string.format("[PASS] Issue #2: Per-beat triplet detection (\\tuplet 3/2 + straight 16ths) PNG: %.2fs, zero warnings, sync_err=%.5f", dt_t, err_t))

  -- Issue #3: Non-fretted keyswitch filter (C0=12 ignored, A0=21 preserved)
  local ks_kb_notes = {
    { qn = 0.0, end_qn = 0.25, pitch = 12, vel = 100 }, -- C0 orchestral keyswitch (must be dropped)
    { qn = 0.0, end_qn = 2.0,  pitch = 21, vel = 90 },  -- A0 lowest 88-key piano note (must be kept)
    { qn = 0.0, end_qn = 2.0,  pitch = 67, vel = 95 },  -- G4 violin/piano note (must be kept)
  }
  local ly_ks, geom_ks = core.build_lilypond(ms2, { { id = "v1", name = "Violin", notes = ks_kb_notes } }, {
    instrument = "keyboards",
    layout_mode = "wrapped",
    dpi = 170,
  })
  assert(not ly_ks:find("c,,,"), "Issue #3: Keyswitch C0 (12) must be filtered out on keyboard/orchestral parts")
  assert(ly_ks:find("a,,,"), "Issue #3: Playable piano A0 (21) must be preserved")
  local _, log_ks, dt_ks = compile_ly("test_issue3_kb_keyswitches", ly_ks, "-dbackend=cairo --png -dresolution=" .. geom_ks.dpi, ".png")
  assert(count_warnings(log_ks) == 0, "Issue #3 warnings:\n" .. log_ks)
  print(string.format("[PASS] Issue #3: Non-fretted keyswitch filter (C0 dropped, A0 kept) PNG: %.2fs, zero warnings", dt_ks))

  -- Issue #4: Sustained note held across shorter moving notes on the same staff
  local sus_notes = {
    { qn = 0.0,  end_qn = 1.0,  pitch = 72, vel = 100 }, -- C5 quarter note held across 4 sixteenths
    { qn = 0.0,  end_qn = 0.25, pitch = 64, vel = 88 },
    { qn = 0.25, end_qn = 0.50, pitch = 65, vel = 88 },
    { qn = 0.50, end_qn = 0.75, pitch = 67, vel = 88 },
    { qn = 0.75, end_qn = 1.00, pitch = 69, vel = 88 },
    { qn = 1.0,  end_qn = 2.0,  pitch = 74, vel = 100 },
  }
  local ly_sus, geom_sus = core.build_lilypond(ms2, { { id = "s1", name = "Piano", notes = sus_notes } }, {
    instrument = "keyboards",
    layout_mode = "wrapped",
    dpi = 170,
  })
  assert(ly_sus:find("<e' c''~>16 <f' c''~>16 <g' c''~>16 <a' c''>16", 1, true),
    "Issue #4: Expected sustained C5 tied across all four 16ths, got:\n" .. ly_sus)
  local _, log_sus, dt_sus = compile_ly("test_issue4_sustained_ties", ly_sus, "-dbackend=cairo --png -dresolution=" .. geom_sus.dpi, ".png")
  assert(count_warnings(log_sus) == 0, "Issue #4 sustained ties warnings:\n" .. log_sus)
  print(string.format("[PASS] Issue #4: Sustained note tied across moving 16ths PNG: %.2fs, zero warnings", dt_sus))

  -- Natural Ergonomic Guitar Tab Fingering (Viterbi Optimizer)
  local box_notes = {
    -- High-position E minor pentatonic box around frets 12-15
    { qn = 0.0, end_qn = 0.5, pitch = 64, vel = 100 }, -- E4 (fret 14 on D string \4, or fret 12 on E1 \1)
    { qn = 0.5, end_qn = 1.0, pitch = 67, vel = 100 }, -- G4 (fret 12 on G string \3)
    { qn = 1.0, end_qn = 1.5, pitch = 69, vel = 100 }, -- A4 (fret 14 on G string \3)
    { qn = 1.5, end_qn = 2.0, pitch = 71, vel = 100 }, -- B4 (fret 12 on B string \2)
    { qn = 2.0, end_qn = 2.5, pitch = 74, vel = 100 }, -- D5 (fret 15 on B string \2)
    { qn = 2.5, end_qn = 3.0, pitch = 76, vel = 100 }, -- E5 (fret 12 on e string \1)
    { qn = 3.0, end_qn = 3.5, pitch = 79, vel = 100 }, -- G5 (fret 15 on e string \1)
    { qn = 3.5, end_qn = 4.0, pitch = 76, vel = 100 }, -- E5 (fret 12 on e string \1)
    -- Bar 2: Power chords A5 (5-7-7) and C5 (8-10-10)
    { qn = 4.0, end_qn = 6.0, pitch = 45, vel = 110 },
    { qn = 4.0, end_qn = 6.0, pitch = 52, vel = 110 },
    { qn = 4.0, end_qn = 6.0, pitch = 57, vel = 110 },
    { qn = 6.0, end_qn = 8.0, pitch = 48, vel = 110 },
    { qn = 6.0, end_qn = 8.0, pitch = 55, vel = 110 },
    { qn = 6.0, end_qn = 8.0, pitch = 60, vel = 110 },
  }
  local ly_erg, geom_erg = core.build_lilypond(ms2, { { id = "eg1", name = "Lead Guitar", notes = box_notes } }, {
    instrument = "guitar",
    guitar_view = "staff_tab",
    guitar_tuning = "standard",
    smart_tab_fingering = true,
    chords_mode = "names",
    layout_mode = "wrapped",
    dpi = 170,
  })
  assert(ly_erg:find("\\5", 1, true) and ly_erg:find("\\4", 1, true) and ly_erg:find("\\3", 1, true)
    and ly_erg:find("\\2", 1, true) and ly_erg:find("\\1", 1, true),
    "Expected explicit Viterbi string assignments in TabStaff")
  local png_erg, log_erg, dt_erg = compile_ly("test_viterbi_ergonomic_tab", ly_erg, "-dbackend=cairo --png -dresolution=" .. geom_erg.dpi, ".png")
  assert(count_warnings(log_erg) == 0, "Viterbi tab warnings:\n" .. log_erg)
  print(string.format("[PASS] Viterbi Ergonomic Tab (12th-fret box + power chords) PNG: %.2fs, zero warnings", dt_erg))
end

print("\n=== 11. Guitar Pro / SMF Type 1 MIDI (.mid) Export Verification ===")
do
  local ms_midi = {
    { index = 1, qn_start = 0.0,  qn_end = 4.0,  num = 4, denom = 4, tempo = 120 },
    { index = 2, qn_start = 4.0,  qn_end = 7.5,  num = 7, denom = 8, tempo = 145 },
  }
  local midi_parts = {
    {
      id = "g1", name = "Ample Metal Lead", instrument = "guitar",
      fx_names = { "VST3i: Ample Metal Eclipse (Ample Sound)" },
      notes = {
        { qn = 0.0, end_qn = 0.25, pitch = 12, vel = 100 }, -- C0 KS (must be stripped!)
        { qn = 0.0, end_qn = 0.5,  pitch = 40, vel = 45 },  -- PM chug
        { qn = 0.5, end_qn = 1.0,  pitch = 40, vel = 48 },  -- PM chug
        { qn = 1.0, end_qn = 2.0,  pitch = 47, vel = 115 }, -- Open
      },
    },
    {
      id = "v1", name = "Lead Vocal", instrument = "vocals",
      notes = {
        { qn = 0.0, end_qn = 1.0, pitch = 64, vel = 95 },
        { qn = 1.0, end_qn = 2.0, pitch = 67, vel = 95 },
      },
      lyrics = {
        { qn = 0.0, text = "Hel-" },
        { qn = 1.0, text = "lo" },
      },
    },
    {
      id = "d1", name = "SSD5 Drums", instrument = "drums",
      fx_names = { "VSTi: SSDSampler5" },
      notes = {
        { qn = 0.0, pitch = 36, vel = 112 },
        { qn = 0.0, pitch = 54, vel = 105 }, -- SSD5 Crash 1 -> must remap to GM 49!
        { qn = 1.0, pitch = 38, vel = 110 },
      },
    },
  }

  local midi_bytes = core.build_midi(ms_midi, midi_parts, {
    instrument = "guitar",
    guitar_tuning = "drop_d",
    capo = 2,
    art_profile = "auto",
    title = "Guitar Pro Test Song",
    markers = {
      { qn = 0.0, name = "Intro" },
      { qn = 4.0, name = "Chorus" },
    },
  })

  local midi_path = OUT_DIR .. SEP .. "test_guitar_pro_export.mid"
  assert(write_all(midi_path, midi_bytes), "Failed to write MIDI file")

  -- Parse SMF Type 1 header & all MTrk chunks byte-for-byte
  assert(midi_bytes:sub(1, 4) == "MThd", "Missing MThd header")
  local hlen, fmt, ntrks, ppq = string.unpack(">I4I2I2I2", midi_bytes, 5)
  assert(hlen == 6 and fmt == 1 and ntrks == 4 and ppq == 480,
    string.format("Bad MThd: len=%d fmt=%d ntrks=%d ppq=%d", hlen, fmt, ntrks, ppq))

  local pos = 15
  local tracks_parsed = {}
  for t = 1, ntrks do
    assert(midi_bytes:sub(pos, pos + 3) == "MTrk", "Missing MTrk for track " .. t)
    local tlen = string.unpack(">I4", midi_bytes, pos + 4)
    local chunk = midi_bytes:sub(pos + 8, pos + 7 + tlen)
    assert(#chunk == tlen, "Truncated MTrk " .. t)
    assert(chunk:sub(-3) == "\xFF\x2F\0", "Missing End-of-Track meta on track " .. t)
    tracks_parsed[t] = chunk
    pos = pos + 8 + tlen
  end
  assert(pos == #midi_bytes + 1, "Trailing bytes after last MTrk")

  -- Conductor track checks: Tempo (FF 51 03), Time Sig (FF 58 04), Key Sig (FF 59 02), Markers (Intro / Chorus)
  local tr0 = tracks_parsed[1]
  assert(tr0:find("\xFF\x51\x03", 1, true), "Missing Tempo meta event in Track 0")
  assert(tr0:find("\xFF\x58\x04\x04\x02", 1, true), "Missing 4/4 Time Signature in Track 0")
  assert(tr0:find("\xFF\x58\x04\x07\x03", 1, true), "Missing 7/8 Time Signature in Track 0")
  assert(tr0:find("\xFF\x59\x02", 1, true), "Missing Key Signature in Track 0")
  assert(tr0:find("\xFF\x06\x05Intro", 1, true), "Missing Intro marker in Track 0")
  assert(tr0:find("\xFF\x06\x06Chorus", 1, true), "Missing Chorus marker in Track 0")

  -- Guitar track checks: Program Change 30 (Distortion Guitar), Tuning label, P.M. cue, NO C0 keyswitch (0x90 0x0C)
  local tr_g = tracks_parsed[2]
  assert(tr_g:find("\xC0\x1E", 1, true), "Expected GM Program 30 (Distortion Guitar) on ch 0")
  assert(tr_g:find("Drop D (DADGBE), Capo 2", 1, true), "Expected tuning + capo instrument label")
  assert(tr_g:find("\xFF\x01\x04P.M.", 1, true), "Expected P.M. text cue on guitar track")
  assert(not tr_g:find("\x90\x0C", 1, true), "C0 keyswitch (12) must be stripped from exported MIDI")

  -- Vocals track checks: Lyrics (FF 05)
  local tr_v = tracks_parsed[3]
  assert(tr_v:find("\xFF\x05\x04Hel-", 1, true) and tr_v:find("\xFF\x05\x02lo", 1, true),
    "Expected MIDI lyric meta events on vocal track")

  -- Drums track checks: Channel 10 (0x99) and SSD5 Crash 1 (54) remapped to GM Crash 1 (49 = 0x31)
  local tr_d = tracks_parsed[4]
  assert(tr_d:find("\x99\x24", 1, true), "Expected GM Kick (36) on Channel 10 (0x99)")
  assert(tr_d:find("\x99\x31", 1, true), "Expected SSD5 Crash 1 (54) remapped to GM Crash 1 (49) on Channel 10")

  print(string.format("[PASS] SMF Type 1 MIDI (.mid): %d bytes, 4 tracks, 480 PPQ, tempo/meter/key/markers/P.M./lyrics/GM-drums verified", #midi_bytes))
end

print("\n=== 12. Lead Guitar Edge Cases (Mixed Half-Note + Triplet Bar, 16-Bar Rests, 24th Fret, Empty Track) ===")
do
  local ms20 = make_measures(20, 4, 4, 130)
  -- Bars 1-16 empty rests, Bar 17: half note (beats 1-2) + triplet 8ths (beat 3) + 24th fret E6 (MIDI 88, beat 4)
  local lead_edge_notes = {
    { qn = 64.0,       end_qn = 66.0,       pitch = 76, vel = 105 }, -- Half note across beats 1-2
    { qn = 66.0,       end_qn = 66.33,      pitch = 79, vel = 100 }, -- Beat 3 triplet
    { qn = 66 + 1/3,   end_qn = 66.66,      pitch = 81, vel = 100 },
    { qn = 66 + 2/3,   end_qn = 66.99,      pitch = 83, vel = 100 },
    { qn = 67.0,       end_qn = 68.0,       pitch = 88, vel = 115 }, -- Fret 24 on high E!
  }
  local ly_edge, geom_edge = core.build_lilypond(ms20, { { id = "lg1", name = "Lead Guitar", notes = lead_edge_notes } }, {
    instrument = "guitar",
    guitar_view = "staff_tab",
    guitar_tuning = "standard",
    chords_mode = "names",
    detect_triplets = true,
    smart_tab_fingering = true,
    layout_mode = "wrapped",
    dpi = 170,
  })
  local png_e, log_e, dt_e = compile_ly("test_lead_guitar_edge", ly_edge, "-dbackend=cairo --png -dresolution=" .. geom_edge.dpi, ".png")
  local we, he = read_png_size(png_e)
  assert(we and we > 400 and he > 150)
  assert(count_warnings(log_e) == 0, "Lead Guitar edge case warnings:\n" .. log_e)
  print(string.format("[PASS] Lead Guitar 16-bar rests + half-note/triplet bar + 24th fret PNG: %.2fs, zero warnings", dt_e))

  -- Empty track (0 notes)
  local ly_empty, geom_empty = core.build_lilypond(ms20, { { id = "lg0", name = "Empty Guitar", notes = {} } }, {
    instrument = "guitar",
    guitar_view = "staff_tab",
    chords_mode = "names",
    layout_mode = "wrapped",
    dpi = 170,
  })
  local _, log_emp, dt_emp = compile_ly("test_lead_guitar_empty", ly_empty, "-dbackend=cairo --png -dresolution=" .. geom_empty.dpi, ".png")
  assert(count_warnings(log_emp) == 0, "Empty Guitar warnings:\n" .. log_emp)
  print(string.format("[PASS] Empty Guitar track (20 bars rest) PNG: %.2fs, zero warnings", dt_emp))
end

print("\n=== 13. 130-Bar Multi-Page GPU Texture Limit & Auto-Track Drum Exclusion Regressions ===")
do
  -- 13A: 130-bar, 1560-note Guitar Staff+Tab+ChordNames -> must paginate into A4 PNG pages all <= 4096px
  local ms130 = make_measures(130, 4, 4, 130)
  local dense_notes = {}
  local riff = { 40, 47, 52, 43, 45, 50, 40, 47, 52, 55, 52, 47 }
  for bar = 0, 129 do
    for s = 0, 11 do
      local q = bar * 4.0 + (s % 8) * 0.5
      dense_notes[#dense_notes + 1] = {
        qn = q,
        end_qn = q + 0.45,
        pitch = riff[(s % #riff) + 1],
        vel = (s % 3 == 0) and 48 or 105,
      }
    end
  end
  local ly_130, geom_130 = core.build_lilypond(ms130, { { id = "g130", name = "Dense Guitar", notes = dense_notes } }, {
    instrument = "guitar",
    guitar_view = "staff_tab",
    guitar_tuning = "standard",
    chords_mode = "names",
    art_profile = "ample_metal_guitar",
    layout_mode = "wrapped",
    dpi = 170,
  })
  assert(geom_130.paginated == true, "130-bar score MUST enable paginated A4 PNG output to stay within GPU texture limits")

  -- Compile multi-page PNGs
  local base_130 = OUT_DIR .. SEP .. "test_130bar_multipage"
  local ly_path_130 = base_130 .. ".ly"
  local log_path_130 = base_130 .. ".log"
  assert(write_all(ly_path_130, ly_130))
  for p = 1, 50 do os.remove(string.format("%s-page%d.png", base_130, p)) end
  os.remove(base_130 .. ".png")
  local t0 = os.clock()
  if IS_WINDOWS then
    local cmd_p = base_130 .. "_run.cmd"
    assert(write_all(cmd_p, string.format('@echo off\r\nset GIO_USE_VFS=local\r\n"%s" -dbackend=cairo --png -dresolution=%d -o "%s" "%s" > "%s" 2>&1\r\nexit /b %%ERRORLEVEL%%\r\n',
      LILYPOND_EXE, geom_130.dpi, base_130, ly_path_130, log_path_130)))
    local ok = os.execute('cmd.exe /D /C ""' .. cmd_p .. '""')
    os.remove(cmd_p)
    assert(ok == true or ok == 0, "130-bar LilyPond compile failed:\n" .. (read_all(log_path_130) or ""))
  else
    local ok = os.execute(string.format("GIO_USE_VFS=local %s -dbackend=cairo --png -dresolution=%d -o %s %s > %s 2>&1",
      sh_quote(LILYPOND_EXE), geom_130.dpi, sh_quote(base_130), sh_quote(ly_path_130), sh_quote(log_path_130)))
    assert(ok == true or ok == 0)
  end
  local dt_130 = os.clock() - t0
  local log_130 = read_all(log_path_130) or ""
  assert(count_warnings(log_130) == 0, "130-bar multi-page warnings:\n" .. log_130)

  local page_heights = {}
  local max_w, max_h, total_h = 0, 0, 0
  local p = 1
  while true do
    local pp = string.format("%s-page%d.png", base_130, p)
    if not file_exists(pp) then break end
    local pw, ph = read_png_size(pp)
    assert(pw and ph and pw <= 4096 and ph <= 4096,
      string.format("Page %d texture %dx%d exceeds 4096px GPU safety bound!", p, pw or 0, ph or 0))
    page_heights[p] = ph
    if pw > max_w then max_w = pw end
    if ph > max_h then max_h = ph end
    total_h = total_h + ph + ((p > 1) and 8 or 0)
    p = p + 1
  end
  assert(#page_heights >= 3, "Expected >= 3 paginated A4 PNG pages for 130-bar Guitar score, got " .. #page_heights)

  local sm_130 = core.parse_sync_log(log_130, geom_130, page_heights, 8)
  local err_130 = verify_sync_roundtrip(sm_130, ms130, max_w, total_h, "130-Bar Multi-Page")
  print(string.format("[PASS] 130-Bar Dense Guitar Multi-Page PNG: %.2fs, %d pages (max page %dx%d px <= 4096), zero warnings, max_sync_err=%.5f QN",
    dt_130, #page_heights, max_w, max_h, err_130))

  -- 13B: Auto-track must NOT select Drums-A when Guitar preset is active even if Drums-A is selected in REAPER
  local chosen_track_in_ly = nil
  local drum_and_gtr = {
    { name = "Drums-A",     guid = "{DRUMS}", notes = { { s = 0, e = 240, p = 36, v = 110 } } },
    { name = "Lead Guitar", guid = "{GTR}",   notes = { { s = 0, e = 480, p = 52, v = 100 } } },
  }
  local ext_s = { lilypond_path = LILYPOND_EXE, instrument = "guitar", export_format = "ly", scope = "track" }
  local ly_auto_out = OUT_DIR .. SEP .. "AutoTrackNoDrum.ly"
  os.remove(ly_auto_out)
  local mock_ig = setmetatable({
    Cond_FirstUseEver = 1, ConfigFlags_DockingEnable = 1, ChildFlags_Borders = 1, Col_ChildBg = 1,
    WindowFlags_None = 0, WindowFlags_HorizontalScrollbar = 1, HoveredFlags_ChildWindows = 1,
    CreateContext = function() return {} end,
    Begin = function() return true, true end,
    BeginCombo = function() return false end,
    BeginChild = function() return false end,
    BeginPopup = function() return false end,
    Button = function(_, lbl)
      if lbl == "Save..." and not chosen_track_in_ly then chosen_track_in_ly = true; return true end
      return false
    end,
    Checkbox = function(_, _, v) return false, v end,
  }, { __index = function() return function() return false end end })
  package.loaded["imgui"] = function() return mock_ig end
  local def_fn = nil
  _G.reaper = {
    ImGui_GetBuiltinPath = function() return tests_dir end,
    GetExtState = function(_, k) return ext_s[k] or "" end,
    SetExtState = function(_, k, v) ext_s[k] = v end,
    GetResourcePath = function() return OUT_DIR end,
    file_exists = file_exists, RecursiveCreateDirectory = ensure_dir, time_precise = os.clock,
    CountTracks = function() return #drum_and_gtr end,
    GetTrack = function(_, idx) return drum_and_gtr[idx + 1] end,
    GetSelectedTrack = function() return drum_and_gtr[1] end, -- Drums-A is selected!
    GetTrackName = function(tr) return true, tr.name end,
    GetTrackGUID = function(tr) return tr.guid end,
    GetTrackMIDINoteNameEx = function() return "" end,
    ValidatePtr2 = function() return true end,
    TrackFX_GetCount = function() return 0 end,
    CountTrackMediaItems = function() return 1 end,
    GetTrackMediaItem = function(tr) return { track = tr } end,
    GetActiveTake = function(it) return { track = it.track } end,
    TakeIsMIDI = function() return true end,
    GetMediaItemInfo_Value = function(_, k)
      if k == "B_MUTE" then return 0 end
      if k == "D_POSITION" then return 0.0 end
      if k == "D_LENGTH" then return 4.0 end
      return 1
    end,
    GetMediaTrackInfo_Value = function() return 0 end,
    MIDI_GetTrackHash = function() return true, "h1" end,
    CountTempoTimeSigMarkers = function() return 0 end,
    TimeMap_GetMeasureInfo = function(_, idx)
      if idx >= 1 then return false end
      return true, 0.0, 4.0, 4, 4, 120
    end,
    TimeMap2_timeToQN = function(_, t) return t * 2.0 end,
    MIDI_CountEvts = function(tk) return true, #tk.track.notes, 0, 0 end,
    MIDI_GetNote = function(tk, idx)
      local n = tk.track.notes[idx + 1]
      return true, false, false, n.s, n.e, 0, n.p, n.v
    end,
    MIDI_GetProjQNFromPPQPos = function(_, ppq) return ppq / 480.0 end,
    GetProjectLength = function() return 2.0 end,
    GetProjectName = function() return "AutoTest.rpp" end,
    EnumProjects = function() return nil, OUT_DIR .. SEP .. "AutoTest.rpp" end,
    JS_Dialog_BrowseForSaveFile = function() return 1, ly_auto_out end,
    ExecProcess = function() return "0\n" end,
    defer = function(fn) def_fn = fn end,
  }
  assert(loadfile(root_dir .. SEP .. "LilyPond_Score_Notation.lua"))()
  if def_fn then def_fn() end
  local auto_ly = read_all(ly_auto_out) or ""
  assert(auto_ly:find("Lead Guitar", 1, true) and not auto_ly:find("Drums-A", 1, true),
    "Guitar preset auto-selected Drums-A instead of Lead Guitar!")
  _G.reaper = nil
  package.loaded["imgui"] = nil
  print("[PASS] Auto-track regression verified: Guitar preset skips selected Drums-A and selects Lead Guitar")
end

print("\nALL MULTI-INSTRUMENT VERIFICATION TESTS PASSED!")
