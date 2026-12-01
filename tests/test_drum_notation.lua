local script_path = debug.getinfo(1, "S").source:sub(2)
local tests_dir = script_path:match("^(.*)[/\\][^/\\]+$") or "."
local root_dir = tests_dir:match("^(.*)[/\\][^/\\]+$") or "."
package.path = root_dir .. "/?.lua;" .. package.path

local core = require("drum_notation_core")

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

local function write_all(path, data)
  local f = assert(io.open(path, "wb"), "Cannot write file: " .. tostring(path))
  f:write(data)
  f:close()
end

local function mkdir_p(dir)
  if IS_WINDOWS then
    os.execute('if not exist "' .. dir .. '" mkdir "' .. dir .. '"')
  else
    os.execute("mkdir -p " .. sh_quote(dir))
  end
end

local function rm_rf(dir)
  if IS_WINDOWS then
    os.execute('if exist "' .. dir .. '" rmdir /s /q "' .. dir .. '"')
  else
    os.execute("rm -rf " .. sh_quote(dir))
  end
end

local function list_dir_files(dir)
  local files = {}
  local cmd
  if IS_WINDOWS then
    cmd = 'cmd.exe /D /C "if exist "' .. dir .. '" dir /b /a-d "' .. dir .. '" 2>nul"'
  else
    cmd = "/bin/sh -c " .. sh_quote("if [ -d " .. sh_quote(dir) .. " ]; then ls -1p " .. sh_quote(dir) .. " 2>/dev/null | grep -v '/$'; fi")
  end
  local p = io.popen(cmd)
  if p then
    for line in p:lines() do
      local s = line:gsub("\r$", "")
      if s ~= "" then files[#files + 1] = s end
    end
    p:close()
  end
  table.sort(files)
  return files
end

local function discover_lilypond_cli()
  local env_exe = os.getenv("LILYPOND_EXE")
  if file_exists(env_exe) then return env_exe end

  if IS_WINDOWS then
    local p = io.popen('cmd.exe /D /C "where lilypond.exe 2>nul"')
    if p then
      local first = p:read("*l")
      p:close()
      if first then
        first = first:gsub("\r$", "")
        if file_exists(first) then return first end
      end
    end

    local local_app = os.getenv("LOCALAPPDATA") or ""
    if local_app ~= "" then
      local pkgs = local_app .. "\\Microsoft\\WinGet\\Packages"
      local wp = io.popen('cmd.exe /D /C "if exist "' .. pkgs .. '" dir /b /s "' .. pkgs .. '\\lilypond.exe" 2>nul"')
      if wp then
        local found = wp:read("*l")
        wp:close()
        if found then
          found = found:gsub("\r$", "")
          if file_exists(found) then return found end
        end
      end
    end

    local win_paths = {
      "C:\\Program Files\\LilyPond\\usr\\bin\\lilypond.exe",
      "C:\\Program Files\\LilyPond\\bin\\lilypond.exe",
      "C:\\Program Files (x86)\\LilyPond\\usr\\bin\\lilypond.exe",
      "C:\\ProgramData\\chocolatey\\bin\\lilypond.exe",
    }
    local up = os.getenv("USERPROFILE") or ""
    if up ~= "" then
      win_paths[#win_paths + 1] = up .. "\\scoop\\apps\\lilypond\\current\\bin\\lilypond.exe"
    end
    for _, c in ipairs(win_paths) do
      if file_exists(c) then return c end
    end
  else
    local home = os.getenv("HOME") or ""
    local posix_paths = {
      "/opt/homebrew/bin/lilypond",
      "/usr/local/bin/lilypond",
      "/opt/local/bin/lilypond",
      "/usr/bin/lilypond",
      "/snap/bin/lilypond",
      "/opt/lilypond/bin/lilypond",
      "/Applications/LilyPond.app/Contents/Resources/bin/lilypond",
    }
    if home ~= "" then
      posix_paths[#posix_paths + 1] = home .. "/.local/bin/lilypond"
      posix_paths[#posix_paths + 1] = home .. "/.local/lilypond/bin/lilypond"
      posix_paths[#posix_paths + 1] = home .. "/bin/lilypond"
    end
    for _, c in ipairs(posix_paths) do
      if file_exists(c) then return c end
    end

    local p = io.popen('/bin/sh -c "command -v lilypond 2>/dev/null"')
    if p then
      local first = p:read("*l")
      p:close()
      if first then
        first = first:gsub("\r$", "")
        if file_exists(first) then return first end
      end
    end
  end

  error("GNU LilyPond 2.24+ executable not found on this machine. Set LILYPOND_EXE or add lilypond to PATH.")
end

local LILYPOND_EXE = discover_lilypond_cli()
print("[INFO] Discovered LilyPond: " .. LILYPOND_EXE)

local tmp_base = (os.getenv("TMPDIR") or os.getenv("TEMP") or os.getenv("TMP") or (not IS_WINDOWS and "/tmp" or ".")):gsub("[/\\]+$", "")
local TEST_TMP = string.format("%s%sReaperDrumNotationTests_%d", tmp_base, SEP, os.time())
rm_rf(TEST_TMP)
mkdir_p(TEST_TMP)

local function read_png_dimensions(png_path)
  local f = assert(io.open(png_path, "rb"), "Missing PNG: " .. tostring(png_path))
  local hdr = f:read(24)
  f:close()
  assert(hdr and #hdr == 24, "Truncated PNG header: " .. tostring(png_path))
  local sig = "\137PNG\r\n\26\n"
  assert(hdr:sub(1, 8) == sig, "Invalid PNG magic in: " .. tostring(png_path))
  local w, h = string.unpack(">I4I4", hdr, 17)
  return w, h
end

local function run_lilypond(flags, out_prefix, ly_path, log_path)
  local launcher
  local cmd
  if IS_WINDOWS then
    launcher = TEST_TMP .. "\\run_ly_test.cmd"
    write_all(launcher, table.concat({
      "@echo off",
      "set GIO_USE_VFS=local",
      string.format('"%s" %s -o "%s" "%s" > "%s" 2>&1', LILYPOND_EXE, flags, out_prefix, ly_path, log_path),
      "exit /b %ERRORLEVEL%",
      "",
    }, "\r\n"))
    cmd = 'cmd.exe /D /C ""' .. launcher .. '""'
  else
    launcher = TEST_TMP .. "/run_ly_test.sh"
    write_all(launcher, table.concat({
      "#!/bin/sh",
      "export GIO_USE_VFS=local",
      string.format("%s %s -o %s %s > %s 2>&1",
        sh_quote(LILYPOND_EXE), flags, sh_quote(out_prefix), sh_quote(ly_path), sh_quote(log_path)),
      "",
    }, "\n"))
    cmd = "/bin/sh " .. sh_quote(launcher)
  end

  local t0 = os.clock()
  local ok, _, code = os.execute(cmd)
  local elapsed = os.clock() - t0
  os.remove(launcher)

  local log_text = read_all(log_path) or ""
  local exit_code = (type(ok) == "number") and ok or (ok == true and 0 or (code or 1))
  return exit_code, log_text, elapsed
end

local function assert_clean_lilypond_log(log_text, label)
  for line in log_text:gmatch("[^\r\n]+") do
    local lower = line:lower()
    if lower:find("error:", 1, true) or lower:find("warning:", 1, true) then
      error(string.format("[%s] LilyPond diagnostic: %s", label, line))
    end
  end
end

do
  local seen_ids = {}
  for _, entry in ipairs(core.DRUM_MAP_LIST) do
    seen_ids[entry.id] = true
  end
  for _, req_id in ipairs({ "auto", "ssd5", "gm", "sd3", "ad2", "ggd" }) do
    assert(seen_ids[req_id], "Missing preset in DRUM_MAP_LIST: " .. req_id)
  end

  for preset_id, pitch_table in pairs(core.DRUM_MAPS) do
    local count = 0
    for pitch, piece_id in pairs(pitch_table) do
      assert(type(pitch) == "number" and pitch >= 0 and pitch <= 127, "Invalid pitch in " .. preset_id)
      assert(core.KIT_PIECES[piece_id] ~= nil,
        string.format("Preset %s maps pitch %d to unknown piece %s", preset_id, pitch, tostring(piece_id)))
      assert(core.resolve_piece({ pitch = pitch }, preset_id, "gm") == piece_id)
      count = count + 1
    end
    assert(count >= 20, "Too few pitches in preset " .. preset_id)
  end

  assert(core.detect_fallback_preset({}, { "VSTi: SSDSampler5 (Steven Slate)" }) == "ssd5")
  assert(core.detect_fallback_preset({}, { "VST3i: Superior Drummer 3" }) == "sd3")
  assert(core.detect_fallback_preset({}, { "VSTi: Addictive Drums 2" }) == "ad2")
  assert(core.detect_fallback_preset({}, { "VST3i: Kontakt 7 (GetGood Drums)" }) == "ggd")
  assert(core.detect_fallback_preset({}, { "VSTi: ReaSynth" }) == "gm")

  local name_cases = {
    { "KC", "bd" },
    { "KD", "bd2" },
    { "SC", "sn" },
    { "SSd", "ss" },
    { "SSlide", "ss" },
    { "SRim", "ss" },
    { "SRimshot", "snp" },
    { "SRimEdge", "snp" },
    { "FTom2C", "tomfl" },
    { "FTom1C", "toml" },
    { "RTomC", "tomml" },
    { "RTom2C", "tommh" },
    { "RTom1C", "tomh" },
    { "HHPed", "hhp" },
    { "HHClosed", "hh" },
    { "HHTip", "hh" },
    { "Kick Center", "bd" },
    { "Kick Double", "bd2" },
    { "Acoustic Bass Drum", "bd2" },
    { "Snare Center", "sn" },
    { "Snare Rimshot", "snp" },
    { "Snare Sidestick", "ss" },
    { "Cross Stick", "ss" },
    { "Hand Clap", "hc" },
    { "Floor Tom 2 Center", "tomfl" },
    { "Floor Tom 1 Center", "toml" },
    { "Xtra Rack Tom Center", "tomml" },
    { "Rack Tom 2 Center", "tommh" },
    { "Rack Tom 1 Center", "tomh" },
    { "Hi-Hat Pedal", "hhp" },
    { "Hi-Hat Footsplash", "hho" },
    { "Hi-Hat Shank Closed Tight", "hh" },
    { "Hi-Hat Shank Loosen", "hhho" },
    { "Hi-Hat Tip Open 3", "hho" },
    { "Ride Bow Tip", "cymr" },
    { "Ride Bell", "rb" },
    { "Splash Edge", "cyms" },
    { "Crash Left Edge", "cymc" },
    { "Crash Right Edge", "cymca" },
    { "China Tip", "cymch" },
    { "Cowbell", "cb" },
    { "Tambourine Hit", "tamb" },
  }
  for _, tc in ipairs(name_cases) do
    local got = core.resolve_note_name(tc[1])
    assert(got == tc[2], string.format("resolve_note_name('%s'): got %s, expected %s",
      tc[1], tostring(got), tostring(tc[2])))
  end
  assert(core.resolve_note_name("NO 20") == nil)
  assert(core.resolve_note_name("   ") == nil)
  assert(core.resolve_note_name(nil) == nil)

  print(string.format("[PASS] Verified 6 drum map presets and %d note-name mappings", #name_cases))
end

local function build_synthetic_prog_score()
  local measures = {}
  local notes = {}
  local cur_qn = 0.0
  local m_idx = 1

  local function add_bars(count, num, denom, tempo)
    local first_i = #measures + 1
    local len_qn = num * (4.0 / denom)
    for _ = 1, count do
      measures[#measures + 1] = {
        index = m_idx,
        qn_start = cur_qn,
        qn_end = cur_qn + len_qn,
        num = num,
        denom = denom,
        tempo = tempo,
      }
      cur_qn = cur_qn + len_qn
      m_idx = m_idx + 1
    end
    return first_i
  end

  local function hit(bar_i, offset_qn, pitch, vel, name)
    local m = measures[bar_i]
    notes[#notes + 1] = {
      qn = m.qn_start + offset_qn,
      pitch = pitch,
      vel = vel or 95,
      chan = 0,
      note_name = name,
    }
  end

  add_bars(16, 4, 4, 110)

  local b68 = add_bars(4, 6, 8, 165)
  for i = 0, 3 do
    local b = b68 + i
    if i == 0 then
      hit(b, 0.0, 55, 112, "Crash Left Edge")
      hit(b, 0.0, 64, 102, "Hi-Hat Tip Open 3")
    else
      hit(b, 0.0, 60, 92, "Hi-Hat Shank Closed Tight")
    end
    hit(b, 0.0, 36, 110, "KC")
    hit(b, 1.0, 35, 96, "KD")
    hit(b, 1.5, 38, 108, "SC")
    hit(b, 1.5, 64, 98, "Hi-Hat Tip Open 3")
    hit(b, 2.25, 38, 32, "SC")
    if i < 3 then
      hit(b, 2.5, 36, 100, "KC")
    end
  end

  local b98 = add_bars(2, 9, 8, 165)
  for i = 0, 1 do
    local b = b98 + i
    for step = 0, 8 do
      local q = step * 0.5
      hit(b, q, (step % 3 == 0) and 53 or 51, 95, (step % 3 == 0) and "Ride Bell" or "Ride Bow Tip")
    end
    hit(b, 0.0, 36, 110, "KC")
    hit(b, 1.5, 40, 115, "SRimshot")
    hit(b, 2.5, 36, 102, "KC")
    hit(b, 3.0, 44, 88, "HHPed")
    hit(b, 3.75, 38, 35, "SC")
  end

  local b78 = add_bars(2, 7, 8, 180)
  for i = 0, 1 do
    local b = b78 + i
    hit(b, 0.0, 57, 110, "Crash Right Edge")
    hit(b, 0.0, 36, 112, "KC")
    hit(b, 0.75, 38, 34, "SC")
    hit(b, 1.5, 40, 118, "SRimshot")
    hit(b, 2.0, 62, 92, "Hi-Hat Shank Loosen")
    hit(b, 2.5, 36, 104, "KC")
    hit(b, 2.75, 35, 98, "KD")
    hit(b, 3.0, 37, 86, "SSd")
  end

  local b88 = add_bars(2, 8, 8, 190)
  do
    local b = b88
    hit(b, 0.0, 55, 114, "Crash Left Edge")
    hit(b, 0.0, 36, 112, "KC")
    hit(b, 0.5, 60, 88, "HHClosed")
    hit(b, 1.0, 60, 88, "HHClosed")
    hit(b, 1.5, 40, 116, "SRimshot")
    hit(b, 1.5, 36, 106, "KC")
    hit(b, 2.0, 60, 88, "HHClosed")
    hit(b, 2.5, 60, 88, "HHClosed")
    hit(b, 3.0, 38, 110, "SC")
    hit(b, 3.0, 36, 108, "KC")
    hit(b, 3.5, 64, 98, "Hi-Hat Tip Open 3")

    local fill_bar = b88 + 1
    local fill_pitches = {
      { 0.000, 38, 112, "SC" },
      { 0.125, 38, 40,  "SC" },
      { 0.250, 48, 104, "RTom1C" },
      { 0.375, 48, 96,  "RTom1C" },
      { 0.500, 36, 108, "KC" },
      { 0.750, 47, 104, "RTom2C" },
      { 1.000, 47, 98,  "RTom2C" },
      { 1.250, 45, 104, "RTomC" },
      { 1.500, 36, 110, "KC" },
      { 1.750, 43, 106, "FTom1C" },
      { 2.000, 43, 100, "FTom1C" },
      { 2.250, 41, 108, "FTom2C" },
      { 2.500, 41, 104, "FTom2C" },
      { 2.750, 36, 108, "KC" },
      { 2.875, 35, 102, "KD" },
      { 3.000, 40, 120, "SRimshot" },
      { 3.000, 93, 114, "China Tip" },
      { 3.500, 50, 96,  "Splash Edge" },
    }
    for _, fp in ipairs(fill_pitches) do
      hit(fill_bar, fp[1], fp[2], fp[3], fp[4])
    end
  end

  local b108 = add_bars(2, 10, 8, 175)
  for i = 0, 1 do
    local b = b108 + i
    hit(b, 0.0, 36, 110, "KC")
    hit(b, 0.0, 75, 96, "Cowbell")
    hit(b, 1.5, 38, 108, "SC")
    hit(b, 1.5, 76, 94, "Hand Clap")
    hit(b, 3.0, 36, 106, "KC")
    hit(b, 3.0, 79, 92, "Tambourine Hit")
    hit(b, 4.0, 40, 114, "SRimshot")
    hit(b, 4.0, 44, 90, "HHPed")
  end

  local b44 = add_bars(4, 4, 4, 140)
  for i = 0, 1 do
    local b = b44 + i
    hit(b, 0.0, 55, 112, "Crash Left Edge")
    hit(b, 0.0, 36, 112, "KC")
    hit(b, 1.0, 38, 108, "SC")
    hit(b, 2.0, 36, 108, "KC")
    hit(b, 2.5, 36, 102, "KC")
    hit(b, 3.0, 38, 110, "SC")
  end

  table.sort(notes, function(a, b)
    if math.abs(a.qn - b.qn) > 1e-6 then return a.qn < b.qn end
    return a.pitch < b.pitch
  end)

  return measures, notes
end

local synth_measures, synth_notes = build_synthetic_prog_score()

do
  local ly_code, geom = core.build_lilypond(synth_measures, synth_notes, {
    map_id = "auto",
    style = "compact",
    voice_mode = "hands_feet",
    layout_mode = "wrapped",
    grid_div = 32,
    dpi = 170,
    compress_rests = true,
  })
  assert(ly_code:find("R32*32*16", 1, true), "Expected 16-bar compressed intro rest")
  assert(ly_code:find("\\parenthesize sn", 1, true), "Expected parenthesized ghost snare")

  local base = TEST_TMP .. SEP .. "synth_wrapped"
  local ly_path = base .. ".ly"
  local log_path = base .. ".log"
  local png_path = base .. ".png"
  write_all(ly_path, ly_code)

  local flags = string.format("-dbackend=cairo --png -dresolution=%d", geom.dpi)
  local code, log_text, elapsed = run_lilypond(flags, base, ly_path, log_path)
  assert(code == 0, "Wrapped UI compile failed (" .. tostring(code) .. "):\n" .. log_text)
  assert_clean_lilypond_log(log_text, "synth_wrapped")

  local w, h = read_png_dimensions(png_path)
  assert(w > 800 and w < 16384 and h > 400 and h < 16384,
    string.format("Unexpected PNG dimensions: %dx%d", w, h))

  local sync_map = core.parse_sync_log(log_text, geom)
  assert(#sync_map.systems >= 3, "Expected >= 3 wrapped systems, got " .. tostring(#sync_map.systems))

  local tested_sigs = {}
  local max_err = 0.0
  for _, m in ipairs(synth_measures) do
    local sig = string.format("%d/%d", m.num, m.denom)
    if not tested_sigs[sig] and m.qn_start >= 64.0 then
      for _, frac in ipairs({ 0.0, 0.25, 0.5, 0.75 }) do
        local q = m.qn_start + (m.qn_end - m.qn_start) * frac
        local pos = core.qn_to_pixel(sync_map, q)
        assert(pos and pos.x_px and pos.y_top_px and pos.y_bot_px, "Nil qn_to_pixel at " .. tostring(q))
        local mid_y = (pos.y_top_px + pos.y_bot_px) * 0.5
        local q_back = core.pixel_to_qn(sync_map, pos.x_px, mid_y)
        local err = math.abs(q_back - q)
        if err > max_err then max_err = err end
        assert(err < 1e-3, string.format("Sync round-trip error %.5f QN at %s (qn=%.2f)", err, sig, q))
      end
      tested_sigs[sig] = true
    end
  end

  local q_intro = 20.0
  local p_intro = core.qn_to_pixel(sync_map, q_intro)
  local qb_intro = core.pixel_to_qn(sync_map, p_intro.x_px, (p_intro.y_top_px + p_intro.y_bot_px) * 0.5)
  local intro_err = math.abs(qb_intro - q_intro)
  if intro_err > max_err then max_err = intro_err end
  assert(intro_err < 1e-3, "Intro compressed rest sync error: " .. tostring(intro_err))

  for _, req_sig in ipairs({ "4/4", "6/8", "9/8", "7/8", "8/8", "10/8" }) do
    assert(tested_sigs[req_sig], "Did not sync-test meter: " .. req_sig)
  end

  print(string.format(
    "[PASS] Wrapped Compact Kit PNG: %.2fs, %dx%d px, %d systems, max_sync_err=%.5f QN",
    elapsed, w, h, #sync_map.systems, max_err))
end

do
  local ly_wb, geom_wb = core.build_lilypond(synth_measures, synth_notes, {
    map_id = "ssd5",
    style = "weinberg",
    voice_mode = "cymbals_drums",
    layout_mode = "wrapped",
    grid_div = 32,
    dpi = 150,
  })
  local base = TEST_TMP .. SEP .. "synth_weinberg"
  write_all(base .. ".ly", ly_wb)
  local flags = string.format("-dbackend=cairo --png -dresolution=%d", geom_wb.dpi)
  local code, log_text, elapsed = run_lilypond(flags, base, base .. ".ly", base .. ".log")
  assert(code == 0, "PAS/Weinberg compile failed:\n" .. log_text)
  assert_clean_lilypond_log(log_text, "synth_weinberg")
  local w, h = read_png_dimensions(base .. ".png")
  print(string.format("[PASS] PAS / Weinberg + Cymbals/Drums PNG: %.2fs, %dx%d px, zero warnings", elapsed, w, h))
end

do
  local sub_m, sub_n = {}, {}
  for i = 17, 28 do sub_m[#sub_m + 1] = synth_measures[i] end
  for _, n in ipairs(synth_notes) do
    if n.qn >= sub_m[1].qn_start and n.qn < sub_m[#sub_m].qn_end then
      sub_n[#sub_n + 1] = n
    end
  end
  local ly_rib, geom_rib = core.build_lilypond(sub_m, sub_n, {
    map_id = "auto",
    style = "compact",
    voice_mode = "hands_feet",
    layout_mode = "ribbon",
    grid_div = 32,
    dpi = 160,
  })
  local base = TEST_TMP .. SEP .. "synth_ribbon"
  write_all(base .. ".ly", ly_rib)
  local flags = string.format("-dbackend=cairo --png -dresolution=%d", geom_rib.dpi)
  local code, log_text, elapsed = run_lilypond(flags, base, base .. ".ly", base .. ".log")
  assert(code == 0, "Horizontal Ribbon compile failed:\n" .. log_text)
  assert_clean_lilypond_log(log_text, "synth_ribbon")
  local w, h = read_png_dimensions(base .. ".png")
  assert(w < 16384 and h < 16384, "Ribbon dimensions exceed GPU texture cap")
  local sync_rib = core.parse_sync_log(log_text, geom_rib)
  assert(#sync_rib.systems == 1, "Expected 1 continuous ribbon system, got " .. tostring(#sync_rib.systems))
  print(string.format("[PASS] Horizontal Ribbon PNG: %.2fs, %dx%d px, 1 continuous system", elapsed, w, h))
end

do
  local ly_pdf = core.build_lilypond(synth_measures, synth_notes, {
    map_id = "auto",
    style = "compact",
    voice_mode = "hands_feet",
    grid_div = 32,
    for_pdf_export = true,
    title = "Synthetic Prog Suite",
    subtitle = "Drums",
  })
  local base = TEST_TMP .. SEP .. "synth_score"
  write_all(base .. ".ly", ly_pdf)
  local code, log_text, elapsed = run_lilypond("-dbackend=cairo --pdf", base, base .. ".ly", base .. ".log")
  assert(code == 0, "Printable A4 PDF compile failed:\n" .. log_text)
  assert_clean_lilypond_log(log_text, "synth_pdf")
  local pdf_data = assert(read_all(base .. ".pdf"), "Missing generated PDF")
  assert(pdf_data:sub(1, 5) == "%PDF-" and #pdf_data > 10000, "Invalid PDF header or size")
  print(string.format("[PASS] Printable A4 PDF: %.2fs, %d bytes, zero warnings", elapsed, #pdf_data))
end

do
  local export_suite_dir = TEST_TMP .. SEP .. "export_suite"
  mkdir_p(export_suite_dir)

  local sub_notes = {}
  local q0 = synth_measures[17].qn_start
  for _, n in ipairs(synth_notes) do
    if n.qn >= q0 and n.qn < q0 + 12.0 then
      sub_notes[#sub_notes + 1] = {
        qn = n.qn - q0,
        pitch = n.pitch,
        vel = n.vel,
        note_name = n.note_name,
      }
    end
  end
  assert(#sub_notes >= 12, "Expected >= 12 notes in mock slice")

  local mock_note_names = {}
  for _, n in ipairs(sub_notes) do
    if n.note_name then mock_note_names[n.pitch] = n.note_name end
  end

  local ext_state = {
    ["LilyPondDrumNotation:lilypond_path"] = LILYPOND_EXE,
  }
  local ui_ctl = {
    window_open = true,
    open_combo = nil,
    active_combo = nil,
    select_label = nil,
    click_button = nil,
    hovered = false,
    wheel = 0,
    super_down = false,
    ctrl_down = false,
    last_status = nil,
    last_export_status = nil,
    last_error = nil,
  }
  local deferred_fn = nil
  local spawned_jobs = 0
  local shell_opened = {}
  local mock_now = 100.0
  local mock_track = { guid = "{MOCK-TRACK-1}", name = "Drums" }
  local mock_item = { track = mock_track, pos = 0.0, len = 8.0 }
  local mock_take = { item = mock_item }
  local mock_work_root = export_suite_dir .. SEP .. "temp_work"
  mkdir_p(mock_work_root)

  local mock_imgui = {
    ConfigFlags_DockingEnable = 1,
    Cond_FirstUseEver = 4,
    ImageFlags_NoErrors = 1,
    Col_ChildBg = 1,
    WindowFlags_HorizontalScrollbar = 1,
    WindowFlags_None = 0,
    ChildFlags_Borders = 1,
    HoveredFlags_ChildWindows = 1,
    Mod_Ctrl = 1,
    Mod_Super = 2,
    CreateContext = function() return { id = "mock_ctx" } end,
    SetNextWindowSize = function() end,
    Begin = function() return true, ui_ctl.window_open end,
    End = function() end,
    SetNextItemWidth = function() end,
    BeginCombo = function(_, label)
      ui_ctl.active_combo = label
      return ui_ctl.open_combo == label
    end,
    Selectable = function(_, label)
      if ui_ctl.active_combo == ui_ctl.open_combo and ui_ctl.select_label == label then
        ui_ctl.select_label = nil
        ui_ctl.open_combo = nil
        return true
      end
      return false
    end,
    SetItemDefaultFocus = function() end,
    EndCombo = function() ui_ctl.active_combo = nil end,
    Separator = function() end,
    SameLine = function() end,
    Button = function(_, label)
      if ui_ctl.click_button == label then
        ui_ctl.click_button = nil
        return true
      end
      return false
    end,
    Checkbox = function(_, _, val) return false, val end,
    TextDisabled = function(_, txt) ui_ctl.last_status = txt end,
    TextColored = function(_, col, txt)
      if col == 0x34D399FF then
        ui_ctl.last_export_status = txt
      else
        ui_ctl.last_error = txt
      end
    end,
    PushStyleColor = function() end,
    PopStyleColor = function() end,
    BeginChild = function() return true end,
    EndChild = function() end,
    IsWindowHovered = function() return ui_ctl.hovered end,
    GetMouseWheel = function() return ui_ctl.wheel end,
    IsKeyDown = function(_, mod)
      if mod == 1 then return ui_ctl.ctrl_down end
      if mod == 2 then return ui_ctl.super_down end
      return false
    end,
    GetContentRegionAvail = function() return 1200, 700 end,
    GetCursorPos = function() return 0, 0 end,
    SetCursorPos = function() end,
    GetCursorScreenPos = function() return 10, 40 end,
    ImageWithBg = function() end,
    IsItemHovered = function() return false end,
    IsMouseClicked = function() return false end,
    GetMousePos = function() return 0, 0 end,
    GetWindowDrawList = function() return {} end,
    DrawList_AddRectFilled = function() end,
    DrawList_AddLine = function() end,
    DrawList_AddTriangleFilled = function() end,
    GetScrollX = function() return 0 end,
    GetScrollMaxX = function() return 0 end,
    SetScrollX = function() end,
    GetScrollY = function() return 0 end,
    GetScrollMaxY = function() return 0 end,
    SetScrollY = function() end,
    Dummy = function() end,
    Spacing = function() end,
    CreateImage = function(png_path)
      local w, h = read_png_dimensions(png_path)
      return { w = w, h = h }
    end,
    Attach = function() end,
    Detach = function() end,
    Image_GetSize = function(img) return img.w, img.h end,
  }

  package.preload["imgui"] = function()
    return function() return mock_imgui end
  end

  local dialog_handler = nil
  local orig_getenv = os.getenv
  os.getenv = function(k)
    if k == "TMPDIR" or k == "TEMP" or k == "TMP" then return mock_work_root end
    return orig_getenv(k)
  end

  _G.reaper = {
    ImGui_GetBuiltinPath = function() return root_dir end,
    GetExtState = function(sec, key) return ext_state[sec .. ":" .. key] or "" end,
    SetExtState = function(sec, key, val) ext_state[sec .. ":" .. key] = tostring(val) end,
    GetResourcePath = function() return mock_work_root end,
    RecursiveCreateDirectory = function(dir) mkdir_p(dir) end,
    ExecProcess = function(cmdline, timeout_ms)
      if timeout_ms == -2 then
        spawned_jobs = spawned_jobs + 1
        os.execute(cmdline)
        return ""
      end
      return "-1\n"
    end,
    ValidatePtr2 = function(_, ptr) return ptr ~= nil end,
    MIDIEditor_GetActive = function() return nil end,
    GetSelectedTrack = function(_, idx) return idx == 0 and mock_track or nil end,
    CountTracks = function() return 1 end,
    GetTrack = function(_, idx) return idx == 0 and mock_track or nil end,
    GetTrackName = function(tr) return true, tr.name end,
    GetTrackGUID = function(tr) return tr.guid end,
    CountTrackMediaItems = function() return 1 end,
    GetTrackMediaItem = function(_, idx) return idx == 0 and mock_item or nil end,
    GetActiveTake = function(it) return it == mock_item and mock_take or nil end,
    TakeIsMIDI = function(tk) return tk == mock_take end,
    TrackFX_GetCount = function() return 1 end,
    TrackFX_GetFXName = function(_, idx) return true, idx == 0 and "VSTi: SSDSampler5" or "" end,
    CountTempoTimeSigMarkers = function() return 0 end,
    TimeMap_GetMeasureInfo = function(_, m_idx)
      local qn_s = m_idx * 4.0
      return 0, qn_s, qn_s + 4.0, 4, 4, 120.0
    end,
    GetMediaItemInfo_Value = function(it, parm)
      if parm == "B_MUTE" then return 0 end
      if parm == "D_POSITION" then return it.pos end
      if parm == "D_LENGTH" then return it.len end
      return 1
    end,
    GetMediaTrackInfo_Value = function() return 1 end,
    MIDI_GetTrackHash = function() return true, "MOCK_HASH_1" end,
    GetTrackMIDINoteNameEx = function(_, _, pitch) return mock_note_names[pitch] or "" end,
    TimeMap2_timeToQN = function(_, sec) return sec * 2.0 end,
    TimeMap2_QNToTime = function(_, qn) return qn * 0.5 end,
    MIDI_CountEvts = function() return true, #sub_notes, 0, 0 end,
    MIDI_GetNote = function(_, idx)
      local n = sub_notes[idx + 1]
      if not n then return false end
      return true, false, false, n.qn * 960.0, (n.qn + 0.25) * 960.0, 0, n.pitch, n.vel
    end,
    MIDI_GetProjQNFromPPQPos = function(_, ppq) return ppq / 960.0 end,
    GetProjectLength = function() return 6.0 end,
    GetProjectName = function() return "MySong.rpp" end,
    EnumProjects = function() return {}, export_suite_dir .. SEP .. "MySong.rpp" end,
    GetProjectPathEx = function() return export_suite_dir end,
    GetPlayState = function() return 0 end,
    GetCursorPosition = function() return 0.0 end,
    GetPlayPosition = function() return 0.0 end,
    SetEditCurPos = function() end,
    time_precise = function() mock_now = mock_now + 0.5; return mock_now end,
    CF_ShellExecute = function(path) shell_opened[#shell_opened + 1] = path end,
    AddRemoveReaScript = function() end,
    JS_Dialog_BrowseForSaveFile = function(title, init_dir, init_file, filter)
      return dialog_handler(title, init_dir, init_file, filter)
    end,
    defer = function(fn) deferred_fn = fn end,
  }

  dofile(root_dir .. SEP .. "LilyPond_Drum_Notation.lua")
  os.getenv = orig_getenv
  assert(type(deferred_fn) == "function", "Expected LilyPond_Drum_Notation.lua to register defer loop")

  deferred_fn()
  assert(spawned_jobs == 1, "Expected 1 initial UI compile job")
  assert(ui_ctl.last_error == nil, "Unexpected UI compile error: " .. tostring(ui_ctl.last_error))

  ui_ctl.hovered = true
  ui_ctl.wheel = 1
  ui_ctl.super_down = true
  deferred_fn()
  ui_ctl.hovered = false
  ui_ctl.wheel = 0
  ui_ctl.super_down = false
  assert(tonumber(ext_state["LilyPondDrumNotation:zoom"]) > 1.0, "Expected macOS Cmd/Super + Scroll to zoom in")

  local function select_export_format(fmt_label)
    ui_ctl.open_combo = "##export_fmt"
    ui_ctl.select_label = fmt_label
    deferred_fn()
  end

  local cancel_dir = export_suite_dir .. SEP .. "cancel_case"
  mkdir_p(cancel_dir)
  local cancel_calls = 0
  dialog_handler = function(title, init_dir, init_file, filter)
    cancel_calls = cancel_calls + 1
    assert(title == "Save Drum Score PDF")
    assert(init_dir == export_suite_dir)
    assert(init_file == "MySong_Drums.pdf")
    assert(filter:find("*.pdf", 1, true) ~= nil)
    return 0, ""
  end
  local jobs_before = spawned_jobs
  ui_ctl.click_button = "Save..."
  deferred_fn()
  assert(cancel_calls == 1 and spawned_jobs == jobs_before and #list_dir_files(cancel_dir) == 0)
  assert(ui_ctl.last_error == nil and ui_ctl.last_export_status == nil)
  print("[PASS] Export dialog Cancel: 0 files written, 0 jobs spawned")

  select_export_format("LilyPond (.ly)")
  local ly_dir = export_suite_dir .. SEP .. "ly_only"
  dialog_handler = function(title, _, init_file)
    assert(title == "Save LilyPond Source (.ly)" and init_file == "MySong_Drums.ly")
    return 1, ly_dir .. SEP .. "OnlySource.ly"
  end
  jobs_before = spawned_jobs
  local shell_before = #shell_opened
  ui_ctl.click_button = "Save..."
  deferred_fn()
  assert(spawned_jobs == jobs_before and #shell_opened == shell_before)
  local ly_files = list_dir_files(ly_dir)
  assert(#ly_files == 1 and ly_files[1] == "OnlySource.ly")
  local saved_ly = assert(read_all(ly_dir .. SEP .. "OnlySource.ly"))
  assert(saved_ly:find('\\version "2.24.4"', 1, true) and saved_ly:find('title = "MySong"', 1, true))
  assert(not saved_ly:find("SYNC_X", 1, true))
  print("[PASS] Export LilyPond (.ly): wrote ONLY OnlySource.ly synchronously")

  select_export_format("PDF (.pdf)")
  local pdf_dir = export_suite_dir .. SEP .. "pdf_only"
  dialog_handler = function(_, init_dir)
    assert(init_dir == ly_dir)
    return 1, pdf_dir .. SEP .. "ScoreOnly.pdf"
  end
  jobs_before = spawned_jobs
  ui_ctl.click_button = "Save..."
  deferred_fn()
  deferred_fn()
  assert(spawned_jobs == jobs_before + 1)
  local pdf_files = list_dir_files(pdf_dir)
  assert(#pdf_files == 1 and pdf_files[1] == "ScoreOnly.pdf")
  local pdf_bytes = assert(read_all(pdf_dir .. SEP .. "ScoreOnly.pdf"))
  assert(pdf_bytes:sub(1, 5) == "%PDF-" and #pdf_bytes > 5000)
  assert(#list_dir_files(mock_work_root .. SEP .. "ReaperLilyPondDrums") == 0)
  assert(shell_opened[#shell_opened] == pdf_dir .. SEP .. "ScoreOnly.pdf")
  print(string.format("[PASS] Export PDF (.pdf): %d bytes, no .ly left behind, temp dir clean", #pdf_bytes))

  select_export_format("PDF + .ly")
  local both_dir = export_suite_dir .. SEP .. "pdf_and_ly"
  dialog_handler = function()
    return 1, both_dir .. SEP .. "ComboScore.pdf"
  end
  ui_ctl.click_button = "Save..."
  deferred_fn()
  deferred_fn()
  local both_files = list_dir_files(both_dir)
  assert(#both_files == 2 and both_files[1] == "ComboScore.ly" and both_files[2] == "ComboScore.pdf")
  print("[PASS] Export PDF + .ly: wrote BOTH ComboScore.pdf and ComboScore.ly")

  select_export_format("PNG (.png)")
  local png_dir = export_suite_dir .. SEP .. "png_only"
  dialog_handler = function(title, _, init_file)
    assert(title == "Save Drum Score PNG" and init_file == "MySong_Drums.png")
    return 1, png_dir .. SEP .. "SingleCanvas.png"
  end
  ui_ctl.click_button = "Save..."
  deferred_fn()
  deferred_fn()
  local png_files = list_dir_files(png_dir)
  assert(#png_files == 1 and png_files[1] == "SingleCanvas.png")
  local pw, ph = read_png_dimensions(png_dir .. SEP .. "SingleCanvas.png")
  assert(pw > 1000 and ph > 250)
  assert(#list_dir_files(mock_work_root .. SEP .. "ReaperLilyPondDrums") == 0)
  print(string.format("[PASS] Export PNG (.png): single canvas %dx%d px, no .ly left behind", pw, ph))

  _G.reaper.JS_Dialog_BrowseForSaveFile = nil
  local fallback_dir = export_suite_dir .. SEP .. "fallback_input"
  select_export_format("LilyPond (.ly)")
  _G.reaper.GetUserInputs = function() return false, "" end
  ui_ctl.click_button = "Save..."
  deferred_fn()
  assert(#list_dir_files(fallback_dir) == 0)

  _G.reaper.GetUserInputs = function() return true, fallback_dir .. SEP .. "FallbackChart" end
  ui_ctl.click_button = "Save..."
  deferred_fn()
  local fb_files = list_dir_files(fallback_dir)
  assert(#fb_files == 1 and fb_files[1] == "FallbackChart.ly")
  print("[PASS] GetUserInputs fallback: Cancel + extensionless path save verified")

  ui_ctl.window_open = false
  deferred_fn()

  local posix_root = (export_suite_dir .. SEP .. "posix_work"):gsub("\\", "/")
  mkdir_p(export_suite_dir .. SEP .. "posix_work")
  local posix_ext = {}
  local captured_exec = {}
  local captured_sh_body = nil
  local posix_defer = nil
  local posix_click = nil

  _G.__LILYPOND_DRUMS_TEST_OS = "posix"
  os.getenv = function(k)
    if k == "TMPDIR" then return posix_root .. "/" end
    if k == "HOME" then return "/Users/drummer" end
    return nil
  end

  mock_imgui.IsWindowHovered = function() return false end
  mock_imgui.Begin = function() return true, true end
  mock_imgui.Button = function(_, lbl)
    if posix_click == lbl then posix_click = nil; return true end
    return false
  end

  _G.reaper.GetExtState = function(sec, key) return posix_ext[sec .. ":" .. key] or "" end
  _G.reaper.SetExtState = function(sec, key, val) posix_ext[sec .. ":" .. key] = tostring(val) end
  _G.reaper.file_exists = function(p)
    if p == "/opt/homebrew/bin/lilypond" then return true end
    return file_exists(p)
  end
  _G.reaper.ExecProcess = function(cmdline, timeout_ms)
    captured_exec[#captured_exec + 1] = { cmd = cmdline, timeout = timeout_ms }
    local sh_path = cmdline:match("^/bin/sh '(.+)'$")
    if sh_path then
      sh_path = sh_path:gsub("'\\''", "'")
      captured_sh_body = read_all(sh_path)
    end
    return ""
  end
  _G.reaper.JS_Dialog_BrowseForSaveFile = function()
    local dir_with_quote = posix_root .. "/Jane's Song Folder"
    mkdir_p((export_suite_dir .. SEP .. "posix_work" .. SEP .. "Jane's Song Folder"))
    return 1, dir_with_quote .. "/My Drum Chart.pdf"
  end
  _G.reaper.defer = function(fn) posix_defer = fn end

  dofile(root_dir .. SEP .. "LilyPond_Drum_Notation.lua")
  os.getenv = orig_getenv
  _G.__LILYPOND_DRUMS_TEST_OS = nil

  assert(posix_ext["LilyPondDrumNotation:lilypond_path"] == "/opt/homebrew/bin/lilypond",
    "Expected POSIX discovery to find /opt/homebrew/bin/lilypond")

  posix_defer()
  assert(#captured_exec == 1, "Expected 1 POSIX UI compile job")
  assert(not captured_exec[1].cmd:find("//ReaperLilyPondDrums", 1, true),
    "Expected trailing slash on macOS $TMPDIR to be stripped: " .. captured_exec[1].cmd)
  assert(captured_exec[1].cmd:match("^/bin/sh '.+/ReaperLilyPondDrums/score_1%.sh'$"),
    "Unexpected POSIX ExecProcess command: " .. captured_exec[1].cmd)

  posix_click = "Save..."
  posix_defer()
  assert(#captured_exec == 2, "Expected POSIX PDF export job")
  assert(captured_sh_body ~= nil, "Expected .sh launcher script to be written")
  assert(captured_sh_body:find("#!/bin/sh\nexport GIO_USE_VFS=local\n", 1, true) == 1,
    "Expected POSIX .sh header:\n" .. tostring(captured_sh_body))
  assert(captured_sh_body:find("'/opt/homebrew/bin/lilypond' -dbackend=cairo --pdf -o ", 1, true),
    "Missing quoted lilypond command in .sh:\n" .. tostring(captured_sh_body))
  assert(captured_sh_body:find("Jane'\\''s Song Folder/My Drum Chart", 1, true),
    "Expected POSIX single-quote escaping for apostrophe in path:\n" .. tostring(captured_sh_body))
  assert(captured_sh_body:find("echo $? > '", 1, true), "Missing POSIX exit code capture in .sh")

  print("[PASS] POSIX macOS/Linux mode: /opt/homebrew/bin/lilypond discovery, $TMPDIR slash strip, and safe .sh quoting verified")

  _G.reaper = nil
  package.preload["imgui"] = nil
  package.loaded["imgui"] = nil
end

local function parse_rpp_drums_and_tempo(rpp_path, target_track_name)
  local f = assert(io.open(rpp_path, "r"), "Cannot open RPP: " .. tostring(rpp_path))
  local init_bpm, init_num, init_denom = 120, 4, 4
  local tempo_pts = {}
  local in_tempo_env = false

  local tracks = {}
  local cur_track = nil
  local track_depth = 0
  local in_notenames = false
  local cur_item = nil
  local item_depth = 0
  local in_midi = false
  local midi_depth = 0

  for raw_line in f:lines() do
    local line = raw_line:gsub("\r$", "")
    local trimmed = line:match("^%s*(.-)%s*$")

    if not cur_track and not in_tempo_env then
      local tb, tn, td = trimmed:match("^TEMPO%s+([%d%.]+)%s+(%d+)%s+(%d+)")
      if tb then
        init_bpm, init_num, init_denom = tonumber(tb), tonumber(tn), tonumber(td)
      end
    end

    if trimmed == "<TEMPOENVEX" then
      in_tempo_env = true
    elseif in_tempo_env then
      if trimmed == ">" then
        in_tempo_env = false
      else
        local pt_t, pt_bpm, pt_shape, pt_sig =
          trimmed:match("^PT%s+([%d%.]+)%s+([%d%.]+)%s+(%d+)%s+(%d+)")
        if pt_t then
          local packed = tonumber(pt_sig) or 0
          local num, denom = nil, nil
          if packed > 0 then
            num = packed & 0xFFFF
            denom = packed >> 16
          end
          tempo_pts[#tempo_pts + 1] = {
            t = tonumber(pt_t),
            bpm = tonumber(pt_bpm),
            shape = tonumber(pt_shape),
            num = num,
            denom = denom,
          }
        end
      end
    elseif trimmed:match("^<TRACK") then
      cur_track = { name = "", note_names = {}, items = {} }
      tracks[#tracks + 1] = cur_track
      track_depth = 1
      cur_item = nil
      in_midi = false
      in_notenames = false
    elseif track_depth > 0 and cur_track then
      if trimmed:sub(1, 1) == "<" then
        track_depth = track_depth + 1
        if trimmed == "<MIDINOTENAMES" then
          in_notenames = true
        elseif trimmed == "<ITEM" then
          cur_item = { pos = 0, len = 0, mute = 0, playrate = 1, ppq = 960, events = {} }
          item_depth = track_depth
        elseif cur_item and trimmed:match("^<SOURCE%s+MIDI") then
          in_midi = true
          midi_depth = track_depth
        end
      elseif trimmed == ">" then
        if in_midi and track_depth == midi_depth then
          in_midi = false
        elseif cur_item and track_depth == item_depth then
          cur_track.items[#cur_track.items + 1] = cur_item
          cur_item = nil
        elseif in_notenames then
          in_notenames = false
        end
        track_depth = track_depth - 1
        if track_depth == 0 then cur_track = nil end
      else
        if track_depth == 1 then
          local nm = trimmed:match('^NAME%s+"([^"]*)"') or trimmed:match("^NAME%s+(%S+)$")
          if nm then cur_track.name = nm end
        elseif in_notenames then
          local ch_s, p_s, lbl = trimmed:match('^(%-?%d+)%s+(%d+)%s+"([^"]+)"')
          if p_s then
            local p = tonumber(p_s)
            if not cur_track.note_names[p] or tonumber(ch_s) == 0 then
              cur_track.note_names[p] = lbl
            end
          end
        elseif in_midi and cur_item then
          local ppq_s = trimmed:match("^HASDATA%s+%d+%s+(%d+)%s+QN")
          if ppq_s then
            cur_item.ppq = tonumber(ppq_s)
          else
            local tag, d_s, st_s, d1_s, d2_s = trimmed:match("^([Ee]m?)%s+(%d+)%s+(%x+)%s+(%x+)%s+(%x+)")
            if tag then
              cur_item.events[#cur_item.events + 1] = {
                delta = tonumber(d_s),
                muted = (tag == "Em" or tag == "em"),
                status = tonumber(st_s, 16),
                d1 = tonumber(d1_s, 16),
                d2 = tonumber(d2_s, 16),
              }
            end
          end
        elseif cur_item and track_depth == item_depth then
          local pos_s = trimmed:match("^POSITION%s+([%d%.%-]+)")
          if pos_s then cur_item.pos = tonumber(pos_s) end
          local len_s = trimmed:match("^LENGTH%s+([%d%.%-]+)")
          if len_s then cur_item.len = tonumber(len_s) end
          local mute_s = trimmed:match("^MUTE%s+(%d+)")
          if mute_s then cur_item.mute = tonumber(mute_s) end
          local pr_s = trimmed:match("^PLAYRATE%s+([%d%.]+)")
          if pr_s then cur_item.playrate = tonumber(pr_s) end
        end
      end
    end
  end
  f:close()

  local chosen_tr = nil
  for _, tr in ipairs(tracks) do
    if target_track_name and tr.name == target_track_name then
      chosen_tr = tr
      break
    elseif not target_track_name and #tr.items > 0 then
      for _, it in ipairs(tr.items) do
        if #it.events > 0 then chosen_tr = tr; break end
      end
      if chosen_tr then break end
    end
  end
  assert(chosen_tr, "Target MIDI track not found in RPP: " .. tostring(target_track_name or "(auto)"))

  if #tempo_pts == 0 or tempo_pts[1].t > 1e-6 then
    table.insert(tempo_pts, 1, { t = 0.0, bpm = init_bpm, shape = 1, num = init_num, denom = init_denom })
  else
    tempo_pts[1].num = tempo_pts[1].num or init_num
    tempo_pts[1].denom = tempo_pts[1].denom or init_denom
  end

  local cur_qn = 0.0
  local cur_num, cur_denom = init_num, init_denom
  for i = 1, #tempo_pts do
    local p = tempo_pts[i]
    if i > 1 then
      local prev = tempo_pts[i - 1]
      local dt = p.t - prev.t
      local avg_bpm = (prev.shape == 0) and ((prev.bpm + p.bpm) * 0.5) or prev.bpm
      cur_qn = cur_qn + dt * (avg_bpm / 60.0)
    end
    p.qn = cur_qn
    if p.num and p.denom and p.num > 0 and p.denom > 0 then
      cur_num, cur_denom = p.num, p.denom
    end
    p.eff_num = cur_num
    p.eff_denom = cur_denom
  end

  local function time_to_qn(sec)
    if sec <= tempo_pts[1].t then return 0.0 end
    for i = #tempo_pts, 1, -1 do
      local p = tempo_pts[i]
      if sec >= p.t - 1e-9 then
        local dt = sec - p.t
        local nxt = tempo_pts[i + 1]
        if p.shape == 0 and nxt and nxt.t > p.t then
          local frac = math.min(1.0, dt / (nxt.t - p.t))
          local bpm_at_t = p.bpm + (nxt.bpm - p.bpm) * frac
          return p.qn + dt * ((p.bpm + bpm_at_t) * 0.5 / 60.0)
        end
        return p.qn + dt * (p.bpm / 60.0)
      end
    end
    return 0.0
  end

  local notes = {}
  local max_item_end_qn = 0.0
  for _, it in ipairs(chosen_tr.items) do
    if it.mute == 0 then
      local start_qn = time_to_qn(it.pos)
      local end_qn = time_to_qn(it.pos + it.len)
      if end_qn > max_item_end_qn then max_item_end_qn = end_qn end
      local ticks = 0
      for _, ev in ipairs(it.events) do
        ticks = ticks + ev.delta
        if not ev.muted and (ev.status & 0xF0) == 0x90 and ev.d2 > 0 then
          local qn = start_qn + (ticks / it.ppq) / (it.playrate or 1.0)
          if qn <= end_qn + 1e-4 then
            notes[#notes + 1] = {
              qn = qn,
              pitch = ev.d1,
              vel = ev.d2,
              chan = ev.status & 0x0F,
              note_name = chosen_tr.note_names[ev.d1],
            }
          end
        end
      end
    end
  end

  table.sort(notes, function(a, b)
    if math.abs(a.qn - b.qn) > 1e-6 then return a.qn < b.qn end
    return a.pitch < b.pitch
  end)

  local end_target_qn = math.max(max_item_end_qn, tempo_pts[#tempo_pts].qn + 8.0)
  local measures = {}
  local m_qn = 0.0
  local m_idx = 1
  local pt_idx = 1
  while m_qn < end_target_qn - 1e-5 do
    while pt_idx < #tempo_pts and tempo_pts[pt_idx + 1].qn <= m_qn + 1e-4 do
      pt_idx = pt_idx + 1
    end
    local pt = tempo_pts[pt_idx]
    local num, denom, tempo = pt.eff_num, pt.eff_denom, pt.bpm
    local bar_len_qn = num * (4.0 / denom)
    local next_qn = m_qn + bar_len_qn
    local nxt_sig_pt = nil
    for j = pt_idx + 1, #tempo_pts do
      if tempo_pts[j].num and tempo_pts[j].qn > m_qn + 1e-4 and tempo_pts[j].qn < next_qn - 1e-4 then
        nxt_sig_pt = tempo_pts[j]
        break
      end
    end
    if nxt_sig_pt then
      next_qn = nxt_sig_pt.qn
    end
    measures[#measures + 1] = {
      index = m_idx,
      qn_start = m_qn,
      qn_end = next_qn,
      num = num,
      denom = denom,
      tempo = tempo,
    }
    m_qn = next_qn
    m_idx = m_idx + 1
  end

  return measures, notes, chosen_tr.name, #chosen_tr.items
end

if arg and arg[1] and arg[1] ~= "" then
  local rpp_path = arg[1]
  local req_track = arg[2]
  local out_dir = arg[3] or (tests_dir .. SEP .. "out")
  mkdir_p(out_dir)
  local probe = io.open(out_dir .. SEP .. ".write_probe", "wb")
  if probe then
    probe:close()
    os.remove(out_dir .. SEP .. ".write_probe")
  else
    out_dir = TEST_TMP .. SEP .. "rpp_out"
    mkdir_p(out_dir)
  end

  local rpp_measures, rpp_notes, tr_name, n_items = parse_rpp_drums_and_tempo(rpp_path, req_track)
  local proj_stem = (rpp_path:match("([^/\\]+)$") or "Project"):gsub("%.[rR][pP][pP]$", "")
  local safe_stem = (proj_stem .. "_" .. tr_name):gsub('[<>:"/\\|%?%*]+', "_"):gsub("%s+", "_")

  local ly_ui, geom_ui = core.build_lilypond(rpp_measures, rpp_notes, {
    map_id = "auto",
    style = "compact",
    voice_mode = "hands_feet",
    layout_mode = "wrapped",
    dpi = 170,
    compress_rests = true,
  })
  local ui_base = out_dir .. SEP .. safe_stem .. "_ui"
  write_all(ui_base .. ".ly", ly_ui)
  local flags_ui = string.format("-dbackend=cairo --png -dresolution=%d", geom_ui.dpi)
  local code_ui, log_ui, el_ui = run_lilypond(flags_ui, ui_base, ui_base .. ".ly", ui_base .. ".log")
  assert(code_ui == 0, "RPP UI compile failed:\n" .. log_ui)
  assert_clean_lilypond_log(log_ui, "rpp_ui")
  os.remove(ui_base .. ".log")
  local rw, rh = read_png_dimensions(ui_base .. ".png")

  local ly_pdf = core.build_lilypond(rpp_measures, rpp_notes, {
    map_id = "auto",
    style = "compact",
    voice_mode = "hands_feet",
    for_pdf_export = true,
    title = proj_stem,
    subtitle = tr_name,
  })
  local pdf_base = out_dir .. SEP .. safe_stem
  write_all(pdf_base .. ".ly", ly_pdf)
  local code_pdf, log_pdf, el_pdf = run_lilypond("-dbackend=cairo --pdf", pdf_base, pdf_base .. ".ly", pdf_base .. ".log")
  assert(code_pdf == 0, "RPP PDF compile failed:\n" .. log_pdf)
  assert_clean_lilypond_log(log_pdf, "rpp_pdf")
  os.remove(pdf_base .. ".log")
  local rpp_pdf = assert(read_all(pdf_base .. ".pdf"))
  assert(rpp_pdf:sub(1, 5) == "%PDF-")

  print(string.format(
    "[PASS] RPP verification (%s / %s): %d items, %d notes, %d bars -> UI %dx%d px (%.2fs), PDF %d bytes (%.2fs) in %s",
    proj_stem, tr_name, n_items, #rpp_notes, #rpp_measures, rw, rh, el_ui, #rpp_pdf, el_pdf, out_dir))
end

rm_rf(TEST_TMP)
print("ALL DRUM NOTATION TESTS PASSED.")
