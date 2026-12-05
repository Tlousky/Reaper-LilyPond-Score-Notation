local info = debug.getinfo(1, "S")
local script_path = info and info.source and info.source:sub(2) or ""
local script_dir = script_path:match("^(.*)[/\\][^/\\]+$") or "."
package.path = script_dir .. "/?.lua;" .. package.path

if not reaper or not reaper.ImGui_GetBuiltinPath then
  if reaper and reaper.ShowMessageBox then
    reaper.ShowMessageBox(
      "ReaImGui is required for LilyPond Score Notation.\nInstall 'ReaImGui: ReaScript binding for Dear ImGui' via ReaPack.",
      "LilyPond Score Notation", 0)
  end
  return
end

package.path = reaper.ImGui_GetBuiltinPath() .. "/?.lua;" .. package.path
local ImGui = require("imgui")("0.10")
local core = require("score_notation_core")

local EXT_SECTION = "LilyPondScoreNotation"
local APP_TITLE = "LilyPond Score Notation"

local SEP = (_G.__LILYPOND_SCORE_TEST_OS == "posix") and "/"
  or (_G.__LILYPOND_SCORE_TEST_OS == "windows") and "\\"
  or package.config:sub(1, 1)
local IS_WINDOWS = (SEP == "\\")

local INSTALL_HINT = IS_WINDOWS
  and "Install LilyPond 2.24+ via WinGet (winget install --id LilyPond.LilyPond -e)."
  or "Install LilyPond 2.24+ via Homebrew, your Linux package manager, or lilypond.org."

local function sh_quote(s)
  return "'" .. tostring(s):gsub("'", "'\\''") .. "'"
end

local function file_exists(path)
  if not path or path == "" then return false end
  if reaper.file_exists then return reaper.file_exists(path) end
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

local function sanitize_filename(name)
  local s = (name or "Score"):gsub('[<>:"/\\|%?%*]+', "_"):gsub("%s+", "_")
  s = s:match("^_*(.-)_*$")
  return (s ~= "") and s or "Score"
end

local function ensure_dir(dir_path)
  if reaper.RecursiveCreateDirectory then
    reaper.RecursiveCreateDirectory(dir_path, 0)
  elseif IS_WINDOWS then
    os.execute('if not exist "' .. dir_path .. '" mkdir "' .. dir_path .. '"')
  else
    os.execute("mkdir -p " .. sh_quote(dir_path))
  end
end

local function discover_lilypond()
  local saved = reaper.GetExtState(EXT_SECTION, "lilypond_path")
  if file_exists(saved) then return saved end

  if IS_WINDOWS then
    local local_app = os.getenv("LOCALAPPDATA") or ""
    if local_app ~= "" and reaper.EnumerateSubdirectories then
      local pkgs_dir = local_app .. "\\Microsoft\\WinGet\\Packages"
      local i = 0
      while true do
        local sub = reaper.EnumerateSubdirectories(pkgs_dir, i)
        if not sub then break end
        if sub:lower():find("lilypond", 1, true) then
          local pkg_full = pkgs_dir .. "\\" .. sub
          local direct = pkg_full .. "\\bin\\lilypond.exe"
          if file_exists(direct) then
            reaper.SetExtState(EXT_SECTION, "lilypond_path", direct, true)
            return direct
          end
          local j = 0
          while true do
            local inner = reaper.EnumerateSubdirectories(pkg_full, j)
            if not inner then break end
            local candidate = pkg_full .. "\\" .. inner .. "\\bin\\lilypond.exe"
            if file_exists(candidate) then
              reaper.SetExtState(EXT_SECTION, "lilypond_path", candidate, true)
              return candidate
            end
            j = j + 1
          end
        end
        i = i + 1
      end
    end

    local win_candidates = {
      "C:\\Program Files\\LilyPond\\usr\\bin\\lilypond.exe",
      "C:\\Program Files\\LilyPond\\bin\\lilypond.exe",
      "C:\\Program Files (x86)\\LilyPond\\usr\\bin\\lilypond.exe",
      "C:\\ProgramData\\chocolatey\\bin\\lilypond.exe",
    }
    local user_profile = os.getenv("USERPROFILE") or ""
    if user_profile ~= "" then
      win_candidates[#win_candidates + 1] = user_profile .. "\\scoop\\apps\\lilypond\\current\\bin\\lilypond.exe"
    end
    for _, c in ipairs(win_candidates) do
      if file_exists(c) then
        reaper.SetExtState(EXT_SECTION, "lilypond_path", c, true)
        return c
      end
    end

    if reaper.ExecProcess then
      local out = reaper.ExecProcess('cmd.exe /D /C "where lilypond.exe"', 2000)
      if out then
        local code, first_line = out:match("^(%-?%d+)\r?\n([^\r\n]+)")
        if code == "0" and first_line and file_exists(first_line) then
          reaper.SetExtState(EXT_SECTION, "lilypond_path", first_line, true)
          return first_line
        end
      end
    end
  else
    local home = os.getenv("HOME") or ""
    local posix_candidates = {
      "/opt/homebrew/bin/lilypond",
      "/usr/local/bin/lilypond",
      "/opt/local/bin/lilypond",
      "/usr/bin/lilypond",
      "/snap/bin/lilypond",
      "/opt/lilypond/bin/lilypond",
    }
    if home ~= "" then
      posix_candidates[#posix_candidates + 1] = home .. "/.local/bin/lilypond"
      posix_candidates[#posix_candidates + 1] = home .. "/.local/lilypond/bin/lilypond"
      posix_candidates[#posix_candidates + 1] = home .. "/bin/lilypond"
    end
    posix_candidates[#posix_candidates + 1] = "/Applications/LilyPond.app/Contents/Resources/bin/lilypond"

    for _, c in ipairs(posix_candidates) do
      if file_exists(c) then
        reaper.SetExtState(EXT_SECTION, "lilypond_path", c, true)
        return c
      end
    end

    if reaper.ExecProcess then
      local out = reaper.ExecProcess('/bin/sh -c "command -v lilypond"', 2000)
      if out then
        local code, first_line = out:match("^(%-?%d+)\r?\n([^\r\n]+)")
        if code == "0" and first_line and file_exists(first_line) then
          reaper.SetExtState(EXT_SECTION, "lilypond_path", first_line, true)
          return first_line
        end
      end
    end
  end

  return nil
end

local function make_work_dir()
  local root = os.getenv("TMPDIR")
    or os.getenv("TEMP")
    or os.getenv("TMP")
    or (not IS_WINDOWS and "/tmp" or nil)
    or reaper.GetResourcePath()
  root = (root or "."):gsub("[/\\]+$", "")
  local base = root .. SEP .. "ReaperLilyPondScore"
  ensure_dir(base)
  return base
end

local DRUM_STYLE_OPTIONS = {
  { id = "compact",  label = "Compact Kit" },
  { id = "weinberg", label = "PAS / Weinberg" },
}

local DRUM_VOICE_OPTIONS = {
  { id = "hands_feet",    label = "Hands / Feet" },
  { id = "cymbals_drums", label = "Cymbals / Drums" },
}

local VIEW_OPTIONS = {
  { id = "wrapped", label = "Wrapped Page" },
  { id = "ribbon",  label = "Horizontal Ribbon" },
}

local SCOPE_OPTIONS = {
  { id = "track",     label = "Full Track" },
  { id = "selected",  label = "Selected Items" },
  { id = "time_sel",  label = "Time Selection" },
}

local STAFF_MODE_CYCLE = { "auto", "grand", "treble", "bass" }
local STAFF_MODE_LABEL = {
  auto = "Auto",
  grand = "Grand",
  treble = "Treble",
  bass = "Bass",
}

local EXPORT_OPTIONS = {
  {
    id = "pdf",
    label = "PDF (.pdf)",
    ext = ".pdf",
    dialog_title = "Save Score PDF",
    filter = "PDF Score (*.pdf)\0*.pdf\0All Files (*.*)\0*.*\0\0",
    keep_ly = false,
    compile_flags = "-dbackend=cairo --pdf",
    for_pdf = true,
    open_after = true,
  },
  {
    id = "pdf_ly",
    label = "PDF + .ly",
    ext = ".pdf",
    dialog_title = "Save Score (PDF + .ly)",
    filter = "PDF Score + LilyPond (*.pdf)\0*.pdf\0All Files (*.*)\0*.*\0\0",
    keep_ly = true,
    compile_flags = "-dbackend=cairo --pdf",
    for_pdf = true,
    open_after = true,
  },
  {
    id = "ly",
    label = "LilyPond (.ly)",
    ext = ".ly",
    dialog_title = "Save LilyPond Source (.ly)",
    filter = "LilyPond Source (*.ly)\0*.ly\0All Files (*.*)\0*.*\0\0",
    keep_ly = true,
    compile_flags = nil,
    for_pdf = true,
    open_after = false,
  },
  {
    id = "png",
    label = "PNG (.png)",
    ext = ".png",
    dialog_title = "Save Score PNG",
    filter = "PNG Score Image (*.png)\0*.png\0All Files (*.*)\0*.*\0\0",
    keep_ly = false,
    compile_flags = "-dbackend=cairo --png -dresolution=220",
    for_pdf = false,
    open_after = true,
  },
  {
    id = "midi",
    label = "MIDI (.mid)",
    ext = ".mid",
    dialog_title = "Save Guitar Pro / Standard MIDI (.mid)",
    filter = "Standard MIDI File (*.mid)\0*.mid\0All Files (*.*)\0*.*\0\0",
    keep_ly = false,
    compile_flags = nil,
    is_midi = true,
    for_pdf = false,
    open_after = false,
  },
}

local EXPORT_BY_ID = {}
for _, opt in ipairs(EXPORT_OPTIONS) do
  EXPORT_BY_ID[opt.id] = opt
end

local function load_pref(key, default_val)
  local v = reaper.GetExtState(EXT_SECTION, key)
  if v and v ~= "" then return v end
  return default_val
end

local saved_export_fmt = load_pref("export_format", "pdf")

local state = {
  ctx = nil,
  lilypond_exe = discover_lilypond(),
  work_dir = make_work_dir(),

  instrument = load_pref("instrument", "drums"),
  custom_multi_track = reaper.GetExtState(EXT_SECTION, "custom_multi_track") == "1",
  pinned_track = nil,
  multi_tracks = {},
  part_staff_modes = {},
  part_roles = {},
  active_tracks = {},
  active_tracks_label = "",

  scope = load_pref("scope", "track"),
  map_id = load_pref("map_id", "auto"),
  drum_style = load_pref("drum_style", "compact"),
  voice_mode = load_pref("voice_mode", "hands_feet"),

  guitar_view = load_pref("guitar_view", "staff_tab"),
  guitar_tuning = load_pref("guitar_tuning", "standard"),
  capo = load_pref("capo", "0"),
  guitar_chords = load_pref("guitar_chords", "names"),

  bass_view = load_pref("bass_view", "staff_tab"),
  bass_tuning = load_pref("bass_tuning", "bass_4"),
  bass_chords = load_pref("bass_chords", "off"),

  kb_layout = load_pref("kb_layout", "multi_part"),
  split_pitch = load_pref("split_pitch", "60"),
  kb_chords = load_pref("kb_chords", "off"),

  vocal_clef = load_pref("vocal_clef", "auto"),
  vocal_chords = load_pref("vocal_chords", "off"),

  key_sig = load_pref("key_sig", "auto"),
  art_profile = load_pref("art_profile", "auto"),
  low_vel_mode = load_pref("low_vel_mode", "palm_mute"),
  pm_vel_max = tonumber(load_pref("pm_vel_max", "63")) or 63,
  dead_vel_max = tonumber(load_pref("dead_vel_max", "0")) or 0,
  accent_vel_min = tonumber(load_pref("accent_vel_min", "120")) or 120,
  filter_keyswitches = reaper.GetExtState(EXT_SECTION, "filter_keyswitches") ~= "0",
  ks_max_pitch = tonumber(load_pref("ks_max_pitch", "23")) or 23,
  fx_min_pitch = tonumber(load_pref("fx_min_pitch", "96")) or 96,
  parse_ks_pm = reaper.GetExtState(EXT_SECTION, "parse_ks_pm") ~= "0",
  grid_div = load_pref("grid_div", "16"),
  detect_triplets = reaper.GetExtState(EXT_SECTION, "detect_triplets") ~= "0",
  smart_tab_fingering = reaper.GetExtState(EXT_SECTION, "smart_tab_fingering") ~= "0",
  compress_rests = reaper.GetExtState(EXT_SECTION, "compress_rests") ~= "0",
  cached_key_hash = nil,
  cached_key_map = nil,
  layout_mode = load_pref("layout_mode", "wrapped"),
  export_format = EXPORT_BY_ID[saved_export_fmt] and saved_export_fmt or "pdf",
  dim_sheet = reaper.GetExtState(EXT_SECTION, "dim_sheet") == "1",
  follow_playhead = reaper.GetExtState(EXT_SECTION, "follow_playhead") ~= "0",
  zoom = tonumber(reaper.GetExtState(EXT_SECTION, "zoom")) or 1.0,

  last_state_hash = nil,
  dirty_since = nil,
  force_rebuild = true,

  job_seq = 0,
  running_job = nil,
  export_job = nil,

  score_pages = {},
  score_w = 0,
  score_h = 0,
  sync_map = nil,
  note_count = 0,
  measure_count = 0,

  status_text = "Initializing...",
  error_text = nil,
  export_status = nil,
  manual_scroll_pause_until = 0,
  last_followed_sid = nil,
}

local function save_pref(key, val)
  reaper.SetExtState(EXT_SECTION, key, tostring(val), true)
end

local function is_multi_track_preset(inst)
  return inst == "keyboards" or inst == "guitar" or inst == "vocals"
end

local function is_multi_track_active()
  return state.custom_multi_track or is_multi_track_preset(state.instrument)
end

local function effective_track_role(guid)
  if state.custom_multi_track then
    local r = state.part_roles[guid]
    if r and r ~= "" and r ~= "preset" then return r end
  end
  return state.instrument
end

local function get_track_name(track)
  if not track then return "" end
  local ok, name = reaper.GetTrackName(track)
  return ok and name or "Track"
end

local function get_track_guid(track)
  if not track then return "" end
  return reaper.GetTrackGUID(track) or tostring(track)
end

local function track_has_midi_items(track)
  if not track then return false end
  local n = reaper.CountTrackMediaItems(track)
  for i = 0, n - 1 do
    local item = reaper.GetTrackMediaItem(track, i)
    local take = item and reaper.GetActiveTake(item)
    if take and reaper.TakeIsMIDI(take) then return true end
  end
  return false
end

local function collect_track_fx_names(track)
  local names = {}
  if not track or not reaper.TrackFX_GetCount then return names end
  local cnt = reaper.TrackFX_GetCount(track)
  for i = 0, cnt - 1 do
    local ok, fx_name = reaper.TrackFX_GetFXName(track, i)
    if ok and fx_name and fx_name ~= "" then
      names[#names + 1] = fx_name
    end
  end
  return names
end

local INSTRUMENT_KEYWORDS = {
  drums     = { "drum", "kit", "perc", "ssd", "slate", "superior", "addictive", "ezdrummer", "ggd" },
  guitar    = { "guitar", "gtr", "acoust", "elec", "lead gtr", "rhythm", "amplitube", "neural", "ample metal", "eclipse", "hellrazer", "hellrazr", "ame", "amh" },
  bass      = { "bass", "sub", "trilian", "modo bass", "ampeg", "ample metal ray", "ample bass", "amr" },
  keyboards = { "piano", "key", "synth", "organ", "rhodes", "ep", "wurli", "pad", "clav", "harpsi", "pianoteq", "keyscape" },
  vocals    = { "vocal", "vox", "voice", "choir", "sing", "melody", "soprano", "alto", "tenor", "baritone", "harmony" },
}

local function score_track_for_instrument(track, inst)
  if not track_has_midi_items(track) then return -1 end
  local name = get_track_name(track):lower()
  local s = 1
  local kws = INSTRUMENT_KEYWORDS[inst] or {}
  for _, kw in ipairs(kws) do
    if name:find(kw, 1, true) then
      s = s + 25
      break
    end
  end
  for _, fx in ipairs(collect_track_fx_names(track)) do
    local fl = fx:lower()
    for _, kw in ipairs(kws) do
      if fl:find(kw, 1, true) then
        s = s + 20
        break
      end
    end
  end
  return s
end

local function is_drum_track_candidate(track)
  return score_track_for_instrument(track, "drums") >= 20
end

local function resolve_single_track(inst)
  if state.pinned_track and reaper.ValidatePtr2(0, state.pinned_track, "MediaTrack*") then
    return state.pinned_track
  end
  state.pinned_track = nil

  local want_non_drum = (inst ~= "drums")

  if reaper.MIDIEditor_GetActive then
    local me = reaper.MIDIEditor_GetActive()
    if me then
      local take = reaper.MIDIEditor_GetTake(me)
      if take and reaper.ValidatePtr2(0, take, "MediaItem_Take*") then
        local tr = reaper.GetMediaItemTake_Track(take)
        if tr and (not want_non_drum or not is_drum_track_candidate(tr)) then
          return tr
        end
      end
    end
  end

  local sel_tr = reaper.GetSelectedTrack(0, 0)
  if sel_tr and track_has_midi_items(sel_tr) then
    if (not want_non_drum) or (not is_drum_track_candidate(sel_tr)) then
      return sel_tr
    end
  end

  local best_tr, best_score = nil, -1
  local n_tr = reaper.CountTracks(0)
  for i = 0, n_tr - 1 do
    local tr = reaper.GetTrack(0, i)
    if track_has_midi_items(tr) then
      local sc = score_track_for_instrument(tr, inst)
      if want_non_drum and is_drum_track_candidate(tr) then
        sc = sc - 50
      end
      if sc > best_score then
        best_score = sc
        best_tr = tr
      end
    end
  end
  return best_tr or sel_tr
end

local function resolve_target_tracks()
  local inst = state.instrument
  if is_multi_track_active() then
    local chosen = {}
    local n_tr = reaper.CountTracks(0)
    for i = 0, n_tr - 1 do
      local tr = reaper.GetTrack(0, i)
      local g = get_track_guid(tr)
      if state.multi_tracks[g] then
        chosen[#chosen + 1] = tr
      end
    end
    if #chosen > 0 then
      return chosen, true
    end
    local auto_tr = resolve_single_track(inst)
    return auto_tr and { auto_tr } or {}, false
  end

  local tr = resolve_single_track(inst)
  return tr and { tr } or {}, (state.pinned_track ~= nil)
end

local function build_tempo_signature_hash()
  local parts = {}
  local n_pts = reaper.CountTempoTimeSigMarkers(0)
  parts[#parts + 1] = tostring(n_pts)
  local _, _, _, num0, denom0, bpm0 = reaper.TimeMap_GetMeasureInfo(0, 0)
  parts[#parts + 1] = string.format("%.2f:%d/%d", bpm0 or 120, num0 or 4, denom0 or 4)
  for i = 0, math.min(n_pts - 1, 64) do
    local _, tpos, _, _, bpm, tnum, tdenom = reaper.GetTempoTimeSigMarker(0, i)
    parts[#parts + 1] = string.format("%.3f:%.2f:%d/%d", tpos or 0, bpm or 0, tnum or 0, tdenom or 0)
  end
  return table.concat(parts, ";")
end

local function item_is_audible(track, item)
  if reaper.GetMediaItemInfo_Value(item, "B_MUTE") ~= 0 then return false end
  local num_lanes = reaper.GetMediaTrackInfo_Value(track, "I_NUMFIXEDLANES") or 1
  if num_lanes > 1 then
    local plays = reaper.GetMediaItemInfo_Value(item, "C_LANEPLAYS")
    if plays == 0 then return false end
  end
  return true
end

local function get_time_selection_bounds()
  if not reaper.GetSet_LoopTimeRange2 then return nil, nil end
  local t0, t1 = reaper.GetSet_LoopTimeRange2(0, false, false, 0, 0, false)
  if t0 and t1 and t1 > t0 + 1e-4 then
    return t0, t1
  end
  return nil, nil
end

local function current_chords_mode()
  if state.instrument == "guitar" then return state.guitar_chords end
  if state.instrument == "bass" then return state.bass_chords end
  if state.instrument == "keyboards" then return state.kb_chords end
  if state.instrument == "vocals" then return state.vocal_chords end
  return "off"
end

local function compute_state_hash(tracks)
  if not tracks or #tracks == 0 then return "no_tracks:" .. state.instrument end
  local t_hashes = {}
  for _, track in ipairs(tracks) do
    local guid = get_track_guid(track)
    local midi_hash = ""
    if state.scope == "selected" then
      local hparts = {}
      local n_sel = reaper.CountSelectedMediaItems(0)
      for i = 0, n_sel - 1 do
        local it = reaper.GetSelectedMediaItem(0, i)
        if it and reaper.GetMediaItem_Track(it) == track then
          local tk = reaper.GetActiveTake(it)
          if tk and reaper.TakeIsMIDI(tk) then
            local ok, _, h = pcall(reaper.MIDI_GetHash, tk, true)
            hparts[#hparts + 1] = string.format("%.4f:%.4f:%s",
              reaper.GetMediaItemInfo_Value(it, "D_POSITION"),
              reaper.GetMediaItemInfo_Value(it, "D_LENGTH"),
              ok and tostring(h) or "")
          end
        end
      end
      midi_hash = table.concat(hparts, "|")
    else
      local ok, _, th = pcall(reaper.MIDI_GetTrackHash, track, true)
      local item_bounds = {}
      local n_it = reaper.CountTrackMediaItems(track)
      for i = 0, n_it - 1 do
        local it = reaper.GetTrackMediaItem(track, i)
        if item_is_audible(track, it) then
          item_bounds[#item_bounds + 1] = string.format("%.3f+%.3f",
            reaper.GetMediaItemInfo_Value(it, "D_POSITION"),
            reaper.GetMediaItemInfo_Value(it, "D_LENGTH"))
        end
      end
      midi_hash = (ok and tostring(th) or "") .. "#" .. table.concat(item_bounds, ",")
    end
    t_hashes[#t_hashes + 1] = guid
      .. ":" .. (state.part_staff_modes[guid] or "auto")
      .. ":" .. (state.custom_multi_track and (state.part_roles[guid] or "preset") or "preset")
      .. ":" .. midi_hash
  end

  local ts_hash = ""
  if state.scope == "time_sel" then
    local t0, t1 = get_time_selection_bounds()
    ts_hash = string.format("%.3f-%.3f", t0 or 0, t1 or 0)
  end

  return table.concat({
    state.instrument,
    state.custom_multi_track and "1" or "0",
    table.concat(t_hashes, ";;"),
    state.scope,
    ts_hash,
    state.map_id,
    state.drum_style,
    state.voice_mode,
    state.guitar_view,
    state.guitar_tuning,
    state.capo,
    state.bass_view,
    state.bass_tuning,
    state.kb_layout,
    state.split_pitch,
    state.vocal_clef,
    current_chords_mode(),
    state.key_sig,
    state.art_profile,
    state.low_vel_mode,
    tostring(state.pm_vel_max),
    tostring(state.dead_vel_max),
    tostring(state.accent_vel_min),
    state.filter_keyswitches and "1" or "0",
    tostring(state.ks_max_pitch),
    tostring(state.fx_min_pitch),
    state.parse_ks_pm and "1" or "0",
    state.grid_div,
    state.detect_triplets and "1" or "0",
    state.smart_tab_fingering and "1" or "0",
    state.compress_rests and "1" or "0",
    state.layout_mode,
    build_tempo_signature_hash(),
  }, "||")
end

local function collect_project_data(tracks)
  if not tracks or #tracks == 0 then return {}, {}, 0 end

  local ts_start, ts_end = nil, nil
  if state.scope == "time_sel" then
    ts_start, ts_end = get_time_selection_bounds()
  end

  local min_start_sec = math.huge
  local max_end_sec = 0.0
  local parts = {}
  local total_notes = 0

  for t_idx, track in ipairs(tracks) do
    local guid = get_track_guid(track)
    local eff_role = effective_track_role(guid)
    local need_note_names = (eff_role == "drums")
    local need_lyrics = (eff_role == "vocals")
    local items = {}
    if state.scope == "selected" then
      local n_sel = reaper.CountSelectedMediaItems(0)
      for i = 0, n_sel - 1 do
        local it = reaper.GetSelectedMediaItem(0, i)
        if it and reaper.GetMediaItem_Track(it) == track and item_is_audible(track, it) then
          items[#items + 1] = it
        end
      end
    end
    if #items == 0 then
      local n_it = reaper.CountTrackMediaItems(track)
      for i = 0, n_it - 1 do
        local it = reaper.GetTrackMediaItem(track, i)
        if it and item_is_audible(track, it) then
          items[#items + 1] = it
        end
      end
    end

    local name_cache = {}
    local function lookup_note_name(pitch, chan)
      if not need_note_names then return nil end
      local key = pitch * 32 + (chan or 0)
      if name_cache[key] ~= nil then
        return name_cache[key] ~= false and name_cache[key] or nil
      end
      local nm = reaper.GetTrackMIDINoteNameEx(0, track, pitch, chan or 0)
      if not nm or nm == "" then
        nm = reaper.GetTrackMIDINoteNameEx(0, track, pitch, -1)
      end
      name_cache[key] = (nm and nm ~= "") and nm or false
      return (nm and nm ~= "") and nm or nil
    end

    local notes = {}
    local lyrics = {}

    for _, it in ipairs(items) do
      local take = reaper.GetActiveTake(it)
      if take and reaper.TakeIsMIDI(take) then
        local pos_sec = reaper.GetMediaItemInfo_Value(it, "D_POSITION")
        local len_sec = reaper.GetMediaItemInfo_Value(it, "D_LENGTH")
        local end_sec = pos_sec + len_sec
        if pos_sec < min_start_sec then min_start_sec = pos_sec end
        if end_sec > max_end_sec then max_end_sec = end_sec end

        local item_start_qn = reaper.TimeMap2_timeToQN(0, pos_sec)
        local item_end_qn = reaper.TimeMap2_timeToQN(0, end_sec)
        local _, note_cnt, _, text_cnt = reaper.MIDI_CountEvts(take)

        for n_idx = 0, (note_cnt or 0) - 1 do
          local ok, _, muted, start_ppq, end_ppq, chan, pitch, vel = reaper.MIDI_GetNote(take, n_idx)
          if ok and not muted and vel and vel > 0 then
            local qn = reaper.MIDI_GetProjQNFromPPQPos(take, start_ppq)
            local end_qn = reaper.MIDI_GetProjQNFromPPQPos(take, end_ppq)
            if qn >= item_start_qn - 1e-4 and qn <= item_end_qn + 1e-4 then
              notes[#notes + 1] = {
                qn = qn,
                end_qn = math.max(qn + 0.0625, math.min(end_qn, item_end_qn)),
                pitch = pitch,
                vel = vel,
                chan = chan,
                note_name = lookup_note_name(pitch, chan),
              }
            end
          end
        end

        if need_lyrics and reaper.MIDI_GetTextSysexEvt and (text_cnt or 0) > 0 then
          local type5 = {}
          local type1 = {}
          for e_idx = 0, text_cnt - 1 do
            local ok, _, muted, ppq, evt_type, msg = reaper.MIDI_GetTextSysexEvt(take, e_idx)
            if ok and not muted and msg and msg ~= "" then
              local lqn = reaper.MIDI_GetProjQNFromPPQPos(take, ppq)
              if lqn >= item_start_qn - 1e-4 and lqn <= item_end_qn + 1e-4 then
                if evt_type == 5 then
                  type5[#type5 + 1] = { qn = lqn, text = msg }
                elseif evt_type == 1 then
                  type1[#type1 + 1] = { qn = lqn, text = msg }
                end
              end
            end
          end
          local src = (#type5 > 0) and type5 or type1
          for _, l in ipairs(src) do lyrics[#lyrics + 1] = l end
        end
      end
    end

    table.sort(notes, function(a, b)
      if math.abs(a.qn - b.qn) > 1e-6 then return a.qn < b.qn end
      return a.pitch < b.pitch
    end)

    parts[t_idx] = {
      id = "part_" .. tostring(t_idx),
      name = get_track_name(track),
      notes = notes,
      lyrics = lyrics,
      fx_names = collect_track_fx_names(track),
      staff_mode = state.part_staff_modes[guid] or "auto",
      instrument = state.custom_multi_track and (state.part_roles[guid] or "preset") or nil,
    }
    total_notes = total_notes + #notes
  end

  if ts_start and ts_end then
    min_start_sec = ts_start
    max_end_sec = ts_end
  elseif state.scope ~= "selected" then
    min_start_sec = 0.0
    local proj_len = reaper.GetProjectLength and reaper.GetProjectLength(0) or max_end_sec
    if proj_len > max_end_sec then max_end_sec = proj_len end
  elseif min_start_sec == math.huge then
    min_start_sec = 0.0
  end

  if max_end_sec <= min_start_sec then
    max_end_sec = min_start_sec + 4.0
  end

  local start_qn_limit = reaper.TimeMap2_timeToQN(0, min_start_sec)
  local end_qn_limit = reaper.TimeMap2_timeToQN(0, max_end_sec)

  if ts_start and ts_end then
    for _, part in ipairs(parts) do
      local filtered = {}
      for _, n in ipairs(part.notes) do
        if n.qn >= start_qn_limit - 1e-4 and n.qn < end_qn_limit - 1e-4 then
          filtered[#filtered + 1] = n
        end
      end
      part.notes = filtered
    end
  end

  local measures = {}
  local m_idx = 0
  while m_idx < 4000 do
    local _, qn_s, qn_e, num, denom, tempo = reaper.TimeMap_GetMeasureInfo(0, m_idx)
    if not qn_e or qn_e <= qn_s then break end
    if qn_e > start_qn_limit + 1e-4 then
      measures[#measures + 1] = {
        index = m_idx + 1,
        qn_start = qn_s,
        qn_end = qn_e,
        num = (num and num > 0) and num or 4,
        denom = (denom and denom > 0) and denom or 4,
        tempo = (tempo and tempo > 0) and tempo or 120,
      }
    end
    if qn_e >= end_qn_limit - 1e-4 then break end
    m_idx = m_idx + 1
  end

  return measures, parts, total_notes
end

local function build_core_opts(extra)
  local o = {
    instrument = state.instrument,
    layout_mode = state.layout_mode,
    map_id = state.map_id,
    drum_style = state.drum_style,
    style = state.drum_style,
    voice_mode = state.voice_mode,
    guitar_view = state.guitar_view,
    guitar_tuning = state.guitar_tuning,
    capo = tonumber(state.capo) or 0,
    bass_view = state.bass_view,
    bass_tuning = state.bass_tuning,
    kb_layout = state.kb_layout,
    split_pitch = tonumber(state.split_pitch) or 60,
    vocal_clef = state.vocal_clef,
    chords_mode = current_chords_mode(),
    key_sig = state.key_sig,
    art_profile = state.art_profile,
    low_vel_mode = state.low_vel_mode,
    pm_vel_max = state.pm_vel_max,
    dead_vel_max = state.dead_vel_max,
    accent_vel_min = state.accent_vel_min,
    filter_keyswitches = state.filter_keyswitches,
    ks_max_pitch = state.ks_max_pitch,
    fx_min_pitch = state.fx_min_pitch,
    parse_ks_pm = state.parse_ks_pm,
    grid_div = tonumber(state.grid_div) or 16,
    detect_triplets = state.detect_triplets,
    smart_tab_fingering = state.smart_tab_fingering,
    compress_rests = state.compress_rests,
  }
  if extra then
    for k, v in pairs(extra) do o[k] = v end
  end
  return o
end

local function spawn_lilypond_job(ly_code, flags, prefix_name, extra)
  if not state.lilypond_exe then
    state.error_text = "LilyPond executable not found. " .. INSTALL_HINT
    return nil
  end
  state.job_seq = state.job_seq + 1
  local jid = state.job_seq
  local base = string.format("%s%s%s_%d", state.work_dir, SEP, prefix_name, jid)
  local ly_path = extra and extra.ly_dest or (base .. ".ly")
  local out_prefix = extra and extra.out_prefix or base
  local log_path = base .. ".log"
  local done_path = base .. ".done"
  local done_tmp = base .. ".done.tmp"
  local launcher_path = base .. (IS_WINDOWS and ".cmd" or ".sh")

  os.remove(done_path)
  os.remove(done_tmp)
  os.remove(log_path)

  if not write_all(ly_path, ly_code) then
    state.error_text = "Failed to write LilyPond file: " .. ly_path
    return nil
  end

  local launcher_body
  local exec_cmd
  if IS_WINDOWS then
    launcher_body = table.concat({
      "@echo off",
      "set GIO_USE_VFS=local",
      string.format('"%s" %s -o "%s" "%s" > "%s" 2>&1',
        state.lilypond_exe, flags, out_prefix, ly_path, log_path),
      string.format('echo %%ERRORLEVEL%% > "%s"', done_tmp),
      string.format('move /Y "%s" "%s" >nul 2>&1', done_tmp, done_path),
      "",
    }, "\r\n")
    exec_cmd = 'cmd.exe /D /C ""' .. launcher_path .. '""'
  else
    launcher_body = table.concat({
      "#!/bin/sh",
      "export GIO_USE_VFS=local",
      string.format("%s %s -o %s %s > %s 2>&1",
        sh_quote(state.lilypond_exe), flags, sh_quote(out_prefix), sh_quote(ly_path), sh_quote(log_path)),
      string.format("echo $? > %s && mv -f %s %s", sh_quote(done_tmp), sh_quote(done_tmp), sh_quote(done_path)),
      "",
    }, "\n")
    exec_cmd = "/bin/sh " .. sh_quote(launcher_path)
  end

  if not write_all(launcher_path, launcher_body) then
    state.error_text = "Failed to write launcher script: " .. launcher_path
    return nil
  end

  reaper.ExecProcess(exec_cmd, -2)

  return {
    id = jid,
    base = base,
    ly_path = ly_path,
    out_prefix = out_prefix,
    png_path = out_prefix .. ".png",
    pdf_path = out_prefix .. ".pdf",
    log_path = log_path,
    done_path = done_path,
    launcher_path = launcher_path,
    started_at = reaper.time_precise(),
    extra = extra or {},
  }
end

local function cleanup_job_temp(job, keep_outputs)
  if not job then return end
  os.remove(job.launcher_path)
  os.remove(job.done_path)
  os.remove(job.log_path)
  if not keep_outputs then
    os.remove(job.ly_path)
    os.remove(job.png_path)
  end
end

local function compute_project_key_map(measures)
  if state.key_sig ~= "auto" or not measures or #measures == 0 then return nil end
  local n_tr = reaper.CountTracks(0)
  local pitched_tracks = {}
  local hash_parts = {
    tostring(#measures),
    tostring(measures[1].index or 1),
    build_tempo_signature_hash(),
  }

  for i = 0, n_tr - 1 do
    local tr = reaper.GetTrack(0, i)
    local muted = reaper.GetMediaTrackInfo_Value and reaper.GetMediaTrackInfo_Value(tr, "B_MUTE") or 0
    if muted == 0 and track_has_midi_items(tr) and score_track_for_instrument(tr, "drums") < 20 then
      pitched_tracks[#pitched_tracks + 1] = tr
      local ok, _, th = pcall(reaper.MIDI_GetTrackHash, tr, true)
      hash_parts[#hash_parts + 1] = get_track_guid(tr) .. ":" .. (ok and tostring(th) or "")
    end
  end

  if #pitched_tracks == 0 then return nil end
  local key_hash = table.concat(hash_parts, "|")
  if state.cached_key_hash == key_hash and state.cached_key_map then
    return state.cached_key_map
  end

  local qn_min = measures[1].qn_start
  local qn_max = measures[#measures].qn_end
  local all_notes = {}

  for _, tr in ipairs(pitched_tracks) do
    local n_it = reaper.CountTrackMediaItems(tr)
    for ii = 0, n_it - 1 do
      local it = reaper.GetTrackMediaItem(tr, ii)
      if it and item_is_audible(tr, it) then
        local take = reaper.GetActiveTake(it)
        if take and reaper.TakeIsMIDI(take) then
          local pos_sec = reaper.GetMediaItemInfo_Value(it, "D_POSITION")
          local len_sec = reaper.GetMediaItemInfo_Value(it, "D_LENGTH")
          local item_start_qn = reaper.TimeMap2_timeToQN(0, pos_sec)
          local item_end_qn = reaper.TimeMap2_timeToQN(0, pos_sec + len_sec)
          if item_end_qn > qn_min and item_start_qn < qn_max then
            local _, note_cnt = reaper.MIDI_CountEvts(take)
            for ni = 0, (note_cnt or 0) - 1 do
              local ok, _, nmute, s_ppq, e_ppq, _, pitch, vel = reaper.MIDI_GetNote(take, ni)
              if ok and not nmute and vel and vel > 0 and pitch > 20 and pitch < 109 then
                local qn = reaper.MIDI_GetProjQNFromPPQPos(take, s_ppq)
                if qn >= qn_min - 1e-4 and qn < qn_max + 1e-4 then
                  local eqn = reaper.MIDI_GetProjQNFromPPQPos(take, e_ppq)
                  all_notes[#all_notes + 1] = {
                    qn = qn,
                    end_qn = math.max(qn + 0.0625, math.min(eqn, item_end_qn)),
                    pitch = pitch,
                  }
                end
              end
            end
          end
        end
      end
    end
  end

  local km = core.detect_key_map(measures, all_notes, "auto")
  state.cached_key_hash = key_hash
  state.cached_key_map = km
  return km
end

local function trigger_ui_compile(tracks)
  local measures, parts, total_notes = collect_project_data(tracks)
  local proj_key_map = compute_project_key_map(measures)
  local ly_code, geom = core.build_lilypond(measures, parts, build_core_opts({
    dpi = 170,
    key_map = proj_key_map,
  }))
  local flags = string.format("-dbackend=cairo --png -dresolution=%d", geom.dpi)
  local job = spawn_lilypond_job(ly_code, flags, "score", {
    geom = geom,
    note_count = total_notes,
    measure_count = #measures,
    part_count = #parts,
  })
  if job then
    if state.running_job then
      cleanup_job_temp(state.running_job, false)
    end
    state.running_job = job
    state.error_text = nil
    state.status_text = string.format("Engraving %d notes (%d bars)...", total_notes, #measures)
  end
end

local function resolve_export_dir()
  local saved = reaper.GetExtState(EXT_SECTION, "last_export_dir")
  if saved and saved ~= "" then return saved end
  if reaper.EnumProjects then
    local _, rpp_file = reaper.EnumProjects(-1)
    if rpp_file and rpp_file ~= "" then
      local dir = rpp_file:match("^(.*)[/\\][^/\\]+$")
      if dir and dir ~= "" then return dir end
    end
  end
  local proj_path = reaper.GetProjectPathEx and reaper.GetProjectPathEx(0)
    or (reaper.GetProjectPath and reaper.GetProjectPath() or "")
  if proj_path and proj_path ~= "" then return proj_path end
  return state.work_dir
end

local function prompt_save_path(spec, initial_dir, default_stem)
  local chosen = nil
  local dir_sep = initial_dir:find("/") and "/" or (initial_dir:find("\\") and "\\" or SEP)
  if reaper.JS_Dialog_BrowseForSaveFile then
    local retval, filename = reaper.JS_Dialog_BrowseForSaveFile(
      spec.dialog_title, initial_dir, default_stem .. spec.ext, spec.filter)
    if retval == 0 then return nil end
    if retval < 0 then
      state.error_text = "Failed to open file save dialog."
      return nil
    end
    chosen = filename
  elseif reaper.GetUserInputs then
    local default_full = initial_dir .. dir_sep .. default_stem .. spec.ext
    local ok, input = reaper.GetUserInputs(
      spec.dialog_title, 1, "Save path:,extrawidth=260,separator=\n", default_full)
    if not ok then return nil end
    chosen = input
  else
    return nil
  end

  if not chosen then return nil end
  chosen = chosen:match("^%s*(.-)%s*$")
  if chosen == "" then return nil end

  if not chosen:find("[/\\]") then
    chosen = initial_dir .. dir_sep .. chosen
  end

  local out_prefix = chosen
    :gsub("%.[pP][dD][fF]$", "")
    :gsub("%.[lL][yY]$", "")
    :gsub("%.[pP][nN][gG]$", "")
    :gsub("%.[mM][iI][dD][iI]?$", "")
  if out_prefix == "" then return nil end

  local parent_dir = out_prefix:match("^(.*)[/\\][^/\\]+$")
  if parent_dir and parent_dir ~= "" then
    ensure_dir(parent_dir)
    save_pref("last_export_dir", parent_dir)
  end
  return out_prefix
end

local function collect_project_markers()
  local markers = {}
  if not reaper.CountProjectMarkers or not reaper.EnumProjectMarkers then return markers end
  local total = reaper.CountProjectMarkers(0)
  for i = 0, (total or 0) - 1 do
    local retval, isrgn, pos, _, name = reaper.EnumProjectMarkers(i)
    if retval and retval > 0 and not isrgn and name and name ~= "" then
      markers[#markers + 1] = {
        qn = reaper.TimeMap2_timeToQN(0, pos),
        name = name,
      }
    end
  end
  return markers
end

local function trigger_export()
  local tracks = state.active_tracks
  if not tracks or #tracks == 0 then return end
  local spec = EXPORT_BY_ID[state.export_format] or EXPORT_BY_ID.pdf

  local proj_name = reaper.GetProjectName(0)
  proj_name = (proj_name and proj_name ~= "") and proj_name:gsub("%.[rR][pP][pP]$", "") or "Untitled"
  local tr_label = (#tracks == 1) and get_track_name(tracks[1]) or (state.instrument .. "_" .. #tracks .. "_parts")
  local stem = sanitize_filename(proj_name .. "_" .. tr_label)
  local initial_dir = resolve_export_dir()

  local out_prefix = prompt_save_path(spec, initial_dir, stem)
  if not out_prefix then return end

  local measures, parts = collect_project_data(tracks)
  local proj_key_map = compute_project_key_map(measures)
  local target_path = out_prefix .. spec.ext

  if spec.is_midi then
    local midi_bytes = core.build_midi(measures, parts, build_core_opts({
      title = proj_name,
      key_map = proj_key_map,
      markers = collect_project_markers(),
    }))
    if write_all(target_path, midi_bytes) then
      state.error_text = nil
      state.export_status = "Saved: " .. target_path
    else
      state.error_text = "Failed to write MIDI file: " .. target_path
    end
    return
  end

  local part_names = {}
  for _, p in ipairs(parts) do part_names[#part_names + 1] = p.name end

  local ly_code = core.build_lilypond(measures, parts, build_core_opts({
    for_pdf_export = spec.for_pdf,
    emit_sync = false,
    show_header = true,
    dpi = 220,
    title = proj_name,
    subtitle = table.concat(part_names, ", "),
    key_map = proj_key_map,
  }))

  if not spec.compile_flags then
    if write_all(target_path, ly_code) then
      state.error_text = nil
      state.export_status = "Saved: " .. target_path
    else
      state.error_text = "Failed to write LilyPond file: " .. target_path
    end
    return
  end

  local ly_dest = spec.keep_ly and (out_prefix .. ".ly") or nil
  os.remove(target_path)
  local job = spawn_lilypond_job(ly_code, spec.compile_flags, "export", {
    ly_dest = ly_dest,
    out_prefix = out_prefix,
    target_path = target_path,
    spec = spec,
  })
  if job then
    if state.export_job then
      cleanup_job_temp(state.export_job, true)
      if state.export_job.extra.spec and not state.export_job.extra.spec.keep_ly then
        os.remove(state.export_job.ly_path)
      end
    end
    state.export_job = job
    state.error_text = nil
    state.export_status = "Exporting " .. spec.label .. "..."
  end
end

local function extract_lilypond_error(log_text, exit_code, png_missing)
  if log_text and log_text ~= "" then
    local err = log_text:match("([^\r\n]*error:[^\r\n]*)")
      or log_text:match("([^\r\n]*In procedure[^\r\n]*)")
      or log_text:match("([^\r\n]*ERROR:[^\r\n]*)")
      or log_text:match("([^\r\n]*fatal[^\r\n]*)")
    if err and err ~= "" then
      return err:match("^%s*(.-)%s*$")
    end
  end
  if png_missing and exit_code == 0 then
    return "LilyPond exited 0 but no PNG output was written (see last_failed.log)."
  end
  return string.format("LilyPond failed (exit %s; see last_failed.log).", tostring(exit_code))
end

local function save_failed_diagnostics(job, log_text)
  local ly_src = read_all(job.ly_path)
  if ly_src then write_all(state.work_dir .. SEP .. "last_failed.ly", ly_src) end
  if log_text then write_all(state.work_dir .. SEP .. "last_failed.log", log_text) end
end

local PAGE_GAP_PX = 8

local function collect_job_png_paths(job)
  if file_exists(job.png_path) then
    return { job.png_path }
  end
  local paths = {}
  local p = 1
  while p <= 200 do
    local cand = string.format("%s-page%d.png", job.out_prefix, p)
    if not file_exists(cand) then break end
    paths[#paths + 1] = cand
    p = p + 1
  end
  return paths
end

local function poll_jobs()
  local job = state.running_job
  if job and file_exists(job.done_path) then
    local done_str = read_all(job.done_path)
    local exit_code = done_str and tonumber(done_str:match("%-?%d+")) or nil
    if exit_code == nil then
      if (reaper.time_precise() - (job.done_seen_at or reaper.time_precise())) < 1.0 then
        job.done_seen_at = job.done_seen_at or reaper.time_precise()
        return
      end
      exit_code = 1
    end
    local log_text = read_all(job.log_path) or ""
    local elapsed = reaper.time_precise() - job.started_at
    local png_paths = (exit_code == 0) and collect_job_png_paths(job) or {}

    if exit_code == 0 and #png_paths > 0 then
      local loaded = {}
      local page_heights = {}
      local max_w, total_h = 0, 0
      local load_ok = true
      for idx_p, ppath in ipairs(png_paths) do
        local img = ImGui.CreateImage(ppath, ImGui.ImageFlags_NoErrors)
        if not img then
          load_ok = false
          break
        end
        ImGui.Attach(state.ctx, img)
        local pw, ph = ImGui.Image_GetSize(img)
        loaded[idx_p] = { img = img, w = pw, h = ph }
        page_heights[idx_p] = ph
        if pw > max_w then max_w = pw end
        total_h = total_h + ph + ((idx_p > 1) and PAGE_GAP_PX or 0)
      end

      if load_ok and #loaded > 0 then
        for _, old_p in ipairs(state.score_pages) do
          if old_p.img then pcall(ImGui.Detach, state.ctx, old_p.img) end
        end
        state.score_pages = loaded
        state.score_w = max_w
        state.score_h = total_h
        state.sync_map = core.parse_sync_log(log_text, job.extra.geom, page_heights, PAGE_GAP_PX)
        state.note_count = job.extra.note_count or 0
        state.measure_count = job.extra.measure_count or 0
        local p_cnt = job.extra.part_count or 1
        local p_tag = (p_cnt > 1) and string.format("%d parts | ", p_cnt) or ""
        local pg_tag = (#loaded > 1) and string.format("%d pages | ", #loaded) or ""
        state.status_text = string.format("%s | %s%s%d bars, %d notes | %.2fs",
          state.active_tracks_label, p_tag, pg_tag, state.measure_count, state.note_count, elapsed)
        state.error_text = nil
      else
        for _, lp in ipairs(loaded) do
          if lp.img then pcall(ImGui.Detach, state.ctx, lp.img) end
        end
        save_failed_diagnostics(job, log_text)
        state.error_text = "Failed to load rendered PNG into GPU texture (check last_failed.log)."
      end
    else
      save_failed_diagnostics(job, log_text)
      state.error_text = extract_lilypond_error(log_text, exit_code, #png_paths == 0)
    end

    for _, ppath in ipairs(png_paths) do os.remove(ppath) end
    cleanup_job_temp(job, false)
    state.running_job = nil
  end

  local ej = state.export_job
  if ej and file_exists(ej.done_path) then
    local done_str = read_all(ej.done_path)
    local exit_code = done_str and tonumber(done_str:match("%-?%d+")) or nil
    if exit_code == nil then
      if (reaper.time_precise() - (ej.done_seen_at or reaper.time_precise())) < 1.0 then
        ej.done_seen_at = ej.done_seen_at or reaper.time_precise()
        return
      end
      exit_code = 1
    end
    local spec = ej.extra.spec
    local target_path = ej.extra.target_path or ej.pdf_path
    if exit_code == 0 and file_exists(target_path) then
      local suffix = (spec and spec.keep_ly and spec.compile_flags) and " (+ .ly)" or ""
      state.export_status = "Saved: " .. target_path .. suffix
      if spec and spec.open_after and reaper.CF_ShellExecute then
        reaper.CF_ShellExecute(target_path)
      end
    else
      local log_text = read_all(ej.log_path) or ""
      save_failed_diagnostics(ej, log_text)
      state.export_status = (spec and spec.label or "Score") .. " export failed."
      state.error_text = extract_lilypond_error(log_text, exit_code, not file_exists(target_path))
    end
    cleanup_job_temp(ej, true)
    if spec and not spec.keep_ly then
      os.remove(ej.ly_path)
    end
    state.export_job = nil
  end
end

local function draw_combo(label, width, cur_id, options, on_change)
  local cur_label = cur_id
  for _, o in ipairs(options) do
    if o.id == cur_id then cur_label = o.label; break end
  end
  ImGui.SetNextItemWidth(state.ctx, width)
  if ImGui.BeginCombo(state.ctx, label, cur_label) then
    for _, o in ipairs(options) do
      local is_sel = (o.id == cur_id)
      if ImGui.Selectable(state.ctx, o.label, is_sel) and o.id ~= cur_id then
        on_change(o.id)
      end
      if is_sel then ImGui.SetItemDefaultFocus(state.ctx) end
    end
    ImGui.EndCombo(state.ctx)
  end
end

local function next_staff_mode(cur)
  for idx, id in ipairs(STAFF_MODE_CYCLE) do
    if id == cur then
      return STAFF_MODE_CYCLE[(idx % #STAFF_MODE_CYCLE) + 1]
    end
  end
  return "auto"
end

local function next_part_role(cur)
  local roles = core.PART_ROLES
  for idx, r in ipairs(roles) do
    if r.id == cur then
      return roles[(idx % #roles) + 1].id
    end
  end
  return "preset"
end

local function part_role_label(id)
  for _, r in ipairs(core.PART_ROLES) do
    if r.id == id then return r.label end
  end
  return "Preset"
end

local function draw_track_selector()
  local ctx = state.ctx
  local inst = state.instrument

  if is_multi_track_active() then
    local sel_cnt = 0
    for _ in pairs(state.multi_tracks) do sel_cnt = sel_cnt + 1 end
    local preview
    if sel_cnt > 0 then
      preview = string.format("Parts (%d): %s", sel_cnt, state.active_tracks_label)
    elseif #state.active_tracks > 0 then
      preview = "[Auto] " .. state.active_tracks_label
    else
      preview = "(No MIDI Track)"
    end

    ImGui.SetNextItemWidth(ctx, 210)
    if ImGui.BeginCombo(ctx, "##tracks_multi", preview) then
      if ImGui.Button(ctx, "Auto Matching") then
        state.multi_tracks = {}
        local n_tr = reaper.CountTracks(0)
        for i = 0, n_tr - 1 do
          local tr = reaper.GetTrack(0, i)
          if score_track_for_instrument(tr, inst) >= 20 then
            state.multi_tracks[get_track_guid(tr)] = true
          end
        end
        state.force_rebuild = true
      end
      ImGui.SameLine(ctx)
      if ImGui.Button(ctx, "Clear (Auto 1)") then
        state.multi_tracks = {}
        state.force_rebuild = true
      end
      ImGui.Separator(ctx)

      local n_tr = reaper.CountTracks(0)
      for i = 0, n_tr - 1 do
        local tr = reaper.GetTrack(0, i)
        local g = get_track_guid(tr)
        local is_on = state.multi_tracks[g] == true
        local lbl = string.format("%d: %s##mt_%d", i + 1, get_track_name(tr), i)
        local chg, new_v = ImGui.Checkbox(ctx, lbl, is_on)
        if chg then
          if new_v then state.multi_tracks[g] = true else state.multi_tracks[g] = nil end
          state.force_rebuild = true
        end
        if new_v or is_on then
          if state.custom_multi_track then
            ImGui.SameLine(ctx)
            local cur_r = state.part_roles[g] or "preset"
            if ImGui.SmallButton(ctx, part_role_label(cur_r) .. "##pr_" .. i) then
              state.part_roles[g] = next_part_role(cur_r)
              state.force_rebuild = true
            end
          elseif inst == "keyboards" then
            ImGui.SameLine(ctx)
            local cur_m = state.part_staff_modes[g] or "auto"
            if ImGui.SmallButton(ctx, (STAFF_MODE_LABEL[cur_m] or "Auto") .. "##sm_" .. i) then
              state.part_staff_modes[g] = next_staff_mode(cur_m)
              state.force_rebuild = true
            end
          end
        end
      end
      ImGui.EndCombo(ctx)
    end
  else
    local active_tr = state.active_tracks[1]
    local tr_preview = active_tr
      and ((state.pinned_track and "[Pinned] " or "[Auto] ") .. state.active_tracks_label)
      or "(No MIDI Track)"

    ImGui.SetNextItemWidth(ctx, 180)
    if ImGui.BeginCombo(ctx, "##track", tr_preview) then
      if ImGui.Selectable(ctx, "Auto (Active MIDI Editor / Matching Track)", state.pinned_track == nil) then
        state.pinned_track = nil
        state.force_rebuild = true
      end
      ImGui.Separator(ctx)
      local n_tr = reaper.CountTracks(0)
      for i = 0, n_tr - 1 do
        local tr = reaper.GetTrack(0, i)
        local nm = string.format("%d: %s", i + 1, get_track_name(tr))
        local is_sel = (state.pinned_track == tr)
        if ImGui.Selectable(ctx, nm, is_sel) then
          state.pinned_track = tr
          state.force_rebuild = true
        end
      end
      ImGui.EndCombo(ctx)
    end
  end
end

local function apply_profile_defaults(prof_id)
  local cfg = core.resolve_articulation_config({ art_profile = prof_id }, nil, prof_id == "ample_bass")
  state.low_vel_mode = cfg.low_vel_mode
  state.pm_vel_max = cfg.pm_vel_max
  state.dead_vel_max = cfg.dead_vel_max
  state.accent_vel_min = cfg.accent_vel_min
  state.filter_keyswitches = cfg.filter_keyswitches
  state.ks_max_pitch = cfg.ks_max_pitch
  state.fx_min_pitch = cfg.fx_min_pitch
  state.parse_ks_pm = cfg.parse_ks_pm
  save_pref("low_vel_mode", state.low_vel_mode)
  save_pref("pm_vel_max", state.pm_vel_max)
  save_pref("dead_vel_max", state.dead_vel_max)
  save_pref("accent_vel_min", state.accent_vel_min)
  save_pref("filter_keyswitches", state.filter_keyswitches and "1" or "0")
  save_pref("ks_max_pitch", state.ks_max_pitch)
  save_pref("fx_min_pitch", state.fx_min_pitch)
  save_pref("parse_ks_pm", state.parse_ks_pm and "1" or "0")
end

local function promote_to_custom_profile()
  if state.art_profile ~= "custom" then
    state.art_profile = "custom"
    save_pref("art_profile", "custom")
  end
end

local function draw_settings_popup()
  local ctx = state.ctx
  if not ImGui.BeginPopup(ctx, "##settings_popup") then return end

  ImGui.Text(ctx, "Guitar / Bass VST Articulation & Keyswitches")
  ImGui.Separator(ctx)

  ImGui.Text(ctx, "VST Profile")
  ImGui.SameLine(ctx, 175)
  draw_combo("##art_profile", 240, state.art_profile, core.ARTICULATION_PROFILES, function(v)
    state.art_profile = v
    save_pref("art_profile", v)
    if v ~= "custom" and v ~= "auto" then
      apply_profile_defaults(v)
    end
    state.force_rebuild = true
  end)

  if state.art_profile == "auto" then
    ImGui.TextDisabled(ctx, "Auto detects Ample Metal Eclipse, Hellrazer, and Ray5 from track FX.")
  elseif state.art_profile == "ample_metal_guitar" then
    ImGui.TextDisabled(ctx, "AME / AMH: Vel 1-63 = P.M., D0 = P.M., ignores keyswitches <= B0 (23) & FX >= C7 (96).")
  elseif state.art_profile == "ample_bass" then
    ImGui.TextDisabled(ctx, "Ray5 / Ample Bass: Vel 1-63 = P.M., D0 = P.M., ignores keyswitches <= G#0 (20), keeps A0/B0.")
  elseif state.art_profile == "standard" then
    ImGui.TextDisabled(ctx, "Standard MIDI: All notes rendered as normal; no keyswitch filtering.")
  else
    ImGui.TextDisabled(ctx, "Custom: Uses the thresholds and filters configured below.")
  end

  ImGui.Spacing(ctx)
  ImGui.Text(ctx, "Low-Velocity Articulation")
  ImGui.SameLine(ctx, 175)
  draw_combo("##low_vel_mode", 240, state.low_vel_mode, core.LOW_VEL_MODES, function(v)
    promote_to_custom_profile()
    state.low_vel_mode = v
    save_pref("low_vel_mode", v)
    state.force_rebuild = true
  end)

  ImGui.Text(ctx, "Low-Vel / P.M. Max Velocity")
  ImGui.SameLine(ctx, 175)
  ImGui.SetNextItemWidth(ctx, 240)
  local chg_pm, new_pm = ImGui.SliderInt(ctx, "##pm_vel_max", state.pm_vel_max, 1, 90)
  if chg_pm then
    promote_to_custom_profile()
    state.pm_vel_max = new_pm
    save_pref("pm_vel_max", new_pm)
    state.force_rebuild = true
  end

  ImGui.Text(ctx, "Dead Note Max Vel (0 = Off)")
  ImGui.SameLine(ctx, 175)
  ImGui.SetNextItemWidth(ctx, 240)
  local chg_dn, new_dn = ImGui.SliderInt(ctx, "##dead_vel_max", state.dead_vel_max, 0, 63)
  if chg_dn then
    promote_to_custom_profile()
    state.dead_vel_max = new_dn
    save_pref("dead_vel_max", new_dn)
    state.force_rebuild = true
  end

  ImGui.Text(ctx, "Accent Min Vel (128 = Off)")
  ImGui.SameLine(ctx, 175)
  ImGui.SetNextItemWidth(ctx, 240)
  local chg_ac, new_ac = ImGui.SliderInt(ctx, "##accent_vel_min", state.accent_vel_min, 90, 128)
  if chg_ac then
    promote_to_custom_profile()
    state.accent_vel_min = new_ac
    save_pref("accent_vel_min", new_ac)
    state.force_rebuild = true
  end

  local chg_fks, new_fks = ImGui.Checkbox(ctx, "Ignore non-playable keyswitch & FX notes", state.filter_keyswitches)
  if chg_fks then
    promote_to_custom_profile()
    state.filter_keyswitches = new_fks
    save_pref("filter_keyswitches", new_fks and "1" or "0")
    state.force_rebuild = true
  end

  if state.filter_keyswitches then
    ImGui.Text(ctx, "Ignore Notes <=")
    ImGui.SameLine(ctx, 175)
    ImGui.SetNextItemWidth(ctx, 240)
    local chg_ks, new_ks = ImGui.SliderInt(ctx, "##ks_max", state.ks_max_pitch, 0, 36, core.midi_to_note_label(state.ks_max_pitch))
    if chg_ks then
      promote_to_custom_profile()
      state.ks_max_pitch = new_ks
      save_pref("ks_max_pitch", new_ks)
      state.force_rebuild = true
    end

    ImGui.Text(ctx, "Ignore High FX >=")
    ImGui.SameLine(ctx, 175)
    ImGui.SetNextItemWidth(ctx, 240)
    local chg_fx, new_fx = ImGui.SliderInt(ctx, "##fx_min", state.fx_min_pitch, 84, 127, core.midi_to_note_label(state.fx_min_pitch))
    if chg_fx then
      promote_to_custom_profile()
      state.fx_min_pitch = new_fx
      save_pref("fx_min_pitch", new_fx)
      state.force_rebuild = true
    end

    local chg_kpm, new_kpm = ImGui.Checkbox(ctx, "Track C0 (Sustain) / D0 (Palm Mute) keyswitches", state.parse_ks_pm)
    if chg_kpm then
      promote_to_custom_profile()
      state.parse_ks_pm = new_kpm
      save_pref("parse_ks_pm", new_kpm and "1" or "0")
      state.force_rebuild = true
    end
  end

  ImGui.Spacing(ctx)
  ImGui.Text(ctx, "Engraving & Quantization")
  ImGui.Separator(ctx)

  ImGui.Text(ctx, "Quantization Grid")
  ImGui.SameLine(ctx, 175)
  draw_combo("##grid_div", 140, state.grid_div, core.GRID_OPTIONS, function(v)
    state.grid_div = v
    save_pref("grid_div", v)
    state.force_rebuild = true
  end)

  local chg_dt, new_dt = ImGui.Checkbox(ctx, "Detect triplets (\\tuplet 3/2 per beat)", state.detect_triplets)
  if chg_dt then
    state.detect_triplets = new_dt
    save_pref("detect_triplets", new_dt and "1" or "0")
    state.force_rebuild = true
  end

  local chg_st, new_st = ImGui.Checkbox(ctx, "Smart ergonomic tab fingering (Viterbi optimizer)", state.smart_tab_fingering)
  if chg_st then
    state.smart_tab_fingering = new_st
    save_pref("smart_tab_fingering", new_st and "1" or "0")
    state.force_rebuild = true
  end

  local chg_cr, new_cr = ImGui.Checkbox(ctx, "Compress empty measures (multi-bar rests)", state.compress_rests)
  if chg_cr then
    state.compress_rests = new_cr
    save_pref("compress_rests", new_cr and "1" or "0")
    state.force_rebuild = true
  end

  ImGui.Spacing(ctx)
  if ImGui.Button(ctx, "Close") then
    ImGui.CloseCurrentPopup(ctx)
  end

  ImGui.EndPopup(ctx)
end

local function draw_toolbar()
  local ctx = state.ctx

  draw_combo("##instrument", 108, state.instrument, core.INSTRUMENT_PRESETS, function(v)
    state.instrument = v
    state.pinned_track = nil
    save_pref("instrument", v)
    state.force_rebuild = true
  end)

  ImGui.SameLine(ctx)
  draw_track_selector()

  ImGui.SameLine(ctx)
  local chg_mt, new_mt = ImGui.Checkbox(ctx, "Custom Multi", state.custom_multi_track)
  if chg_mt then
    state.custom_multi_track = new_mt
    save_pref("custom_multi_track", new_mt and "1" or "0")
    state.force_rebuild = true
  end

  ImGui.SameLine(ctx)
  draw_combo("##scope", 118, state.scope, SCOPE_OPTIONS, function(v)
    state.scope = v; save_pref("scope", v); state.force_rebuild = true
  end)

  local inst = state.instrument
  if inst == "drums" then
    ImGui.SameLine(ctx)
    draw_combo("##map", 136, state.map_id, core.DRUM_MAP_LIST, function(v)
      state.map_id = v; save_pref("map_id", v); state.force_rebuild = true
    end)
    ImGui.SameLine(ctx)
    draw_combo("##drum_style", 118, state.drum_style, DRUM_STYLE_OPTIONS, function(v)
      state.drum_style = v; save_pref("drum_style", v); state.force_rebuild = true
    end)
    ImGui.SameLine(ctx)
    draw_combo("##voices", 122, state.voice_mode, DRUM_VOICE_OPTIONS, function(v)
      state.voice_mode = v; save_pref("voice_mode", v); state.force_rebuild = true
    end)
  elseif inst == "guitar" then
    ImGui.SameLine(ctx)
    draw_combo("##gtr_view", 104, state.guitar_view, core.GUITAR_VIEWS, function(v)
      state.guitar_view = v; save_pref("guitar_view", v); state.force_rebuild = true
    end)
    ImGui.SameLine(ctx)
    draw_combo("##gtr_tuning", 142, state.guitar_tuning, core.GUITAR_TUNINGS, function(v)
      state.guitar_tuning = v; save_pref("guitar_tuning", v); state.force_rebuild = true
    end)
    ImGui.SameLine(ctx)
    draw_combo("##capo", 86, state.capo, core.CAPO_OPTIONS, function(v)
      state.capo = v; save_pref("capo", v); state.force_rebuild = true
    end)
    ImGui.SameLine(ctx)
    draw_combo("##gtr_chords", 138, state.guitar_chords, core.CHORD_MODES_GUITAR, function(v)
      state.guitar_chords = v; save_pref("guitar_chords", v); state.force_rebuild = true
    end)
    ImGui.SameLine(ctx)
    draw_combo("##key_sig", 86, state.key_sig, core.KEY_SIGNATURES, function(v)
      state.key_sig = v; save_pref("key_sig", v); state.force_rebuild = true
    end)
  elseif inst == "bass" then
    ImGui.SameLine(ctx)
    draw_combo("##bass_view", 104, state.bass_view, core.BASS_VIEWS, function(v)
      state.bass_view = v; save_pref("bass_view", v); state.force_rebuild = true
    end)
    ImGui.SameLine(ctx)
    draw_combo("##bass_tuning", 162, state.bass_tuning, core.BASS_TUNINGS, function(v)
      state.bass_tuning = v; save_pref("bass_tuning", v); state.force_rebuild = true
    end)
    ImGui.SameLine(ctx)
    draw_combo("##bass_chords", 110, state.bass_chords, core.CHORD_MODES_BASIC, function(v)
      state.bass_chords = v; save_pref("bass_chords", v); state.force_rebuild = true
    end)
    ImGui.SameLine(ctx)
    draw_combo("##key_sig", 86, state.key_sig, core.KEY_SIGNATURES, function(v)
      state.key_sig = v; save_pref("key_sig", v); state.force_rebuild = true
    end)
  elseif inst == "keyboards" then
    ImGui.SameLine(ctx)
    draw_combo("##kb_layout", 138, state.kb_layout, core.KB_LAYOUTS, function(v)
      state.kb_layout = v; save_pref("kb_layout", v); state.force_rebuild = true
    end)
    ImGui.SameLine(ctx)
    draw_combo("##split", 90, state.split_pitch, core.SPLIT_OPTIONS, function(v)
      state.split_pitch = v; save_pref("split_pitch", v); state.force_rebuild = true
    end)
    ImGui.SameLine(ctx)
    draw_combo("##kb_chords", 110, state.kb_chords, core.CHORD_MODES_BASIC, function(v)
      state.kb_chords = v; save_pref("kb_chords", v); state.force_rebuild = true
    end)
    ImGui.SameLine(ctx)
    draw_combo("##key_sig", 86, state.key_sig, core.KEY_SIGNATURES, function(v)
      state.key_sig = v; save_pref("key_sig", v); state.force_rebuild = true
    end)
  elseif inst == "vocals" then
    ImGui.SameLine(ctx)
    draw_combo("##vocal_clef", 132, state.vocal_clef, core.VOCAL_CLEFS, function(v)
      state.vocal_clef = v; save_pref("vocal_clef", v); state.force_rebuild = true
    end)
    ImGui.SameLine(ctx)
    draw_combo("##vocal_chords", 110, state.vocal_chords, core.CHORD_MODES_BASIC, function(v)
      state.vocal_chords = v; save_pref("vocal_chords", v); state.force_rebuild = true
    end)
    ImGui.SameLine(ctx)
    draw_combo("##key_sig", 86, state.key_sig, core.KEY_SIGNATURES, function(v)
      state.key_sig = v; save_pref("key_sig", v); state.force_rebuild = true
    end)
  end

  draw_combo("##view", 132, state.layout_mode, VIEW_OPTIONS, function(v)
    state.layout_mode = v; save_pref("layout_mode", v); state.force_rebuild = true
  end)

  ImGui.SameLine(ctx)
  if ImGui.Button(ctx, "-") then
    state.zoom = math.max(0.4, math.floor((state.zoom - 0.1) * 20 + 0.5) / 20)
    save_pref("zoom", state.zoom)
  end
  ImGui.SameLine(ctx, 0, 3)
  if ImGui.Button(ctx, string.format("%d%%", math.floor(state.zoom * 100 + 0.5))) then
    state.zoom = 1.0
    save_pref("zoom", state.zoom)
  end
  ImGui.SameLine(ctx, 0, 3)
  if ImGui.Button(ctx, "+") then
    state.zoom = math.min(2.5, math.floor((state.zoom + 0.1) * 20 + 0.5) / 20)
    save_pref("zoom", state.zoom)
  end

  ImGui.SameLine(ctx)
  local chg_f, new_f = ImGui.Checkbox(ctx, "Follow", state.follow_playhead)
  if chg_f then
    state.follow_playhead = new_f
    state.manual_scroll_pause_until = 0
    save_pref("follow_playhead", new_f and "1" or "0")
  end

  ImGui.SameLine(ctx)
  local chg_d, new_d = ImGui.Checkbox(ctx, "Dim", state.dim_sheet)
  if chg_d then
    state.dim_sheet = new_d
    save_pref("dim_sheet", new_d and "1" or "0")
  end

  ImGui.SameLine(ctx)
  if ImGui.Button(ctx, "Settings...") then
    ImGui.OpenPopup(ctx, "##settings_popup")
  end
  draw_settings_popup()

  ImGui.SameLine(ctx)
  draw_combo("##export_fmt", 118, state.export_format, EXPORT_OPTIONS, function(v)
    state.export_format = v; save_pref("export_format", v)
  end)
  ImGui.SameLine(ctx, 0, 4)
  if ImGui.Button(ctx, "Save...") then
    trigger_export()
  end

  ImGui.TextDisabled(ctx, state.running_job and ("Compiling... " .. state.status_text) or state.status_text)
  if state.export_status then
    ImGui.SameLine(ctx, 0, 14)
    ImGui.TextColored(ctx, 0x34D399FF, state.export_status)
  end
  if state.error_text then
    ImGui.TextColored(ctx, 0xF87171FF, state.error_text)
  end
end

local function draw_score_viewport()
  local ctx = state.ctx
  local bg_frame = state.dim_sheet and 0x18191DFF or 0xE5E2DCFF
  ImGui.PushStyleColor(ctx, ImGui.Col_ChildBg, bg_frame)

  local child_win_flags = (state.layout_mode == "ribbon") and ImGui.WindowFlags_HorizontalScrollbar or ImGui.WindowFlags_None
  local visible = ImGui.BeginChild(ctx, "##score_viewport", 0, 0, ImGui.ChildFlags_Borders, child_win_flags)
  if visible then
    if ImGui.IsWindowHovered(ctx, ImGui.HoveredFlags_ChildWindows) then
      local wheel_v = ImGui.GetMouseWheel(ctx)
      if wheel_v ~= 0 then
        local zoom_mod = ImGui.IsKeyDown(ctx, ImGui.Mod_Ctrl)
          or (ImGui.Mod_Super ~= nil and ImGui.IsKeyDown(ctx, ImGui.Mod_Super))
        if zoom_mod then
          state.zoom = math.min(2.5, math.max(0.4, state.zoom + wheel_v * 0.08))
          save_pref("zoom", state.zoom)
        else
          state.manual_scroll_pause_until = reaper.time_precise() + 2.5
        end
      end
    end

    if state.score_pages and #state.score_pages > 0 and state.score_w > 0 and state.score_h > 0 then
      local avail_w, avail_h = ImGui.GetContentRegionAvail(ctx)
      local draw_w = state.score_w * state.zoom

      local pad_x = math.max(10.0, (avail_w - draw_w) * 0.5)
      if state.layout_mode == "ribbon" then pad_x = 12.0 end
      local cur_sx, cur_sy = ImGui.GetCursorPos(ctx)
      local base_x = cur_sx + pad_x
      local base_y = cur_sy + 10.0
      ImGui.SetCursorPos(ctx, base_x, base_y)

      local img_screen_x, img_screen_y = ImGui.GetCursorScreenPos(ctx)
      local tint = state.dim_sheet and 0xD2CEC4FF or 0xFFFFFFFF
      local y_acc = 0.0

      for idx_p, pg in ipairs(state.score_pages) do
        local pw = pg.w * state.zoom
        local ph = pg.h * state.zoom
        ImGui.SetCursorPos(ctx, base_x, base_y + y_acc)
        ImGui.ImageWithBg(ctx, pg.img, pw, ph, 0.0, 0.0, 1.0, 1.0, 0xFFFFFFFF, tint)

        if ImGui.IsItemHovered(ctx) and ImGui.IsMouseClicked(ctx, 0) and state.sync_map then
          local mx, my = ImGui.GetMousePos(ctx)
          local px = (mx - img_screen_x) / state.zoom
          local py = (my - img_screen_y) / state.zoom
          local target_qn = core.pixel_to_qn(state.sync_map, px, py)
          if target_qn then
            local target_sec = reaper.TimeMap2_QNToTime(0, target_qn)
            reaper.SetEditCurPos(target_sec, true, true)
            state.manual_scroll_pause_until = 0
          end
        end

        y_acc = y_acc + ph + PAGE_GAP_PX * state.zoom
      end

      if state.sync_map then
        local play_state = reaper.GetPlayState()
        local is_playing = (play_state & 1) ~= 0
        local cur_sec = is_playing and reaper.GetPlayPosition() or reaper.GetCursorPosition()
        local cur_qn = reaper.TimeMap2_timeToQN(0, cur_sec)
        local pos = core.qn_to_pixel(state.sync_map, cur_qn)

        if pos then
          local dl = ImGui.GetWindowDrawList(ctx)
          local x = img_screen_x + pos.x_px * state.zoom
          local y_top = img_screen_y + pos.y_top_px * state.zoom
          local y_bot = img_screen_y + pos.y_bot_px * state.zoom

          ImGui.DrawList_AddRectFilled(dl,
            img_screen_x, y_top - 4,
            img_screen_x + draw_w, y_bot + 4,
            0x3B82F61A)

          local line_col = is_playing and 0xEF4444EE or 0x2563EBDD
          ImGui.DrawList_AddLine(dl, x, y_top - 6, x, y_bot + 6, line_col, 2.5)
          ImGui.DrawList_AddTriangleFilled(dl,
            x - 5, y_top - 8,
            x + 5, y_top - 8,
            x, y_top - 1,
            line_col)

          local now = reaper.time_precise()
          if is_playing and state.follow_playhead and now >= state.manual_scroll_pause_until then
            if state.layout_mode == "ribbon" then
              local cur_scroll_x = ImGui.GetScrollX(ctx)
              local target_x = math.max(0.0, (pad_x + pos.x_px * state.zoom) - avail_w * 0.35)
              local max_sx = ImGui.GetScrollMaxX(ctx)
              target_x = math.min(target_x, max_sx)
              local next_sx = cur_scroll_x + (target_x - cur_scroll_x) * 0.18
              ImGui.SetScrollX(ctx, next_sx)
            else
              local sys_mid_local = 10.0 + ((pos.y_top_px + pos.y_bot_px) * 0.5) * state.zoom
              local cur_scroll_y = ImGui.GetScrollY(ctx)
              local max_sy = ImGui.GetScrollMaxY(ctx)
              local target_y = math.min(max_sy, math.max(0.0, sys_mid_local - avail_h * 0.40))
              if math.abs(target_y - cur_scroll_y) > 1.5 then
                local alpha = (state.last_followed_sid ~= pos.sid) and 0.16 or 0.08
                ImGui.SetScrollY(ctx, cur_scroll_y + (target_y - cur_scroll_y) * alpha)
              end
              state.last_followed_sid = pos.sid
            end
          end
        end
      end

      ImGui.Dummy(ctx, 0, 12)
    else
      ImGui.Spacing(ctx)
      ImGui.TextDisabled(ctx, state.lilypond_exe
        and "Waiting for initial LilyPond score render..."
        or ("LilyPond 2.24+ not detected. " .. INSTALL_HINT))
    end
  end
  ImGui.EndChild(ctx)
  ImGui.PopStyleColor(ctx)
end

local function update_reactive_tracking()
  local now = reaper.time_precise()
  local tracks = resolve_target_tracks()
  state.active_tracks = tracks

  local names = {}
  for _, tr in ipairs(tracks) do names[#names + 1] = get_track_name(tr) end
  state.active_tracks_label = (#names > 0) and table.concat(names, ", ") or ""

  local h = compute_state_hash(tracks)
  if state.force_rebuild or h ~= state.last_state_hash then
    state.last_state_hash = h
    state.dirty_since = state.force_rebuild and (now - 1.0) or now
    state.force_rebuild = false
  end

  if state.dirty_since and not state.running_job and (now - state.dirty_since) >= 0.25 then
    state.dirty_since = nil
    if #tracks > 0 then
      trigger_ui_compile(tracks)
    else
      state.status_text = "Select or create a MIDI track."
    end
  end

  poll_jobs()
end

local function loop()
  update_reactive_tracking()

  ImGui.SetNextWindowSize(state.ctx, 1280, 760, ImGui.Cond_FirstUseEver)
  local visible, open = ImGui.Begin(state.ctx, APP_TITLE, true)
  if visible then
    draw_toolbar()
    draw_score_viewport()
    ImGui.End(state.ctx)
  end

  if open then
    reaper.defer(loop)
  elseif state.running_job then
    cleanup_job_temp(state.running_job, false)
  end
end

if script_path ~= "" and reaper.AddRemoveReaScript then
  pcall(reaper.AddRemoveReaScript, true, 0, script_path, true)
end

state.ctx = ImGui.CreateContext(APP_TITLE, ImGui.ConfigFlags_DockingEnable)
reaper.defer(loop)
