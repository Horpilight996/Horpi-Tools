-- @description ShowEngine by Horpi - REAPER Engine (v0.4.3 marker/reorder hotfix) [ReaImGui]
-- @version 0.4.0
-- @author Horpi+ChatGPT
-- @about
--  Fixes requested:
--   - First song cannot start at 00:00:00:00 -> minimum start is +5min (00:05:00:00)
--   - Rename fixed (no GUI crash), updates both Marker+Region with same song index
--   - Timecode generators forced to 25fps
--   - TC MIDI track generator forced to MIDI (SEND 2), SMPTE track forced to SMPTE/LTC (SEND 0)
--   - v0.2.0: Setup/config baseline, logical reorder, safer runtime setup
--   - v0.2.5: rollback from broken v0.2.4, safe edit generator length pass, delete tempo-marker restore
--   - v0.2.6: fixes missing force_song_generator_lengths helper causing Edit Song crash
--   - v0.2.7: edit time signature writes tempo marker; delete uses end-exclusive tempo/marker ranges
--   - v0.2.8: edit time-signature tempo snapshot guard; Export settings stub in Setup
--   - v0.3.1: Create Song import GUI hotfix: wider dialog + unique ImGui IDs for file buttons
--   - v0.4.0: Marker tab baseline: marker group selector + Add/Prev/Next/Export row
--   - v0.4.3: Marker ALL/NONE, single active label, passive double-click hotfix
--   - v0.4.5: Setup UX polish, tab footer position, show default/custom rows, route/device dropdown stubs
--   - v0.4.6: Targeted setup polish from v0.4.5.11b baseline
--   - v0.4.7: Data core foundation; shared lists/tables for setup, markers, palettes, routes and export
--   - v0.4.8: Style core foundation; shared setup dimensions/colors/spacing without feature changes
--   - v0.4.9a: GUI helper core + restored compact named marker color picker; shared popup/select/header/checkbox helpers without feature changes
--   - v0.4.11: Config/state core bridge; setup Save/Apply/Cancel now uses one shared handler without feature changes
--   - v0.4.12: Setup function audit/prep registry; adds non-destructive Setup Audit report for activation planning
--   - v0.4.15: Basic Setup activation pass; enabled/auto-create track roles now apply safely
--   - v0.4.15: Setup activation forward fix; Auto no longer creates tracks on Apply/Save/startup, Region End behavior active
--   - v0.4.5.2: Basic Setup layout pass only
--   - v0.4.5.9: Setup polish, export browse UX, customization crash fix
--   - v0.4.5.11b: small layout-only stabilization pack (Basic/Advanced sizing + window-pos guard)
--   - v0.3.0: Create Song import baseline: HD / TC audio / Drum stem FILE-DELETE buttons

if not reaper.ImGui_CreateContext then
  reaper.ShowMessageBox("ReaImGui not found.\nInstall via ReaPack: 'ReaImGui'.", "Horpi", 0)
  return
end

local ctx = reaper.ImGui_CreateContext('ShowEngine by Horpi')


-- =========================
-- APP / DATA CORE (v0.4.7)
-- Central data definitions only.  GUI render helpers still use the existing layout code.
-- Goal: one source for shared lists before function activation / MA-export work.
-- =========================
APP = {
  NAME = "ShowEngine by Horpi",
  ENGINE_VERSION = "v0.4.15",
  ADD_MARKER_VERSION = "v0.1",
  NOTE_MATRIX_VERSION = "v0.1",
}

DATA = {
  SETUP_TABS = {
    {label="Basic", key="BASIC"},
    {label="Create Song", key="CREATE"},
    {label="Export", key="EXPORT"},
    {label="Customization", key="CUSTOMIZE"},
    {label="Advanced", key="ADVANCED"},
  },

  TRACK_ROLE_ROWS = {
    {key="TC_MIDI", label="Timecode -> MIDI output", enable="ENABLE_TC_MIDI",   name="TRACK_TC_MIDI",   auto="AUTO_CREATE_TC_MIDI",   route="ROUTE_TC_MIDI"},
    {key="TC_SMPTE", label="Timecode -> SMPTE/LTC",   enable="ENABLE_TC_SMPTE",  name="TRACK_TC_SMPTE",  auto="AUTO_CREATE_TC_SMPTE",  route="ROUTE_TC_SMPTE"},
    {key="MIDI_CTRL", label="Show control / MSC",      enable="ENABLE_MIDI_CTRL", name="TRACK_MIDI_CTRL", auto="",                    route="ROUTE_MIDI_CTRL"},
    {key="VISUAL", label="Visual / LED wall",       enable="ENABLE_VISUAL",    name="TRACK_VISUAL",    auto="",                    route="ROUTE_VISUAL"},
    {key="CLICK", label="Click -> master",         enable="ENABLE_CLICK",     name="TRACK_CLICK",     auto="AUTO_CREATE_CLICK",     route="ROUTE_CLICK"},
    {key="HD_AUDIO", label="HD / Main audio",         enable="ENABLE_HD_AUDIO",  name="TRACK_HD_AUDIO",  auto="",                    route="ROUTE_HD_AUDIO"},
    {key="DRUM_STEM", label="Drum stem",               enable="ENABLE_DRUM_STEM", name="TRACK_DRUM_STEM", auto="",                    route="ROUTE_DRUM_STEM"},
  },

  TRACK_ROLE_STATUS = {
    {label="MIDI TC",  name="TRACK_TC_MIDI",   enable="ENABLE_TC_MIDI",   master_off=true},
    {label="SMPTE TC", name="TRACK_TC_SMPTE",  enable="ENABLE_TC_SMPTE",  master_off=true},
    {label="MSC",      name="TRACK_MIDI_CTRL", enable="ENABLE_MIDI_CTRL", master_off=true},
    {label="Visual",   name="TRACK_VISUAL",    enable="ENABLE_VISUAL",    master_off=true},
    {label="Click",    name="TRACK_CLICK",     enable="ENABLE_CLICK"},
    {label="HD",       name="TRACK_HD_AUDIO",  enable="ENABLE_HD_AUDIO"},
    {label="Stem",     name="TRACK_DRUM_STEM", enable="ENABLE_DRUM_STEM"},
  },

  MARKER_GROUPS = {
    {id=1, key="DIRECTOR", name="Director note", r=210, g=210, b=210},
    {id=2, key="LIGHT",    name="Light",         r= 80, g=170, b=255},
    {id=3, key="FOLLOW",   name="Follow Spot",   r=180, g=220, b=255},
    {id=4, key="SFX",      name="SFX",           r=255, g=140, b= 70},
    {id=5, key="LASER",    name="Laser",         r= 80, g=255, b=120},
    {id=6, key="VISUAL",   name="Visual",        r=255, g=110, b=190},
    {id=7, key="MOTION",   name="Motion",        r=200, g=120, b=255},
    {id=8, key="SOUND",    name="Sound",         r=255, g=230, b= 80},
    {id=9, key="CUSTOM",   name="Custom",        r=  0, g=  0, b=  0},
  },

  LANGUAGE_OPTIONS = {"🇬🇧 English", "🇩🇪 Deutsch", "🇭🇺 Magyar"},
  BRIGHTNESS_OPTIONS = {"Dark", "Light"},
  PALETTE_OPTIONS = {"Horpi", "Classic Console", "GrandMA2", "GrandMA3", "ChamSys", "Military", "Candy", "Forest", "Wood", "VIP Black", "VIP White", "Aqua"},
  SPLIT_MODE_OPTIONS = {"KEEP_STEREO", "LEFT_HD_RIGHT_TC", "LEFT_TC_RIGHT_HD"},
  EXPORT_FORMAT_OPTIONS = {"HTML", "CSV", "XML", "HTML+CSV"},
  EXPORT_THEME_OPTIONS = {"BW", "COLOR"},
  DEVICE_OPTIONS = {"Auto", "Default", "Device 1", "Device 2", "Device 3", "Manual"},
  SAMPLE_RATE_OPTIONS = {"Auto", "44100", "48000", "96000"},
  REGION_END_OPTIONS = {"STAY", "BACK_TO_START", "NEXT_SONG"},
  ADVANCED_RULE_OPTIONS = {"OFF", "PLUGIN_START", "EVERY_FUNCTION", "START_AND_EVERY_FUNCTION"},
  ADVANCED_RULE_LABELS = {
    OFF="Off",
    PLUGIN_START="Plugin start",
    EVERY_FUNCTION="Every function",
    START_AND_EVERY_FUNCTION="Start + every function"
  },

  MARKER_COLOR_PRESETS = {
    {"White", 255,255,255, true}, {"Red", 255,0,0, true}, {"Orange", 255,120,0, true}, {"Yellow", 255,230,0, true},
    {"Lime", 160,255,0, true}, {"Green", 0,220,80, true}, {"Turq", 0,220,170, true}, {"Cyan", 0,210,255, true},
    {"LtBlue", 110,190,255, true}, {"Blue", 40,90,255, false}, {"Purple", 150,80,255, true}, {"Magenta", 220,0,255, true},
    {"Pink", 255,90,190, true}, {"CTO", 255,170,90, true}, {"CTB", 150,210,255, true}, {"Black", 0,0,0, false},
  },

  PALETTES = {
    ["Horpi"] = {{8,18,42},{16,50,94},{38,105,180},{80,170,255}},
    ["Classic Console"] = {{32,34,36},{70,74,78},{116,122,128},{185,190,196}},
    ["GrandMA2"] = {{3,3,3},{28,18,10},{255,110,15},{255,175,60}},
    ["GrandMA3"] = {{8,8,10},{34,34,38},{198,198,204},{246,246,248}},
    ["ChamSys"] = {{6,16,36},{20,60,110},{120,150,180},{205,220,235}},
    ["Military"] = {{27,34,22},{62,73,46},{132,117,75},{210,190,145}},
    ["Candy"] = {{60,20,80},{0,210,255},{255,80,210},{255,240,60}},
    ["Forest"] = {{18,34,24},{42,82,55},{104,150,94},{190,220,170}},
    ["Wood"] = {{28,14,8},{88,42,22},{180,92,45},{255,190,120}},
    ["VIP Black"] = {{2,2,3},{18,18,20},{170,125,35},{245,205,90}},
    ["VIP White"] = {{235,238,242},{248,248,248},{190,220,255},{90,170,255}},
    ["Aqua"] = {{5,28,42},{0,110,150},{0,210,210},{70,255,180}},
  },
}

function data_values(list, field)
  local out = {}
  for _,item in ipairs(list or {}) do
    if type(item) == "table" then out[#out+1] = item[field or "label"] or item[1] or "" else out[#out+1] = item end
  end
  return out
end

-- =========================
-- STYLE CORE (v0.4.8)
-- Shared dimensions/colors for the whole Lua UI.
-- This pass centralizes constants without changing core Create/Edit/Delete/Reorder logic.
-- =========================
UI_STYLE = {
  SETUP = {
    HEADER_H = 22,
    DIVIDER_TOP = 2,
    DIVIDER_BOTTOM = 2,
    TRACK_ROLE_W = 134,
    TRACK_USED_W = 30,
    TRACK_AUTO_W = 26,
    TRACK_NAME_W = 104,
    TRACK_ROUTE_W = 72,
    CREATE_LABEL_W = 210,
    CREATE_MID_W = 58,
    CREATE_VALUE_W = 120,
    EXPORT_LABEL_W = 210,
    EXPORT_MID_W = 58,
    EXPORT_VALUE_W = 120,
    CUSTOM_LABEL_W = 190,
    CUSTOM_MID_W = 34,
    CUSTOM_VALUE_W = 150,
    CUSTOM_MARKER_NO_W = 26,
    CUSTOM_MARKER_ENABLE_W = 42,
    CUSTOM_MARKER_TYPE_W = 128,
    CUSTOM_MARKER_COLOR_W = 108,
    CUSTOM_MARKER_HOTKEY_W = 54,
    COLOR_SWATCH_W = 84,
    ADV_LABEL_W = 188,
    ADV_GAP_W = 104,
    ADV_CURRENT_W = 92,
  },
  COLORS = {
    HEADER_BG = {54,54,58,255},
    HEADER_TEXT = {250,250,250,255},
    PATH_TEXT = {170,170,175,255},
  }
}

function ui_color_rgba(c)
  return reaper.ImGui_ColorConvertDouble4ToU32((c[1] or 0)/255, (c[2] or 0)/255, (c[3] or 0)/255, (c[4] or 255)/255)
end

-- Forward declarations (used by NEW SONG modal before helper section)
local push_button_color, pop_button_color
local get_song_regions_sorted
local strip_song_prefix
local fps_label_to_chunk_values
local fps_label_to_number
local sync_song_metadata
local sync_all_song_metadata
local get_tempo_marker_exact
local parse_tc_item_starttime
local seconds_to_tc
local find_track_item_at_pos
local find_track_by_role

-- =========================
-- CONFIG / Setup defaults
-- =========================
local CONFIG_SECTION = "HORPI_SHOWENGINE_CONFIG"

local DEFAULT_CONFIG = {
  TRACK_TC_MIDI   = "TIMECODE (MIDI)",
  TRACK_TC_SMPTE  = "TIMECODE (SMPTE)",
  TRACK_MIDI_CTRL = "MIDI CONTROL (MSC)",
  TRACK_CLICK     = "CLICK",
  TRACK_HD_AUDIO  = "HD",
  TRACK_DRUM_STEM = "DRUM STEM",
  TRACK_SHOW_ROOT = "SHOW CONTROL",
  TRACK_VISUAL    = "VISUAL",

  FIRST_START_MIN = "5",
  SONG_GAP_MIN    = "5",
  SONG_LEN_MIN    = "5",
  DEFAULT_BPM     = "120",
  DEFAULT_CLICK   = "4/4",
  FIRST_TIMECODE  = "01:00:00:00",
  TIMECODE_STEP   = "00:30:00:00",
  DEFAULT_FPS     = "25",
  REGION_END_BEHAVIOR = "STAY",

  ENABLE_TC_MIDI   = "1",
  ENABLE_TC_SMPTE  = "1",
  ENABLE_CLICK     = "1",
  ENABLE_HD_AUDIO  = "1",
  ENABLE_DRUM_STEM = "1",
  ENABLE_MIDI_CTRL = "1",
  ENABLE_VISUAL    = "1",

  AUTO_CREATE_TC_MIDI   = "0",
  AUTO_CREATE_TC_SMPTE  = "0",
  AUTO_CREATE_MIDI_CTRL = "0",
  AUTO_CREATE_CLICK     = "0",
  AUTO_CREATE_HD_AUDIO  = "0",
  AUTO_CREATE_DRUM_STEM = "0",
  AUTO_CREATE_VISUAL    = "0",

  ROUTE_TC_MIDI   = "MIDI OUT",
  ROUTE_TC_SMPTE  = "OUT 3/4",
  ROUTE_MIDI_CTRL = "MIDI OUT",
  ROUTE_CLICK     = "MASTER 1/2",
  ROUTE_HD_AUDIO  = "MASTER 1/2",
  ROUTE_DRUM_STEM = "MASTER 1/2",
  ROUTE_VISUAL    = "None",

  SHOW_BAND_NAME = "",
  SHOW_VENUE     = "tour",
  SHOW_DATE      = os.date("%Y"),
  SHOW_VERSION   = "1.0",
  SHOW_VENUE_CUSTOM   = "0",
  SHOW_DATE_CUSTOM    = "0",
  SHOW_VERSION_CUSTOM = "0",

  HARDWARE_AUDIO_DEVICE = "",
  HARDWARE_MIDI_DEVICE  = "",
  HARDWARE_SAMPLE_RATE  = "Auto",

  CREATE_SPLIT_MODE = "KEEP_STEREO",
  CREATE_RENAME_FROM_FILENAME = "1",
  CREATE_IMPORT_LOCK_ITEMS    = "1",
  CREATE_AUTO_ROUTE           = "1",

  EXPORT_FILE_FORMAT = "HTML",
  EXPORT_THEME       = "BW",
  UI_LANGUAGE        = "🇬🇧 English",
  UI_BRIGHTNESS      = "Dark",
  UI_COLOR_THEME     = "Horpi", -- legacy key kept for old saved projects
  UI_PALETTE_PACK    = "Horpi",

  AUTO_RUNTIME_SAFETY = "1",
  FORCE_TIMEBASE      = "1",
  SHOW_CONTROL_MASTER_OFF = "1",
  DELETE_CLOSE_GAP    = "0",

  EXPORT_BAND_NAME      = "",
  EXPORT_OUTPUT_FOLDER  = "",
  EXPORT_INCLUDE_DIRECTOR = "1",
  EXPORT_INCLUDE_LIGHT    = "1",
  EXPORT_INCLUDE_FOLLOW   = "1",
  EXPORT_INCLUDE_SFX      = "1",
  EXPORT_INCLUDE_LASER    = "1",
  EXPORT_INCLUDE_VISUAL   = "1",
  EXPORT_INCLUDE_MOTION   = "1",
  EXPORT_INCLUDE_SOUND    = "1",
  EXPORT_INCLUDE_CUSTOM   = "1",
  MARKER_EXPORT_INCLUDE_DIRECTOR = "1",
  MARKER_EXPORT_INCLUDE_LIGHT    = "1",
  MARKER_EXPORT_INCLUDE_FOLLOW   = "1",
  MARKER_EXPORT_INCLUDE_SFX      = "1",
  MARKER_EXPORT_INCLUDE_LASER    = "1",
  MARKER_EXPORT_INCLUDE_VISUAL   = "1",
  MARKER_EXPORT_INCLUDE_MOTION   = "1",
  MARKER_EXPORT_INCLUDE_SOUND    = "1",
  MARKER_EXPORT_INCLUDE_CUSTOM   = "1",

  MARKER_SETUP_ENABLE_DIRECTOR = "1",
  MARKER_SETUP_ENABLE_LIGHT    = "1",
  MARKER_SETUP_ENABLE_FOLLOW   = "1",
  MARKER_SETUP_ENABLE_SFX      = "1",
  MARKER_SETUP_ENABLE_LASER    = "1",
  MARKER_SETUP_ENABLE_VISUAL   = "1",
  MARKER_SETUP_ENABLE_MOTION   = "1",
  MARKER_SETUP_ENABLE_SOUND    = "1",
  MARKER_SETUP_ENABLE_CUSTOM   = "1",
  MARKER_SETUP_NAME_CUSTOM     = "Custom",
  MARKER_SETUP_COLOR_DIRECTOR  = "210,210,210",
  MARKER_SETUP_COLOR_LIGHT     = "80,170,255",
  MARKER_SETUP_COLOR_FOLLOW    = "180,220,255",
  MARKER_SETUP_COLOR_SFX       = "255,140,70",
  MARKER_SETUP_COLOR_LASER     = "80,255,120",
  MARKER_SETUP_COLOR_VISUAL    = "255,110,190",
  MARKER_SETUP_COLOR_MOTION    = "200,120,255",
  MARKER_SETUP_COLOR_SOUND     = "255,230,80",
  MARKER_SETUP_COLOR_CUSTOM    = "0,0,0",
  MARKER_SETUP_HOTKEY_DIRECTOR = "",
  MARKER_SETUP_HOTKEY_LIGHT    = "",
  MARKER_SETUP_HOTKEY_FOLLOW   = "",
  MARKER_SETUP_HOTKEY_SFX      = "",
  MARKER_SETUP_HOTKEY_LASER    = "",
  MARKER_SETUP_HOTKEY_VISUAL   = "",
  MARKER_SETUP_HOTKEY_MOTION   = "",
  MARKER_SETUP_HOTKEY_SOUND    = "",
  MARKER_SETUP_HOTKEY_CUSTOM   = "",

  ADV_TIMEBASE_SAFETY       = "EVERY_FUNCTION",
  ADV_MASTER_SEND_SAFETY    = "EVERY_FUNCTION",
  ADV_MIDI_OUTPUT_FORCE     = "PLUGIN_START",
  ADV_TC_OUTPUT_FORCE       = "PLUGIN_START",
  ADV_MARKER_DISPLAY_SAFETY = "PLUGIN_START",
  ADV_LOCK_SAFETY           = "OFF",
}

local CONFIG = {}

local function cfg_get(key, fallback)
  fallback = fallback or DEFAULT_CONFIG[key] or ""
  if reaper.GetProjExtState then
    local rv, val = reaper.GetProjExtState(0, CONFIG_SECTION, key)
    if rv == 1 and val ~= nil and val ~= "" then return val end
  end
  local val = reaper.GetExtState(CONFIG_SECTION, key)
  if val ~= nil and val ~= "" then return val end
  return fallback
end

local function cfg_set(key, value)
  value = tostring(value or "")
  if reaper.SetProjExtState then
    reaper.SetProjExtState(0, CONFIG_SECTION, key, value)
  else
    reaper.SetExtState(CONFIG_SECTION, key, value, true)
  end
end

local function cfg_bool(key)
  return tostring(CONFIG[key] or DEFAULT_CONFIG[key] or "0") == "1"
end

local function cfg_num(key, fallback, lo, hi)
  local v = tonumber(CONFIG[key] or DEFAULT_CONFIG[key]) or fallback
  if lo and v < lo then v = lo end
  if hi and v > hi then v = hi end
  return v
end

local TRACK_TC_MIDI, TRACK_TC_SMPTE, TRACK_MIDI_CTRL, TRACK_CLICK, TRACK_HD_AUDIO, TRACK_DRUM_STEM, TRACK_SHOW_ROOT, TRACK_VISUAL
local TRACK_ALIASES = {}

local function rebuild_track_aliases()
  TRACK_ALIASES = {
    -- v0.2.2: roles are strict and driven by Setup values.
    -- No fallback aliases here, because wrong Setup names must disable the GUI button.
    TC_MIDI   = {TRACK_TC_MIDI},
    TC_SMPTE  = {TRACK_TC_SMPTE},
    MIDI_CTRL = {TRACK_MIDI_CTRL},
    CLICK     = {TRACK_CLICK},
    HD_AUDIO  = {TRACK_HD_AUDIO},
    DRUM_STEM = {TRACK_DRUM_STEM},
    SHOW_ROOT = {TRACK_SHOW_ROOT},
    VISUAL    = {TRACK_VISUAL},
  }
end

local function role_enabled(role)
  if role == "TC_MIDI" then return cfg_bool("ENABLE_TC_MIDI") end
  if role == "TC_SMPTE" then return cfg_bool("ENABLE_TC_SMPTE") end
  if role == "CLICK" then return cfg_bool("ENABLE_CLICK") end
  if role == "HD_AUDIO" then return cfg_bool("ENABLE_HD_AUDIO") end
  if role == "DRUM_STEM" then return cfg_bool("ENABLE_DRUM_STEM") end
  if role == "MIDI_CTRL" then return cfg_bool("ENABLE_MIDI_CTRL") end
  if role == "VISUAL" then return cfg_bool("ENABLE_VISUAL") end
  return true
end

local function load_config()
  for k,v in pairs(DEFAULT_CONFIG) do CONFIG[k] = cfg_get(k, v) end
  TRACK_TC_MIDI   = CONFIG.TRACK_TC_MIDI
  TRACK_TC_SMPTE  = CONFIG.TRACK_TC_SMPTE
  TRACK_MIDI_CTRL = CONFIG.TRACK_MIDI_CTRL
  TRACK_CLICK     = CONFIG.TRACK_CLICK
  TRACK_HD_AUDIO  = CONFIG.TRACK_HD_AUDIO
  TRACK_DRUM_STEM = CONFIG.TRACK_DRUM_STEM
  TRACK_SHOW_ROOT = CONFIG.TRACK_SHOW_ROOT
  TRACK_VISUAL    = CONFIG.TRACK_VISUAL
  rebuild_track_aliases()
end

local function save_config()
  for k,_ in pairs(DEFAULT_CONFIG) do cfg_set(k, CONFIG[k] or DEFAULT_CONFIG[k]) end
  load_config()
end

load_config()

-- Built-in actions (REAPER)
local ACT_INSERT_CLICK_SOURCE     = 40013
local ACT_INSERT_TIMECODE_GEN     = 40208

-- =========================
-- LAYOUT
-- =========================
local ORIGINAL_BTN_W = 180
local ORIGINAL_SPACING = 8

local BTN_W  = math.floor((ORIGINAL_BTN_W * 0.60) * 0.90)
local BTN_H  = math.floor(44 * 0.95)
local CTRL_H = BTN_H
local SPACING = (ORIGINAL_SPACING * 0.75)

local COLS = 4
local SONGS_CAP = 40

-- Row1: fit 5 buttons into same total width as 4 standard buttons
local ROW_W_TOTAL = (BTN_W * 4) + (SPACING * 3)
local ROW1_BTN_W  = math.floor((ROW_W_TOTAL - (SPACING * 4)) / 5)

-- =========================
-- COLORS
-- =========================
local function col(r,g,b,a) return reaper.ImGui_ColorConvertDouble4ToU32(r/255,g/255,b/255,a/255) end
local C_BLUE  = col(110,170,220,255)
local C_CYAN  = col( 70,220,220,255)
local C_GREEN = col( 90,230,110,255)
local C_YELL  = col(245,225, 90,255)
local C_SEL_REORDER = col(245,225, 90,255)
local C_SEL_DELETE  = col(230, 90, 90,255)
local C_RED   = col(230, 90, 90,255)
local C_NEXT  = col(170,220,170,255)
local C_GREY  = col(105,105,105,255)
local C_TEXT  = col(  0,  0,  0,255)

-- =========================
-- Helpers
-- =========================
local function clamp(v, lo, hi) if v<lo then return lo elseif v>hi then return hi else return v end end





local function apply_timebase_safety()
  -- Project timebase = TIME: PROJECT_TIMEBASE 0.
  -- Track timebase = TIME: C_BEATATTACHMODE 0.
  -- Item timebase uses track/project default: C_BEATATTACHMODE -1.
  -- Earlier builds used beat-based values here, which could make tempo/BPM edits move the timeline.
  if not cfg_bool("FORCE_TIMEBASE") then return end
  reaper.GetSetProjectInfo(0, "PROJECT_TIMEBASE", 0, true)
  for i=0, reaper.CountTracks(0)-1 do
    local tr = reaper.GetTrack(0,i)
    reaper.SetMediaTrackInfo_Value(tr, "C_BEATATTACHMODE", 0)
    for item_i=0, reaper.CountTrackMediaItems(tr)-1 do
      local it = reaper.GetTrackMediaItem(tr, item_i)
      reaper.SetMediaItemInfo_Value(it, "C_BEATATTACHMODE", -1)
      if reaper.SetMediaItemInfo_Value then reaper.SetMediaItemInfo_Value(it, "C_AUTOSTRETCH", 0) end
    end
  end
end

local function capture_timeline_positions()
  local snap = {items={}, markers={}, tempos={}}
  for ti=0, reaper.CountTracks(0)-1 do
    local tr = reaper.GetTrack(0, ti)
    for ii=0, reaper.CountTrackMediaItems(tr)-1 do
      local it = reaper.GetTrackMediaItem(tr, ii)
      snap.items[#snap.items+1] = {it=it, pos=reaper.GetMediaItemInfo_Value(it, "D_POSITION")}
    end
  end
  local _, nm, nr = reaper.CountProjectMarkers(0)
  for i=0,(nm+nr-1) do
    local rv,isrgn,pos,rgnend,name,id = reaper.EnumProjectMarkers(i)
    if rv and id then snap.markers[#snap.markers+1] = {isrgn=isrgn,pos=pos,rgnend=rgnend,name=name or "",id=id} end
  end
  local cnt = reaper.CountTempoTimeSigMarkers(0)
  for i=0,cnt-1 do
    local rv,tpos,measurepos,beatpos,bpm,ts_num,ts_den,lineartempo = reaper.GetTempoTimeSigMarker(0,i)
    if rv then snap.tempos[#snap.tempos+1] = {i=i,pos=tpos,bpm=bpm,ts_num=ts_num,ts_den=ts_den,lineartempo=lineartempo} end
  end
  return snap
end

local function is_pos_in_ranges(pos, ranges)
  for _,r in ipairs(ranges or {}) do
    if pos >= (r.pos or 0) - 0.000001 and pos < (r.rgnend or 0) - 0.000001 then return true end
  end
  return false
end

local function restore_surviving_tempo_markers_from_snapshot(snap, deleted_ranges)
  if not snap then return end
  local used = {}
  for _,t in ipairs(snap.tempos or {}) do
    if not is_pos_in_ranges(t.pos or 0, deleted_ranges) then
      local best_i, best_d = nil, 1e18
      local cnt = reaper.CountTempoTimeSigMarkers(0)
      for i=0,cnt-1 do
        if not used[i] then
          local rv, cpos, _, _, bpm, ts_num, ts_den, lineartempo = reaper.GetTempoTimeSigMarker(0, i)
          if rv then
            local same_bpm = math.abs((tonumber(bpm) or 0) - (tonumber(t.bpm) or 0)) < 0.0001
            local same_ts = (tonumber(ts_num) or 0) == (tonumber(t.ts_num) or 0) and (tonumber(ts_den) or 0) == (tonumber(t.ts_den) or 0)
            local d = math.abs((cpos or 0) - (t.pos or 0))
            if same_bpm and same_ts and d < best_d then best_d = d; best_i = i end
          end
        end
      end
      if best_i then
        used[best_i] = true
        reaper.SetTempoTimeSigMarker(0, best_i, t.pos, -1, -1, t.bpm, t.ts_num, t.ts_den, t.lineartempo or false)
      else
        -- If a surviving song-start tempo marker was accidentally removed by a boundary case, recreate it.
        reaper.SetTempoTimeSigMarker(0, -1, t.pos, -1, -1, t.bpm, t.ts_num, t.ts_den, t.lineartempo or false)
      end
    end
  end
end

local function restore_existing_items_from_snapshot(snap)
  if not snap then return end
  for _,x in ipairs(snap.items or {}) do
    if x.it and reaper.ValidatePtr2(0, x.it, "MediaItem*") then
      reaper.SetMediaItemInfo_Value(x.it, "D_POSITION", x.pos)
    end
  end
end

local function restore_items_and_markers_from_snapshot(snap)
  if not snap then return end
  for _,x in ipairs(snap.items or {}) do
    if x.it and reaper.ValidatePtr2(0, x.it, "MediaItem*") then
      reaper.SetMediaItemInfo_Value(x.it, "D_POSITION", x.pos)
    end
  end
  -- Restore only absolute marker/region positions; keep any names changed by the edit action.
  for _,m in ipairs(snap.markers or {}) do
    local current_name = m.name or ""
    local _, nm, nr = reaper.CountProjectMarkers(0)
    for i=0,(nm+nr-1) do
      local rv,isrgn,_,_,name,id = reaper.EnumProjectMarkers(i)
      if rv and id == m.id and isrgn == m.isrgn then
        current_name = name or current_name
        break
      end
    end
    reaper.SetProjectMarker2(0, m.id, m.isrgn, m.pos, m.rgnend or 0, current_name)
  end
end

local function restore_tempo_markers_after_edit_timesig(snap, edited_pos, new_ts_num, new_ts_den)
  -- Changing a time signature can make REAPER recalculate later tempo-marker measure positions.
  -- For ShowEngine, song starts are absolute-time anchors, so every existing BPM marker must stay
  -- at its pre-edit time position. Only the edited song-start marker may get a new time signature.
  if not snap then return end
  local cnt = reaper.CountTempoTimeSigMarkers(0)
  for _,t in ipairs(snap.tempos or {}) do
    if t.i and t.i >= 0 and t.i < cnt then
      local rv = reaper.GetTempoTimeSigMarker(0, t.i)
      if rv then
        local is_edited = math.abs((t.pos or 0) - (edited_pos or 0)) < 0.000001
        local tsn = is_edited and (new_ts_num or t.ts_num) or t.ts_num
        local tsd = is_edited and (new_ts_den or t.ts_den) or t.ts_den
        reaper.SetTempoTimeSigMarker(0, t.i, t.pos, -1, -1, t.bpm, tsn, tsd, t.lineartempo or false)
      end
    end
  end
end

local function set_track_master_off_and_children(root_track)
  if not root_track then return end
  local root_idx = math.floor(reaper.GetMediaTrackInfo_Value(root_track, "IP_TRACKNUMBER") or 0) - 1
  local root_depth = reaper.GetTrackDepth(root_track) or 0
  reaper.SetMediaTrackInfo_Value(root_track, "B_MAINSEND", 0)
  for i=root_idx+1, reaper.CountTracks(0)-1 do
    local tr = reaper.GetTrack(0,i)
    local d = reaper.GetTrackDepth(tr) or 0
    if d <= root_depth then break end
    reaper.SetMediaTrackInfo_Value(tr, "B_MAINSEND", 0)
  end
end

local function ensure_runtime_project_setup()
  if not cfg_bool("AUTO_RUNTIME_SAFETY") then return end
  load_config()
  apply_timebase_safety()

  -- v0.4.15: Basic Setup activation hook.
  -- Defined later, called safely here so startup/apply/save can use one runtime entry point.
  if SETUP_CORE and SETUP_CORE.apply_runtime_basic_setup then
    SETUP_CORE.apply_runtime_basic_setup()
  end

  -- Show-control tracks should not accidentally feed the Master output.
  if cfg_bool("SHOW_CONTROL_MASTER_OFF") then
    local tr_show_root = find_track_by_role and find_track_by_role("SHOW_ROOT") or nil
    if tr_show_root then set_track_master_off_and_children(tr_show_root) end

    local tr_midi_ctrl = find_track_by_role and find_track_by_role("MIDI_CTRL") or nil
    local tr_tc_midi   = find_track_by_role and find_track_by_role("TC_MIDI") or nil
    local tr_tc_smpte  = find_track_by_role and find_track_by_role("TC_SMPTE") or nil
    local tr_visual    = find_track_by_role and find_track_by_role("VISUAL") or nil
    if tr_midi_ctrl then reaper.SetMediaTrackInfo_Value(tr_midi_ctrl, "B_MAINSEND", 0) end
    if tr_tc_midi   then reaper.SetMediaTrackInfo_Value(tr_tc_midi,   "B_MAINSEND", 0) end
    if tr_tc_smpte  then reaper.SetMediaTrackInfo_Value(tr_tc_smpte,  "B_MAINSEND", 0) end
    if tr_visual    then reaper.SetMediaTrackInfo_Value(tr_visual,    "B_MAINSEND", 0) end
  end

  reaper.SetExtState("HORPI_SHOWENGINE","RUNTIME_SETUP_LAST_RUN", tostring(os.time()), false)
end

local function run_startup_once()
  -- Kept name for compatibility, but intentionally runs on every Lua launch.
  ensure_runtime_project_setup()
end

local function default_tc_for_index(idx)
  -- Rule:
  --  1..24 => 01:00:00:00 .. 24:00:00:00
  --  25..  => 00:30:00:00, 01:30:00:00 ... (wrap every 24)
  idx = tonumber(idx) or 1
  if idx <= 24 then
    return string.format("%02d:00:00:00", idx)
  end
  local hh = (idx - 25) % 24
  return string.format("%02d:30:00:00", hh)
end

local function safe_call(fn, label)
  local ok, err = xpcall(fn, debug.traceback)
  if not ok then
    reaper.ShowMessageBox("Error in: "..(label or "script").."\n\n"..tostring(err), "Horpi", 0)
  end
end

local function normalize_track_name(name)
  return tostring(name or ""):upper():gsub("^%s+", ""):gsub("%s+$", "")
end

local function find_track_by_name(name)
  local target = normalize_track_name(name)
  for i=0, reaper.CountTracks(0)-1 do
    local tr = reaper.GetTrack(0,i)
    local _, tr_name = reaper.GetTrackName(tr)
    if normalize_track_name(tr_name) == target then return tr end
  end
  return nil
end

find_track_by_role = function(role)
  if not role_enabled(role) then return nil end
  local aliases = TRACK_ALIASES[role]
  if aliases then
    for _, name in ipairs(aliases) do
      local tr = find_track_by_name(name)
      if tr then return tr end
    end
  end
  return find_track_by_name(role)
end


-- =========================
-- BASIC SETUP ACTIVATION (v0.4.15)
-- Forward fix:
--   - Used = role is active and lookup should search the configured Track name.
--   - Auto = saved flag for Create/import workflows later; it MUST NOT create tracks on Apply/Save/startup.
--   - Route = applies only safe existing-track master-send states now; deeper hardware/MIDI routing is later.
--   - Region End behaviour is active during playback from the main loop.
-- =========================
SETUP_CORE = SETUP_CORE or {}

function SETUP_CORE.apply_basic_track_routes()
  if not DATA or not DATA.TRACK_ROLE_ROWS then return false end
  local changed = false
  for _, row in ipairs(DATA.TRACK_ROLE_ROWS) do
    local enabled = true
    if row.enable and row.enable ~= "" then enabled = cfg_bool(row.enable) end
    if enabled then
      local name = row.name and tostring(CONFIG[row.name] or DEFAULT_CONFIG[row.name] or "") or ""
      local tr = find_track_by_name and find_track_by_name(name) or nil
      if tr then
        local route = tostring(CONFIG[row.route] or DEFAULT_CONFIG[row.route] or "")
        -- Safe routing now: Master/None only. Hardware output and MIDI device routing need a dedicated routing pass.
        if route == "None" then
          if reaper.GetMediaTrackInfo_Value(tr, "B_MAINSEND") ~= 0 then changed = true end
          reaper.SetMediaTrackInfo_Value(tr, "B_MAINSEND", 0)
        elseif route == "MASTER 1/2" then
          if reaper.GetMediaTrackInfo_Value(tr, "B_MAINSEND") ~= 1 then changed = true end
          reaper.SetMediaTrackInfo_Value(tr, "B_MAINSEND", 1)
        elseif route == "MIDI OUT" or route == "OUT 3/4" then
          -- Prevent show-control/timecode utility tracks from feeding the master when routed away from master.
          if row.key == "TC_MIDI" or row.key == "TC_SMPTE" or row.key == "MIDI_CTRL" or row.key == "VISUAL" then
            if reaper.GetMediaTrackInfo_Value(tr, "B_MAINSEND") ~= 0 then changed = true end
            reaper.SetMediaTrackInfo_Value(tr, "B_MAINSEND", 0)
          end
        end
      end
    end
  end
  return changed
end

function SETUP_CORE.apply_runtime_basic_setup()
  load_config()
  local changed = SETUP_CORE.apply_basic_track_routes()
  if changed then
    reaper.TrackList_AdjustWindows(false)
    reaper.UpdateArrange()
  end
end

REGION_END_STATE = REGION_END_STATE or { armed_region_id = nil, last_action_region_id = nil }

function SETUP_CORE.current_song_region_at(pos)
  local songs = get_song_regions_sorted and get_song_regions_sorted() or {}
  for i, sng in ipairs(songs) do
    local st = tonumber(sng.pos or sng.start or 0) or 0
    local en = tonumber(sng.rgnend or sng.end_pos or sng.fin or 0) or 0
    if pos >= st and pos < en then
      return sng, i, songs
    end
  end
  return nil, nil, songs
end

function SETUP_CORE.check_region_end_behavior()
  local play_state = reaper.GetPlayState() or 0
  local is_playing = (play_state & 1) == 1 or (play_state & 4) == 4
  if not is_playing then
    REGION_END_STATE.armed_region_id = nil
    return
  end

  local pos = reaper.GetPlayPosition()
  local region, idx, songs = SETUP_CORE.current_song_region_at(pos)
  if not region then
    REGION_END_STATE.armed_region_id = nil
    return
  end

  local rid = tonumber(region.index or region.idx or region.id or idx) or idx
  local st = tonumber(region.pos or region.start or 0) or 0
  local en = tonumber(region.rgnend or region.end_pos or region.fin or 0) or 0
  if en <= st then return end

  if REGION_END_STATE.armed_region_id ~= rid and pos < (en - 0.20) then
    REGION_END_STATE.armed_region_id = rid
  end

  if REGION_END_STATE.armed_region_id == rid and pos >= (en - 0.03) then
    REGION_END_STATE.armed_region_id = nil
    local mode = tostring(CONFIG.REGION_END_BEHAVIOR or DEFAULT_CONFIG.REGION_END_BEHAVIOR or "STAY")
    if mode == "BACK_TO_START" then
      reaper.Main_OnCommand(1016, 0) -- Transport: Stop
      reaper.SetEditCurPos(st, true, false)
    elseif mode == "NEXT_SONG" then
      local nxt = songs[idx + 1]
      if nxt then
        local nst = tonumber(nxt.pos or nxt.start or 0) or en
        reaper.SetEditCurPos(nst, true, true)
      else
        reaper.Main_OnCommand(1016, 0)
        reaper.SetEditCurPos(en, true, false)
      end
    else -- STAY
      reaper.Main_OnCommand(1016, 0)
      reaper.SetEditCurPos(en, true, false)
    end
  end
end

local function set_mute(tr, v) if tr then reaper.SetMediaTrackInfo_Value(tr, "B_MUTE", v) end end
local function get_mute(tr) if not tr then return 1 end return reaper.GetMediaTrackInfo_Value(tr, "B_MUTE") end

local function goto_index(n)
  local _, nm, nr = reaper.CountProjectMarkers(0)
  for i=0, (nm+nr-1) do
    local rv, isrgn, pos, rgnend, name, idx = reaper.EnumProjectMarkers(i)
    if rv and idx == n then
      reaper.SetEditCurPos(pos, true, false)
      return true
    end
  end
  return false
end

local function wrap_song_label(label)
  label = tostring(label or ""):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
  if label == "" then return "" end

  local max1, max2, max3 = 18, 18, 18

  local function take_line(s, maxlen)
    if #s <= maxlen then return s, "" end
    local cut = s:sub(1, maxlen + 1)
    local brk = cut:match("^.*()%s")
    if brk and brk > 1 then
      local a = s:sub(1, brk - 1)
      local b = s:sub(brk + 1):gsub("^%s+", "")
      return a, b
    end
    -- no sensible space found, leave it on one line (avoid ugly mid-word split)
    return s, ""
  end

  local l1, rest = take_line(label, max1)
  if rest == "" then return l1 end

  local l2
  l2, rest = take_line(rest, max2)
  if rest == "" then return l1 .. "\n" .. l2 end

  local l3
  l3, rest = take_line(rest, max3)
  if rest ~= "" then
    if #l3 > max3 - 3 then l3 = l3:sub(1, max3 - 3) end
    l3 = l3:gsub("%s+$", "") .. "..."
  end
  return l1 .. "\n" .. l2 .. "\n" .. l3
end

local function get_name_for_index(n)
  local _, nm, nr = reaper.CountProjectMarkers(0)
  local name_r, name_m = nil, nil
  for i=0, (nm+nr-1) do
    local rv, isrgn, pos, rgnend, name, idx = reaper.EnumProjectMarkers(i)
    if rv and idx == n then
      if isrgn then name_r = name else name_m = name end
    end
  end
  return name_r or name_m or ""
end

local function get_current_region_index()
  local cur = reaper.GetCursorPosition()
  local _, nm, nr = reaper.CountProjectMarkers(0)
  for i=0, (nm+nr-1) do
    local rv, isrgn, pos, rgnend, name, idx = reaper.EnumProjectMarkers(i)
    if rv and isrgn and cur >= pos and cur < rgnend then
      return idx
    end
  end
  return nil
end

local function add_or_set_tempo_marker(pos, bpm, ts_num, ts_denom)
  ts_num = ts_num or 4
  ts_denom = ts_denom or 4
  local cnt = reaper.CountTempoTimeSigMarkers(0)
  for i=0, cnt-1 do
    local rv, tpos = reaper.GetTempoTimeSigMarker(0, i)
    if rv and math.abs(tpos - pos) < 0.000001 then
      reaper.SetTempoTimeSigMarker(0, i, pos, -1, -1, bpm, ts_num, ts_denom, false)
      return
    end
  end
  reaper.SetTempoTimeSigMarker(0, -1, pos, -1, -1, bpm, ts_num, ts_denom, false)
end

local function parse_tc_to_seconds(tc, fps)
  fps = fps or 25
  if not tc or tc == "" then return nil end
  local hh, mm, ss, ff = tc:match("^(%d+):(%d+):(%d+):(%d+)$")
  if hh then
    hh, mm, ss, ff = tonumber(hh), tonumber(mm), tonumber(ss), tonumber(ff)
    if not (hh and mm and ss and ff) then return nil end
    if mm > 59 or ss > 59 or ff > (fps-1) then return nil end
    return (hh*3600) + (mm*60) + ss + (ff / fps)
  end
  hh, mm, ss = tc:match("^(%d+):(%d+):(%d+)$")
  if hh then
    hh, mm, ss = tonumber(hh), tonumber(mm), tonumber(ss)
    if not (hh and mm and ss) then return nil end
    if mm > 59 or ss > 59 then return nil end
    return (hh*3600) + (mm*60) + ss
  end
  return nil
end

local function set_item_pos_len(item, pos, len)
  if not item then return end
  reaper.SetMediaItemInfo_Value(item, "D_POSITION", pos)
  reaper.SetMediaItemInfo_Value(item, "D_LENGTH", len)
  reaper.UpdateItemInProject(item)
end


local function configure_tc_item(item, seconds_starttime, send_mode, fps_label)
  if not item then return false end
  local ok, chunk = reaper.GetItemStateChunk(item, "", false)
  if not ok then return false end

  local fps_rate, fps_drop = fps_label_to_chunk_values(fps_label)

  -- STARTTIME
  if chunk:find("STARTTIME%s+[%d%.%-]+") then
    chunk = chunk:gsub("STARTTIME%s+[%d%.%-]+", "STARTTIME "..tostring(seconds_starttime), 1)
  else
    chunk = chunk:gsub("(<SOURCE%s+LTC[^\n]*\n)", "%1        STARTTIME "..tostring(seconds_starttime).."\n", 1)
  end

  -- FRAMERATE
  if chunk:find("FRAMERATE%s+[%d%.]+%s+[%d%.]+") then
    chunk = chunk:gsub("FRAMERATE%s+[%d%.]+%s+[%d%.]+", "FRAMERATE "..fps_rate.." "..tostring(fps_drop), 1)
  else
    chunk = chunk:gsub("(<SOURCE%s+LTC[^\n]*\n)", "%1        FRAMERATE "..fps_rate.." "..tostring(fps_drop).."\n", 1)
  end

  -- SEND (0=SMPTE/LTC, 2=MIDI/MTC) based on template behavior
  if send_mode ~= nil then
    if chunk:find("SEND%s+%d+") then
      chunk = chunk:gsub("SEND%s+%d+", "SEND "..tostring(send_mode), 1)
    else
      chunk = chunk:gsub("(<SOURCE%s+LTC[^\n]*\n)", "%1        SEND "..tostring(send_mode).."\n", 1)
    end
  end

  return reaper.SetItemStateChunk(item, chunk, false)
end

local function select_only_track(tr)
  if not tr then return end
  reaper.SetOnlyTrackSelected(tr)
  reaper.Main_OnCommand(40914, 0) -- Track: Set first selected track as last touched
end

local function insert_generator_item(track, action_id, pos, len)
  if not track then return nil end
  -- Generator actions can inherit edit cursor / time selection behavior. Clear loop/time selection
  -- and always force the new generator to the full song region length after insertion.
  if reaper.GetSet_LoopTimeRange2 then
    reaper.GetSet_LoopTimeRange2(0, true, false, pos, pos, false)
  end
  select_only_track(track)
  reaper.SetEditCurPos(pos, false, false)

  local before = reaper.CountTrackMediaItems(track)
  reaper.Main_OnCommand(action_id, 0)
  local after = reaper.CountTrackMediaItems(track)

  local it = nil
  if after == before + 1 then
    it = reaper.GetTrackMediaItem(track, after - 1)
  else
    -- fallback: pick closest to pos
    local best, best_d = nil, 1e18
    for i=0, after-1 do
      local cand = reaper.GetTrackMediaItem(track, i)
      local ipos = reaper.GetMediaItemInfo_Value(cand, "D_POSITION")
      local d = math.abs(ipos - pos)
      if d < best_d then best_d = d; best = cand end
    end
    it = best
  end

  if it then set_item_pos_len(it, pos, len) end
  return it
end

-- v0.2.6 hotfix: v0.2.5 called this from Edit Song but the helper was missing,
-- causing a ReaScript crash and an ImGui missing End() state. Keep it narrow:
-- it only normalizes existing/expected TC and Click generator item lengths for this song region.
local function force_song_generator_lengths(pos, song_len, want_tc, want_click)
  if not pos or not song_len or song_len <= 0 then return end

  local function force_role_item(role)
    local tr = find_track_by_role(role)
    if not tr then return end
    local cnt = reaper.CountTrackMediaItems(tr)
    for i=0, cnt-1 do
      local it = reaper.GetTrackMediaItem(tr, i)
      local ipos = reaper.GetMediaItemInfo_Value(it, "D_POSITION")
      if math.abs(ipos - pos) < 0.01 then
        set_item_pos_len(it, pos, song_len)
      end
    end
  end

  if want_tc then
    force_role_item("TC_MIDI")
    force_role_item("TC_SMPTE")
  end
  if want_click then
    force_role_item("CLICK")
  end
end

-- =========================
-- States
-- =========================
local setup_open = false
local setup_draft = nil
local setup_message = ""
local setup_page = "BASIC" -- BASIC / CREATE / EXPORT / CUSTOMIZE / ADVANCED
local main_tab = "HOME" -- HOME / NOTE_MATRIX / MARKERS

-- Marker groups baseline. Fixed group number is intentionally stored separately from
-- the marker name: later MA/export logic should key on this fixed number, not on labels.
local MARKER_GROUPS = DATA.MARKER_GROUPS


local active_marker_group_id = tonumber(reaper.GetExtState("HORPI_SHOWENGINE", "ACTIVE_MARKER_GROUP_ID")) or 1
local marker_filter_mode = reaper.GetExtState("HORPI_SHOWENGINE", "MARKER_FILTER_MODE")
if marker_filter_mode == "" then marker_filter_mode = "TYPE" end -- TYPE / ALL / NONE
local marker_page_message = ""
local health_check_open = false
local health_check_report = ""
local setup_audit_open = false
local setup_audit_report = ""
local dry_run_enabled = false
local last_reorder_click_idx = nil
local last_reorder_click_time = 0

local function get_marker_group_by_id(id)
  id = tonumber(id) or 1
  for _,g in ipairs(MARKER_GROUPS) do if g.id == id then return g end end
  return MARKER_GROUPS[1]
end

local function marker_group_color(group)
  group = group or MARKER_GROUPS[1]
  if reaper.ColorToNative then
    return reaper.ColorToNative(group.r or 255, group.g or 255, group.b or 255) | 0x1000000
  end
  return 0
end

local function set_active_marker_group(id)
  active_marker_group_id = tonumber(id) or 1
  marker_filter_mode = "TYPE"
  reaper.SetExtState("HORPI_SHOWENGINE", "ACTIVE_MARKER_GROUP_ID", tostring(active_marker_group_id), true)
  reaper.SetExtState("HORPI_SHOWENGINE", "MARKER_FILTER_MODE", marker_filter_mode, true)
end

local function set_marker_filter_mode(mode)
  marker_filter_mode = mode or "TYPE"
  reaper.SetExtState("HORPI_SHOWENGINE", "MARKER_FILTER_MODE", marker_filter_mode, true)
end

local function reset_setup_draft()
  setup_draft = {}
  for k,v in pairs(DEFAULT_CONFIG) do setup_draft[k] = CONFIG[k] or v end
end


-- =========================
-- CONFIG / STATE CORE (v0.4.11)
-- Single bridge for Setup draft -> CONFIG -> persisted ExtState.
-- This keeps current behavior (SAVE/APPLY both persist) but removes duplicated
-- button logic and gives later Setup/Export/MA/NoteMatrix features one safe entry point.
-- =========================
CONFIG_CORE = CONFIG_CORE or {}
CONFIG_CORE.DEFAULTS = DEFAULT_CONFIG
CONFIG_CORE.SECTION = CONFIG_SECTION

function CONFIG_CORE.copy_config_to_draft()
  setup_draft = setup_draft or {}
  for k,v in pairs(DEFAULT_CONFIG) do setup_draft[k] = CONFIG[k] or v end
end

function CONFIG_CORE.copy_draft_to_config()
  if not setup_draft then CONFIG_CORE.copy_config_to_draft() end
  for k,v in pairs(DEFAULT_CONFIG) do CONFIG[k] = setup_draft[k] or v end
end

function CONFIG_CORE.persist_current_config()
  save_config()
end

function CONFIG_CORE.apply_setup_draft(close_after)
  CONFIG_CORE.copy_draft_to_config()
  CONFIG_CORE.persist_current_config()
  ensure_runtime_project_setup()
  setup_message = close_after and "Saved." or "Applied."
  if close_after then setup_open = false end
end

function CONFIG_CORE.cancel_setup_draft()
  CONFIG_CORE.copy_config_to_draft()
  setup_open = false
end


-- =========================
-- SETUP FUNCTION AUDIT / ACTIVATION PREP (v0.4.12) + BASIC ACTIVATION (v0.4.15)
-- Non-destructive registry: documents which Setup fields are active now,
-- saved-only, or waiting for later function activation.  This is intentionally
-- read-only so the working GUI/core stays stable.
-- =========================
SETUP_CORE = SETUP_CORE or {}

SETUP_CORE.MODULES = {
  {
    name = "Basic Setup",
    note = "Track names/Used states are active for lookup. Auto is saved for Create/import workflows and does not create tracks on Apply/Save/startup. Safe route states are applied to existing tracks. Hardware/device controls were removed from Basic and are shown as Health Check info only.",
    status = "ACTIVE / SAFE PARTIAL",
    keys = {
      "TRACK_TC_MIDI", "TRACK_TC_SMPTE", "TRACK_MIDI_CTRL", "TRACK_VISUAL", "TRACK_CLICK", "TRACK_HD_AUDIO", "TRACK_DRUM_STEM", "TRACK_SHOW_ROOT",
      "ENABLE_TC_MIDI", "ENABLE_TC_SMPTE", "ENABLE_MIDI_CTRL", "ENABLE_VISUAL", "ENABLE_CLICK", "ENABLE_HD_AUDIO", "ENABLE_DRUM_STEM",
      "AUTO_CREATE_TC_MIDI", "AUTO_CREATE_TC_SMPTE", "AUTO_CREATE_CLICK",
      "ROUTE_TC_MIDI", "ROUTE_TC_SMPTE", "ROUTE_MIDI_CTRL", "ROUTE_VISUAL", "ROUTE_CLICK", "ROUTE_HD_AUDIO", "ROUTE_DRUM_STEM",
      "REGION_END_BEHAVIOR", "SHOW_BAND_NAME", "SHOW_VENUE", "SHOW_DATE", "SHOW_VERSION"
    }
  },
  {
    name = "Create Song Setup",
    note = "Main defaults are active for Create Song. Import/split defaults are saved and prepared for import-function activation.",
    status = "PARTIAL ACTIVE",
    keys = {"FIRST_START_MIN", "SONG_GAP_MIN", "SONG_LEN_MIN", "DEFAULT_BPM", "DEFAULT_CLICK", "FIRST_TIMECODE", "TIMECODE_STEP", "DEFAULT_FPS", "CREATE_SPLIT_MODE", "CREATE_RENAME_FROM_FILENAME", "CREATE_IMPORT_LOCK_ITEMS", "CREATE_AUTO_ROUTE"}
  },
  {
    name = "Export Setup",
    note = "Stored output/format/theme/include settings. Actual export engine comes later.",
    status = "SAVED ONLY",
    keys = {"EXPORT_OUTPUT_FOLDER", "EXPORT_FILE_FORMAT", "EXPORT_THEME", "EXPORT_INCLUDE_DIRECTOR", "EXPORT_INCLUDE_LIGHT", "EXPORT_INCLUDE_FOLLOW", "EXPORT_INCLUDE_SFX", "EXPORT_INCLUDE_LASER", "EXPORT_INCLUDE_VISUAL", "EXPORT_INCLUDE_MOTION", "EXPORT_INCLUDE_SOUND", "EXPORT_INCLUDE_CUSTOM", "MARKER_EXPORT_INCLUDE_DIRECTOR", "MARKER_EXPORT_INCLUDE_LIGHT", "MARKER_EXPORT_INCLUDE_FOLLOW", "MARKER_EXPORT_INCLUDE_SFX", "MARKER_EXPORT_INCLUDE_LASER", "MARKER_EXPORT_INCLUDE_VISUAL", "MARKER_EXPORT_INCLUDE_MOTION", "MARKER_EXPORT_INCLUDE_SOUND", "MARKER_EXPORT_INCLUDE_CUSTOM"}
  },
  {
    name = "Customization",
    note = "Brightness/palette and marker setup are saved. Full global skin application is scheduled for global polish.",
    status = "SAVED/PREVIEW",
    keys = {"UI_LANGUAGE", "UI_BRIGHTNESS", "UI_PALETTE_PACK", "MARKER_SETUP_ENABLE_DIRECTOR", "MARKER_SETUP_ENABLE_LIGHT", "MARKER_SETUP_ENABLE_FOLLOW", "MARKER_SETUP_ENABLE_SFX", "MARKER_SETUP_ENABLE_LASER", "MARKER_SETUP_ENABLE_VISUAL", "MARKER_SETUP_ENABLE_MOTION", "MARKER_SETUP_ENABLE_SOUND", "MARKER_SETUP_ENABLE_CUSTOM", "MARKER_SETUP_NAME_CUSTOM", "MARKER_SETUP_COLOR_DIRECTOR", "MARKER_SETUP_COLOR_LIGHT", "MARKER_SETUP_COLOR_FOLLOW", "MARKER_SETUP_COLOR_SFX", "MARKER_SETUP_COLOR_LASER", "MARKER_SETUP_COLOR_VISUAL", "MARKER_SETUP_COLOR_MOTION", "MARKER_SETUP_COLOR_SOUND", "MARKER_SETUP_COLOR_CUSTOM", "MARKER_SETUP_HOTKEY_DIRECTOR", "MARKER_SETUP_HOTKEY_LIGHT", "MARKER_SETUP_HOTKEY_FOLLOW", "MARKER_SETUP_HOTKEY_SFX", "MARKER_SETUP_HOTKEY_LASER", "MARKER_SETUP_HOTKEY_VISUAL", "MARKER_SETUP_HOTKEY_MOTION", "MARKER_SETUP_HOTKEY_SOUND", "MARKER_SETUP_HOTKEY_CUSTOM"}
  },
  {
    name = "Advanced",
    note = "Execution rules are saved. Health Check and safety enforcement rebuild comes in the dedicated function pass.",
    status = "SAVED ONLY",
    keys = {"ADV_TIMEBASE_SAFETY", "ADV_MASTER_SEND_SAFETY", "ADV_MIDI_OUTPUT_FORCE", "ADV_TC_OUTPUT_FORCE", "ADV_MARKER_DISPLAY_SAFETY", "ADV_LOCK_SAFETY"}
  }
}

function SETUP_CORE.key_exists(key)
  return DEFAULT_CONFIG[key] ~= nil
end

function SETUP_CORE.value_for(key)
  return tostring(CONFIG[key] or DEFAULT_CONFIG[key] or "")
end

function SETUP_CORE.module_counts(module)
  local total, known = 0, 0
  for _,key in ipairs(module.keys or {}) do
    total = total + 1
    if SETUP_CORE.key_exists(key) then known = known + 1 end
  end
  return total, known
end

function SETUP_CORE.build_audit_report()
  local lines = {}
  lines[#lines+1] = "ShowEngine Setup Audit"
  lines[#lines+1] = "Engine: "..tostring(APP.ENGINE_VERSION)
  lines[#lines+1] = ""
  for _,module in ipairs(SETUP_CORE.MODULES or {}) do
    local total, known = SETUP_CORE.module_counts(module)
    lines[#lines+1] = module.name.."  ["..module.status.."]"
    lines[#lines+1] = "  Keys: "..tostring(known).."/"..tostring(total).." registered"
    lines[#lines+1] = "  "..module.note
    lines[#lines+1] = ""
  end
  lines[#lines+1] = "Next function pass target: Setup values -> real project actions, then Health Check rebuild."
  return table.concat(lines, "\n")
end

function run_setup_audit_report()
  setup_audit_report = SETUP_CORE.build_audit_report()
  setup_audit_open = true
end

function render_setup_audit_popup()
  if setup_audit_open then reaper.ImGui_OpenPopup(ctx, "SETUP AUDIT") end
  local visible, open = reaper.ImGui_BeginPopupModal(ctx, "SETUP AUDIT", true, reaper.ImGui_WindowFlags_AlwaysAutoResize())
  if visible then
    reaper.ImGui_Text(ctx, setup_audit_report or "")
    reaper.ImGui_Separator(ctx)
    if reaper.ImGui_Button(ctx, "CLOSE", 120, 0) then
      setup_audit_open = false
      reaper.ImGui_CloseCurrentPopup(ctx)
    end
    reaper.ImGui_EndPopup(ctx)
  end
  if open == false then setup_audit_open = false end
end

local function setup_checkbox(label, key)
  local v = tostring(setup_draft[key] or "0") == "1"
  local changed, new_v = reaper.ImGui_Checkbox(ctx, label, v)
  if changed then setup_draft[key] = new_v and "1" or "0" end
end

local tc_mode = tonumber(reaper.GetExtState("HORPI_SHOWENGINE","TC_MODE")) or 2 -- 0=MIDI,1=SMPTE,2=BOTH

-- ===== Modes (REORDER / DELETE) =====
local reorder_mode = (reaper.GetExtState("HORPI_SHOWENGINE","REORDER_MODE") == "1")
local delete_mode  = (reaper.GetExtState("HORPI_SHOWENGINE","DELETE_MODE")  == "1")

local reorder_sel, reorder_order = {}, {}
local delete_sel,  delete_order  = {}, {}

-- ===== NEW SONG dialog defaults =====
local NS_DEF_TC_ON    = (reaper.GetExtState("HORPI_SHOWENGINE","NS_TC_ON")    ~= "0") -- default ON
local NS_DEF_BPM_ON   = (reaper.GetExtState("HORPI_SHOWENGINE","NS_BPM_ON")   ~= "0") -- default ON
local NS_DEF_CLICK_ON = (reaper.GetExtState("HORPI_SHOWENGINE","NS_CLICK_ON") ~= "0") -- default ON
local NS_DEF_TS       = (reaper.GetExtState("HORPI_SHOWENGINE","NS_TS") ~= "" and reaper.GetExtState("HORPI_SHOWENGINE","NS_TS") or "4/4")

local CLICK_OPTIONS = {"1/1","1/2","1/4","2/4","4/4","2/8","4/8","8/8","Custom [a/b]"}
local FPS_OPTIONS = {"23.976","24","25","29.97 DF","29.97 ND","30"}

local function combo_index_of(list, value, default_idx)
  for i, v in ipairs(list) do
    if v == value then return i - 1 end
  end
  return default_idx or 0
end

fps_label_to_chunk_values = function(label)
  label = tostring(label or "25")
  if label == "23.976" then return "23.976", 0 end
  if label == "24" or label == "24.00" then return "24", 0 end
  if label == "25" or label == "25.00" then return "25", 0 end
  if label == "29.97 DF" then return "29.97", 1 end
  if label == "29.97 ND" then return "29.97", 0 end
  if label == "30" or label == "30.00" then return "30", 0 end
  return "25", 0
end

fps_label_to_number = function(label)
  local rate = fps_label_to_chunk_values(label)
  return tonumber(rate) or 25
end

local function trim_text(value)
  return tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

local function parse_time_signature(ts_value)
  local ts_s = trim_text(ts_value ~= "" and ts_value or "4/4")
  local custom_a, custom_b = ts_s:match("^(%d+)%s*/%s*(%d+)$")
  if custom_a and custom_b then
    return tonumber(custom_a) or 4, tonumber(custom_b) or 4, ts_s
  elseif ts_s == "8/8" or ts_s == "8" or ts_s == "8-8" then
    return 8, 8, "8/8"
  elseif ts_s == "2/4" or ts_s == "2-4" then
    return 2, 4, "2/4"
  elseif ts_s == "4/8" or ts_s == "4-8" then
    return 4, 8, "4/8"
  elseif ts_s == "2/8" or ts_s == "2-8" then
    return 2, 8, "2/8"
  elseif ts_s == "1/1" then
    return 1, 1, "1/1"
  elseif ts_s == "1/2" then
    return 1, 2, "1/2"
  elseif ts_s == "1/4" then
    return 1, 4, "1/4"
  end
  return 4, 4, "4/4"
end

local function metadata_key(song_idx, field)
  return string.format("SONG_%03d_%s", tonumber(song_idx) or 0, tostring(field or "VALUE"))
end

local function set_project_metadata(key, value)
  reaper.SetProjExtState(0, "HORPI_SHOWENGINE", tostring(key), tostring(value or ""))
end

local function bool_to_flag(value)
  return value and "1" or "0"
end

local function read_song_core_values(pos, song_idx, fallback_name)
  local clean_name = strip_song_prefix(fallback_name or ("Song " .. tostring(song_idx)))

  local _, bpm, ts_num, ts_den = get_tempo_marker_exact(pos)
  local has_bpm = bpm ~= nil
  local bpm_value = has_bpm and tostring(math.floor((bpm or 120) * 100 + 0.5) / 100) or ""
  local ts_value = (ts_num and ts_den) and string.format("%d/%d", ts_num, ts_den) or "4/4"

  local tc_item = find_track_item_at_pos(TRACK_TC_MIDI, pos) or find_track_item_at_pos(TRACK_TC_SMPTE, pos)
  local tc_start = parse_tc_item_starttime(tc_item)
  local has_tc = tc_start ~= nil
  local fps_value = "25"
  local tc_value = has_tc and seconds_to_tc(tc_start, fps_label_to_number(fps_value)) or ""

  local click_item = find_track_item_at_pos(TRACK_CLICK, pos)
  local has_click = click_item ~= nil

  return {
    name = clean_name,
    bpm = bpm_value,
    time_signature = ts_value,
    tc = tc_value,
    fps = fps_value,
    has_bpm = has_bpm,
    has_tc = has_tc,
    has_click = has_click,
  }
end

sync_song_metadata = function(song_idx, pos, song_name, overrides)
  if not song_idx or not pos then return end
  local values = read_song_core_values(pos, song_idx, song_name)
  if overrides then
    for k, v in pairs(overrides) do values[k] = v end
  end

  set_project_metadata(metadata_key(song_idx, "INDEX"), song_idx)
  set_project_metadata(metadata_key(song_idx, "NAME"), values.name or "")
  set_project_metadata(metadata_key(song_idx, "BPM"), values.bpm or "")
  set_project_metadata(metadata_key(song_idx, "TIME_SIGNATURE"), values.time_signature or "4/4")
  set_project_metadata(metadata_key(song_idx, "TC"), values.tc or "")
  set_project_metadata(metadata_key(song_idx, "FPS"), values.fps or "25")
  set_project_metadata(metadata_key(song_idx, "BPM_ON"), bool_to_flag(values.has_bpm))
  set_project_metadata(metadata_key(song_idx, "TC_ON"), bool_to_flag(values.has_tc))
  set_project_metadata(metadata_key(song_idx, "CLICK_ON"), bool_to_flag(values.has_click))
end

sync_all_song_metadata = function()
  local songs = get_song_regions_sorted and get_song_regions_sorted() or {}
  set_project_metadata("SONG_COUNT", #songs)
  for _, song in ipairs(songs) do
    sync_song_metadata(song.idx, song.pos, song.name)
  end
end

local function delete_track_item_at_pos(track_name, pos)
  local tr = nil
  if track_name == TRACK_TC_MIDI then tr = find_track_by_role("TC_MIDI")
  elseif track_name == TRACK_TC_SMPTE then tr = find_track_by_role("TC_SMPTE")
  elseif track_name == TRACK_MIDI_CTRL then tr = find_track_by_role("MIDI_CTRL")
  elseif track_name == TRACK_CLICK then tr = find_track_by_role("CLICK")
  elseif track_name == TRACK_HD_AUDIO then tr = find_track_by_role("HD_AUDIO")
  elseif track_name == TRACK_DRUM_STEM then tr = find_track_by_role("DRUM_STEM")
  elseif track_name == TRACK_HD_AUDIO then tr = find_track_by_role("HD_AUDIO")
  elseif track_name == TRACK_DRUM_STEM then tr = find_track_by_role("DRUM_STEM")
  else tr = find_track_by_name(track_name) end
  if not tr then return false end
  for i = reaper.CountTrackMediaItems(tr)-1, 0, -1 do
    local it = reaper.GetTrackMediaItem(tr, i)
    local ipos = reaper.GetMediaItemInfo_Value(it, "D_POSITION")
    if math.abs(ipos - pos) < 0.0005 then
      reaper.DeleteTrackMediaItem(tr, it)
      return true
    end
  end
  return false
end

local function delete_tempo_marker_exact(pos)
  local cnt = reaper.CountTempoTimeSigMarkers(0)
  for i = cnt-1, 0, -1 do
    local rv, tpos = reaper.GetTempoTimeSigMarker(0, i)
    if rv and math.abs(tpos - pos) < 0.0005 then
      reaper.DeleteTempoTimeSigMarker(0, i)
      return true
    end
  end
  return false
end

local new_song_open = false
local ns_name, ns_bpm, ns_len, ns_tc, ns_ts, ns_fps = "", "120", "5", "", NS_DEF_TS, "25"
local ns_hd_file, ns_tc_file, ns_drum_file = "", "", ""
local ns_tc_on, ns_bpm_on, ns_click_on = NS_DEF_TC_ON, NS_DEF_BPM_ON, NS_DEF_CLICK_ON

local ns_keep_open = true

-- ===== EDIT SONG dialog state =====
local edit_song_open = false
local es_song_idx = nil
local es_name, es_bpm, es_tc, es_ts, es_fps = "", "", "", "4/4", "25"
local es_has_bpm, es_has_tc, es_has_click = false, false, false
local es_region_start, es_region_end = 0.0, 0.0


local function clear_reorder()
  reorder_sel, reorder_order = {}, {}
  last_reorder_click_idx = nil
  last_reorder_click_time = 0
end
local function clear_delete()
  delete_sel, delete_order = {}, {}
end

local function toggle_pick(map, order, idx)
  if map[idx] then
    map[idx] = nil
    local new = {}
    for _,v in ipairs(order) do if v ~= idx then new[#new+1]=v end end
    return new
  else
    map[idx] = true
    order[#order+1]=idx
    return order
  end
end


local function set_tc_mode(mode)
  if tc_mode == mode then
    tc_mode = -1
  else
    tc_mode = clamp(mode, 0, 2)
  end
  reaper.SetExtState("HORPI_SHOWENGINE","TC_MODE", tostring(tc_mode), true)
  local tr_midi  = find_track_by_role("TC_MIDI")
  local tr_smpte = find_track_by_role("TC_SMPTE")
  if not tr_midi and not tr_smpte then return end
  if tc_mode == -1 then
    if tr_midi then set_mute(tr_midi, 1) end
    if tr_smpte then set_mute(tr_smpte, 1) end
  elseif tc_mode == 0 then
    if tr_midi then set_mute(tr_midi, 0) end
    if tr_smpte then set_mute(tr_smpte, 1) end
  elseif tc_mode == 1 then
    if tr_midi then set_mute(tr_midi, 1) end
    if tr_smpte then set_mute(tr_smpte, 0) end
  else
    if tr_midi then set_mute(tr_midi, 0) end
    if tr_smpte then set_mute(tr_smpte, 0) end
  end
  reaper.TrackList_AdjustWindows(false)
  reaper.UpdateArrange()
end

local function toggle_midi_control()
  local tr = find_track_by_role("MIDI_CTRL")
  if not tr then return end
  set_mute(tr, get_mute(tr) == 0 and 1 or 0)
  reaper.TrackList_AdjustWindows(false)
  reaper.UpdateArrange()
end

local function toggle_click()
  local tr = find_track_by_role("CLICK")
  if not tr then return end
  set_mute(tr, get_mute(tr) == 0 and 1 or 0)
  reaper.TrackList_AdjustWindows(false)
  reaper.UpdateArrange()
end

-- =========================
-- NEW SONG / RENAME / NEXT / PREV
-- =========================


local function path_basename(path)
  path = tostring(path or "")
  if path == "" then return "" end
  return path:match("([^/\\]+)$") or path
end

local function media_source_length_seconds(path)
  if not path or path == "" or not reaper.PCM_Source_CreateFromFile then return nil end
  local src = reaper.PCM_Source_CreateFromFile(path)
  if not src then return nil end
  local len = nil
  if reaper.GetMediaSourceLength then
    len = ({reaper.GetMediaSourceLength(src)})[1]
  end
  if reaper.PCM_Source_Destroy then reaper.PCM_Source_Destroy(src) end
  return tonumber(len)
end

local function browse_media_file(title)
  local ok, file = reaper.GetUserFileNameForRead("", title or "Select media file", "")
  if ok and file and file ~= "" then return file end
  return nil
end

local function file_button(label_if_empty, current_path, id_suffix, width)
  current_path = tostring(current_path or "")
  local label = (current_path ~= "") and "DELETE" or label_if_empty
  id_suffix = tostring(id_suffix or label_if_empty or "file")
  width = tonumber(width) or 70
  -- Dear ImGui needs stable unique IDs when several buttons display the same visible text
  -- (FILE/DELETE appears in multiple Create Song rows).
  return reaper.ImGui_Button(ctx, label .. "##" .. id_suffix, width, 0)
end

local function import_media_file_to_track(path, role, pos)
  if not path or path == "" then return nil, "No file selected" end
  local tr = find_track_by_role(role)
  if not tr then return nil, "Missing target track for " .. tostring(role) end
  local before = reaper.CountTrackMediaItems(tr)
  select_only_track(tr)
  reaper.SetEditCurPos(pos or 0, false, false)
  local ok = reaper.InsertMedia(path, 0)
  local after = reaper.CountTrackMediaItems(tr)
  local it = nil
  if after > before then
    it = reaper.GetTrackMediaItem(tr, after - 1)
  else
    -- fallback: find closest imported-looking item at song start
    local best, best_d = nil, 1e18
    for i=0, after-1 do
      local cand = reaper.GetTrackMediaItem(tr, i)
      local ipos = reaper.GetMediaItemInfo_Value(cand, "D_POSITION")
      local d = math.abs((ipos or 0) - (pos or 0))
      if d < best_d then best_d = d; best = cand end
    end
    it = best
  end
  if it then
    reaper.SetMediaItemInfo_Value(it, "D_POSITION", pos or 0)
    reaper.UpdateItemInProject(it)
  end
  return it, nil
end

local function prefill_next_song_fields(keep_settings)
  local _, nm, nr = reaper.CountProjectMarkers(0)
  local max_song = 0
  for i=0, (nm+nr-1) do
    local rv, isrgn, _, _, _, id = reaper.EnumProjectMarkers(i)
    if rv and isrgn and id and id >= 1 and id < 100 and id > max_song then
      max_song = id
    end
  end
  local idx = max_song + 1
  ns_name = "Song "..idx
  ns_tc   = default_tc_for_index(idx)
  ns_hd_file, ns_tc_file, ns_drum_file = "", "", ""
  if not keep_settings then
    ns_bpm  = CONFIG.DEFAULT_BPM or "120"
    ns_len  = CONFIG.SONG_LEN_MIN or "5"
    ns_ts   = CONFIG.DEFAULT_CLICK or NS_DEF_TS
    ns_fps  = CONFIG.DEFAULT_FPS or "25"
    ns_tc_on    = NS_DEF_TC_ON
    ns_bpm_on   = NS_DEF_BPM_ON
    ns_click_on = NS_DEF_CLICK_ON
  end
end

local function get_song_region_by_index(idx)
  local _, nm, nr = reaper.CountProjectMarkers(0)
  for i=0, (nm+nr-1) do
    local rv, isrgn, pos, rgnend, name, id = reaper.EnumProjectMarkers(i)
    if rv and isrgn and id == idx then
      return pos, rgnend, name
    end
  end
  return nil, nil, nil
end

get_tempo_marker_exact = function(pos)
  local cnt = reaper.CountTempoTimeSigMarkers(0)
  for i=0, cnt-1 do
    local rv, tpos, _, _, bpm, ts_num, ts_den, lineartempo = reaper.GetTempoTimeSigMarker(0, i)
    if rv and math.abs(tpos - pos) < 0.0005 then
      return i, bpm, ts_num, ts_den, lineartempo
    end
  end
  return nil, nil, nil, nil, nil
end

parse_tc_item_starttime = function(item)
  if not item then return nil end
  local ok, chunk = reaper.GetItemStateChunk(item, "", false)
  if not ok then return nil end
  local v = chunk:match("STARTTIME%s+([%d%.%-]+)")
  if v then return tonumber(v) end
  return nil
end

seconds_to_tc = function(sec, fps)
  fps = fps or 25
  if not sec then return "" end
  if sec < 0 then sec = 0 end
  local hh = math.floor(sec / 3600)
  sec = sec - (hh * 3600)
  local mm = math.floor(sec / 60)
  sec = sec - (mm * 60)
  local ss = math.floor(sec)
  local ff = math.floor((sec - ss) * fps + 0.0001)
  if ff >= fps then ff = 0; ss = ss + 1 end
  if ss >= 60 then ss = 0; mm = mm + 1 end
  if mm >= 60 then mm = 0; hh = hh + 1 end
  return string.format("%02d:%02d:%02d:%02d", hh, mm, ss, ff)
end

find_track_item_at_pos = function(track_name, pos)
  local tr = nil
  if track_name == TRACK_TC_MIDI then tr = find_track_by_role("TC_MIDI")
  elseif track_name == TRACK_TC_SMPTE then tr = find_track_by_role("TC_SMPTE")
  elseif track_name == TRACK_MIDI_CTRL then tr = find_track_by_role("MIDI_CTRL")
  elseif track_name == TRACK_CLICK then tr = find_track_by_role("CLICK")
  elseif track_name == TRACK_HD_AUDIO then tr = find_track_by_role("HD_AUDIO")
  elseif track_name == TRACK_DRUM_STEM then tr = find_track_by_role("DRUM_STEM")
  else tr = find_track_by_name(track_name) end
  if not tr then return nil end
  for i=0, reaper.CountTrackMediaItems(tr)-1 do
    local it = reaper.GetTrackMediaItem(tr, i)
    local ipos = reaper.GetMediaItemInfo_Value(it, "D_POSITION")
    if math.abs(ipos - pos) < 0.0005 then
      return it
    end
  end
  return nil
end


local function get_best_edit_song_index()
  local idx = get_current_region_index()
  if idx then return idx end

  -- Fallback: nearest song region at or before cursor, otherwise first song
  local cur = reaper.GetCursorPosition()
  local songs = get_song_regions_sorted()
  local best = nil
  for _,s in ipairs(songs) do
    if s.pos <= cur + 0.000001 then best = s.id end
  end
  if best then return best end
  if #songs > 0 then return songs[1].id end
  return nil
end

local function open_edit_song_dialog()
  local idx = get_best_edit_song_index()
  if not idx then
    reaper.ShowMessageBox('Nincs szerkeszthető song a projektben.', 'Horpi', 0)
    return
  end
  local pos, rgnend, name = get_song_region_by_index(idx)
  if not pos then return end

  es_song_idx = idx
  es_region_start, es_region_end = pos, rgnend
  es_name = strip_song_prefix(name or "")

  local _, bpm, ts_num, ts_den = get_tempo_marker_exact(pos)
  es_has_bpm = bpm ~= nil
  es_bpm = es_has_bpm and tostring(math.floor((bpm or 120) * 100 + 0.5) / 100) or ""
  es_ts = (ts_num and ts_den) and string.format("%d/%d", ts_num, ts_den) or "4/4"

  local tc_item = find_track_item_at_pos(TRACK_TC_MIDI, pos) or find_track_item_at_pos(TRACK_TC_SMPTE, pos)
  local tc_start = parse_tc_item_starttime(tc_item)
  es_has_tc = tc_start ~= nil
  es_tc = es_has_tc and seconds_to_tc(tc_start, 25) or ""
  es_fps = "25"

  local click_item = find_track_item_at_pos(TRACK_CLICK, pos)
  es_has_click = click_item ~= nil

  edit_song_open = true
end


local function apply_edit_song()
  ensure_runtime_project_setup()
  if not es_song_idx then return end
  local pos, rgnend, oldname = get_song_region_by_index(es_song_idx)
  if not pos then return end
  local song_len = rgnend - pos

  local new_name = (es_name or ""):gsub("^%s+",""):gsub("%s+$","")
  if new_name == "" then new_name = "Song "..tostring(es_song_idx) end
  local full_name = string.format("%02d - %s", es_song_idx, new_name)

  reaper.Undo_BeginBlock()
  reaper.PreventUIRefresh(1)
  local _timeline_snap = capture_timeline_positions()

  -- rename song marker + region
  local _, nm, nr = reaper.CountProjectMarkers(0)
  for i=0, (nm+nr-1) do
    local rv, isrgn, mpos, mrgnend, _, idx = reaper.EnumProjectMarkers(i)
    if rv and idx == es_song_idx then
      reaper.SetProjectMarker2(0, idx, isrgn, mpos, mrgnend, full_name)
    end
  end

  -- BPM value is intentionally read-only in Edit mode.
  -- Time signature X/Y DOES belong to the song-start tempo marker, so update only ts_num/ts_den
  -- while preserving the existing BPM and the marker position.
  local ts_num, ts_den, normalized_ts = parse_time_signature(es_ts)
  local edit_timesig_changed = false
  if es_has_bpm then
    local _, existing_bpm, old_ts_num, old_ts_den, existing_linear = get_tempo_marker_exact(pos)
    local safe_bpm = tonumber(existing_bpm) or tonumber(es_bpm) or 120
    edit_timesig_changed = ((tonumber(old_ts_num) or 4) ~= (tonumber(ts_num) or 4)) or ((tonumber(old_ts_den) or 4) ~= (tonumber(ts_den) or 4))
    add_or_set_tempo_marker(pos, safe_bpm, ts_num, ts_den)
  end

  if es_has_tc then
    local tc_sec = parse_tc_to_seconds((es_tc or ""):gsub("^%s+",""):gsub("%s+$",""), fps_label_to_number(es_fps))
    if not tc_sec then tc_sec = parse_tc_to_seconds((es_tc ~= "" and es_tc or default_tc_for_index(es_song_idx)), fps_label_to_number(es_fps)) or 0 end
    local midi_it = find_track_item_at_pos(TRACK_TC_MIDI, pos)
    local smpte_it = find_track_item_at_pos(TRACK_TC_SMPTE, pos)
    if not midi_it then
      local tr_midi = find_track_by_role("TC_MIDI")
      midi_it = insert_generator_item(tr_midi, ACT_INSERT_TIMECODE_GEN, pos, song_len)
    end
    if not smpte_it then
      local tr_smpte = find_track_by_role("TC_SMPTE")
      smpte_it = insert_generator_item(tr_smpte, ACT_INSERT_TIMECODE_GEN, pos, song_len)
    end
    if midi_it then configure_tc_item(midi_it, tc_sec, 2, es_fps); set_item_pos_len(midi_it, pos, song_len) end
    if smpte_it then configure_tc_item(smpte_it, tc_sec, 0, es_fps); set_item_pos_len(smpte_it, pos, song_len) end
  else
    delete_track_item_at_pos(TRACK_TC_MIDI, pos)
    delete_track_item_at_pos(TRACK_TC_SMPTE, pos)
  end

  if es_has_click and es_has_bpm then
    local click_it = find_track_item_at_pos(TRACK_CLICK, pos)
    if not click_it then
      local tr_click = find_track_by_role("CLICK")
      click_it = insert_generator_item(tr_click, ACT_INSERT_CLICK_SOURCE, pos, song_len)
    end
    if click_it then set_item_pos_len(click_it, pos, song_len) end
  else
    delete_track_item_at_pos(TRACK_CLICK, pos)
  end

  sync_song_metadata(es_song_idx, pos, full_name, {
    name = new_name,
    bpm = es_has_bpm and tostring(clamp(tonumber(es_bpm) or 120, 20, 400)) or "",
    time_signature = normalized_ts,
    tc = es_has_tc and trim_text(es_tc ~= "" and es_tc or default_tc_for_index(es_song_idx)) or "",
    fps = es_fps or "25",
    has_bpm = es_has_bpm,
    has_tc = es_has_tc,
    has_click = es_has_click and es_has_bpm,
  })

  if edit_timesig_changed then
    restore_tempo_markers_after_edit_timesig(_timeline_snap, pos, ts_num, ts_den)
  end
  restore_items_and_markers_from_snapshot(_timeline_snap)
  -- Safe final pass: keep TC/Click generators exactly region-long.
  -- Function is defined after track helpers, unlike broken v0.2.4 regression.
  force_song_generator_lengths(pos, song_len, es_has_tc, es_has_click and es_has_bpm)
  apply_timebase_safety()
  reaper.PreventUIRefresh(-1)
  reaper.Undo_EndBlock("Horpi - EDIT SONG", -1)
  reaper.UpdateArrange()
end

local function song_builder_dialog()
  prefill_next_song_fields(false)
  ns_keep_open = true
  new_song_open = true
end

local function save_newsong_defaults()
  reaper.SetExtState("HORPI_SHOWENGINE","NS_TC_ON",    ns_tc_on and "1" or "0", true)
  reaper.SetExtState("HORPI_SHOWENGINE","NS_BPM_ON",   ns_bpm_on and "1" or "0", true)
  reaper.SetExtState("HORPI_SHOWENGINE","NS_CLICK_ON", ns_click_on and "1" or "0", true)
  reaper.SetExtState("HORPI_SHOWENGINE","NS_TS",       ns_ts or "4/4", true)

  NS_DEF_TC_ON    = ns_tc_on
  NS_DEF_BPM_ON   = ns_bpm_on
  NS_DEF_CLICK_ON = ns_click_on
  NS_DEF_TS       = ns_ts or "4/4"
end


local function create_song_from_dialog()
  ensure_runtime_project_setup()
  -- determine index again in case project changed while dialog open
  local _, nm, nr = reaper.CountProjectMarkers(0)
  local max_song = 0
  for i=0, (nm+nr-1) do
    local rv, isrgn, _, _, _, id = reaper.EnumProjectMarkers(i)
    if rv and isrgn and id and id >= 1 and id < 100 and id > max_song then
      max_song = id
    end
  end
  local idx = max_song + 1

  local name = (ns_name or ""):gsub("^%s+",""):gsub("%s+$","")
  local bpm = tonumber(ns_bpm) or 120
  local hd_len_sec = media_source_length_seconds(ns_hd_file)
  local len_min = tonumber(ns_len) or 5
  if hd_len_sec and hd_len_sec > 0 then len_min = hd_len_sec / 60.0 end
  bpm = clamp(bpm, 20, 400)
  len_min = clamp(len_min, 1, 240)

  local ts_num, ts_den, normalized_ts = parse_time_signature(ns_ts)

  local tc_s = (ns_tc or ""):gsub("^%s+",""):gsub("%s+$","")
  local tc_sec = parse_tc_to_seconds(tc_s, fps_label_to_number(ns_fps))
  if not tc_sec then tc_sec = (5*60) end

  local display_name = string.format("%02d - %s", idx, (name ~= "" and name or ("Song "..idx)))

  local GAP = cfg_num("SONG_GAP_MIN", 5, 0, 240) * 60.0
  local last_id, last_end = -1, 0.0
  for i=0, (nm+nr-1) do
    local rv, isrgn, pos, rgnend, _, id = reaper.EnumProjectMarkers(i)
    if rv and isrgn and id and id > last_id then
      last_id, last_end = id, rgnend
    end
  end

  local raw_start = (last_end > 0.000001) and (last_end + GAP) or GAP
  local start_pos
  if last_end <= 0.000001 then
    -- First song must be exactly 00:05:00.00, independent from current grid/tempo display.
    start_pos = cfg_num("FIRST_START_MIN", 5, 0, 240) * 60.0
  else
    start_pos = reaper.SnapToGrid(0, raw_start)
    local guard = 0
    while start_pos < raw_start and guard < 2000 do
      raw_start = raw_start + 1.0
      start_pos = reaper.SnapToGrid(0, raw_start)
      guard = guard + 1
    end
  end

  local end_pos = start_pos + (len_min * 60.0)
  local song_len = end_pos - start_pos

  reaper.Undo_BeginBlock()
  reaper.PreventUIRefresh(1)

  reaper.AddProjectMarker2(0, true,  start_pos, end_pos, display_name, idx, 0)
  reaper.AddProjectMarker2(0, false, start_pos, 0,       display_name, idx, 0)

  if ns_bpm_on then
    add_or_set_tempo_marker(start_pos, bpm, ts_num, ts_den)
  end

  -- Optional media imports from Create Song rows.
  if ns_hd_file ~= "" then
    import_media_file_to_track(ns_hd_file, "HD_AUDIO", start_pos)
  end

  if ns_tc_on then
    local tr_midi  = find_track_by_role("TC_MIDI")
    local it_midi  = insert_generator_item(tr_midi, ACT_INSERT_TIMECODE_GEN, start_pos, song_len)
    if it_midi then configure_tc_item(it_midi, tc_sec, 2, ns_fps) end

    if ns_tc_file ~= "" then
      import_media_file_to_track(ns_tc_file, "TC_SMPTE", start_pos)
    else
      local tr_smpte = find_track_by_role("TC_SMPTE")
      local it_smpte = insert_generator_item(tr_smpte, ACT_INSERT_TIMECODE_GEN, start_pos, song_len)
      if it_smpte then configure_tc_item(it_smpte, tc_sec, 0, ns_fps) end
    end
  end

  if ns_click_on and ns_bpm_on then
    local tr_click = find_track_by_role("CLICK")
    insert_generator_item(tr_click, ACT_INSERT_CLICK_SOURCE, start_pos, song_len)
  end
  if ns_drum_file ~= "" then
    import_media_file_to_track(ns_drum_file, "DRUM_STEM", start_pos)
  end

  sync_song_metadata(idx, start_pos, display_name, {
    name = name ~= "" and name or ("Song " .. tostring(idx)),
    bpm = ns_bpm_on and tostring(bpm) or "",
    time_signature = normalized_ts,
    tc = ns_tc_on and (tc_s ~= "" and tc_s or seconds_to_tc(tc_sec, fps_label_to_number(ns_fps))) or "",
    fps = ns_fps or "25",
    has_bpm = ns_bpm_on,
    has_tc = ns_tc_on,
    has_click = ns_click_on and ns_bpm_on,
  })
  sync_all_song_metadata()

  apply_timebase_safety()
  reaper.PreventUIRefresh(-1)
  reaper.Undo_EndBlock("Horpi - NEW SONG", -1)
  reaper.UpdateArrange()
end



local function render_new_song_modal()
  if not new_song_open then return end

  local flags = reaper.ImGui_WindowFlags_NoCollapse()
  local open = true
  if reaper.ImGui_SetNextWindowSize then
    reaper.ImGui_SetNextWindowSize(ctx, math.max(ROW_W_TOTAL + 22, 610), 0, reaper.ImGui_Cond_Always())
  end
  local visible; visible, open = reaper.ImGui_Begin(ctx, 'NEW SONG', open, flags)
  if not open then new_song_open = false end
  if visible then
    local modal_w = math.max(ROW_W_TOTAL - 12, 570)
    local col1_w = 150
    local col2_w = 34
    local col3_w = modal_w - col1_w - col2_w - (SPACING * 2)
    if col3_w < 140 then col3_w = 140 end

    local file_col_w = 92
    col3_w = col3_w - file_col_w - SPACING
    if col3_w < 140 then col3_w = 140 end
    if reaper.ImGui_BeginTable(ctx, "ns_tbl", 4, reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx, "Field", reaper.ImGui_TableColumnFlags_WidthFixed(), col1_w)
      reaper.ImGui_TableSetupColumn(ctx, "OnOff", reaper.ImGui_TableColumnFlags_WidthFixed(), col2_w)
      reaper.ImGui_TableSetupColumn(ctx, "Value", reaper.ImGui_TableColumnFlags_WidthFixed(), col3_w)
      reaper.ImGui_TableSetupColumn(ctx, "File", reaper.ImGui_TableColumnFlags_WidthFixed(), file_col_w)

      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx, 0); reaper.ImGui_Text(ctx, "Name")
      reaper.ImGui_TableSetColumnIndex(ctx, 1); reaper.ImGui_Text(ctx, "")
      reaper.ImGui_TableSetColumnIndex(ctx, 2)
      local _; _, ns_name = reaper.ImGui_InputText(ctx, "##ns_name", ns_name or "", 256)
      reaper.ImGui_TableSetColumnIndex(ctx, 3); reaper.ImGui_Text(ctx, "")

      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx, 0); reaper.ImGui_Text(ctx, "HD Length (min)")
      reaper.ImGui_TableSetColumnIndex(ctx, 1); reaper.ImGui_Text(ctx, "")
      reaper.ImGui_TableSetColumnIndex(ctx, 2)
      if ns_hd_file ~= "" then reaper.ImGui_BeginDisabled(ctx) end
      local _2; _, ns_len = reaper.ImGui_InputText(ctx, "##ns_len", ns_len or "5", 32)
      if ns_hd_file ~= "" then
        reaper.ImGui_EndDisabled(ctx)
        local flen = media_source_length_seconds(ns_hd_file)
        if flen then reaper.ImGui_SameLine(ctx); reaper.ImGui_Text(ctx, string.format("%.2f min", flen/60.0)) end
      end
      reaper.ImGui_TableSetColumnIndex(ctx, 3)
      if file_button("FILE", ns_hd_file, "ns_hd_file", 88) then
        if ns_hd_file ~= "" then ns_hd_file = "" else ns_hd_file = browse_media_file("Select HD / main audio file") or ns_hd_file end
      end

      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx, 0); reaper.ImGui_Text(ctx, "Timecode")
      reaper.ImGui_TableSetColumnIndex(ctx, 1)
      local _3; _3, ns_tc_on = reaper.ImGui_Checkbox(ctx, "##ns_tc_on", ns_tc_on)
      reaper.ImGui_TableSetColumnIndex(ctx, 2)
      if not ns_tc_on then reaper.ImGui_BeginDisabled(ctx) end
      local tc_w = math.floor(col3_w * 0.58)
      local fps_w = col3_w - tc_w - SPACING
      local _4; _4, ns_tc = reaper.ImGui_InputText(ctx, "##ns_tc", ns_tc or "", 32)
      reaper.ImGui_SameLine(ctx)
      local current_fps = combo_index_of(FPS_OPTIONS, ns_fps, 2)
      local changed_fps, new_fps_idx = reaper.ImGui_Combo(ctx, "##ns_fps▼", current_fps, table.concat(FPS_OPTIONS, "\0") .. "\0\0")
      if changed_fps then ns_fps = FPS_OPTIONS[new_fps_idx+1] end
      if not ns_tc_on then reaper.ImGui_EndDisabled(ctx) end
      reaper.ImGui_TableSetColumnIndex(ctx, 3)
      if not ns_tc_on then reaper.ImGui_BeginDisabled(ctx) end
      if file_button("FILE", ns_tc_file, "ns_tc_file", 88) then
        if ns_tc_file ~= "" then ns_tc_file = "" else ns_tc_file = browse_media_file("Select timecode audio file") or ns_tc_file end
      end
      if not ns_tc_on then reaper.ImGui_EndDisabled(ctx) end

      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx, 0); reaper.ImGui_Text(ctx, "BPM / Click")
      reaper.ImGui_TableSetColumnIndex(ctx, 1)
      local _5; _5, ns_bpm_on = reaper.ImGui_Checkbox(ctx, "##ns_bpm_on", ns_bpm_on)
      reaper.ImGui_TableSetColumnIndex(ctx, 2)
      if not ns_bpm_on then
        ns_click_on = false
        reaper.ImGui_BeginDisabled(ctx)
      end
      local bpm_w = 52
      local click_toggle_w = 22
      local _6; _6, ns_bpm = reaper.ImGui_InputText(ctx, "##ns_bpm", ns_bpm or "120", 16)
      reaper.ImGui_SameLine(ctx)
      local _7; _7, ns_click_on = reaper.ImGui_Checkbox(ctx, "##ns_click_on", ns_click_on)
      reaper.ImGui_SameLine(ctx)
      if not ns_click_on then reaper.ImGui_BeginDisabled(ctx) end
      local current = combo_index_of(CLICK_OPTIONS, ns_ts, 4)
      local changed, new_idx = reaper.ImGui_Combo(ctx, "##ns_ts▼", current, table.concat(CLICK_OPTIONS, "\0") .. "\0\0")
      if changed then
        local picked = CLICK_OPTIONS[new_idx+1]
        if picked == "Custom [a/b]" then
          local ok, val = reaper.GetUserInputs("Custom Click", 1, "Signature a/b", ns_ts ~= "" and ns_ts or "7/8")
          if ok and val and val:match("^%d+%s*/%s*%d+$") then
            ns_ts = val
          end
        else
          ns_ts = picked
        end
      end
      if not ns_click_on then reaper.ImGui_EndDisabled(ctx) end
      if not ns_bpm_on then reaper.ImGui_EndDisabled(ctx) end
      reaper.ImGui_TableSetColumnIndex(ctx, 3)
      if file_button("DRUM", ns_drum_file, "ns_drum_file", 88) then
        if ns_drum_file ~= "" then ns_drum_file = "" else ns_drum_file = browse_media_file("Select drum stem file") or ns_drum_file end
      end

      reaper.ImGui_EndTable(ctx)
    end

    reaper.ImGui_Separator(ctx)

    local btn_w = math.floor((modal_w - (SPACING * 3)) / 4)
    push_button_color(C_BLUE)
    if reaper.ImGui_Button(ctx, "SAVE DEFAULT", btn_w, 0) then
      save_newsong_defaults()
    end
    pop_button_color()
    reaper.ImGui_SameLine(ctx)

    push_button_color(C_GREEN)
    if reaper.ImGui_Button(ctx, "CREATE + EXIT", btn_w, 0) then
      create_song_from_dialog()
      new_song_open = false
    end
    pop_button_color()
    reaper.ImGui_SameLine(ctx)

    push_button_color(C_GREEN)
    if reaper.ImGui_Button(ctx, "CREATE + NEXT", btn_w, 0) then
      create_song_from_dialog()
      prefill_next_song_fields(true)
    end
    pop_button_color()
    reaper.ImGui_SameLine(ctx)

    push_button_color(C_RED)
    if reaper.ImGui_Button(ctx, "EXIT", btn_w, 0) then
      new_song_open = false
    end
    pop_button_color()

    reaper.ImGui_End(ctx)
  end
end


local function load_edit_song_by_index(idx)
  if not idx then return end
  local old_cursor = reaper.GetCursorPosition()
  goto_index(idx)
  open_edit_song_dialog()
  reaper.SetEditCurPos(old_cursor, false, false)
end

local function edit_song_step(delta)
  if not es_song_idx then return end
  local order = get_active_logical_song_order()
  if #order == 0 then return end
  for i,idx in ipairs(order) do
    if idx == es_song_idx then
      local new_i = i + delta
      if new_i < 1 then new_i = #order end
      if new_i > #order then new_i = 1 end
      load_edit_song_by_index(order[new_i])
      return
    end
  end
  load_edit_song_by_index(order[1])
end

local function render_edit_song_modal()
  if not edit_song_open then return end

  local flags = reaper.ImGui_WindowFlags_NoCollapse()
  local open = true
  if reaper.ImGui_SetNextWindowSize then
    reaper.ImGui_SetNextWindowSize(ctx, ROW_W_TOTAL + 22, 0, reaper.ImGui_Cond_Always())
  end
  local visible; visible, open = reaper.ImGui_Begin(ctx, 'EDIT SONG', open, flags)
  if not open then edit_song_open = false end
  if visible then
    local modal_w = ROW_W_TOTAL - 12
    local col1_w = 178
    local col2_w = 42
    local col3_w = modal_w - col1_w - col2_w - (SPACING * 2)
    if col3_w < 140 then col3_w = 140 end

    if reaper.ImGui_BeginTable(ctx, "es_tbl", 3, reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx, "Field", reaper.ImGui_TableColumnFlags_WidthFixed(), col1_w)
      reaper.ImGui_TableSetupColumn(ctx, "OnOff", reaper.ImGui_TableColumnFlags_WidthFixed(), col2_w)
      reaper.ImGui_TableSetupColumn(ctx, "Value", reaper.ImGui_TableColumnFlags_WidthFixed(), col3_w)

      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx, 0); reaper.ImGui_Text(ctx, "Name")
      reaper.ImGui_TableSetColumnIndex(ctx, 1); reaper.ImGui_Text(ctx, "")
      reaper.ImGui_TableSetColumnIndex(ctx, 2)
      local _; _, es_name = reaper.ImGui_InputText(ctx, "##es_name", es_name or "", 256)

      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx, 0); reaper.ImGui_Text(ctx, "Timecode")
      reaper.ImGui_TableSetColumnIndex(ctx, 1)
      local _1; _1, es_has_tc = reaper.ImGui_Checkbox(ctx, "##es_tc_on", es_has_tc)
      reaper.ImGui_TableSetColumnIndex(ctx, 2)
      if not es_has_tc then reaper.ImGui_BeginDisabled(ctx) end
      local _2; _2, es_tc = reaper.ImGui_InputText(ctx, "##es_tc", es_tc or "", 32)
      reaper.ImGui_SameLine(ctx)
      local current_fps = combo_index_of(FPS_OPTIONS, es_fps, 2)
      local changed_fps, new_fps_idx = reaper.ImGui_Combo(ctx, "##es_fps▼", current_fps, table.concat(FPS_OPTIONS, "\0") .. "\0\0")
      if changed_fps then es_fps = FPS_OPTIONS[new_fps_idx+1] end
      if not es_has_tc then reaper.ImGui_EndDisabled(ctx) end

      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx, 0); reaper.ImGui_Text(ctx, "BPM / Click")
      reaper.ImGui_TableSetColumnIndex(ctx, 1)
      reaper.ImGui_BeginDisabled(ctx)
      local _3; _3, es_has_bpm = reaper.ImGui_Checkbox(ctx, "##es_bpm_on_readonly", es_has_bpm)
      reaper.ImGui_EndDisabled(ctx)
      if not es_has_bpm then es_has_click = false end
      reaper.ImGui_TableSetColumnIndex(ctx, 2)
      if es_has_bpm then
        reaper.ImGui_Text(ctx, es_bpm ~= "" and es_bpm or "120")
      else
        reaper.ImGui_Text(ctx, "-")
      end
      reaper.ImGui_SameLine(ctx)
      if not es_has_bpm then reaper.ImGui_BeginDisabled(ctx) end
      local _4; _4, es_has_click = reaper.ImGui_Checkbox(ctx, "##es_click_on", es_has_click)
      if not es_has_bpm then reaper.ImGui_EndDisabled(ctx) end
      reaper.ImGui_SameLine(ctx)
      if not es_has_click or not es_has_bpm then reaper.ImGui_BeginDisabled(ctx) end
      local current = combo_index_of(CLICK_OPTIONS, es_ts, 4)
      local changed, new_idx = reaper.ImGui_Combo(ctx, "##es_ts▼", current, table.concat(CLICK_OPTIONS, "\0") .. "\0\0")
      if changed then
        local picked = CLICK_OPTIONS[new_idx+1]
        if picked == "Custom [a/b]" then
          local ok, val = reaper.GetUserInputs("Custom Click", 1, "Signature a/b", es_ts ~= "" and es_ts or "7/8")
          if ok and val and val:match("^%d+%s*/%s*%d+$") then
            es_ts = val
          end
        else
          es_ts = picked
        end
      end
      if not es_has_click or not es_has_bpm then reaper.ImGui_EndDisabled(ctx) end

      reaper.ImGui_EndTable(ctx)
    end

    reaper.ImGui_Separator(ctx)
    local nav_w = math.floor((modal_w - SPACING) / 2)
    push_button_color(C_NEXT)
    if reaper.ImGui_Button(ctx, "PREV SONG", nav_w, 0) then
      edit_song_step(-1)
    end
    pop_button_color()
    reaper.ImGui_SameLine(ctx)
    push_button_color(C_NEXT)
    if reaper.ImGui_Button(ctx, "NEXT SONG", nav_w, 0) then
      edit_song_step(1)
    end
    pop_button_color()

    local btn_w = math.floor((modal_w - (SPACING * 2)) / 3)

    push_button_color(C_GREEN)
    if reaper.ImGui_Button(ctx, "APPLY", btn_w, 0) then
      apply_edit_song()
    end
    pop_button_color()
    reaper.ImGui_SameLine(ctx)

    push_button_color(C_GREEN)
    if reaper.ImGui_Button(ctx, "APPLY + EXIT", btn_w, 0) then
      apply_edit_song()
      edit_song_open = false
    end
    pop_button_color()
    reaper.ImGui_SameLine(ctx)

    push_button_color(C_RED)
    if reaper.ImGui_Button(ctx, "EXIT", btn_w, 0) then
      edit_song_open = false
    end
    pop_button_color()

    reaper.ImGui_End(ctx)
  end
end

local function rename_song_dialog()
  local ret, csv = reaper.GetUserInputs("RENAME SONG", 2, "Song number (N),New name", "1,New Song Name")
  if not ret then return end
  local n_s, new_name = csv:match("^(.-),(.*)$")
  local n = tonumber(n_s)
  if not n or n < 1 then return end
  n = math.floor(n)
  new_name = (new_name or ""):gsub("^%s+",""):gsub("%s+$","")
  if new_name == "" then return end

  -- update both marker and region with index n (if present)
  local _, nm, nr = reaper.CountProjectMarkers(0)
  local found = false
  for i=0, (nm+nr-1) do
    local rv, isrgn, pos, rgnend, name, idx = reaper.EnumProjectMarkers(i)
    if rv and idx == n then
      reaper.SetProjectMarker2(0, idx, isrgn, pos, rgnend, new_name)
      found = true
    end
  end
  if found then reaper.UpdateArrange() end
end

local function next_region()
  local active = get_current_region_index()
  local order = get_active_logical_song_order()
  if #order == 0 then return end
  if not active then goto_index(order[1]); return end
  for i,idx in ipairs(order) do
    if idx == active then
      local next_idx = order[i+1]
      if next_idx then goto_index(next_idx) end
      return
    end
  end
  goto_index(order[1])
end

local function prev_region()
  local active = get_current_region_index()
  local order = get_active_logical_song_order()
  if #order == 0 then return end
  if not active then goto_index(order[#order]); return end
  for i,idx in ipairs(order) do
    if idx == active then
      local prev_idx = order[i-1]
      if prev_idx then goto_index(prev_idx) end
      return
    end
  end
  goto_index(order[#order])
end


local function add_cue_marker_region_numbered(group_id)
  -- Region-based cue marker index: Region N -> 301,302,... (no prompt, empty name).
  -- v0.4.0: selected marker group affects marker color and future export type metadata.
  -- The project marker ID stays song-number based, because Horpi's workflow depends on cue numbers.
  local group = get_marker_group_by_id(group_id or active_marker_group_id)
  local cur = reaper.GetCursorPosition()
  local _, nm, nr = reaper.CountProjectMarkers(0)

  local region_idx = nil
  for i=0, (nm+nr-1) do
    local rv, isrgn, pos, rgnend, _, idx = reaper.EnumProjectMarkers(i)
    if rv and isrgn and cur >= pos and cur < rgnend then
      region_idx = idx
      break
    end
  end
  if not region_idx then return end

  -- Final cue numbering idea: song number + marker group number + cue index.
  -- Song 40 / group 1 / cue 1 = 40101; Song 40 / group 2 / cue 1 = 40201.
  -- Formula: song*1000 + group*100 + cue_index, with 99 cues per marker group/song.
  local base = (region_idx * 1000) + ((tonumber(group.id) or 1) * 100)
  local used = {}
  for i=0, (nm+nr-1) do
    local rv, isrgn, _, _, _, idx = reaper.EnumProjectMarkers(i)
    if rv and (not isrgn) and idx and idx > base and idx < (base + 100) then
      used[idx] = true
    end
  end

  local new_idx = nil
  for k=1,99 do
    local cand = base + k
    if not used[cand] then new_idx = cand; break end
  end
  if not new_idx then return end

  reaper.Undo_BeginBlock()
  local color = marker_group_color(group)
  reaper.AddProjectMarker2(0, false, cur, 0, "", new_idx, color)
  -- Store marker-type metadata by project marker number. This is intentionally separate from marker name.
  reaper.SetProjExtState(0, "HORPI_SHOWENGINE_MARKER_TYPES", tostring(new_idx), tostring(group.id))
  reaper.Undo_EndBlock("Horpi - Add "..tostring(group.name).." Marker "..tostring(new_idx), -1)
  marker_page_message = "Added "..tostring(group.name).." marker #"..tostring(new_idx)
  reaper.UpdateArrange()
end


-- =========================
-- UI Helpers
-- =========================
push_button_color = function(bg)
  reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_Button(), bg)
  reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_ButtonHovered(), bg)
  reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_ButtonActive(), bg)
  reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_Text(), C_TEXT)
end
pop_button_color = function()
  reaper.ImGui_PopStyleColor(ctx, 4)
end

local function ctrl_button(txt, bg, w, h, action, label)
  push_button_color(bg)
  local pressed = reaper.ImGui_Button(ctx, txt, w, h)
  pop_button_color()
  if pressed and action then safe_call(action, label or txt) end
end

local function split_csv_numbers(csv)
  local out, seen = {}, {}
  for token in tostring(csv or ""):gmatch("[^,]+") do
    local n = tonumber(token)
    if n and not seen[n] then out[#out+1] = n; seen[n] = true end
  end
  return out
end

local function join_csv_numbers(list)
  local t = {}
  for _,n in ipairs(list or {}) do t[#t+1] = tostring(n) end
  return table.concat(t, ",")
end

function get_physical_song_indices()
  local _, nm, nr = reaper.CountProjectMarkers(0)
  local seen = {}
  for i=0, (nm+nr-1) do
    local rv, isrgn, _, _, name, idx = reaper.EnumProjectMarkers(i)
    if rv and isrgn and idx and idx >= 1 then
      local nm_trim = (name or ""):gsub("^%s+",""):gsub("%s+$","")
      if nm_trim ~= "" then seen[idx] = true end
    end
  end
  local list = {}
  for k,_ in pairs(seen) do list[#list+1] = k end
  table.sort(list)
  return list
end

function get_logical_song_order()
  local physical = get_physical_song_indices()
  local exists = {}
  for _,idx in ipairs(physical) do exists[idx] = true end

  local order = split_csv_numbers(reaper.GetExtState("HORPI_SHOWENGINE", "SETLIST_ORDER"))
  local out, used = {}, {}
  for _,idx in ipairs(order) do
    if exists[idx] and not used[idx] then out[#out+1] = idx; used[idx] = true end
  end
  for _,idx in ipairs(physical) do
    if not used[idx] then out[#out+1] = idx; used[idx] = true end
  end
  return out
end

function save_logical_song_order(order)
  reaper.SetExtState("HORPI_SHOWENGINE", "SETLIST_ORDER", join_csv_numbers(order or {}), true)
end

local function get_passive_song_set()
  local set = {}
  for _,idx in ipairs(split_csv_numbers(reaper.GetExtState("HORPI_SHOWENGINE", "PASSIVE_SONGS"))) do
    set[idx] = true
  end
  return set
end

local function save_passive_song_set(set)
  local list = {}
  for idx,v in pairs(set or {}) do if v then list[#list+1] = idx end end
  table.sort(list)
  reaper.SetExtState("HORPI_SHOWENGINE", "PASSIVE_SONGS", join_csv_numbers(list), true)
end

local function is_song_passive(idx)
  return get_passive_song_set()[idx] == true
end

local function toggle_passive_song(idx)
  local set = get_passive_song_set()
  set[idx] = not set[idx]
  save_passive_song_set(set)
  -- Remove passive songs from current reorder pick state to avoid mixed meaning.
  reorder_sel[idx] = nil
  local cleaned = {}
  for _,v in ipairs(reorder_order or {}) do if v ~= idx then cleaned[#cleaned+1] = v end end
  reorder_order = cleaned
end

function get_active_logical_song_order()
  local passive = get_passive_song_set()
  local out = {}
  for _,idx in ipairs(get_logical_song_order()) do
    if not passive[idx] then out[#out+1] = idx end
  end
  return out
end

local function collect_existing_song_indices()
  local logical = get_logical_song_order()
  local passive = get_passive_song_set()
  local list = {}
  for _,idx in ipairs(logical) do if not passive[idx] then list[#list+1] = idx end end
  for _,idx in ipairs(logical) do if passive[idx] then list[#list+1] = idx end end
  if #list > SONGS_CAP then
    local capped = {}
    for i=1, SONGS_CAP do capped[i] = list[i] end
    return capped
  end
  return list
end

-- ===== Timeline helpers for DELETE/REORDER =====
get_song_regions_sorted = function()
  local _, nm, nr = reaper.CountProjectMarkers(0)
  local songs = {}
  for i=0,(nm+nr-1) do
    local rv, isrgn, pos, rgnend, name, id = reaper.EnumProjectMarkers(i)
    if rv and isrgn and id and id >= 1 then
      local nm_trim = (name or ""):gsub("^%s+",""):gsub("%s+$","")
      if nm_trim ~= "" then
        songs[#songs+1] = {id=id, pos=pos, rgnend=rgnend, name=nm_trim}
      end
    end
  end
  table.sort(songs, function(a,b) return a.pos < b.pos end)
  return songs
end

local function split_items_at_edges(start_pos, end_pos)
  for ti=0, reaper.CountTracks(0)-1 do
    local tr = reaper.GetTrack(0, ti)
    for ii=reaper.CountTrackMediaItems(tr)-1,0,-1 do
      local it = reaper.GetTrackMediaItem(tr, ii)
      local ipos = reaper.GetMediaItemInfo_Value(it, "D_POSITION")
      local ilen = reaper.GetMediaItemInfo_Value(it, "D_LENGTH")
      local iend = ipos + ilen
      if ipos < start_pos and iend > start_pos + 0.000001 then
        reaper.SplitMediaItem(it, start_pos)
      end
      if ipos < end_pos and iend > end_pos + 0.000001 then
        reaper.SplitMediaItem(it, end_pos)
      end
    end
  end
end

local function delete_items_overlapping(start_pos, end_pos)
  for ti=0, reaper.CountTracks(0)-1 do
    local tr = reaper.GetTrack(0, ti)
    for ii=reaper.CountTrackMediaItems(tr)-1,0,-1 do
      local it = reaper.GetTrackMediaItem(tr, ii)
      local ipos = reaper.GetMediaItemInfo_Value(it, "D_POSITION")
      local ilen = reaper.GetMediaItemInfo_Value(it, "D_LENGTH")
      local iend = ipos + ilen
      if (ipos < end_pos - 0.000001) and (iend > start_pos + 0.000001) then
        reaper.DeleteTrackMediaItem(tr, it)
      end
    end
  end
end

local function move_items_fully_in_range(start_pos, end_pos, delta)
  for ti=0, reaper.CountTracks(0)-1 do
    local tr = reaper.GetTrack(0, ti)
    for ii=0, reaper.CountTrackMediaItems(tr)-1 do
      local it = reaper.GetTrackMediaItem(tr, ii)
      local ipos = reaper.GetMediaItemInfo_Value(it, "D_POSITION")
      local ilen = reaper.GetMediaItemInfo_Value(it, "D_LENGTH")
      local iend = ipos + ilen
      if ipos >= start_pos - 0.000001 and iend <= end_pos + 0.000001 then
        reaper.SetMediaItemInfo_Value(it, "D_POSITION", ipos + delta)
      end
    end
  end
end

local function move_markers_regions_in_range(start_pos, end_pos, delta)
  -- collect first (marker order can change while moving)
  local _, nm, nr = reaper.CountProjectMarkers(0)
  local marks = {}
  for i=0,(nm+nr-1) do
    local rv, isrgn, pos, rgnend, name, id = reaper.EnumProjectMarkers(i)
    if rv and id then
      marks[#marks+1] = {isrgn=isrgn, pos=pos, rgnend=rgnend, name=name or "", id=id}
    end
  end

  for _,m in ipairs(marks) do
    if m.isrgn then
      if m.pos >= start_pos - 0.000001 and m.rgnend <= end_pos + 0.000001 then
        reaper.SetProjectMarker2(0, m.id, true, m.pos + delta, m.rgnend + delta, m.name)
      end
    else
      if m.pos >= start_pos - 0.000001 and m.pos <= end_pos + 0.000001 then
        reaper.SetProjectMarker2(0, m.id, false, m.pos + delta, 0, m.name)
      end
    end
  end
end


local function move_tempo_markers_in_range(start_pos, end_pos, delta)
  local cnt = reaper.CountTempoTimeSigMarkers(0)
  for i=cnt-1,0,-1 do
    local rv, tpos, measurepos, beatpos, bpm, ts_num, ts_den, lineartempo = reaper.GetTempoTimeSigMarker(0, i)
    if rv and tpos >= start_pos - 0.000001 and tpos < end_pos - 0.000001 then
      reaper.SetTempoTimeSigMarker(0, i, tpos + delta, -1, -1, bpm, ts_num, ts_den, lineartempo)
    end
  end
end

local function delete_tempo_markers_in_range(start_pos, end_pos)
  local cnt = reaper.CountTempoTimeSigMarkers(0)
  for i=cnt-1,0,-1 do
    local rv, tpos = reaper.GetTempoTimeSigMarker(0, i)
    -- End is intentionally EXCLUSIVE: the next song can start exactly at end_pos,
    -- and its BPM/time-signature marker must survive the delete.
    if rv and tpos >= start_pos - 0.000001 and tpos < end_pos - 0.000001 then
      reaper.DeleteTempoTimeSigMarker(0, i)
    end
  end
end

local function shift_everything_after(pos, delta)
  -- items
  for ti=0, reaper.CountTracks(0)-1 do
    local tr = reaper.GetTrack(0, ti)
    for ii=0, reaper.CountTrackMediaItems(tr)-1 do
      local it = reaper.GetTrackMediaItem(tr, ii)
      local ipos = reaper.GetMediaItemInfo_Value(it, "D_POSITION")
      if ipos >= pos - 0.000001 then
        reaper.SetMediaItemInfo_Value(it, "D_POSITION", ipos + delta)
      end
    end
  end

  -- markers+regions (collect first to avoid reordering issues)
  local _, nm, nr = reaper.CountProjectMarkers(0)
  local marks = {}
  for i=0,(nm+nr-1) do
    local rv, isrgn, mpos, rgnend, name, id = reaper.EnumProjectMarkers(i)
    if rv and id then
      marks[#marks+1] = {isrgn=isrgn, pos=mpos, rgnend=rgnend, name=name or "", id=id}
    end
  end
  -- apply
  for _,m in ipairs(marks) do
    if m.isrgn then
      if m.pos >= pos - 0.000001 then
        reaper.SetProjectMarker2(0, m.id, true, m.pos + delta, m.rgnend + delta, m.name)
      end
    else
      if m.pos >= pos - 0.000001 then
        reaper.SetProjectMarker2(0, m.id, false, m.pos + delta, 0, m.name)
      end
    end
  end

  -- tempo markers
  local cnt = reaper.CountTempoTimeSigMarkers(0)
  for i=cnt-1,0,-1 do
    local rv, tpos, measurepos, beatpos, bpm, ts_num, ts_den, lineartempo = reaper.GetTempoTimeSigMarker(0, i)
    if rv and tpos >= pos - 0.000001 then
      reaper.SetTempoTimeSigMarker(0, i, tpos + delta, -1, -1, bpm, ts_num, ts_den, lineartempo)
    end
  end
end


strip_song_prefix = function(name)
  local stripped = (name or ""):match("^%s*%d+%s*%-%s*(.*)$")
  if stripped and stripped ~= "" then return stripped end
  return (name or "")
end

local function update_tc_items_for_song(song_id, start_pos)
  local tc_str = default_tc_for_index(song_id)
  local tc_sec = parse_tc_to_seconds(tc_str, 25) or 0

  for ti=0, reaper.CountTracks(0)-1 do
    local tr = reaper.GetTrack(0, ti)
    local _, tr_name = reaper.GetTrackName(tr)
    if tr_name == TRACK_TC_SMPTE or tr_name == TRACK_TC_MIDI then
      for ii=0, reaper.CountTrackMediaItems(tr)-1 do
        local it = reaper.GetTrackMediaItem(tr, ii)
        local ipos = reaper.GetMediaItemInfo_Value(it, "D_POSITION")
        if math.abs(ipos - start_pos) < 0.001 then
          if tr_name == TRACK_TC_SMPTE then configure_tc_item(it, tc_sec, 0) end
          if tr_name == TRACK_TC_MIDI  then configure_tc_item(it, tc_sec, 2) end
        end
      end
    end
  end
end

local function normalize_songs_1_to_n()
  local songs = get_song_regions_sorted()
  if #songs == 0 then return end

  -- store base names and positions
  local base = {}
  for _,s in ipairs(songs) do
    base[#base+1] = {old_id=s.id, pos=s.pos, rgnend=s.rgnend, base_name=strip_song_prefix(s.name)}
  end

  -- delete old song markers/regions (both marker+region with same id)
  for _,s in ipairs(base) do
    reaper.DeleteProjectMarker(0, s.old_id, true)
    reaper.DeleteProjectMarker(0, s.old_id, false)
  end

  -- recreate sequential IDs, and update TC items
  for new_id, s in ipairs(base) do
    local nm = string.format("%02d - %s", new_id, (s.base_name ~= "" and s.base_name or ("Song "..tostring(new_id))))
    reaper.AddProjectMarker2(0, true,  s.pos, s.rgnend, nm, new_id, 0)
    reaper.AddProjectMarker2(0, false, s.pos, 0,       nm, new_id, 0)
    update_tc_items_for_song(new_id, s.pos)
  end
end


-- ===== DELETE / REORDER actions =====

-- After DELETE we want to remove gaps automatically (same as doing REORDER with current order).
function pack_current_order_after_delete()
  local songs = get_song_regions_sorted()
  if #songs == 0 then return end

  -- Build order list = current timeline order
  local order = {}
  for _,s in ipairs(songs) do order[#order+1] = s.id end

  local by_id = {}
  local max_end = 0
  for _,s in ipairs(songs) do
    by_id[s.id] = {id=s.id, pos=s.pos, rgnend=s.rgnend}
    if s.rgnend > max_end then max_end = s.rgnend end
  end

  -- Phase 1: move all songs to safe temp area (current order)
  local temp_cursor = max_end + 3600.0
  for _,s in ipairs(songs) do
    local len = s.rgnend - s.pos
    local new_start = temp_cursor
    local new_end = new_start + len

    split_items_at_edges(s.pos, s.rgnend)
    local delta = new_start - s.pos

    move_items_fully_in_range(s.pos, s.rgnend, delta)
    move_markers_regions_in_range(s.pos, s.rgnend, delta)
    move_tempo_markers_in_range(s.pos, s.rgnend, delta)

    -- keep by_id in sync (Phase2 uses it)
    by_id[s.id].pos = new_start
    by_id[s.id].rgnend = new_end

    -- and keep local 'songs' table consistent too
    s.pos = new_start
    s.rgnend = new_end

    temp_cursor = new_end + 1.0
  end

  -- Phase 2: place in the same order with fixed 5min GAP
  local GAP = 300.0
  local cursor = GAP

  for _,id in ipairs(order) do
    local s = by_id[id]
    if s then
      local len = s.rgnend - s.pos
      local new_start = cursor
      local new_end = new_start + len

      split_items_at_edges(s.pos, s.rgnend)
      local delta = new_start - s.pos

      move_items_fully_in_range(s.pos, s.rgnend, delta)
      move_markers_regions_in_range(s.pos, s.rgnend, delta)
      move_tempo_markers_in_range(s.pos, s.rgnend, delta)

      s.pos = new_start
      s.rgnend = new_end
      cursor = new_end + GAP
    end
  end
end

function delete_selected_songs()
  ensure_runtime_project_setup()
        reorder_mode = false
        reorder_order = {}
        reorder_sel = {}
  local songs = get_song_regions_sorted()
  if #songs == 0 then return end
  local sel = {}
  for _,s in ipairs(songs) do
    if delete_sel[s.id] then sel[#sel+1] = {id=s.id, pos=s.pos, rgnend=s.rgnend} end
  end
  if #sel == 0 then return end
  table.sort(sel, function(a,b) return a.pos > b.pos end) -- right to left

  reaper.Undo_BeginBlock()
  reaper.PreventUIRefresh(1)
  local _delete_timeline_snap = capture_timeline_positions()

  for _,x in ipairs(sel) do
    split_items_at_edges(x.pos, x.rgnend)
    delete_items_overlapping(x.pos, x.rgnend)

    -- delete all non-region markers inside
    local _, nm, nr = reaper.CountProjectMarkers(0)
    for i=(nm+nr-1),0,-1 do
      local rv, isrgn, mpos, rgnend, name, id = reaper.EnumProjectMarkers(i)
      -- End is exclusive so the next song's start marker survives when it is exactly on the boundary.
      if rv and (not isrgn) and mpos >= x.pos - 0.000001 and mpos < x.rgnend - 0.000001 then
        reaper.DeleteProjectMarker(0, id, false)
      end
    end

    -- delete tempo markers inside region
    delete_tempo_markers_in_range(x.pos, x.rgnend)

    -- delete song region+marker
    reaper.DeleteProjectMarker(0, x.id, true)
    reaper.DeleteProjectMarker(0, x.id, false)

    -- v0.2.3 safety: DELETE must not close gaps, repack, normalize IDs or move later songs.
    -- It only removes selected song content in-place; logical order is refreshed afterwards.
  end

  local fresh_order = get_physical_song_indices()
  save_logical_song_order(fresh_order)
  sync_all_song_metadata()

  -- Restore surviving item and tempo-marker positions in case REAPER ripple/project settings tried to help.
  restore_existing_items_from_snapshot(_delete_timeline_snap)
  restore_surviving_tempo_markers_from_snapshot(_delete_timeline_snap, sel)
  apply_timebase_safety()
  reaper.PreventUIRefresh(-1)
  reaper.Undo_EndBlock("Horpi - DELETE SONG(S)", -1)
  reaper.UpdateArrange()
end

function apply_reorder_if_ready()
  ensure_runtime_project_setup()
  local songs = get_active_logical_song_order()
  if #songs == 0 then return end
  if #reorder_order ~= #songs then return end

  -- Logical/setlist/macro reorder only. Passive songs remain at the end and are skipped by Prev/Next/export.
  local passive = get_passive_song_set()
  local full_order = {}
  for _,idx in ipairs(reorder_order) do full_order[#full_order+1] = idx end
  local passive_list = {}
  for idx,v in pairs(passive) do if v then passive_list[#passive_list+1] = idx end end
  table.sort(passive_list)
  for _,idx in ipairs(passive_list) do full_order[#full_order+1] = idx end
  save_logical_song_order(full_order)
  sync_all_song_metadata()
  reaper.UpdateArrange()
end


-- =========================
-- Header / Setup helpers
-- =========================
function draw_window_header()
  local full_w = ROW_W_TOTAL
  local text_y = 0
  reaper.ImGui_Text(ctx, "ShowEngine by Horpi")

  local btn = 24
  local x_w = btn
  local gear_w = btn
  local dry_w = btn
  local right_pad = 2
  local cur_y = reaper.ImGui_GetCursorPosY(ctx)
  reaper.ImGui_SameLine(ctx, full_w - dry_w - gear_w - x_w - (SPACING*2) - right_pad)

  push_button_color(dry_run_enabled and C_YELL or C_BLUE)
  if reaper.ImGui_Button(ctx, "⚠##dry_run", dry_w, btn) then
    dry_run_enabled = not dry_run_enabled
  end
  pop_button_color()
  reaper.ImGui_SameLine(ctx)

  push_button_color(setup_open and C_CYAN or C_BLUE)
  if reaper.ImGui_Button(ctx, "⚙", gear_w, btn) then
    local wx, wy = reaper.ImGui_GetWindowPos(ctx)
    local ww, wh = reaper.ImGui_GetWindowSize(ctx)
    setup_anchor_right = wx + ww
    setup_anchor_y = wy
    setup_open = not setup_open
    setup_just_toggled = true
    if setup_open then reset_setup_draft(); setup_message = "" end
  end
  pop_button_color()
  reaper.ImGui_SameLine(ctx)
  push_button_color(C_RED)
  local x_pressed = reaper.ImGui_Button(ctx, "X", x_w, btn)
  pop_button_color()
  reaper.ImGui_Separator(ctx)
  return x_pressed
end

function setup_input_text(label, key, width)
  reaper.ImGui_SetNextItemWidth(ctx, width or 220)
  local changed, val = reaper.ImGui_InputText(ctx, label, setup_draft[key] or "")
  if changed then setup_draft[key] = val end
end

function setup_table_row(label, key, enable_key, width)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)
  reaper.ImGui_TableSetColumnIndex(ctx, 1)
  if enable_key then
    local v = tostring(setup_draft[enable_key] or "0") == "1"
    local changed, new_v = reaper.ImGui_Checkbox(ctx, "##"..enable_key, v)
    if changed then setup_draft[enable_key] = new_v and "1" or "0" end
  else
    reaper.ImGui_Text(ctx, "")
  end
  reaper.ImGui_TableSetColumnIndex(ctx, 2)
  reaper.ImGui_SetNextItemWidth(ctx, width or 230)
  local changed, val = reaper.ImGui_InputText(ctx, "##"..key, setup_draft[key] or "")
  if changed then setup_draft[key] = val end
end

function setup_checkbox_row(label, key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)
  reaper.ImGui_TableSetColumnIndex(ctx, 1)
  reaper.ImGui_Text(ctx, "")
  reaper.ImGui_TableSetColumnIndex(ctx, 2)
  local v = tostring(setup_draft[key] or "0") == "1"
  local changed, new_v = reaper.ImGui_Checkbox(ctx, "##"..key, v)
  if changed then setup_draft[key] = new_v and "1" or "0" end
end

function setup_combo_row(label, key, options, width)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)
  reaper.ImGui_TableSetColumnIndex(ctx, 1)
  reaper.ImGui_Text(ctx, "")
  reaper.ImGui_TableSetColumnIndex(ctx, 2)
  local current_val = tostring(setup_draft[key] or (options and options[1]) or "")
  UI_HELPER.popup_select(key, current_val, options, nil, width or -1, "setup_popup_"..key)
end

function setup_show_custom_row(label, key, custom_key, default_value, width)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)
  reaper.ImGui_TableSetColumnIndex(ctx, 1)
  local custom = tostring(setup_draft[custom_key] or "0") == "1"
  local changed, new_custom = reaper.ImGui_Checkbox(ctx, "##"..custom_key, custom)
  if changed then
    setup_draft[custom_key] = new_custom and "1" or "0"
    if not new_custom then setup_draft[key] = default_value end
  end
  reaper.ImGui_TableSetColumnIndex(ctx, 2)
  if not custom then reaper.ImGui_BeginDisabled(ctx, true) end
  reaper.ImGui_SetNextItemWidth(ctx, width or 180)
  local changed_val, val = reaper.ImGui_InputText(ctx, "##"..key, setup_draft[key] or default_value)
  if changed_val then setup_draft[key] = val end
  if not custom then reaper.ImGui_EndDisabled(ctx) end
end

function setup_folder_row(label, key, width)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)
  reaper.ImGui_TableSetColumnIndex(ctx, 1)
  if reaper.ImGui_Button(ctx, "BROWSE##"..key, 70, 0) then
    local current = setup_draft[key] or ""
    if reaper.JS_Dialog_BrowseForFolder then
      local ok, folder = reaper.JS_Dialog_BrowseForFolder("Select output folder", current)
      if ok and folder and folder ~= "" then setup_draft[key] = folder end
    else
      local proj = reaper.GetProjectPath("") or ""
      setup_draft[key] = proj
      -- setup_message intentionally silent in polish build
    end
  end
  reaper.ImGui_TableSetColumnIndex(ctx, 2)
  reaper.ImGui_SetNextItemWidth(ctx, width or 230)
  local changed, val = reaper.ImGui_InputText(ctx, "##"..key, setup_draft[key] or "")
  if changed then setup_draft[key] = val end
end

function setup_center_checkbox(key, width)
  local v = tostring(setup_draft[key] or "0") == "1"
  local old_x = reaper.ImGui_GetCursorPosX and reaper.ImGui_GetCursorPosX(ctx) or 0
  if reaper.ImGui_SetCursorPosX then
    reaper.ImGui_SetCursorPosX(ctx, old_x + math.max(0, ((width or 60) - 18) / 2))
  end
  local changed, new_v = reaper.ImGui_Checkbox(ctx, "##"..key, v)
  if changed then setup_draft[key] = new_v and "1" or "0" end
end

-- =========================
-- GUI HELPER CORE (v0.4.9)
-- Shared draw helpers.  These wrap the existing ReaImGui calls so later
-- setup/main GUI refactors can reuse one behavior without changing feature logic.
-- =========================
UI_HELPER = UI_HELPER or {}

function UI_HELPER.center_cursor_for_cell(cell_w, item_w)
  if reaper.ImGui_SetCursorPosX and reaper.ImGui_GetCursorPosX then
    reaper.ImGui_SetCursorPosX(ctx, reaper.ImGui_GetCursorPosX(ctx) + math.max(0, ((cell_w or 60) - (item_w or 18)) / 2))
  end
end

function UI_HELPER.checkbox(key, cell_w)
  UI_HELPER.center_cursor_for_cell(cell_w or 60, 18)
  local v = tostring(setup_draft[key] or "0") == "1"
  local changed, new_v = reaper.ImGui_Checkbox(ctx, "##"..key, v)
  if changed then setup_draft[key] = new_v and "1" or "0" end
  return changed, new_v
end

function UI_HELPER.input_text(key, width, fallback)
  reaper.ImGui_SetNextItemWidth(ctx, width or -1)
  local changed, val = reaper.ImGui_InputText(ctx, "##"..key, setup_draft[key] or fallback or "")
  if changed then setup_draft[key] = val end
  return changed, val
end

function UI_HELPER.popup_select(key, value, options, labels, width, popup_id)
  value = tostring(value or "")
  labels = labels or {}
  popup_id = popup_id or ("popup_"..key)
  local shown = labels[value] or value
  reaper.ImGui_SetNextItemWidth(ctx, width or -1)
  if reaper.ImGui_Button(ctx, shown.."##btn_"..key, width or -1, 0) then
    reaper.ImGui_OpenPopup(ctx, popup_id)
  end
  if reaper.ImGui_BeginPopup(ctx, popup_id) then
    for _,opt in ipairs(options or {}) do
      local label = labels[opt] or opt
      if reaper.ImGui_Selectable(ctx, label, value == tostring(opt)) then
        setup_draft[key] = opt
        value = tostring(opt)
        reaper.ImGui_CloseCurrentPopup(ctx)
      end
    end
    reaper.ImGui_EndPopup(ctx)
  end
  return value
end

function UI_HELPER.color_swatch_popup(color_key, swatch_w)
  -- v0.4.11: stable compact named 4x4 picker.
  -- No hex-only ImGui tooltip UX, no vertical list; names live inside color tiles.
  local presets = DATA.MARKER_COLOR_PRESETS or {}
  local r,g,b = parse_rgb_string(setup_draft[color_key] or DEFAULT_CONFIG[color_key] or "0,0,0")
  local sw_w = swatch_w or UI_STYLE.SETUP.COLOR_SWATCH_W or 84
  local clicked = false
  if reaper.ImGui_ColorButton then
    clicked = reaper.ImGui_ColorButton(ctx, "##swatch_"..color_key, col(r,g,b,255), 0, sw_w, 18)
  else
    clicked = reaper.ImGui_Button(ctx, "Color##"..color_key, sw_w, 18)
  end

  if clicked then reaper.ImGui_OpenPopup(ctx, "color_popup_"..color_key) end

  if reaper.ImGui_BeginPopup(ctx, "color_popup_"..color_key) then
    local tile_w, tile_h = 58, 22
    for i,p in ipairs(presets) do
      local name = tostring(p[1] or "Color")
      local rr,gg,bb = tonumber(p[2]) or 0, tonumber(p[3]) or 0, tonumber(p[4]) or 0
      local dark_text = (p[5] ~= false)
      local text_col = dark_text and col(0,0,0,255) or col(255,255,255,255)
      local bg = col(rr,gg,bb,255)
      reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_Button(), bg)
      reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_ButtonHovered(), bg)
      reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_ButtonActive(), bg)
      reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_Text(), text_col)
      if reaper.ImGui_Button(ctx, name.."##preset_"..color_key.."_"..tostring(i), tile_w, tile_h) then
        setup_draft[color_key] = tostring(rr)..","..tostring(gg)..","..tostring(bb)
        reaper.ImGui_CloseCurrentPopup(ctx)
      end
      reaper.ImGui_PopStyleColor(ctx, 4)
      if i % 4 ~= 0 then reaper.ImGui_SameLine(ctx) end
    end
    reaper.ImGui_EndPopup(ctx)
  end
end

function setup_export_include_row(label, track_key, marker_key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)
  reaper.ImGui_TableSetColumnIndex(ctx, 1)
  setup_center_checkbox(track_key, 70)
  reaper.ImGui_TableSetColumnIndex(ctx, 2)
  setup_center_checkbox(marker_key, 70)
end

function shorten_path_for_setup(path, max_chars)
  path = tostring(path or "")
  max_chars = max_chars or 38
  if path == "" then return "Project folder / not set" end
  if #path <= max_chars then return path end
  local tail = path:match("([^/\\]+)$") or path:sub(-18)
  local prefix = path:sub(1, 9)
  return prefix .. "..." .. tail
end

function setup_browse_only_row(label, key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)
  reaper.ImGui_TableSetColumnIndex(ctx, 1)
  reaper.ImGui_Text(ctx, "")
  reaper.ImGui_TableSetColumnIndex(ctx, 2)

  if reaper.ImGui_Button(ctx, "📁 Browse##"..key, -1, 0) then
    local current = tostring(setup_draft[key] or "")
    local picked = nil

    if reaper.JS_Dialog_BrowseForFolder then
      local ok, folder = reaper.JS_Dialog_BrowseForFolder("Select output folder", current)
      if ok and folder and folder ~= "" then picked = folder end
    end

    -- Safe fallback based on the same native file-browser family used by Create Song.
    -- User selects any file in the target folder; we store that file's folder.
    if not picked and reaper.GetUserFileNameForRead then
      local ok, file = reaper.GetUserFileNameForRead(current, "Select any file in the output folder", "")
      if ok and file and file ~= "" then
        picked = file:match("^(.*)[/\\][^/\\]+$") or file
      end
    end

    if not picked or picked == "" then
      local proj = reaper.GetProjectPath("") or ""
      if proj ~= "" then picked = proj end
    end

    if picked and picked ~= "" then setup_draft[key] = picked end
  end

  -- Full-width visual path line, not an editable input field.
  local folder = tostring(setup_draft[key] or "")
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  if reaper.ImGui_PushStyleColor and reaper.ImGui_Col_Text then
    reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_Text(), ui_color_rgba(UI_STYLE.COLORS.PATH_TEXT))
  end
  reaper.ImGui_Text(ctx, shorten_path_for_setup(folder, 64))
  if reaper.ImGui_PushStyleColor and reaper.ImGui_Col_Text then
    reaper.ImGui_PopStyleColor(ctx, 1)
  end
  if folder ~= "" and reaper.ImGui_IsItemHovered and reaper.ImGui_IsItemHovered(ctx) and reaper.ImGui_SetTooltip then
    reaper.ImGui_SetTooltip(ctx, folder)
  end
  reaper.ImGui_TableSetColumnIndex(ctx, 1)
  reaper.ImGui_Text(ctx, "")
  reaper.ImGui_TableSetColumnIndex(ctx, 2)
  reaper.ImGui_Text(ctx, "")
end

function setup_palette_preview_text(theme)
  return "Palette preview"
end

function setup_palette_colors(theme)
  return DATA.PALETTES[theme] or DATA.PALETTES["Horpi"]
end

function render_palette_preview_row(theme)
  local cols = setup_palette_colors(theme)
  for i,c in ipairs(cols) do
    if i > 1 then reaper.ImGui_SameLine(ctx) end
    if reaper.ImGui_ColorButton then
      reaper.ImGui_ColorButton(ctx, "##pal_preview_"..tostring(i), col(c[1],c[2],c[3],255), 0, 18, 16)
    else
      reaper.ImGui_Text(ctx, "■")
    end
  end
end

function parse_rgb_string(s)
  local r,g,b = tostring(s or "0,0,0"):match("(%d+),(%d+),(%d+)")
  return tonumber(r) or 0, tonumber(g) or 0, tonumber(b) or 0
end

function setup_marker_color_swatch(color_key)
  UI_HELPER.color_swatch_popup(color_key, UI_STYLE.SETUP.COLOR_SWATCH_W)
end

function setup_marker_config_row(no, fixed_name, key)
  local enable_key = "MARKER_SETUP_ENABLE_"..key
  local color_key = "MARKER_SETUP_COLOR_"..key
  local hotkey_key = "MARKER_SETUP_HOTKEY_"..key
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0); reaper.ImGui_Text(ctx, tostring(no))
  reaper.ImGui_TableSetColumnIndex(ctx, 1); setup_center_checkbox(enable_key, 44)
  reaper.ImGui_TableSetColumnIndex(ctx, 2)
  if key == "CUSTOM" then
    reaper.ImGui_SetNextItemWidth(ctx, -1)
    local changed, val = reaper.ImGui_InputText(ctx, "##MARKER_SETUP_NAME_CUSTOM", setup_draft["MARKER_SETUP_NAME_CUSTOM"] or "Custom")
    if changed then setup_draft["MARKER_SETUP_NAME_CUSTOM"] = val end
  else
    reaper.ImGui_Text(ctx, fixed_name)
  end
  reaper.ImGui_TableSetColumnIndex(ctx, 3)
  if reaper.ImGui_SetCursorPosX and reaper.ImGui_GetCursorPosX then reaper.ImGui_SetCursorPosX(ctx, reaper.ImGui_GetCursorPosX(ctx) + 10) end
  setup_marker_color_swatch(color_key)
  reaper.ImGui_TableSetColumnIndex(ctx, 4)
  reaper.ImGui_SetNextItemWidth(ctx, -1)
  local changed_h, val_h = reaper.ImGui_InputText(ctx, "##"..hotkey_key, setup_draft[hotkey_key] or "")
  if changed_h then setup_draft[hotkey_key] = val_h end
end

function setup_device_combo_row(label, key)
  setup_combo_row(label, key, DATA.DEVICE_OPTIONS)
end

function setup_table_header(col1, col2, col3)
  setup_header_row({col1, col2, col3})
end

function setup_execution_combo_row(label, key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)
  reaper.ImGui_TableSetColumnIndex(ctx, 1)
  reaper.ImGui_Text(ctx, "")
  reaper.ImGui_TableSetColumnIndex(ctx, 2)
  UI_HELPER.popup_select(key, tostring(setup_draft[key] or "OFF"), DATA.ADVANCED_RULE_OPTIONS, DATA.ADVANCED_RULE_LABELS, -1, "adv_exec_popup_"..key)
end

function setup_route_table_row(label, enable_key, name_key, auto_key, route_key)
  local route_options = {"MASTER 1/2", "OUT 3/4", "MIDI OUT", "None", "Custom"}
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)

  reaper.ImGui_TableSetColumnIndex(ctx, 1)
  local enabled = tostring(setup_draft[enable_key] or "0") == "1"
  local ch_en, new_en = reaper.ImGui_Checkbox(ctx, "##"..enable_key, enabled)
  if ch_en then setup_draft[enable_key] = new_en and "1" or "0" end

  reaper.ImGui_TableSetColumnIndex(ctx, 2)
  if auto_key and auto_key ~= "" then
    local auto = tostring(setup_draft[auto_key] or "0") == "1"
    local ch_auto, new_auto = reaper.ImGui_Checkbox(ctx, "##"..auto_key, auto)
    if ch_auto then setup_draft[auto_key] = new_auto and "1" or "0" end
  else
    reaper.ImGui_Text(ctx, "")
  end

  reaper.ImGui_TableSetColumnIndex(ctx, 3)
  reaper.ImGui_SetNextItemWidth(ctx, -1)
  local ch_name, new_name = reaper.ImGui_InputText(ctx, "##"..name_key, setup_draft[name_key] or "")
  if ch_name then setup_draft[name_key] = new_name end

  reaper.ImGui_TableSetColumnIndex(ctx, 4)
  local current_val = tostring(setup_draft[route_key] or route_options[1])
  UI_HELPER.popup_select(route_key, current_val, route_options, nil, -1, "route_popup_"..route_key)
end

function setup_section_text(title)
  reaper.ImGui_Dummy(ctx, 0, 6)
  reaper.ImGui_Text(ctx, title)
end

function setup_header_text(label)
  label = label or ""
  if label == "" then reaper.ImGui_Text(ctx, ""); return end
  local x = reaper.ImGui_GetCursorPosX and reaper.ImGui_GetCursorPosX(ctx) or nil
  local y = reaper.ImGui_GetCursorPosY and reaper.ImGui_GetCursorPosY(ctx) or nil
  reaper.ImGui_Text(ctx, label)
  if x and y and reaper.ImGui_SetCursorPosX and reaper.ImGui_SetCursorPosY then
    reaper.ImGui_SetCursorPosX(ctx, x + 0.7)
    reaper.ImGui_SetCursorPosY(ctx, y)
    reaper.ImGui_Text(ctx, label)
  end
end

function setup_header_row(cols)
  reaper.ImGui_TableNextRow(ctx, 0, UI_STYLE.SETUP.HEADER_H)
  if reaper.ImGui_TableSetBgColor and reaper.ImGui_TableBgTarget_RowBg0 then
    reaper.ImGui_TableSetBgColor(ctx, reaper.ImGui_TableBgTarget_RowBg0(), ui_color_rgba(UI_STYLE.COLORS.HEADER_BG))
  end
  if reaper.ImGui_PushStyleColor and reaper.ImGui_Col_Text then
    reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_Text(), ui_color_rgba(UI_STYLE.COLORS.HEADER_TEXT))
  end
  for i,label in ipairs(cols) do
    reaper.ImGui_TableSetColumnIndex(ctx, i-1)
    setup_header_text(label or "")
  end
  if reaper.ImGui_PushStyleColor and reaper.ImGui_Col_Text then
    reaper.ImGui_PopStyleColor(ctx, 1)
  end
end

function setup_basic_divider(width)
  reaper.ImGui_Dummy(ctx, 0, UI_STYLE.SETUP.DIVIDER_TOP)
  reaper.ImGui_Separator(ctx)
  reaper.ImGui_Dummy(ctx, 0, UI_STYLE.SETUP.DIVIDER_BOTTOM)
end

function setup_basic_combo_value_row(label, key, options)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)
  reaper.ImGui_TableSetColumnIndex(ctx, 3)
  local current = 0
  for i,opt in ipairs(options) do
    if tostring(setup_draft[key] or "") == opt then current = i-1; break end
  end
  reaper.ImGui_SetNextItemWidth(ctx, -1)
  local changed, new_i = reaper.ImGui_Combo(ctx, "##"..key, current, table.concat(options, "\0") .. "\0\0")
  if changed then setup_draft[key] = options[new_i+1] end
end

function setup_basic_combo_value_row_2col(label, key, options)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)
  reaper.ImGui_TableSetColumnIndex(ctx, 1)
  local current_val = tostring(setup_draft[key] or (options and options[1]) or "")
  UI_HELPER.popup_select(key, current_val, options, nil, -1, "basic_popup_"..key)
end

function setup_basic_text_row(label, key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)
  reaper.ImGui_TableSetColumnIndex(ctx, 3)
  reaper.ImGui_SetNextItemWidth(ctx, -1)
  local changed, val = reaper.ImGui_InputText(ctx, "##"..key, setup_draft[key] or "")
  if changed then setup_draft[key] = val end
end

function setup_basic_text_row_wide(label, key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)
  reaper.ImGui_TableSetColumnIndex(ctx, 2)
  reaper.ImGui_SetNextItemWidth(ctx, -1)
  local changed, val = reaper.ImGui_InputText(ctx, "##"..key, setup_draft[key] or "")
  if changed then setup_draft[key] = val end
end

function setup_basic_custom_row(label, key, custom_key, default_value)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)
  reaper.ImGui_TableSetColumnIndex(ctx, 1)
  local custom = tostring(setup_draft[custom_key] or "0") == "1"
  local changed, new_custom = reaper.ImGui_Checkbox(ctx, "##"..custom_key, custom)
  if changed then
    setup_draft[custom_key] = new_custom and "1" or "0"
    if not new_custom then setup_draft[key] = default_value end
  end
  reaper.ImGui_TableSetColumnIndex(ctx, 3)
  if not custom then reaper.ImGui_BeginDisabled(ctx, true) end
  reaper.ImGui_SetNextItemWidth(ctx, -1)
  local changed_val, val = reaper.ImGui_InputText(ctx, "##"..key, setup_draft[key] or default_value)
  if changed_val then setup_draft[key] = val end
  if not custom then reaper.ImGui_EndDisabled(ctx) end
end

function setup_basic_custom_row_wide(label, key, custom_key, default_value, custom_w)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx, 0)
  reaper.ImGui_Text(ctx, label)
  reaper.ImGui_TableSetColumnIndex(ctx, 1)
  local custom = tostring(setup_draft[custom_key] or "0") == "1"
  local old_x = reaper.ImGui_GetCursorPosX and reaper.ImGui_GetCursorPosX(ctx) or 0
  if reaper.ImGui_SetCursorPosX then
    reaper.ImGui_SetCursorPosX(ctx, old_x + math.max(0, ((custom_w or 60) - 18) / 2))
  end
  local changed, new_custom = reaper.ImGui_Checkbox(ctx, "##"..custom_key, custom)
  if changed then
    setup_draft[custom_key] = new_custom and "1" or "0"
    if not new_custom then setup_draft[key] = default_value end
  end
  reaper.ImGui_TableSetColumnIndex(ctx, 2)
  if not custom then reaper.ImGui_BeginDisabled(ctx, true) end
  reaper.ImGui_SetNextItemWidth(ctx, -1)
  local changed_val, val = reaper.ImGui_InputText(ctx, "##"..key, setup_draft[key] or default_value)
  if changed_val then setup_draft[key] = val end
  if not custom then reaper.ImGui_EndDisabled(ctx) end
end


function setup_tabs_row()
  local tabs = DATA.SETUP_TABS
  local w = math.floor((ROW_W_TOTAL - (SPACING * (#tabs-1))) / #tabs)
  for i,t in ipairs(tabs) do
    push_button_color(setup_page == t.key and C_CYAN or C_BLUE)
    if reaper.ImGui_Button(ctx, t.label.."##setup_tab_"..t.key, w, 25) then
      setup_page = t.key
      setup_message = ""
    end
    pop_button_color()
    if i < #tabs then reaper.ImGui_SameLine(ctx) end
  end
end

function run_health_check_report()
  local lines = {}
  lines[#lines+1] = "ShowEngine Health Check"
  lines[#lines+1] = "-----------------------"
  for _,r in ipairs(DATA.TRACK_ROLE_STATUS) do
    local enabled = tostring(CONFIG[r.enable] or DEFAULT_CONFIG[r.enable] or "0") == "1"
    local name = tostring(CONFIG[r.name] or DEFAULT_CONFIG[r.name] or "")
    if not enabled then
      lines[#lines+1] = "- "..r.label..": OFF"
    elseif find_track_by_name and find_track_by_name(name) then
      local tr = find_track_by_name(name)
      if r.master_off and tr then
        local ms = reaper.GetMediaTrackInfo_Value(tr, "B_MAINSEND") or 0
        lines[#lines+1] = "- "..r.label..": OK ("..name..") / master send "..(ms == 0 and "OFF" or "ON - WARNING")
      else
        lines[#lines+1] = "- "..r.label..": OK ("..name..")"
      end
    else
      lines[#lines+1] = "- "..r.label..": MISSING ("..name..")"
    end
  end
  lines[#lines+1] = ""
  lines[#lines+1] = "System / device info"
  lines[#lines+1] = "- Audio device: manual / REAPER Preferences"
  local sr = 0
  if reaper.GetSetProjectInfo then sr = tonumber(reaper.GetSetProjectInfo(0, "PROJECT_SRATE", 0, false)) or 0 end
  lines[#lines+1] = "- Project sample rate: "..(sr > 0 and tostring(math.floor(sr)).." Hz" or "device/default")
  if reaper.GetNumMIDIOutputs then
    local n = reaper.GetNumMIDIOutputs() or 0
    lines[#lines+1] = "- MIDI outputs: "..tostring(n).." detected"
  else
    lines[#lines+1] = "- MIDI outputs: info not available in this ReaScript API"
  end

  local songs = get_song_regions_sorted and get_song_regions_sorted() or {}
  lines[#lines+1] = ""
  lines[#lines+1] = "- Songs/regions: "..tostring(#songs)
  lines[#lines+1] = "- Dry Run: "..(dry_run_enabled and "ON" or "OFF")
  health_check_report = table.concat(lines, "\n")
  health_check_open = true
end

function render_health_check_popup()
  if health_check_open then reaper.ImGui_OpenPopup(ctx, "SHOW HEALTH CHECK") end
  local visible, open = reaper.ImGui_BeginPopupModal(ctx, "SHOW HEALTH CHECK", true, reaper.ImGui_WindowFlags_AlwaysAutoResize())
  if visible then
    reaper.ImGui_Text(ctx, health_check_report or "")
    reaper.ImGui_Separator(ctx)
    if reaper.ImGui_Button(ctx, "CLOSE", 120, 0) then
      health_check_open = false
      reaper.ImGui_CloseCurrentPopup(ctx)
    end
    reaper.ImGui_EndPopup(ctx)
  end
  if open == false then health_check_open = false end
end

function render_setup_overlay()
  if not setup_draft then reset_setup_draft() end

  reaper.ImGui_Text(ctx, "SETUP")
  reaper.ImGui_Separator(ctx)

  local table_w = ROW_W_TOTAL - 4

  -- Basic Setup compact shared grid (v0.4.5.8)
  -- Track Roles and the lower Basic blocks use the same X grid.
  -- Goal: shrink I/O dead gaps and bring the Basic setup close to the original width.
  local BASIC_ROLE_W  = UI_STYLE.SETUP.TRACK_ROLE_W
  local BASIC_USED_W  = UI_STYLE.SETUP.TRACK_USED_W
  local BASIC_AUTO_W  = UI_STYLE.SETUP.TRACK_AUTO_W
  local BASIC_NAME_W  = UI_STYLE.SETUP.TRACK_NAME_W
  local BASIC_ROUTE_W = UI_STYLE.SETUP.TRACK_ROUTE_W
  local BASIC_VALUE_W = BASIC_NAME_W + BASIC_ROUTE_W

  local function basic_table_push_style()
    local pushed = 0
    if reaper.ImGui_StyleVar_CellPadding then
      reaper.ImGui_PushStyleVar(ctx, reaper.ImGui_StyleVar_CellPadding(), 2, 2)
      pushed = pushed + 1
    end
    return pushed
  end

  local function basic_table_pop_style(pushed)
    if pushed and pushed > 0 then reaper.ImGui_PopStyleVar(ctx, pushed) end
  end

  if setup_page == "BASIC" then
    local basic_style_roles = basic_table_push_style()
    if reaper.ImGui_BeginTable(ctx, "setup_track_roles", 5, reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx, "Track role",  reaper.ImGui_TableColumnFlags_WidthFixed(), BASIC_ROLE_W)
      reaper.ImGui_TableSetupColumn(ctx, "Used",        reaper.ImGui_TableColumnFlags_WidthFixed(), BASIC_USED_W)
      reaper.ImGui_TableSetupColumn(ctx, "Auto",        reaper.ImGui_TableColumnFlags_WidthFixed(), BASIC_AUTO_W)
      reaper.ImGui_TableSetupColumn(ctx, "Track name",  reaper.ImGui_TableColumnFlags_WidthFixed(), BASIC_NAME_W)
      reaper.ImGui_TableSetupColumn(ctx, "Route",       reaper.ImGui_TableColumnFlags_WidthFixed(), BASIC_ROUTE_W)
      setup_header_row({"Track role", "Used", "Auto", "Track name", "Route"})
      for _,r in ipairs(DATA.TRACK_ROLE_ROWS) do
        setup_route_table_row(r.label, r.enable, r.name, r.auto, r.route)
      end
      reaper.ImGui_EndTable(ctx)
    end
    basic_table_pop_style(basic_style_roles)

    setup_basic_divider(table_w)
    local basic_style_region = basic_table_push_style()
    if reaper.ImGui_BeginTable(ctx, "setup_region", 2, reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx, "Region settings", reaper.ImGui_TableColumnFlags_WidthFixed(), BASIC_ROLE_W + BASIC_USED_W + BASIC_AUTO_W)
      reaper.ImGui_TableSetupColumn(ctx, "Value",           reaper.ImGui_TableColumnFlags_WidthFixed(), BASIC_VALUE_W)
      setup_header_row({"Region settings", "Value"})
      setup_basic_combo_value_row_2col("Region end behaviour after song", "REGION_END_BEHAVIOR", DATA.REGION_END_OPTIONS)
      reaper.ImGui_EndTable(ctx)
    end
    basic_table_pop_style(basic_style_region)

    setup_basic_divider(table_w)
    local basic_style_show = basic_table_push_style()
    local BASIC_CUSTOM_W = BASIC_USED_W + BASIC_AUTO_W
    if reaper.ImGui_BeginTable(ctx, "setup_show", 3, reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx, "Show Data", reaper.ImGui_TableColumnFlags_WidthFixed(), BASIC_ROLE_W)
      reaper.ImGui_TableSetupColumn(ctx, "Custom",    reaper.ImGui_TableColumnFlags_WidthFixed(), BASIC_CUSTOM_W)
      reaper.ImGui_TableSetupColumn(ctx, "Value",     reaper.ImGui_TableColumnFlags_WidthFixed(), BASIC_VALUE_W)
      setup_header_row({"Show Data", "Custom", "Value"})
      setup_basic_text_row_wide("Band name", "SHOW_BAND_NAME")
      setup_basic_custom_row_wide("Venue",        "SHOW_VENUE", "SHOW_VENUE_CUSTOM", "tour", BASIC_CUSTOM_W)
      setup_basic_custom_row_wide("Date",         "SHOW_DATE", "SHOW_DATE_CUSTOM", os.date("%Y"), BASIC_CUSTOM_W)
      setup_basic_custom_row_wide("Show version", "SHOW_VERSION", "SHOW_VERSION_CUSTOM", "1.0", BASIC_CUSTOM_W)
      reaper.ImGui_EndTable(ctx)
    end
    basic_table_pop_style(basic_style_show)

  elseif setup_page == "CREATE" then
    local create_style_defaults = basic_table_push_style()
    if reaper.ImGui_BeginTable(ctx, "setup_create_defaults", 3, reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx, "Create Song Defaults", reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.CREATE_LABEL_W)
      reaper.ImGui_TableSetupColumn(ctx, "",        reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.CREATE_MID_W)
      reaper.ImGui_TableSetupColumn(ctx, "Value",   reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.CREATE_VALUE_W)
      setup_header_row({"Create Song Defaults", "", "Value"})
      setup_table_row("First song start after project start [min]", "FIRST_START_MIN", nil, 120)
      setup_table_row("Default gap between songs [min]",           "SONG_GAP_MIN", nil, 120)
      setup_table_row("Default song length [min]",                 "SONG_LEN_MIN", nil, 120)
      setup_table_row("Default BPM for new songs",                 "DEFAULT_BPM", nil, 120)
      setup_table_row("Default click / time signature",            "DEFAULT_CLICK", nil, 120)
      setup_table_row("First song timecode value",                 "FIRST_TIMECODE", nil, 120)
      setup_table_row("Timecode step per song",                    "TIMECODE_STEP", nil, 120)
      setup_table_row("Default FPS",                               "DEFAULT_FPS", nil, 120)
      reaper.ImGui_EndTable(ctx)
    end
    basic_table_pop_style(create_style_defaults)

    setup_basic_divider(table_w)
    local create_style_import = basic_table_push_style()
    if reaper.ImGui_BeginTable(ctx, "setup_import_defaults", 3, reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx, "Import Defaults", reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.CREATE_LABEL_W)
      reaper.ImGui_TableSetupColumn(ctx, "",        reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.CREATE_MID_W)
      reaper.ImGui_TableSetupColumn(ctx, "Value",   reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.CREATE_VALUE_W)
      setup_header_row({"Import Defaults", "", "Value"})
      setup_combo_row("Stereo split mode", "CREATE_SPLIT_MODE", DATA.SPLIT_MODE_OPTIONS, 120)
      setup_checkbox_row("Rename song from file name", "CREATE_RENAME_FROM_FILENAME")
      setup_checkbox_row("Lock imported items", "CREATE_IMPORT_LOCK_ITEMS")
      setup_checkbox_row("Auto route imported tracks", "CREATE_AUTO_ROUTE")
      reaper.ImGui_EndTable(ctx)
    end
    basic_table_pop_style(create_style_import)
  elseif setup_page == "EXPORT" then
    local export_style_global = basic_table_push_style()
    if reaper.ImGui_BeginTable(ctx, "setup_export_global", 3, reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx, "Global Export", reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.EXPORT_LABEL_W)
      reaper.ImGui_TableSetupColumn(ctx, "",              reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.EXPORT_MID_W)
      reaper.ImGui_TableSetupColumn(ctx, "Value",         reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.EXPORT_VALUE_W)
      setup_header_row({"Global Export", "", "Value"})
      setup_browse_only_row("Default output folder", "EXPORT_OUTPUT_FOLDER")
      setup_combo_row("Default file format", "EXPORT_FILE_FORMAT", DATA.EXPORT_FORMAT_OPTIONS, 120)
      setup_combo_row("Default theme", "EXPORT_THEME", DATA.EXPORT_THEME_OPTIONS, 120)
      reaper.ImGui_EndTable(ctx)
    end
    basic_table_pop_style(export_style_global)

    setup_basic_divider(table_w)
    local export_style_columns = basic_table_push_style()
    if reaper.ImGui_BeginTable(ctx, "setup_export_columns", 3, reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx, "Marker group", reaper.ImGui_TableColumnFlags_WidthFixed(), 210)
      reaper.ImGui_TableSetupColumn(ctx, "Tracklist",    reaper.ImGui_TableColumnFlags_WidthFixed(), 86)
      reaper.ImGui_TableSetupColumn(ctx, "Markerlist",   reaper.ImGui_TableColumnFlags_WidthFixed(), 92)
      setup_header_row({"Marker group", "Tracklist", "Markerlist"})
      for _,g in ipairs(DATA.MARKER_GROUPS) do
        setup_export_include_row(g.name, "EXPORT_INCLUDE_"..g.key, "MARKER_EXPORT_INCLUDE_"..g.key)
      end
      reaper.ImGui_EndTable(ctx)
    end
    basic_table_pop_style(export_style_columns)
  elseif setup_page == "CUSTOMIZE" then
    local custom_style_interface = basic_table_push_style()
    if reaper.ImGui_BeginTable(ctx, "setup_custom_interface", 3, reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx, "Interface", reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.CUSTOM_LABEL_W)
      reaper.ImGui_TableSetupColumn(ctx, "",          reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.CUSTOM_MID_W)
      reaper.ImGui_TableSetupColumn(ctx, "Value",     reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.CUSTOM_VALUE_W)
      setup_header_row({"Interface", "", "Value"})
      setup_combo_row("Language", "UI_LANGUAGE", DATA.LANGUAGE_OPTIONS, 150)
      setup_combo_row("Brightness", "UI_BRIGHTNESS", DATA.BRIGHTNESS_OPTIONS, 150)
      setup_combo_row("Palette pack", "UI_PALETTE_PACK", DATA.PALETTE_OPTIONS, 150)
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx, 0); reaper.ImGui_Text(ctx, "Palette preview")
      reaper.ImGui_TableSetColumnIndex(ctx, 1); reaper.ImGui_Text(ctx, "")
      reaper.ImGui_TableSetColumnIndex(ctx, 2); render_palette_preview_row(setup_draft["UI_PALETTE_PACK"])
      reaper.ImGui_EndTable(ctx)
    end
    basic_table_pop_style(custom_style_interface)

    setup_basic_divider(table_w)
    local custom_style_markers = basic_table_push_style()
    if reaper.ImGui_BeginTable(ctx, "setup_custom_markers", 5, reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx, "No.",         reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.CUSTOM_MARKER_NO_W)
      reaper.ImGui_TableSetupColumn(ctx, "Enabled",     reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.CUSTOM_MARKER_ENABLE_W)
      reaper.ImGui_TableSetupColumn(ctx, "Marker type", reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.CUSTOM_MARKER_TYPE_W)
      reaper.ImGui_TableSetupColumn(ctx, "Color",       reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.CUSTOM_MARKER_COLOR_W)
      reaper.ImGui_TableSetupColumn(ctx, "Hotkey",      reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.CUSTOM_MARKER_HOTKEY_W)
      setup_header_row({"No.", "Enabled", "Marker type", "Color", "Hotkey"})
      for _,g in ipairs(DATA.MARKER_GROUPS) do
        setup_marker_config_row(g.id, g.name, g.key)
      end
      reaper.ImGui_EndTable(ctx)
    end
    basic_table_pop_style(custom_style_markers)
  elseif setup_page == "ADVANCED" then
    local adv_style = basic_table_push_style()
    if reaper.ImGui_BeginTable(ctx, "setup_advanced", 3, reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx, "Advanced Execution Rules", reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.ADV_LABEL_W)
      reaper.ImGui_TableSetupColumn(ctx, "",        reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.ADV_GAP_W)
      reaper.ImGui_TableSetupColumn(ctx, "Current", reaper.ImGui_TableColumnFlags_WidthFixed(), UI_STYLE.SETUP.ADV_CURRENT_W)
      setup_header_row({"Advanced Execution Rules", "", "Current"})
      setup_execution_combo_row("Project/track/item timebase", "ADV_TIMEBASE_SAFETY")
      setup_execution_combo_row("Show-control master send OFF", "ADV_MASTER_SEND_SAFETY")
      setup_execution_combo_row("MIDI output force", "ADV_MIDI_OUTPUT_FORCE")
      setup_execution_combo_row("TC output force", "ADV_TC_OUTPUT_FORCE")
      setup_execution_combo_row("Marker display safety", "ADV_MARKER_DISPLAY_SAFETY")
      setup_execution_combo_row("Lock/snap safety", "ADV_LOCK_SAFETY")
      reaper.ImGui_EndTable(ctx)
    end
    basic_table_pop_style(adv_style)
    if reaper.ImGui_Button(ctx, "HEALTH CHECK##advanced", 150, 0) then run_health_check_report() end
    reaper.ImGui_SameLine(ctx)
    if reaper.ImGui_Button(ctx, "SETUP AUDIT##advanced", 150, 0) then run_setup_audit_report() end
    reaper.ImGui_Dummy(ctx, 0, 5)
    reaper.ImGui_Text(ctx, "ShowEngine "..APP.ENGINE_VERSION)
    reaper.ImGui_Text(ctx, "AddMarker v0.1 | NoteMatrix(JSFX) v0.1")
  end

  if setup_message ~= "" then
    reaper.ImGui_Dummy(ctx, 0, 6)
    reaper.ImGui_Text(ctx, setup_message)
  end

  render_health_check_popup()
  render_setup_audit_popup()
  reaper.ImGui_Separator(ctx)
  setup_tabs_row()
  reaper.ImGui_Separator(ctx)

  local btn_w = math.floor((ROW_W_TOTAL - (SPACING*2)) / 3)
  push_button_color(C_GREEN)
  if reaper.ImGui_Button(ctx, "SAVE", btn_w, CTRL_H) then
    CONFIG_CORE.apply_setup_draft(true)
  end
  pop_button_color()

  reaper.ImGui_SameLine(ctx)
  push_button_color(C_YELL)
  if reaper.ImGui_Button(ctx, "APPLY", btn_w, CTRL_H) then
    CONFIG_CORE.apply_setup_draft(false)
  end
  pop_button_color()

  reaper.ImGui_SameLine(ctx)
  push_button_color(C_RED)
  if reaper.ImGui_Button(ctx, "CANCEL", btn_w, CTRL_H) then
    CONFIG_CORE.cancel_setup_draft()
  end
  pop_button_color()
end

function draw_main_tabs()
  reaper.ImGui_Separator(ctx)
  local tab_w = math.floor((ROW_W_TOTAL - (SPACING*2)) / 3)
  local function tab_button(label, key)
    push_button_color(main_tab == key and C_CYAN or C_BLUE)
    if reaper.ImGui_Button(ctx, label, tab_w, 26) then main_tab = key end
    pop_button_color()
  end
  tab_button("SONGS", "HOME")
  reaper.ImGui_SameLine(ctx)
  tab_button("NOTE MATRIX", "NOTE_MATRIX")
  reaper.ImGui_SameLine(ctx)
  tab_button("MARKERS", "MARKERS")
end

function render_note_matrix_page()
  reaper.ImGui_Text(ctx, "NOTE MATRIX")
  reaper.ImGui_Separator(ctx)
  reaper.ImGui_Text(ctx, "v0.2.8 placeholder")
  reaper.ImGui_Text(ctx, "Columns: Name / Ch / Note / FX")
  reaper.ImGui_Text(ctx, "FX status later: OK / CHANGED / MISSING")
end

function goto_marker_of_active_group(delta)
  local cur = reaper.GetCursorPosition()
  local candidates = {}
  local group = get_marker_group_by_id(active_marker_group_id)
  local limit_start, limit_end = nil, nil
  if marker_filter_mode ~= "TYPE" then
    local song_idx = get_current_region_index()
    if song_idx then limit_start, limit_end = get_song_region_by_index(song_idx) end
  end
  local _, nm, nr = reaper.CountProjectMarkers(0)
  for i=0,(nm+nr-1) do
    local rv,isrgn,pos,_,_,idx = reaper.EnumProjectMarkers(i)
    if rv and not isrgn and idx then
      local in_song = true
      if limit_start and limit_end then in_song = (pos >= limit_start and pos < limit_end) end
      if in_song then
        if marker_filter_mode == "TYPE" then
          local _, stored = reaper.GetProjExtState(0, "HORPI_SHOWENGINE_MARKER_TYPES", tostring(idx))
          if tonumber(stored) == tonumber(group.id) then candidates[#candidates+1] = {pos=pos, idx=idx} end
        else
          candidates[#candidates+1] = {pos=pos, idx=idx}
        end
      end
    end
  end
  table.sort(candidates, function(a,b) return a.pos < b.pos end)
  if #candidates == 0 then
    if marker_filter_mode == "TYPE" then
      marker_page_message = "No marker for active type: "..tostring(group.name)
    else
      marker_page_message = "No marker found."
    end
    return
  end
  if delta > 0 then
    for _,m in ipairs(candidates) do if m.pos > cur + 0.0001 then reaper.SetEditCurPos(m.pos, true, true); return end end
    reaper.SetEditCurPos(candidates[1].pos, true, true)
  else
    for i=#candidates,1,-1 do if candidates[i].pos < cur - 0.0001 then reaper.SetEditCurPos(candidates[i].pos, true, true); return end end
    reaper.SetEditCurPos(candidates[#candidates].pos, true, true)
  end
end

function render_markers_page()
  reaper.ImGui_Text(ctx, "MARKER TYPES")
  reaper.ImGui_Separator(ctx)

  local active_g = get_marker_group_by_id(active_marker_group_id)
  if marker_filter_mode == "TYPE" then
    reaper.ImGui_Text(ctx, "Active Marker Group: "..tostring(active_g.id).." - "..tostring(active_g.name))
  elseif marker_filter_mode == "ALL" then
    reaper.ImGui_Text(ctx, "Active Marker Group: ALL")
  else
    reaper.ImGui_Text(ctx, "Active Marker Group: NONE")
  end

  local small_w = math.floor((ROW_W_TOTAL - SPACING) / 2)
  push_button_color(marker_filter_mode == "ALL" and C_CYAN or C_BLUE)
  if reaper.ImGui_Button(ctx, "SELECT ALL##marker_select_all", small_w, 26) then
    set_marker_filter_mode("ALL")
    marker_page_message = ""
  end
  pop_button_color()
  reaper.ImGui_SameLine(ctx)
  push_button_color(marker_filter_mode == "NONE" and C_CYAN or C_BLUE)
  if reaper.ImGui_Button(ctx, "SELECT NONE##marker_select_none", small_w, 26) then
    set_marker_filter_mode("NONE")
    marker_page_message = ""
  end
  pop_button_color()

  reaper.ImGui_Spacing(ctx)
  local btn_w = math.floor((ROW_W_TOTAL - (SPACING*2)) / 3)
  local btn_h = 34
  local col_i = 0
  for _,g in ipairs(MARKER_GROUPS) do
    local active = (marker_filter_mode == "TYPE" and tonumber(active_marker_group_id) == tonumber(g.id))
    push_button_color(active and C_CYAN or C_BLUE)
    if reaper.ImGui_Button(ctx, tostring(g.id).."  "..g.name.."##marker_group_"..g.id, btn_w, btn_h) then
      set_active_marker_group(g.id)
      marker_page_message = ""
    end
    pop_button_color()
    col_i = col_i + 1
    if col_i % 3 ~= 0 then reaper.ImGui_SameLine(ctx) end
  end

  reaper.ImGui_Spacing(ctx)
  if marker_page_message ~= "" then reaper.ImGui_Text(ctx, marker_page_message) end

  reaper.ImGui_Separator(ctx)
  local qtr_w = math.floor((ROW_W_TOTAL - (SPACING*3)) / 4)
  if marker_filter_mode ~= "TYPE" then reaper.ImGui_BeginDisabled(ctx) end
  ctrl_button("ADD\nMARKER", C_BLUE, qtr_w, CTRL_H, function() add_cue_marker_region_numbered(active_marker_group_id) end, "ADD MARKER")
  if marker_filter_mode ~= "TYPE" then reaper.ImGui_EndDisabled(ctx) end
  reaper.ImGui_SameLine(ctx)
  ctrl_button("PREV", C_BLUE, qtr_w, CTRL_H, function() goto_marker_of_active_group(-1) end, "PREV MARKER TYPE")
  reaper.ImGui_SameLine(ctx)
  ctrl_button("NEXT", C_BLUE, qtr_w, CTRL_H, function() goto_marker_of_active_group(1) end, "NEXT MARKER TYPE")
  reaper.ImGui_SameLine(ctx)
  ctrl_button("EXPORT", C_YELL, qtr_w, CTRL_H, function()
    marker_page_message = "Marker export coming next: SELECTED / ALL. Data model prepared."
  end, "MARKER EXPORT")
end

function render_home_page()
  local active_idx = get_current_region_index()
  local indices = collect_existing_song_indices()

  -- SONG GRID
        local col = 0
        for _,idx in ipairs(indices) do
  local label = wrap_song_label(get_name_for_index(idx))
  local btn_label = string.format("%s##song_%d", label, idx)
  local is_active = (active_idx ~= nil and active_idx == idx)
  local is_del = delete_mode and delete_sel[idx]
  local is_reo = reorder_mode and reorder_sel[idx]
  local is_passive = is_song_passive(idx)

  if is_del then
    push_button_color(C_SEL_DELETE)
  elseif is_reo then
    push_button_color(C_SEL_REORDER)
  elseif is_passive then
    push_button_color(C_GREY)
  else
    push_button_color(is_active and C_CYAN or C_BLUE)
  end

  if reaper.ImGui_Button(ctx, btn_label, BTN_W, BTN_H) then
    if delete_mode then
      delete_order = toggle_pick(delete_sel, delete_order, idx)
    elseif reorder_mode then
      local now = reaper.time_precise and reaper.time_precise() or os.clock()
      local dbl = (last_reorder_click_idx == idx and (now - (last_reorder_click_time or 0)) < 0.35)
      last_reorder_click_idx = idx
      last_reorder_click_time = now
      if dbl then
        toggle_passive_song(idx)
      elseif not is_song_passive(idx) then
        reorder_order = toggle_pick(reorder_sel, reorder_order, idx)
      end
    else
      goto_index(idx)
    end
  end
  pop_button_color()

  col = col + 1
  if col % COLS ~= 0 then reaper.ImGui_SameLine(ctx) end
        end

        reaper.ImGui_Separator(ctx)

        -- ROW 1: TC MIDI / SMPTE / BOTH / CLICK / MIDI CTRL
        if delete_mode or reorder_mode then reaper.ImGui_BeginDisabled(ctx) end
        local tr_tc_midi = find_track_by_role("TC_MIDI")
        local tr_tc_smpte = find_track_by_role("TC_SMPTE")
        if not tr_tc_midi then reaper.ImGui_BeginDisabled(ctx) end
        ctrl_button("TIMECODE\nMIDI",  (tc_mode==0) and C_CYAN or C_BLUE, ROW1_BTN_W, CTRL_H, function() set_tc_mode(0) end, "TC MIDI")
        if not tr_tc_midi then reaper.ImGui_EndDisabled(ctx) end
        reaper.ImGui_SameLine(ctx)
        if not tr_tc_smpte then reaper.ImGui_BeginDisabled(ctx) end
        ctrl_button("TIMECODE\nSMPTE", (tc_mode==1) and C_CYAN or C_BLUE, ROW1_BTN_W, CTRL_H, function() set_tc_mode(1) end, "TC SMPTE")
        if not tr_tc_smpte then reaper.ImGui_EndDisabled(ctx) end
        reaper.ImGui_SameLine(ctx)
        if not (tr_tc_midi and tr_tc_smpte) then reaper.ImGui_BeginDisabled(ctx) end
        ctrl_button("TIMECODE\nBOTH",  (tc_mode==2) and C_CYAN or C_BLUE, ROW1_BTN_W, CTRL_H, function() set_tc_mode(2) end, "TC BOTH")
        if not (tr_tc_midi and tr_tc_smpte) then reaper.ImGui_EndDisabled(ctx) end
        reaper.ImGui_SameLine(ctx)

        local tr_click = find_track_by_role("CLICK")
        local click_on = tr_click and (get_mute(tr_click)==0)
        if not tr_click then reaper.ImGui_BeginDisabled(ctx) end
        ctrl_button("CLICK\nTRACK##click_track", click_on and C_CYAN or C_BLUE, ROW1_BTN_W, CTRL_H, toggle_click, "CLICK")
        if not tr_click then reaper.ImGui_EndDisabled(ctx) end
        reaper.ImGui_SameLine(ctx)

        local tr_mc = find_track_by_role("MIDI_CTRL")
        local mc_on = tr_mc and (get_mute(tr_mc)==0)
        if not tr_mc then reaper.ImGui_BeginDisabled(ctx) end
        ctrl_button("MSC\nTRACK##msc_track", mc_on and C_CYAN or C_BLUE, ROW1_BTN_W, CTRL_H, toggle_midi_control, "MIDI CTRL")
        if not tr_mc then reaper.ImGui_EndDisabled(ctx) end
        reaper.ImGui_Separator(ctx)

        if delete_mode or reorder_mode then reaper.ImGui_EndDisabled(ctx) end

        -- ROW 2: CREATE / EDIT / REORDER / DELETE
        local modes_active = delete_mode or reorder_mode

        if modes_active then reaper.ImGui_BeginDisabled(ctx) end
        ctrl_button("CREATE\nSONG", C_BLUE, BTN_W, CTRL_H, song_builder_dialog, "CREATE SONG")
        if modes_active then reaper.ImGui_EndDisabled(ctx) end
        reaper.ImGui_SameLine(ctx)

        if modes_active then reaper.ImGui_BeginDisabled(ctx) end
        ctrl_button("EDIT\nSONG", C_BLUE, BTN_W, CTRL_H, open_edit_song_dialog, "EDIT SONG")
        if modes_active then reaper.ImGui_EndDisabled(ctx) end
        reaper.ImGui_SameLine(ctx)

        if delete_mode then reaper.ImGui_BeginDisabled(ctx) end
        local reorder_label = "REORDER\nSETLIST"
        if reorder_mode then
  reorder_label = string.format("REORDER\nSELECTED %d/%d", #reorder_order, #get_active_logical_song_order())
        end
        ctrl_button(reorder_label, reorder_mode and C_SEL_REORDER or C_BLUE, BTN_W, CTRL_H, function()
  reorder_mode = not reorder_mode
  reaper.SetExtState("HORPI_SHOWENGINE","REORDER_MODE", reorder_mode and "1" or "0", true)
  if reorder_mode then
    delete_mode = false
    reaper.SetExtState("HORPI_SHOWENGINE","DELETE_MODE", "0", true)
    clear_delete(); clear_reorder()
  else
    apply_reorder_if_ready()
    clear_reorder()
  end
        end, "REORDER SETLIST")
        if delete_mode then reaper.ImGui_EndDisabled(ctx) end
        reaper.ImGui_SameLine(ctx)

        if reorder_mode then reaper.ImGui_BeginDisabled(ctx) end
        local del_count = 0
        for _,_ in pairs(delete_sel) do del_count = del_count + 1 end
        local delete_label = "DELETE\nSONG(S)"
        if delete_mode then
  delete_label = string.format("DELETE\nSELECTED %d", del_count)
        end
        ctrl_button(delete_label, delete_mode and C_SEL_DELETE or C_BLUE, BTN_W, CTRL_H, function()
  delete_mode = not delete_mode
  reaper.SetExtState("HORPI_SHOWENGINE","DELETE_MODE", delete_mode and "1" or "0", true)
  if delete_mode then
    reorder_mode = false
    reaper.SetExtState("HORPI_SHOWENGINE","REORDER_MODE", "0", true)
    clear_reorder(); clear_delete()
  else
    delete_selected_songs()
    reorder_mode = false
    reorder_order = {}
    reorder_sel = {}
    clear_delete()
  end
        end, "DELETE SONG(S)")
        if reorder_mode then reaper.ImGui_EndDisabled(ctx) end

        -- ROW 3: ADD MARKER (1/2) + PREV/NEXT (1/4 + 1/4)
        local half_w = math.floor((ROW_W_TOTAL - SPACING) / 2)
        local qtr_w  = math.floor((ROW_W_TOTAL - (SPACING*3)) / 4)
        if modes_active then reaper.ImGui_BeginDisabled(ctx) end
        ctrl_button("ADD MARKER", C_BLUE, half_w, CTRL_H, add_cue_marker_region_numbered, "ADD MARKER"); reaper.ImGui_SameLine(ctx)
        ctrl_button("PREV", C_BLUE, qtr_w, CTRL_H, function() goto_marker_of_active_group(-1) end, "PREV MARKER TYPE"); reaper.ImGui_SameLine(ctx)
        ctrl_button("NEXT", C_BLUE, qtr_w, CTRL_H, function() goto_marker_of_active_group(1) end, "NEXT MARKER TYPE")
        if modes_active then reaper.ImGui_EndDisabled(ctx) end

  draw_main_tabs()

  -- SONG modals
  render_new_song_modal()
  render_edit_song_modal()
end



-- =========================
-- Main loop
-- =========================
FLAGS = reaper.ImGui_WindowFlags_AlwaysAutoResize() | reaper.ImGui_WindowFlags_NoTitleBar()


function loop()
  if SETUP_CORE and SETUP_CORE.check_region_end_behavior then SETUP_CORE.check_region_end_behavior() end
  -- v0.4.5.11b: no forced SetNextWindowPos here.
  -- This avoids the ReaImGui monitor-list assertion seen on some setups.
  local visible, open = reaper.ImGui_Begin(ctx, '##HORPI_SHOWENGINE', true, FLAGS)
  if open == nil then open = true end

  if visible then
    local want_close = draw_window_header()

    reaper.ImGui_PushStyleVar(ctx, reaper.ImGui_StyleVar_ItemSpacing(), SPACING, SPACING)

    if setup_open then
      render_setup_overlay()
    else
      if main_tab == "NOTE_MATRIX" then
        render_note_matrix_page()
        draw_main_tabs()
      elseif main_tab == "MARKERS" then
        render_markers_page()
        draw_main_tabs()
      else
        render_home_page()      end
    end

    reaper.ImGui_PopStyleVar(ctx)
    reaper.ImGui_End(ctx)

    if want_close then
      open = false
    end
  end

  if open then
    reaper.defer(loop)
  else
    if reaper.ImGui_DestroyContext then reaper.ImGui_DestroyContext(ctx) end
  end
end

run_startup_once()

reaper.defer(loop)
