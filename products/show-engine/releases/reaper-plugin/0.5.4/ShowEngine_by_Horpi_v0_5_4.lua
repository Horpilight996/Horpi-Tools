-- @description ShowEngine by Horpi [ReaImGui]
-- @version 0.5.4
-- @author Horpi

-- =============================================================================
-- ShowEngine by Horpi  |  v0.5.4  |  REAPER Lua / ReaImGui
-- =============================================================================
-- v0.5.4: Compact dialogs, transport, clock automation, draft setlist editing,
--         song versions, role presets, Live/Clean and region-scoped marker navigation.
-- v0.5.3: Home polish, equal 2x4 mute grid, themed show/song information.
--         Clock toggle, explicit region length, media imports and song notes.
-- v0.5.2: Fix Create Song metadata error; preserve existing setlist order.
--         Always close Create Song undo/UI-refresh scope on errors.
-- v0.5.0: Full structural rewrite. Clean 28-section architecture.
--         All dropdowns = ImGui_Combo. T() on all UI text (EN/DE/HU).
--         Style/language/palette centralized and active.
--         Placeholders: Ghost Mode, Status, TC Clock, Version System,
--         Edit Setlist Mode, Ruler Lanes, BPM Detect, Export Engine,
--         CueCollab Export, Note Matrix, Remote, Backup.
-- =============================================================================


-- =============================================================================
-- [01] DEPENDENCY CHECK
-- =============================================================================

if not reaper.ImGui_CreateContext then
  reaper.ShowMessageBox(
    "ReaImGui is not installed.\nInstall via ReaPack: 'ReaImGui'.",
    "ShowEngine - Missing dependency", 0)
  return
end

local HAS_SWS = reaper.JS_Dialog_BrowseForFolder ~= nil


-- =============================================================================
-- [02] VERSION
-- =============================================================================

VERSION = {
  plugin    = "0.5.4",
  marker    = "1.0.0",
  jsfx      = "1.0.0",
  matrix    = "0.0.0",
  remote    = "0.0.0",
  cuecollab = "0.0.0",
  backup    = "0.0.0",
}

APP = { NAME = "ShowEngine by Horpi", ENGINE_VERSION = "v0.5.3" }


-- =============================================================================
-- [03] CONSTANTS & DATA DEFINITIONS
-- =============================================================================

DATA = {

  SETUP_TABS = {
    { key="BASIC",     label_key="stab_basic"     },
    { key="CREATE",    label_key="stab_create"    },
    { key="EXPORT",    label_key="stab_export"    },
    { key="CUSTOMIZE", label_key="stab_customize" },
    { key="ADVANCED",  label_key="stab_advanced"  },
  },

  -- Order: HD, SMPTE, MIDI TC, Drum, Click, Show Control, Visual
  TRACK_ROLE_ROWS = {
    {key="SONG", label_key="role_song",enable="ENABLE_SONG",name="TRACK_SONG",auto="",route="ROUTE_SONG"},
    {key="LIVE", label_key="role_live",enable="ENABLE_LIVE",name="TRACK_LIVE",auto="",route="ROUTE_LIVE"},
    {key="HD_AUDIO",  label_key="role_hd",     enable="ENABLE_HD_AUDIO",  name="TRACK_HD_AUDIO",  auto="",                     route="ROUTE_HD_AUDIO"},
    {key="TC_SMPTE",  label_key="role_smpte",  enable="ENABLE_TC_SMPTE",  name="TRACK_TC_SMPTE",  auto="AUTO_CREATE_TC_SMPTE", route="ROUTE_TC_SMPTE"},
    {key="TC_MIDI",   label_key="role_tcmidi", enable="ENABLE_TC_MIDI",   name="TRACK_TC_MIDI",   auto="AUTO_CREATE_TC_MIDI",  route="ROUTE_TC_MIDI"},
    {key="DRUM_STEM", label_key="role_drum",   enable="ENABLE_DRUM_STEM", name="TRACK_DRUM_STEM", auto="",                     route="ROUTE_DRUM_STEM"},
    {key="CLICK",     label_key="role_click",  enable="ENABLE_CLICK",     name="TRACK_CLICK",     auto="AUTO_CREATE_CLICK",    route="ROUTE_CLICK"},
    {key="MIDI_CTRL", label_key="role_msc",    enable="ENABLE_MIDI_CTRL", name="TRACK_MIDI_CTRL", auto="",                     route="ROUTE_MIDI_CTRL"},
    {key="VISUAL",    label_key="role_visual", enable="ENABLE_VISUAL",    name="TRACK_VISUAL",    auto="",                     route="ROUTE_VISUAL"},
  },

  TRACK_ROLE_STATUS = {
    {label="HD",       name="TRACK_HD_AUDIO",  enable="ENABLE_HD_AUDIO"},
    {label="SMPTE TC", name="TRACK_TC_SMPTE",  enable="ENABLE_TC_SMPTE",  master_off=true},
    {label="MIDI TC",  name="TRACK_TC_MIDI",   enable="ENABLE_TC_MIDI",   master_off=true},
    {label="Drum",     name="TRACK_DRUM_STEM", enable="ENABLE_DRUM_STEM"},
    {label="Click",    name="TRACK_CLICK",     enable="ENABLE_CLICK"},
    {label="MSC",      name="TRACK_MIDI_CTRL", enable="ENABLE_MIDI_CTRL", master_off=true},
    {label="Visual",   name="TRACK_VISUAL",    enable="ENABLE_VISUAL",    master_off=true},
  },

  MARKER_GROUPS = {
    {id=1, key="DIRECTOR", name_key="mg_director", r=210, g=210, b=210},
    {id=2, key="LIGHT",    name_key="mg_light",    r= 80, g=170, b=255},
    {id=3, key="FOLLOW",   name_key="mg_follow",   r=180, g=220, b=255},
    {id=4, key="SFX",      name_key="mg_sfx",      r=255, g=140, b= 70},
    {id=5, key="LASER",    name_key="mg_laser",    r= 80, g=255, b=120},
    {id=6, key="VISUAL",   name_key="mg_visual",   r=255, g=110, b=190},
    {id=7, key="MOTION",   name_key="mg_motion",   r=200, g=120, b=255},
    {id=8, key="SOUND",    name_key="mg_sound",    r=255, g=230, b= 80},
    {id=9, key="CUSTOM",   name_key="mg_custom",   r=  0, g=  0, b=  0},
  },

  IMPORT_ROLES = {"SONG","HD_AUDIO","LIVE","DRUM_STEM","TC_SMPTE","CLICK","VISUAL"},
  IMPORT_LABELS = {"SONG","HD","LIVE","STEM","TC","CLICK","VISUAL"},
  LENGTH_OPTIONS = {"5","10","15","30","60","90"},
  BPM_OPTIONS = {"30","60","90","100","120","200"},
  BASIS_OPTIONS = {"1/2","1/2*","1/4","1/4*","1/8","1/8*","1/16","1/16*"},
  ROUTE_OPTIONS        = {"MASTER 1/2","OUT 1/2","OUT 3/4","OUT 5/6","OUT 7/8","MIDI OUT","MIDI OUT 2","None"},
  LANGUAGE_OPTIONS     = {"English","Deutsch","Magyar"},
  BRIGHTNESS_OPTIONS   = {"Dark","Light"},
  PALETTE_OPTIONS      = {"Horpi","Classic Console","GrandMA2","GrandMA3","ChamSys","Military","Candy","Forest","Wood","VIP Black","VIP White","Aqua"},
  REGION_END_OPTIONS   = {"STAY","BACK_TO_START","NEXT_SONG"},
  SPLIT_MODE_OPTIONS   = {"KEEP_STEREO","LEFT_HD_RIGHT_TC","LEFT_TC_RIGHT_HD"},
  FPS_OPTIONS          = {"23.976","24","25","29.97 DF","29.97 ND","30"},
  CLICK_OPTIONS        = {"1/1","1/2","1/4","2/4","4/4","2/8","4/8","8/8","Custom [a/b]"},
  EXPORT_FORMAT_OPTIONS= {"HTML","CSV","XML","HTML+CSV"},
  EXPORT_THEME_OPTIONS = {"BW","COLOR"},
  ADVANCED_RULE_OPTIONS= {"OFF","PLUGIN_START","EVERY_FUNCTION","START_AND_EVERY_FUNCTION"},
  CUECOLLAB_CUE_MODES  = {"timecode","block_start","manual","feedback","info"},
  CUECOLLAB_CALL_MODES = {"action","standby","warning","info"},

  MARKER_COLOR_PRESETS = {
    {"White",255,255,255},{"Red",255,0,0},{"Orange",255,120,0},{"Yellow",255,230,0},
    {"Lime",160,255,0},{"Green",0,220,80},{"Turq",0,220,170},{"Cyan",0,210,255},
    {"LtBlue",110,190,255},{"Blue",40,90,255},{"Purple",150,80,255},{"Magenta",220,0,255},
    {"Pink",255,90,190},{"CTO",255,170,90},{"CTB",150,210,255},{"Black",0,0,0},
  },

  PALETTES = {
    ["Horpi"]          ={{  8, 18, 42},{16, 50, 94},{38,105,180},{ 80,170,255}},
    ["Classic Console"]={{ 32, 34, 36},{70, 74, 78},{116,122,128},{185,190,196}},
    ["GrandMA2"]       ={{  3,  3,  3},{28, 18, 10},{255,110, 15},{255,175, 60}},
    ["GrandMA3"]       ={{  8,  8, 10},{34, 34, 38},{198,198,204},{246,246,248}},
    ["ChamSys"]        ={{  6, 16, 36},{20, 60,110},{120,150,180},{205,220,235}},
    ["Military"]       ={{ 27, 34, 22},{62, 73, 46},{132,117, 75},{210,190,145}},
    ["Candy"]          ={{ 60, 20, 80},{ 0,210,255},{255, 80,210},{255,240, 60}},
    ["Forest"]         ={{ 18, 34, 24},{42, 82, 55},{104,150, 94},{190,220,170}},
    ["Wood"]           ={{ 28, 14,  8},{88, 42, 22},{180, 92, 45},{255,190,120}},
    ["VIP Black"]      ={{  2,  2,  3},{18, 18, 20},{170,125, 35},{245,205, 90}},
    ["VIP White"]      ={{235,238,242},{248,248,248},{190,220,255},{ 90,170,255}},
    ["Aqua"]           ={{  5, 28, 42},{ 0,110,150},{  0,210,210},{ 70,255,180}},
  },
}

function data_combo_idx(list, value, default_idx)
  for i, v in ipairs(list or {}) do if v == value then return i - 1 end end
  return default_idx or 0
end


-- =============================================================================
-- [04] CONFIG / DEFAULTS
-- =============================================================================

local CONFIG_SECTION = "HORPI_SHOWENGINE_CONFIG"
local UI_SECTION     = "HORPI_SHOWENGINE_UI"
local UI_GLOBAL_KEYS = { UI_LANGUAGE=true, UI_BRIGHTNESS=true, UI_PALETTE_PACK=true }

local DEFAULT_CONFIG = {
  TRACK_SONG="SONG",TRACK_LIVE="LIVE",ENABLE_SONG="1",ENABLE_LIVE="1",
  ROUTE_SONG="MASTER 1/2",ROUTE_LIVE="MASTER 1/2",
  CLOCK_AUTO="1",GRID_COLUMNS="4",GRID_ROWS="8",DEFAULT_BASIS="1/4",
  CUSTOM_MUTES="",LIVE_MUTES="",CLEAN_PINS="",CLEAN_PINS_SET="0",
  TRACK_HD_AUDIO  = "HD",           TRACK_TC_SMPTE  = "TIMECODE (SMPTE)",
  TRACK_TC_MIDI   = "TIMECODE (MIDI)", TRACK_DRUM_STEM = "DRUM STEM",
  TRACK_CLICK     = "CLICK",        TRACK_MIDI_CTRL = "MIDI CONTROL (MSC)",
  TRACK_SHOW_ROOT = "SHOW CONTROL", TRACK_VISUAL    = "VISUAL",

  ENABLE_HD_AUDIO="1",  ENABLE_TC_SMPTE="1", ENABLE_TC_MIDI="1",
  ENABLE_DRUM_STEM="1", ENABLE_CLICK="1",    ENABLE_MIDI_CTRL="1", ENABLE_VISUAL="1",

  AUTO_CREATE_TC_SMPTE="0", AUTO_CREATE_TC_MIDI="0", AUTO_CREATE_CLICK="0",

  ROUTE_HD_AUDIO="MASTER 1/2", ROUTE_TC_SMPTE="OUT 3/4",  ROUTE_TC_MIDI="MIDI OUT",
  ROUTE_DRUM_STEM="MASTER 1/2",ROUTE_CLICK="MASTER 1/2",  ROUTE_MIDI_CTRL="MIDI OUT",
  ROUTE_VISUAL="None",

  FIRST_START_MIN="5", SONG_GAP_MIN="5",    SONG_LEN_MIN="5",
  DEFAULT_BPM="120",   DEFAULT_CLICK="4/4", FIRST_TIMECODE="01:00:00:00",
  TIMECODE_STEP="00:30:00:00", DEFAULT_FPS="25", REGION_END_BEHAVIOR="STAY",

  SHOW_BAND_NAME="", SHOW_VENUE="", SHOW_DATE="", SHOW_VERSION="1.0",

  CREATE_SPLIT_MODE="KEEP_STEREO", CREATE_RENAME_FROM_FILENAME="1",
  CREATE_IMPORT_LOCK_ITEMS="1",   CREATE_AUTO_ROUTE="1",

  EXPORT_OUTPUT_FOLDER="", EXPORT_FILE_FORMAT="HTML", EXPORT_THEME="BW",

  EXPORT_INCLUDE_DIRECTOR="1", EXPORT_INCLUDE_LIGHT="1",  EXPORT_INCLUDE_FOLLOW="1",
  EXPORT_INCLUDE_SFX="1",      EXPORT_INCLUDE_LASER="1",  EXPORT_INCLUDE_VISUAL="1",
  EXPORT_INCLUDE_MOTION="1",   EXPORT_INCLUDE_SOUND="1",  EXPORT_INCLUDE_CUSTOM="1",
  MARKER_EXPORT_INCLUDE_DIRECTOR="1", MARKER_EXPORT_INCLUDE_LIGHT="1",
  MARKER_EXPORT_INCLUDE_FOLLOW="1",   MARKER_EXPORT_INCLUDE_SFX="1",
  MARKER_EXPORT_INCLUDE_LASER="1",    MARKER_EXPORT_INCLUDE_VISUAL="1",
  MARKER_EXPORT_INCLUDE_MOTION="1",   MARKER_EXPORT_INCLUDE_SOUND="1",
  MARKER_EXPORT_INCLUDE_CUSTOM="1",

  CUECOLLAB_ENABLE="0", CUECOLLAB_EXPORT_FOLDER="",
  CUECOLLAB_CUE_MODE_DIRECTOR="info",     CUECOLLAB_CUE_MODE_LIGHT="timecode",
  CUECOLLAB_CUE_MODE_FOLLOW="timecode",   CUECOLLAB_CUE_MODE_SFX="timecode",
  CUECOLLAB_CUE_MODE_LASER="timecode",    CUECOLLAB_CUE_MODE_VISUAL="timecode",
  CUECOLLAB_CUE_MODE_MOTION="timecode",   CUECOLLAB_CUE_MODE_SOUND="timecode",
  CUECOLLAB_CUE_MODE_CUSTOM="manual",
  CUECOLLAB_LABEL_MODE_DIRECTOR="type_name", CUECOLLAB_LABEL_MODE_LIGHT="marker_name",
  CUECOLLAB_LABEL_MODE_FOLLOW="marker_name", CUECOLLAB_LABEL_MODE_SFX="marker_name",
  CUECOLLAB_LABEL_MODE_LASER="marker_name",  CUECOLLAB_LABEL_MODE_VISUAL="marker_name",
  CUECOLLAB_LABEL_MODE_MOTION="marker_name", CUECOLLAB_LABEL_MODE_SOUND="marker_name",
  CUECOLLAB_LABEL_MODE_CUSTOM="marker_name",
  CUECOLLAB_INCLUDE_DIRECTOR="0", CUECOLLAB_INCLUDE_LIGHT="1",
  CUECOLLAB_INCLUDE_FOLLOW="1",   CUECOLLAB_INCLUDE_SFX="1",
  CUECOLLAB_INCLUDE_LASER="1",    CUECOLLAB_INCLUDE_VISUAL="1",
  CUECOLLAB_INCLUDE_MOTION="1",   CUECOLLAB_INCLUDE_SOUND="1",
  CUECOLLAB_INCLUDE_CUSTOM="0",

  MARKER_SETUP_ENABLE_DIRECTOR="1", MARKER_SETUP_ENABLE_LIGHT="1",
  MARKER_SETUP_ENABLE_FOLLOW="1",   MARKER_SETUP_ENABLE_SFX="1",
  MARKER_SETUP_ENABLE_LASER="1",    MARKER_SETUP_ENABLE_VISUAL="1",
  MARKER_SETUP_ENABLE_MOTION="1",   MARKER_SETUP_ENABLE_SOUND="1",
  MARKER_SETUP_ENABLE_CUSTOM="1",   MARKER_SETUP_NAME_CUSTOM="Custom",
  MARKER_SETUP_COLOR_DIRECTOR="210,210,210", MARKER_SETUP_COLOR_LIGHT="80,170,255",
  MARKER_SETUP_COLOR_FOLLOW="180,220,255",   MARKER_SETUP_COLOR_SFX="255,140,70",
  MARKER_SETUP_COLOR_LASER="80,255,120",     MARKER_SETUP_COLOR_VISUAL="255,110,190",
  MARKER_SETUP_COLOR_MOTION="200,120,255",   MARKER_SETUP_COLOR_SOUND="255,230,80",
  MARKER_SETUP_COLOR_CUSTOM="128,128,128",
  MARKER_SETUP_HOTKEY_DIRECTOR="", MARKER_SETUP_HOTKEY_LIGHT="",
  MARKER_SETUP_HOTKEY_FOLLOW="",   MARKER_SETUP_HOTKEY_SFX="",
  MARKER_SETUP_HOTKEY_LASER="",    MARKER_SETUP_HOTKEY_VISUAL="",
  MARKER_SETUP_HOTKEY_MOTION="",   MARKER_SETUP_HOTKEY_SOUND="",
  MARKER_SETUP_HOTKEY_CUSTOM="",

  SHOW_INACTIVE_SONGS="1",

  ADV_TIMEBASE_SAFETY="EVERY_FUNCTION",   ADV_MASTER_SEND_SAFETY="EVERY_FUNCTION",
  ADV_MIDI_OUTPUT_FORCE="PLUGIN_START",   ADV_TC_OUTPUT_FORCE="PLUGIN_START",
  ADV_MARKER_DISPLAY_SAFETY="PLUGIN_START", ADV_LOCK_SAFETY="OFF",

  AUTO_RUNTIME_SAFETY="1", FORCE_TIMEBASE="1", SHOW_CONTROL_MASTER_OFF="1",
  RULER_LANES_ENABLE="0",
  REMOTE_ENABLE="0", REMOTE_PROTOCOL="OSC", REMOTE_HOST="", REMOTE_PORT="8000",
  BACKUP_ENABLE="0", BACKUP_INTERVAL="15",  BACKUP_FOLDER="",

  UI_LANGUAGE="English", UI_BRIGHTNESS="Dark", UI_PALETTE_PACK="Horpi",
}

local CONFIG = {}

function cfg_get(key, fallback)
  fallback = fallback or DEFAULT_CONFIG[key] or ""
  if UI_GLOBAL_KEYS[key] then
    local val = reaper.GetExtState(UI_SECTION, key)
    if val and val ~= "" then return val end
    return fallback
  end
  if reaper.GetProjExtState then
    local rv, val = reaper.GetProjExtState(0, CONFIG_SECTION, key)
    if rv == 1 and val and val ~= "" then return val end
  end
  return fallback
end

function cfg_set(key, value)
  value = tostring(value or "")
  if UI_GLOBAL_KEYS[key] then
    reaper.SetExtState(UI_SECTION, key, value, true)
    return
  end
  if reaper.SetProjExtState then reaper.SetProjExtState(0, CONFIG_SECTION, key, value) end
end

function cfg_bool(key) return tostring(CONFIG[key] or DEFAULT_CONFIG[key] or "0") == "1" end

function load_config()
  for k, v in pairs(DEFAULT_CONFIG) do CONFIG[k] = cfg_get(k, v) end
end

load_config()


-- =============================================================================
-- [05] STYLE / COLORS / SIZES
-- =============================================================================

local ctx = reaper.ImGui_CreateContext("ShowEngine by Horpi")
local ACT_INSERT_CLICK_SOURCE = 40013
local ACT_INSERT_TIMECODE_GEN = 40208
FLAGS = reaper.ImGui_WindowFlags_AlwaysAutoResize() | reaper.ImGui_WindowFlags_NoTitleBar()

local BTN_W=97; local BTN_H=42; local CTRL_H=42; local SPACING=6; local COLS=4
local SONGS_CAP=40
local ROW_W_TOTAL = (BTN_W*COLS)+(SPACING*(COLS-1))
local BASE_ROW_W=ROW_W_TOTAL; local DIALOG_W=428
local ROW1_BTN_W  = (ROW_W_TOTAL-(SPACING*3))/4
local BTN3_W      = math.floor((ROW_W_TOTAL-(SPACING*2))/3)
local BTN2_W      = math.floor((ROW_W_TOTAL-SPACING)/2)
local HDR_ICON_W  = 26; local HDR_ICON_H = 26

SCOL = {
  ROLE_W=130, USED_W=28, AUTO_W=26, NAME_W=110, ROUTE_W=90,
  CREATE_LABEL=210, CREATE_MID=58, CREATE_VAL=120,
  EXPORT_LABEL=210, EXPORT_MID=58, EXPORT_VAL=120, EXPORT_INC_W=86,
  CUST_LABEL=190,   CUST_MID=34,   CUST_VAL=150,
  MK_NO_W=24, MK_EN_W=40, MK_TYPE_W=130, MK_COL_W=106, MK_HK_W=52,
  ADV_LABEL=188, ADV_GAP=104, ADV_CUR=92,
  CC_TYPE_W=110, CC_LABEL_W=90, CC_CUE_W=90, CC_INC_W=40,
}

function col(r,g,b,a)
  return reaper.ImGui_ColorConvertDouble4ToU32(r/255,g/255,b/255,(a or 255)/255)
end

local PALETTE_UI = {
  ["Horpi"]          ={btn={110,170,220},act={ 70,220,220}},
  ["Classic Console"]={btn={ 72, 76, 82},act={148,153,160}},
  ["GrandMA2"]       ={btn={ 62, 38, 12},act={215, 90,  8}},
  ["GrandMA3"]       ={btn={ 44, 44, 52},act={175,175,185}},
  ["ChamSys"]        ={btn={ 22, 62,108},act={108,142,174}},
  ["Military"]       ={btn={ 52, 62, 38},act={118,105, 65}},
  ["Candy"]          ={btn={105, 40,128},act={  0,185,230}},
  ["Forest"]         ={btn={ 35, 68, 44},act={ 88,132, 78}},
  ["Wood"]           ={btn={ 72, 35, 16},act={155, 75, 35}},
  ["VIP Black"]      ={btn={ 20, 20, 24},act={158,115, 25}},
  ["VIP White"]      ={btn={170,188,212},act={ 72,148,228}},
  ["Aqua"]           ={btn={  0, 90,125},act={  0,185,192}},
}

-- Only C_BLUE and C_CYAN change per palette. All functional colors FIXED.
C_BLUE        = col(110,170,220,255)
C_CYAN        = col( 70,220,220,255)
C_GREEN       = col( 90,230,110,255)
C_YELL        = col(245,225, 90,255)
C_RED         = col(230, 90, 90,255)
C_NEXT        = col(170,220,170,255)
C_GREY        = col(105,105,105,255)
C_SEL_REORDER = col(245,225, 90,255)
C_SEL_DELETE  = col(230, 90, 90,255)
C_TEXT        = col(  0,  0,  0,255)
C_TEXT_LIGHT  = col(235,240,245,255)
C_INACTIVE_SEP= col( 80, 60, 60,255)
C_CLOCK_SYSTEM,C_CLOCK_ACTIVE,C_CLOCK_PASSIVE=C_CYAN,C_GREEN,C_RED
C_INPUT,C_PREVIOUS=C_BLUE,C_YELL

function apply_style()
  local ui = PALETTE_UI[tostring(CONFIG.UI_PALETTE_PACK or "Horpi")] or PALETTE_UI["Horpi"]
  local bf = (CONFIG.UI_BRIGHTNESS=="Light") and 1.5 or 1.0
  local function pc(v) return math.min(255,math.floor(v*bf+0.5)) end
  C_BLUE = col(pc(ui.btn[1]),pc(ui.btn[2]),pc(ui.btn[3]),255)
  C_CYAN = col(pc(ui.act[1]),pc(ui.act[2]),pc(ui.act[3]),255)
  C_CLOCK_SYSTEM,C_CLOCK_ACTIVE,C_CLOCK_PASSIVE=C_CYAN,C_GREEN,C_RED
  C_INPUT=col(pc(ui.btn[1]*0.30),pc(ui.btn[2]*0.30),pc(ui.btn[3]*0.30),255)
  C_PREVIOUS=C_YELL
end


-- =============================================================================
-- [06] LANGUAGE / TEXTS
-- =============================================================================

local LANG_IDX = 1

function apply_language()
  local lang = tostring(CONFIG.UI_LANGUAGE or "English")
  if     lang=="Deutsch" then LANG_IDX=2
  elseif lang=="Magyar"  then LANG_IDX=3
  else                        LANG_IDX=1 end
end

function T(key)
  local t = TEXTS[key]
  if not t then return "["..tostring(key).."]" end
  return t[LANG_IDX] or t[1] or "["..tostring(key).."]"
end

TEXTS = {
  mute_song={"SONG","SONG","SONG"},mute_live={"LIVE","LIVE","LIVE"},
  invalid_bpm={"Invalid BPM / basis","Invalid BPM / basis","Érvénytelen BPM / alapérték"},
  invalid_tc={"Invalid timecode","Invalid timecode","Érvénytelen timecode"},
  song_changed={"Song boundaries changed; reopen Edit Song","Song boundaries changed; reopen Edit Song","Megváltoztak a dalhatárok; nyisd újra az Edit Song ablakot"},
  stop_before_edit={"Stop playback before changing song data.","Stop playback before changing song data.","Daladatok módosítása előtt állítsd le a lejátszást."},
  tc_mode_notice={"New MIDI TC sources: verify the source's MIDI output mode in REAPER.","New MIDI TC sources: verify the source's MIDI output mode in REAPER.","Új MIDI TC-forrásnál ellenőrizd a forrás MIDI kimeneti módját a REAPER-ben."},
  app_name={"ShowEngine","ShowEngine","ShowEngine"},
  role_song={"Official song","Official song","Eredeti dal"},
  role_live={"Live recording","Live recording","Élő felvétel"},
  clock_auto={"Automatic clock","Automatic clock","Automatikus óra"},
  grid_cols={"Grid columns","Grid columns","Rács oszlopai"},
  grid_rows={"Visible grid rows","Visible grid rows","Látható sorok"},
  custom={"Custom","Custom","Egyéni"},
  song_length={"Song length","Song length","Dal hossza"},
  save_custom={"SAVE CUSTOM","SAVE CUSTOM","CUSTOM MENT"},
  live_mode={"LIVE","LIVE","LIVE"},
  clean={"Restore pinned tracks","Restore pinned tracks","Rögzített sávok helyreállítása"},
  snapshot_custom={"Capture Custom mutes","Capture Custom mutes","Custom némítások rögzítése"},
  snapshot_live={"Capture Live mutes","Capture Live mutes","Live némítások rögzítése"},
  snapshot_pins={"Capture pinned tracks","Capture pinned tracks","Rögzített sávok mentése"},
  saved_state={"Saved","Saved","Mentve"},
  not_saved={"Not saved","Not saved","Nincs mentve"},
  edit_cancel={"Esc: cancel all setlist changes","Esc: cancel all setlist changes","Esc: setlist módosítások elvetése"},
  save_setlist={"SAVE","SAVE","MENTÉS"},
  tc_import_tip={"Imported TC: set the matching start time and FPS above. The audio timecode is not decoded.","Imported TC: set the matching start time and FPS above. The audio timecode is not decoded.","Importált TC: fent add meg az egyező kezdőidőt és FPS-t. A hang timekódját nem dekódolja."},
  file_clear={"Right-click: clear selection","Right-click: clear selection","Jobb klikk: fájlválasztás törlése"},
  missing_track={"Enabled, track missing","Enabled, track missing","Bekapcsolva, sáv hiányzik"},
  role_disabled={"Disabled in Setup","Disabled in Setup","Setupban kikapcsolva"},
  role_ready={"Track ready","Track ready","Sáv elérhető"},
  file_invalid={"Missing, empty or unsupported file","Missing, empty or unsupported file","Hiányzó, üres vagy nem támogatott fájl"},
  tc_off_import={"Enable TC generation/import before using a TC file.","Enable TC generation/import before using a TC file.","TC-fájlhoz engedélyezd a TC generálást/importot."},
  new_version={"NEW VERSION","NEW VERSION","ÚJ VERZIÓ"},
  version_name={"Version name","Version name","Verziónév"},
  copy_parts={"Copy from source","Copy from source","Átvétel az eredetiből"},
  version_create={"CREATE VERSION","CREATE VERSION","VERZIÓ LÉTREHOZÁS"},
  default_version={"Default","Default","Alap"},
  markers={"Markers","Markers","Markerek"},
  tempo={"Tempo / meter","Tempo / meter","Tempó / ütemmutató"},
  other_tracks={"Other tracks","Other tracks","Egyéb sávok"},
  busy_edit={"Save or cancel the open editor first.","Save or cancel the open editor first.","Előbb mentsd vagy zárd be a nyitott szerkesztőt."},
  need_live_preset={"Capture Live mutes in Basic Setup first.","Capture Live mutes in Basic Setup first.","Előbb rögzíts Live némításokat az Alap setupban."},
  invalid_preset={"SONG and LIVE cannot both be unmuted.","SONG and LIVE cannot both be unmuted.","SONG és LIVE egyszerre nem szólhat."},
  unsupported_copy={"A selected item crosses the song boundary. Trim it before copying a version.","A selected item crosses the song boundary. Trim it before copying a version.","Egy kiválasztott elem átnyúlik a dalhatáron. Verziómásolás előtt igazítsd a határhoz."},
  setup_title={"Setup","Setup","Beállítások"},
  basis={"BPM basis","BPM basis","BPM alapérték"},
  go={"GO","GO","GO"},
  stop={"STOP","STOP","STOP"},
  midi={"MIDI","MIDI","MIDI"},
  fps={"FPS","FPS","FPS"},
  pin_setup={"Clean / pinned tracks","Clean / pinned tracks","Clean / rögzített sávok"},
  live_setup={"Live / Custom mute presets","Live / Custom mute presets","Live / Custom némítások"},
  marker_install={"Repair marker shortcuts","Repair marker shortcuts","Marker gyorsműveletek javítása"},
  hc_pending={"Not checked","Not checked","Nincs ellenőrizve"},
  version_note_short={"Version","Version","Verzió"},
  btn_hd={"HD","HD","HD"}, btn_stem={"STEM","STEM","STEM"}, btn_visual={"VISUAL","VISUAL","VISUAL"},
  song_current={"CURRENT","AKTUELL","AKTUÁLIS"},
  song_note={"Note","Notiz","Megjegyzés"},
  length_manual={"Minutes","Minuten","Perc"}, length_hd={"HD length","HD-Länge","HD hossza"},
  media_pick={"FILE","DATEI","FÁJL"}, media_clear={"CLEAR","LEEREN","ELVET"},
  import_replace={"Selected files replace this song's media on Apply.","Dateien ersetzen die Song-Medien beim Anwenden.","Alkalmazáskor a kiválasztott fájl lecseréli a dal adott sávjának anyagát."},
  clock_system={"System clock — click for timecode","Systemzeit — Klick für Timecode","Rendszeridő — kattintás: timekód"},
  clock_tc={"Generator timecode — click for system clock","Generator-Timecode — Klick für Systemzeit","Generált timekód — kattintás: rendszeridő"},
  clock_missing={"No readable 24/25/30 fps generator here. Audio LTC and drop-frame are not decoded.","Kein lesbarer 24/25/30-fps-Generator. Kein Audio-LTC/Drop-Frame-Decoder.","Nincs kiolvasható 24/25/30 fps generátor. LTC-hangot és drop-frame-et nem dekódol."},
  clock_conflict={"Timecode generators disagree.","Timecode-Generatoren weichen ab.","Eltérő időt adnak a timekód-generátorok."},
  import_error={"Cannot import file / unavailable track: ","Datei/Spur nicht verfügbar: ","Nem importálható fájl / nem elérhető sáv: "},
  length_error={"Enter a positive region length, or select a readable HD file.","Positive Länge oder lesbare HD-Datei wählen.","Adj meg pozitív régióhosszt, vagy válassz beolvasható HD-fájlt."},
  import_overlap={"Import would cross a region boundary: ","Import würde Regionsgrenze überschreiten: ","Az import egy régióhatáron átnyúló elemet érintene: "},

  tab_songs       ={"SONGS",                       "SONGS",                     "DALOK"},
  tab_matrix      ={"NOTE MATRIX",                 "NOTE MATRIX",               "NOTA MATRIX"},
  tab_markers     ={"MARKERS",                     "MARKER",                    "MARKEREK"},
  btn_create_song ={"CREATE\nSONG",                "SONG\nERSTELLEN",           "DAL\nLÉTREHOZ"},
  btn_edit_song   ={"EDIT\nSONG",                  "SONG\nBEARBEITEN",          "DAL\nSZERKESZT"},
  btn_edit_setlist={"EDIT\nSETLIST",               "SETLIST\nBEARBEITEN",       "SETLIST\nSZERKESZT"},
  btn_reorder     ={"REORDER",                     "ORDNEN",                    "SORREND"},
  btn_version     ={"VERSION",                     "VERSION",                   "VERZIÓ"},
  btn_active      ={"ACTIVE",                      "AKTIV",                     "AKTÍV"},
  btn_delete      ={"DELETE",                      "LÖSCHEN",                   "TÖRÖL"},
  reorder_sel_fmt ={"REORDER\n%d/%d",              "ORDNEN\n%d/%d",             "SORREND\n%d/%d"},
  delete_sel_fmt  ={"DELETE\n%d sel.",             "LÖSCHEN\n%d gew.",          "TÖRÖL\n%d kiv."},
  inactive_sep    ={"— inactive —",               "— inaktiv —",              "— inaktív —"},
  btn_tc_midi     ={"TIMECODE\nMIDI",              "TIMECODE\nMIDI",            "TIMEKÓD\nMIDI"},
  btn_tc_smpte    ={"TIMECODE\nSMPTE",             "TIMECODE\nSMPTE",           "TIMEKÓD\nSMPTE"},
  btn_tc_both     ={"TIMECODE\nBOTH",              "TIMECODE\nBEIDES",          "TIMEKÓD\nMINDKETTŐ"},
  btn_click       ={"CLICK\nTRACK",               "CLICK\nSPUR",               "KLIKK\nSÁV"},
  btn_msc         ={"MSC\nTRACK",                 "MSC\nSPUR",                 "MSC\nSÁV"},
  btn_add_marker  ={"ADD MARKER",                  "MARKER HINZUF.",            "MARKER HOZZÁAD"},
  btn_prev        ={"PREV",                        "ZURÜCK",                    "ELŐZŐ"},
  btn_next        ={"NEXT",                        "WEITER",                    "KÖVETKEZŐ"},
  ns_title        ={"NEW SONG",                    "NEUER SONG",                "ÚJ DAL"},
  ns_name         ={"Name",                        "Name",                      "Név"},
  ns_length       ={"Region length", "Regionslänge", "Régió hossza"},
  ns_timecode     ={"Timecode",                    "Timecode",                  "Timekód"},
  ns_bpm          ={"BPM / Click",                 "BPM / Click",               "BPM / Klikk"},
  ns_save_default ={"SAVE DEFAULT",                "ALS STANDARD",              "ALAPÉRT. MENT"},
  ns_create_exit  ={"CREATE + EXIT",               "ERSTELLEN + EXIT",          "LÉTREHOZ + KILÉP"},
  ns_create_next  ={"CREATE + NEXT",               "ERSTELLEN + WEITER",        "LÉTREHOZ + KÖVI"},
  ns_exit         ={"EXIT",                        "EXIT",                      "KILÉP"},
  es_title        ={"EDIT SONG",                   "SONG BEARBEITEN",           "DAL SZERKESZTÉSE"},
  es_name         ={"Name",                        "Name",                      "Név"},
  es_timecode     ={"Timecode",                    "Timecode",                  "Timekód"},
  es_bpm          ={"BPM / Click",                 "BPM / Click",               "BPM / Klikk"},
  es_version_note ={"Version note",                "Versionsnotiz",             "Verzió megjegyzés"},
  es_prev         ={"PREV SONG",                   "VOR. SONG",                 "ELŐZŐ DAL"},
  es_next         ={"NEXT SONG",                   "NÄCHSTER SONG",             "KÖVETKEZŐ DAL"},
  es_apply        ={"APPLY",                       "ANWENDEN",                  "ALKALMAZ"},
  es_apply_exit   ={"APPLY + EXIT",                "ANWENDEN + EXIT",           "ALKALMAZ + KILÉP"},
  es_exit         ={"EXIT",                        "EXIT",                      "KILÉP"},
  mk_type_filter  ={"TYPE",                        "TYP",                       "TÍPUS"},
  mk_all_filter   ={"ALL",                         "ALLE",                      "ÖSSZES"},
  mk_song_filter  ={"SONG",                        "SONG",                      "DAL"},
  mk_export       ={"EXPORT",                      "EXPORTIEREN",               "EXPORTÁL"},
  mk_active_group ={"Active: %s",                  "Aktiv: %s",                 "Aktív: %s"},
  mk_all_info     ={"All markers",                 "Alle Marker",               "Összes marker"},
  mk_song_info    ={"Song %s markers",             "Song %s Marker",            "%s. dal markerei"},
  nm_title        ={"NOTE MATRIX",                 "NOTE MATRIX",               "NOTA MATRIX"},
  nm_track        ={"Track",                       "Spur",                      "Sáv"},
  nm_channel      ={"Ch",                          "Kan.",                      "Csat."},
  nm_note         ={"Note",                        "Note",                      "Nota"},
  nm_fx           ={"FX",                          "FX",                        "FX"},
  nm_status       ={"Status",                      "Status",                    "Státusz"},
  nm_scan         ={"SCAN",                        "SCANNEN",                   "SCAN"},
  nm_apply        ={"APPLY",                       "ANWENDEN",                  "ALKALMAZ"},
  nm_placeholder  ={"Note Matrix — scan to start", "Note Matrix — scannen",     "Nota Matrix — scan az induláshoz"},
  stab_basic      ={"Basic",                       "Grundein.",                 "Alap"},
  stab_create     ={"Create Song",                 "Song erstellen",            "Dal létrehozás"},
  stab_export     ={"Export",                      "Export",                    "Export"},
  stab_customize  ={"Customization",               "Anpassung",                 "Testreszabás"},
  stab_advanced   ={"Advanced",                    "Erweitert",                 "Speciális"},
  bs_track_role   ={"Track role",                  "Spurrolle",                 "Sáv szerepe"},
  bs_used         ={"Used",                        "Aktiv",                     "Aktív"},
  bs_auto         ={"Auto",                        "Auto",                      "Auto"},
  bs_track_name   ={"Track name",                  "Spurname",                  "Sáv neve"},
  bs_route        ={"Route",                       "Route",                     "Útvonal"},
  bs_region_end   ={"Region end behaviour",        "Regionsende",               "Régió vége"},
  bs_show_data    ={"Show data",                   "Show-Daten",                "Show adatok"},
  bs_band_name    ={"Band name",                   "Bandname",                  "Együttes neve"},
  bs_venue        ={"Venue",                       "Veranstaltungsort",         "Helyszín"},
  bs_date         ={"Date",                        "Datum",                     "Dátum"},
  bs_show_version ={"Show version",                "Show-Version",              "Show verzió"},
  bs_reset        ={"↺",                           "↺",                         "↺"},
  role_hd         ={"HD track",                    "HD-Spur",                   "HD sáv"},
  role_smpte      ={"Timecode SMPTE",              "Timecode SMPTE",            "Timekód SMPTE"},
  role_tcmidi     ={"Timecode MIDI",               "Timecode MIDI",             "Timekód MIDI"},
  role_drum       ={"Drum stem",                   "Drum-Stem",                 "Dob stem"},
  role_click      ={"Click",                       "Click",                     "Klikk"},
  role_msc        ={"Show Control",                "Show Control",              "Show vezérlés"},
  role_visual     ={"Visual",                      "Visual",                    "Vizuális"},
  cs_defaults     ={"Create Song defaults",        "Song-Standardwerte",        "Dal létrehozás alapértékek"},
  cs_first_start  ={"First song start (min)",      "Erster Start (min)",        "Első dal kezdete (perc)"},
  cs_gap          ={"Gap between songs (min)",     "Lücke (min)",               "Rés (perc)"},
  cs_length       ={"Default length (min)",        "Standardlänge (min)",       "Alapértelmezett hossz (perc)"},
  cs_bpm          ={"Default BPM",                 "Standard-BPM",              "Alap BPM"},
  cs_click        ={"Default click",               "Standard-Click",            "Alap klikk"},
  cs_first_tc     ={"First timecode",              "Erster Timecode",           "Első timekód"},
  cs_tc_step      ={"Timecode step per song",      "TC-Schritt pro Song",       "TC lépés dalanként"},
  cs_fps          ={"Default FPS",                 "Standard-FPS",              "Alap FPS"},
  cs_import       ={"Import defaults",             "Import-Standardwerte",      "Import alapértékek"},
  cs_split_mode   ={"Stereo split mode",           "Stereo-Split",              "Sztereó osztás"},
  cs_rename       ={"Rename from filename",        "Nach Dateiname umbenennen", "Fájlnévről átnevezés"},
  cs_lock_items   ={"Lock imported items",         "Items sperren",             "Elemek zárolása"},
  cs_auto_route   ={"Auto route",                  "Auto-Route",                "Auto útvonal"},
  ex_global       ={"Global export settings",      "Globale Exporteinst.",      "Globális export"},
  ex_folder       ={"Output folder",               "Ausgabeordner",             "Kimeneti mappa"},
  ex_format       ={"File format",                 "Dateiformat",               "Fájlformátum"},
  ex_theme        ={"Theme",                       "Thema",                     "Téma"},
  ex_include      ={"Include in export",           "In Export",                 "Exportba bevon"},
  ex_tracklist    ={"Tracklist",                   "Spurliste",                 "Számlista"},
  ex_markerlist   ={"Markerlist",                  "Markerliste",               "Markerlista"},
  ex_browse       ={"BROWSE",                      "SUCHEN",                    "TALLÓZ"},
  ex_cuecollab    ={"CueCollab export",            "CueCollab-Export",          "CueCollab export"},
  ex_cc_cue_mode  ={"Cue mode",                    "Cue-Modus",                 "Cue mód"},
  ex_cc_label_mode={"Label",                       "Bezeichnung",               "Megnevezés"},
  ex_cc_include   ={"Include",                     "Einschl.",                  "Bevon"},
  cu_language     ={"Language",                    "Sprache",                   "Nyelv"},
  cu_brightness   ={"Brightness",                  "Helligkeit",                "Fényerő"},
  cu_palette      ={"Palette pack",                "Palette-Pack",              "Paletta csomag"},
  cu_palette_prev ={"Palette preview",             "Palette-Vorschau",          "Paletta előnézet"},
  cu_show_inactive={"Show inactive songs",         "Inaktive Songs anzeigen",   "Inaktív dalok megjelenítése"},
  cu_mk_no        ={"#","#","#"},
  cu_mk_en        ={"On","An","Be"},
  cu_mk_type      ={"Type name","Typ-Name","Típus neve"},
  cu_mk_color     ={"Color","Farbe","Szín"},
  cu_mk_hotkey    ={"Hotkey","Hotkey","Gyorsbillentyű"},
  adv_title       ={"Advanced execution rules",    "Erweiterte Regeln",         "Speciális futási szabályok"},
  adv_timebase    ={"Project/track/item timebase", "Zeitbasis",                 "Időalap"},
  adv_master_send ={"Show-ctrl master send OFF",   "Master-Send AUS",           "Master küldés KI"},
  adv_midi_force  ={"MIDI output force",           "MIDI erzwingen",            "MIDI kényszerítés"},
  adv_tc_force    ={"TC output force",             "TC erzwingen",              "TC kényszerítés"},
  adv_marker_disp ={"Marker display safety",       "Marker-Sicherheit",         "Marker biztonság"},
  adv_lock        ={"Lock/snap safety",            "Sperr-Sicherheit",          "Zárolás biztonság"},
  adv_health      ={"HEALTH CHECK",                "HEALTH CHECK",              "ÁLLAPOT CHECK"},
  adv_ver_info    ={"Version info",                "Versionsinformation",        "Verzió info"},
  mg_director     ={"Director note",               "Regisseurnotiz",            "Rendezői megjegyzés"},
  mg_light        ={"Light",                       "Licht",                     "Fény"},
  mg_follow       ={"Follow Spot",                 "Verfolger",                 "Követőfény"},
  mg_sfx          ={"SFX",                         "SFX",                       "SFX"},
  mg_laser        ={"Laser",                       "Laser",                     "Lézer"},
  mg_visual       ={"Visual",                      "Visual",                    "Vizuális"},
  mg_motion       ={"Motion",                      "Motion",                    "Mozgás"},
  mg_sound        ={"Sound",                       "Sound",                     "Hang"},
  mg_custom       ={"Custom",                      "Benutzerdefiniert",          "Egyéni"},
  setup_save      ={"SAVE",                        "SPEICHERN",                 "MENTÉS"},
  setup_apply     ={"APPLY",                       "ANWENDEN",                  "ALKALMAZ"},
  setup_cancel    ={"CANCEL",                      "ABBRECHEN",                 "MÉGSEM"},
  hc_title        ={"Show Health Check",           "Health Check",              "Állapotellenőrzés"},
  hc_close        ={"CLOSE",                       "SCHLIESSEN",                "BEZÁR"},
  lbl_na          ={"—","—","—"},
  ghost_tip       ={"Ghost Mode",                  "Ghost-Modus",               "Ghost mód"},
  status_ok       ={"All OK",                      "Alles OK",                  "Minden OK"},
  status_warn     ={"Warning",                     "Warnung",                   "Figyelmeztetés"},
  status_error    ={"Error",                       "Fehler",                    "Hiba"},
}

function mg_name(group)
  if group.key=="CUSTOM" then
    local n=CONFIG["MARKER_SETUP_NAME_CUSTOM"] or ""; if n~="" then return n end
  end
  return T(group.name_key) or group.key
end


-- =============================================================================
-- [07] STATE
-- =============================================================================

local SONGS_EXT = "HORPI_SHOWENGINE"

local TRACK_TC_MIDI,TRACK_TC_SMPTE,TRACK_MIDI_CTRL,TRACK_CLICK
local TRACK_HD_AUDIO,TRACK_DRUM_STEM,TRACK_SHOW_ROOT,TRACK_VISUAL
local TRACK_ALIASES={}

function rebuild_track_aliases()
  TRACK_ALIASES={TC_MIDI={TRACK_TC_MIDI},TC_SMPTE={TRACK_TC_SMPTE},
    MIDI_CTRL={TRACK_MIDI_CTRL},CLICK={TRACK_CLICK},HD_AUDIO={TRACK_HD_AUDIO},
    DRUM_STEM={TRACK_DRUM_STEM},SHOW_ROOT={TRACK_SHOW_ROOT},VISUAL={TRACK_VISUAL}}
end

function sync_track_vars_from_config()
  TRACK_TC_MIDI=CONFIG.TRACK_TC_MIDI; TRACK_TC_SMPTE=CONFIG.TRACK_TC_SMPTE
  TRACK_MIDI_CTRL=CONFIG.TRACK_MIDI_CTRL; TRACK_CLICK=CONFIG.TRACK_CLICK
  TRACK_HD_AUDIO=CONFIG.TRACK_HD_AUDIO; TRACK_DRUM_STEM=CONFIG.TRACK_DRUM_STEM
  TRACK_SHOW_ROOT=CONFIG.TRACK_SHOW_ROOT; TRACK_VISUAL=CONFIG.TRACK_VISUAL
  rebuild_track_aliases()
end

function role_enabled(role)
  for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do if row.key==role then return cfg_bool(row.enable) end end
  return true
end

function load_config_full()
  load_config(); sync_track_vars_from_config(); apply_language(); apply_style()
end

function save_config_full()
  for k,_ in pairs(DEFAULT_CONFIG) do cfg_set(k,CONFIG[k] or DEFAULT_CONFIG[k]) end
  load_config_full()
end

-- UI state
local setup_open=false; local setup_draft=nil; local setup_message=""
local setup_page="BASIC"; local main_tab="HOME"

-- Edit Setlist mode
local setlist_edit_mode=false; local setlist_sub_mode=""
local setlist_draft=nil
local live_enabled=false; local live_snapshot=nil; local live_project=nil
local transport_song=nil; local transport_last_pos=nil
local clock_signature=nil; local clock_manual=false
local ns_imports={}; local ns_basis="1/4"; local ns_midi_on=true; local es_midi_on=true
local ns_manual_len="5"; local ns_import_signature=""
local version_source=nil; local version_name=""; local version_note=""; local version_copy={}
local cached_project=nil; local marker_action_error=nil
local media_preview_cache={}

-- Song selection state
local reorder_sel={}; local reorder_order={}
local delete_sel={};  local delete_order={}
local last_reorder_click_idx=nil; local last_reorder_click_time=0

-- Timecode mode: 0=MIDI, 1=SMPTE, 2=BOTH
local tc_mode=tonumber(reaper.GetExtState(SONGS_EXT,"TC_MODE")) or 2

-- Clock state (the readout describes generators, not hardware output monitoring).
local tc_clock_str="--:--:--:--"; local tc_clock_active=false
local clock_mode=reaper.GetExtState(UI_SECTION,"CLOCK_MODE")=="SYSTEM" and "SYSTEM" or "TC"
local tc_clock_hint="clock_missing"


-- Status (placeholder)
local status_level=0; local status_messages={}

-- Marker state
local MARKER_GROUPS=DATA.MARKER_GROUPS
local active_marker_group_id=tonumber(reaper.GetExtState(SONGS_EXT,"ACTIVE_MARKER_GROUP_ID")) or 1
local marker_filter_mode=reaper.GetExtState(SONGS_EXT,"MARKER_FILTER_MODE")
if marker_filter_mode=="" then marker_filter_mode="TYPE" end
local marker_page_message=""

-- Health check popup
local health_check_open=false; local health_check_report=""

-- New Song dialog
local NS_DEF_TC_ON=(reaper.GetExtState(SONGS_EXT,"NS_TC_ON")~="0")
local NS_DEF_BPM_ON=(reaper.GetExtState(SONGS_EXT,"NS_BPM_ON")~="0")
local NS_DEF_CLICK_ON=(reaper.GetExtState(SONGS_EXT,"NS_CLICK_ON")~="0")
local NS_DEF_TS=reaper.GetExtState(SONGS_EXT,"NS_TS"); if NS_DEF_TS=="" then NS_DEF_TS="4/4" end

local new_song_open=false
local ns_name=""; local ns_bpm="120"; local ns_len="5"
local ns_tc="";  local ns_ts=NS_DEF_TS; local ns_fps="25"
local ns_length_mode="preset"
local ns_tc_on=NS_DEF_TC_ON; local ns_bpm_on=NS_DEF_BPM_ON; local ns_click_on=NS_DEF_CLICK_ON

-- Edit Song dialog
local edit_song_open=false; local es_song_idx=nil
local es_name=""; local es_bpm=""; local es_tc=""; local es_ts="4/4"; local es_fps="25"
local es_has_bpm=false; local es_has_tc=false; local es_has_click=false
local es_region_start=0.0; local es_region_end=0.0; local es_version_note=""
local es_note=""; local es_imports={}

-- Active physical version per logical song
local active_version={}

-- Note Matrix (placeholder)
local nm_scan_results={}; local nm_last_scan=0

-- Log
local LOG_ENTRIES={}

load_config_full()


-- =============================================================================
-- [08] FORWARD DECLARATIONS
-- =============================================================================

local push_button_color, pop_button_color
local get_song_regions_sorted, strip_song_prefix
local fps_label_to_chunk_values, fps_label_to_number
local sync_song_metadata, sync_all_song_metadata
local get_tempo_marker_exact, parse_tc_item_starttime
local seconds_to_tc, find_track_item_at_pos, find_track_by_role
local ensure_runtime_project_setup, next_region, prev_region
local get_current_region_index, get_song_region_by_index
local get_logical_song_order, get_active_logical_order
local default_tc_for_index, parse_tc_to_seconds
local capture_timeline, restore_items_from_snap


-- =============================================================================
-- [09] LOW-LEVEL UTILITY HELPERS
-- =============================================================================

function clamp(v,lo,hi) return v<lo and lo or v>hi and hi or v end
function trim(s) return (tostring(s or ""):gsub("^%s+",""):gsub("%s+$","")) end
function bool_to_flag(v) return v and "1" or "0" end

function split_csv_numbers(csv)
  local out,seen={},{}
  for token in tostring(csv or ""):gmatch("[^,]+") do
    local n=tonumber(token)
    if n and not seen[n] then out[#out+1]=n; seen[n]=true end
  end; return out
end

function join_csv_numbers(list)
  local t={}; for _,n in ipairs(list or {}) do t[#t+1]=tostring(n) end
  return table.concat(t,",")
end

fps_label_to_chunk_values = function(label)
  label=tostring(label or "25")
  if label=="23.976" then return "23.976",0 end
  if label=="24"     then return "24",0     end
  if label=="25"     then return "25",0     end
  if label=="29.97 DF" then return "29.97",1 end
  if label=="29.97 ND" then return "29.97",0 end
  if label=="30"     then return "30",0     end
  return "25",0
end

fps_label_to_number = function(label)
  return tonumber((fps_label_to_chunk_values(label))) or 25
end

function safe_call(fn,label)
  local ok,err=xpcall(fn,debug.traceback)
  if not ok then reaper.ShowMessageBox("Error in: "..(label or "ShowEngine").."\n\n"..tostring(err),"ShowEngine Error",0) end
end

function log_add(level,msg)
  LOG_ENTRIES[#LOG_ENTRIES+1]={level=level,msg=msg,time=os.time()}
  if #LOG_ENTRIES>100 then table.remove(LOG_ENTRIES,1) end
end


function copy_table(source)
  local result={}; for k,v in pairs(source or {}) do result[k]=type(v)=="table" and copy_table(v) or v end; return result
end

function format_duration(seconds)
  seconds=math.max(0,math.floor((seconds or 0)+0.5))
  return string.format("%d:%02d",math.floor(seconds/60),seconds%60)
end

function parse_duration(text)
  local m,s=tostring(text):match("^(%d+):(%d%d)$")
  if m then return tonumber(s)<60 and tonumber(m)*60+tonumber(s) or nil end
  local n=tonumber(text); return n and n>0 and n*60 or nil
end

function bpm_quarter_value(bpm,basis)
  local n,d=tostring(basis):match("^(%d+)/(%d+)%*?$")
  if not n or tonumber(d)==0 or tonumber(n)==0 then return nil end
  return tonumber(bpm) and tonumber(bpm)*4*tonumber(n)/tonumber(d)*(basis:find("*",1,true) and 1.5 or 1)
end


-- =============================================================================
-- [10] REAPER API HELPERS
-- =============================================================================

function normalize_name(name) return tostring(name or ""):upper():gsub("^%s+",""):gsub("%s+$","") end

function find_track_by_name(name)
  local target=normalize_name(name)
  for i=0,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,i); local _,tr_name=reaper.GetTrackName(tr)
    if normalize_name(tr_name)==target then return tr end
  end; return nil
end

find_track_by_role = function(role)
  if not role_enabled(role) then return nil end
  for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do if row.key==role then return find_track_by_name(CONFIG[row.name]) end end
  if role=="SHOW_ROOT" then return find_track_by_name(CONFIG.TRACK_SHOW_ROOT) end
end

function set_mute(tr,v) if tr then reaper.SetMediaTrackInfo_Value(tr,"B_MUTE",v) end end
function get_mute(tr)   if not tr then return 1 end return reaper.GetMediaTrackInfo_Value(tr,"B_MUTE") end
function select_only(tr) reaper.SetOnlyTrackSelected(tr) end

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

function set_track_master_off_and_children(root_tr)
  if not root_tr then return end
  local root_idx=math.floor(reaper.GetMediaTrackInfo_Value(root_tr,"IP_TRACKNUMBER"))-1
  local root_depth=reaper.GetTrackDepth(root_tr)
  reaper.SetMediaTrackInfo_Value(root_tr,"B_MAINSEND",0)
  for i=root_idx+1,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,i)
    if (reaper.GetTrackDepth(tr) or 0)<=root_depth then break end
    reaper.SetMediaTrackInfo_Value(tr,"B_MAINSEND",0)
  end
end

capture_timeline = function()
  local snap={items={},markers={},tempos={}}
  for ti=0,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,ti)
    for ii=0,reaper.CountTrackMediaItems(tr)-1 do
      local it=reaper.GetTrackMediaItem(tr,ii)
      snap.items[#snap.items+1]={it=it,pos=reaper.GetMediaItemInfo_Value(it,"D_POSITION")}
    end
  end
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do
    local rv,isrgn,pos,rgnend,name,id=reaper.EnumProjectMarkers(i)
    if rv and id then snap.markers[#snap.markers+1]={isrgn=isrgn,pos=pos,rgnend=rgnend,name=name or "",id=id} end
  end
  local cnt=reaper.CountTempoTimeSigMarkers(0)
  for i=0,cnt-1 do
    local rv,tpos,_,_,bpm,ts_num,ts_den,linear=reaper.GetTempoTimeSigMarker(0,i)
    if rv then snap.tempos[#snap.tempos+1]={i=i,pos=tpos,bpm=bpm,ts_num=ts_num,ts_den=ts_den,linear=linear} end
  end; return snap
end

restore_items_from_snap = function(snap)
  for _,x in ipairs(snap and snap.items or {}) do
    if x.it and reaper.ValidatePtr2(0,x.it,"MediaItem*") then
      reaper.SetMediaItemInfo_Value(x.it,"D_POSITION",x.pos)
    end
  end
end

function is_pos_in_ranges(pos,ranges)
  for _,r in ipairs(ranges or {}) do
    if pos>=(r.pos or 0)-0.000001 and pos<(r.rgnend or 0)-0.000001 then return true end
  end; return false
end

function restore_surviving_tempos(snap,deleted_ranges)
  if not snap then return end
  local used={}
  for _,t in ipairs(snap.tempos or {}) do
    if not is_pos_in_ranges(t.pos or 0,deleted_ranges) then
      local best_i,best_d=nil,1e18
      local cnt=reaper.CountTempoTimeSigMarkers(0)
      for i=0,cnt-1 do
        if not used[i] then
          local rv,cpos,_,_,bpm,ts_num,ts_den,linear=reaper.GetTempoTimeSigMarker(0,i)
          if rv then
            local d=math.abs((cpos or 0)-(t.pos or 0))
            local same=math.abs((bpm or 0)-(t.bpm or 0))<0.0001
              and (ts_num or 0)==(t.ts_num or 0) and (ts_den or 0)==(t.ts_den or 0)
            if same and d<best_d then best_d=d; best_i=i end
          end
        end
      end
      if best_i then
        used[best_i]=true
        reaper.SetTempoTimeSigMarker(0,best_i,t.pos,-1,-1,t.bpm,t.ts_num,t.ts_den,t.linear or false)
      else
        reaper.SetTempoTimeSigMarker(0,-1,t.pos,-1,-1,t.bpm,t.ts_num,t.ts_den,t.linear or false)
      end
    end
  end
end

function add_or_set_tempo(pos,bpm,ts_num,ts_den)
  local cnt=reaper.CountTempoTimeSigMarkers(0)
  for i=0,cnt-1 do
    local rv,tpos=reaper.GetTempoTimeSigMarker(0,i)
    if rv and math.abs(tpos-pos)<0.0005 then
      reaper.SetTempoTimeSigMarker(0,i,pos,-1,-1,bpm,ts_num,ts_den,false); return
    end
  end
  reaper.SetTempoTimeSigMarker(0,-1,pos,-1,-1,bpm,ts_num,ts_den,false)
end

get_tempo_marker_exact = function(pos)
  local cnt=reaper.CountTempoTimeSigMarkers(0)
  for i=0,cnt-1 do
    local rv,tpos,_,_,bpm,ts_num,ts_den=reaper.GetTempoTimeSigMarker(0,i)
    if rv and math.abs(tpos-pos)<0.0005 then return i,bpm,ts_num,ts_den end
  end; return nil,nil,nil,nil
end

function media_source_length(path)
  if not path or path=="" then return nil end
  local src=reaper.PCM_Source_CreateFromFile(path); if not src then return nil end
  local len,beats=reaper.GetMediaSourceLength(src)
  reaper.PCM_Source_Destroy(src)
  if beats then return nil end
  return tonumber(len)
end

function browse_file(title)
  local ok,f=reaper.GetUserFileNameForRead("",title or "Select file","")
  return (ok and f and f~="") and f or nil
end

function set_item_pos_len(it,pos,len)
  reaper.SetMediaItemInfo_Value(it,"D_POSITION",pos)
  reaper.SetMediaItemInfo_Value(it,"D_LENGTH",len)
end

-- Read only a single active LTC source; do not mistake audio offsets for timecode.
-- Source fields: https://github.com/ReaTeam/Doc/blob/master/State%20Chunk%20Definitions
function read_tc_generator(item)
  if not item or reaper.CountTakes(item)~=1 then return nil end
  local take=reaper.GetActiveTake(item); if not take then return nil end
  local src=reaper.GetMediaItemTake_Source(take)
  if not src or reaper.GetMediaSourceType(src)~="LTC" then return nil end
  local ok,chunk=reaper.GetItemStateChunk(item,"",false); if not ok then return nil end
  local block=chunk:match("<SOURCE LTC%s*\n(.-)\n%s*>")
  if not block then return nil end
  local start=tonumber(block:match("STARTTIME%s+([%d%.%-]+)"))
  local fps,drop=block:match("FRAMERATE%s+([%d%.]+)%s+(%d+)")
  if not start or not fps then return nil end
  return {start=start+reaper.GetMediaItemTakeInfo_Value(take,"D_STARTOFFS"),
    fps=tonumber(fps),drop=tonumber(drop) or 0,rate=reaper.GetMediaItemTakeInfo_Value(take,"D_PLAYRATE"),
    take=take,chunk=chunk}
end

parse_tc_item_starttime = function(item)
  local tc=read_tc_generator(item); return tc and tc.start or nil
end

seconds_to_tc = function(sec,fps)
  fps=fps or 25
  local h=math.floor(sec/3600); local m=math.floor((sec%3600)/60)
  local s=math.floor(sec%60);   local f=math.floor((sec-math.floor(sec))*fps+0.000001)
  if f>=fps then f=fps-1 end
  return string.format("%02d:%02d:%02d:%02d",h,m,s,f)
end

parse_tc_to_seconds = function(tc,fps)
  fps=fps or 25;local h,m,s,f=tostring(tc or ""):match("^(%d+):(%d+):(%d+):(%d+)$")
  if not h then return nil end
  h,m,s,f=tonumber(h),tonumber(m),tonumber(s),tonumber(f)
  if m>=60 or s>=60 or f>=math.ceil(fps) then return nil end
  return h*3600+m*60+s+f/fps
end

find_track_item_at_pos = function(track_name,pos)
  local tr=find_track_by_name(track_name); if not tr then return nil end
  for i=0,reaper.CountTrackMediaItems(tr)-1 do
    local it=reaper.GetTrackMediaItem(tr,i)
    if math.abs(reaper.GetMediaItemInfo_Value(it,"D_POSITION")-pos)<0.0005 then return it end
  end; return nil
end

function configure_tc_item(item,tc_sec,send_mode,fps_label)
  local tc=read_tc_generator(item);if not tc then return end
  local fps,drop=fps_label_to_chunk_values(fps_label)
  -- Preserve the generator's established output mode; SEND encoding is not assumed.
  -- This changes native LTC sources only, never imported audio or its offset.
  local chunk,count=tc.chunk:gsub("(<SOURCE LTC%s*\n)(.-)(\n%s*>)",function(head,body,tail)
    body=body:gsub("STARTTIME%s+[%d%.%-]+",function() return "STARTTIME "..tostring(tc_sec or 0) end)
    body=body:gsub("FRAMERATE%s+[%d%.]+%s+%d+",function() return "FRAMERATE "..fps.." "..drop end)
    return head..body..tail
  end,1)
  if count~=1 or not reaper.SetItemStateChunk(item,chunk,false) then error("Could not configure timecode source") end
  local take=reaper.GetActiveTake(item);reaper.SetMediaItemTakeInfo_Value(take,"D_STARTOFFS",0)
end

function insert_generator_item(track,action_id,pos,len)
  local before={}
  for i=0,reaper.CountTrackMediaItems(track)-1 do before[reaper.GetTrackMediaItem(track,i)]=true end
  select_only(track); reaper.SetEditCurPos(pos,false,false); reaper.Main_OnCommand(action_id,0)
  for i=0,reaper.CountTrackMediaItems(track)-1 do
    local it=reaper.GetTrackMediaItem(track,i)
    if not before[it] then set_item_pos_len(it,pos,len); return it end
  end
  error("Could not create generator item")
end

function resize_generator_only(item,pos,len)
  if not item then return end
  local take=reaper.GetActiveTake(item)
  local src=take and reaper.GetMediaItemTake_Source(take)
  local kind=src and reaper.GetMediaSourceType(src)
  if kind=="LTC" or kind=="CLICK" then set_item_pos_len(item,pos,len) end
end


function import_media_to_track(path,role,pos)
  if not path or path=="" then return nil,"no file" end
  local tr=find_track_by_role(role); if not tr then return nil,"missing track" end
  local before={}
  for i=0,reaper.CountTrackMediaItems(tr)-1 do before[reaper.GetTrackMediaItem(tr,i)]=true end
  select_only(tr); reaper.SetEditCurPos(pos or 0,false,false); reaper.InsertMedia(path,0)
  for i=0,reaper.CountTrackMediaItems(tr)-1 do
    local it=reaper.GetTrackMediaItem(tr,i)
    if not before[it] then
      reaper.SetMediaItemInfo_Value(it,"D_POSITION",pos or 0)
      reaper.UpdateItemInProject(it); return it
    end
  end
  return nil,"import failed"
end

-- Song imports replace only contained media on the explicitly selected role.
-- Preflight rejects crossing items, so neighbouring songs cannot be trimmed/deleted.
function validate_song_imports(imports,pos,rend)
  local used={}
  for _,entry in ipairs(imports) do
    if entry.path and entry.path~="" then
      local tr=find_track_by_role(entry.role)
      if not tr or not reaper.file_exists(entry.path) then error(T("import_error")..entry.role.." / "..entry.path) end
      if used[tr] then error(T("import_error")..entry.role.." (duplicate track)") end
      used[tr]=true
      if not valid_media_length(entry.path) then error(T("file_invalid")..": "..entry.path) end
      for i=0,reaper.CountTrackMediaItems(tr)-1 do
        local it=reaper.GetTrackMediaItem(tr,i)
        local p=reaper.GetMediaItemInfo_Value(it,"D_POSITION")
        local e=p+reaper.GetMediaItemInfo_Value(it,"D_LENGTH")
        if p<rend-0.000001 and e>pos+0.000001 and (p<pos-0.000001 or e>rend+0.000001) then
          error(T("import_overlap")..entry.role)
        end
      end
    end
  end
end

function apply_song_imports(imports,pos,rend)
  for _,entry in ipairs(imports) do
    if entry.path and entry.path~="" then
      local tr=find_track_by_role(entry.role); local old={}
      for i=0,reaper.CountTrackMediaItems(tr)-1 do
        local it=reaper.GetTrackMediaItem(tr,i)
        local p=reaper.GetMediaItemInfo_Value(it,"D_POSITION")
        local e=p+reaper.GetMediaItemInfo_Value(it,"D_LENGTH")
        if p>=pos-0.000001 and p<rend-0.000001 and e<=rend+0.000001 then old[#old+1]=it end
      end
      local it,err=import_media_to_track(entry.path,entry.role,pos)
      if not it then error(T("import_error")..entry.role.." / "..tostring(err)) end
      local len=reaper.GetMediaItemInfo_Value(it,"D_LENGTH")
      reaper.SetMediaItemInfo_Value(it,"D_LENGTH",math.min(len,rend-pos))
      for _,previous in ipairs(old) do reaper.DeleteTrackMediaItem(tr,previous) end
    end
  end
end

function with_song_undo(label,action)
  local cursor=reaper.GetCursorPosition(); local tracks={}
  for i=0,reaper.CountSelectedTracks(0)-1 do tracks[#tracks+1]=reaper.GetSelectedTrack(0,i) end
  reaper.Undo_BeginBlock(); reaper.PreventUIRefresh(1)
  local ok,err=xpcall(action,debug.traceback)
  reaper.SetEditCurPos(cursor,false,false)
  for i=0,reaper.CountTracks(0)-1 do reaper.SetTrackSelected(reaper.GetTrack(0,i),false) end
  for _,tr in ipairs(tracks) do reaper.SetTrackSelected(tr,true) end
  reaper.PreventUIRefresh(-1)
  reaper.Undo_EndBlock(label..(ok and "" or " (incomplete)"),-1); reaper.UpdateArrange()
  if not ok then error(err,0) end
end


function import_entries(selection)
  local out={};for _,role in ipairs(DATA.IMPORT_ROLES) do out[#out+1]={role=role,path=selection[role]} end;return out
end

function valid_media_length(path)
  if not path or path=="" or not reaper.file_exists(path) then return nil end
  local source=reaper.PCM_Source_CreateFromFile(path);if not source then return nil end
  local kind=reaper.GetMediaSourceType(source)
  local length,beats=reaper.GetMediaSourceLength(source)
  reaper.PCM_Source_Destroy(source)
  if beats or kind=="MIDI" or kind=="LTC" or kind=="CLICK" or not length or length<=0 then return nil end
  return length
end

function refresh_import_length()
  local paths={};for _,role in ipairs(DATA.IMPORT_ROLES) do paths[#paths+1]=ns_imports[role] or "" end
  local signature=table.concat(paths,"\n")
  if signature==ns_import_signature then return end
  local previous=ns_import_signature;ns_import_signature=signature
  local any=false;local longest=0
  for _,path in ipairs(paths) do if path~="" then any=true;longest=math.max(longest,valid_media_length(path) or 0) end end
  if any then
    if ns_length_mode~="import" then ns_manual_len=ns_len end
    ns_length_mode="import";ns_len=format_duration(longest)
  elseif previous~="" and ns_length_mode=="import" then ns_length_mode="custom";ns_len=ns_manual_len end
end

function sync_song_generators(pos,length,tc_on,midi_on,click_on,selection,tc_text,fps)
  local tc_sec=parse_tc_to_seconds(tc_text,fps_label_to_number(fps))
  if tc_on and not tc_sec then error(T("invalid_tc")) end
  for _,spec in ipairs({{"TC_MIDI",tc_on and midi_on,"LTC",2},{"TC_SMPTE",tc_on,"LTC",0},{"CLICK",click_on,"CLICK",0}}) do
    local role,wanted,kind,send=table.unpack(spec);local tr=find_track_by_role(role)
    if tr and not selection[role] then
      local existing=nil
      for i=reaper.CountTrackMediaItems(tr)-1,0,-1 do
        local item=reaper.GetTrackMediaItem(tr,i)
        if math.abs(reaper.GetMediaItemInfo_Value(item,"D_POSITION")-pos)<0.0005 then
          local take=reaper.GetActiveTake(item);local src=take and reaper.GetMediaItemTake_Source(take)
          if src and reaper.GetMediaSourceType(src)==kind then
            if wanted then existing=item else reaper.DeleteTrackMediaItem(tr,item) end
          else existing=item end
        end
      end
      if wanted then
        local item=existing or insert_generator_item(tr,kind=="LTC" and ACT_INSERT_TIMECODE_GEN or ACT_INSERT_CLICK_SOURCE,pos,length)
        resize_generator_only(item,pos,length)
        if kind=="LTC" then configure_tc_item(item,tc_sec,send,fps) end
      end
    end
  end
end

function preview_media_length(path)
  local now=reaper.time_precise();local cached=media_preview_cache[path]
  if not cached or now-cached.time>2 then cached={time=now,length=valid_media_length(path)};media_preview_cache[path]=cached end
  return cached.length
end

-- =============================================================================
-- [11] CORE: SONGS
-- =============================================================================

function set_meta(key,value) reaper.SetProjExtState(0,SONGS_EXT,tostring(key),tostring(value or "")) end
function get_meta(key,default)
  local rv,val=reaper.GetProjExtState(0,SONGS_EXT,tostring(key))
  return (rv==1 and val and val~="") and val or (default or "")
end

function meta_key(idx,field) return string.format("SONG_%03d_%s",tonumber(idx) or 0,field) end

default_tc_for_index = function(idx)
  idx=tonumber(idx) or 1
  if idx<=24 then return string.format("%02d:00:00:00",idx) end
  return string.format("%02d:30:00:00",(idx-25)%24)
end

strip_song_prefix = function(name)
  local s=(name or ""):match("^%s*%d+%s*%-%s*(.*)$"); return (s and s~="") and s or (name or "")
end

function normalize_song_name(idx,base_name)
  return string.format("%02d - %s",idx,(base_name~="" and base_name or "Song "..idx))
end

function parse_time_signature(ts)
  ts=trim(ts~="" and ts or "4/4")
  local a,b=ts:match("^(%d+)%s*/%s*(%d+)$")
  if a and b then return tonumber(a) or 4,tonumber(b) or 4,ts end
  local m={["8/8"]={8,8},["2/4"]={2,4},["4/8"]={4,8},["2/8"]={2,8},
           ["1/1"]={1,1},["1/2"]={1,2},["1/4"]={1,4}}
  if m[ts] then return m[ts][1],m[ts][2],ts end
  return 4,4,"4/4"
end

function read_song_core_values(pos,idx,fallback_name)
  local clean=strip_song_prefix(fallback_name or ("Song "..idx))
  local _,bpm,ts_num,ts_den=get_tempo_marker_exact(pos)
  local tc_item=find_track_item_at_pos(TRACK_TC_MIDI,pos) or find_track_item_at_pos(TRACK_TC_SMPTE,pos)
  local tc_start=parse_tc_item_starttime(tc_item); local fps_val="25"
  local tc=read_tc_generator(tc_item)
  if tc then
    fps_val=tc.fps==29.97 and (tc.drop==1 and "29.97 DF" or "29.97 ND") or tostring(tc.fps)
  end
  return {
    name=clean, bpm=bpm and tostring(math.floor(bpm*100+0.5)/100) or "",
    time_signature=(ts_num and ts_den) and string.format("%d/%d",ts_num,ts_den) or "4/4",
    tc=tc_start and seconds_to_tc(tc_start,fps_label_to_number(fps_val)) or "",
    fps=fps_val, has_bpm=bpm~=nil, has_tc=tc_start~=nil,
    has_click=find_track_item_at_pos(TRACK_CLICK,pos)~=nil,
  }
end

sync_song_metadata = function(idx,pos,name,overrides)
  if not idx or not pos then return end
  local v=read_song_core_values(pos,idx,name)
  if overrides then for k,val in pairs(overrides) do v[k]=val end end
  set_meta(meta_key(idx,"INDEX"),idx); set_meta(meta_key(idx,"NAME"),v.name or "")
  set_meta(meta_key(idx,"BPM"),v.bpm or ""); set_meta(meta_key(idx,"TIME_SIGNATURE"),v.time_signature or "4/4")
  set_meta(meta_key(idx,"TC"),v.tc or ""); set_meta(meta_key(idx,"FPS"),v.fps or "25")
  set_meta(meta_key(idx,"BPM_ON"),bool_to_flag(v.has_bpm))
  set_meta(meta_key(idx,"TC_ON"),bool_to_flag(v.has_tc))
  set_meta(meta_key(idx,"CLICK_ON"),bool_to_flag(v.has_click))
end

sync_all_song_metadata = function()
  local songs=get_song_regions_sorted and get_song_regions_sorted() or {}
  set_meta("SONG_COUNT",#songs)
  for _,s in ipairs(songs) do sync_song_metadata(s.id,s.pos,s.name) end
end

-- Version system helpers
function song_get_parent(idx)    return tonumber(get_meta(meta_key(idx,"PARENT_IDX"),"0")) or 0 end
function song_get_version_num(idx) return tonumber(get_meta(meta_key(idx,"VERSION_NUM"),"1")) or 1 end
function song_get_version_note(idx) return get_meta(meta_key(idx,"VERSION_NOTE"),"") end
function song_set_version_meta(idx,parent,vnum,vnote)
  set_meta(meta_key(idx,"PARENT_IDX"),tostring(parent or 0))
  set_meta(meta_key(idx,"VERSION_NUM"),tostring(vnum or 1))
  set_meta(meta_key(idx,"VERSION_NOTE"),tostring(vnote or ""))
end

function get_versions_of_song(parent_idx)
  local results={parent_idx}
  local songs=get_song_regions_sorted and get_song_regions_sorted() or {}
  for _,s in ipairs(songs) do
    if song_get_parent(s.id)==parent_idx then results[#results+1]=s.id end
  end; table.sort(results); return results
end

function get_active_version(parent_idx)
  local versions=setlist_draft and setlist_draft.versions or active_version
  local id=versions[parent_idx] or parent_idx
  return get_song_region_by_index(id) and song_root(id)==parent_idx and id or parent_idx
end

function set_active_version(parent_idx,region_idx)
  if setlist_draft then setlist_draft.versions[parent_idx]=region_idx; return end
  active_version[parent_idx]=region_idx; set_meta("ACTIVE_VERSION_"..parent_idx,region_idx)
end

function count_versions(parent_idx) return #get_versions_of_song(parent_idx) end

function load_active_versions()
  local songs=get_song_regions_sorted and get_song_regions_sorted() or {}
  for _,s in ipairs(songs) do
    if song_get_parent(s.id)==0 then
      local saved=tonumber(get_meta("ACTIVE_VERSION_"..tostring(s.id),""))
      if saved then active_version[s.id]=saved end
    end
  end
end

get_song_regions_sorted = function()
  local _,nm,nr=reaper.CountProjectMarkers(0); local songs={}
  for i=0,nm+nr-1 do
    local rv,isrgn,pos,rgnend,name,id=reaper.EnumProjectMarkers(i)
    if rv and isrgn and id and id>=1 then
      local nm_trim=trim(name or "")
      if nm_trim~="" then songs[#songs+1]={id=id,pos=pos,rgnend=rgnend,name=nm_trim} end
    end
  end
  table.sort(songs,function(a,b) return a.pos<b.pos end); return songs
end

get_song_region_by_index = function(idx)
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do
    local rv,isrgn,pos,rgnend,name,id=reaper.EnumProjectMarkers(i)
    if rv and isrgn and id==idx then return pos,rgnend,name end
  end; return nil,nil,nil
end

function goto_index(n)
  local id=get_active_version(song_root(n)); local pos=get_song_region_by_index(id)
  if pos then reaper.SetEditCurPos(pos,true,true) end
end

function get_name_for_index(n)
  local id=get_active_version(song_root(n)); local _,_,name=get_song_region_by_index(id)
  return name or ("Song "..tostring(n))
end

get_current_region_index = function()
  local cur=reaper.GetCursorPosition(); local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do
    local rv,isrgn,pos,rgnend,_,id=reaper.EnumProjectMarkers(i)
    if rv and isrgn and cur>=pos and cur<rgnend then return id end
  end; return nil
end

function get_show_song_context()
  local pos=(reaper.GetPlayState() & 1)==1 and reaper.GetPlayPosition() or reaper.GetCursorPosition()
  local current=song_at_position(pos); if not current then return nil,nil,nil end
  current=song_root(current)
  local order=get_active_logical_order()
  for i,id in ipairs(order) do if id==current then return order[i-1],current,order[i+1] end end
  return nil,current,nil
end

function get_physical_song_indices()
  local _,nm,nr=reaper.CountProjectMarkers(0); local seen={}
  for i=0,nm+nr-1 do
    local rv,isrgn,_,_,name,idx=reaper.EnumProjectMarkers(i)
    if rv and isrgn and idx and idx>=1 and trim(name or "")~="" and song_get_parent(idx)==0 then seen[idx]=true end
  end
  local list={}; for k in pairs(seen) do list[#list+1]=k end; table.sort(list); return list
end

get_logical_song_order = function()
  if setlist_draft then return copy_table(setlist_draft.order) end
  local physical=get_physical_song_indices(); local exists={}
  for _,idx in ipairs(physical) do exists[idx]=true end
  local saved=split_csv_numbers(project_song_state("SETLIST_ORDER"))
  local out,used={},{}
  for _,idx in ipairs(saved) do if exists[idx] and not used[idx] then out[#out+1]=idx; used[idx]=true end end
  for _,idx in ipairs(physical) do if not used[idx] then out[#out+1]=idx; used[idx]=true end end
  return out
end

function save_logical_song_order(order)
  if setlist_draft then setlist_draft.order=copy_table(order); return end
  set_meta("SETLIST_ORDER",join_csv_numbers(order or {}))
end

function get_passive_song_set()
  if setlist_draft then return copy_table(setlist_draft.passive) end
  local set={}
  for _,idx in ipairs(split_csv_numbers(project_song_state("PASSIVE_SONGS"))) do set[idx]=true end
  return set
end

function save_passive_song_set(set)
  if setlist_draft then setlist_draft.passive=copy_table(set); return end
  local list={}; for idx,v in pairs(set) do if v then list[#list+1]=idx end end
  table.sort(list); set_meta("PASSIVE_SONGS",join_csv_numbers(list))
end

function is_song_passive(idx) return get_passive_song_set()[idx]==true end

function toggle_passive_song(idx)
  local set=get_passive_song_set(); set[idx]=not set[idx]; save_passive_song_set(set)
  reorder_sel[idx]=nil
  local cleaned={}; for _,v in ipairs(reorder_order) do if v~=idx then cleaned[#cleaned+1]=v end end
  reorder_order=cleaned
end

get_active_logical_order = function()
  local passive=get_passive_song_set(); local out={}
  for _,idx in ipairs(get_logical_song_order()) do
    if not passive[idx] then out[#out+1]=idx end
  end; return out
end

next_region = function()
  local _,id,next_id=get_show_song_context()
  if next_id then goto_index(next_id) elseif not id then local order=get_active_logical_order(); if order[1] then goto_index(order[1]) end end
end

prev_region = function()
  local prev_id,id=get_show_song_context()
  if prev_id then goto_index(prev_id) elseif not id then local order=get_active_logical_order(); if order[#order] then goto_index(order[#order]) end end
end

function wrap_song_label(name,version_count,in_edit,sub_mode)
  local clean=trim(strip_song_prefix(name or ""))
  if #clean>14 then clean=clean:sub(1,13).."…" end
  local idx_str=(name or ""):match("^%s*(%d+)") or ""
  local line1=idx_str~="" and (idx_str.." "..clean) or clean
  if in_edit and sub_mode=="VERSION" and version_count and version_count>1 then
    return line1.."\n×"..tostring(version_count)
  end; return line1
end


function song_root(id) local parent=song_get_parent(id); return parent>0 and parent or id end

function song_at_position(pos)
  for _,song in ipairs(get_song_regions_sorted()) do if pos>=song.pos and pos<song.rgnend then return song.id,song.pos,song.rgnend end end
end

function song_slot()
  local id=0;local last=nil;local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do local ok,region,_,finish,_,number=reaper.EnumProjectMarkers(i)
    if ok and region then id=math.max(id,number);last=math.max(last or 0,finish) end
  end
  return id+1,last and last+(tonumber(CONFIG.SONG_GAP_MIN) or 5)*60 or (tonumber(CONFIG.FIRST_START_MIN) or 5)*60
end

function project_song_state(key)
  local ok,value=reaper.GetProjExtState(0,SONGS_EXT,key)
  if ok==1 then return value end
  return reaper.GetExtState(SONGS_EXT,key) or ""
end


-- =============================================================================
-- [12] CORE: TIMECODE
-- =============================================================================

function set_tc_mode(mode)
  if tc_mode==mode then return end; tc_mode=mode
  reaper.SetExtState(SONGS_EXT,"TC_MODE",tostring(tc_mode),true)
  local tr_midi=find_track_by_role("TC_MIDI"); local tr_smpte=find_track_by_role("TC_SMPTE")
  if tr_midi  then set_mute(tr_midi,  (mode==1) and 1 or 0) end
  if tr_smpte then set_mute(tr_smpte, (mode==0) and 1 or 0) end
end

function update_tc_clock()
  local playing=(reaper.GetPlayState() & 1)==1
  local pos=playing and reaper.GetPlayPosition() or reaper.GetCursorPosition()
  local value,frame,label; local conflict=false
  for _,role in ipairs({"TC_SMPTE","TC_MIDI"}) do
    local tr=find_track_by_role(role)
    if tr then for i=0,reaper.CountTrackMediaItems(tr)-1 do
      local it=reaper.GetTrackMediaItem(tr,i); local start=reaper.GetMediaItemInfo_Value(it,"D_POSITION")
      if pos>=start and pos<start+reaper.GetMediaItemInfo_Value(it,"D_LENGTH") then
        local tc=read_tc_generator(it)
        if tc and (tc.fps==24 or tc.fps==25 or tc.fps==30) and tc.drop==0 then
          local seconds=tc.start+(pos-start)*tc.rate
          if value and math.abs(value-seconds)>1/tc.fps then conflict=true end
          value=seconds;frame=tc.fps;label=seconds_to_tc(math.max(0,seconds)%86400,tc.fps)
        end
      end
    end end
  end
  local signature=(label and "TC" or "SYSTEM")..(playing and ":PLAY" or ":STOP")..(conflict and ":CONFLICT" or "")
  if signature~=clock_signature then clock_manual=false;clock_signature=signature end
  if cfg_bool("CLOCK_AUTO") and not clock_manual then clock_mode=label and "TC" or "SYSTEM" end
  tc_clock_active=label~=nil and playing and not conflict
  tc_clock_hint=conflict and "clock_conflict" or (label and "clock_tc" or "clock_missing")
  tc_clock_str=clock_mode=="SYSTEM" and os.date("%H:%M:%S") or (not conflict and label or "--:--:--:--")
end

function toggle_clock_mode()
  clock_manual=true
  clock_mode=clock_mode=="SYSTEM" and "TC" or "SYSTEM"
  reaper.SetExtState(UI_SECTION,"CLOCK_MODE",clock_mode,true); update_tc_clock()
end


-- =============================================================================
-- [13] CORE: CLICK
-- =============================================================================

function toggle_click()
  local tr=find_track_by_role("CLICK"); if not tr then return end
  set_mute(tr,get_mute(tr)==0 and 1 or 0)
end

function toggle_msc()
  local tr=find_track_by_role("MIDI_CTRL"); if not tr then return end
  set_mute(tr,get_mute(tr)==0 and 1 or 0)
end


-- Shared role mute operations for buttons, presets and Live mode.
function set_role_unmuted(role,on)
  local tr=find_track_by_role(role); if not tr then return end
  if on and (role=="SONG" or role=="LIVE") then
    local other=find_track_by_role(role=="SONG" and "LIVE" or "SONG")
    if other==tr then error(T("invalid_preset")) end
    if other then set_mute(other,1) end
  end
  set_mute(tr,on and 0 or 1)
end

function capture_role_mutes()
  local out={}
  for _,r in ipairs(DATA.TRACK_ROLE_ROWS) do local tr=find_track_by_role(r.key);if tr then out[#out+1]=r.key.."="..get_mute(tr) end end
  return table.concat(out,",")
end

function decode_mutes(text)
  local result={};for key,val in tostring(text):gmatch("([%w_]+)=([01])") do result[key]=tonumber(val) end
  if result.SONG==0 and result.LIVE==0 then error(T("invalid_preset")) end
  return result
end

function apply_mute_preset(text)
  local values=decode_mutes(text)
  for role,mute in pairs(values) do if mute==1 then local tr=find_track_by_role(role);if tr then set_mute(tr,1) end end end
  for role,mute in pairs(values) do if mute==0 then set_role_unmuted(role,true) end end
end

function save_custom_mutes()
  local value=capture_role_mutes();decode_mutes(value)
  CONFIG.CUSTOM_MUTES=value;cfg_set("CUSTOM_MUTES",value)
end

function preset_matches(text)
  if not text or text=="" then return false end
  local ok,values=pcall(decode_mutes,text);if not ok then return false end
  for role,mute in pairs(values) do local tr=find_track_by_role(role);if not tr or get_mute(tr)~=mute then return false end end
  return true
end


-- =============================================================================
-- [14] CORE: MARKERS
-- =============================================================================

function get_marker_group_by_id(id)
  id=tonumber(id) or 1
  for _,g in ipairs(MARKER_GROUPS) do if g.id==id then return g end end
  return MARKER_GROUPS[1]
end

function marker_group_color(group)
  group=group or MARKER_GROUPS[1]
  return reaper.ColorToNative(group.r,group.g,group.b)|0x1000000
end

function set_active_marker_group(id)
  active_marker_group_id=tonumber(id) or 1; marker_filter_mode="TYPE"
  reaper.SetExtState(SONGS_EXT,"ACTIVE_MARKER_GROUP_ID",tostring(active_marker_group_id),true)
  reaper.SetExtState(SONGS_EXT,"MARKER_FILTER_MODE",marker_filter_mode,true)
end

function set_marker_filter(mode)
  marker_filter_mode=mode or "TYPE"
  reaper.SetExtState(SONGS_EXT,"MARKER_FILTER_MODE",marker_filter_mode,true)
end

function add_cue_marker(group_id)
  local group=get_marker_group_by_id(group_id or active_marker_group_id)
  local cur=reaper.GetCursorPosition(); local _,nm,nr=reaper.CountProjectMarkers(0)
  local region_idx=nil
  for i=0,nm+nr-1 do
    local rv,isrgn,pos,rgnend,_,idx=reaper.EnumProjectMarkers(i)
    if rv and isrgn and cur>=pos and cur<rgnend then region_idx=idx; break end
  end
  if not region_idx then return end
  local base=(region_idx*1000)+((group.id or 1)*100); local used={}
  for i=0,nm+nr-1 do
    local rv,isrgn,_,_,_,idx=reaper.EnumProjectMarkers(i)
    if rv and not isrgn and idx and idx>base and idx<(base+100) then used[idx]=true end
  end
  local new_idx=nil; for k=1,99 do if not used[base+k] then new_idx=base+k; break end end
  if not new_idx then return end
  reaper.Undo_BeginBlock()
  reaper.AddProjectMarker2(0,false,cur,0,"",new_idx,marker_group_color(group))
  reaper.SetProjExtState(0,"HORPI_SHOWENGINE_MARKER_TYPES",tostring(new_idx),tostring(group.id))
  reaper.Undo_EndBlock("ShowEngine - Add "..mg_name(group).." Marker "..new_idx,-1)
  marker_page_message="Added "..mg_name(group).." marker #"..new_idx
  reaper.UpdateArrange()
end

function goto_marker(delta)
  local cur=reaper.GetCursorPosition(); local id,p,e=song_at_position(cur);if not id then return end
  local list={};local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do
    local rv,isrgn,pos,_,_,idx=reaper.EnumProjectMarkers(i)
    if rv and not isrgn and pos>=p and pos<e then
      local _,kind=reaper.GetProjExtState(0,"HORPI_SHOWENGINE_MARKER_TYPES",tostring(idx))
      if marker_filter_mode~="TYPE" or tonumber(kind)==active_marker_group_id then list[#list+1]=pos end
    end
  end
  table.sort(list)
  if delta>0 then for _,pos in ipairs(list) do if pos>cur+0.0001 then reaper.SetEditCurPos(pos,true,true);return end end
  else for i=#list,1,-1 do if list[i]<cur-0.0001 then reaper.SetEditCurPos(list[i],true,true);return end end end
  reaper.SetEditCurPos(p,true,true)
end


-- =============================================================================
-- [15] CORE: RULER LANES (Placeholder)
-- =============================================================================

function ensure_ruler_lanes()
  -- TODO: RULER_LANES_ENABLE config check
  -- TODO: GetSetProjectInfo_String("RULER_LANE_TYPE",...) to create lanes per marker group
  log_add("INFO","ensure_ruler_lanes: not yet active")
end


-- =============================================================================
-- [16] CORE: LIVE / CLEAN
-- =============================================================================

function update_layout_sizes()
  local scale=live_enabled and 1.5 or 1
  ROW_W_TOTAL=BASE_ROW_W*scale;CTRL_H=42*scale
  ROW1_BTN_W=(ROW_W_TOTAL-SPACING*3)/4
  BTN3_W=math.floor((ROW_W_TOTAL-SPACING*2)/3);BTN2_W=math.floor((ROW_W_TOTAL-SPACING)/2)
end

function leave_live_mode()
  if not live_enabled then return end
  local project_exists=false;local index=0
  repeat local project=reaper.EnumProjects(index,"");if project==live_project then project_exists=true;break end;index=index+1 until not project
  if project_exists then
    for i=0,reaper.CountTracks(live_project)-1 do
      local tr=reaper.GetTrack(live_project,i);local value=live_snapshot and live_snapshot[reaper.GetTrackGUID(tr)]
      if value~=nil then set_mute(tr,value) end
    end
  end
  live_enabled=false;live_snapshot=nil;live_project=nil;update_layout_sizes()
end

function toggle_live_mode()
  if live_enabled then leave_live_mode();return end
  if setlist_edit_mode or new_song_open or edit_song_open or setup_open then error(T("busy_edit")) end
  if CONFIG.LIVE_MUTES=="" then error(T("need_live_preset")) end
  decode_mutes(CONFIG.LIVE_MUTES)
  live_snapshot={};live_project=reaper.EnumProjects(-1,"")
  for i=0,reaper.CountTracks(0)-1 do local tr=reaper.GetTrack(0,i);live_snapshot[reaper.GetTrackGUID(tr)]=get_mute(tr) end
  apply_mute_preset(CONFIG.LIVE_MUTES);live_enabled=true;main_tab="HOME";update_layout_sizes()
end

function capture_pins()
  local ids={};for i=0,reaper.CountTracks(0)-1 do local tr=reaper.GetTrack(0,i)
    if reaper.GetMediaTrackInfo_Value(tr,"B_TCPPIN")==1 then ids[#ids+1]=reaper.GetTrackGUID(tr) end
  end
  return table.concat(ids,",")
end

function clean_pins()
  if not cfg_bool("CLEAN_PINS_SET") then error(T("snapshot_pins")) end
  local selected={};for guid in tostring(CONFIG.CLEAN_PINS):gmatch("{[^}]+}") do selected[guid]=true end
  with_song_undo("ShowEngine - Clean pins",function()
    for i=0,reaper.CountTracks(0)-1 do local tr=reaper.GetTrack(0,i)
      reaper.SetMediaTrackInfo_Value(tr,"B_TCPPIN",selected[reaper.GetTrackGUID(tr)] and 1 or 0)
    end
    reaper.TrackList_AdjustWindows(false)
  end)
end

function transport_go_stop()
  local playing=(reaper.GetPlayState() & 1)==1
  if playing then
    local id=song_at_position(reaper.GetPlayPosition()) or transport_song
    reaper.OnStopButton();if id then local p=get_song_region_by_index(id);if p then reaper.SetEditCurPos(p,true,false) end end
    transport_song=nil;transport_last_pos=nil
  else
    local id=song_at_position(reaper.GetCursorPosition());if not id then return end
    id=get_active_version(song_root(id));local p=get_song_region_by_index(id)
    reaper.SetEditCurPos(p,true,false);transport_song=id;transport_last_pos=p;reaper.OnPlayButton()
  end
end


-- =============================================================================
-- [17] CORE: STATUS / HEALTH (Placeholder)
-- =============================================================================

function status_check_quick()
  status_level=0;status_messages={}
  for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do
    if cfg_bool(row.enable) and not find_track_by_role(row.key) then
      status_level=1;status_messages[#status_messages+1]={level=1,msg=T("missing_track")..": "..tostring(CONFIG[row.name])}
    end
  end
end

function status_get_color()
  if status_level==2 then return C_RED end
  if status_level==1 then return C_YELL end
  return C_GREEN
end

function status_get_icon()
  if status_level==2 then return "❗" end
  if status_level==1 then return "⚠" end
  return "✓"
end

function run_health_check_report()
  status_check_quick();local lines={"ShowEngine v"..VERSION.plugin,""}
  for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do
    local tr=find_track_by_role(row.key)
    lines[#lines+1]=(not cfg_bool(row.enable) and "[--] " or (tr and "[OK] " or "[!!] "))..T(row.label_key)..": "..tostring(CONFIG[row.name])
  end
  local all=get_logical_song_order();local active=get_active_logical_order()
  lines[#lines+1]="Songs: "..#all.." / active: "..#active.." / inactive: "..(#all-#active)
  lines[#lines+1]="TC: "..T(tc_clock_hint);lines[#lines+1]="Live: "..tostring(live_enabled)
  lines[#lines+1]="JSFX / hardware routes / external components: "..T("hc_pending")
  health_check_report=table.concat(lines,"\n");health_check_open=true
end


-- =============================================================================
-- [18] CORE: SETUP / CONFIG
-- =============================================================================

function reset_setup_draft()
  setup_draft={}; for k,v in pairs(DEFAULT_CONFIG) do setup_draft[k]=CONFIG[k] or v end
end

CONFIG_CORE={}
function CONFIG_CORE.copy_config_to_draft()
  setup_draft=setup_draft or {}; for k,v in pairs(DEFAULT_CONFIG) do setup_draft[k]=CONFIG[k] or v end
end
function CONFIG_CORE.copy_draft_to_config()
  if not setup_draft then CONFIG_CORE.copy_config_to_draft() end
  for k,v in pairs(DEFAULT_CONFIG) do CONFIG[k]=setup_draft[k] or v end
end
function CONFIG_CORE.apply(close_after)
  CONFIG_CORE.copy_draft_to_config(); save_config_full()
  setup_message=close_after and "Saved." or "Applied."
  if close_after then setup_open=false end
end
function CONFIG_CORE.cancel()
  CONFIG_CORE.copy_config_to_draft(); setup_open=false
end

function apply_basic_track_routes()
  for _,r in ipairs(DATA.TRACK_ROLE_ROWS) do
    if cfg_bool(r.enable) then
      local tr=find_track_by_role(r.key)
      if tr and (r.key=="TC_MIDI" or r.key=="TC_SMPTE" or r.key=="MIDI_CTRL" or r.key=="VISUAL") then
        reaper.SetMediaTrackInfo_Value(tr,"B_MAINSEND",0)
      end
    end
  end
end

function check_region_end_behavior()
  if (reaper.GetPlayState() & 1)==0 then transport_last_pos=nil;return end
  local pos=reaper.GetPlayPosition();local current=song_at_position(pos)
  local behavior=live_enabled and "LIVE_NEXT" or CONFIG.REGION_END_BEHAVIOR
  if transport_song and transport_last_pos then
    local p,e=get_song_region_by_index(transport_song)
    if e and transport_last_pos<e and pos>=e and pos-transport_last_pos<1 then
      if behavior=="LIVE_NEXT" then
        local root=song_root(transport_song);reaper.OnStopButton()
        local order=get_active_logical_order();local target=nil
        for i,id in ipairs(order) do if id==root then target=order[i+1];break end end
        if target then local start=get_song_region_by_index(get_active_version(target));reaper.SetEditCurPos(start,true,false)
        else reaper.SetEditCurPos(e,true,false) end
        transport_song=nil;transport_last_pos=nil;return
      elseif behavior=="BACK_TO_START" then reaper.SetEditCurPos(p,true,true)
      elseif behavior=="NEXT_SONG" then
        local order=get_active_logical_order();for i,id in ipairs(order) do if id==song_root(transport_song) and order[i+1] then goto_index(order[i+1]);break end end
      end
    end
  end
  if current then transport_song=current end
  transport_last_pos=pos
end

ensure_runtime_project_setup = function()
  if not cfg_bool("AUTO_RUNTIME_SAFETY") then return end
  load_config_full(); apply_timebase_safety(); apply_basic_track_routes()
  if cfg_bool("SHOW_CONTROL_MASTER_OFF") then
    local tr_root=find_track_by_role("SHOW_ROOT")
    if tr_root then set_track_master_off_and_children(tr_root) end
    for _,role in ipairs({"MIDI_CTRL","TC_MIDI","TC_SMPTE","VISUAL"}) do
      local tr=find_track_by_role(role)
      if tr then reaper.SetMediaTrackInfo_Value(tr,"B_MAINSEND",0) end
    end
  end
end


-- =============================================================================
-- [19] CORE: TIMELINE HELPERS
-- =============================================================================

function split_items_at(p1,p2)
  for ti=0,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,ti)
    for ii=reaper.CountTrackMediaItems(tr)-1,0,-1 do
      local it=reaper.GetTrackMediaItem(tr,ii)
      local ipos=reaper.GetMediaItemInfo_Value(it,"D_POSITION")
      local iend=ipos+reaper.GetMediaItemInfo_Value(it,"D_LENGTH")
      if ipos<p1 and iend>p1+0.000001 then reaper.SplitMediaItem(it,p1) end
      if ipos<p2 and iend>p2+0.000001 then reaper.SplitMediaItem(it,p2) end
    end
  end
end

function delete_items_in(p1,p2)
  for ti=0,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,ti)
    for ii=reaper.CountTrackMediaItems(tr)-1,0,-1 do
      local it=reaper.GetTrackMediaItem(tr,ii)
      local ipos=reaper.GetMediaItemInfo_Value(it,"D_POSITION")
      local iend=ipos+reaper.GetMediaItemInfo_Value(it,"D_LENGTH")
      if ipos<p2-0.000001 and iend>p1+0.000001 then reaper.DeleteTrackMediaItem(tr,it) end
    end
  end
end

function move_items_in(p1,p2,delta)
  for ti=0,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,ti)
    for ii=0,reaper.CountTrackMediaItems(tr)-1 do
      local it=reaper.GetTrackMediaItem(tr,ii)
      local ipos=reaper.GetMediaItemInfo_Value(it,"D_POSITION")
      local iend=ipos+reaper.GetMediaItemInfo_Value(it,"D_LENGTH")
      if ipos>=p1-0.000001 and iend<=p2+0.000001 then
        reaper.SetMediaItemInfo_Value(it,"D_POSITION",ipos+delta)
      end
    end
  end
end

function move_markers_in(p1,p2,delta)
  local _,nm,nr=reaper.CountProjectMarkers(0); local marks={}
  for i=0,nm+nr-1 do
    local rv,isrgn,pos,rend,name,id=reaper.EnumProjectMarkers(i)
    if rv and id then marks[#marks+1]={isrgn=isrgn,pos=pos,rend=rend,name=name or "",id=id} end
  end
  for _,m in ipairs(marks) do
    if m.isrgn then
      if m.pos>=p1-0.000001 and m.rend<=p2+0.000001 then
        reaper.SetProjectMarker2(0,m.id,true,m.pos+delta,m.rend+delta,m.name)
      end
    else
      if m.pos>=p1-0.000001 and m.pos<=p2+0.000001 then
        reaper.SetProjectMarker2(0,m.id,false,m.pos+delta,0,m.name)
      end
    end
  end
end

function move_tempos_in(p1,p2,delta)
  local cnt=reaper.CountTempoTimeSigMarkers(0)
  for i=cnt-1,0,-1 do
    local rv,tpos,_,_,bpm,ts_num,ts_den,linear=reaper.GetTempoTimeSigMarker(0,i)
    if rv and tpos>=p1-0.000001 and tpos<p2-0.000001 then
      reaper.SetTempoTimeSigMarker(0,i,tpos+delta,-1,-1,bpm,ts_num,ts_den,linear)
    end
  end
end

function delete_tempos_in(p1,p2)
  local cnt=reaper.CountTempoTimeSigMarkers(0)
  for i=cnt-1,0,-1 do
    local rv,tpos=reaper.GetTempoTimeSigMarker(0,i)
    if rv and tpos>=p1-0.000001 and tpos<p2-0.000001 then reaper.DeleteTempoTimeSigMarker(0,i) end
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
          configure_tc_item(it,tc_sec,tr_name==TRACK_TC_SMPTE and 0 or 2)
        end
      end
    end
  end
end


-- =============================================================================
-- [20] CORE: REORDER / DELETE
-- =============================================================================

function clear_reorder()
  reorder_sel={}; reorder_order={}; last_reorder_click_idx=nil; last_reorder_click_time=0
end
function clear_delete() delete_sel={}; delete_order={} end

function toggle_pick(map,order,idx)
  if map[idx] then
    map[idx]=nil; local new={}
    for _,v in ipairs(order) do if v~=idx then new[#new+1]=v end end; return new
  else map[idx]=true; order[#order+1]=idx; return order end
end

function apply_reorder()
  local picked={};local result={}
  for _,id in ipairs(reorder_order) do if not picked[id] then result[#result+1]=id;picked[id]=true end end
  for _,id in ipairs(get_logical_song_order()) do if not picked[id] then result[#result+1]=id end end
  save_logical_song_order(result)
end

function delete_selected_songs()
  local selected={};local remove={}
  for _,song in ipairs(get_song_regions_sorted()) do
    if delete_sel[song_root(song.id)] then selected[#selected+1]=song;remove[song_root(song.id)]=true end
  end
  if #selected==0 then return end
  for _,song in ipairs(selected) do
    for _,other in ipairs(get_song_regions_sorted()) do
      if other.id~=song.id and other.pos<song.rgnend and other.rgnend>song.pos then error("Overlapping regions cannot be deleted") end
    end
  end
  table.sort(selected,function(a,b) return a.pos>b.pos end)
  for i=1,#selected-1 do if selected[i+1].rgnend>selected[i].pos then error("Overlapping regions cannot be deleted together") end end
  local order={};for _,id in ipairs(get_logical_song_order()) do if not remove[id] then order[#order+1]=id end end
  local ts,te=reaper.GetSet_LoopTimeRange(false,false,0,0,false)
  local ls,le=reaper.GetSet_LoopTimeRange(false,true,0,0,false)
  local ok,err=xpcall(function()
    with_song_undo("ShowEngine - Delete Song(s), close exact duration",function()
      for _,song in ipairs(selected) do
        reaper.DeleteProjectMarker(0,song.id,true)
        reaper.GetSet_LoopTimeRange(true,false,song.pos,song.rgnend,false)
        reaper.Main_OnCommand(40201,0)
      end
      save_logical_song_order(order);sync_all_song_metadata()
    end)
  end,debug.traceback)
  reaper.GetSet_LoopTimeRange(true,false,ts,te,false);reaper.GetSet_LoopTimeRange(true,true,ls,le,false)
  if not ok then error(err,0) end
end


function begin_setlist_edit()
  local order=get_logical_song_order();local passive=get_passive_song_set()
  setlist_draft={order=order,passive=passive,versions=copy_table(active_version)}
  setlist_draft.original=copy_table(setlist_draft)
  setlist_edit_mode=true;setlist_sub_mode="";clear_reorder();clear_delete()
end

function cancel_setlist_edit()
  setlist_draft=nil;setlist_edit_mode=false;setlist_sub_mode="";clear_reorder();clear_delete()
end

function setlist_changes()
  if not setlist_draft then return {} end
  local out={};local d=setlist_draft
  if #reorder_order>0 then out[#out+1]="reorder" end
  local function differs(a,b) for k,v in pairs(a) do if (v or false)~=(b[k] or false) then return true end end;for k,v in pairs(b) do if (v or false)~=(a[k] or false) then return true end end end
  if differs(d.passive,d.original.passive) then out[#out+1]="active" end
  if differs(d.versions,d.original.versions) then out[#out+1]="version" end
  if #delete_order>0 then out[#out+1]="delete" end
  return out
end

function save_setlist_edit()
  if not setlist_draft then return end
  if reaper.GetPlayState()~=0 then error(T("stop_before_edit")) end
  apply_reorder();local d=setlist_draft
  -- Deletion is executed once at Save, never while previewing.
  if #delete_order>0 then delete_selected_songs() end
  setlist_draft=nil
  save_logical_song_order(d.order);save_passive_song_set(d.passive)
  for id,version in pairs(d.versions) do if get_song_region_by_index(id) then set_active_version(id,version) end end
  cancel_setlist_edit()
end


-- =============================================================================
-- [21] CORE: BPM DETECT (Placeholder)
-- =============================================================================
-- TODO: detect_bpm_from_item(item) — select item, run BPM detect action, read result
function detect_bpm_from_item(item)
  log_add("INFO","BPM detect: not yet implemented"); return nil
end


-- =============================================================================
-- [22] CORE: EXPORT (Placeholder)
-- =============================================================================

function run_export()
  -- TODO: HTML/CSV/XML export engine using EXPORT_* config
  log_add("INFO","Export engine: not yet implemented")
  reaper.ShowMessageBox("Export engine coming soon.","ShowEngine",0)
end

function run_cuecollab_export()
  -- TODO: iterate song regions, scan MIDI items in MIDI_CTRL track
  -- calculate TC = song_tc_start + (midi_item_pos - region_start)
  -- format as CueCollab-compatible CSV using CUECOLLAB_* config
  log_add("INFO","CueCollab export: not yet implemented")
end


-- =============================================================================
-- [23] CORE: CREATE / EDIT SONG
-- =============================================================================

function prefill_next_song_fields(keep_settings)
  local idx=song_slot();ns_name="Song "..idx;ns_tc=default_tc_for_index(idx)
  ns_imports={};ns_import_signature="";ns_length_mode="custom";version_source=nil
  if not keep_settings then
    ns_bpm=CONFIG.DEFAULT_BPM or "120";ns_len=format_duration((tonumber(CONFIG.SONG_LEN_MIN) or 5)*60)
    ns_basis=CONFIG.DEFAULT_BASIS or "1/4";ns_ts=CONFIG.DEFAULT_CLICK or NS_DEF_TS;ns_fps=CONFIG.DEFAULT_FPS or "25"
    ns_tc_on=NS_DEF_TC_ON;ns_midi_on=true;ns_bpm_on=true;ns_click_on=NS_DEF_CLICK_ON
  end
  ns_manual_len=ns_len
end

function save_ns_defaults()
  CONFIG.DEFAULT_BPM=ns_bpm;CONFIG.DEFAULT_BASIS=ns_basis;CONFIG.DEFAULT_FPS=ns_fps
  if ns_length_mode~="import" and parse_duration(ns_len) then CONFIG.SONG_LEN_MIN=tostring(parse_duration(ns_len)/60) end
  for _,key in ipairs({"DEFAULT_BPM","DEFAULT_BASIS","DEFAULT_FPS","SONG_LEN_MIN"}) do cfg_set(key,CONFIG[key]) end
  reaper.SetExtState(SONGS_EXT,"NS_TC_ON",bool_to_flag(ns_tc_on),true)
  reaper.SetExtState(SONGS_EXT,"NS_BPM_ON",bool_to_flag(ns_bpm_on),true)
  reaper.SetExtState(SONGS_EXT,"NS_CLICK_ON",bool_to_flag(ns_click_on),true)
  reaper.SetExtState(SONGS_EXT,"NS_TS",ns_ts or "4/4",true)
  NS_DEF_TC_ON=ns_tc_on; NS_DEF_BPM_ON=ns_bpm_on; NS_DEF_CLICK_ON=ns_click_on; NS_DEF_TS=ns_ts or "4/4"
end

function open_new_song_dialog() prefill_next_song_fields(false); new_song_open=true end

function get_best_edit_idx()
  local cur=reaper.GetCursorPosition(); local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do
    local rv,isrgn,pos,rend,_,id=reaper.EnumProjectMarkers(i)
    if rv and isrgn and cur>=pos and cur<rend then return id end
  end
  local songs=get_song_regions_sorted(); return #songs>0 and songs[1].id or nil
end

function open_edit_song_dialog()
  local idx=get_best_edit_idx(); if not idx then return end
  es_song_idx=idx
  local pos,rend,name=get_song_region_by_index(idx); if not pos then return end
  es_region_start=pos; es_region_end=rend or pos
  local vals=read_song_core_values(pos,idx,name)
  es_name=strip_song_prefix(vals.name or ""); es_bpm=vals.bpm or ""
  es_tc=vals.tc or ""; es_ts=vals.time_signature or "4/4"; es_fps=vals.fps or "25"
  es_has_bpm=vals.has_bpm; es_has_tc=vals.has_tc; es_has_click=vals.has_click
  es_version_note=song_get_version_note(idx)
  es_note=get_meta(meta_key(idx,"NOTE"),""); es_imports={}
  es_midi_on=find_track_item_at_pos(TRACK_TC_MIDI,pos)~=nil
  version_source=nil
  edit_song_open=true
end

function load_edit_song_by_index(idx)
  if not idx then return end; local old=reaper.GetCursorPosition()
  goto_index(idx); open_edit_song_dialog(); reaper.SetEditCurPos(old,false,false)
end

function edit_song_step(delta)
  if not es_song_idx then return end; local order=get_active_logical_order()
  for i,idx in ipairs(order) do
    if idx==song_root(es_song_idx) then if order[i+delta] then load_edit_song_by_index(order[i+delta]) end; return end
  end
end

function apply_edit_song()
  if reaper.GetPlayState()~=0 then error(T("stop_before_edit")) end
  if not es_song_idx then return end
  local pos,rend=get_song_region_by_index(es_song_idx)
  if not pos or pos~=es_region_start or rend~=es_region_end then error(T("song_changed")) end
  if es_imports.TC_SMPTE and not es_has_tc then error(T("tc_off_import")) end
  if es_has_tc and not parse_tc_to_seconds(es_tc,fps_label_to_number(es_fps)) then error(T("invalid_tc")) end
  local imports=import_entries(es_imports);validate_song_imports(imports,pos,rend)
  with_song_undo("ShowEngine - Edit Song "..es_song_idx,function()
    local name=normalize_song_name(es_song_idx,trim(es_name))
    reaper.SetProjectMarker2(0,es_song_idx,true,pos,rend,name)
    local _,nm,nr=reaper.CountProjectMarkers(0)
    for i=0,nm+nr-1 do local ok,region,p,_,_,id=reaper.EnumProjectMarkers(i)
      if ok and not region and id==es_song_idx and math.abs(p-pos)<0.0005 then reaper.SetProjectMarker2(0,id,false,p,0,name) end
    end
    apply_song_imports(imports,pos,rend)
    sync_song_generators(pos,rend-pos,es_has_tc,es_midi_on,es_has_click,es_imports,es_tc,es_fps)
    set_meta(meta_key(es_song_idx,"NOTE"),es_note);set_meta(meta_key(es_song_idx,"VERSION_NOTE"),es_version_note)
    sync_song_metadata(es_song_idx,pos,trim(es_name))
  end)
  es_imports={}
end

function create_song_from_dialog()
  if reaper.GetPlayState()~=0 then error(T("stop_before_edit")) end
  refresh_import_length()
  local idx,pos=song_slot();local length=parse_duration(ns_len)
  if ns_length_mode=="import" then
    length=0;for _,path in pairs(ns_imports) do length=math.max(length,valid_media_length(path) or 0) end
  end
  if not length or length<=0 then error(T("length_error")) end
  if ns_imports.TC_SMPTE and not ns_tc_on then error(T("tc_off_import")) end
  local bpm=bpm_quarter_value(ns_bpm,ns_basis)
  if ns_bpm_on and (not bpm or bpm<=0 or bpm>960) then error(T("invalid_bpm")) end
  if ns_tc_on and not parse_tc_to_seconds(ns_tc,fps_label_to_number(ns_fps)) then error(T("invalid_tc")) end
  local imports=import_entries(ns_imports);validate_song_imports(imports,pos,pos+length)
  with_song_undo("ShowEngine - Create Song "..idx,function()
    local name=normalize_song_name(idx,trim(ns_name))
    reaper.AddProjectMarker2(0,true,pos,pos+length,name,idx,0)
    reaper.AddProjectMarker2(0,false,pos,0,name,idx,0)
    if ns_bpm_on then local n,d=parse_time_signature(ns_ts);add_or_set_tempo(pos,bpm,n,d) end
    apply_song_imports(imports,pos,pos+length)
    sync_song_generators(pos,length,ns_tc_on,ns_midi_on,ns_click_on,ns_imports,ns_tc,ns_fps)
    song_set_version_meta(idx,0,1,"");set_meta(meta_key(idx,"VERSION_NAME"),T("default_version"))
    set_meta(meta_key(idx,"BPM_BASIS"),ns_basis);sync_song_metadata(idx,pos,trim(ns_name))
    save_logical_song_order(get_logical_song_order())
  end)
end

function create_version_dialog(source_idx)
  if not source_idx then return end
  version_source=source_idx;version_name="";version_note="";version_copy={}
  for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do version_copy[row.key]=true end
  version_copy.MARKERS=true;version_copy.TEMPO=true;version_copy.OTHER=true
end


function create_song_version()
  if reaper.GetPlayState()~=0 then error(T("stop_before_edit")) end
  local source=version_source;if not source then return end
  local start,finish,name=get_song_region_by_index(source);if not start then error("Source song missing") end
  local idx,pos=song_slot();local offset=pos-start;local items={};local markers={};local tempos={}
  local role_tracks={}
  for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do local tr=find_track_by_role(row.key);if tr then role_tracks[tr]=row.key end end
  for t=0,reaper.CountTracks(0)-1 do
    local track=reaper.GetTrack(0,t);local role=role_tracks[track];local parent=reaper.GetParentTrack(track)
    while not role and parent do role=role_tracks[parent];parent=reaper.GetParentTrack(parent) end
    if version_copy[role or "OTHER"] then
      for i=0,reaper.CountTrackMediaItems(track)-1 do
        local item=reaper.GetTrackMediaItem(track,i);local p=reaper.GetMediaItemInfo_Value(item,"D_POSITION");local e=p+reaper.GetMediaItemInfo_Value(item,"D_LENGTH")
        if p<finish-0.000001 and e>start+0.000001 then
          if p<start-0.000001 or e>finish+0.000001 then error(T("unsupported_copy")) end
          local ok,chunk=reaper.GetItemStateChunk(item,"",false);if not ok then error("Could not read source item") end
          -- Give each copy new item/take/FX and MIDI pool identities; source remains untouched.
          for _,key in ipairs({"GUID","IGUID","FXID","POOLEDEVTS"}) do
            chunk=chunk:gsub("(\n%s*"..key.."%s+){[^}]+}",function(prefix) return prefix..reaper.genGuid() end)
          end
          items[#items+1]={track=track,chunk=chunk,pos=p+offset}
        end
      end
    end
  end
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do local ok,region,p,_,label,id,color=reaper.EnumProjectMarkers3(0,i)
    if ok and not region and p>=start and p<finish and id~=source and version_copy.MARKERS then local _,kind=reaper.GetProjExtState(0,"HORPI_SHOWENGINE_MARKER_TYPES",tostring(id));markers[#markers+1]={p+offset,label,color,kind} end
  end
  if version_copy.TEMPO then
    for i=0,reaper.CountTempoTimeSigMarkers(0)-1 do
      local ok,p,_,_,bpm,n,d,linear=reaper.GetTempoTimeSigMarker(0,i)
      if ok and p>=start and p<finish then tempos[#tempos+1]={p+offset,bpm,n,d,linear} end
    end
    if #tempos==0 or tempos[1][1]>pos then
      local n,d,bpm=reaper.TimeMap_GetTimeSigAtTime(0,start);table.insert(tempos,1,{pos,bpm,n,d,false})
    end
  end
  local root=song_root(source);local number=1
  for _,id in ipairs(get_versions_of_song(root)) do number=math.max(number,song_get_version_num(id)+1) end
  with_song_undo("ShowEngine - New Version "..idx,function()
    local label=normalize_song_name(idx,strip_song_prefix(name))
    reaper.AddProjectMarker2(0,true,pos,pos+finish-start,label,idx,0);reaper.AddProjectMarker2(0,false,pos,0,label,idx,0)
    for _,data in ipairs(items) do
      local item=reaper.AddMediaItemToTrack(data.track)
      if not reaper.SetItemStateChunk(item,data.chunk,false) then reaper.DeleteTrackMediaItem(data.track,item);error("Could not copy item; undo this operation") end
      reaper.SetMediaItemInfo_Value(item,"D_POSITION",data.pos)
    end
    for _,m in ipairs(markers) do
      local marker_id=reaper.AddProjectMarker2(0,false,m[1],0,m[2],-1,m[3])
      if m[4]~="" then reaper.SetProjExtState(0,"HORPI_SHOWENGINE_MARKER_TYPES",tostring(marker_id),m[4]) end
    end
    for _,t in ipairs(tempos) do reaper.SetTempoTimeSigMarker(0,-1,t[1],-1,-1,t[2],t[3],t[4],t[5]) end
    song_set_version_meta(idx,root,number,version_note)
    set_meta(meta_key(idx,"VERSION_NAME"),trim(version_name)~="" and version_name or tostring(number))
    set_meta(meta_key(idx,"NOTE"),es_note);sync_song_metadata(idx,pos,strip_song_prefix(name))
  end)
  version_source=nil
end

-- =============================================================================
-- [24] GUI COMPONENTS
-- ALL dropdowns = ImGui_Combo. No popup buttons for lists.
-- =============================================================================

push_button_color = function(bg)
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_Button(),       bg)
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_ButtonHovered(),bg)
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_ButtonActive(), bg)
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_Text(),         bg==C_INPUT and C_TEXT_LIGHT or C_TEXT)
end
pop_button_color = function() reaper.ImGui_PopStyleColor(ctx,4) end

function btn(label,bg,w,h,action,action_label)
  push_button_color(bg); local pressed=reaper.ImGui_Button(ctx,label,w,h); pop_button_color()
  if pressed and action then safe_call(action,action_label or label) end; return pressed
end

function sd_bool(key) return tostring(setup_draft[key] or "0")=="1" end
function sd_str(key)  return tostring(setup_draft[key] or "") end

function cell_checkbox(key,cell_w)
  local v=sd_bool(key)
  if cell_w and cell_w>0 then
    local x=reaper.ImGui_GetCursorPosX(ctx)
    reaper.ImGui_SetCursorPosX(ctx,x+math.max(0,(cell_w-18)/2))
  end
  local changed,new_v=reaper.ImGui_Checkbox(ctx,"##"..key,v)
  if changed then setup_draft[key]=new_v and "1" or "0" end; return changed
end

function cell_input(key,width)
  reaper.ImGui_SetNextItemWidth(ctx,width or 120)
  local changed,val=reaper.ImGui_InputText(ctx,"##"..key,sd_str(key),256)
  if changed then setup_draft[key]=val end; return changed
end

function cell_combo(key,options,width)
  local current=sd_str(key); local idx=data_combo_idx(options,current,0)
  reaper.ImGui_SetNextItemWidth(ctx,width or 120)
  local changed,new_idx=reaper.ImGui_Combo(ctx,"##combo_"..key,idx,table.concat(options,"\0").."\0\0")
  if changed and options[new_idx+1] then setup_draft[key]=options[new_idx+1] end; return changed
end

function cell_color_swatch(color_key,swatch_w)
  local raw=sd_str(color_key); local r,g,b=raw:match("^(%d+),(%d+),(%d+)$")
  r,g,b=tonumber(r) or 128,tonumber(g) or 128,tonumber(b) or 128
  push_button_color(col(r,g,b,255))
  local clicked=reaper.ImGui_Button(ctx,"##sw_"..color_key,swatch_w or SCOL.MK_COL_W,0)
  pop_button_color()
  if clicked then reaper.ImGui_OpenPopup(ctx,"cp_"..color_key) end
  if reaper.ImGui_BeginPopup(ctx,"cp_"..color_key) then
    local row_count=0
    for _,preset in ipairs(DATA.MARKER_COLOR_PRESETS) do
      local pr,pg,pb=preset[2],preset[3],preset[4]
      push_button_color(col(pr,pg,pb,255))
      if reaper.ImGui_Button(ctx,preset[1].."##cp_"..color_key.."_"..preset[1],58,0) then
        setup_draft[color_key]=string.format("%d,%d,%d",pr,pg,pb)
        reaper.ImGui_CloseCurrentPopup(ctx)
      end
      pop_button_color(); row_count=row_count+1
      if row_count%4~=0 then reaper.ImGui_SameLine(ctx) end
    end
    reaper.ImGui_EndPopup(ctx)
  end
end

function row_track_role(r)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,T(r.label_key))
  reaper.ImGui_TableSetColumnIndex(ctx,1)
  if r.enable and r.enable~="" then cell_checkbox(r.enable,SCOL.USED_W) end
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  if r.auto and r.auto~="" then cell_checkbox(r.auto,SCOL.AUTO_W) end
  reaper.ImGui_TableSetColumnIndex(ctx,3); cell_input(r.name,SCOL.NAME_W)
  reaper.ImGui_TableSetColumnIndex(ctx,4); cell_combo(r.route,DATA.ROUTE_OPTIONS,SCOL.ROUTE_W)
end

function row_3col_input(label,key,width)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,"")
  reaper.ImGui_TableSetColumnIndex(ctx,2); cell_input(key,width or SCOL.CREATE_VAL)
end

function row_3col_check(label,key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,"")
  reaper.ImGui_TableSetColumnIndex(ctx,2); cell_checkbox(key,0)
end

function row_3col_combo(label,key,options,width)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,"")
  reaper.ImGui_TableSetColumnIndex(ctx,2); cell_combo(key,options,width or SCOL.CREATE_VAL)
end

function row_show_data(label,key,default_val)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1)
  reaper.ImGui_SetNextItemWidth(ctx,-30); cell_input(key,-30)
  reaper.ImGui_SameLine(ctx)
  push_button_color(C_GREY)
  if reaper.ImGui_Button(ctx,T("bs_reset").."##r_"..key,24,0) then
    setup_draft[key]=default_val or DEFAULT_CONFIG[key] or ""
  end; pop_button_color()
end

function row_export_include(label,track_key,marker_key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1); cell_checkbox(track_key, SCOL.EXPORT_INC_W)
  reaper.ImGui_TableSetColumnIndex(ctx,2); cell_checkbox(marker_key,SCOL.EXPORT_INC_W)
end

function row_browse_folder(label,key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1)
  push_button_color(C_BLUE)
  if reaper.ImGui_Button(ctx,T("ex_browse").."##br_"..key,60,0) then
    if HAS_SWS then
      local ok,folder=reaper.JS_Dialog_BrowseForFolder("Select folder",sd_str(key))
      if ok and folder and folder~="" then setup_draft[key]=folder end
    else setup_draft[key]=reaper.GetProjectPath("") or "" end
  end; pop_button_color()
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  local p=sd_str(key); if #p>38 then p="…"..p:sub(-37) end
  reaper.ImGui_Text(ctx,p~="" and p or "(not set)")
end

function row_marker_config(g)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,tostring(g.id))
  reaper.ImGui_TableSetColumnIndex(ctx,1); cell_checkbox("MARKER_SETUP_ENABLE_"..g.key,SCOL.MK_EN_W)
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  if g.key=="CUSTOM" then cell_input("MARKER_SETUP_NAME_CUSTOM",SCOL.MK_TYPE_W)
  else reaper.ImGui_Text(ctx,T(g.name_key)) end
  reaper.ImGui_TableSetColumnIndex(ctx,3); cell_color_swatch("MARKER_SETUP_COLOR_"..g.key,SCOL.MK_COL_W)
  reaper.ImGui_TableSetColumnIndex(ctx,4); cell_input("MARKER_SETUP_HOTKEY_"..g.key,SCOL.MK_HK_W)
end

function row_adv_rule(label,key)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,"")
  reaper.ImGui_TableSetColumnIndex(ctx,2); cell_combo(key,DATA.ADVANCED_RULE_OPTIONS,SCOL.ADV_CUR)
end

function draw_palette_preview(theme_name)
  local pal=DATA.PALETTES[theme_name] or DATA.PALETTES["Horpi"]
  for i,c in ipairs(pal) do
    push_button_color(col(c[1],c[2],c[3],255))
    reaper.ImGui_Button(ctx,"##pal_"..i,28,16); pop_button_color()
    if i<#pal then reaper.ImGui_SameLine(ctx) end
  end
end

function header_row(cols)
  local tflags=reaper.ImGui_TableRowFlags_Headers and reaper.ImGui_TableRowFlags_Headers() or 0
  reaper.ImGui_TableNextRow(ctx,tflags,20)
  for i,label in ipairs(cols) do reaper.ImGui_TableSetColumnIndex(ctx,i-1); reaper.ImGui_Text(ctx,label) end
end

function section_divider()
  reaper.ImGui_Dummy(ctx,0,3); reaper.ImGui_Separator(ctx); reaper.ImGui_Dummy(ctx,0,3)
end

function draw_setup_tabs()
  local tab_w=math.floor((ROW_W_TOTAL-(SPACING*(#DATA.SETUP_TABS-1)))/#DATA.SETUP_TABS)
  for i,tab in ipairs(DATA.SETUP_TABS) do
    push_button_color(setup_page==tab.key and C_CYAN or C_BLUE)
    if reaper.ImGui_Button(ctx,T(tab.label_key).."##stab_"..tab.key,tab_w,24) then setup_page=tab.key end
    pop_button_color()
    if i<#DATA.SETUP_TABS then reaper.ImGui_SameLine(ctx) end
  end
end

function file_btn(current_path,id,width)
  local label=(current_path~="") and T("media_clear") or T("media_pick")
  return reaper.ImGui_Button(ctx,label.."##"..id,width or 72,0)
end

function draw_import_field(path,id,width,title)
  path=path or ""
  push_button_color(path~="" and C_CYAN or C_BLUE)
  if file_btn(path,id,width) then
    if path~="" then path="" else path=browse_file(title) or "" end
  end
  pop_button_color()
  if path~="" and reaper.ImGui_IsItemHovered(ctx) then
    reaper.ImGui_BeginTooltip(ctx); reaper.ImGui_Text(ctx,path); reaper.ImGui_EndTooltip(ctx)
  end
  return path
end

function draw_role_mute(role,label)
  local tr=find_track_by_role(role);local on=tr and get_mute(tr)==0
  if not tr then reaper.ImGui_BeginDisabled(ctx) end
  btn(T(label),not tr and C_GREY or (on and C_CYAN or C_BLUE),ROW1_BTN_W,CTRL_H,function() set_role_unmuted(role,not on) end)
  if not tr then reaper.ImGui_EndDisabled(ctx) end
end

function fitted_text(text,width)
  text=tostring(text or ""):gsub("[\r\n]"," ")
  local original=text
  while #text>0 and reaper.ImGui_CalcTextSize(ctx,text)>width do
    local p=utf8.offset(text,-1); text=text:sub(1,(p or 1)-1)
  end
  if text~=original then
    while #text>0 and reaper.ImGui_CalcTextSize(ctx,text.."…")>width do
      local p=utf8.offset(text,-1); text=text:sub(1,(p or 1)-1)
    end
    text=text.."…"
  end
  return text,original
end

function info_line(text,width,color,id)
  local short,full=fitted_text(text,width-8)
  push_button_color(color)
  reaper.ImGui_Button(ctx,short.."##"..id,width,18)
  pop_button_color()
  if short~=full and reaper.ImGui_IsItemHovered(ctx) then
    reaper.ImGui_BeginTooltip(ctx); reaper.ImGui_Text(ctx,full); reaper.ImGui_EndTooltip(ctx)
  end
end

function draw_show_info()
  local show={CONFIG.SHOW_BAND_NAME,CONFIG.SHOW_VENUE,CONFIG.SHOW_DATE,CONFIG.SHOW_VERSION}
  local quarter=(ROW_W_TOTAL-SPACING*3)/4
  for i,text in ipairs(show) do info_line(text,quarter,C_BLUE,"show_"..i);if i<4 then reaper.ImGui_SameLine(ctx) end end
  local prev,current,next_song=get_show_song_context();local ids={prev,current,next_song}
  local x,y=reaper.ImGui_GetCursorPos(ctx);local go=74*(live_enabled and 1.5 or 1)
  local h=28*(live_enabled and 1.5 or 1);local width=(ROW_W_TOTAL-go-SPACING*3)/3
  btn(T((reaper.GetPlayState() & 1)==1 and "stop" or "go"), (reaper.GetPlayState() & 1)==1 and C_RED or C_GREEN,go,go,transport_go_stop)
  for i=1,3 do
    reaper.ImGui_SetCursorPos(ctx,x+go+SPACING+(i-1)*(width+SPACING),y+(i==2 and 0 or h/2))
    local name=ids[i] and strip_song_prefix(get_name_for_index(ids[i])) or ""
    btn(fitted_text(name,width-8).."##context_"..i,i==1 and C_PREVIOUS or (i==2 and C_CYAN or C_BLUE),width,h)
    if name~="" and reaper.ImGui_IsItemHovered(ctx) then reaper.ImGui_BeginTooltip(ctx);reaper.ImGui_Text(ctx,name);reaper.ImGui_EndTooltip(ctx) end
  end
  local nav=(ROW_W_TOTAL-go-SPACING*2)/2
  reaper.ImGui_SetCursorPos(ctx,x+go+SPACING,y+h*1.5+SPACING)
  btn(T("btn_prev"),C_BLUE,nav,go-h*1.5-SPACING,prev_region);reaper.ImGui_SameLine(ctx)
  btn(T("btn_next"),C_BLUE,nav,go-h*1.5-SPACING,next_region)
  reaper.ImGui_SetCursorPos(ctx,x,y+go+SPACING);reaper.ImGui_Separator(ctx)
end

function begin_table(id,col_count,...)
  local widths={...}
  if not reaper.ImGui_BeginTable(ctx,id,col_count,reaper.ImGui_TableFlags_SizingFixedFit()) then return false end
  local cf=reaper.ImGui_TableColumnFlags_WidthFixed()
  for _,w in ipairs(widths) do reaper.ImGui_TableSetupColumn(ctx,"",cf,w) end
  return true
end


function dialog_text(label,id,value)
  reaper.ImGui_Text(ctx,label);reaper.ImGui_SameLine(ctx,100);reaper.ImGui_SetNextItemWidth(ctx,-1)
  local _,result=reaper.ImGui_InputText(ctx,"##"..id,value);return result
end

function compact_combo(id,value,choices,width,allow_custom)
  local list={};local selected=0;local found=false
  for i,v in ipairs(choices) do list[i]=v;if v==value then selected=i-1;found=true end end
  if allow_custom then list[#list+1]=T("custom");if not found then selected=#list-1 end end
  reaper.ImGui_SetNextItemWidth(ctx,width)
  local changed,index=reaper.ImGui_Combo(ctx,"##"..id,selected,table.concat(list,"\0").."\0\0")
  if changed then
    if allow_custom and index==#list-1 then
      local ok,text=reaper.GetUserInputs(T("custom"),1,id..":",value);if ok then return text end
    else return list[index+1] end
  end
  return value
end

function draw_timecode_fields(edit)
  local id=edit and "es" or "ns";local tc=edit and es_tc or ns_tc;local fps=edit and es_fps or ns_fps
  local midi=edit and es_midi_on or (not edit and ns_midi_on)
  reaper.ImGui_Text(ctx,T("ns_timecode"));reaper.ImGui_SameLine(ctx,82)
  reaper.ImGui_SetNextItemWidth(ctx,116);local _,text=reaper.ImGui_InputText(ctx,"##"..id.."_tc",tc)
  reaper.ImGui_SameLine(ctx);reaper.ImGui_Text(ctx,T("fps"));reaper.ImGui_SameLine(ctx)
  fps=compact_combo(id.."_fps",fps,DATA.FPS_OPTIONS,62,false)
  reaper.ImGui_SameLine(ctx);reaper.ImGui_Text(ctx,T("midi"));reaper.ImGui_SameLine(ctx)
  local _,on=reaper.ImGui_Checkbox(ctx,"##"..id.."_midi",midi)
  if edit then es_tc=text;es_fps=fps;es_midi_on=on else ns_tc=text;ns_fps=fps;ns_midi_on=on end
end

function draw_import_matrix(selection,edit)
  local width=(DIALOG_W-16-SPACING*6)/7;local prefix=edit and "es" or "ns"
  for row=1,3 do
    for i,role in ipairs(DATA.IMPORT_ROLES) do
      local track=find_track_by_role(role);local path=selection[role];local valid=path and preview_media_length(path)
      local enabled=role_enabled(role)
      local generated=role=="TC_SMPTE" or role=="CLICK"
      local on=enabled
      if role=="TC_SMPTE" then on=edit and es_has_tc or (not edit and ns_tc_on)
      elseif role=="CLICK" then on=edit and es_has_click or (not edit and ns_click_on) end
      local id=prefix.."_"..role
      if row==1 then btn(DATA.IMPORT_LABELS[i].."##name_"..id,C_INPUT,width,20)
      elseif row==2 then
        local color=not on and C_RED or (track and (not path or valid) and C_GREEN or C_YELL)
        if btn((on and "✓" or "").."##state_"..id,color,width,22) and generated then
          if role=="TC_SMPTE" then if edit then es_has_tc=not on else ns_tc_on=not on end
          else if edit then es_has_click=not on else ns_click_on=not on end end
        end
      else
        if btn("↓##import_"..id,path and (valid and C_CYAN or C_YELL) or C_INPUT,width,22) then
          safe_call(function()
            if role=="TC_SMPTE" and not on then error(T("tc_off_import")) end
            local file=browse_file(DATA.IMPORT_LABELS[i]);if file and file~="" then selection[role]=file end
          end,"Import")
        end
        if reaper.ImGui_IsItemClicked(ctx,1) then selection[role]=nil end
        if reaper.ImGui_IsItemHovered(ctx) then reaper.ImGui_BeginTooltip(ctx);reaper.ImGui_Text(ctx,(path or DATA.IMPORT_LABELS[i]).."\n"..T("file_clear"));reaper.ImGui_EndTooltip(ctx) end
      end
      if i<7 then reaper.ImGui_SameLine(ctx) end
    end
  end
  if selection.TC_SMPTE then reaper.ImGui_TextWrapped(ctx,T("tc_import_tip")) end
  if (edit and es_midi_on or not edit and ns_midi_on) then reaper.ImGui_TextWrapped(ctx,T("tc_mode_notice")) end
end

-- =============================================================================
-- [25] GUI PAGES
-- =============================================================================

-- ---- Health Check popup ----
function render_health_popup()
  if health_check_open then reaper.ImGui_OpenPopup(ctx,T("hc_title")) end
  local vis,open=reaper.ImGui_BeginPopupModal(ctx,T("hc_title"),true,reaper.ImGui_WindowFlags_AlwaysAutoResize())
  if vis then
    reaper.ImGui_Text(ctx,health_check_report or ""); reaper.ImGui_Separator(ctx)
    if reaper.ImGui_Button(ctx,T("hc_close"),120,0) then health_check_open=false; reaper.ImGui_CloseCurrentPopup(ctx) end
    reaper.ImGui_EndPopup(ctx)
  end
  if open==false then health_check_open=false end
end

-- ---- New Song modal ----
function render_new_song_modal()
  if not new_song_open then return end
  reaper.ImGui_SetNextWindowSize(ctx,DIALOG_W,0,reaper.ImGui_Cond_Always())
  local visible,open=reaper.ImGui_Begin(ctx,T("ns_title"),true,reaper.ImGui_WindowFlags_AlwaysAutoResize())
  new_song_open=open
  if visible then
    ns_name=dialog_text(T("ns_name"),"ns_name",ns_name)
    refresh_import_length()
    reaper.ImGui_Text(ctx,T("ns_length"));reaper.ImGui_SameLine(ctx)
    local options={};for _,v in ipairs(DATA.LENGTH_OPTIONS) do options[#options+1]=v end
    options[#options+1]=T("custom");options[#options+1]=T("song_length")
    local selected=ns_length_mode=="import" and #options-1 or #options-2
    if ns_length_mode=="preset" then for i,v in ipairs(DATA.LENGTH_OPTIONS) do if parse_duration(ns_len)==tonumber(v)*60 then selected=i-1 end end end
    if ns_length_mode=="import" then reaper.ImGui_BeginDisabled(ctx) end
    reaper.ImGui_SetNextItemWidth(ctx,65)
    local changed,index=reaper.ImGui_Combo(ctx,"##ns_length_mode",selected,table.concat(options,"\0").."\0\0")
    if changed and index<#DATA.LENGTH_OPTIONS then ns_length_mode="preset";ns_len=format_duration(tonumber(options[index+1])*60)
    elseif changed and index==#DATA.LENGTH_OPTIONS then ns_length_mode="custom" end
    if ns_length_mode=="import" then reaper.ImGui_EndDisabled(ctx) end
    reaper.ImGui_SameLine(ctx);reaper.ImGui_SetNextItemWidth(ctx,44)
    if ns_length_mode~="custom" then reaper.ImGui_BeginDisabled(ctx) end
    local _,length=reaper.ImGui_InputText(ctx,"##ns_length_value",ns_len);ns_len=length
    if ns_length_mode~="custom" then reaper.ImGui_EndDisabled(ctx) end
    reaper.ImGui_SameLine(ctx);reaper.ImGui_Text(ctx,"BPM");reaper.ImGui_SameLine(ctx)
    ns_bpm=compact_combo("BPM",ns_bpm,DATA.BPM_OPTIONS,60,true);reaper.ImGui_SameLine(ctx)
    ns_basis=compact_combo("BPM basis",ns_basis,DATA.BASIS_OPTIONS,60,true)
    draw_timecode_fields(false);draw_import_matrix(ns_imports,false)
    reaper.ImGui_Separator(ctx)
    local width=(DIALOG_W-16-SPACING*3)/4
    btn(T("ns_save_default"),C_BLUE,width,22,save_ns_defaults);reaper.ImGui_SameLine(ctx)
    btn(T("ns_create_exit"),C_GREEN,width,22,function() create_song_from_dialog();new_song_open=false end);reaper.ImGui_SameLine(ctx)
    btn(T("ns_create_next"),C_GREEN,width,22,function() create_song_from_dialog();prefill_next_song_fields(true) end);reaper.ImGui_SameLine(ctx)
    btn(T("ns_exit"),C_RED,width,22,function() new_song_open=false end)
    reaper.ImGui_End(ctx)
  end
end

-- ---- Edit Song modal ----
function render_edit_song_modal()
  if not edit_song_open then return end
  reaper.ImGui_SetNextWindowSize(ctx,DIALOG_W,0,reaper.ImGui_Cond_Always())
  local visible,open=reaper.ImGui_Begin(ctx,T("es_title"),true,reaper.ImGui_WindowFlags_AlwaysAutoResize())
  edit_song_open=open
  if visible then
    if version_source then
      reaper.ImGui_Text(ctx,es_name)
      version_name=dialog_text(T("version_name"),"version_name",version_name)
      version_note=dialog_text(T("es_version_note"),"version_note",version_note)
      es_note=dialog_text(T("song_note"),"version_general_note",es_note)
      reaper.ImGui_Text(ctx,T("copy_parts"))
      local n=0
      for _,role in ipairs({"SONG","LIVE","HD_AUDIO","DRUM_STEM","CLICK","TC_MIDI","TC_SMPTE","MIDI_CTRL","VISUAL","MARKERS","TEMPO","OTHER"}) do
        local _,on=reaper.ImGui_Checkbox(ctx,role,version_copy[role]);version_copy[role]=on;n=n+1
        if n%3~=0 then reaper.ImGui_SameLine(ctx) end
      end
      btn(T("version_create"),C_GREEN,250,24,create_song_version);reaper.ImGui_SameLine(ctx)
      btn(T("es_exit"),C_RED,140,24,function() version_source=nil end)
    else
      es_name=dialog_text(T("es_name"),"es_name",es_name)
      es_version_note=dialog_text(T("es_version_note"),"es_version_note",es_version_note)
      es_note=dialog_text(T("song_note"),"es_note",es_note)
      reaper.ImGui_Text(ctx,T("ns_length")..": "..format_duration(es_region_end-es_region_start).."     BPM: "..es_bpm.."     "..es_ts)
      draw_timecode_fields(true);draw_import_matrix(es_imports,true)
      reaper.ImGui_TextWrapped(ctx,T("import_replace"));reaper.ImGui_Separator(ctx)
      btn(T("new_version"),C_BLUE,DIALOG_W-16,22,function() create_version_dialog(es_song_idx) end)
      local width=(DIALOG_W-16-SPACING)/2
      btn(T("es_prev"),C_NEXT,width,22,function() edit_song_step(-1) end);reaper.ImGui_SameLine(ctx)
      btn(T("es_next"),C_NEXT,width,22,function() edit_song_step(1) end)
      width=(DIALOG_W-16-SPACING*2)/3
      btn(T("es_apply"),C_GREEN,width,22,apply_edit_song);reaper.ImGui_SameLine(ctx)
      btn(T("es_apply_exit"),C_GREEN,width,22,function() apply_edit_song();edit_song_open=false end);reaper.ImGui_SameLine(ctx)
      btn(T("es_exit"),C_RED,width,22,function() edit_song_open=false end)
    end
    reaper.ImGui_End(ctx)
  end
end

-- ---- Setup overlay ----
function render_setup()
  if not setup_draft then reset_setup_draft() end
  reaper.ImGui_Text(ctx,T("setup_title")); reaper.ImGui_Separator(ctx)
  reaper.ImGui_PushStyleVar(ctx,reaper.ImGui_StyleVar_CellPadding(),2,2)
  local rv_w=SCOL.ROLE_W+SCOL.USED_W+SCOL.AUTO_W; local vv_w=SCOL.NAME_W+SCOL.ROUTE_W

  if setup_page=="BASIC" then
    if begin_table("st_roles",5,SCOL.ROLE_W,SCOL.USED_W,SCOL.AUTO_W,SCOL.NAME_W,SCOL.ROUTE_W) then
      header_row({T("bs_track_role"),T("bs_used"),T("bs_auto"),T("bs_track_name"),T("bs_route")})
      for _,r in ipairs(DATA.TRACK_ROLE_ROWS) do row_track_role(r) end
      reaper.ImGui_EndTable(ctx)
    end
    section_divider()
    if begin_table("st_region",2,rv_w,vv_w) then
      header_row({T("bs_region_end"),""})
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,T("bs_region_end"))
      reaper.ImGui_TableSetColumnIndex(ctx,1); cell_combo("REGION_END_BEHAVIOR",DATA.REGION_END_OPTIONS,-1)
      reaper.ImGui_EndTable(ctx)
    end
    section_divider()
    if begin_table("st_show",2,rv_w,vv_w) then
      header_row({T("bs_show_data"),""})
      row_show_data(T("bs_band_name"),   "SHOW_BAND_NAME","")
      row_show_data(T("bs_venue"),       "SHOW_VENUE","")
      row_show_data(T("bs_date"),        "SHOW_DATE","")
      row_show_data(T("bs_show_version"),"SHOW_VERSION","1.0")
      reaper.ImGui_EndTable(ctx)
    end

    section_divider()
    btn(T("snapshot_live"),C_BLUE,ROW_W_TOTAL,24,function() setup_draft.LIVE_MUTES=capture_role_mutes();setup_message=T("saved_state") end)
    btn(T("snapshot_custom"),C_BLUE,ROW_W_TOTAL,24,function() setup_draft.CUSTOM_MUTES=capture_role_mutes();setup_message=T("saved_state") end)
    btn(T("snapshot_pins"),C_BLUE,ROW_W_TOTAL,24,function() setup_draft.CLEAN_PINS=capture_pins();setup_draft.CLEAN_PINS_SET="1";setup_message=T("saved_state") end)
  elseif setup_page=="CREATE" then
    if begin_table("st_create",3,SCOL.CREATE_LABEL,SCOL.CREATE_MID,SCOL.CREATE_VAL) then
      header_row({T("cs_defaults"),"",""})
      row_3col_input(T("cs_first_start"),"FIRST_START_MIN")
      row_3col_input(T("cs_gap"),        "SONG_GAP_MIN")
      row_3col_input(T("cs_length"),     "SONG_LEN_MIN")
      row_3col_input(T("cs_bpm"),        "DEFAULT_BPM")
      row_3col_combo(T("cs_click"),      "DEFAULT_CLICK", DATA.CLICK_OPTIONS)
      row_3col_input(T("cs_first_tc"),   "FIRST_TIMECODE")
      row_3col_input(T("cs_tc_step"),    "TIMECODE_STEP")
      row_3col_combo(T("cs_fps"),        "DEFAULT_FPS",   DATA.FPS_OPTIONS)
      reaper.ImGui_EndTable(ctx)
    end
    section_divider()
    if begin_table("st_import",3,SCOL.CREATE_LABEL,SCOL.CREATE_MID,SCOL.CREATE_VAL) then
      header_row({T("cs_import"),"",""})
      row_3col_combo(T("cs_split_mode"), "CREATE_SPLIT_MODE",           DATA.SPLIT_MODE_OPTIONS)
      row_3col_check(T("cs_rename"),     "CREATE_RENAME_FROM_FILENAME")
      row_3col_check(T("cs_lock_items"), "CREATE_IMPORT_LOCK_ITEMS")
      row_3col_check(T("cs_auto_route"), "CREATE_AUTO_ROUTE")
      reaper.ImGui_EndTable(ctx)
    end

  elseif setup_page=="EXPORT" then
    if begin_table("st_ex",3,SCOL.EXPORT_LABEL,SCOL.EXPORT_MID,SCOL.EXPORT_VAL) then
      header_row({T("ex_global"),"",""})
      row_browse_folder(T("ex_folder"),"EXPORT_OUTPUT_FOLDER")
      row_3col_combo(T("ex_format"),"EXPORT_FILE_FORMAT",DATA.EXPORT_FORMAT_OPTIONS)
      row_3col_combo(T("ex_theme"), "EXPORT_THEME",      DATA.EXPORT_THEME_OPTIONS)
      reaper.ImGui_EndTable(ctx)
    end
    section_divider()
    local inc_w=SCOL.EXPORT_LABEL-SCOL.EXPORT_INC_W*2-4
    if begin_table("st_ex_inc",3,inc_w,SCOL.EXPORT_INC_W,SCOL.EXPORT_INC_W) then
      header_row({T("ex_include"),T("ex_tracklist"),T("ex_markerlist")})
      for _,g in ipairs(DATA.MARKER_GROUPS) do
        row_export_include(mg_name(g),"EXPORT_INCLUDE_"..g.key,"MARKER_EXPORT_INCLUDE_"..g.key)
      end
      reaper.ImGui_EndTable(ctx)
    end
    section_divider()
    reaper.ImGui_Text(ctx,T("ex_cuecollab").."  [placeholder]")
    reaper.ImGui_Separator(ctx)
    if begin_table("st_cc",4,SCOL.EXPORT_LABEL,SCOL.CC_INC_W,SCOL.CC_CUE_W,SCOL.CC_LABEL_W) then
      header_row({T("ex_include"),T("ex_cc_include"),T("ex_cc_cue_mode"),T("ex_cc_label_mode")})
      for _,g in ipairs(DATA.MARKER_GROUPS) do
        reaper.ImGui_TableNextRow(ctx)
        reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,mg_name(g))
        reaper.ImGui_TableSetColumnIndex(ctx,1); cell_checkbox("CUECOLLAB_INCLUDE_"..g.key,SCOL.CC_INC_W)
        reaper.ImGui_TableSetColumnIndex(ctx,2); cell_combo("CUECOLLAB_CUE_MODE_"..g.key,  DATA.CUECOLLAB_CUE_MODES,SCOL.CC_CUE_W)
        reaper.ImGui_TableSetColumnIndex(ctx,3); cell_combo("CUECOLLAB_LABEL_MODE_"..g.key,{"marker_name","type_name"},SCOL.CC_LABEL_W)
      end
      reaper.ImGui_EndTable(ctx)
    end

  elseif setup_page=="CUSTOMIZE" then
    if begin_table("st_cu",3,SCOL.CUST_LABEL,SCOL.CUST_MID,SCOL.CUST_VAL) then
      header_row({"","",""})
      row_3col_combo(T("cu_language"),  "UI_LANGUAGE",   DATA.LANGUAGE_OPTIONS)
      row_3col_combo(T("cu_brightness"),"UI_BRIGHTNESS", DATA.BRIGHTNESS_OPTIONS)
      row_3col_combo(T("cu_palette"),   "UI_PALETTE_PACK",DATA.PALETTE_OPTIONS)
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,T("cu_palette_prev"))
      reaper.ImGui_TableSetColumnIndex(ctx,2); draw_palette_preview(sd_str("UI_PALETTE_PACK"))
      row_3col_check(T("cu_show_inactive"),"SHOW_INACTIVE_SONGS")
      row_3col_check(T("clock_auto"),"CLOCK_AUTO")
      row_3col_input(T("grid_cols"),"GRID_COLUMNS")
      row_3col_input(T("grid_rows"),"GRID_ROWS")
      reaper.ImGui_EndTable(ctx)
    end
    section_divider()
    if begin_table("st_cu_mk",5,SCOL.MK_NO_W,SCOL.MK_EN_W,SCOL.MK_TYPE_W,SCOL.MK_COL_W,SCOL.MK_HK_W) then
      header_row({T("cu_mk_no"),T("cu_mk_en"),T("cu_mk_type"),T("cu_mk_color"),T("cu_mk_hotkey")})
      for _,g in ipairs(DATA.MARKER_GROUPS) do row_marker_config(g) end
      reaper.ImGui_EndTable(ctx)
    end

  elseif setup_page=="ADVANCED" then
    if begin_table("st_adv",3,SCOL.ADV_LABEL,SCOL.ADV_GAP,SCOL.ADV_CUR) then
      header_row({T("adv_title"),"",""})
      row_adv_rule(T("adv_timebase"),   "ADV_TIMEBASE_SAFETY")
      row_adv_rule(T("adv_master_send"),"ADV_MASTER_SEND_SAFETY")
      row_adv_rule(T("adv_midi_force"), "ADV_MIDI_OUTPUT_FORCE")
      row_adv_rule(T("adv_tc_force"),   "ADV_TC_OUTPUT_FORCE")
      row_adv_rule(T("adv_marker_disp"),"ADV_MARKER_DISPLAY_SAFETY")
      row_adv_rule(T("adv_lock"),       "ADV_LOCK_SAFETY")
      reaper.ImGui_EndTable(ctx)
    end
    reaper.ImGui_Dummy(ctx,0,4)
    btn(T("adv_health"),C_BLUE,150,0,run_health_check_report)
    reaper.ImGui_Dummy(ctx,0,4)
    reaper.ImGui_Text(ctx,T("adv_ver_info")..": v"..VERSION.plugin
      .." | Marker v"..VERSION.marker.." | JSFX v"..VERSION.jsfx)
    reaper.ImGui_Text(ctx,"Remote v"..VERSION.remote.." | CueCollab v"..VERSION.cuecollab.." | Backup v"..VERSION.backup)
  end

  reaper.ImGui_PopStyleVar(ctx)
  if setup_message~="" then reaper.ImGui_Dummy(ctx,0,4); reaper.ImGui_Text(ctx,setup_message) end
  reaper.ImGui_Separator(ctx); draw_setup_tabs(); reaper.ImGui_Separator(ctx)
  local bw3=math.floor((ROW_W_TOTAL-SPACING*2)/3)
  btn(T("setup_save"),  C_GREEN,bw3,CTRL_H,function() CONFIG_CORE.apply(true)  end)
  reaper.ImGui_SameLine(ctx)
  btn(T("setup_apply"), C_YELL, bw3,CTRL_H,function() CONFIG_CORE.apply(false) end)
  reaper.ImGui_SameLine(ctx)
  btn(T("setup_cancel"),C_RED,  bw3,CTRL_H,CONFIG_CORE.cancel)
end

-- ---- Main tabs ----
function draw_main_tabs()
  reaper.ImGui_Separator(ctx)
  local tw=math.floor((ROW_W_TOTAL-SPACING*2)/3)
  local function tab(key,tk)
    push_button_color(main_tab==key and C_CYAN or C_BLUE)
    if reaper.ImGui_Button(ctx,T(tk),tw,26) then main_tab=key end
    pop_button_color()
  end
  tab("HOME","tab_songs"); reaper.ImGui_SameLine(ctx)
  tab("NOTE_MATRIX","tab_matrix"); reaper.ImGui_SameLine(ctx)
  tab("MARKERS","tab_markers")
end

-- ---- Markers page ----
function render_markers_page()
  local active_g=get_marker_group_by_id(active_marker_group_id)
  reaper.ImGui_Text(ctx,T("tab_markers")); reaper.ImGui_Separator(ctx)
  if marker_filter_mode=="TYPE" then reaper.ImGui_Text(ctx,string.format(T("mk_active_group"),mg_name(active_g)))
  elseif marker_filter_mode=="ALL" then reaper.ImGui_Text(ctx,T("mk_all_info"))
  else reaper.ImGui_Text(ctx,string.format(T("mk_song_info"),tostring(get_current_region_index() or "?"))) end
  if marker_page_message~="" then reaper.ImGui_Text(ctx,marker_page_message); marker_page_message="" end
  reaper.ImGui_Separator(ctx)
  local grp_w=math.floor((ROW_W_TOTAL-SPACING*(#MARKER_GROUPS-1))/#MARKER_GROUPS)
  for i,g in ipairs(MARKER_GROUPS) do
    push_button_color(active_marker_group_id==g.id and col(g.r,g.g,g.b,255) or C_GREY)
    if reaper.ImGui_Button(ctx,tostring(g.id).."##mg_"..g.key,grp_w,24) then set_active_marker_group(g.id) end
    pop_button_color()
    if i<#MARKER_GROUPS then reaper.ImGui_SameLine(ctx) end
  end
  reaper.ImGui_Text(ctx,mg_name(active_g)); reaper.ImGui_Separator(ctx)
  local fw=math.floor((ROW_W_TOTAL-SPACING*2)/3)
  push_button_color(marker_filter_mode=="TYPE" and C_CYAN or C_BLUE)
  if reaper.ImGui_Button(ctx,T("mk_type_filter").."##ft",fw,24) then set_marker_filter("TYPE") end
  pop_button_color(); reaper.ImGui_SameLine(ctx)
  push_button_color(marker_filter_mode=="ALL" and C_CYAN or C_BLUE)
  if reaper.ImGui_Button(ctx,T("mk_all_filter").."##fa",fw,24) then set_marker_filter("ALL") end
  pop_button_color(); reaper.ImGui_SameLine(ctx)
  push_button_color(marker_filter_mode=="SONG" and C_CYAN or C_BLUE)
  if reaper.ImGui_Button(ctx,T("mk_song_filter").."##fs",fw,24) then set_marker_filter("SONG") end
  pop_button_color()
  reaper.ImGui_Separator(ctx)
  local qw=math.floor((ROW_W_TOTAL-SPACING*3)/4); local hw=math.floor((ROW_W_TOTAL-SPACING)/2)
  btn(T("btn_prev"),C_BLUE,qw,CTRL_H,function() goto_marker(-1) end)
  reaper.ImGui_SameLine(ctx)
  btn(T("btn_next"),C_BLUE,qw,CTRL_H,function() goto_marker( 1) end)
  reaper.ImGui_SameLine(ctx)
  push_button_color(C_GREY); reaper.ImGui_Button(ctx,T("mk_export").." [soon]##mk_exp",hw,CTRL_H); pop_button_color()
end

-- ---- Note Matrix page ----
function render_note_matrix_page()
  reaper.ImGui_Text(ctx,T("nm_title")); reaper.ImGui_Separator(ctx)
  if #nm_scan_results==0 then
    reaper.ImGui_Text(ctx,T("nm_placeholder")); reaper.ImGui_Dummy(ctx,0,8)
    btn(T("nm_scan"),C_BLUE,120,0,function()
      nm_scan_results={}
      for _,r in ipairs(DATA.TRACK_ROLE_ROWS) do
        local tr=find_track_by_role(r.key)
        local status=tr and "OK" or (cfg_bool(r.enable) and "MISSING" or "disabled")
        nm_scan_results[#nm_scan_results+1]={role=T(r.label_key),ch="—",note="—",fx="—",status=status}
      end; nm_last_scan=os.time()
    end)
  else
    if begin_table("nm_tbl",5,130,34,50,120,70) then
      header_row({T("nm_track"),T("nm_channel"),T("nm_note"),T("nm_fx"),T("nm_status")})
      for _,row in ipairs(nm_scan_results) do
        reaper.ImGui_TableNextRow(ctx)
        reaper.ImGui_TableSetColumnIndex(ctx,0); reaper.ImGui_Text(ctx,row.role or "")
        reaper.ImGui_TableSetColumnIndex(ctx,1); reaper.ImGui_Text(ctx,tostring(row.ch or "—"))
        reaper.ImGui_TableSetColumnIndex(ctx,2); reaper.ImGui_Text(ctx,tostring(row.note or "—"))
        reaper.ImGui_TableSetColumnIndex(ctx,3); reaper.ImGui_Text(ctx,tostring(row.fx or "—"))
        reaper.ImGui_TableSetColumnIndex(ctx,4)
        local s=tostring(row.status or "—")
        local sc=(s=="OK") and C_GREEN or (s=="MISSING" and C_RED or C_GREY)
        push_button_color(sc); reaper.ImGui_Button(ctx,s.."##st_"..tostring(row.role),70,0); pop_button_color()
      end; reaper.ImGui_EndTable(ctx)
    end
    reaper.ImGui_Dummy(ctx,0,4)
    btn(T("nm_scan"), C_BLUE, 80,0,function() nm_scan_results={}; nm_last_scan=0 end)
    reaper.ImGui_SameLine(ctx)
    btn(T("nm_apply"),C_GREEN,80,0,function() log_add("INFO","Note Matrix apply: not yet implemented") end)
    if nm_last_scan>0 then reaper.ImGui_SameLine(ctx); reaper.ImGui_Text(ctx,"Scan: "..os.date("%H:%M:%S",nm_last_scan)) end
  end
end

-- ---- Header ----
function draw_header()
  local color=clock_mode=="SYSTEM" and C_CLOCK_SYSTEM or (tc_clock_active and C_CLOCK_ACTIVE or C_CLOCK_PASSIVE)
  btn(tc_clock_str.."##clock",color,98,HDR_ICON_H,toggle_clock_mode);reaper.ImGui_SameLine(ctx)
  reaper.ImGui_Text(ctx,T("app_name"));reaper.ImGui_SameLine(ctx)
  btn(T("live_mode"),live_enabled and C_RED or C_BLUE,40,HDR_ICON_H,toggle_live_mode);reaper.ImGui_SameLine(ctx)
  btn("👻##clean",C_BLUE,HDR_ICON_H,HDR_ICON_H,clean_pins);reaper.ImGui_SameLine(ctx)
  status_check_quick();btn(status_get_icon().."##health",status_get_color(),HDR_ICON_H,HDR_ICON_H,run_health_check_report);reaper.ImGui_SameLine(ctx)
  if live_enabled then reaper.ImGui_BeginDisabled(ctx) end
  btn("⚙##setup",setup_open and C_CYAN or C_BLUE,HDR_ICON_H,HDR_ICON_H,function()
    if setlist_edit_mode or new_song_open or edit_song_open then error(T("busy_edit")) end
    setup_open=not setup_open;if setup_open then reset_setup_draft() end
  end)
  if live_enabled then reaper.ImGui_EndDisabled(ctx) end
  reaper.ImGui_SameLine(ctx);local close=btn("X##close",C_RED,HDR_ICON_H,HDR_ICON_H)
  reaper.ImGui_Separator(ctx);return close
end

-- ---- Home page ----
function render_home_page()
  draw_show_info()
  local _,current=get_show_song_context();local passive=get_passive_song_set();local order=get_logical_song_order()
  local columns=clamp(math.floor(tonumber(CONFIG.GRID_COLUMNS) or 4),1,8)
  local rows=clamp(math.floor(tonumber(CONFIG.GRID_ROWS) or 8),1,20)
  local width=(ROW_W_TOTAL-SPACING*(columns-1))/columns;local height=BTN_H*(live_enabled and 1.5 or 1)
  local active,inactive={},{}
  for _,id in ipairs(order) do local list=passive[id] and inactive or active;list[#list+1]=id end
  local show_inactive=setlist_edit_mode or (not live_enabled and cfg_bool("SHOW_INACTIVE_SONGS"))
  local content_rows=math.ceil(#active/columns)+(show_inactive and math.ceil(#inactive/columns) or 0)
  local grid_height=math.max(height,math.min(rows,content_rows)*(height+SPACING))
  if reaper.ImGui_GetMainViewport and reaper.ImGui_Viewport_GetWorkSize then
    local _,screen_h=reaper.ImGui_Viewport_GetWorkSize(reaper.ImGui_GetMainViewport(ctx))
    grid_height=math.min(grid_height,math.max(height,screen_h-(live_enabled and 440 or (setlist_edit_mode and 550 or 460))))
  end
  if reaper.ImGui_BeginChild(ctx,"song_grid",ROW_W_TOTAL,grid_height,0) then
    local function grid(list)
      for i,id in ipairs(list) do
        local name=strip_song_prefix(get_name_for_index(id));local label=fitted_text(name,width-8)
        if setlist_edit_mode then
          if setlist_sub_mode=="REORDER" then for n,picked in ipairs(reorder_order) do if picked==id then label="["..n.."] "..label end end
          elseif setlist_sub_mode=="VERSION" then label="["..song_get_version_num(get_active_version(id)).."] "..label end
        end
        local color=passive[id] and C_GREY or (current==id and C_CYAN or C_BLUE)
        if setlist_edit_mode and delete_sel[id] then color=C_SEL_DELETE
        elseif setlist_edit_mode and reorder_sel[id] then color=C_SEL_REORDER end
        if passive[id] and not setlist_edit_mode then reaper.ImGui_BeginDisabled(ctx) end
        if btn(label.."##song_"..id,color,width,height) then
          if not setlist_edit_mode then goto_index(id)
          elseif setlist_sub_mode=="REORDER" then reorder_order=toggle_pick(reorder_sel,reorder_order,id)
          elseif setlist_sub_mode=="ACTIVE" then toggle_passive_song(id)
          elseif setlist_sub_mode=="DELETE" then delete_order=toggle_pick(delete_sel,delete_order,id)
          elseif setlist_sub_mode=="VERSION" then reaper.ImGui_OpenPopup(ctx,"versions_"..id) end
        end
        if passive[id] and not setlist_edit_mode then reaper.ImGui_EndDisabled(ctx) end
        if reaper.ImGui_BeginPopup(ctx,"versions_"..id) then
          for _,version in ipairs(get_versions_of_song(id)) do
            local label="["..song_get_version_num(version).."] "..get_meta(meta_key(version,"VERSION_NAME"),T("default_version")).."  "..song_get_version_note(version)
            if reaper.ImGui_Selectable(ctx,label,get_active_version(id)==version) then set_active_version(id,version) end
          end
          reaper.ImGui_EndPopup(ctx)
        end
        if i%columns~=0 and i<#list then reaper.ImGui_SameLine(ctx) end
      end
    end
    grid(active)
    if show_inactive and #inactive>0 then
      reaper.ImGui_Dummy(ctx,0,2);btn("##inactive_separator",C_INACTIVE_SEP,ROW_W_TOTAL,3);grid(inactive)
    end
    reaper.ImGui_EndChild(ctx)
  end
  reaper.ImGui_Separator(ctx)
  local midi=find_track_by_role("TC_MIDI");local smpte=find_track_by_role("TC_SMPTE")
  local m=midi and get_mute(midi)==0;local s=smpte and get_mute(smpte)==0
  for i,spec in ipairs({{"btn_tc_midi",m,midi},{"btn_tc_smpte",s,smpte},{"btn_tc_both",m and s,midi and smpte}}) do
    if not spec[3] then reaper.ImGui_BeginDisabled(ctx) end
    btn(T(spec[1]),not spec[3] and C_GREY or (spec[2] and C_CYAN or C_BLUE),ROW1_BTN_W,CTRL_H,function()
      if i==1 then set_mute(midi,m and 1 or 0);if not m then set_mute(smpte,1) end
      elseif i==2 then set_mute(smpte,s and 1 or 0);if not s then set_mute(midi,1) end
      else set_mute(midi,m and s and 1 or 0);set_mute(smpte,m and s and 1 or 0) end
    end)
    if not spec[3] then reaper.ImGui_EndDisabled(ctx) end
    reaper.ImGui_SameLine(ctx)
  end
  draw_role_mute("MIDI_CTRL","btn_msc")
  draw_role_mute("SONG","mute_song");reaper.ImGui_SameLine(ctx)
  draw_role_mute("LIVE","mute_live");reaper.ImGui_SameLine(ctx)
  draw_role_mute("HD_AUDIO","btn_hd");reaper.ImGui_SameLine(ctx)
  btn(T("custom"),preset_matches(CONFIG.CUSTOM_MUTES) and C_CYAN or C_BLUE,ROW1_BTN_W,CTRL_H,function() apply_mute_preset(CONFIG.CUSTOM_MUTES) end)
  draw_role_mute("DRUM_STEM","btn_stem");reaper.ImGui_SameLine(ctx)
  draw_role_mute("CLICK","btn_click");reaper.ImGui_SameLine(ctx)
  draw_role_mute("VISUAL","btn_visual");reaper.ImGui_SameLine(ctx)
  btn(T("save_custom"),C_BLUE,ROW1_BTN_W,CTRL_H,save_custom_mutes)
  if not live_enabled then
    reaper.ImGui_Separator(ctx)
    if setlist_edit_mode then reaper.ImGui_BeginDisabled(ctx) end
    btn(T("btn_create_song"),C_BLUE,BTN3_W,CTRL_H,open_new_song_dialog);reaper.ImGui_SameLine(ctx)
    btn(T("btn_edit_song"),C_BLUE,BTN3_W,CTRL_H,open_edit_song_dialog)
    if setlist_edit_mode then reaper.ImGui_EndDisabled(ctx) end
    reaper.ImGui_SameLine(ctx)
    btn(T("btn_edit_setlist"),setlist_edit_mode and C_CYAN or C_BLUE,BTN3_W,CTRL_H,function()
      if setlist_edit_mode then cancel_setlist_edit() elseif not new_song_open and not edit_song_open then begin_setlist_edit() end
    end)
    if setlist_edit_mode then
      for i,spec in ipairs({{"REORDER","btn_reorder",C_SEL_REORDER},{"VERSION","btn_version",C_NEXT},{"ACTIVE","btn_active",C_GREEN},{"DELETE","btn_delete",C_SEL_DELETE}}) do
        btn(T(spec[2]),setlist_sub_mode==spec[1] and spec[3] or C_BLUE,ROW1_BTN_W,CTRL_H,function() setlist_sub_mode=spec[1] end)
        if i<4 then reaper.ImGui_SameLine(ctx) end
      end
      btn(T("save_setlist").." ["..table.concat(setlist_changes(),", ").."]",C_GREEN,ROW_W_TOTAL,26,save_setlist_edit)
      reaper.ImGui_Text(ctx,T("edit_cancel"))
      if reaper.ImGui_IsKeyPressed(ctx,reaper.ImGui_Key_Escape()) then cancel_setlist_edit() end
    else
      local all=marker_filter_mode=="ALL"
      if all then reaper.ImGui_BeginDisabled(ctx) end
      btn(T("btn_add_marker"),C_BLUE,ROW1_BTN_W,CTRL_H,function() add_cue_marker() end)
      if all then reaper.ImGui_EndDisabled(ctx) end
      reaper.ImGui_SameLine(ctx)
      btn(all and "ALL" or mg_name(get_marker_group_by_id(active_marker_group_id)),C_BLUE,ROW1_BTN_W,CTRL_H,function() reaper.ImGui_OpenPopup(ctx,"marker_types") end)
      if reaper.ImGui_BeginPopup(ctx,"marker_types") then
        for i,group in ipairs(MARKER_GROUPS) do
          if btn(mg_name(group),C_BLUE,100,26) then set_active_marker_group(group.id);set_marker_filter("TYPE");reaper.ImGui_CloseCurrentPopup(ctx) end
          if i%2==1 then reaper.ImGui_SameLine(ctx) end
        end
        if btn("ALL",C_BLUE,100,26) then set_marker_filter("ALL");reaper.ImGui_CloseCurrentPopup(ctx) end
        reaper.ImGui_EndPopup(ctx)
      end
      reaper.ImGui_SameLine(ctx);btn(T("btn_prev"),C_BLUE,ROW1_BTN_W,CTRL_H,function() goto_marker(-1) end)
      reaper.ImGui_SameLine(ctx);btn(T("btn_next"),C_BLUE,ROW1_BTN_W,CTRL_H,function() goto_marker(1) end)
    end
    draw_main_tabs()
  end
  render_new_song_modal();render_edit_song_modal()
end


-- =============================================================================
-- [26] STARTUP
-- =============================================================================

function run_startup()
  reaper.atexit(leave_live_mode)
  load_active_versions()
  ensure_runtime_project_setup()
  status_check_quick()
end


-- =============================================================================
-- [27] MAIN LOOP
-- =============================================================================

function loop()
  local project=reaper.EnumProjects(-1,"")
  if cached_project and cached_project~=project then
    leave_live_mode();cancel_setlist_edit();new_song_open=false;edit_song_open=false;setup_open=false
    active_version={};load_config_full();load_active_versions();transport_song=nil;transport_last_pos=nil
  end
  cached_project=project;update_layout_sizes()
  update_tc_clock()
  check_region_end_behavior()
  local vis,open=reaper.ImGui_Begin(ctx,"##SE_MAIN",true,FLAGS)
  if open==nil then open=true end
  if vis then
    reaper.ImGui_PushStyleVar(ctx,reaper.ImGui_StyleVar_ItemSpacing(),SPACING,SPACING)
    local want_close=draw_header()
    if setup_open then render_setup()
    else
      if     main_tab=="NOTE_MATRIX" then render_note_matrix_page(); draw_main_tabs()
      elseif main_tab=="MARKERS"     then render_markers_page();     draw_main_tabs()
      else                                render_home_page() end
    end
    render_health_popup()
    reaper.ImGui_PopStyleVar(ctx)
    reaper.ImGui_End(ctx)
    if want_close then open=false end
  end
  if open then reaper.defer(loop)
  else leave_live_mode();if reaper.ImGui_DestroyContext then reaper.ImGui_DestroyContext(ctx) end end
end


-- =============================================================================
-- [28] LAUNCH
-- =============================================================================

run_startup()
reaper.defer(loop)
