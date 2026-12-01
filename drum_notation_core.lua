local M = {}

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
local HIT_DURS = { 16, 12, 8, 6, 4, 3, 2, 1 }
local SUB_REST_DURS = { 8, 4, 2, 1 }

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

local function emit_rest_span(tokens, a, b, beats, num, denom)
  if a >= b then return end
  if denom == 4 and num == 4 then
    if a == 0 and b == 32 then tokens[#tokens + 1] = "r1"; return end
    if a == 0 and b == 16 then tokens[#tokens + 1] = "r2"; return end
    if a == 16 and b == 32 then tokens[#tokens + 1] = "r2"; return end
    if a == 8 and b == 32 then
      tokens[#tokens + 1] = "r4"
      tokens[#tokens + 1] = "r2"
      return
    end
    if a == 0 and b == 24 then
      tokens[#tokens + 1] = "r2"
      tokens[#tokens + 1] = "r4"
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
      tokens[#tokens + 1] = "r" .. DUR_TOKEN[len]
    else
      local rem = len
      while rem > 0 do
        for _, d in ipairs(SUB_REST_DURS) do
          if d <= rem then
            tokens[#tokens + 1] = "r" .. DUR_TOKEN[d]
            rem = rem - d
            break
          end
        end
      end
    end
    cur = seg_end
  end
end

local function format_chord(pieces_map, ghost_vel)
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

local function emit_voice_measure(events_by_u, m_units, beats, num, denom, ghost_vel)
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
    for _, d in ipairs(HIT_DURS) do
      if d <= span then
        hit_dur = d
        break
      end
    end
    local chord_str, has_accent = format_chord(events_by_u[u], ghost_vel)
    local suffix = has_accent and "->" or ""
    tokens[#tokens + 1] = chord_str .. DUR_TOKEN[hit_dur] .. suffix
    local after_hit = u + hit_dur
    if after_hit < next_u then
      emit_rest_span(tokens, after_hit, next_u, beats, num, denom)
    end
  end

  return table.concat(tokens, " ")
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

local function escape_ly_string(s)
  if not s then return "" end
  return (s:gsub("\\", "\\\\"):gsub('"', '\\"'))
end

function M.compute_safe_layout(measures, active_bar_count, opts)
  local staff_size = opts.staff_size or 18
  local dpi = opts.dpi or 175
  local paper_w = opts.paper_width_mm or 210
  local layout_mode = opts.layout_mode or "wrapped"
  local has_header = opts.for_pdf_export or opts.show_header

  if not opts.for_pdf_export then
    if layout_mode == "ribbon" then
      local bars = math.max(1, active_bar_count)
      paper_w = math.max(180, bars * 48)
      local est_px_w = (paper_w / 25.4) * dpi
      if est_px_w > 15200 then
        dpi = math.max(72, math.floor(15200 * 25.4 / paper_w))
      end
    else
      local est_systems = math.max(1, math.ceil(active_bar_count / 3.2))
      local ss_mm = (staff_size / 4.0) * (25.4 / 72.27)
      local est_h_mm = (has_header and 28 or 12) + est_systems * (15.5 * ss_mm)
      local est_px_h = (est_h_mm / 25.4) * dpi
      if est_px_h > 15000 then
        dpi = math.max(85, math.floor(15000 * 25.4 / est_h_mm))
      end
    end
  end

  return {
    staff_size = staff_size,
    dpi = dpi,
    paper_width_mm = paper_w,
    top_margin_mm = has_header and 12 or 4,
    bottom_margin_mm = has_header and 12 or 4,
    left_margin_mm = has_header and 12 or 6,
    right_margin_mm = has_header and 12 or 6,
  }
end

function M.build_lilypond(measures, notes, opts)
  opts = opts or {}
  if not measures or #measures == 0 then
    measures = { { index = 1, qn_start = 0, qn_end = 4, num = 4, denom = 4, tempo = 120 } }
  end
  notes = notes or {}

  local map_id = opts.map_id or "auto"
  local style_key = (opts.style == "weinberg") and "weinberg" or "compact"
  local voice_mode = opts.voice_mode or "hands_feet"
  local layout_mode = opts.layout_mode or "wrapped"
  local grid_div = (opts.grid_div == 32) and 32 or 16
  local ghost_vel = opts.ghost_vel or 45
  local compress_rests = (opts.compress_rests ~= false)
  local fallback = M.detect_fallback_preset(notes, opts.fx_names)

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
        local raw_u = 0
        if qn_len > 1e-6 then
          raw_u = ((note.qn - md.spec.qn_start) / qn_len) * md.m_units
        end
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
    if #dirs > 0 then
      return table.concat(dirs, " ") .. " "
    end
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
        local s1 = emit_voice_measure(md.v1, md.m_units, md.beats, md.spec.num, md.spec.denom, ghost_vel)
        local s2 = emit_voice_measure(md.v2, md.m_units, md.beats, md.spec.num, md.spec.denom, ghost_vel)
        v1_lines[#v1_lines + 1] = prefix .. s1 .. " |"
        v2_lines[#v2_lines + 1] = s2 .. " |"
      end
      active_bar_count = active_bar_count + 1
      idx = idx + 1
    end
  end

  local geom = M.compute_safe_layout(measures, active_bar_count, opts)
  geom.score_start_qn = measures[1].qn_start
  geom.score_end_qn = measures[n_meas].qn_end

  local emit_sync = (not opts.for_pdf_export) and (opts.emit_sync ~= false)
  local sync_scheme = ""
  local paper_sync = ""
  local layout_sync = ""
  if emit_sync then
    sync_scheme = [[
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
    paper_sync = [[
  oddHeaderMarkup = ##f
  evenHeaderMarkup = ##f
  oddFooterMarkup = ##f
  evenFooterMarkup = ##f
  page-post-process =
  #(lambda (layout pages)
     (let ((idx 0))
       (for-each
         (lambda (page)
           (let ((lines (ly:prob-property page 'lines '()))
                 (confs (ly:prob-property page 'configuration '())))
             (for-each
               (lambda (line conf)
                 (let ((sys (ly:prob-property line 'system-grob #f)))
                   (if (ly:grob? sys)
                       (let* ((xoff (ly:prob-property line 'x-offset 0.0))
                              (yext (ly:grob-extent sys sys Y)))
                         (set! idx (+ idx 1))
                         (ly:message "SYNC_SYS\t~a\t~a\t~a\t~a\t~a\t~a"
                                     idx (object-address sys) xoff conf (car yext) (cdr yext))))))
               lines confs)))
         pages)))
]]
    layout_sync = [[
    \override PaperColumn.after-line-breaking = #emit-col-sync
    \override NonMusicalPaperColumn.after-line-breaking = #emit-col-sync
]]
  end

  local page_breaking_str
  local paper_size_str
  if opts.for_pdf_export then
    paper_size_str = "  #(set-paper-size \"a4\")\n"
    page_breaking_str = ""
  elseif layout_mode == "ribbon" then
    paper_size_str = string.format("  paper-width = %d\\mm\n", geom.paper_width_mm)
    page_breaking_str = "  page-breaking = #ly:one-line-auto-height-breaking\n"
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
]], escape_ly_string(opts.title or "Drum Score"), escape_ly_string(opts.subtitle or ""))
  end

  local first_bar_num = measures[1].index or 1

  local sys_spacing_str = opts.for_pdf_export and "" or
    "  system-system-spacing = #'((basic-distance . 11) (minimum-distance . 8) (padding . 2.5) (stretchability . 6))\n"

  local ly = string.format([[
\version "2.24.4"
#(set-global-staff-size %d)

#(define custom-kit-style
  '(
%s
  ))

%s%s\paper {
%s  top-margin = %d\mm
  bottom-margin = %d\mm
  left-margin = %d\mm
  right-margin = %d\mm
  indent = 0\mm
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
  \context {
    \DrumStaff
    \consists "Merge_rests_engraver"
    drumStyleTable = #(alist->hash-table custom-kit-style)
    \override Stem.details.beamed-lengths = #'(3.2 3.2 3.4)
  }
}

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
>>
]],
    geom.staff_size,
    emit_style_alist(style_key),
    sync_scheme,
    header_block,
    paper_size_str,
    geom.top_margin_mm,
    geom.bottom_margin_mm,
    geom.left_margin_mm,
    geom.right_margin_mm,
    opts.for_pdf_export and "##t" or "##f",
    sys_spacing_str,
    page_breaking_str,
    paper_sync,
    first_bar_num,
    layout_sync,
    table.concat(v1_lines, "\n      "),
    table.concat(v2_lines, "\n      ")
  )

  return ly, geom
end

function M.parse_sync_log(log_text, geom)
  geom = geom or {}
  local staff_size = geom.staff_size or 18
  local dpi = geom.dpi or 175
  local left_mm = geom.left_margin_mm or 6
  local top_mm = geom.top_margin_mm or 4
  local start_qn = geom.score_start_qn or 0

  local ss_mm = (staff_size / 4.0) * (25.4 / 72.27)
  local px_per_mm = dpi / 25.4
  local ss_px = ss_mm * px_per_mm
  local left_px = left_mm * px_per_mm
  local top_px = top_mm * px_per_mm

  local sys_by_addr = {}
  local systems = {}
  local raw_cols = {}

  for line in (log_text or ""):gmatch("[^\r\n]+") do
    if line:sub(1, 9) == "SYNC_SYS\t" then
      local idx_s, addr, xoff_s, conf_s, y0_s, y1_s =
        line:match("^SYNC_SYS\t(%d+)\t(%S+)\t(%S+)\t(%S+)\t(%S+)\t(%S+)")
      if idx_s then
        local idx = tonumber(idx_s)
        local xoff = tonumber(xoff_s) or 0
        local conf = tonumber(conf_s) or 0
        local y0 = tonumber(y0_s) or -10
        local y1 = tonumber(y1_s) or 0
        local y_ref = top_px + conf * ss_px
        local sys = {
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

return M
