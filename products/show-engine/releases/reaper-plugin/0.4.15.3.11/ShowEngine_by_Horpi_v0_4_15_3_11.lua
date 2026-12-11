-- @description ShowEngine by Horpi [ReaImGui]
-- @version 0.4.15.4
-- @author Horpi

-- =============================================================================
-- ShowEngine by Horpi  |  Version: v0.4.15.4  |  REAPER Lua / ReaImGui
-- =============================================================================
-- v0.4.15.1: STRUCTURE pass.
-- v0.4.15.2: local variable limit fix.
-- v0.4.15.3: Language live switching, palette/brightness color system.
-- v0.4.15.4: UI prefs (lang/palette/brightness) now GLOBAL across all projects.
--            Horpi palette restored to exact original v0.4.15 colors.
-- =============================================================================


-- =============================================================================
-- [1] DEPENDENCY CHECK
-- =============================================================================

if not reaper.ImGui_CreateContext then
  reaper.ShowMessageBox("ReaImGui not found.\nInstall via ReaPack: 'ReaImGui'.", "ShowEngine", 0)
  return
end

local HAS_SWS = reaper.JS_Dialog_BrowseForFolder ~= nil


-- =============================================================================
-- [2] VERSION
-- =============================================================================

VERSION = {
  plugin = "0.4.15.3",
  marker = "1.0.0",
  jsfx   = "1.0.0",
  matrix = "0.0.0",
  remote = "0.0.0",
}
APP = { NAME="ShowEngine by Horpi", ENGINE_VERSION="v0.4.15.3" }


-- =============================================================================
-- [3] DATA DEFINITIONS
-- Lists, option sets, palettes. Not state, not style, not functions.
-- =============================================================================

DATA = {

  SETUP_TABS = {
    {label="Basic",         key="BASIC"},
    {label="Create Song",   key="CREATE"},
    {label="Export",        key="EXPORT"},
    {label="Customization", key="CUSTOMIZE"},
    {label="Advanced",      key="ADVANCED"},
  },

  -- Track role rows shown in Basic Setup.
  -- Order: HD, SMPTE, MIDI TC, Drum, Click, Show Control, Visual
  TRACK_ROLE_ROWS = {
    {key="HD_AUDIO",  label="HD track",       enable="ENABLE_HD_AUDIO",  name="TRACK_HD_AUDIO",  auto="",                     route="ROUTE_HD_AUDIO"},
    {key="TC_SMPTE",  label="Timecode SMPTE", enable="ENABLE_TC_SMPTE",  name="TRACK_TC_SMPTE",  auto="AUTO_CREATE_TC_SMPTE", route="ROUTE_TC_SMPTE"},
    {key="TC_MIDI",   label="Timecode MIDI",  enable="ENABLE_TC_MIDI",   name="TRACK_TC_MIDI",   auto="AUTO_CREATE_TC_MIDI",  route="ROUTE_TC_MIDI"},
    {key="DRUM_STEM", label="Drum stem",      enable="ENABLE_DRUM_STEM", name="TRACK_DRUM_STEM", auto="",                     route="ROUTE_DRUM_STEM"},
    {key="CLICK",     label="Click",          enable="ENABLE_CLICK",     name="TRACK_CLICK",     auto="AUTO_CREATE_CLICK",    route="ROUTE_CLICK"},
    {key="MIDI_CTRL", label="Show Control",   enable="ENABLE_MIDI_CTRL", name="TRACK_MIDI_CTRL", auto="",                     route="ROUTE_MIDI_CTRL"},
    {key="VISUAL",    label="Visual",         enable="ENABLE_VISUAL",    name="TRACK_VISUAL",    auto="",                     route="ROUTE_VISUAL"},
  },

  -- Health Check uses same order
  TRACK_ROLE_STATUS = {
    {label="HD",       name="TRACK_HD_AUDIO",  enable="ENABLE_HD_AUDIO"},
    {label="SMPTE TC", name="TRACK_TC_SMPTE",  enable="ENABLE_TC_SMPTE",  master_off=true},
    {label="MIDI TC",  name="TRACK_TC_MIDI",   enable="ENABLE_TC_MIDI",   master_off=true},
    {label="Stem",     name="TRACK_DRUM_STEM", enable="ENABLE_DRUM_STEM"},
    {label="Click",    name="TRACK_CLICK",     enable="ENABLE_CLICK"},
    {label="MSC",      name="TRACK_MIDI_CTRL", enable="ENABLE_MIDI_CTRL", master_off=true},
    {label="Visual",   name="TRACK_VISUAL",    enable="ENABLE_VISUAL",    master_off=true},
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

  LANGUAGE_OPTIONS      = {"🇬🇧 English", "🇩🇪 Deutsch", "🇭🇺 Magyar"},
  BRIGHTNESS_OPTIONS    = {"Dark", "Light"},
  PALETTE_OPTIONS       = {"Horpi","Classic Console","GrandMA2","GrandMA3","ChamSys","Military","Candy","Forest","Wood","VIP Black","VIP White","Aqua"},
  SPLIT_MODE_OPTIONS    = {"KEEP_STEREO","LEFT_HD_RIGHT_TC","LEFT_TC_RIGHT_HD"},
  EXPORT_FORMAT_OPTIONS = {"HTML","CSV","XML","HTML+CSV"},
  EXPORT_THEME_OPTIONS  = {"BW","COLOR"},
  DEVICE_OPTIONS        = {"Auto","Default","Device 1","Device 2","Device 3","Manual"},
  SAMPLE_RATE_OPTIONS   = {"Auto","44100","48000","96000"},
  REGION_END_OPTIONS    = {"STAY","BACK_TO_START","NEXT_SONG"},
  ADVANCED_RULE_OPTIONS = {"OFF","PLUGIN_START","EVERY_FUNCTION","START_AND_EVERY_FUNCTION"},
  ADVANCED_RULE_LABELS  = {
    OFF="Off", PLUGIN_START="Plugin start",
    EVERY_FUNCTION="Every function", START_AND_EVERY_FUNCTION="Start + every function"
  },

  MARKER_COLOR_PRESETS = {
    {"White",255,255,255,true},{"Red",255,0,0,true},{"Orange",255,120,0,true},{"Yellow",255,230,0,true},
    {"Lime",160,255,0,true},{"Green",0,220,80,true},{"Turq",0,220,170,true},{"Cyan",0,210,255,true},
    {"LtBlue",110,190,255,true},{"Blue",40,90,255,false},{"Purple",150,80,255,true},{"Magenta",220,0,255,true},
    {"Pink",255,90,190,true},{"CTO",255,170,90,true},{"CTB",150,210,255,true},{"Black",0,0,0,false},
  },

  PALETTES = {
    ["Horpi"]          ={{8,18,42},{16,50,94},{38,105,180},{80,170,255}},
    ["Classic Console"]={{32,34,36},{70,74,78},{116,122,128},{185,190,196}},
    ["GrandMA2"]       ={{3,3,3},{28,18,10},{255,110,15},{255,175,60}},
    ["GrandMA3"]       ={{8,8,10},{34,34,38},{198,198,204},{246,246,248}},
    ["ChamSys"]        ={{6,16,36},{20,60,110},{120,150,180},{205,220,235}},
    ["Military"]       ={{27,34,22},{62,73,46},{132,117,75},{210,190,145}},
    ["Candy"]          ={{60,20,80},{0,210,255},{255,80,210},{255,240,60}},
    ["Forest"]         ={{18,34,24},{42,82,55},{104,150,94},{190,220,170}},
    ["Wood"]           ={{28,14,8},{88,42,22},{180,92,45},{255,190,120}},
    ["VIP Black"]      ={{2,2,3},{18,18,20},{170,125,35},{245,205,90}},
    ["VIP White"]      ={{235,238,242},{248,248,248},{190,220,255},{90,170,255}},
    ["Aqua"]           ={{5,28,42},{0,110,150},{0,210,210},{70,255,180}},
  },
}

function data_values(list, field)
  local out = {}
  for _,item in ipairs(list or {}) do
    if type(item)=="table" then out[#out+1]=item[field or "label"] or item[1] or "" else out[#out+1]=item end
  end
  return out
end


-- =============================================================================
-- [4] CONFIG / DEFAULTS
-- =============================================================================

local CONFIG_SECTION = "HORPI_SHOWENGINE_CONFIG"
local UI_SECTION     = "HORPI_SHOWENGINE_UI"  -- global (cross-project) UI prefs

-- Keys that are global (same across all projects)
local UI_GLOBAL_KEYS = {
  UI_LANGUAGE=true, UI_BRIGHTNESS=true, UI_PALETTE_PACK=true,
  UI_COLOR_THEME=true, HOME_NAV_MODE=true,
}

local DEFAULT_CONFIG = {
  TRACK_TC_MIDI   = "TIMECODE (MIDI)",
  TRACK_TC_SMPTE  = "TIMECODE (SMPTE)",
  TRACK_MIDI_CTRL = "MIDI CONTROL (MSC)",
  TRACK_CLICK     = "CLICK",
  TRACK_HD_AUDIO  = "HD",
  TRACK_DRUM_STEM = "DRUM STEM",
  TRACK_SHOW_ROOT = "SHOW CONTROL",
  TRACK_VISUAL    = "VISUAL",

  FIRST_START_MIN="5", SONG_GAP_MIN="5", SONG_LEN_MIN="5",
  DEFAULT_BPM="120", DEFAULT_CLICK="4/4",
  FIRST_TIMECODE="01:00:00:00", TIMECODE_STEP="00:30:00:00",
  DEFAULT_FPS="25", REGION_END_BEHAVIOR="STAY",

  ENABLE_TC_MIDI="1", ENABLE_TC_SMPTE="1", ENABLE_CLICK="1",
  ENABLE_HD_AUDIO="1", ENABLE_DRUM_STEM="1", ENABLE_MIDI_CTRL="1", ENABLE_VISUAL="1",

  AUTO_CREATE_TC_MIDI="0", AUTO_CREATE_TC_SMPTE="0", AUTO_CREATE_MIDI_CTRL="0",
  AUTO_CREATE_CLICK="0", AUTO_CREATE_HD_AUDIO="0", AUTO_CREATE_DRUM_STEM="0", AUTO_CREATE_VISUAL="0",

  ROUTE_TC_MIDI="MIDI OUT", ROUTE_TC_SMPTE="OUT 3/4", ROUTE_MIDI_CTRL="MIDI OUT",
  ROUTE_CLICK="MASTER 1/2", ROUTE_HD_AUDIO="MASTER 1/2", ROUTE_DRUM_STEM="MASTER 1/2", ROUTE_VISUAL="None",

  SHOW_BAND_NAME="", SHOW_VENUE="tour", SHOW_DATE=os.date("%Y"), SHOW_VERSION="1.0",
  SHOW_VENUE_CUSTOM="0", SHOW_DATE_CUSTOM="0", SHOW_VERSION_CUSTOM="0",

  HARDWARE_AUDIO_DEVICE="", HARDWARE_MIDI_DEVICE="", HARDWARE_SAMPLE_RATE="Auto",

  CREATE_SPLIT_MODE="KEEP_STEREO", CREATE_RENAME_FROM_FILENAME="1",
  CREATE_IMPORT_LOCK_ITEMS="1", CREATE_AUTO_ROUTE="1",

  EXPORT_FILE_FORMAT="HTML", EXPORT_THEME="BW", EXPORT_BAND_NAME="", EXPORT_OUTPUT_FOLDER="",

  EXPORT_INCLUDE_DIRECTOR="1", EXPORT_INCLUDE_LIGHT="1", EXPORT_INCLUDE_FOLLOW="1",
  EXPORT_INCLUDE_SFX="1",     EXPORT_INCLUDE_LASER="1",  EXPORT_INCLUDE_VISUAL="1",
  EXPORT_INCLUDE_MOTION="1",  EXPORT_INCLUDE_SOUND="1",  EXPORT_INCLUDE_CUSTOM="1",
  MARKER_EXPORT_INCLUDE_DIRECTOR="1", MARKER_EXPORT_INCLUDE_LIGHT="1",
  MARKER_EXPORT_INCLUDE_FOLLOW="1",   MARKER_EXPORT_INCLUDE_SFX="1",
  MARKER_EXPORT_INCLUDE_LASER="1",    MARKER_EXPORT_INCLUDE_VISUAL="1",
  MARKER_EXPORT_INCLUDE_MOTION="1",   MARKER_EXPORT_INCLUDE_SOUND="1",
  MARKER_EXPORT_INCLUDE_CUSTOM="1",

  UI_LANGUAGE="🇬🇧 English", UI_BRIGHTNESS="Dark",
  UI_COLOR_THEME="Horpi", UI_PALETTE_PACK="Horpi",

  -- Songs page Prev/Next mode: "SONG" = song navigation, "MARKER" = marker group navigation
  HOME_NAV_MODE="SONG",

  MARKER_SETUP_ENABLE_DIRECTOR="1", MARKER_SETUP_ENABLE_LIGHT="1",
  MARKER_SETUP_ENABLE_FOLLOW="1",   MARKER_SETUP_ENABLE_SFX="1",
  MARKER_SETUP_ENABLE_LASER="1",    MARKER_SETUP_ENABLE_VISUAL="1",
  MARKER_SETUP_ENABLE_MOTION="1",   MARKER_SETUP_ENABLE_SOUND="1",
  MARKER_SETUP_ENABLE_CUSTOM="1",   MARKER_SETUP_NAME_CUSTOM="Custom",

  MARKER_SETUP_COLOR_DIRECTOR="210,210,210", MARKER_SETUP_COLOR_LIGHT="80,170,255",
  MARKER_SETUP_COLOR_FOLLOW="180,220,255",   MARKER_SETUP_COLOR_SFX="255,140,70",
  MARKER_SETUP_COLOR_LASER="80,255,120",     MARKER_SETUP_COLOR_VISUAL="255,110,190",
  MARKER_SETUP_COLOR_MOTION="200,120,255",   MARKER_SETUP_COLOR_SOUND="255,230,80",
  MARKER_SETUP_COLOR_CUSTOM="0,0,0",

  MARKER_SETUP_HOTKEY_DIRECTOR="", MARKER_SETUP_HOTKEY_LIGHT="",
  MARKER_SETUP_HOTKEY_FOLLOW="",   MARKER_SETUP_HOTKEY_SFX="",
  MARKER_SETUP_HOTKEY_LASER="",    MARKER_SETUP_HOTKEY_VISUAL="",
  MARKER_SETUP_HOTKEY_MOTION="",   MARKER_SETUP_HOTKEY_SOUND="",
  MARKER_SETUP_HOTKEY_CUSTOM="",

  ADV_TIMEBASE_SAFETY="EVERY_FUNCTION", ADV_MASTER_SEND_SAFETY="EVERY_FUNCTION",
  ADV_MIDI_OUTPUT_FORCE="PLUGIN_START", ADV_TC_OUTPUT_FORCE="PLUGIN_START",
  ADV_MARKER_DISPLAY_SAFETY="PLUGIN_START", ADV_LOCK_SAFETY="OFF",

  AUTO_RUNTIME_SAFETY="1", FORCE_TIMEBASE="1",
  SHOW_CONTROL_MASTER_OFF="1", DELETE_CLOSE_GAP="0",

  -- Future: Remote (placeholder)
  REMOTE_ENABLE="0", REMOTE_PROTOCOL="OSC",
  REMOTE_HOST="", REMOTE_PORT="8000", REMOTE_DEVICE="",

  -- Future: Backup (placeholder)
  BACKUP_ENABLE="0", BACKUP_INTERVAL="15", BACKUP_FOLDER="",
}

local CONFIG = {}

function cfg_get(key, fallback)
  fallback = fallback or DEFAULT_CONFIG[key] or ""
  if UI_GLOBAL_KEYS[key] then
    -- UI prefs: global ExtState (same across all projects)
    local val = reaper.GetExtState(UI_SECTION, key)
    if val ~= nil and val ~= "" then return val end
    return fallback
  end
  -- Project config: per-project ProjExtState
  if reaper.GetProjExtState then
    local rv, val = reaper.GetProjExtState(0, CONFIG_SECTION, key)
    if rv==1 and val ~= nil and val ~= "" then return val end
  end
  local val = reaper.GetExtState(CONFIG_SECTION, key)
  if val ~= nil and val ~= "" then return val end
  return fallback
end

function cfg_set(key, value)
  value = tostring(value or "")
  if UI_GLOBAL_KEYS[key] then
    -- UI prefs: global ExtState, persists across sessions and projects
    reaper.SetExtState(UI_SECTION, key, value, true)
    return
  end
  if reaper.SetProjExtState then reaper.SetProjExtState(0, CONFIG_SECTION, key, value)
  else reaper.SetExtState(CONFIG_SECTION, key, value, true) end
end

function cfg_bool(key)
  return tostring(CONFIG[key] or DEFAULT_CONFIG[key] or "0") == "1"
end

function cfg_num(key, fallback, lo, hi)
  local v = tonumber(CONFIG[key] or DEFAULT_CONFIG[key]) or fallback
  if lo and v < lo then v = lo end
  if hi and v > hi then v = hi end
  return v
end

function load_config()
  for k,v in pairs(DEFAULT_CONFIG) do CONFIG[k] = cfg_get(k, v) end
end

function save_config()
  for k,_ in pairs(DEFAULT_CONFIG) do cfg_set(k, CONFIG[k] or DEFAULT_CONFIG[k]) end
  load_config()
end

load_config()


-- =============================================================================
-- [5] STYLE / COLORS / SIZES
-- apply_style() rebuilds C_BLUE / C_CYAN from UI_PALETTE_PACK + UI_BRIGHTNESS.
-- All other functional colors (green/red/yellow) are FIXED and never palette-driven.
-- =============================================================================

local ctx = reaper.ImGui_CreateContext("ShowEngine by Horpi")

local ACT_INSERT_CLICK_SOURCE = 40013
local ACT_INSERT_TIMECODE_GEN = 40208

FLAGS = reaper.ImGui_WindowFlags_AlwaysAutoResize() | reaper.ImGui_WindowFlags_NoTitleBar()

local ORIGINAL_BTN_W = 180
local ORIGINAL_SPACING = 8
local BTN_W   = math.floor((ORIGINAL_BTN_W * 0.60) * 0.90)
local BTN_H   = math.floor(44 * 0.95)
local CTRL_H  = BTN_H
local SPACING = (ORIGINAL_SPACING * 0.75)
local COLS    = 4
local SONGS_CAP = 40
local ROW_W_TOTAL = (BTN_W * 4) + (SPACING * 3)
local ROW1_BTN_W  = math.floor((ROW_W_TOTAL - (SPACING * 4)) / 5)

function col(r,g,b,a) return reaper.ImGui_ColorConvertDouble4ToU32(r/255,g/255,b/255,a/255) end

-- Curated UI colors per palette.
-- btn  = default/idle button color
-- act  = active/selected button color
-- Only these two change per palette. Everything else stays fixed.
local PALETTE_UI = {
  ["Horpi"]          = { btn={110,170,220}, act={ 70,220,220} },  -- original v0.4.15 blues
  ["Classic Console"]= { btn={72,  76, 82}, act={148,153,160} },  -- neutral greys
  ["GrandMA2"]       = { btn={62,  38, 12}, act={215, 90,  8} },  -- dark warm + MA orange
  ["GrandMA3"]       = { btn={44,  44, 52}, act={175,175,185} },  -- dark cool + MA3 silver
  ["ChamSys"]        = { btn={22,  62,108}, act={108,142,174} },  -- ChamSys blue tones
  ["Military"]       = { btn={52,  62, 38}, act={118,105, 65} },  -- olive dark + khaki
  ["Candy"]          = { btn={105, 40,128}, act={  0,185,230} },  -- deep purple + candy cyan
  ["Forest"]         = { btn={35,  68, 44}, act={ 88,132, 78} },  -- dark forest + leaf green
  ["Wood"]           = { btn={72,  35, 16}, act={155, 75, 35} },  -- dark wood + warm brown
  ["VIP Black"]      = { btn={20,  20, 24}, act={158,115, 25} },  -- near-black + gold
  ["VIP White"]      = { btn={170,188,212}, act={ 72,148,228} },  -- light steel + blue
  ["Aqua"]           = { btn={  0, 90,125}, act={  0,185,192} },  -- deep teal + aqua
}

-- Light mode: brighten both btn and act
local function brighten(c, f)
  return { math.min(255,math.floor(c[1]*f)), math.min(255,math.floor(c[2]*f)), math.min(255,math.floor(c[3]*f)) }
end

-- Global UI colors — only C_BLUE and C_CYAN change per palette/brightness.
-- Functional colors are ALWAYS fixed so the UI stays readable regardless of theme.
C_BLUE        = col(110,170,220,255)   -- default button    → palette-driven
C_CYAN        = col( 70,220,220,255)   -- active/selected   → palette-driven
C_GREEN       = col(90, 230,110,255)   -- create / positive  FIXED
C_YELL        = col(245,225, 90,255)   -- warning / dry run  FIXED
C_SEL_REORDER = col(245,225, 90,255)   -- reorder mode       FIXED
C_SEL_DELETE  = col(230, 90, 90,255)   -- delete mode        FIXED
C_RED         = col(230, 90, 90,255)   -- close / cancel     FIXED
C_NEXT        = col(170,220,170,255)   -- prev/next nav      FIXED
C_GREY        = col(105,105,105,255)   -- passive / disabled FIXED
C_TEXT        = col(  0,  0,  0,255)   -- button label text  FIXED

function apply_style()
  local key = tostring(CONFIG.UI_PALETTE_PACK or "Horpi")
  local ui  = PALETTE_UI[key] or PALETTE_UI["Horpi"]
  local is_light = (CONFIG.UI_BRIGHTNESS == "Light")
  local bf = is_light and 1.5 or 1.0

  local btn = is_light and brighten(ui.btn, bf) or ui.btn
  local act = is_light and brighten(ui.act, bf) or ui.act

  C_BLUE = col(btn[1], btn[2], btn[3], 255)
  C_CYAN = col(act[1], act[2], act[3], 255)
  -- All other colors stay FIXED — no changes here
end

UI_STYLE = {
  SETUP = {
    HEADER_H=22, DIVIDER_TOP=2, DIVIDER_BOTTOM=2,
    TRACK_ROLE_W=134, TRACK_USED_W=30, TRACK_AUTO_W=26,
    TRACK_NAME_W=104, TRACK_ROUTE_W=72,
    CREATE_LABEL_W=210, CREATE_MID_W=58, CREATE_VALUE_W=120,
    EXPORT_LABEL_W=210, EXPORT_MID_W=58, EXPORT_VALUE_W=120,
    CUSTOM_LABEL_W=190, CUSTOM_MID_W=34, CUSTOM_VALUE_W=150,
    CUSTOM_MARKER_NO_W=26, CUSTOM_MARKER_ENABLE_W=42,
    CUSTOM_MARKER_TYPE_W=128, CUSTOM_MARKER_COLOR_W=108, CUSTOM_MARKER_HOTKEY_W=54,
    COLOR_SWATCH_W=84, ADV_LABEL_W=188, ADV_GAP_W=104, ADV_CURRENT_W=92,
  },
  COLORS = {
    HEADER_BG   = {54,54,58,255},
    HEADER_TEXT = {250,250,250,255},
    PATH_TEXT   = {170,170,175,255},
  }
}

function ui_color_rgba(c)
  return reaper.ImGui_ColorConvertDouble4ToU32((c[1] or 0)/255,(c[2] or 0)/255,(c[3] or 0)/255,(c[4] or 255)/255)
end


-- =============================================================================
-- [6] LANGUAGE / TEXTS
-- T("key") returns string for active language.
-- apply_language() reads CONFIG.UI_LANGUAGE and sets LANG_IDX.
-- Called at startup and after every Save/Apply.
-- =============================================================================

local LANG_IDX = 1  -- 1=EN  2=DE  3=HU

function apply_language()
  local lang = tostring(CONFIG.UI_LANGUAGE or "")
  if     lang:find("Deutsch") or lang:find("DE") then LANG_IDX = 2
  elseif lang:find("Magyar")  or lang:find("HU") then LANG_IDX = 3
  else                                                 LANG_IDX = 1 end
end

function T(key)
  local t = TEXTS[key]
  if not t then return "["..tostring(key).."]" end
  return t[LANG_IDX] or t[1] or "["..tostring(key).."]"
end

TEXTS = {
  -- App
  app_name            = {"ShowEngine by Horpi",       "ShowEngine by Horpi",      "ShowEngine by Horpi"},
  -- Main tabs
  tab_songs           = {"SONGS",                     "SONGS",                    "DALOK"},
  tab_matrix          = {"NOTE MATRIX",               "NOTE MATRIX",              "NOTA MATRIX"},
  tab_markers         = {"MARKERS",                   "MARKER",                   "MARKEREK"},
  -- Home: song grid controls
  btn_create_song     = {"CREATE\nSONG",              "SONG\nERSTELLEN",          "DAL\nLÉTREHOZ"},
  btn_edit_song       = {"EDIT\nSONG",                "SONG\nBEARBEITEN",         "DAL\nSZERKESZT"},
  btn_reorder_setlist = {"REORDER\nSETLIST",          "SETLIST\nORDNEN",          "SETLIST\nSORREND"},
  btn_delete_songs    = {"DELETE\nSONG(S)",           "SONG(S)\nLÖSCHEN",         "DAL(OK)\nTÖRÖL"},
  btn_add_marker      = {"ADD MARKER",                "MARKER HINZUF.",           "MARKER HOZZÁAD"},
  btn_prev            = {"PREV",                      "ZURÜCK",                   "ELŐZŐ"},
  btn_next            = {"NEXT",                      "WEITER",                   "KÖVETKEZŐ"},
  -- Home: TC/Click/MSC row
  btn_tc_midi         = {"TIMECODE\nMIDI",            "TIMECODE\nMIDI",           "TIMEKÓD\nMIDI"},
  btn_tc_smpte        = {"TIMECODE\nSMPTE",           "TIMECODE\nSMPTE",          "TIMEKÓD\nSMPTE"},
  btn_tc_both         = {"TIMECODE\nBOTH",            "TIMECODE\nBEIDES",         "TIMEKÓD\nMINDKETTŐ"},
  btn_click_track     = {"CLICK\nTRACK",              "CLICK\nSPUR",              "KLIKK\nSÁV"},
  btn_msc_track       = {"MSC\nTRACK",                "MSC\nSPUR",                "MSC\nSÁV"},
  -- New Song modal
  ns_title            = {"NEW SONG",                  "NEUER SONG",               "ÚJ DAL"},
  ns_field_name       = {"Name",                      "Name",                     "Név"},
  ns_field_length     = {"HD Length (min)",           "HD-Länge (min)",           "HD Hossz (perc)"},
  ns_field_tc         = {"Timecode",                  "Timecode",                 "Timekód"},
  ns_field_bpm        = {"BPM / Click",               "BPM / Click",              "BPM / Klikk"},
  ns_btn_save_default = {"SAVE DEFAULT",              "ALS STANDARD SPEICHERN",   "ALAPÉRT. MENT"},
  ns_btn_create_exit  = {"CREATE + EXIT",             "ERSTELLEN + SCHLIESSEN",   "LÉTREHOZ + KILÉP"},
  ns_btn_create_next  = {"CREATE + NEXT",             "ERSTELLEN + WEITER",       "LÉTREHOZ + KÖVETKEZŐ"},
  ns_btn_exit         = {"EXIT",                      "SCHLIESSEN",               "KILÉP"},
  -- Edit Song modal
  es_title            = {"EDIT SONG",                 "SONG BEARBEITEN",          "DAL SZERKESZTÉSE"},
  es_field_name       = {"Name",                      "Name",                     "Név"},
  es_field_tc         = {"Timecode",                  "Timecode",                 "Timekód"},
  es_field_bpm        = {"BPM / Click",               "BPM / Click",              "BPM / Klikk"},
  es_btn_prev         = {"PREV SONG",                 "VORHERIGER SONG",          "ELŐZŐ DAL"},
  es_btn_next         = {"NEXT SONG",                 "NÄCHSTER SONG",            "KÖVETKEZŐ DAL"},
  es_btn_apply        = {"APPLY",                     "ANWENDEN",                 "ALKALMAZ"},
  es_btn_apply_exit   = {"APPLY + EXIT",              "ANWENDEN + SCHLIESSEN",    "ALKALMAZ + KILÉP"},
  es_btn_exit         = {"EXIT",                      "SCHLIESSEN",               "KILÉP"},
  -- Markers page
  btn_export_markers  = {"EXPORT",                    "EXPORTIEREN",              "EXPORTÁL"},
  btn_all_markers     = {"ALL",                       "ALLE",                     "ÖSSZES"},
  btn_song_markers    = {"SONG",                      "SONG",                     "DAL"},
  -- Setup
  setup_title         = {"SETUP",                     "EINSTELLUNGEN",            "BEÁLLÍTÁSOK"},
  setup_save          = {"SAVE",                      "SPEICHERN",                "MENTÉS"},
  setup_apply         = {"APPLY",                     "ANWENDEN",                 "ALKALMAZ"},
  setup_cancel        = {"CANCEL",                    "ABBRECHEN",                "MÉGSEM"},
  setup_browse        = {"BROWSE",                    "SUCHEN",                   "TALLÓZ"},
  -- Setup: Customization section
  cust_language       = {"Language",                  "Sprache",                  "Nyelv"},
  cust_brightness     = {"Brightness",                "Helligkeit",               "Fényerő"},
  cust_palette        = {"Palette pack",              "Palette-Pack",             "Paletta csomag"},
  cust_palette_prev   = {"Palette preview",           "Palette-Vorschau",         "Paletta előnézet"},
  cust_nav_mode       = {"Songs page navigation",     "Songs-Navigation",         "Dalok oldal navigáció"},
  -- Health / audit popups
  health_check_title  = {"SHOW HEALTH CHECK",         "SHOW HEALTH CHECK",        "SHOW ÁLLAPOTELLENŐRZÉS"},
  setup_audit_title   = {"SETUP AUDIT",               "SETUP AUDIT",              "SETUP AUDIT"},
  btn_close           = {"CLOSE",                     "SCHLIESSEN",               "BEZÁR"},
  btn_health_check    = {"HEALTH CHECK",              "HEALTH CHECK",             "ÁLLAPOTELLENŐRZÉS"},
  btn_setup_audit     = {"SETUP AUDIT",               "SETUP AUDIT",              "SETUP AUDIT"},
  -- Future placeholders
  matrix_placeholder  = {"Note Matrix - coming soon", "Note Matrix - kommt bald", "Nota Matrix - hamarosan"},
  remote_placeholder  = {"Remote - coming soon",      "Remote - kommt bald",      "Remote - hamarosan"},
}



-- =============================================================================
-- [7] STATE
-- All runtime state variables in one place.
-- =============================================================================

local setup_open         = false
local setup_draft        = nil
local setup_message      = ""
local setup_page         = "BASIC"
local main_tab           = "HOME"
local setup_anchor_right = 0
local setup_anchor_y     = 0
local setup_just_toggled = false

local MARKER_GROUPS = DATA.MARKER_GROUPS
local active_marker_group_id = tonumber(reaper.GetExtState("HORPI_SHOWENGINE","ACTIVE_MARKER_GROUP_ID")) or 1
local marker_filter_mode     = reaper.GetExtState("HORPI_SHOWENGINE","MARKER_FILTER_MODE")
if marker_filter_mode == "" then marker_filter_mode = "TYPE" end
local marker_page_message    = ""

local health_check_open   = false
local health_check_report = ""
local setup_audit_open    = false
local setup_audit_report  = ""
local dry_run_enabled     = false

local reorder_mode = (reaper.GetExtState("HORPI_SHOWENGINE","REORDER_MODE") == "1")
local delete_mode  = (reaper.GetExtState("HORPI_SHOWENGINE","DELETE_MODE")  == "1")
local reorder_sel, reorder_order = {}, {}
local delete_sel,  delete_order  = {}, {}
local last_reorder_click_idx  = nil
local last_reorder_click_time = 0

local tc_mode = tonumber(reaper.GetExtState("HORPI_SHOWENGINE","TC_MODE")) or 2

local NS_DEF_TC_ON    = (reaper.GetExtState("HORPI_SHOWENGINE","NS_TC_ON")    ~= "0")
local NS_DEF_BPM_ON   = (reaper.GetExtState("HORPI_SHOWENGINE","NS_BPM_ON")   ~= "0")
local NS_DEF_CLICK_ON = (reaper.GetExtState("HORPI_SHOWENGINE","NS_CLICK_ON") ~= "0")
local NS_DEF_TS       = reaper.GetExtState("HORPI_SHOWENGINE","NS_TS")
if NS_DEF_TS == "" then NS_DEF_TS = "4/4" end

local new_song_open = false
local ns_name,ns_bpm,ns_len,ns_tc,ns_ts,ns_fps = "","120","5","",NS_DEF_TS,"25"
local ns_hd_file,ns_tc_file,ns_drum_file = "","",""
local ns_tc_on,ns_bpm_on,ns_click_on = NS_DEF_TC_ON,NS_DEF_BPM_ON,NS_DEF_CLICK_ON
local ns_keep_open = true

local edit_song_open = false
local es_song_idx    = nil
local es_name,es_bpm,es_tc,es_ts,es_fps = "","","","4/4","25"
local es_has_bpm,es_has_tc,es_has_click = false,false,false
local es_region_start,es_region_end = 0.0,0.0

local CLICK_OPTIONS = {"1/1","1/2","1/4","2/4","4/4","2/8","4/8","8/8","Custom [a/b]"}
local FPS_OPTIONS   = {"23.976","24","25","29.97 DF","29.97 ND","30"}

-- Future: Log (placeholder)
local LOG_ENTRIES    = {}
local log_panel_open = false

-- Future: Backup (placeholder)
local backup_last_time = 0
local backup_enabled   = false

-- Future: Remote (placeholder)
local remote_connected = false
local remote_status    = "OFF"

-- Future: TC clock (placeholder)
local tc_clock_string = "--:--:--:--"

local TRACK_TC_MIDI,TRACK_TC_SMPTE,TRACK_MIDI_CTRL,TRACK_CLICK,TRACK_HD_AUDIO,TRACK_DRUM_STEM,TRACK_SHOW_ROOT,TRACK_VISUAL
local TRACK_ALIASES = {}

function rebuild_track_aliases()
  TRACK_ALIASES = {
    TC_MIDI={TRACK_TC_MIDI}, TC_SMPTE={TRACK_TC_SMPTE}, MIDI_CTRL={TRACK_MIDI_CTRL},
    CLICK={TRACK_CLICK}, HD_AUDIO={TRACK_HD_AUDIO}, DRUM_STEM={TRACK_DRUM_STEM},
    SHOW_ROOT={TRACK_SHOW_ROOT}, VISUAL={TRACK_VISUAL},
  }
end

function sync_track_vars_from_config()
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

function role_enabled(role)
  local map = {TC_MIDI="ENABLE_TC_MIDI",TC_SMPTE="ENABLE_TC_SMPTE",CLICK="ENABLE_CLICK",
               HD_AUDIO="ENABLE_HD_AUDIO",DRUM_STEM="ENABLE_DRUM_STEM",MIDI_CTRL="ENABLE_MIDI_CTRL",VISUAL="ENABLE_VISUAL"}
  if map[role] then return cfg_bool(map[role]) end
  return true
end

function load_config_full()
  load_config()
  sync_track_vars_from_config()
  apply_language()
  apply_style()
end

function save_config_full()
  for k,_ in pairs(DEFAULT_CONFIG) do cfg_set(k, CONFIG[k] or DEFAULT_CONFIG[k]) end
  load_config_full()
end

load_config_full()

-- =============================================================================
-- [8] FORWARD DECLARATIONS
-- =============================================================================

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


-- =============================================================================
-- [9] LOW-LEVEL UTILITY HELPERS
-- =============================================================================

function clamp(v,lo,hi) if v<lo then return lo elseif v>hi then return hi else return v end end

function trim_text(value) return tostring(value or ""):gsub("^%s+",""):gsub("%s+$","") end

function bool_to_flag(value) return value and "1" or "0" end

function split_csv_numbers(csv)
  local out,seen = {},{}
  for token in tostring(csv or ""):gmatch("[^,]+") do
    local n = tonumber(token)
    if n and not seen[n] then out[#out+1]=n; seen[n]=true end
  end
  return out
end

function join_csv_numbers(list)
  local t={}; for _,n in ipairs(list or {}) do t[#t+1]=tostring(n) end; return table.concat(t,",")
end

function path_basename(path)
  path = tostring(path or ""); if path=="" then return "" end
  return path:match("([^/\\]+)$") or path
end

function parse_time_signature(ts_value)
  local ts_s = trim_text(ts_value ~= "" and ts_value or "4/4")
  local a,b = ts_s:match("^(%d+)%s*/%s*(%d+)$")
  if a and b then return tonumber(a) or 4, tonumber(b) or 4, ts_s end
  if ts_s=="8/8" then return 8,8,"8/8" elseif ts_s=="2/4" then return 2,4,"2/4"
  elseif ts_s=="4/8" then return 4,8,"4/8" elseif ts_s=="2/8" then return 2,8,"2/8"
  elseif ts_s=="1/1" then return 1,1,"1/1" elseif ts_s=="1/2" then return 1,2,"1/2"
  elseif ts_s=="1/4" then return 1,4,"1/4" end
  return 4,4,"4/4"
end

function combo_index_of(list, value, default_idx)
  for i,v in ipairs(list) do if v==value then return i-1 end end
  return default_idx or 0
end

fps_label_to_chunk_values = function(label)
  label = tostring(label or "25")
  if label=="23.976" then return "23.976",0 elseif label=="24" or label=="24.00" then return "24",0
  elseif label=="25" or label=="25.00" then return "25",0 elseif label=="29.97 DF" then return "29.97",1
  elseif label=="29.97 ND" then return "29.97",0 elseif label=="30" or label=="30.00" then return "30",0 end
  return "25",0
end

fps_label_to_number = function(label)
  local rate = fps_label_to_chunk_values(label); return tonumber(rate) or 25
end

function safe_call(fn, label)
  local ok,err = xpcall(fn, debug.traceback)
  if not ok then reaper.ShowMessageBox("Error in: "..(label or "script").."\n\n"..tostring(err),"ShowEngine",0) end
end

function log_add(level, msg)
  -- TODO: activate with log panel UI
  LOG_ENTRIES[#LOG_ENTRIES+1] = {level=level, msg=msg, time=os.time()}
end


-- =============================================================================
-- [10] REAPER API HELPERS
-- =============================================================================

function normalize_track_name(name)
  return tostring(name or ""):upper():gsub("^%s+",""):gsub("%s+$","")
end

function find_track_by_name(name)
  local target = normalize_track_name(name)
  for i=0,reaper.CountTracks(0)-1 do
    local tr = reaper.GetTrack(0,i)
    local _,tr_name = reaper.GetTrackName(tr)
    if normalize_track_name(tr_name)==target then return tr end
  end
  return nil
end

find_track_by_role = function(role)
  if not role_enabled(role) then return nil end
  local aliases = TRACK_ALIASES[role]
  if aliases then for _,name in ipairs(aliases) do local tr=find_track_by_name(name); if tr then return tr end end end
  return find_track_by_name(role)
end

function set_mute(tr,v)  if tr then reaper.SetMediaTrackInfo_Value(tr,"B_MUTE",v) end end
function get_mute(tr)    if not tr then return 1 end return reaper.GetMediaTrackInfo_Value(tr,"B_MUTE") end
function select_only_track(tr) reaper.SetOnlyTrackSelected(tr) end

function apply_timebase_safety()
  if not cfg_bool("FORCE_TIMEBASE") then return end
  reaper.GetSetProjectInfo(0,"PROJECT_TIMEBASE",0,true)
  for i=0,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,i)
    reaper.SetMediaTrackInfo_Value(tr,"C_BEATATTACHMODE",0)
    for ii=0,reaper.CountTrackMediaItems(tr)-1 do
      local it=reaper.GetTrackMediaItem(tr,ii)
      reaper.SetMediaItemInfo_Value(it,"C_BEATATTACHMODE",-1)
      reaper.SetMediaItemInfo_Value(it,"C_AUTOSTRETCH",0)
    end
  end
end

function set_track_master_off_and_children(root_track)
  if not root_track then return end
  local root_idx   = math.floor(reaper.GetMediaTrackInfo_Value(root_track,"IP_TRACKNUMBER") or 0)-1
  local root_depth = reaper.GetTrackDepth(root_track) or 0
  reaper.SetMediaTrackInfo_Value(root_track,"B_MAINSEND",0)
  for i=root_idx+1,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,i); local d=reaper.GetTrackDepth(tr) or 0
    if d<=root_depth then break end
    reaper.SetMediaTrackInfo_Value(tr,"B_MAINSEND",0)
  end
end

function capture_timeline_positions()
  local snap={items={},markers={},tempos={}}
  for ti=0,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,ti)
    for ii=0,reaper.CountTrackMediaItems(tr)-1 do
      local it=reaper.GetTrackMediaItem(tr,ii)
      snap.items[#snap.items+1]={it=it,pos=reaper.GetMediaItemInfo_Value(it,"D_POSITION")}
    end
  end
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,(nm+nr-1) do
    local rv,isrgn,pos,rgnend,name,id=reaper.EnumProjectMarkers(i)
    if rv and id then snap.markers[#snap.markers+1]={isrgn=isrgn,pos=pos,rgnend=rgnend,name=name or "",id=id} end
  end
  local cnt=reaper.CountTempoTimeSigMarkers(0)
  for i=0,cnt-1 do
    local rv,tpos,_,_,bpm,ts_num,ts_den,lineartempo=reaper.GetTempoTimeSigMarker(0,i)
    if rv then snap.tempos[#snap.tempos+1]={i=i,pos=tpos,bpm=bpm,ts_num=ts_num,ts_den=ts_den,lineartempo=lineartempo} end
  end
  return snap
end

function is_pos_in_ranges(pos, ranges)
  for _,r in ipairs(ranges or {}) do
    if pos>=(r.pos or 0)-0.000001 and pos<(r.rgnend or 0)-0.000001 then return true end
  end
  return false
end

function restore_surviving_tempo_markers_from_snapshot(snap, deleted_ranges)
  if not snap then return end
  local used={}
  for _,t in ipairs(snap.tempos or {}) do
    if not is_pos_in_ranges(t.pos or 0, deleted_ranges) then
      local best_i,best_d=nil,1e18
      local cnt=reaper.CountTempoTimeSigMarkers(0)
      for i=0,cnt-1 do
        if not used[i] then
          local rv,cpos,_,_,bpm,ts_num,ts_den,lineartempo=reaper.GetTempoTimeSigMarker(0,i)
          if rv then
            local same_bpm=math.abs((tonumber(bpm) or 0)-(tonumber(t.bpm) or 0))<0.0001
            local same_ts=(tonumber(ts_num) or 0)==(tonumber(t.ts_num) or 0) and (tonumber(ts_den) or 0)==(tonumber(t.ts_den) or 0)
            local d=math.abs((cpos or 0)-(t.pos or 0))
            if same_bpm and same_ts and d<best_d then best_d=d; best_i=i end
          end
        end
      end
      if best_i then used[best_i]=true; reaper.SetTempoTimeSigMarker(0,best_i,t.pos,-1,-1,t.bpm,t.ts_num,t.ts_den,t.lineartempo or false)
      else reaper.SetTempoTimeSigMarker(0,-1,t.pos,-1,-1,t.bpm,t.ts_num,t.ts_den,t.lineartempo or false) end
    end
  end
end

function restore_existing_items_from_snapshot(snap)
  if not snap then return end
  for _,x in ipairs(snap.items or {}) do
    if x.it and reaper.ValidatePtr2(0,x.it,"MediaItem*") then
      reaper.SetMediaItemInfo_Value(x.it,"D_POSITION",x.pos)
    end
  end
end

function restore_items_and_markers_from_snapshot(snap)
  restore_existing_items_from_snapshot(snap)
  if not snap then return end
  for _,m in ipairs(snap.markers or {}) do
    local current_name=m.name or ""
    local _,nm,nr=reaper.CountProjectMarkers(0)
    for i=0,(nm+nr-1) do
      local rv,isrgn,_,_,name,id=reaper.EnumProjectMarkers(i)
      if rv and id==m.id and isrgn==m.isrgn then current_name=name or current_name; break end
    end
    reaper.SetProjectMarker2(0,m.id,m.isrgn,m.pos,m.rgnend or 0,current_name)
  end
end

function restore_tempo_markers_after_edit_timesig(snap, edited_pos, new_ts_num, new_ts_den)
  if not snap then return end
  local cnt=reaper.CountTempoTimeSigMarkers(0)
  for _,t in ipairs(snap.tempos or {}) do
    if t.i and t.i>=0 and t.i<cnt then
      local rv=reaper.GetTempoTimeSigMarker(0,t.i)
      if rv then
        local is_edited=math.abs((t.pos or 0)-(edited_pos or 0))<0.000001
        local tsn=is_edited and (new_ts_num or t.ts_num) or t.ts_num
        local tsd=is_edited and (new_ts_den or t.ts_den) or t.ts_den
        reaper.SetTempoTimeSigMarker(0,t.i,t.pos,-1,-1,t.bpm,tsn,tsd,t.lineartempo or false)
      end
    end
  end
end

function add_or_set_tempo_marker(pos, bpm, ts_num, ts_denom)
  local cnt=reaper.CountTempoTimeSigMarkers(0)
  for i=0,cnt-1 do
    local rv,tpos=reaper.GetTempoTimeSigMarker(0,i)
    if rv and math.abs(tpos-pos)<0.0005 then reaper.SetTempoTimeSigMarker(0,i,pos,-1,-1,bpm,ts_num,ts_denom,false); return end
  end
  reaper.SetTempoTimeSigMarker(0,-1,pos,-1,-1,bpm,ts_num,ts_denom,false)
end

get_tempo_marker_exact = function(pos)
  local cnt=reaper.CountTempoTimeSigMarkers(0)
  for i=0,cnt-1 do
    local rv,tpos,_,_,bpm,ts_num,ts_den=reaper.GetTempoTimeSigMarker(0,i)
    if rv and math.abs(tpos-pos)<0.0005 then return i,bpm,ts_num,ts_den end
  end
  return nil,nil,nil,nil
end

function media_source_length_seconds(path)
  if not path or path=="" or not reaper.PCM_Source_CreateFromFile then return nil end
  local src=reaper.PCM_Source_CreateFromFile(path); if not src then return nil end
  local len=nil
  if reaper.GetMediaSourceLength then len=({reaper.GetMediaSourceLength(src)})[1] end
  if reaper.PCM_Source_Destroy then reaper.PCM_Source_Destroy(src) end
  return tonumber(len)
end

function browse_media_file(title)
  local ok,file=reaper.GetUserFileNameForRead("",title or "Select media file","")
  if ok and file and file~="" then return file end
  return nil
end

function set_item_pos_len(item,pos,len)
  reaper.SetMediaItemInfo_Value(item,"D_POSITION",pos)
  reaper.SetMediaItemInfo_Value(item,"D_LENGTH",len)
end

parse_tc_item_starttime = function(item)
  if not item then return nil end
  local take=reaper.GetActiveTake(item); if not take then return nil end
  local src=reaper.GetMediaItemTake_Source(take); if not src then return nil end
  local chunk=""
  if reaper.GetItemStateChunk then local rv,ch=reaper.GetItemStateChunk(item,"",false); if rv then chunk=ch end end
  local starttime=chunk:match("STARTOFFS%s+([%d%.%-]+)")
  if starttime then return tonumber(starttime) end
  return nil
end

seconds_to_tc = function(sec, fps)
  fps=fps or 25
  local h=math.floor(sec/3600); local m=math.floor((sec%3600)/60)
  local s=math.floor(sec%60);   local f=math.floor((sec-math.floor(sec))*fps+0.5)
  if f>=fps then f=fps-1 end
  return string.format("%02d:%02d:%02d:%02d",h,m,s,f)
end

function parse_tc_to_seconds(tc, fps)
  fps=fps or 25; if not tc or tc=="" then return nil end
  local h,m,s,f=tc:match("^(%d+):(%d+):(%d+):(%d+)$"); if not h then return nil end
  return tonumber(h)*3600+tonumber(m)*60+tonumber(s)+tonumber(f)/fps
end

find_track_item_at_pos = function(track_name, pos)
  local tr=find_track_by_name(track_name); if not tr then return nil end
  for i=0,reaper.CountTrackMediaItems(tr)-1 do
    local it=reaper.GetTrackMediaItem(tr,i)
    if math.abs(reaper.GetMediaItemInfo_Value(it,"D_POSITION")-pos)<0.0005 then return it end
  end
  return nil
end

function configure_tc_item(item, seconds_starttime, send_mode, fps_label)
  fps_label=fps_label or "25"
  local fps_str=fps_label_to_chunk_values(fps_label)
  local take=reaper.GetActiveTake(item); if not take then return end
  if reaper.SetMediaItemTakeInfo_Value then reaper.SetMediaItemTakeInfo_Value(take,"D_STARTOFFS",seconds_starttime or 0) end
  if reaper.GetItemStateChunk and reaper.SetItemStateChunk then
    local rv,chunk=reaper.GetItemStateChunk(item,"",false)
    if rv then
      chunk=chunk:gsub("(MIDI_TC_SEND%s+)%d+","%1"..tostring(send_mode or 0))
      reaper.SetItemStateChunk(item,chunk,false)
    end
  end
end

function insert_generator_item(track, action_id, pos, len)
  select_only_track(track); reaper.SetEditCurPos(pos,false,false); reaper.Main_OnCommand(action_id,0)
  local n=reaper.CountTrackMediaItems(track); if n==0 then return nil end
  local it=reaper.GetTrackMediaItem(track,n-1)
  if it then set_item_pos_len(it,pos,len) end
  return it
end

function force_song_generator_lengths(pos, song_len, want_tc, want_click)
  local tr_tc_midi=find_track_by_role("TC_MIDI"); local tr_tc_smpte=find_track_by_role("TC_SMPTE")
  local tr_click=find_track_by_role("CLICK")
  if want_tc and tr_tc_midi then
    local it=find_track_item_at_pos(TRACK_TC_MIDI,pos)
    if not it then it=insert_generator_item(tr_tc_midi,ACT_INSERT_TIMECODE_GEN,pos,song_len) end
    if it then set_item_pos_len(it,pos,song_len) end
  end
  if want_tc and tr_tc_smpte then
    local it=find_track_item_at_pos(TRACK_TC_SMPTE,pos)
    if not it then it=insert_generator_item(tr_tc_smpte,ACT_INSERT_TIMECODE_GEN,pos,song_len) end
    if it then set_item_pos_len(it,pos,song_len) end
  end
  if want_click and tr_click then
    local it=find_track_item_at_pos(TRACK_CLICK,pos)
    if not it then it=insert_generator_item(tr_click,ACT_INSERT_CLICK_SOURCE,pos,song_len) end
    if it then set_item_pos_len(it,pos,song_len) end
  end
end

function import_media_file_to_track(path, role, pos)
  if not path or path=="" then return nil,"No file selected" end
  local tr=find_track_by_role(role); if not tr then return nil,"Missing target track for "..tostring(role) end
  local before=reaper.CountTrackMediaItems(tr)
  select_only_track(tr); reaper.SetEditCurPos(pos or 0,false,false); reaper.InsertMedia(path,0)
  local after=reaper.CountTrackMediaItems(tr); local it=nil
  if after>before then it=reaper.GetTrackMediaItem(tr,after-1)
  else
    local best,best_d=nil,1e18
    for i=0,after-1 do
      local cand=reaper.GetTrackMediaItem(tr,i); local ipos=reaper.GetMediaItemInfo_Value(cand,"D_POSITION")
      local d=math.abs((ipos or 0)-(pos or 0)); if d<best_d then best_d=d; best=cand end
    end; it=best
  end
  if it then reaper.SetMediaItemInfo_Value(it,"D_POSITION",pos or 0); reaper.UpdateItemInProject(it) end
  return it,nil
end

-- =============================================================================
-- [11] CORE: SONG FUNCTIONS
-- =============================================================================

function metadata_key(song_idx, field)
  return string.format("SONG_%03d_%s", tonumber(song_idx) or 0, tostring(field or "VALUE"))
end
function set_project_metadata(key, value)
  reaper.SetProjExtState(0,"HORPI_SHOWENGINE",tostring(key),tostring(value or ""))
end
function default_tc_for_index(idx)
  idx=tonumber(idx) or 1
  if idx<=24 then return string.format("%02d:00:00:00",idx) end
  return string.format("%02d:30:00:00",(idx-25)%24)
end
strip_song_prefix = function(name)
  local s=(name or ""):match("^%s*%d+%s*%-%s*(.*)$"); return (s and s~="") and s or (name or "")
end
function normalize_song_name(idx, base_name)
  return string.format("%02d - %s",idx,(base_name~="" and base_name or "Song "..tostring(idx)))
end
function read_song_core_values(pos, song_idx, fallback_name)
  local clean_name=strip_song_prefix(fallback_name or ("Song "..tostring(song_idx)))
  local _,bpm,ts_num,ts_den=get_tempo_marker_exact(pos)
  local has_bpm=bpm~=nil
  local bpm_value=has_bpm and tostring(math.floor((bpm or 120)*100+0.5)/100) or ""
  local ts_value=(ts_num and ts_den) and string.format("%d/%d",ts_num,ts_den) or "4/4"
  local tc_item=find_track_item_at_pos(TRACK_TC_MIDI,pos) or find_track_item_at_pos(TRACK_TC_SMPTE,pos)
  local tc_start=parse_tc_item_starttime(tc_item); local has_tc=tc_start~=nil
  local fps_value="25"
  local tc_value=has_tc and seconds_to_tc(tc_start,fps_label_to_number(fps_value)) or ""
  local click_item=find_track_item_at_pos(TRACK_CLICK,pos)
  return {name=clean_name,bpm=bpm_value,time_signature=ts_value,tc=tc_value,fps=fps_value,
          has_bpm=has_bpm,has_tc=has_tc,has_click=click_item~=nil}
end
sync_song_metadata = function(song_idx, pos, song_name, overrides)
  if not song_idx or not pos then return end
  local v=read_song_core_values(pos,song_idx,song_name)
  if overrides then for k,val in pairs(overrides) do v[k]=val end end
  set_project_metadata(metadata_key(song_idx,"INDEX"),song_idx)
  set_project_metadata(metadata_key(song_idx,"NAME"),v.name or "")
  set_project_metadata(metadata_key(song_idx,"BPM"),v.bpm or "")
  set_project_metadata(metadata_key(song_idx,"TIME_SIGNATURE"),v.time_signature or "4/4")
  set_project_metadata(metadata_key(song_idx,"TC"),v.tc or "")
  set_project_metadata(metadata_key(song_idx,"FPS"),v.fps or "25")
  set_project_metadata(metadata_key(song_idx,"BPM_ON"),bool_to_flag(v.has_bpm))
  set_project_metadata(metadata_key(song_idx,"TC_ON"),bool_to_flag(v.has_tc))
  set_project_metadata(metadata_key(song_idx,"CLICK_ON"),bool_to_flag(v.has_click))
end
sync_all_song_metadata = function()
  local songs=get_song_regions_sorted and get_song_regions_sorted() or {}
  set_project_metadata("SONG_COUNT",#songs)
  for _,song in ipairs(songs) do sync_song_metadata(song.idx,song.pos,song.name) end
end
function goto_index(n)
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,(nm+nr-1) do
    local rv,isrgn,pos,_,_,idx=reaper.EnumProjectMarkers(i)
    if rv and isrgn and idx==n then reaper.SetEditCurPos(pos,true,true); return end
  end
end
function get_name_for_index(n)
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,(nm+nr-1) do
    local rv,isrgn,_,_,name,idx=reaper.EnumProjectMarkers(i)
    if rv and isrgn and idx==n then return name or ("Song "..n) end
  end
  return "Song "..tostring(n)
end
function get_current_region_index()
  local cur=reaper.GetCursorPosition(); local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,(nm+nr-1) do
    local rv,isrgn,pos,rgnend,_,idx=reaper.EnumProjectMarkers(i)
    if rv and isrgn and cur>=pos and cur<rgnend then return idx end
  end
  return nil
end
function wrap_song_label(label)
  local clean=strip_song_prefix(label or ""); if #clean>14 then clean=clean:sub(1,13).."…" end
  local idx=(label or ""):match("^%s*(%d+)") or ""
  return idx~="" and (idx.."\n"..clean) or clean
end
function get_song_region_by_index(idx)
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,(nm+nr-1) do
    local rv,isrgn,pos,rgnend,name,id=reaper.EnumProjectMarkers(i)
    if rv and isrgn and id==idx then return pos,rgnend,name end
  end
  return nil,nil,nil
end
get_song_regions_sorted = function()
  local _,nm,nr=reaper.CountProjectMarkers(0); local songs={}
  for i=0,(nm+nr-1) do
    local rv,isrgn,pos,rgnend,name,id=reaper.EnumProjectMarkers(i)
    if rv and isrgn and id and id>=1 then
      local nm_trim=(name or ""):gsub("^%s+",""):gsub("%s+$","")
      if nm_trim~="" then songs[#songs+1]={id=id,pos=pos,rgnend=rgnend,name=nm_trim} end
    end
  end
  table.sort(songs,function(a,b) return a.pos<b.pos end); return songs
end
function get_physical_song_indices()
  local _,nm,nr=reaper.CountProjectMarkers(0); local seen={}
  for i=0,(nm+nr-1) do
    local rv,isrgn,_,_,name,idx=reaper.EnumProjectMarkers(i)
    if rv and isrgn and idx and idx>=1 then
      local nm_trim=(name or ""):gsub("^%s+",""):gsub("%s+$","")
      if nm_trim~="" then seen[idx]=true end
    end
  end
  local list={}; for k,_ in pairs(seen) do list[#list+1]=k end; table.sort(list); return list
end
function get_logical_song_order()
  local physical=get_physical_song_indices(); local exists={}
  for _,idx in ipairs(physical) do exists[idx]=true end
  local order=split_csv_numbers(reaper.GetExtState("HORPI_SHOWENGINE","SETLIST_ORDER"))
  local out,used={},{}
  for _,idx in ipairs(order) do if exists[idx] and not used[idx] then out[#out+1]=idx; used[idx]=true end end
  for _,idx in ipairs(physical) do if not used[idx] then out[#out+1]=idx; used[idx]=true end end
  return out
end
function save_logical_song_order(order)
  reaper.SetExtState("HORPI_SHOWENGINE","SETLIST_ORDER",join_csv_numbers(order or {}),true)
end
function get_passive_song_set()
  local set={}
  for _,idx in ipairs(split_csv_numbers(reaper.GetExtState("HORPI_SHOWENGINE","PASSIVE_SONGS"))) do set[idx]=true end
  return set
end
function save_passive_song_set(set)
  local list={}; for idx,v in pairs(set or {}) do if v then list[#list+1]=idx end end
  table.sort(list); reaper.SetExtState("HORPI_SHOWENGINE","PASSIVE_SONGS",join_csv_numbers(list),true)
end
function is_song_passive(idx) return get_passive_song_set()[idx]==true end
function toggle_passive_song(idx)
  local set=get_passive_song_set(); set[idx]=not set[idx]; save_passive_song_set(set)
  reorder_sel[idx]=nil
  local cleaned={}; for _,v in ipairs(reorder_order or {}) do if v~=idx then cleaned[#cleaned+1]=v end end
  reorder_order=cleaned
end
function get_active_logical_song_order()
  local passive=get_passive_song_set(); local out={}
  for _,idx in ipairs(get_logical_song_order()) do if not passive[idx] then out[#out+1]=idx end end
  return out
end
function collect_existing_song_indices()
  local logical=get_logical_song_order(); local passive=get_passive_song_set(); local list={}
  for _,idx in ipairs(logical) do if not passive[idx] then list[#list+1]=idx end end
  for _,idx in ipairs(logical) do if passive[idx]     then list[#list+1]=idx end end
  if #list>SONGS_CAP then local c={}; for i=1,SONGS_CAP do c[i]=list[i] end; return c end
  return list
end
function next_region()
  local active=get_current_region_index(); local order=get_active_logical_song_order()
  if #order==0 then return end
  if not active then goto_index(order[1]); return end
  for i,idx in ipairs(order) do if idx==active then if order[i+1] then goto_index(order[i+1]) end; return end end
  goto_index(order[1])
end
function prev_region()
  local active=get_current_region_index(); local order=get_active_logical_song_order()
  if #order==0 then return end
  if not active then goto_index(order[#order]); return end
  for i,idx in ipairs(order) do if idx==active then if order[i-1] then goto_index(order[i-1]) end; return end end
  goto_index(order[#order])
end
-- Future: Duplicate Song (placeholder)
function duplicate_song(song_idx)
  log_add("INFO","Duplicate Song: not yet implemented")
end


-- =============================================================================
-- [12] CORE: TIMECODE FUNCTIONS
-- =============================================================================

function set_tc_mode(mode)
  if tc_mode==mode then return end; tc_mode=mode
  reaper.SetExtState("HORPI_SHOWENGINE","TC_MODE",tostring(tc_mode),true)
  local tr_midi=find_track_by_role("TC_MIDI"); local tr_smpte=find_track_by_role("TC_SMPTE")
  if tr_midi  then set_mute(tr_midi,  (mode==1) and 1 or 0) end
  if tr_smpte then set_mute(tr_smpte, (mode==0) and 1 or 0) end
end
-- Future: live TC clock update (placeholder)
function update_tc_clock() tc_clock_string="--:--:--:--" end


-- =============================================================================
-- [13] CORE: CLICK FUNCTIONS
-- =============================================================================

function toggle_click()
  local tr=find_track_by_role("CLICK"); if not tr then return end
  set_mute(tr, get_mute(tr)==0 and 1 or 0)
end
function toggle_midi_control()
  local tr=find_track_by_role("MIDI_CTRL"); if not tr then return end
  set_mute(tr, get_mute(tr)==0 and 1 or 0)
end


-- =============================================================================
-- [14] CORE: MARKER FUNCTIONS
-- =============================================================================

function get_marker_group_by_id(id)
  id=tonumber(id) or 1
  for _,g in ipairs(MARKER_GROUPS) do if g.id==id then return g end end
  return MARKER_GROUPS[1]
end
function marker_group_color(group)
  group=group or MARKER_GROUPS[1]
  if reaper.ColorToNative then return reaper.ColorToNative(group.r or 255,group.g or 255,group.b or 255)|0x1000000 end
  return 0
end
function set_active_marker_group(id)
  active_marker_group_id=tonumber(id) or 1; marker_filter_mode="TYPE"
  reaper.SetExtState("HORPI_SHOWENGINE","ACTIVE_MARKER_GROUP_ID",tostring(active_marker_group_id),true)
  reaper.SetExtState("HORPI_SHOWENGINE","MARKER_FILTER_MODE",marker_filter_mode,true)
end
function set_marker_filter_mode(mode)
  marker_filter_mode=mode or "TYPE"
  reaper.SetExtState("HORPI_SHOWENGINE","MARKER_FILTER_MODE",marker_filter_mode,true)
end
function add_cue_marker_region_numbered(group_id)
  local group=get_marker_group_by_id(group_id or active_marker_group_id)
  local cur=reaper.GetCursorPosition(); local _,nm,nr=reaper.CountProjectMarkers(0)
  local region_idx=nil
  for i=0,(nm+nr-1) do
    local rv,isrgn,pos,rgnend,_,idx=reaper.EnumProjectMarkers(i)
    if rv and isrgn and cur>=pos and cur<rgnend then region_idx=idx; break end
  end
  if not region_idx then return end
  local base=(region_idx*1000)+((tonumber(group.id) or 1)*100); local used={}
  for i=0,(nm+nr-1) do
    local rv,isrgn,_,_,_,idx=reaper.EnumProjectMarkers(i)
    if rv and (not isrgn) and idx and idx>base and idx<(base+100) then used[idx]=true end
  end
  local new_idx=nil; for k=1,99 do if not used[base+k] then new_idx=base+k; break end end
  if not new_idx then return end
  reaper.Undo_BeginBlock()
  reaper.AddProjectMarker2(0,false,cur,0,"",new_idx,marker_group_color(group))
  reaper.SetProjExtState(0,"HORPI_SHOWENGINE_MARKER_TYPES",tostring(new_idx),tostring(group.id))
  reaper.Undo_EndBlock("ShowEngine - Add "..tostring(group.name).." Marker "..tostring(new_idx),-1)
  marker_page_message="Added "..tostring(group.name).." marker #"..tostring(new_idx)
  reaper.UpdateArrange()
end
function goto_marker_of_active_group(delta)
  local cur=reaper.GetCursorPosition(); local candidates={}
  local group=get_marker_group_by_id(active_marker_group_id)
  local limit_start,limit_end=nil,nil
  if marker_filter_mode~="TYPE" then
    local song_idx=get_current_region_index()
    if song_idx then limit_start,limit_end=get_song_region_by_index(song_idx) end
  end
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,(nm+nr-1) do
    local rv,isrgn,pos,_,_,idx=reaper.EnumProjectMarkers(i)
    if rv and not isrgn and idx then
      local in_song=true
      if limit_start and limit_end then in_song=(pos>=limit_start and pos<limit_end) end
      if in_song then
        if marker_filter_mode=="TYPE" then
          local _,stored=reaper.GetProjExtState(0,"HORPI_SHOWENGINE_MARKER_TYPES",tostring(idx))
          if tonumber(stored)==tonumber(group.id) then candidates[#candidates+1]={pos=pos,idx=idx} end
        else candidates[#candidates+1]={pos=pos,idx=idx} end
      end
    end
  end
  table.sort(candidates,function(a,b) return a.pos<b.pos end)
  if #candidates==0 then
    marker_page_message=marker_filter_mode=="TYPE" and "No marker for active type: "..tostring(group.name) or "No marker found."
    return
  end
  if delta>0 then
    for _,m in ipairs(candidates) do if m.pos>cur+0.0001 then reaper.SetEditCurPos(m.pos,true,true); return end end
    reaper.SetEditCurPos(candidates[1].pos,true,true)
  else
    for i=#candidates,1,-1 do if candidates[i].pos<cur-0.0001 then reaper.SetEditCurPos(candidates[i].pos,true,true); return end end
    reaper.SetEditCurPos(candidates[#candidates].pos,true,true)
  end
end
-- Future: Marker export engine (placeholder)
function export_markers() log_add("INFO","Export Markers: not yet implemented") end


-- =============================================================================
-- [15] CORE: SETUP / CONFIG_CORE
-- =============================================================================

function reset_setup_draft()
  setup_draft={}; for k,v in pairs(DEFAULT_CONFIG) do setup_draft[k]=CONFIG[k] or v end
end

CONFIG_CORE = CONFIG_CORE or {}
function CONFIG_CORE.copy_config_to_draft()
  setup_draft=setup_draft or {}; for k,v in pairs(DEFAULT_CONFIG) do setup_draft[k]=CONFIG[k] or v end
end
function CONFIG_CORE.copy_draft_to_config()
  if not setup_draft then CONFIG_CORE.copy_config_to_draft() end
  for k,v in pairs(DEFAULT_CONFIG) do CONFIG[k]=setup_draft[k] or v end
end
function CONFIG_CORE.persist_current_config() save_config_full() end
function CONFIG_CORE.apply_setup_draft(close_after)
  CONFIG_CORE.copy_draft_to_config(); CONFIG_CORE.persist_current_config()
  ensure_runtime_project_setup()  -- defined below
  setup_message=close_after and "Saved." or "Applied."
  if close_after then setup_open=false end
end
function CONFIG_CORE.cancel_setup_draft()
  CONFIG_CORE.copy_config_to_draft(); setup_open=false
end

SETUP_CORE = SETUP_CORE or {}
SETUP_CORE.MODULES = {
  {name="Basic Setup",      status="ACTIVE / SAFE PARTIAL",
   note="Track names/Used active for lookup. Auto saved, does not create tracks on startup.",
   keys={"TRACK_TC_MIDI","TRACK_TC_SMPTE","TRACK_MIDI_CTRL","TRACK_VISUAL","TRACK_CLICK","TRACK_HD_AUDIO","TRACK_DRUM_STEM","TRACK_SHOW_ROOT","ENABLE_TC_MIDI","ENABLE_TC_SMPTE","ENABLE_MIDI_CTRL","ENABLE_VISUAL","ENABLE_CLICK","ENABLE_HD_AUDIO","ENABLE_DRUM_STEM","AUTO_CREATE_TC_MIDI","AUTO_CREATE_TC_SMPTE","AUTO_CREATE_CLICK","ROUTE_TC_MIDI","ROUTE_TC_SMPTE","ROUTE_MIDI_CTRL","ROUTE_VISUAL","ROUTE_CLICK","ROUTE_HD_AUDIO","ROUTE_DRUM_STEM","REGION_END_BEHAVIOR","SHOW_BAND_NAME","SHOW_VENUE","SHOW_DATE","SHOW_VERSION"}},
  {name="Create Song Setup",status="PARTIAL ACTIVE",
   note="Main defaults active for Create Song. Import/split defaults saved.",
   keys={"FIRST_START_MIN","SONG_GAP_MIN","SONG_LEN_MIN","DEFAULT_BPM","DEFAULT_CLICK","FIRST_TIMECODE","TIMECODE_STEP","DEFAULT_FPS","CREATE_SPLIT_MODE","CREATE_RENAME_FROM_FILENAME","CREATE_IMPORT_LOCK_ITEMS","CREATE_AUTO_ROUTE"}},
  {name="Export Setup",     status="SAVED ONLY",
   note="Output/format/theme/include saved. Export engine comes later.",
   keys={"EXPORT_OUTPUT_FOLDER","EXPORT_FILE_FORMAT","EXPORT_THEME","EXPORT_INCLUDE_DIRECTOR","EXPORT_INCLUDE_LIGHT","EXPORT_INCLUDE_FOLLOW","EXPORT_INCLUDE_SFX","EXPORT_INCLUDE_LASER","EXPORT_INCLUDE_VISUAL","EXPORT_INCLUDE_MOTION","EXPORT_INCLUDE_SOUND","EXPORT_INCLUDE_CUSTOM","MARKER_EXPORT_INCLUDE_DIRECTOR","MARKER_EXPORT_INCLUDE_LIGHT","MARKER_EXPORT_INCLUDE_FOLLOW","MARKER_EXPORT_INCLUDE_SFX","MARKER_EXPORT_INCLUDE_LASER","MARKER_EXPORT_INCLUDE_VISUAL","MARKER_EXPORT_INCLUDE_MOTION","MARKER_EXPORT_INCLUDE_SOUND","MARKER_EXPORT_INCLUDE_CUSTOM"}},
  {name="Customization",    status="SAVED/PREVIEW",
   note="Brightness/palette/marker setup saved. Global skin application comes later.",
   keys={"UI_LANGUAGE","UI_BRIGHTNESS","UI_PALETTE_PACK","MARKER_SETUP_ENABLE_DIRECTOR","MARKER_SETUP_ENABLE_LIGHT","MARKER_SETUP_ENABLE_FOLLOW","MARKER_SETUP_ENABLE_SFX","MARKER_SETUP_ENABLE_LASER","MARKER_SETUP_ENABLE_VISUAL","MARKER_SETUP_ENABLE_MOTION","MARKER_SETUP_ENABLE_SOUND","MARKER_SETUP_ENABLE_CUSTOM","MARKER_SETUP_NAME_CUSTOM","MARKER_SETUP_COLOR_DIRECTOR","MARKER_SETUP_COLOR_LIGHT","MARKER_SETUP_COLOR_FOLLOW","MARKER_SETUP_COLOR_SFX","MARKER_SETUP_COLOR_LASER","MARKER_SETUP_COLOR_VISUAL","MARKER_SETUP_COLOR_MOTION","MARKER_SETUP_COLOR_SOUND","MARKER_SETUP_COLOR_CUSTOM","MARKER_SETUP_HOTKEY_DIRECTOR","MARKER_SETUP_HOTKEY_LIGHT","MARKER_SETUP_HOTKEY_FOLLOW","MARKER_SETUP_HOTKEY_SFX","MARKER_SETUP_HOTKEY_LASER","MARKER_SETUP_HOTKEY_VISUAL","MARKER_SETUP_HOTKEY_MOTION","MARKER_SETUP_HOTKEY_SOUND","MARKER_SETUP_HOTKEY_CUSTOM"}},
  {name="Advanced",         status="SAVED ONLY",
   note="Execution rules saved. Health Check rebuild comes later.",
   keys={"ADV_TIMEBASE_SAFETY","ADV_MASTER_SEND_SAFETY","ADV_MIDI_OUTPUT_FORCE","ADV_TC_OUTPUT_FORCE","ADV_MARKER_DISPLAY_SAFETY","ADV_LOCK_SAFETY"}},
  {name="Remote / MA / OSC",status="PLACEHOLDER",
   note="Config keys reserved. Full remote integration planned for later milestone.",
   keys={"REMOTE_ENABLE","REMOTE_PROTOCOL","REMOTE_HOST","REMOTE_PORT","REMOTE_DEVICE"}},
  {name="Backup / Auto-Save",status="PLACEHOLDER",
   note="Config keys reserved. Auto-backup logic planned for later milestone.",
   keys={"BACKUP_ENABLE","BACKUP_INTERVAL","BACKUP_FOLDER"}},
}
function SETUP_CORE.key_exists(key) return DEFAULT_CONFIG[key]~=nil end
function SETUP_CORE.value_for(key) return tostring(CONFIG[key] or DEFAULT_CONFIG[key] or "") end
function SETUP_CORE.module_counts(module)
  local total,known=0,0
  for _,key in ipairs(module.keys or {}) do total=total+1; if SETUP_CORE.key_exists(key) then known=known+1 end end
  return total,known
end
function SETUP_CORE.build_audit_report()
  local lines={"ShowEngine Setup Audit","Engine: v"..VERSION.plugin,""}
  for _,module in ipairs(SETUP_CORE.MODULES or {}) do
    local total,known=SETUP_CORE.module_counts(module)
    lines[#lines+1]=module.name.."  ["..module.status.."]"
    lines[#lines+1]="  Keys: "..tostring(known).."/"..tostring(total).." registered"
    lines[#lines+1]="  "..module.note; lines[#lines+1]=""
  end
  return table.concat(lines,"\n")
end
function SETUP_CORE.apply_basic_track_routes()
  for _,r in ipairs(DATA.TRACK_ROLE_ROWS) do
    if r.key and cfg_bool(r.enable) then
      local tr=find_track_by_role(r.key)
      if tr and (r.key=="TC_MIDI" or r.key=="TC_SMPTE" or r.key=="MIDI_CTRL" or r.key=="VISUAL") then
        reaper.SetMediaTrackInfo_Value(tr,"B_MAINSEND",0)
      end
    end
  end
end
function SETUP_CORE.apply_runtime_basic_setup() SETUP_CORE.apply_basic_track_routes() end
function SETUP_CORE.current_song_region_at(pos)
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,(nm+nr-1) do
    local rv,isrgn,rpos,rend,name,idx=reaper.EnumProjectMarkers(i)
    if rv and isrgn and pos>=rpos and pos<rend then return idx,rpos,rend,name end
  end
  return nil,nil,nil,nil
end
function SETUP_CORE.check_region_end_behavior()
  local behavior=CONFIG.REGION_END_BEHAVIOR or "STAY"; if behavior=="STAY" then return end
  if not reaper.GetPlayState then return end
  local play_state=reaper.GetPlayState(); if play_state==0 then return end
  local pos=reaper.GetPlayPosition()
  local idx,rpos,rend=SETUP_CORE.current_song_region_at(pos); if not idx then return end
  if pos<rend-0.05 then return end
  if behavior=="BACK_TO_START" then reaper.SetEditCurPos(rpos,true,true)
  elseif behavior=="NEXT_SONG" then next_region() end
end


-- =============================================================================
-- [16] CORE: TIMELINE HELPERS (Delete / Reorder)
-- =============================================================================

function split_items_at_edges(start_pos,end_pos)
  for ti=0,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,ti)
    for ii=reaper.CountTrackMediaItems(tr)-1,0,-1 do
      local it=reaper.GetTrackMediaItem(tr,ii)
      local ipos=reaper.GetMediaItemInfo_Value(it,"D_POSITION"); local ilen=reaper.GetMediaItemInfo_Value(it,"D_LENGTH"); local iend=ipos+ilen
      if ipos<start_pos and iend>start_pos+0.000001 then reaper.SplitMediaItem(it,start_pos) end
      if ipos<end_pos   and iend>end_pos+0.000001   then reaper.SplitMediaItem(it,end_pos)   end
    end
  end
end
function delete_items_overlapping(start_pos,end_pos)
  for ti=0,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,ti)
    for ii=reaper.CountTrackMediaItems(tr)-1,0,-1 do
      local it=reaper.GetTrackMediaItem(tr,ii)
      local ipos=reaper.GetMediaItemInfo_Value(it,"D_POSITION"); local iend=ipos+reaper.GetMediaItemInfo_Value(it,"D_LENGTH")
      if ipos<end_pos-0.000001 and iend>start_pos+0.000001 then reaper.DeleteTrackMediaItem(tr,it) end
    end
  end
end
function move_items_fully_in_range(start_pos,end_pos,delta)
  for ti=0,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,ti)
    for ii=0,reaper.CountTrackMediaItems(tr)-1 do
      local it=reaper.GetTrackMediaItem(tr,ii)
      local ipos=reaper.GetMediaItemInfo_Value(it,"D_POSITION"); local iend=ipos+reaper.GetMediaItemInfo_Value(it,"D_LENGTH")
      if ipos>=start_pos-0.000001 and iend<=end_pos+0.000001 then reaper.SetMediaItemInfo_Value(it,"D_POSITION",ipos+delta) end
    end
  end
end
function move_markers_regions_in_range(start_pos,end_pos,delta)
  local _,nm,nr=reaper.CountProjectMarkers(0); local marks={}
  for i=0,(nm+nr-1) do
    local rv,isrgn,pos,rgnend,name,id=reaper.EnumProjectMarkers(i)
    if rv and id then marks[#marks+1]={isrgn=isrgn,pos=pos,rgnend=rgnend,name=name or "",id=id} end
  end
  for _,m in ipairs(marks) do
    if m.isrgn then if m.pos>=start_pos-0.000001 and m.rgnend<=end_pos+0.000001 then reaper.SetProjectMarker2(0,m.id,true,m.pos+delta,m.rgnend+delta,m.name) end
    else if m.pos>=start_pos-0.000001 and m.pos<=end_pos+0.000001 then reaper.SetProjectMarker2(0,m.id,false,m.pos+delta,0,m.name) end end
  end
end
function move_tempo_markers_in_range(start_pos,end_pos,delta)
  local cnt=reaper.CountTempoTimeSigMarkers(0)
  for i=cnt-1,0,-1 do
    local rv,tpos,_,_,bpm,ts_num,ts_den,lineartempo=reaper.GetTempoTimeSigMarker(0,i)
    if rv and tpos>=start_pos-0.000001 and tpos<end_pos-0.000001 then reaper.SetTempoTimeSigMarker(0,i,tpos+delta,-1,-1,bpm,ts_num,ts_den,lineartempo) end
  end
end
function delete_tempo_markers_in_range(start_pos,end_pos)
  local cnt=reaper.CountTempoTimeSigMarkers(0)
  for i=cnt-1,0,-1 do
    local rv,tpos=reaper.GetTempoTimeSigMarker(0,i)
    if rv and tpos>=start_pos-0.000001 and tpos<end_pos-0.000001 then reaper.DeleteTempoTimeSigMarker(0,i) end
  end
end
function shift_everything_after(pos,delta)
  for ti=0,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,ti)
    for ii=0,reaper.CountTrackMediaItems(tr)-1 do
      local it=reaper.GetTrackMediaItem(tr,ii); local ipos=reaper.GetMediaItemInfo_Value(it,"D_POSITION")
      if ipos>=pos-0.000001 then reaper.SetMediaItemInfo_Value(it,"D_POSITION",ipos+delta) end
    end
  end
  local _,nm,nr=reaper.CountProjectMarkers(0); local marks={}
  for i=0,(nm+nr-1) do
    local rv,isrgn,mpos,rgnend,name,id=reaper.EnumProjectMarkers(i)
    if rv and id then marks[#marks+1]={isrgn=isrgn,pos=mpos,rgnend=rgnend,name=name or "",id=id} end
  end
  for _,m in ipairs(marks) do
    if m.isrgn then if m.pos>=pos-0.000001 then reaper.SetProjectMarker2(0,m.id,true,m.pos+delta,m.rgnend+delta,m.name) end
    else if m.pos>=pos-0.000001 then reaper.SetProjectMarker2(0,m.id,false,m.pos+delta,0,m.name) end end
  end
  local cnt=reaper.CountTempoTimeSigMarkers(0)
  for i=cnt-1,0,-1 do
    local rv,tpos,_,_,bpm,ts_num,ts_den,lineartempo=reaper.GetTempoTimeSigMarker(0,i)
    if rv and tpos>=pos-0.000001 then reaper.SetTempoTimeSigMarker(0,i,tpos+delta,-1,-1,bpm,ts_num,ts_den,lineartempo) end
  end
end
function update_tc_items_for_song(song_id,start_pos)
  local tc_str=default_tc_for_index(song_id); local tc_sec=parse_tc_to_seconds(tc_str,25) or 0
  for ti=0,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,ti); local _,tr_name=reaper.GetTrackName(tr)
    if tr_name==TRACK_TC_SMPTE or tr_name==TRACK_TC_MIDI then
      for ii=0,reaper.CountTrackMediaItems(tr)-1 do
        local it=reaper.GetTrackMediaItem(tr,ii)
        if math.abs(reaper.GetMediaItemInfo_Value(it,"D_POSITION")-start_pos)<0.001 then
          if tr_name==TRACK_TC_SMPTE then configure_tc_item(it,tc_sec,0) end
          if tr_name==TRACK_TC_MIDI  then configure_tc_item(it,tc_sec,2) end
        end
      end
    end
  end
end
function normalize_songs_1_to_n()
  local songs=get_song_regions_sorted(); if #songs==0 then return end
  local base={}
  for _,s in ipairs(songs) do base[#base+1]={old_id=s.id,pos=s.pos,rgnend=s.rgnend,base_name=strip_song_prefix(s.name)} end
  for _,s in ipairs(base) do reaper.DeleteProjectMarker(0,s.old_id,true); reaper.DeleteProjectMarker(0,s.old_id,false) end
  for new_id,s in ipairs(base) do
    local nm=normalize_song_name(new_id,s.base_name)
    reaper.AddProjectMarker2(0,true,s.pos,s.rgnend,nm,new_id,0)
    reaper.AddProjectMarker2(0,false,s.pos,0,nm,new_id,0)
    update_tc_items_for_song(new_id,s.pos)
  end
end


-- =============================================================================
-- [17] CORE: DELETE / REORDER ACTIONS
-- =============================================================================

function clear_reorder()
  reorder_sel,reorder_order={},{}; last_reorder_click_idx=nil; last_reorder_click_time=0
end
function clear_delete() delete_sel,delete_order={},{} end
function toggle_pick(map,order,idx)
  if map[idx] then
    map[idx]=nil; local new={}; for _,v in ipairs(order) do if v~=idx then new[#new+1]=v end end; return new
  else map[idx]=true; order[#order+1]=idx; return order end
end

ensure_runtime_project_setup = function()
  if not cfg_bool("AUTO_RUNTIME_SAFETY") then return end
  load_config_full(); apply_timebase_safety()
  if SETUP_CORE and SETUP_CORE.apply_runtime_basic_setup then SETUP_CORE.apply_runtime_basic_setup() end
  if cfg_bool("SHOW_CONTROL_MASTER_OFF") then
    local tr_show_root=find_track_by_role and find_track_by_role("SHOW_ROOT") or nil
    if tr_show_root then set_track_master_off_and_children(tr_show_root) end
    for _,role in ipairs({"MIDI_CTRL","TC_MIDI","TC_SMPTE","VISUAL"}) do
      local tr=find_track_by_role and find_track_by_role(role) or nil
      if tr then reaper.SetMediaTrackInfo_Value(tr,"B_MAINSEND",0) end
    end
  end
  reaper.SetExtState("HORPI_SHOWENGINE","RUNTIME_SETUP_LAST_RUN",tostring(os.time()),false)
end

function pack_current_order_after_delete()
  local songs=get_song_regions_sorted(); if #songs==0 then return end
  local order={}; for _,s in ipairs(songs) do order[#order+1]=s.id end
  local by_id={}; local max_end=0
  for _,s in ipairs(songs) do by_id[s.id]={id=s.id,pos=s.pos,rgnend=s.rgnend}; if s.rgnend>max_end then max_end=s.rgnend end end
  local temp_cursor=max_end+3600.0
  for _,s in ipairs(songs) do
    local len=s.rgnend-s.pos; local ns=temp_cursor; local ne=ns+len
    split_items_at_edges(s.pos,s.rgnend); local delta=ns-s.pos
    move_items_fully_in_range(s.pos,s.rgnend,delta); move_markers_regions_in_range(s.pos,s.rgnend,delta); move_tempo_markers_in_range(s.pos,s.rgnend,delta)
    by_id[s.id].pos=ns; by_id[s.id].rgnend=ne; s.pos=ns; s.rgnend=ne; temp_cursor=ne+1.0
  end
  local GAP=300.0; local cursor=GAP
  for _,id in ipairs(order) do
    local s=by_id[id]
    if s then
      local len=s.rgnend-s.pos; local ns=cursor; local ne=ns+len
      split_items_at_edges(s.pos,s.rgnend); local delta=ns-s.pos
      move_items_fully_in_range(s.pos,s.rgnend,delta); move_markers_regions_in_range(s.pos,s.rgnend,delta); move_tempo_markers_in_range(s.pos,s.rgnend,delta)
      s.pos=ns; s.rgnend=ne; cursor=ne+GAP
    end
  end
end

function delete_selected_songs()
  ensure_runtime_project_setup(); reorder_mode=false; reorder_order={}; reorder_sel={}
  local songs=get_song_regions_sorted(); if #songs==0 then return end
  local sel={}
  for _,s in ipairs(songs) do if delete_sel[s.id] then sel[#sel+1]={id=s.id,pos=s.pos,rgnend=s.rgnend} end end
  if #sel==0 then return end
  table.sort(sel,function(a,b) return a.pos>b.pos end)
  reaper.Undo_BeginBlock(); reaper.PreventUIRefresh(1)
  local snap=capture_timeline_positions()
  for _,x in ipairs(sel) do
    split_items_at_edges(x.pos,x.rgnend); delete_items_overlapping(x.pos,x.rgnend)
    local _,nm,nr=reaper.CountProjectMarkers(0)
    for i=(nm+nr-1),0,-1 do
      local rv,isrgn,mpos,rgnend,name,id=reaper.EnumProjectMarkers(i)
      if rv and (not isrgn) and mpos>=x.pos-0.000001 and mpos<x.rgnend-0.000001 then reaper.DeleteProjectMarker(0,id,false) end
    end
    delete_tempo_markers_in_range(x.pos,x.rgnend)
    reaper.DeleteProjectMarker(0,x.id,true); reaper.DeleteProjectMarker(0,x.id,false)
  end
  save_logical_song_order(get_physical_song_indices()); sync_all_song_metadata()
  restore_existing_items_from_snapshot(snap); restore_surviving_tempo_markers_from_snapshot(snap,sel)
  apply_timebase_safety(); reaper.PreventUIRefresh(-1)
  reaper.Undo_EndBlock("ShowEngine - DELETE SONG(S)",-1); reaper.UpdateArrange()
end

function apply_reorder_if_ready()
  ensure_runtime_project_setup()
  local songs=get_active_logical_song_order(); if #songs==0 then return end
  if #reorder_order~=#songs then return end
  local passive=get_passive_song_set(); local full_order={}
  for _,idx in ipairs(reorder_order) do full_order[#full_order+1]=idx end
  local passive_list={}; for idx,v in pairs(passive) do if v then passive_list[#passive_list+1]=idx end end
  table.sort(passive_list); for _,idx in ipairs(passive_list) do full_order[#full_order+1]=idx end
  save_logical_song_order(full_order); sync_all_song_metadata(); reaper.UpdateArrange()
end


-- =============================================================================
-- [18] CORE: IMPORT / EXPORT (placeholders for unfinished parts)
-- =============================================================================

function run_export()        log_add("INFO","Export: not yet implemented") end
function run_import_setlist()log_add("INFO","Import Setlist: not yet implemented") end


-- =============================================================================
-- [19] CORE: HEALTH / LOG / FUTURE STUBS
-- =============================================================================

function run_health_check_report()
  local lines={"ShowEngine Health Check","-----------------------"}
  for _,r in ipairs(DATA.TRACK_ROLE_STATUS) do
    local enabled=tostring(CONFIG[r.enable] or DEFAULT_CONFIG[r.enable] or "0")=="1"
    local name=tostring(CONFIG[r.name] or DEFAULT_CONFIG[r.name] or "")
    if not enabled then lines[#lines+1]="- "..r.label..": OFF"
    elseif find_track_by_name and find_track_by_name(name) then
      local tr=find_track_by_name(name)
      if r.master_off and tr then
        local ms=reaper.GetMediaTrackInfo_Value(tr,"B_MAINSEND") or 0
        lines[#lines+1]="- "..r.label..": OK ("..name..") / master send "..(ms==0 and "OFF" or "ON - WARNING")
      else lines[#lines+1]="- "..r.label..": OK ("..name..")" end
    else lines[#lines+1]="- "..r.label..": MISSING ("..name..")" end
  end
  lines[#lines+1]=""; lines[#lines+1]="System / device info"
  lines[#lines+1]="- Audio device: manual / REAPER Preferences"
  local sr=0; if reaper.GetSetProjectInfo then sr=tonumber(reaper.GetSetProjectInfo(0,"PROJECT_SRATE",0,false)) or 0 end
  lines[#lines+1]="- Project sample rate: "..(sr>0 and tostring(math.floor(sr)).." Hz" or "device/default")
  if reaper.GetNumMIDIOutputs then lines[#lines+1]="- MIDI outputs: "..tostring(reaper.GetNumMIDIOutputs() or 0).." detected" end
  local songs=get_song_regions_sorted and get_song_regions_sorted() or {}
  lines[#lines+1]=""; lines[#lines+1]="- Songs/regions: "..tostring(#songs)
  lines[#lines+1]="- Dry Run: "..(dry_run_enabled and "ON" or "OFF")
  lines[#lines+1]=""; lines[#lines+1]="Plugin v"..VERSION.plugin.." | AddMarker v"..VERSION.marker.." | JSFX v"..VERSION.jsfx
  health_check_report=table.concat(lines,"\n"); health_check_open=true
end

function run_setup_audit_report()
  setup_audit_report=SETUP_CORE.build_audit_report(); setup_audit_open=true
end

-- Future stubs (placeholders)
function run_device_selector() log_add("INFO","Device Selector: not yet implemented") end
function run_backup()          log_add("INFO","Backup: not yet implemented") end
function remote_send(cmd,data) log_add("INFO","Remote send: not yet implemented") end

-- =============================================================================
-- [20] CORE: CREATE SONG
-- =============================================================================

function prefill_next_song_fields(keep_settings)
  local _,nm,nr=reaper.CountProjectMarkers(0); local max_song=0
  for i=0,(nm+nr-1) do
    local rv,isrgn,_,_,_,id=reaper.EnumProjectMarkers(i)
    if rv and isrgn and id and id>=1 and id<100 and id>max_song then max_song=id end
  end
  local idx=max_song+1; ns_name="Song "..idx; ns_tc=default_tc_for_index(idx)
  ns_hd_file,ns_tc_file,ns_drum_file="","",""
  if not keep_settings then
    ns_bpm=CONFIG.DEFAULT_BPM or "120"; ns_len=CONFIG.SONG_LEN_MIN or "5"
    ns_ts=CONFIG.DEFAULT_CLICK or NS_DEF_TS; ns_fps=CONFIG.DEFAULT_FPS or "25"
    ns_tc_on=NS_DEF_TC_ON; ns_bpm_on=NS_DEF_BPM_ON; ns_click_on=NS_DEF_CLICK_ON
  end
end

function save_newsong_defaults()
  reaper.SetExtState("HORPI_SHOWENGINE","NS_TC_ON",    ns_tc_on    and "1" or "0",true)
  reaper.SetExtState("HORPI_SHOWENGINE","NS_BPM_ON",   ns_bpm_on   and "1" or "0",true)
  reaper.SetExtState("HORPI_SHOWENGINE","NS_CLICK_ON", ns_click_on and "1" or "0",true)
  reaper.SetExtState("HORPI_SHOWENGINE","NS_TS",       ns_ts or "4/4",true)
  NS_DEF_TC_ON=ns_tc_on; NS_DEF_BPM_ON=ns_bpm_on; NS_DEF_CLICK_ON=ns_click_on; NS_DEF_TS=ns_ts or "4/4"
end

function song_builder_dialog() prefill_next_song_fields(false); new_song_open=true end

function get_best_edit_song_index()
  local cur=reaper.GetCursorPosition(); local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,(nm+nr-1) do
    local rv,isrgn,pos,rgnend,_,id=reaper.EnumProjectMarkers(i)
    if rv and isrgn and cur>=pos and cur<rgnend then return id end
  end
  local songs=get_song_regions_sorted(); if #songs>0 then return songs[1].id end; return nil
end

function open_edit_song_dialog()
  local idx=get_best_edit_song_index(); if not idx then return end
  es_song_idx=idx
  local pos,rend,name=get_song_region_by_index(idx); if not pos then return end
  es_region_start=pos; es_region_end=rend or pos
  local vals=read_song_core_values(pos,idx,name)
  es_name=strip_song_prefix(vals.name or ""); es_bpm=vals.bpm or ""; es_tc=vals.tc or ""
  es_ts=vals.time_signature or "4/4"; es_fps=vals.fps or "25"
  es_has_bpm=vals.has_bpm or false; es_has_tc=vals.has_tc or false; es_has_click=vals.has_click or false
  edit_song_open=true
end

function load_edit_song_by_index(idx)
  if not idx then return end
  local old_cursor=reaper.GetCursorPosition(); goto_index(idx); open_edit_song_dialog()
  reaper.SetEditCurPos(old_cursor,false,false)
end

function edit_song_step(delta)
  if not es_song_idx then return end
  local order=get_active_logical_song_order(); if #order==0 then return end
  for i,idx in ipairs(order) do
    if idx==es_song_idx then local next_idx=order[i+delta]; if next_idx then load_edit_song_by_index(next_idx) end; return end
  end
end

function apply_edit_song()
  if not es_song_idx then return end; local pos=es_region_start; if not pos then return end
  reaper.Undo_BeginBlock()
  local base_name=trim_text(es_name); local new_region_name=normalize_song_name(es_song_idx,base_name)
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,(nm+nr-1) do
    local rv,isrgn,mpos,rend,name,id=reaper.EnumProjectMarkers(i)
    if rv and id==es_song_idx then reaper.SetProjectMarker2(0,id,isrgn,mpos,rend or 0,new_region_name) end
  end
  if es_has_tc then
    local tc_sec=parse_tc_to_seconds(es_tc,fps_label_to_number(es_fps))
    if tc_sec then
      local it_midi=find_track_item_at_pos(TRACK_TC_MIDI,pos); local it_smpte=find_track_item_at_pos(TRACK_TC_SMPTE,pos)
      if it_midi  then configure_tc_item(it_midi,  tc_sec,2,es_fps) end
      if it_smpte then configure_tc_item(it_smpte, tc_sec,0,es_fps) end
    end
  end
  if es_has_bpm then
    local bpm_val=tonumber(es_bpm)
    if bpm_val and bpm_val>0 then
      local snap=capture_timeline_positions(); local ts_num,ts_den=parse_time_signature(es_ts)
      restore_tempo_markers_after_edit_timesig(snap,pos,ts_num,ts_den)
      add_or_set_tempo_marker(pos,bpm_val,ts_num,ts_den)
    end
  end
  local song_len=(es_region_end or pos)-pos
  force_song_generator_lengths(pos,song_len,es_has_tc,es_has_click)
  sync_song_metadata(es_song_idx,pos,base_name)
  reaper.Undo_EndBlock("ShowEngine - Edit Song "..tostring(es_song_idx),-1); reaper.UpdateArrange()
end

function create_song_from_dialog()
  local _,nm,nr=reaper.CountProjectMarkers(0); local max_song=0
  for i=0,(nm+nr-1) do
    local rv,isrgn,_,_,_,id=reaper.EnumProjectMarkers(i)
    if rv and isrgn and id and id>max_song then max_song=id end
  end
  local idx=max_song+1; local bpm_val=tonumber(ns_bpm); local len_sec=(tonumber(ns_len) or 5)*60.0
  local songs=get_song_regions_sorted(); local gap_sec=(tonumber(CONFIG.SONG_GAP_MIN) or 5)*60.0
  local start_min_sec=(tonumber(CONFIG.FIRST_START_MIN) or 5)*60.0
  local pos
  if #songs==0 then pos=start_min_sec else local last=songs[#songs]; pos=last.rgnend+gap_sec end
  if ns_hd_file~="" then local flen=media_source_length_seconds(ns_hd_file); if flen and flen>0 then len_sec=flen end end
  local region_name=normalize_song_name(idx,trim_text(ns_name))
  reaper.Undo_BeginBlock(); reaper.PreventUIRefresh(1)
  reaper.AddProjectMarker2(0,true, pos,pos+len_sec,region_name,idx,0)
  reaper.AddProjectMarker2(0,false,pos,0,           region_name,idx,0)
  if ns_bpm_on and bpm_val and bpm_val>0 then
    local ts_num,ts_den=parse_time_signature(ns_ts); add_or_set_tempo_marker(pos,bpm_val,ts_num,ts_den)
  end
  if ns_hd_file~="" then import_media_file_to_track(ns_hd_file,"HD_AUDIO",pos) end
  force_song_generator_lengths(pos,len_sec,ns_tc_on,(ns_bpm_on and ns_click_on))
  if ns_tc_on then
    local tc_sec=parse_tc_to_seconds(ns_tc,fps_label_to_number(ns_fps)) or 0
    local it_midi=find_track_item_at_pos(TRACK_TC_MIDI,pos); local it_smpte=find_track_item_at_pos(TRACK_TC_SMPTE,pos)
    if it_midi  then configure_tc_item(it_midi,  tc_sec,2,ns_fps) end
    if it_smpte then configure_tc_item(it_smpte, tc_sec,0,ns_fps) end
    if ns_tc_file~="" then import_media_file_to_track(ns_tc_file,"TC_SMPTE",pos) end
  end
  if ns_drum_file~="" then import_media_file_to_track(ns_drum_file,"DRUM_STEM",pos) end
  save_logical_song_order(get_physical_song_indices()); sync_song_metadata(idx,pos,trim_text(ns_name))
  reaper.PreventUIRefresh(-1); reaper.Undo_EndBlock("ShowEngine - Create Song "..tostring(idx),-1); reaper.UpdateArrange()
end

function file_button(label_if_empty, current_path, id_suffix, width)
  current_path=tostring(current_path or "")
  local label=(current_path~="") and "DELETE" or label_if_empty
  id_suffix=tostring(id_suffix or label_if_empty or "file"); width=tonumber(width) or 70
  return reaper.ImGui_Button(ctx,label.."##"..id_suffix,width,0)
end

-- =============================================================================
-- [21] GUI COMPONENTS
-- =============================================================================

push_button_color = function(bg)
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_Button(),       bg)
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_ButtonHovered(),bg)
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_ButtonActive(), bg)
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_Text(),         C_TEXT)
end
pop_button_color = function() reaper.ImGui_PopStyleColor(ctx,4) end

function ctrl_button(txt,bg,w,h,action,label)
  push_button_color(bg); local pressed=reaper.ImGui_Button(ctx,txt,w,h); pop_button_color()
  if pressed and action then safe_call(action,label or txt) end
end

UI_HELPER = UI_HELPER or {}
function UI_HELPER.center_cursor_for_cell(cell_w,item_w)
  if reaper.ImGui_SetCursorPosX and reaper.ImGui_GetCursorPosX then
    local x=reaper.ImGui_GetCursorPosX(ctx)
    reaper.ImGui_SetCursorPosX(ctx,x+math.max(0,(cell_w-item_w)/2))
  end
end
function UI_HELPER.checkbox(key,cell_w)
  local v=tostring(setup_draft[key] or "0")=="1"
  if cell_w then UI_HELPER.center_cursor_for_cell(cell_w,18) end
  local changed,new_v=reaper.ImGui_Checkbox(ctx,"##"..key,v)
  if changed then setup_draft[key]=new_v and "1" or "0" end
end
function UI_HELPER.input_text(key,width,fallback)
  reaper.ImGui_SetNextItemWidth(ctx,width or 120)
  local changed,val=reaper.ImGui_InputText(ctx,"##"..key,setup_draft[key] or fallback or "")
  if changed then setup_draft[key]=val end
end
function UI_HELPER.popup_select(key,value,options,labels,width,popup_id)
  popup_id=popup_id or ("popup_"..key)
  local display=value or (options and options[1]) or ""
  if labels then for i,o in ipairs(options or {}) do if o==value then display=labels[i] or display; break end end end
  local btn_w=width or 120; if btn_w==-1 then btn_w=reaper.ImGui_GetContentRegionAvail(ctx) end
  push_button_color(C_BLUE)
  if reaper.ImGui_Button(ctx,display.."##"..popup_id,btn_w,0) then reaper.ImGui_OpenPopup(ctx,popup_id) end
  pop_button_color()
  if reaper.ImGui_BeginPopup(ctx,popup_id) then
    for _,opt in ipairs(options or {}) do
      if reaper.ImGui_Selectable(ctx,opt,opt==value) then setup_draft[key]=opt end
    end
    reaper.ImGui_EndPopup(ctx)
  end
end
function UI_HELPER.color_swatch_popup(color_key,swatch_w)
  local raw=setup_draft[color_key] or "128,128,128"
  local r,g,b=raw:match("^(%d+),(%d+),(%d+)$")
  r,g,b=tonumber(r) or 128,tonumber(g) or 128,tonumber(b) or 128
  push_button_color(col(r,g,b,255))
  local clicked=reaper.ImGui_Button(ctx,"##swatch_"..color_key,swatch_w or 84,0)
  pop_button_color()
  if clicked then reaper.ImGui_OpenPopup(ctx,"color_popup_"..color_key) end
  if reaper.ImGui_BeginPopup(ctx,"color_popup_"..color_key) then
    for _,preset in ipairs(DATA.MARKER_COLOR_PRESETS) do
      local pr,pg,pb=preset[2],preset[3],preset[4]
      push_button_color(col(pr,pg,pb,255))
      if reaper.ImGui_Button(ctx,preset[1].."##preset_"..color_key.."_"..preset[1],60,0) then
        setup_draft[color_key]=string.format("%d,%d,%d",pr,pg,pb); reaper.ImGui_CloseCurrentPopup(ctx)
      end
      pop_button_color()
    end
    reaper.ImGui_EndPopup(ctx)
  end
end

-- Setup table helpers
function setup_checkbox(label,key)
  local v=tostring(setup_draft[key] or "0")=="1"
  local changed,new_v=reaper.ImGui_Checkbox(ctx,label,v)
  if changed then setup_draft[key]=new_v and "1" or "0" end
end
function setup_input_text(label,key,width)
  reaper.ImGui_SetNextItemWidth(ctx,width or 220)
  local changed,val=reaper.ImGui_InputText(ctx,label,setup_draft[key] or "")
  if changed then setup_draft[key]=val end
end
function setup_table_row(label,key,enable_key,width)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1)
  if enable_key then
    local v=tostring(setup_draft[enable_key] or "0")=="1"
    local changed,new_v=reaper.ImGui_Checkbox(ctx,"##"..enable_key,v)
    if changed then setup_draft[enable_key]=new_v and "1" or "0" end
  else reaper.ImGui_Text(ctx,"") end
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  reaper.ImGui_SetNextItemWidth(ctx,width or 230)
  local changed,val=reaper.ImGui_InputText(ctx,"##"..key,setup_draft[key] or "")
  if changed then setup_draft[key]=val end
end
function setup_checkbox_row(label,key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,"")
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  local v=tostring(setup_draft[key] or "0")=="1"
  local changed,new_v=reaper.ImGui_Checkbox(ctx,"##"..key,v)
  if changed then setup_draft[key]=new_v and "1" or "0" end
end
function setup_combo_row(label,key,options,width)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,"")
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  UI_HELPER.popup_select(key,tostring(setup_draft[key] or (options and options[1]) or ""),options,nil,width or -1,"setup_popup_"..key)
end
function setup_show_custom_row(label,key,custom_key,default_value,width)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1)
  local custom=tostring(setup_draft[custom_key] or "0")=="1"
  local changed,new_custom=reaper.ImGui_Checkbox(ctx,"##"..custom_key,custom)
  if changed then setup_draft[custom_key]=new_custom and "1" or "0"; if not new_custom then setup_draft[key]=default_value end end
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  if not custom then reaper.ImGui_BeginDisabled(ctx,true) end
  reaper.ImGui_SetNextItemWidth(ctx,width or 180)
  local changed_val,val=reaper.ImGui_InputText(ctx,"##"..key,setup_draft[key] or default_value)
  if changed_val then setup_draft[key]=val end
  if not custom then reaper.ImGui_EndDisabled(ctx) end
end
function setup_folder_row(label,key,width)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1)
  if reaper.ImGui_Button(ctx,"BROWSE##"..key,70,0) then
    local current=setup_draft[key] or ""
    if reaper.JS_Dialog_BrowseForFolder then
      local ok,folder=reaper.JS_Dialog_BrowseForFolder("Select output folder",current)
      if ok and folder and folder~="" then setup_draft[key]=folder end
    else setup_draft[key]=reaper.GetProjectPath("") or "" end
  end
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  reaper.ImGui_SetNextItemWidth(ctx,width or 230)
  local changed,val=reaper.ImGui_InputText(ctx,"##"..key,setup_draft[key] or "")
  if changed then setup_draft[key]=val end
end
function setup_center_checkbox(key,width)
  local v=tostring(setup_draft[key] or "0")=="1"
  local old_x=reaper.ImGui_GetCursorPosX and reaper.ImGui_GetCursorPosX(ctx) or 0
  if reaper.ImGui_SetCursorPosX then reaper.ImGui_SetCursorPosX(ctx,old_x+math.max(0,((width or 60)-18)/2)) end
  local changed,new_v=reaper.ImGui_Checkbox(ctx,"##"..key,v)
  if changed then setup_draft[key]=new_v and "1" or "0" end
end
function setup_export_include_row(label,track_key,marker_key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1); setup_center_checkbox(track_key,86)
  reaper.ImGui_TableSetColumnIndex(ctx,2); setup_center_checkbox(marker_key,92)
end
function shorten_path_for_setup(path,max_chars)
  path=tostring(path or ""); if #path<=(max_chars or 30) then return path end
  return "…"..path:sub(-(max_chars or 30))
end
function setup_browse_only_row(label,key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1)
  if reaper.ImGui_Button(ctx,"BROWSE##"..key,70,0) then
    local current=setup_draft[key] or ""
    if reaper.JS_Dialog_BrowseForFolder then
      local ok,folder=reaper.JS_Dialog_BrowseForFolder("Select folder",current)
      if ok and folder and folder~="" then setup_draft[key]=folder end
    else setup_draft[key]=reaper.GetProjectPath("") or "" end
  end
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  local p=shorten_path_for_setup(setup_draft[key] or "",38)
  reaper.ImGui_Text(ctx,p~="" and p or "(not set)")
end
function parse_rgb_string(s)
  local r,g,b=tostring(s or "128,128,128"):match("^(%d+),(%d+),(%d+)$")
  return tonumber(r) or 128,tonumber(g) or 128,tonumber(b) or 128
end
function setup_marker_color_swatch(color_key) UI_HELPER.color_swatch_popup(color_key,UI_STYLE.SETUP.COLOR_SWATCH_W) end
function setup_marker_config_row(no,fixed_name,key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,tostring(no))
  reaper.ImGui_TableSetColumnIndex(ctx,1); UI_HELPER.checkbox("MARKER_SETUP_ENABLE_"..key,UI_STYLE.SETUP.CUSTOM_MARKER_ENABLE_W)
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  if key=="CUSTOM" then
    reaper.ImGui_SetNextItemWidth(ctx,UI_STYLE.SETUP.CUSTOM_MARKER_TYPE_W)
    local changed,val=reaper.ImGui_InputText(ctx,"##MARKER_SETUP_NAME_CUSTOM",setup_draft["MARKER_SETUP_NAME_CUSTOM"] or "Custom")
    if changed then setup_draft["MARKER_SETUP_NAME_CUSTOM"]=val end
  else reaper.ImGui_Text(ctx,fixed_name) end
  reaper.ImGui_TableSetColumnIndex(ctx,3); UI_HELPER.color_swatch_popup("MARKER_SETUP_COLOR_"..key,UI_STYLE.SETUP.CUSTOM_MARKER_COLOR_W)
  reaper.ImGui_TableSetColumnIndex(ctx,4)
  reaper.ImGui_SetNextItemWidth(ctx,UI_STYLE.SETUP.CUSTOM_MARKER_HOTKEY_W)
  local changed,val=reaper.ImGui_InputText(ctx,"##MARKER_SETUP_HOTKEY_"..key,setup_draft["MARKER_SETUP_HOTKEY_"..key] or "")
  if changed then setup_draft["MARKER_SETUP_HOTKEY_"..key]=val end
end
function setup_device_combo_row(label,key) setup_combo_row(label,key,DATA.DEVICE_OPTIONS,120) end
function setup_table_header(col1,col2,col3)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,col1 or "")
  reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,col2 or "")
  reaper.ImGui_TableSetColumnIndex(ctx,2); reaper.ImGui_Text(ctx,col3 or "")
end
function setup_execution_combo_row(label,key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,"")
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  local current_val=tostring(setup_draft[key] or "OFF")
  UI_HELPER.popup_select(key,current_val,DATA.ADVANCED_RULE_OPTIONS,data_values(DATA.ADVANCED_RULE_LABELS),UI_STYLE.SETUP.ADV_CURRENT_W,"setup_exec_"..key)
end
function setup_route_table_row(label,enable_key,name_key,auto_key,route_key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1)
  if enable_key and enable_key~="" then UI_HELPER.checkbox(enable_key,UI_STYLE.SETUP.TRACK_USED_W) else reaper.ImGui_Text(ctx,"") end
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  if auto_key and auto_key~="" then UI_HELPER.checkbox(auto_key,UI_STYLE.SETUP.TRACK_AUTO_W) else reaper.ImGui_Text(ctx,"") end
  reaper.ImGui_TableSetColumnIndex(ctx,3); UI_HELPER.input_text(name_key,UI_STYLE.SETUP.TRACK_NAME_W,"")
  reaper.ImGui_TableSetColumnIndex(ctx,4); UI_HELPER.input_text(route_key,UI_STYLE.SETUP.TRACK_ROUTE_W,"")
end
function setup_header_text(label)
  reaper.ImGui_Dummy(ctx,0,3); reaper.ImGui_Text(ctx,"  "..label); reaper.ImGui_Dummy(ctx,0,1)
end
function setup_header_row(cols)
  reaper.ImGui_TableNextRow(ctx,reaper.ImGui_TableRowFlags_Headers and reaper.ImGui_TableRowFlags_Headers() or 0,UI_STYLE.SETUP.HEADER_H)
  for i,label in ipairs(cols or {}) do reaper.ImGui_TableSetColumnIndex(ctx,i-1); reaper.ImGui_Text(ctx,label) end
end
function setup_basic_divider(width)
  reaper.ImGui_Dummy(ctx,0,UI_STYLE.SETUP.DIVIDER_TOP); reaper.ImGui_Separator(ctx); reaper.ImGui_Dummy(ctx,0,UI_STYLE.SETUP.DIVIDER_BOTTOM)
end
function setup_basic_combo_value_row(label,key,options)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,"")
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  UI_HELPER.popup_select(key,setup_draft[key] or options[1],options,nil,120,"basic_combo_"..key)
end
function setup_basic_combo_value_row_2col(label,key,options)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1)
  UI_HELPER.popup_select(key,setup_draft[key] or options[1],options,nil,-1,"basic_combo2_"..key)
end
function setup_basic_text_row(label,key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,"")
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  local changed,val=reaper.ImGui_InputText(ctx,"##"..key,setup_draft[key] or "",256)
  if changed then setup_draft[key]=val end
end
function setup_basic_text_row_wide(label,key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,"")
  reaper.ImGui_TableSetColumnIndex(ctx,2); reaper.ImGui_SetNextItemWidth(ctx,-1)
  local changed,val=reaper.ImGui_InputText(ctx,"##"..key,setup_draft[key] or "",256)
  if changed then setup_draft[key]=val end
end
function setup_basic_custom_row_wide(label,key,custom_key,default_value,custom_w)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1)
  local custom=tostring(setup_draft[custom_key] or "0")=="1"
  local changed,new_custom=reaper.ImGui_Checkbox(ctx,"##"..custom_key,custom)
  if changed then setup_draft[custom_key]=new_custom and "1" or "0"; if not new_custom then setup_draft[key]=default_value end end
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  if not custom then reaper.ImGui_BeginDisabled(ctx,true) end
  reaper.ImGui_SetNextItemWidth(ctx,-1)
  local changed_val,val=reaper.ImGui_InputText(ctx,"##"..key,setup_draft[key] or default_value)
  if changed_val then setup_draft[key]=val end
  if not custom then reaper.ImGui_EndDisabled(ctx) end
end
function setup_tabs_row()
  local tab_w=math.floor((ROW_W_TOTAL-(SPACING*(#DATA.SETUP_TABS-1)))/#DATA.SETUP_TABS)
  for i,tab in ipairs(DATA.SETUP_TABS) do
    push_button_color(setup_page==tab.key and C_CYAN or C_BLUE)
    if reaper.ImGui_Button(ctx,tab.label.."##stab_"..tab.key,tab_w,24) then setup_page=tab.key end
    pop_button_color()
    if i<#DATA.SETUP_TABS then reaper.ImGui_SameLine(ctx) end
  end
end
function setup_palette_colors(theme) return DATA.PALETTES[theme] or DATA.PALETTES["Horpi"] end
function render_palette_preview_row(theme)
  local colors=setup_palette_colors(theme)
  for i,c in ipairs(colors or {}) do
    push_button_color(col(c[1] or 0,c[2] or 0,c[3] or 0,255))
    reaper.ImGui_Button(ctx,"##pal_prev_"..i,28,16); pop_button_color()
    if i<#(colors or {}) then reaper.ImGui_SameLine(ctx) end
  end
end

-- =============================================================================
-- [22] GUI PAGES
-- =============================================================================

function render_health_check_popup()
  if health_check_open then reaper.ImGui_OpenPopup(ctx,T("health_check_title")) end
  local visible,open=reaper.ImGui_BeginPopupModal(ctx,T("health_check_title"),true,reaper.ImGui_WindowFlags_AlwaysAutoResize())
  if visible then
    reaper.ImGui_Text(ctx,health_check_report or ""); reaper.ImGui_Separator(ctx)
    if reaper.ImGui_Button(ctx,T("btn_close"),120,0) then health_check_open=false; reaper.ImGui_CloseCurrentPopup(ctx) end
    reaper.ImGui_EndPopup(ctx)
  end
  if open==false then health_check_open=false end
end

function render_setup_audit_popup()
  if setup_audit_open then reaper.ImGui_OpenPopup(ctx,T("setup_audit_title")) end
  local visible,open=reaper.ImGui_BeginPopupModal(ctx,T("setup_audit_title"),true,reaper.ImGui_WindowFlags_AlwaysAutoResize())
  if visible then
    reaper.ImGui_Text(ctx,setup_audit_report or ""); reaper.ImGui_Separator(ctx)
    if reaper.ImGui_Button(ctx,T("btn_close"),120,0) then setup_audit_open=false; reaper.ImGui_CloseCurrentPopup(ctx) end
    reaper.ImGui_EndPopup(ctx)
  end
  if open==false then setup_audit_open=false end
end

-- ---- New Song Modal ----
function render_new_song_modal()
  if not new_song_open then return end
  local flags=reaper.ImGui_WindowFlags_NoCollapse(); local open=true
  if reaper.ImGui_SetNextWindowSize then reaper.ImGui_SetNextWindowSize(ctx,math.max(ROW_W_TOTAL+22,610),0,reaper.ImGui_Cond_Always()) end
  local visible; visible,open=reaper.ImGui_Begin(ctx,T("ns_title"),open,flags)
  if not open then new_song_open=false end
  if visible then
    local modal_w=math.max(ROW_W_TOTAL-12,570)
    local col1_w=150; local col2_w=34; local file_col_w=92
    local col3_w=math.max(140,modal_w-col1_w-col2_w-file_col_w-(SPACING*3))
    if reaper.ImGui_BeginTable(ctx,"ns_tbl",4,reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx,"Field",reaper.ImGui_TableColumnFlags_WidthFixed(),col1_w)
      reaper.ImGui_TableSetupColumn(ctx,"OnOff",reaper.ImGui_TableColumnFlags_WidthFixed(),col2_w)
      reaper.ImGui_TableSetupColumn(ctx,"Value",reaper.ImGui_TableColumnFlags_WidthFixed(),col3_w)
      reaper.ImGui_TableSetupColumn(ctx,"File", reaper.ImGui_TableColumnFlags_WidthFixed(),file_col_w)
      -- Name
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,T("ns_field_name"))
      reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,"")
      reaper.ImGui_TableSetColumnIndex(ctx,2)
      local _; _,ns_name=reaper.ImGui_InputText(ctx,"##ns_name",ns_name or "",256)
      reaper.ImGui_TableSetColumnIndex(ctx,3); reaper.ImGui_Text(ctx,"")
      -- HD Length
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,T("ns_field_length"))
      reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,"")
      reaper.ImGui_TableSetColumnIndex(ctx,2)
      if ns_hd_file~="" then reaper.ImGui_BeginDisabled(ctx) end
      local _2; _2,ns_len=reaper.ImGui_InputText(ctx,"##ns_len",ns_len or "5",32)
      if ns_hd_file~="" then
        reaper.ImGui_EndDisabled(ctx)
        local flen=media_source_length_seconds(ns_hd_file)
        if flen then reaper.ImGui_SameLine(ctx); reaper.ImGui_Text(ctx,string.format("%.2f min",flen/60.0)) end
      end
      reaper.ImGui_TableSetColumnIndex(ctx,3)
      if file_button("FILE",ns_hd_file,"ns_hd_file",88) then
        if ns_hd_file~="" then ns_hd_file="" else ns_hd_file=browse_media_file("Select HD / main audio file") or ns_hd_file end
      end
      -- Timecode
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,T("ns_field_tc"))
      reaper.ImGui_TableSetColumnIndex(ctx,1)
      local _3; _3,ns_tc_on=reaper.ImGui_Checkbox(ctx,"##ns_tc_on",ns_tc_on)
      reaper.ImGui_TableSetColumnIndex(ctx,2)
      if not ns_tc_on then reaper.ImGui_BeginDisabled(ctx) end
      local _4; _4,ns_tc=reaper.ImGui_InputText(ctx,"##ns_tc",ns_tc or "",32)
      reaper.ImGui_SameLine(ctx)
      local cf=combo_index_of(FPS_OPTIONS,ns_fps,2)
      local changed_fps,new_fps_idx=reaper.ImGui_Combo(ctx,"##ns_fps▼",cf,table.concat(FPS_OPTIONS,"\0").."\0\0")
      if changed_fps then ns_fps=FPS_OPTIONS[new_fps_idx+1] end
      if not ns_tc_on then reaper.ImGui_EndDisabled(ctx) end
      reaper.ImGui_TableSetColumnIndex(ctx,3)
      if not ns_tc_on then reaper.ImGui_BeginDisabled(ctx) end
      if file_button("FILE",ns_tc_file,"ns_tc_file",88) then
        if ns_tc_file~="" then ns_tc_file="" else ns_tc_file=browse_media_file("Select timecode audio file") or ns_tc_file end
      end
      if not ns_tc_on then reaper.ImGui_EndDisabled(ctx) end
      -- BPM / Click
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,T("ns_field_bpm"))
      reaper.ImGui_TableSetColumnIndex(ctx,1)
      local _5; _5,ns_bpm_on=reaper.ImGui_Checkbox(ctx,"##ns_bpm_on",ns_bpm_on)
      reaper.ImGui_TableSetColumnIndex(ctx,2)
      if not ns_bpm_on then ns_click_on=false; reaper.ImGui_BeginDisabled(ctx) end
      local _6; _6,ns_bpm=reaper.ImGui_InputText(ctx,"##ns_bpm",ns_bpm or "120",16)
      reaper.ImGui_SameLine(ctx)
      local _7; _7,ns_click_on=reaper.ImGui_Checkbox(ctx,"##ns_click_on",ns_click_on)
      reaper.ImGui_SameLine(ctx)
      if not ns_click_on then reaper.ImGui_BeginDisabled(ctx) end
      local cts=combo_index_of(CLICK_OPTIONS,ns_ts,4)
      local changed_ts,new_ts_idx=reaper.ImGui_Combo(ctx,"##ns_ts▼",cts,table.concat(CLICK_OPTIONS,"\0").."\0\0")
      if changed_ts then
        local picked=CLICK_OPTIONS[new_ts_idx+1]
        if picked=="Custom [a/b]" then
          local ok,val=reaper.GetUserInputs("Custom Click",1,"Signature a/b",ns_ts~="" and ns_ts or "7/8")
          if ok and val and val:match("^%d+%s*/%s*%d+$") then ns_ts=val end
        else ns_ts=picked end
      end
      if not ns_click_on then reaper.ImGui_EndDisabled(ctx) end
      if not ns_bpm_on   then reaper.ImGui_EndDisabled(ctx) end
      reaper.ImGui_TableSetColumnIndex(ctx,3)
      if file_button("DRUM",ns_drum_file,"ns_drum_file",88) then
        if ns_drum_file~="" then ns_drum_file="" else ns_drum_file=browse_media_file("Select drum stem file") or ns_drum_file end
      end
      reaper.ImGui_EndTable(ctx)
    end
    reaper.ImGui_Separator(ctx)
    local btn_w=math.floor((modal_w-(SPACING*3))/4)
    push_button_color(C_BLUE)
    if reaper.ImGui_Button(ctx,T("ns_btn_save_default"),btn_w,0) then save_newsong_defaults() end
    pop_button_color(); reaper.ImGui_SameLine(ctx)
    push_button_color(C_GREEN)
    if reaper.ImGui_Button(ctx,T("ns_btn_create_exit"),btn_w,0) then create_song_from_dialog(); new_song_open=false end
    pop_button_color(); reaper.ImGui_SameLine(ctx)
    push_button_color(C_GREEN)
    if reaper.ImGui_Button(ctx,T("ns_btn_create_next"),btn_w,0) then create_song_from_dialog(); prefill_next_song_fields(true) end
    pop_button_color(); reaper.ImGui_SameLine(ctx)
    push_button_color(C_RED)
    if reaper.ImGui_Button(ctx,T("ns_btn_exit"),btn_w,0) then new_song_open=false end
    pop_button_color()
    reaper.ImGui_End(ctx)
  end
end

-- ---- Edit Song Modal ----
function render_edit_song_modal()
  if not edit_song_open then return end
  local flags=reaper.ImGui_WindowFlags_NoCollapse(); local open=true
  if reaper.ImGui_SetNextWindowSize then reaper.ImGui_SetNextWindowSize(ctx,ROW_W_TOTAL+22,0,reaper.ImGui_Cond_Always()) end
  local visible; visible,open=reaper.ImGui_Begin(ctx,T("es_title"),open,flags)
  if not open then edit_song_open=false end
  if visible then
    local modal_w=ROW_W_TOTAL-12; local col1_w=178; local col2_w=42
    local col3_w=math.max(140,modal_w-col1_w-col2_w-(SPACING*2))
    if reaper.ImGui_BeginTable(ctx,"es_tbl",3,reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx,"Field",reaper.ImGui_TableColumnFlags_WidthFixed(),col1_w)
      reaper.ImGui_TableSetupColumn(ctx,"OnOff",reaper.ImGui_TableColumnFlags_WidthFixed(),col2_w)
      reaper.ImGui_TableSetupColumn(ctx,"Value",reaper.ImGui_TableColumnFlags_WidthFixed(),col3_w)
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,T("es_field_name"))
      reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,"")
      reaper.ImGui_TableSetColumnIndex(ctx,2)
      local _; _,es_name=reaper.ImGui_InputText(ctx,"##es_name",es_name or "",256)
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,T("es_field_tc"))
      reaper.ImGui_TableSetColumnIndex(ctx,1)
      local _1; _1,es_has_tc=reaper.ImGui_Checkbox(ctx,"##es_tc_on",es_has_tc)
      reaper.ImGui_TableSetColumnIndex(ctx,2)
      if not es_has_tc then reaper.ImGui_BeginDisabled(ctx) end
      local _2; _2,es_tc=reaper.ImGui_InputText(ctx,"##es_tc",es_tc or "",32)
      reaper.ImGui_SameLine(ctx)
      local cf=combo_index_of(FPS_OPTIONS,es_fps,2)
      local changed_fps,new_fps_idx=reaper.ImGui_Combo(ctx,"##es_fps▼",cf,table.concat(FPS_OPTIONS,"\0").."\0\0")
      if changed_fps then es_fps=FPS_OPTIONS[new_fps_idx+1] end
      if not es_has_tc then reaper.ImGui_EndDisabled(ctx) end
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,T("es_field_bpm"))
      reaper.ImGui_TableSetColumnIndex(ctx,1)
      reaper.ImGui_BeginDisabled(ctx)
      local _3; _3,es_has_bpm=reaper.ImGui_Checkbox(ctx,"##es_bpm_on_readonly",es_has_bpm)
      reaper.ImGui_EndDisabled(ctx)
      if not es_has_bpm then es_has_click=false end
      reaper.ImGui_TableSetColumnIndex(ctx,2)
      reaper.ImGui_Text(ctx,es_has_bpm and (es_bpm~="" and es_bpm or "120") or "-")
      reaper.ImGui_SameLine(ctx)
      if not es_has_bpm then reaper.ImGui_BeginDisabled(ctx) end
      local _4; _4,es_has_click=reaper.ImGui_Checkbox(ctx,"##es_click_on",es_has_click)
      if not es_has_bpm then reaper.ImGui_EndDisabled(ctx) end
      reaper.ImGui_SameLine(ctx)
      if not es_has_click or not es_has_bpm then reaper.ImGui_BeginDisabled(ctx) end
      local cts=combo_index_of(CLICK_OPTIONS,es_ts,4)
      local changed_ts,new_ts_idx=reaper.ImGui_Combo(ctx,"##es_ts▼",cts,table.concat(CLICK_OPTIONS,"\0").."\0\0")
      if changed_ts then
        local picked=CLICK_OPTIONS[new_ts_idx+1]
        if picked=="Custom [a/b]" then
          local ok,val=reaper.GetUserInputs("Custom Click",1,"Signature a/b",es_ts~="" and es_ts or "7/8")
          if ok and val and val:match("^%d+%s*/%s*%d+$") then es_ts=val end
        else es_ts=picked end
      end
      if not es_has_click or not es_has_bpm then reaper.ImGui_EndDisabled(ctx) end
      reaper.ImGui_EndTable(ctx)
    end
    reaper.ImGui_Separator(ctx)
    local nav_w=math.floor((modal_w-SPACING)/2)
    push_button_color(C_NEXT)
    if reaper.ImGui_Button(ctx,T("es_btn_prev"),nav_w,0) then edit_song_step(-1) end
    pop_button_color(); reaper.ImGui_SameLine(ctx)
    push_button_color(C_NEXT)
    if reaper.ImGui_Button(ctx,T("es_btn_next"),nav_w,0) then edit_song_step(1) end
    pop_button_color()
    local btn_w=math.floor((modal_w-(SPACING*2))/3)
    push_button_color(C_GREEN)
    if reaper.ImGui_Button(ctx,T("es_btn_apply"),btn_w,0) then apply_edit_song() end
    pop_button_color(); reaper.ImGui_SameLine(ctx)
    push_button_color(C_GREEN)
    if reaper.ImGui_Button(ctx,T("es_btn_apply_exit"),btn_w,0) then apply_edit_song(); edit_song_open=false end
    pop_button_color(); reaper.ImGui_SameLine(ctx)
    push_button_color(C_RED)
    if reaper.ImGui_Button(ctx,T("es_btn_exit"),btn_w,0) then edit_song_open=false end
    pop_button_color()
    reaper.ImGui_End(ctx)
  end
end

-- ---- Setup Overlay ----
function render_setup_overlay()
  if not setup_draft then reset_setup_draft() end
  reaper.ImGui_Text(ctx,T("setup_title")); reaper.ImGui_Separator(ctx)
  local table_w=ROW_W_TOTAL-4
  local BASIC_ROLE_W=UI_STYLE.SETUP.TRACK_ROLE_W; local BASIC_USED_W=UI_STYLE.SETUP.TRACK_USED_W
  local BASIC_AUTO_W=UI_STYLE.SETUP.TRACK_AUTO_W; local BASIC_NAME_W=UI_STYLE.SETUP.TRACK_NAME_W
  local BASIC_ROUTE_W=UI_STYLE.SETUP.TRACK_ROUTE_W; local BASIC_VALUE_W=BASIC_NAME_W+BASIC_ROUTE_W
  local function bpush() local p=0; if reaper.ImGui_StyleVar_CellPadding then reaper.ImGui_PushStyleVar(ctx,reaper.ImGui_StyleVar_CellPadding(),2,2); p=1 end; return p end
  local function bpop(p) if p and p>0 then reaper.ImGui_PopStyleVar(ctx,p) end end

  if setup_page=="BASIC" then
    local s=bpush()
    if reaper.ImGui_BeginTable(ctx,"setup_track_roles",5,reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx,"Track role",reaper.ImGui_TableColumnFlags_WidthFixed(),BASIC_ROLE_W)
      reaper.ImGui_TableSetupColumn(ctx,"Used",      reaper.ImGui_TableColumnFlags_WidthFixed(),BASIC_USED_W)
      reaper.ImGui_TableSetupColumn(ctx,"Auto",      reaper.ImGui_TableColumnFlags_WidthFixed(),BASIC_AUTO_W)
      reaper.ImGui_TableSetupColumn(ctx,"Track name",reaper.ImGui_TableColumnFlags_WidthFixed(),BASIC_NAME_W)
      reaper.ImGui_TableSetupColumn(ctx,"Route",     reaper.ImGui_TableColumnFlags_WidthFixed(),BASIC_ROUTE_W)
      setup_header_row({"Track role","Used","Auto","Track name","Route"})
      for _,r in ipairs(DATA.TRACK_ROLE_ROWS) do setup_route_table_row(r.label,r.enable,r.name,r.auto,r.route) end
      reaper.ImGui_EndTable(ctx)
    end; bpop(s)
    setup_basic_divider(table_w)
    local s2=bpush()
    if reaper.ImGui_BeginTable(ctx,"setup_region",2,reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx,"Region settings",reaper.ImGui_TableColumnFlags_WidthFixed(),BASIC_ROLE_W+BASIC_USED_W+BASIC_AUTO_W)
      reaper.ImGui_TableSetupColumn(ctx,"Value",reaper.ImGui_TableColumnFlags_WidthFixed(),BASIC_VALUE_W)
      setup_header_row({"Region settings","Value"})
      setup_basic_combo_value_row_2col("Region end behaviour after song","REGION_END_BEHAVIOR",DATA.REGION_END_OPTIONS)
      reaper.ImGui_EndTable(ctx)
    end; bpop(s2)
    setup_basic_divider(table_w)
    local BASIC_CUSTOM_W=BASIC_USED_W+BASIC_AUTO_W; local s3=bpush()
    if reaper.ImGui_BeginTable(ctx,"setup_show",3,reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx,"Show Data",reaper.ImGui_TableColumnFlags_WidthFixed(),BASIC_ROLE_W)
      reaper.ImGui_TableSetupColumn(ctx,"Custom",   reaper.ImGui_TableColumnFlags_WidthFixed(),BASIC_CUSTOM_W)
      reaper.ImGui_TableSetupColumn(ctx,"Value",    reaper.ImGui_TableColumnFlags_WidthFixed(),BASIC_VALUE_W)
      setup_header_row({"Show Data","Custom","Value"})
      setup_basic_text_row_wide("Band name","SHOW_BAND_NAME")
      setup_basic_custom_row_wide("Venue","SHOW_VENUE","SHOW_VENUE_CUSTOM","tour",BASIC_CUSTOM_W)
      setup_basic_custom_row_wide("Date","SHOW_DATE","SHOW_DATE_CUSTOM",os.date("%Y"),BASIC_CUSTOM_W)
      setup_basic_custom_row_wide("Show version","SHOW_VERSION","SHOW_VERSION_CUSTOM","1.0",BASIC_CUSTOM_W)
      reaper.ImGui_EndTable(ctx)
    end; bpop(s3)
  elseif setup_page=="CREATE" then
    local s=bpush()
    if reaper.ImGui_BeginTable(ctx,"setup_create_defaults",3,reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx,"Create Song Defaults",reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.CREATE_LABEL_W)
      reaper.ImGui_TableSetupColumn(ctx,"",reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.CREATE_MID_W)
      reaper.ImGui_TableSetupColumn(ctx,"Value",reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.CREATE_VALUE_W)
      setup_header_row({"Create Song Defaults","","Value"})
      setup_table_row("First song start after project start [min]","FIRST_START_MIN",nil,120)
      setup_table_row("Default gap between songs [min]","SONG_GAP_MIN",nil,120)
      setup_table_row("Default song length [min]","SONG_LEN_MIN",nil,120)
      setup_table_row("Default BPM for new songs","DEFAULT_BPM",nil,120)
      setup_table_row("Default click / time signature","DEFAULT_CLICK",nil,120)
      setup_table_row("First song timecode value","FIRST_TIMECODE",nil,120)
      setup_table_row("Timecode step per song","TIMECODE_STEP",nil,120)
      setup_table_row("Default FPS","DEFAULT_FPS",nil,120)
      reaper.ImGui_EndTable(ctx)
    end; bpop(s)
    setup_basic_divider(table_w); local s2=bpush()
    if reaper.ImGui_BeginTable(ctx,"setup_import_defaults",3,reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx,"Import Defaults",reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.CREATE_LABEL_W)
      reaper.ImGui_TableSetupColumn(ctx,"",reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.CREATE_MID_W)
      reaper.ImGui_TableSetupColumn(ctx,"Value",reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.CREATE_VALUE_W)
      setup_header_row({"Import Defaults","","Value"})
      setup_combo_row("Stereo split mode","CREATE_SPLIT_MODE",DATA.SPLIT_MODE_OPTIONS,120)
      setup_checkbox_row("Rename song from file name","CREATE_RENAME_FROM_FILENAME")
      setup_checkbox_row("Lock imported items","CREATE_IMPORT_LOCK_ITEMS")
      setup_checkbox_row("Auto route imported tracks","CREATE_AUTO_ROUTE")
      reaper.ImGui_EndTable(ctx)
    end; bpop(s2)
  elseif setup_page=="EXPORT" then
    local s=bpush()
    if reaper.ImGui_BeginTable(ctx,"setup_export_global",3,reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx,"Global Export",reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.EXPORT_LABEL_W)
      reaper.ImGui_TableSetupColumn(ctx,"",reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.EXPORT_MID_W)
      reaper.ImGui_TableSetupColumn(ctx,"Value",reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.EXPORT_VALUE_W)
      setup_header_row({"Global Export","","Value"})
      setup_browse_only_row("Default output folder","EXPORT_OUTPUT_FOLDER")
      setup_combo_row("Default file format","EXPORT_FILE_FORMAT",DATA.EXPORT_FORMAT_OPTIONS,120)
      setup_combo_row("Default theme","EXPORT_THEME",DATA.EXPORT_THEME_OPTIONS,120)
      reaper.ImGui_EndTable(ctx)
    end; bpop(s)
    setup_basic_divider(table_w); local s2=bpush()
    if reaper.ImGui_BeginTable(ctx,"setup_export_columns",3,reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx,"Marker group",reaper.ImGui_TableColumnFlags_WidthFixed(),210)
      reaper.ImGui_TableSetupColumn(ctx,"Tracklist",   reaper.ImGui_TableColumnFlags_WidthFixed(),86)
      reaper.ImGui_TableSetupColumn(ctx,"Markerlist",  reaper.ImGui_TableColumnFlags_WidthFixed(),92)
      setup_header_row({"Marker group","Tracklist","Markerlist"})
      for _,g in ipairs(DATA.MARKER_GROUPS) do setup_export_include_row(g.name,"EXPORT_INCLUDE_"..g.key,"MARKER_EXPORT_INCLUDE_"..g.key) end
      reaper.ImGui_EndTable(ctx)
    end; bpop(s2)
  elseif setup_page=="CUSTOMIZE" then
    local s=bpush()
    if reaper.ImGui_BeginTable(ctx,"setup_custom_interface",3,reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx,"Interface",reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.CUSTOM_LABEL_W)
      reaper.ImGui_TableSetupColumn(ctx,"",         reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.CUSTOM_MID_W)
      reaper.ImGui_TableSetupColumn(ctx,"Value",    reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.CUSTOM_VALUE_W)
      setup_header_row({"Interface","","Value"})
      setup_combo_row(T("cust_language"),  "UI_LANGUAGE",    DATA.LANGUAGE_OPTIONS,  150)
      setup_combo_row(T("cust_brightness"), "UI_BRIGHTNESS",  DATA.BRIGHTNESS_OPTIONS,150)
      setup_combo_row(T("cust_palette"),    "UI_PALETTE_PACK",DATA.PALETTE_OPTIONS,   150)
      setup_combo_row(T("cust_nav_mode"),   "HOME_NAV_MODE",  {"SONG","MARKER"},       150)
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,T("cust_palette_prev"))
      reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,"")
      reaper.ImGui_TableSetColumnIndex(ctx,2); render_palette_preview_row(setup_draft["UI_PALETTE_PACK"])
      reaper.ImGui_EndTable(ctx)
    end; bpop(s)
    setup_basic_divider(table_w); local s2=bpush()
    if reaper.ImGui_BeginTable(ctx,"setup_custom_markers",5,reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx,"No.",        reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.CUSTOM_MARKER_NO_W)
      reaper.ImGui_TableSetupColumn(ctx,"Enabled",    reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.CUSTOM_MARKER_ENABLE_W)
      reaper.ImGui_TableSetupColumn(ctx,"Marker type",reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.CUSTOM_MARKER_TYPE_W)
      reaper.ImGui_TableSetupColumn(ctx,"Color",      reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.CUSTOM_MARKER_COLOR_W)
      reaper.ImGui_TableSetupColumn(ctx,"Hotkey",     reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.CUSTOM_MARKER_HOTKEY_W)
      setup_header_row({"No.","Enabled","Marker type","Color","Hotkey"})
      for _,g in ipairs(DATA.MARKER_GROUPS) do setup_marker_config_row(g.id,g.name,g.key) end
      reaper.ImGui_EndTable(ctx)
    end; bpop(s2)
  elseif setup_page=="ADVANCED" then
    local s=bpush()
    if reaper.ImGui_BeginTable(ctx,"setup_advanced",3,reaper.ImGui_TableFlags_SizingFixedFit()) then
      reaper.ImGui_TableSetupColumn(ctx,"Advanced Execution Rules",reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.ADV_LABEL_W)
      reaper.ImGui_TableSetupColumn(ctx,"",reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.ADV_GAP_W)
      reaper.ImGui_TableSetupColumn(ctx,"Current",reaper.ImGui_TableColumnFlags_WidthFixed(),UI_STYLE.SETUP.ADV_CURRENT_W)
      setup_header_row({"Advanced Execution Rules","","Current"})
      setup_execution_combo_row("Project/track/item timebase","ADV_TIMEBASE_SAFETY")
      setup_execution_combo_row("Show-control master send OFF","ADV_MASTER_SEND_SAFETY")
      setup_execution_combo_row("MIDI output force","ADV_MIDI_OUTPUT_FORCE")
      setup_execution_combo_row("TC output force","ADV_TC_OUTPUT_FORCE")
      setup_execution_combo_row("Marker display safety","ADV_MARKER_DISPLAY_SAFETY")
      setup_execution_combo_row("Lock/snap safety","ADV_LOCK_SAFETY")
      reaper.ImGui_EndTable(ctx)
    end; bpop(s)
    if reaper.ImGui_Button(ctx,T("btn_health_check").."##advanced",150,0) then run_health_check_report() end
    reaper.ImGui_SameLine(ctx)
    if reaper.ImGui_Button(ctx,T("btn_setup_audit").."##advanced",150,0) then run_setup_audit_report() end
    reaper.ImGui_Dummy(ctx,0,5)
    reaper.ImGui_Text(ctx,"ShowEngine v"..VERSION.plugin)
    reaper.ImGui_Text(ctx,"AddMarker v"..VERSION.marker.." | NoteMatrix(JSFX) v"..VERSION.jsfx)
    reaper.ImGui_Text(ctx,"Remote v"..VERSION.remote.." [placeholder] | Backup [placeholder]")
  end

  if setup_message~="" then reaper.ImGui_Dummy(ctx,0,6); reaper.ImGui_Text(ctx,setup_message) end
  render_health_check_popup(); render_setup_audit_popup()
  reaper.ImGui_Separator(ctx); setup_tabs_row(); reaper.ImGui_Separator(ctx)
  local btn_w=math.floor((ROW_W_TOTAL-(SPACING*2))/3)
  push_button_color(C_GREEN)
  if reaper.ImGui_Button(ctx,T("setup_save"),btn_w,CTRL_H) then CONFIG_CORE.apply_setup_draft(true) end
  pop_button_color(); reaper.ImGui_SameLine(ctx)
  push_button_color(C_YELL)
  if reaper.ImGui_Button(ctx,T("setup_apply"),btn_w,CTRL_H) then CONFIG_CORE.apply_setup_draft(false) end
  pop_button_color(); reaper.ImGui_SameLine(ctx)
  push_button_color(C_RED)
  if reaper.ImGui_Button(ctx,T("setup_cancel"),btn_w,CTRL_H) then CONFIG_CORE.cancel_setup_draft() end
  pop_button_color()
end

-- ---- Main Tabs ----
function draw_main_tabs()
  reaper.ImGui_Separator(ctx)
  local tab_w=math.floor((ROW_W_TOTAL-(SPACING*2))/3)
  local function tab_button(label,key)
    push_button_color(main_tab==key and C_CYAN or C_BLUE)
    if reaper.ImGui_Button(ctx,label,tab_w,26) then main_tab=key end
    pop_button_color()
  end
  tab_button(T("tab_songs"),"HOME"); reaper.ImGui_SameLine(ctx)
  tab_button(T("tab_matrix"),"NOTE_MATRIX"); reaper.ImGui_SameLine(ctx)
  tab_button(T("tab_markers"),"MARKERS")
end

-- ---- Note Matrix Page ----
function render_note_matrix_page()
  reaper.ImGui_Text(ctx,T("tab_matrix")); reaper.ImGui_Separator(ctx)
  -- Future: scan/apply table of JSFX instances per track role
  -- Columns: Name / Ch / Note / FX / Status (OK/CHANGED/MISSING)
  -- Requires: FixedNoteMapper.jsfx / FixedNoteMapper_withChannel.jsfx
  reaper.ImGui_Text(ctx,T("matrix_placeholder"))
  reaper.ImGui_Text(ctx,"JSFX: FixedNoteMapper v"..VERSION.jsfx)
end

-- ---- Markers Page ----
function render_markers_page()
  reaper.ImGui_Text(ctx,"MARKER TYPES"); reaper.ImGui_Separator(ctx)
  local active_g=get_marker_group_by_id(active_marker_group_id)
  if marker_filter_mode=="TYPE" then reaper.ImGui_Text(ctx,"Active: "..tostring(active_g.id).." - "..tostring(active_g.name))
  elseif marker_filter_mode=="ALL" then reaper.ImGui_Text(ctx,"Showing: ALL markers")
  elseif marker_filter_mode=="SONG" then reaper.ImGui_Text(ctx,"Showing: SONG "..(tostring(get_current_region_index() or "?")).." markers") end
  if marker_page_message~="" then reaper.ImGui_Text(ctx,marker_page_message); marker_page_message="" end
  reaper.ImGui_Separator(ctx)
  local grp_w=math.floor((ROW_W_TOTAL-(SPACING*(#MARKER_GROUPS-1)))/#MARKER_GROUPS)
  for i,g in ipairs(MARKER_GROUPS) do
    push_button_color(active_marker_group_id==g.id and col(g.r,g.g,g.b,255) or C_GREY)
    if reaper.ImGui_Button(ctx,tostring(g.id).."##mg_"..g.key,grp_w,24) then set_active_marker_group(g.id) end
    pop_button_color()
    if i<#MARKER_GROUPS then reaper.ImGui_SameLine(ctx) end
  end
  reaper.ImGui_Text(ctx,active_g.name); reaper.ImGui_Separator(ctx)
  local filt_w=math.floor((ROW_W_TOTAL-(SPACING*2))/3)
  push_button_color(marker_filter_mode=="TYPE" and C_CYAN or C_BLUE)
  if reaper.ImGui_Button(ctx,"TYPE##filt_type",filt_w,24) then set_marker_filter_mode("TYPE") end
  pop_button_color(); reaper.ImGui_SameLine(ctx)
  push_button_color(marker_filter_mode=="ALL" and C_CYAN or C_BLUE)
  if reaper.ImGui_Button(ctx,T("btn_all_markers").."##filt_all",filt_w,24) then set_marker_filter_mode("ALL") end
  pop_button_color(); reaper.ImGui_SameLine(ctx)
  push_button_color(marker_filter_mode=="SONG" and C_CYAN or C_BLUE)
  if reaper.ImGui_Button(ctx,T("btn_song_markers").."##filt_song",filt_w,24) then set_marker_filter_mode("SONG") end
  pop_button_color()
  reaper.ImGui_Separator(ctx)
  local qtr_w=math.floor((ROW_W_TOTAL-(SPACING*3))/4)
  local half_w=math.floor((ROW_W_TOTAL-SPACING)/2)
  ctrl_button(T("btn_prev"),C_BLUE,qtr_w,CTRL_H,function() goto_marker_of_active_group(-1) end,"PREV MARKER")
  reaper.ImGui_SameLine(ctx)
  ctrl_button(T("btn_next"),C_BLUE,qtr_w,CTRL_H,function() goto_marker_of_active_group(1)  end,"NEXT MARKER")
  reaper.ImGui_SameLine(ctx)
  push_button_color(C_GREY); reaper.ImGui_Button(ctx,T("btn_export_markers").." (soon)##marker_export",half_w,CTRL_H); pop_button_color()
end

-- ---- Window Header ----
function draw_window_header()
  local full_w=ROW_W_TOTAL
  reaper.ImGui_Text(ctx,T("app_name"))
  local btn=24; local x_w=btn; local gear_w=btn; local dry_w=btn; local right_pad=2
  reaper.ImGui_SameLine(ctx,full_w-dry_w-gear_w-x_w-(SPACING*2)-right_pad)
  push_button_color(dry_run_enabled and C_YELL or C_BLUE)
  if reaper.ImGui_Button(ctx,"⚠##dry_run",dry_w,btn) then dry_run_enabled=not dry_run_enabled end
  pop_button_color(); reaper.ImGui_SameLine(ctx)
  push_button_color(setup_open and C_CYAN or C_BLUE)
  if reaper.ImGui_Button(ctx,"⚙",gear_w,btn) then
    local wx,wy=reaper.ImGui_GetWindowPos(ctx); local ww,wh=reaper.ImGui_GetWindowSize(ctx)
    setup_anchor_right=wx+ww; setup_anchor_y=wy; setup_open=not setup_open; setup_just_toggled=true
    if setup_open then
      reset_setup_draft(); setup_message=""
      if     main_tab=="HOME"        then setup_page="CREATE"
      elseif main_tab=="MARKERS"     then setup_page="EXPORT"
      elseif main_tab=="NOTE_MATRIX" then setup_page="BASIC" end
    end
  end
  pop_button_color(); reaper.ImGui_SameLine(ctx)
  push_button_color(C_RED)
  local x_pressed=reaper.ImGui_Button(ctx,"X",x_w,btn)
  pop_button_color(); reaper.ImGui_Separator(ctx); return x_pressed
end

-- ---- Home (Songs) Page ----
function render_home_page()
  local active_idx=get_current_region_index(); local indices=collect_existing_song_indices()
  local grid_col=0
  for _,idx in ipairs(indices) do
    local label=wrap_song_label(get_name_for_index(idx))
    local is_active=(active_idx~=nil and active_idx==idx)
    local is_del=delete_mode and delete_sel[idx]; local is_reo=reorder_mode and reorder_sel[idx]
    local is_passive=is_song_passive(idx)
    if     is_del     then push_button_color(C_SEL_DELETE)
    elseif is_reo     then push_button_color(C_SEL_REORDER)
    elseif is_passive then push_button_color(C_GREY)
    else                   push_button_color(is_active and C_CYAN or C_BLUE) end
    if reaper.ImGui_Button(ctx,string.format("%s##song_%d",label,idx),BTN_W,BTN_H) then
      if delete_mode then delete_order=toggle_pick(delete_sel,delete_order,idx)
      elseif reorder_mode then
        local now=reaper.time_precise and reaper.time_precise() or os.clock()
        local dbl=(last_reorder_click_idx==idx and (now-(last_reorder_click_time or 0))<0.35)
        last_reorder_click_idx=idx; last_reorder_click_time=now
        if dbl then toggle_passive_song(idx)
        elseif not is_song_passive(idx) then reorder_order=toggle_pick(reorder_sel,reorder_order,idx) end
      else goto_index(idx) end
    end
    pop_button_color(); grid_col=grid_col+1
    if grid_col%COLS~=0 then reaper.ImGui_SameLine(ctx) end
  end
  reaper.ImGui_Separator(ctx)
  if delete_mode or reorder_mode then reaper.ImGui_BeginDisabled(ctx) end
  local tr_tc_midi=find_track_by_role("TC_MIDI"); local tr_tc_smpte=find_track_by_role("TC_SMPTE")
  if not tr_tc_midi then reaper.ImGui_BeginDisabled(ctx) end
  ctrl_button(T("btn_tc_midi"),(tc_mode==0) and C_CYAN or C_BLUE,ROW1_BTN_W,CTRL_H,function() set_tc_mode(0) end,"TC MIDI")
  if not tr_tc_midi then reaper.ImGui_EndDisabled(ctx) end; reaper.ImGui_SameLine(ctx)
  if not tr_tc_smpte then reaper.ImGui_BeginDisabled(ctx) end
  ctrl_button(T("btn_tc_smpte"),(tc_mode==1) and C_CYAN or C_BLUE,ROW1_BTN_W,CTRL_H,function() set_tc_mode(1) end,"TC SMPTE")
  if not tr_tc_smpte then reaper.ImGui_EndDisabled(ctx) end; reaper.ImGui_SameLine(ctx)
  if not (tr_tc_midi and tr_tc_smpte) then reaper.ImGui_BeginDisabled(ctx) end
  ctrl_button(T("btn_tc_both"),(tc_mode==2) and C_CYAN or C_BLUE,ROW1_BTN_W,CTRL_H,function() set_tc_mode(2) end,"TC BOTH")
  if not (tr_tc_midi and tr_tc_smpte) then reaper.ImGui_EndDisabled(ctx) end; reaper.ImGui_SameLine(ctx)
  local tr_click=find_track_by_role("CLICK"); local click_on=tr_click and (get_mute(tr_click)==0)
  if not tr_click then reaper.ImGui_BeginDisabled(ctx) end
  ctrl_button(T("btn_click_track").."##click_track",click_on and C_CYAN or C_BLUE,ROW1_BTN_W,CTRL_H,toggle_click,"CLICK")
  if not tr_click then reaper.ImGui_EndDisabled(ctx) end; reaper.ImGui_SameLine(ctx)
  local tr_mc=find_track_by_role("MIDI_CTRL"); local mc_on=tr_mc and (get_mute(tr_mc)==0)
  if not tr_mc then reaper.ImGui_BeginDisabled(ctx) end
  ctrl_button(T("btn_msc_track").."##msc_track",mc_on and C_CYAN or C_BLUE,ROW1_BTN_W,CTRL_H,toggle_midi_control,"MSC CTRL")
  if not tr_mc then reaper.ImGui_EndDisabled(ctx) end
  reaper.ImGui_Separator(ctx)
  if delete_mode or reorder_mode then reaper.ImGui_EndDisabled(ctx) end
  local modes_active=delete_mode or reorder_mode
  if modes_active then reaper.ImGui_BeginDisabled(ctx) end
  ctrl_button(T("btn_create_song"),C_BLUE,BTN_W,CTRL_H,song_builder_dialog,"CREATE SONG"); reaper.ImGui_SameLine(ctx)
  ctrl_button(T("btn_edit_song"),  C_BLUE,BTN_W,CTRL_H,open_edit_song_dialog,"EDIT SONG")
  if modes_active then reaper.ImGui_EndDisabled(ctx) end; reaper.ImGui_SameLine(ctx)
  if delete_mode then reaper.ImGui_BeginDisabled(ctx) end
  local reorder_label=reorder_mode and string.format("REORDER\nSELECTED %d/%d",#reorder_order,#get_active_logical_song_order()) or T("btn_reorder_setlist")
  ctrl_button(reorder_label,reorder_mode and C_SEL_REORDER or C_BLUE,BTN_W,CTRL_H,function()
    reorder_mode=not reorder_mode; reaper.SetExtState("HORPI_SHOWENGINE","REORDER_MODE",reorder_mode and "1" or "0",true)
    if reorder_mode then delete_mode=false; reaper.SetExtState("HORPI_SHOWENGINE","DELETE_MODE","0",true); clear_delete(); clear_reorder()
    else apply_reorder_if_ready(); clear_reorder() end
  end,"REORDER SETLIST")
  if delete_mode then reaper.ImGui_EndDisabled(ctx) end; reaper.ImGui_SameLine(ctx)
  if reorder_mode then reaper.ImGui_BeginDisabled(ctx) end
  local del_count=0; for _,_ in pairs(delete_sel) do del_count=del_count+1 end
  local delete_label=delete_mode and string.format("DELETE\nSELECTED %d",del_count) or T("btn_delete_songs")
  ctrl_button(delete_label,delete_mode and C_SEL_DELETE or C_BLUE,BTN_W,CTRL_H,function()
    delete_mode=not delete_mode; reaper.SetExtState("HORPI_SHOWENGINE","DELETE_MODE",delete_mode and "1" or "0",true)
    if delete_mode then reorder_mode=false; reaper.SetExtState("HORPI_SHOWENGINE","REORDER_MODE","0",true); clear_reorder(); clear_delete()
    else delete_selected_songs(); reorder_mode=false; reorder_order={}; reorder_sel={}; clear_delete() end
  end,"DELETE SONG(S)")
  if reorder_mode then reaper.ImGui_EndDisabled(ctx) end
  local half_w=math.floor((ROW_W_TOTAL-SPACING)/2); local qtr_w=math.floor((ROW_W_TOTAL-(SPACING*3))/4)
  if modes_active then reaper.ImGui_BeginDisabled(ctx) end
  ctrl_button(T("btn_add_marker"),C_BLUE,half_w,CTRL_H,add_cue_marker_region_numbered,"ADD MARKER"); reaper.ImGui_SameLine(ctx)
  local nav_mode = CONFIG.HOME_NAV_MODE or "SONG"
  if nav_mode == "SONG" then
    ctrl_button(T("btn_prev"),C_BLUE,qtr_w,CTRL_H,prev_region,"PREV SONG"); reaper.ImGui_SameLine(ctx)
    ctrl_button(T("btn_next"),C_BLUE,qtr_w,CTRL_H,next_region,"NEXT SONG")
  else
    ctrl_button(T("btn_prev"),C_BLUE,qtr_w,CTRL_H,function() goto_marker_of_active_group(-1) end,"PREV MARKER"); reaper.ImGui_SameLine(ctx)
    ctrl_button(T("btn_next"),C_BLUE,qtr_w,CTRL_H,function() goto_marker_of_active_group(1)  end,"NEXT MARKER")
  end
  if modes_active then reaper.ImGui_EndDisabled(ctx) end
  draw_main_tabs(); render_new_song_modal(); render_edit_song_modal()
end


-- =============================================================================
-- [23] STARTUP & MAIN LOOP
-- =============================================================================

function run_startup_once() ensure_runtime_project_setup() end

function loop()
  if SETUP_CORE and SETUP_CORE.check_region_end_behavior then SETUP_CORE.check_region_end_behavior() end
  local visible,open=reaper.ImGui_Begin(ctx,'##HORPI_SHOWENGINE',true,FLAGS)
  if open==nil then open=true end
  if visible then
    local want_close=draw_window_header()
    reaper.ImGui_PushStyleVar(ctx,reaper.ImGui_StyleVar_ItemSpacing(),SPACING,SPACING)
    if setup_open then render_setup_overlay()
    else
      if     main_tab=="NOTE_MATRIX" then render_note_matrix_page(); draw_main_tabs()
      elseif main_tab=="MARKERS"     then render_markers_page();     draw_main_tabs()
      else                                render_home_page() end
    end
    reaper.ImGui_PopStyleVar(ctx); reaper.ImGui_End(ctx)
    if want_close then open=false end
  end
  if open then reaper.defer(loop)
  else if reaper.ImGui_DestroyContext then reaper.ImGui_DestroyContext(ctx) end end
end

run_startup_once()
reaper.defer(loop)
