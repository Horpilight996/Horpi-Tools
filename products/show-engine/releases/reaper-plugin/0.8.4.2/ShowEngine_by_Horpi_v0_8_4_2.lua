-- ShowEngine source: use the numbered chapter headings [01] through [15].

-- =============================================================================
-- [01] BOOTSTRAP AND VERSION
-- =============================================================================
-- @description ShowEngine by Horpi [ReaImGui]
-- @version 0.8.4.2
-- @author Horpi

-- ShowEngine 0.8.4.2: reviewed feedback, mode layout controls and Showcaller migration.
-- One readable source with 15 chapters; the build inserts only the graphics payload.
-- The issued file remains one self-contained Lua script.
-- Project/local storage migration, OSC and new MIDI-insert action are subsequent work.
if not reaper.ImGui_CreateContext then
  reaper.ShowMessageBox(
  "ReaImGui is not installed.\nInstall via ReaPack: 'ReaImGui'.",
  "ShowEngine - Missing dependency", 0)
  return
end

if not reaper.GetSetTempoTimeSigMarkerBasis then
  reaper.ShowMessageBox("This ShowEngine version requires a REAPER version with GetSetTempoTimeSigMarkerBasis. Please update REAPER.","ShowEngine",0)
  return
end
VERSION = {
  plugin = "0.8.4.2",
  marker = "1.0.0",
  jsfx = "1.0.0",
  matrix = "0.0.0",
  remote = "0.0.0",
  showcaller = "0.0.0",
  backup = "0.0.0",
}

APP = { NAME = "ShowEngine by Horpi", ENGINE_VERSION = "v"..VERSION.plugin }

-- =============================================================================
-- [02] DATA DEFINITIONS AND BUNDLED JSFX
-- =============================================================================

-- DEFINITIONS

DATA = {

  ASSET_RECTS={}, -- populated with the optimized graphics in chapter 14
  IMAGE_EXTENSIONS={png=true,jpg=true,jpeg=true,jpe=true,bmp=true,gif=true,tif=true,tiff=true,webp=true,ico=true,pcx=true,tga=true},

  SETUP_CATEGORIES = {
    {key="PREFERENCES",label="s_preferences",pages={{"TRACKS","s_tracks"},{"MARKERS","s_markers"},{"CONTROL","s_control"}}},
    {key="PLAYBACK",label="s_playback",pages={{"STANDARD","s_standard"},{"LIVE","s_live"}}},
    {key="SONGS",label="s_songs",pages={{"SONGS","s_songs"}}},
    {key="EXPORT",label="s_folders",pages={{"IMPORT","s_import_folder"},{"EXPORT","s_export"}}},
    {key="MA3",label="s_ma3",pages={{"MA3","s_ma3"}}},
    {key="CUSTOMIZE",label="s_customize",pages={{"CUSTOMIZE","s_customize"}}},
    {key="ABOUT",label="s_about",pages={{"ABOUT","s_about"}}},
  },

  -- Order: HD, SMPTE, MIDI TC, Drum, Click, Show Control, Visual
  TRACK_ROLE_ROWS = {
    {key="SONG", label_key="role_song",enable="ENABLE_SONG",name="TRACK_SONG",route="ROUTE_SONG"},
    {key="LIVE", label_key="role_live",enable="ENABLE_LIVE",name="TRACK_LIVE",route="ROUTE_LIVE"},
    {key="HD_AUDIO", label_key="role_hd", enable="ENABLE_HD_AUDIO", name="TRACK_HD_AUDIO", route="ROUTE_HD_AUDIO"},
    {key="TC_SMPTE", label_key="role_smpte", enable="ENABLE_TC_SMPTE", name="TRACK_TC_SMPTE", route="ROUTE_TC_SMPTE"},
    {key="TC_MIDI", label_key="role_tcmidi", enable="ENABLE_TC_MIDI", name="TRACK_TC_MIDI", route="ROUTE_TC_MIDI"},
    {key="DRUM_STEM", label_key="role_drum", enable="ENABLE_DRUM_STEM", name="TRACK_DRUM_STEM", route="ROUTE_DRUM_STEM"},
    {key="CLICK", label_key="role_click", enable="ENABLE_CLICK", name="TRACK_CLICK", route="ROUTE_CLICK"},
    {key="MIDI_CTRL", label_key="role_msc", enable="ENABLE_MIDI_CTRL", name="TRACK_MIDI_CTRL", route="ROUTE_MIDI_CTRL"},
    {key="VISUAL", label_key="role_visual", enable="ENABLE_VISUAL", name="TRACK_VISUAL", route="ROUTE_VISUAL"},
  },

  MARKER_GROUPS = {
    {id=1, key="DIRECTOR", name_key="mg_director", preset="Red"},
    {id=2, key="LIGHT", name_key="mg_light", preset="Cyan"},
    {id=3, key="FOLLOW", name_key="mg_follow", preset="Turq"},
    {id=4, key="SFX", name_key="mg_sfx", preset="Orange"},
    {id=5, key="LASER", name_key="mg_laser", preset="Yellow"},
    {id=6, key="VISUAL", name_key="mg_visual", preset="Purple"},
    {id=7, key="MOTION", name_key="mg_motion", preset="Blue"},
    {id=8, key="SOUND", name_key="mg_sound", preset="Green"},
    {id=9, key="CUSTOM", name_key="mg_custom", preset="Black"},
  },

  IMPORT_ROLES = {"SONG","LIVE","HD_AUDIO","DRUM_STEM","TC_SMPTE","CLICK","VISUAL"},
  LENGTH_OPTIONS = {"5","10","15","30","60","90"},
  BASIS_OPTIONS = {"1/2","1/2*","1/4","1/4*","1/8","1/8*"},
  BPM_BASES = {["1/8"]=0.5,["1/8*"]=0.75,["1/4"]=1,["1/4*"]=1.5,["1/2"]=2,["1/2*"]=3},
  ROUTE_OPTIONS = {"MASTER 1/2","OUT 1/2","OUT 3/4","OUT 5/6","OUT 7/8","MIDI OUT","MIDI OUT 2","None"},
  LANGUAGE_OPTIONS = {"English","Deutsch","Magyar"},
  LIVE_ACCESS_OPTIONS={"OFF","ON","DOUBLE","HOLD"},
  LIVE_CONTROL_ROWS={
    {key="LIVE_SETLIST",label="live_setlist"},
    {key="LIVE_NAV",label="live_nav"},{key="LIVE_MUTES_ACCESS",label="live_mutes"},
    {key="LIVE_CUSTOM",label="live_custom"},{key="LIVE_CLEAN",label="live_clean"},
    {key="LIVE_CLOCK",label="live_clock"},
  },
  BRIGHTNESS_OPTIONS = {"Dark","Light"},
  PALETTE_OPTIONS = {"Horpi","Classic Console","GrandMA2","GrandMA3","ChamSys","Military","Candy","Forest","Wood","VIP Black","VIP White","Aqua"},
  REGION_END_OPTIONS = {"STAY","BACK_TO_START","NEXT_SONG"},
  SPLIT_MODE_OPTIONS = {"KEEP_STEREO","LEFT_HD_RIGHT_TC","LEFT_TC_RIGHT_HD"},
  FPS_OPTIONS = {"23.976","24","25","29.97 DF","29.97 ND","30"},
  CLICK_OPTIONS = {"1/1","1/2","1/4","2/4","4/4","2/8","4/8","8/8","Custom [a/b]"},
  ADVANCED_RULE_OPTIONS= {"OFF","PLUGIN_START","EVERY_FUNCTION","START_AND_EVERY_FUNCTION"},
  SHOWCALLER_CUE_MODES = {"timecode","block_start","manual","feedback","info"},
  SHOWCALLER_CALL_MODES = {"action","standby","warning","info"},

  MARKER_COLOR_PRESETS = {
    {"White",255,255,255},{"Red",255,0,0},{"Orange",255,120,0},{"Yellow",255,230,0},
    {"Lime",160,255,0},{"Green",0,220,80},{"Turq",0,220,170},{"Cyan",0,210,255},
    {"LtBlue",110,190,255},{"Blue",40,90,255},{"Purple",220,0,255},{"Magenta",255,0,255},
    {"Pink",255,90,190},{"CTO",255,170,90},{"CTB",150,210,255},{"Black",0,0,0},
  },

  PALETTES = {
    ["Horpi"] ={{ 8, 18, 42},{16, 50, 94},{38,105,180},{ 80,170,255}},
    ["Classic Console"]={{ 32, 34, 36},{70, 74, 78},{116,122,128},{185,190,196}},
    ["GrandMA2"] ={{ 3, 3, 3},{28, 18, 10},{255,110, 15},{255,175, 60}},
    ["GrandMA3"] ={{ 8, 8, 10},{34, 34, 38},{198,198,204},{246,246,248}},
    ["ChamSys"] ={{ 6, 16, 36},{20, 60,110},{120,150,180},{205,220,235}},
    ["Military"] ={{ 27, 34, 22},{62, 73, 46},{132,117, 75},{210,190,145}},
    ["Candy"] ={{ 60, 20, 80},{ 0,210,255},{255, 80,210},{255,240, 60}},
    ["Forest"] ={{ 18, 34, 24},{42, 82, 55},{104,150, 94},{190,220,170}},
    ["Wood"] ={{ 28, 14, 8},{88, 42, 22},{180, 92, 45},{255,190,120}},
    ["VIP Black"] ={{ 2, 2, 3},{18, 18, 20},{170,125, 35},{245,205, 90}},
    ["VIP White"] ={{235,238,242},{248,248,248},{190,220,255},{ 90,170,255}},
    ["Aqua"] ={{ 5, 28, 42},{ 0,110,150},{ 0,210,210},{ 70,255,180}},
  },
}

DATA.PATH_ROWS = {
  {key="OUTPUT_SETLIST",label="path_setlist"},
  {key="OUTPUT_MARKERS",label="path_markers"},
  {key="OUTPUT_SE",label="path_se"},
  {key="OUTPUT_MA3_TC",label="path_ma3_tc"},
  {key="OUTPUT_MA3_MIDI",label="path_ma3_midi"},
  {key="OUTPUT_MA3_OSC",label="path_ma3_osc"},
  {key="INPUT_SE",label="path_se"},
  {key="INPUT_AUDIO",label="path_audio"},
  {key="INPUT_TC",label="path_tc"},
  {key="INPUT_MIDI",label="path_midi"},
  {key="INPUT_VIDEO",label="path_video"},
  {key="INPUT_LOGO",label="path_logo"},
}

function data_combo_idx(list, value, default_idx)
  for i, v in ipairs(list or {}) do
    if v == value then
      return i - 1
    end
  end
  return default_idx or 0
end

-- EMBEDDED JSFX

SE_FIXED_MAPPER_SOURCE=[==[
desc: Any note -> Fixed note (per track)

slider1:0<0,127,1>Output Note
slider2:0<0,16,1{Same,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}>Output Channel

@block
while (
    midirecv(offset, msg1, msg2, msg3) ?
    (
        status = msg1 & 0xF0;
        inchan = msg1 & 0x0F;

        // Output csatorna: 0 = ugyanaz mint input, 1-16 = fix csatorna
        outchan = (slider2 <= 0) ? inchan : (slider2 - 1);

        // Note On vagy Note Off?
        (status == 0x90 || status == 0x80) ?
        (
            msg2 = slider1; // felülírjuk a note számot
        );

        midisend(offset, (status|outchan), msg2, msg3);
    );
);

]==]
SE_FIXED_MAPPER_FILE='ShowEngine/FixedNoteMapper_withChannel_v1.jsfx'

DATA.SETUP_OSC_ROWS={
  {name="Create song",direction="SE → MA",address="/cmd",data="Song ID, Name, BPM",command="Plugin <plugin> <create payload>"},
  {name="Edit song",direction="SE → MA",address="/cmd",data="Song ID, BPM, Info, Version info",command="Plugin <plugin> <edit payload>"},
  {name="Delete song",direction="SE → MA",address="/cmd",data="Song ID",command="Plugin <plugin> <delete payload>"},
  {name="Go",direction="MA → SE",address="/showengine/go",data="Trigger; GMA3 mute",tip="s_osc_go_tip"},
  {name="Stop",direction="MA → SE",address="/showengine/stop",data="Trigger; restore mute"},
  {name="Prev song",direction="MA → SE",address="/showengine/song/previous",data="Trigger; no Play",tip="s_osc_select_tip"},
  {name="Next song",direction="MA → SE",address="/showengine/song/next",data="Trigger; no Play",tip="s_osc_select_tip"},
  {name="Add Light marker",direction="MA → SE",address="/showengine/marker/light",data="Trigger"},
  {name="Select song",direction="SE ↔ MA",address="/showengine/song/select",data="Song ID, Actual (name)",tip="s_osc_select_tip",command="Plugin <plugin> <select payload>"},
  {name="Current song",direction="SE → MA",address="/cmd",data="Song ID, No, Name, BPM, Duration",command="Plugin <plugin> <state payload>"},
  {name="Setlist",direction="SE → MA",address="/cmd",data="Setlist ID, ordered song IDs",command="Plugin <plugin> <setlist payload>"},
}

-- =============================================================================
-- [03] CONFIGURATION: DEFAULTS, KEYS AND PERSISTENCE
-- =============================================================================
-- RGB defaults come from the same named presets shown in the picker.
for _,group in ipairs(DATA.MARKER_GROUPS) do
  for _,preset in ipairs(DATA.MARKER_COLOR_PRESETS) do
    if preset[1]==group.preset then
      group.r,group.g,group.b=preset[2],preset[3],preset[4];
      break
    end
  end
  assert(group.r~=nil,"Unknown marker colour preset: "..tostring(group.preset))
end

local CONFIG_SECTION = "HORPI_SHOWENGINE_CONFIG"
local UI_SECTION = "HORPI_SHOWENGINE_UI"
local UI_GLOBAL_KEYS = { UI_LANGUAGE=true, UI_BRIGHTNESS=true, UI_PALETTE_PACK=true }

local DEFAULT_CONFIG = {
  TRACK_SONG="SONG",TRACK_LIVE="LIVE",ENABLE_SONG="1",ENABLE_LIVE="1",
  ROUTE_SONG="MASTER 1/2",ROUTE_LIVE="MASTER 1/2",
  CLOCK_AUTO="1",GRID_COLUMNS="4",LIVE_GRID_COLUMNS="4",LIVE_SHOW_INACTIVE_SONGS="0",
  UI_OPEN_DIRECTION="RIGHT",DEFAULT_BASIS="1/4",
  CUSTOM_MUTES="",CUSTOM_MUTES_2="",LIVE_MUTES="",GMA3_MUTES="",CLEAN_PINS="",CLEAN_PINS_SET="0",
  LIVE_STEP_PLAYBACK="STOP", STANDARD_STEP_PLAYBACK="KEEP",
  LIVE_REGION_END_BEHAVIOR="NEXT_SONG", LIVE_CLOCK_AUTO="1", LIVE_FULLSCREEN="0",
  EXPORT_PALETTE_PACK="Horpi", MARKER_NAMES_UNLOCKED="0",
  OSC_VARIABLE_NAME="$songname",OSC_VARIABLE_BPM="$songbpm",OSC_VARIABLE_INFO="$songseqenceinfo",
  OSC_VARIABLE_ACTUAL="$actualsong",OSC_VARIABLE_DURATION="$songduration",OSC_VARIABLE_TC_START="$songtimecodestart",
  MARKER_SETUP_NAME_DIRECTOR="",
  MARKER_SETUP_NAME_LIGHT="",
  MARKER_SETUP_NAME_FOLLOW="",
  MARKER_SETUP_NAME_SFX="",
  MARKER_SETUP_NAME_LASER="",
  MARKER_SETUP_NAME_VISUAL="",
  MARKER_SETUP_NAME_MOTION="",
  MARKER_SETUP_NAME_SOUND="",

  MASTER_SEND_SONG="AUTO",
  MASTER_SEND_LIVE="AUTO",
  MASTER_SEND_HD_AUDIO="AUTO",
  MASTER_SEND_TC_SMPTE="AUTO",
  MASTER_SEND_TC_MIDI="AUTO",
  MASTER_SEND_DRUM_STEM="AUTO",
  MASTER_SEND_CLICK="AUTO",
  MASTER_SEND_MIDI_CTRL="AUTO",
  MASTER_SEND_VISUAL="AUTO",
  LIVE_SETLIST="DOUBLE",LIVE_NAV="OFF",LIVE_MUTES_ACCESS="OFF",
  LIVE_CUSTOM="OFF",LIVE_CLEAN="OFF",LIVE_CLOCK="OFF",
  EXPORT_LOGO_PATH="",EXPORT_LOGO_ON="1",EXPORT_LOGO_POS="TOP_LEFT",EXPORT_INFO_POS="TOP_CENTER",
  DEFAULT_LENGTH_MODE="preset",DEFAULT_MIDI="1",
  TRACK_HD_AUDIO = "HD", TRACK_TC_SMPTE = "TIMECODE (SMPTE)",
  TRACK_TC_MIDI = "TIMECODE (MIDI)", TRACK_DRUM_STEM = "DRUM STEM",
  TRACK_CLICK = "CLICK", TRACK_MIDI_CTRL = "MIDI CONTROL (MSC)",
  TRACK_SHOW_ROOT = "SHOW CONTROL", TRACK_VISUAL = "VISUAL",

  ENABLE_HD_AUDIO="1", ENABLE_TC_SMPTE="1", ENABLE_TC_MIDI="1",
  ENABLE_DRUM_STEM="1", ENABLE_CLICK="1", ENABLE_MIDI_CTRL="1", ENABLE_VISUAL="1",

  ROUTE_HD_AUDIO="MASTER 1/2", ROUTE_TC_SMPTE="OUT 3/4", ROUTE_TC_MIDI="MIDI OUT",
  ROUTE_DRUM_STEM="MASTER 1/2",ROUTE_CLICK="MASTER 1/2", ROUTE_MIDI_CTRL="MIDI OUT",
  ROUTE_VISUAL="None",

  FIRST_START_MIN="5", SONG_GAP_MIN="5", SONG_LEN_MIN="5",
  DEFAULT_BPM="120", DEFAULT_CLICK="4/4", FIRST_TIMECODE="01:00:00:00",
  TIMECODE_STEP="00:30:00:00", DEFAULT_FPS="25", REGION_END_BEHAVIOR="STAY",

  SHOW_BAND_NAME="", SHOW_VENUE="", SHOW_DATE="",

  CREATE_SPLIT_MODE="KEEP_STEREO",

  EXPORT_SCHEMA_VERSION="1",EXPORT_COLOR_MODE="ROW",EXPORT_SPACER_1_AFTER="",EXPORT_SPACER_1_STYLE="SPACE",EXPORT_SPACER_2_AFTER="",EXPORT_SPACER_2_STYLE="SPACE",
  OUTPUT_SETLIST="",EXPORT_OVERRIDE_OUTPUT_SETLIST="",
  OUTPUT_MARKERS="",EXPORT_OVERRIDE_OUTPUT_MARKERS="",
  OUTPUT_SE="",EXPORT_OVERRIDE_OUTPUT_SE="",
  OUTPUT_MA3_TC="",EXPORT_OVERRIDE_OUTPUT_MA3_TC="",
  OUTPUT_MA3_MIDI="",EXPORT_OVERRIDE_OUTPUT_MA3_MIDI="",
  OUTPUT_MA3_OSC="",EXPORT_OVERRIDE_OUTPUT_MA3_OSC="",
  INPUT_SE="",LAST_INPUT_SE="",
  INPUT_AUDIO="",LAST_INPUT_AUDIO="",
  INPUT_TC="",LAST_INPUT_TC="",
  INPUT_MIDI="",LAST_INPUT_MIDI="",
  INPUT_VIDEO="",LAST_INPUT_VIDEO="",
  INPUT_LOGO="",LAST_INPUT_LOGO="",
  EXPORT_KIND="SETLIST",EXPORT_FORMAT="SHOWENGINE",EXPORT_COLOR="0",EXPORT_SONG_SLICE="0",EXPORT_TYPE_SLICE="0",
  EXPORT_SEPARATOR_AFTER="",EXPORT_SEPARATOR_STYLE="SPACE",
  EXPORT_FIELD_INFO="1",EXPORT_FIELD_ORDER="1",EXPORT_FIELD_SONG="1",EXPORT_FIELD_NOTE="1",
  EXPORT_FIELD_TC_IN="0",EXPORT_FIELD_TC_OUT="0",EXPORT_FIELD_TIME_IN="0",EXPORT_FIELD_TIME_OUT="0",EXPORT_FIELD_DURATION="1",EXPORT_FIELD_PYRO="0",
  EXPORT_OUTPUT_FOLDER="", -- migration source for the old shared output directory

  EXPORT_INCLUDE_DIRECTOR="1", EXPORT_INCLUDE_LIGHT="1", EXPORT_INCLUDE_FOLLOW="1",
  EXPORT_INCLUDE_SFX="1", EXPORT_INCLUDE_LASER="1", EXPORT_INCLUDE_VISUAL="1",
  EXPORT_INCLUDE_MOTION="1", EXPORT_INCLUDE_SOUND="1", EXPORT_INCLUDE_CUSTOM="1",
  MARKER_EXPORT_INCLUDE_DIRECTOR="1", MARKER_EXPORT_INCLUDE_LIGHT="1",
  MARKER_EXPORT_INCLUDE_FOLLOW="1", MARKER_EXPORT_INCLUDE_SFX="1",
  MARKER_EXPORT_INCLUDE_LASER="1", MARKER_EXPORT_INCLUDE_VISUAL="1",
  MARKER_EXPORT_INCLUDE_MOTION="1", MARKER_EXPORT_INCLUDE_SOUND="1",
  MARKER_EXPORT_INCLUDE_CUSTOM="1",

  SHOWCALLER_CUE_MODE_DIRECTOR="info", SHOWCALLER_CUE_MODE_LIGHT="timecode",
  SHOWCALLER_CUE_MODE_FOLLOW="timecode", SHOWCALLER_CUE_MODE_SFX="timecode",
  SHOWCALLER_CUE_MODE_LASER="timecode", SHOWCALLER_CUE_MODE_VISUAL="timecode",
  SHOWCALLER_CUE_MODE_MOTION="timecode", SHOWCALLER_CUE_MODE_SOUND="timecode",
  SHOWCALLER_CUE_MODE_CUSTOM="manual",
  SHOWCALLER_LABEL_MODE_DIRECTOR="type_name", SHOWCALLER_LABEL_MODE_LIGHT="marker_name",
  SHOWCALLER_LABEL_MODE_FOLLOW="marker_name", SHOWCALLER_LABEL_MODE_SFX="marker_name",
  SHOWCALLER_LABEL_MODE_LASER="marker_name", SHOWCALLER_LABEL_MODE_VISUAL="marker_name",
  SHOWCALLER_LABEL_MODE_MOTION="marker_name", SHOWCALLER_LABEL_MODE_SOUND="marker_name",
  SHOWCALLER_LABEL_MODE_CUSTOM="marker_name",
  SHOWCALLER_INCLUDE_DIRECTOR="0", SHOWCALLER_INCLUDE_LIGHT="1",
  SHOWCALLER_INCLUDE_FOLLOW="1", SHOWCALLER_INCLUDE_SFX="1",
  SHOWCALLER_INCLUDE_LASER="1", SHOWCALLER_INCLUDE_VISUAL="1",
  SHOWCALLER_INCLUDE_MOTION="1", SHOWCALLER_INCLUDE_SOUND="1",
  SHOWCALLER_INCLUDE_CUSTOM="0",

  MARKER_SETUP_ENABLE_DIRECTOR="1", MARKER_SETUP_ENABLE_LIGHT="1",
  MARKER_SETUP_ENABLE_FOLLOW="1", MARKER_SETUP_ENABLE_SFX="1",
  MARKER_SETUP_ENABLE_LASER="1", MARKER_SETUP_ENABLE_VISUAL="1",
  MARKER_SETUP_ENABLE_MOTION="1", MARKER_SETUP_ENABLE_SOUND="1",
  MARKER_SETUP_ENABLE_CUSTOM="1", MARKER_SETUP_NAME_CUSTOM="Custom",
  MARKER_SETUP_HOTKEY_DIRECTOR="", MARKER_SETUP_HOTKEY_LIGHT="",
  MARKER_SETUP_HOTKEY_FOLLOW="", MARKER_SETUP_HOTKEY_SFX="",
  MARKER_SETUP_HOTKEY_LASER="", MARKER_SETUP_HOTKEY_VISUAL="",
  MARKER_SETUP_HOTKEY_MOTION="", MARKER_SETUP_HOTKEY_SOUND="",
  MARKER_SETUP_HOTKEY_CUSTOM="", MARKER_SETUP_HOTKEY_GLOBAL="",

  SHOW_INACTIVE_SONGS="1",

  ADV_TIMEBASE_SAFETY="EVERY_FUNCTION", ADV_MASTER_SEND_SAFETY="EVERY_FUNCTION",
  ADV_MIDI_OUTPUT_FORCE="PLUGIN_START", ADV_TC_OUTPUT_FORCE="PLUGIN_START",
  ADV_MARKER_DISPLAY_SAFETY="PLUGIN_START", ADV_LOCK_SAFETY="OFF",

  AUTO_RUNTIME_SAFETY="1", FORCE_TIMEBASE="1", SHOW_CONTROL_MASTER_OFF="1",

  UI_LANGUAGE="English", UI_BRIGHTNESS="Dark", UI_PALETTE_PACK="Horpi",
}

for _,role in ipairs(DATA.TRACK_ROLE_ROWS) do
  DEFAULT_CONFIG['ROUTE_TYPE_'..role.key]=(DEFAULT_CONFIG[role.route] or ''):find('MIDI',1,true) and 'MIDI' or 'Audio'
end
for _,group in ipairs(DATA.MARKER_GROUPS) do
  DEFAULT_CONFIG['MARKER_CUE_MODE_'..group.key]=''
  DEFAULT_CONFIG['MARKER_TIME_BASE_'..group.key]=''
end

for _,group in ipairs(DATA.MARKER_GROUPS) do
  DEFAULT_CONFIG['MARKER_SETUP_COLOR_'..group.key]=table.concat({group.r,group.g,group.b},',')
end

local CONFIG = {}

function cfg_get(key, fallback)
  fallback = fallback or DEFAULT_CONFIG[key] or ""
  if UI_GLOBAL_KEYS[key] then
    local val = reaper.GetExtState(UI_SECTION, key)
    if val and val ~= "" then
      return val
    end
    return fallback
  end
  if reaper.GetProjExtState then
    local rv, val = reaper.GetProjExtState(0, CONFIG_SECTION, key)
    if rv == 1 and val and val ~= "" then
      return val
    end
    -- Read old show keys only; future saves use the current Showcaller prefix.
    if key:match("^SHOWCALLER_") then
      local legacy=("CUE".."COLLAB_")..key:sub(12)
      local old_rv,old_val=reaper.GetProjExtState(0,CONFIG_SECTION,legacy)
      if old_rv==1 and old_val and old_val~="" then return old_val end
    end
  end
  return fallback
end

function cfg_set(key, value)
  value = tostring(value or "")
  if UI_GLOBAL_KEYS[key] then
    reaper.SetExtState(UI_SECTION, key, value, true)
    return
  end
  if reaper.SetProjExtState then
    reaper.SetProjExtState(0, CONFIG_SECTION, key, value)
    local _,stored=reaper.GetProjExtState(0,CONFIG_SECTION,key)
    if (stored or "")~=value then
      error(T("settings_write_error").." "..key)
    end
  end
end

function cfg_bool(key)
  return tostring(CONFIG[key] or DEFAULT_CONFIG[key] or "0") == "1"
end

-- Upgrade only the exact old shipped defaults, never arbitrary custom colours.
-- A schema stamp prevents a later intentional choice from being migrated again.
local MARKER_LEGACY_DEFAULTS={DIRECTOR='210,210,210',LIGHT='80,170,255',FOLLOW='180,220,255',SFX='255,140,70',LASER='80,255,120',VISUAL='255,110,190',MOTION='200,120,255',SOUND='255,230,80',CUSTOM='128,128,128'}
function setup_upgrade_marker_defaults()
  if cfg_get('MARKER_PALETTE_DEFAULTS_SCHEMA','')=='0833' then
    return
  end
  for group,old in pairs(MARKER_LEGACY_DEFAULTS) do
    local key='MARKER_SETUP_COLOR_'..group
    local value=CONFIG[key]
    if value==old or (group=='VISUAL' and value=='220,0,255') then
      CONFIG[key]=DEFAULT_CONFIG[key]
    end
  end
end
function load_config()
  for k, v in pairs(DEFAULT_CONFIG) do
    CONFIG[k] = cfg_get(k, v)
  end
  -- Older shows share the Standard grid; preserve their current Live appearance.
  if cfg_get("LIVE_GRID_COLUMNS","__missing__")=="__missing__" then
    CONFIG.LIVE_GRID_COLUMNS=CONFIG.GRID_COLUMNS
  end
  setup_upgrade_marker_defaults()
  if CONFIG.EXPORT_FORMAT=="DOC" then
    CONFIG.EXPORT_FORMAT="DOCX"
  end
  if cfg_get("EXPORT_SCHEMA_VERSION","")~="1" and cfg_get("EXPORT_SPACER_1_AFTER","__missing__")=="__missing__" then
    CONFIG.EXPORT_SPACER_1_AFTER=CONFIG.EXPORT_SEPARATOR_AFTER or "";
    CONFIG.EXPORT_SPACER_1_STYLE=CONFIG.EXPORT_SEPARATOR_STYLE or "SPACE"
  end
  if cfg_get("EXPORT_SCHEMA_VERSION","")~="1" and cfg_get("OUTPUT_SETLIST","__missing__")=="__missing__" then
    CONFIG.OUTPUT_SETLIST=CONFIG.EXPORT_OUTPUT_FOLDER or ""
  end
end

load_config()

-- =============================================================================
-- [04] CUSTOMIZATION: SHARED COLORS, SIZES AND STYLE
-- =============================================================================
local ctx = reaper.ImGui_CreateContext("ShowEngine by Horpi")
local ACT_INSERT_CLICK_SOURCE = 40013
local ACT_INSERT_TIMECODE_GEN = 40208
FLAGS = reaper.ImGui_WindowFlags_AlwaysAutoResize() | reaper.ImGui_WindowFlags_NoTitleBar()

UI_METRICS = {
  button_width=97, button_height=42, spacing=6, columns=4,
  header_icon_width=26, header_icon_height=26,
  dialog_width=520, version_dialog_width=560, marker_color_width=106,
  control_height=26, small_button_height=22, update_button_width=84,
  update_row_height=28, export_action_height=52, control_fix_width=60,
  header_clock_width=102, fullscreen_clock_width=220, fullscreen_clock_height=50, icon_stroke=2,
  setup_row_height=30, table_padding_x=2, table_padding_y=2,
  table_track_tint_alpha=45,
}
local BTN_W=UI_METRICS.button_width;
local BTN_H=UI_METRICS.button_height
local CTRL_H=BTN_H;
local SPACING=UI_METRICS.spacing;
local COLS=UI_METRICS.columns
local ROW_W_TOTAL = (BTN_W*COLS)+(SPACING*(COLS-1))
local BASE_ROW_W=ROW_W_TOTAL;
local DIALOG_W=UI_METRICS.dialog_width;
local VERSION_DIALOG_W=UI_METRICS.version_dialog_width
local ROW1_BTN_W = (ROW_W_TOTAL-(SPACING*3))/4
local BTN3_W = math.floor((ROW_W_TOTAL-(SPACING*2))/3)
local BTN2_W = math.floor((ROW_W_TOTAL-SPACING)/2)
local HDR_ICON_W=UI_METRICS.header_icon_width;
local HDR_ICON_H=UI_METRICS.header_icon_height

function col(r,g,b,a)
  return reaper.ImGui_ColorConvertDouble4ToU32(r/255,g/255,b/255,(a or 255)/255)
end

local PALETTE_UI = {
  ["Horpi"] ={btn={110,170,220},act={ 70,220,220}},
  ["Classic Console"]={btn={ 72, 76, 82},act={148,153,160}},
  ["GrandMA2"] ={btn={ 62, 38, 12},act={215, 90, 8}},
  ["GrandMA3"] ={btn={ 44, 44, 52},act={175,175,185}},
  ["ChamSys"] ={btn={ 22, 62,108},act={108,142,174}},
  ["Military"] ={btn={ 52, 62, 38},act={118,105, 65}},
  ["Candy"] ={btn={105, 40,128},act={ 0,185,230}},
  ["Forest"] ={btn={ 35, 68, 44},act={ 88,132, 78}},
  ["Wood"] ={btn={ 72, 35, 16},act={155, 75, 35}},
  ["VIP Black"] ={btn={ 20, 20, 24},act={158,115, 25}},
  ["VIP White"] ={btn={170,188,212},act={ 72,148,228}},
  ["Aqua"] ={btn={ 0, 90,125},act={ 0,185,192}},
}

-- Only C_BLUE and C_CYAN change per palette. All functional colors FIXED.
C_BLUE = col(110,170,220,255)
C_CYAN = col( 70,220,220,255)
C_GREEN = col( 90,230,110,255)
C_YELL = col(245,225, 90,255)
C_RED = col(230, 90, 90,255)
C_NEXT = col(221,203,81,255) -- next-song yellow, 10% softer
C_GREY = col(105,105,105,255)
C_SEL_REORDER = C_YELL
C_SEL_DELETE = C_RED
C_SEL_VERSION = col(180,120,230,255)
C_TEXT = col( 0, 0, 0,255)
C_TEXT_LIGHT = col(235,240,245,255)
C_INACTIVE_SEP= col( 80, 60, 60,255)
C_CLOCK_SYSTEM,C_CLOCK_ACTIVE,C_CLOCK_PASSIVE=C_CYAN,C_GREEN,C_RED
C_INPUT,C_PREVIOUS=C_BLUE,C_GREY

IMPORT_COLORS={empty=C_GREY,ok=C_GREEN,missing=C_RED,unsupported=C_RED,disabled=C_YELL,track=C_RED}
UI_COLORS={}
function action_color(key,fallback)
  return UI_COLORS[key] or fallback
end

function apply_style()
  local ui = PALETTE_UI[tostring(CONFIG.UI_PALETTE_PACK or "Horpi")] or PALETTE_UI["Horpi"]
  local bf = (CONFIG.UI_BRIGHTNESS=="Light") and 1.5 or 1.0
  local function pc(v)
    return math.min(255,math.floor(v*bf+0.5))
  end
  C_BLUE = col(pc(ui.btn[1]),pc(ui.btn[2]),pc(ui.btn[3]),255)
  C_CYAN = col(pc(ui.act[1]),pc(ui.act[2]),pc(ui.act[3]),255)
  C_CLOCK_SYSTEM,C_CLOCK_ACTIVE,C_CLOCK_PASSIVE=C_CYAN,C_GREEN,C_RED
  C_INPUT=col(pc(ui.btn[1]*0.30),pc(ui.btn[2]*0.30),pc(ui.btn[3]*0.30),255)
  C_PREVIOUS=C_GREY
  UI_COLORS={
    ns_save=C_BLUE,ns_create_exit=C_GREEN,ns_create_next=C_GREEN,ns_exit=C_RED,
    es_save=C_BLUE,es_apply_exit=C_GREEN,es_apply=C_GREEN,es_exit=C_RED,
    es_previous=C_BLUE,es_next=C_BLUE,version_create=C_GREEN,version_cancel=C_RED,
    setlist_reorder=C_SEL_REORDER,setlist_delete=C_SEL_DELETE,
    manager_background=col(pc(ui.btn[1]*0.10),pc(ui.btn[2]*0.10),pc(ui.btn[3]*0.10),255),health_background=col(pc(ui.btn[1]*0.10),pc(ui.btn[2]*0.10),pc(ui.btn[3]*0.10),255),manager_delete=C_RED,manager_invalid=C_RED,manager_info=C_INPUT,manager_selected=C_CYAN,manager_loaded=C_GREEN,manager_update=C_YELL,manager_new=C_GREEN,
    meter_invalid=C_RED,version_copy_media=C_BLUE,version_copy_metrics=C_BLUE,health_ok=C_GREEN,health_warning=C_YELL,health_error=C_RED,health_unknown=C_GREY,
    clock_mute_icon=C_TEXT,table_divider=col(255,255,255,48),
    custom_empty=C_GREY,custom_saved=C_BLUE,custom_active=C_CYAN,
    custom_save_empty=C_GREEN,custom_save_overwrite=C_YELL,custom_save_idle=C_INPUT,
    setlist_active=col(100,210,135,255),setlist_version=col(180,140,230,255),
  }
end

-- =============================================================================
-- [05] LANGUAGE AND LABELS
-- =============================================================================
local LANG_IDX = 1

function apply_language()
  local lang = tostring(CONFIG.UI_LANGUAGE or "English")
  if lang=="Deutsch" then
    LANG_IDX=2
  elseif lang=="Magyar" then
    LANG_IDX=3
  else
    LANG_IDX=1
  end
end

function T(key)
  local t = TEXTS[key]
  if not t then
    return "["..tostring(key).."]"
  end
  return t[LANG_IDX] or t[1] or "["..tostring(key).."]"
end

TEXTS = {
  s_not_connected={"Not connected yet","Noch nicht verbunden","Még nincs bekötve"},
  s_help={"Help","Hilfe","Súgó"},
  s_quick_help={
    "ShowEngine quick help\n\nSave the REAPER project (Ctrl+S) to keep show settings, songs and setlists in the RPP. Keep media with the show folder.\n\nSongs: Go/Stop controls playback; Prev/Next selects a song. In Manager, selecting a setlist previews it; Load makes it current. Update changes the loaded setlist; Save new creates another. ShowEngine import/export transfers the setlist data, without media.\n\nSetup: Apply uses the edited values, Save also writes the setup; Cancel discards the draft. Standard and Live have separate grid/hide settings. Full screen belongs to Live.\n\nHealth Check reports problems. Check update compares component versions; Update currently opens the appropriate download page. MA3/OSC controls are not connected yet. The full manual will be added with the final release.",
    "ShowEngine Kurzhilfe\n\nDas REAPER-Projekt speichern (Strg+S), damit Show-Einstellungen, Songs und Setlisten in der RPP bleiben. Medien im Show-Ordner aufbewahren.\n\nSongs: Go/Stop steuert die Wiedergabe; Prev/Next wählt einen Song. Im Manager zeigt eine Auswahl die Vorschau; Load lädt die Setliste. Update ändert die geladene Setliste, Save new erstellt eine weitere. ShowEngine Import/Export überträgt Setlisten-Daten ohne Medien.\n\nSetup: Apply übernimmt Werte, Save speichert zusätzlich die Einstellungen; Cancel verwirft den Entwurf. Standard und Live haben eigene Raster-/Ausblend-Einstellungen. Vollbild gehört zu Live.\n\nHealth Check meldet Probleme. Check update vergleicht Versionen; Update öffnet derzeit die Download-Seite. MA3/OSC ist noch nicht angeschlossen. Das vollständige Handbuch folgt zur finalen Version.",
    "ShowEngine gyors súgó\n\nMentsd a REAPER-projektet (Ctrl+S): a show beállításai, dalai és setlistjei így maradnak meg az RPP-ben. A médiafájlok a show mappájába tartoznak.\n\nSongs: Go/Stop vezérli a lejátszást; Prev/Next dalt választ. Manager: a kijelölés előnézet, a Load betöltés. Az Update a betöltött setlistet frissíti, a Save new újat készít. A ShowEngine import/export a setlist adatait viszi át, média nélkül.\n\nSetup: Apply alkalmazza az értékeket, Save a beállításokat is menti; Cancel eldobja a piszkozatot. A Standard és Live rács/elrejtés külön állítható. A teljes képernyő a Live-hoz tartozik.\n\nHealth Check jelzi a hibákat. Check update összehasonlítja a verziókat; az Update jelenleg letöltési oldalt nyit. Az MA3/OSC még nincs bekötve. A teljes kézikönyv a végleges kiadáshoz készül."},
  s_open_direction={"Open direction","Öffnungsrichtung","Nyitási irány"},
  s_direction_left={"Left","Links","Balra"},
  s_direction_right={"Right","Rechts","Jobbra"},
  s_direction_center={"From center","Aus der Mitte","Középről"},
  version_audio_title={"Audio files","Audiodateien","Hangfájlok"},
  version_metrics_title={"Song settings","Songeinstellungen","Dalbeállítások"},
  hc_fx_scan_pending={"Reading FX…","FX werden gelesen…","FX olvasása…"},
  hc_fx_scan_limit={"FX scan limit","FX Prüflimit","FX vizsgálati korlát"},
  s_folders={"Folders","Folders","Folders"},
  s_import_folder={"Import","Import","Import"},
  s_tip_role={"On: enable this role in the show.","Ein: diese Rolle im Show aktivieren.","Be: engedélyezi ezt a szerepet a show-ban."},
  s_tip_pin={"On: keep this track at the top during Clean.","Ein: diese Spur bei Clean oben behalten.","Be: Clean közben felül tartja ezt a sávot."},

  s_setup_export={"Export setup","Setup exportieren","Setup export"},
  s_controls={"OSC control","OSC control","OSC vezérlés"},
  s_tip_language={"Language of the GUI.","Sprache der Oberfläche.","A GUI nyelve."},
  s_tip_palette={"Colors used by the GUI.","Farben der Oberfläche.","A GUI által használt színek."},
  s_tip_grid={"Number of columns in the song grid.","Spaltenanzahl im Songraster.","A dalrács oszlopainak száma."},
  s_tip_hide={"On: hide inactive songs in the song grid.","Ein: inaktive Songs im Raster ausblenden.","Be: elrejti az inaktív dalokat a dalrácsból."},
  s_tip_future={"Planned setting; not connected yet.","Geplante Einstellung; noch nicht verbunden.","Tervezett beállítás; még nincs bekötve."},
  s_tip_variable={"The MA3 variable that receives this value. OSC connection is not connected yet.","MA3-Variable für diesen Wert. OSC ist noch nicht verbunden.","Az értéket fogadó MA3-változó neve. Az OSC-kapcsolat még nincs bekötve."},
  s_fix_all={"Fix all","Fix all","Fix all"},
  s_fix={"Fix","Fix","Fix"},
  s_option_HOLD={"Hold button","Gedrückt halten","Nyomva tartás"},
  s_option_DOUBLE={"Double click","Doppelklick","Dupla kattintás"},
  s_option_OFF={"Disabled","Gesperrt","Tiltva"},
  s_option_ON={"Single click","Ein Klick","Egy kattintás"},
  s_option_START={"Start playback","Playback starten","Lejátszás indítása"},
  s_option_KEEP={"Keep playback","Playback beibehalten","Lejátszás megtartása"},
  s_option_STOP={"Stop playback","Playback stoppen","Lejátszás leállítása"},
  s_option_NEXT_SONG={"Stop + next song","Stop + nächster Song","Stop + következő dal"},
  s_option_BACK_TO_START={"Stop + song start","Stop + Songanfang","Stop + dal eleje"},
  s_option_STAY={"Stop","Stop","Stop"},
  s_tip_safety={"Off: block the button. On: single click. Double click: two clicks. Hold: hold the button.","Off: sperren. On: ein Klick. Double click: Doppelklick. Hold: gedrückt halten.","Off: tiltja a gombot. On: egy kattintás. Double click: dupla kattintás. Hold: nyomva tartás."},
  s_tip_end={"Choose what happens at the end of the region.","Verhalten am Regionsende wählen.","Válaszd ki, mi történjen a régió végén."},
  s_tip_after={"Stop playback: stop when navigating. Keep playback: keep the current play/stop state.","Stop playback: beim Wechsel stoppen. Keep playback: den Play/Stop-Zustand behalten.","Stop playback: váltáskor leáll. Keep playback: megtartja az aktuális lejátszás/megállás állapotot."},
  s_tip_clock={"On: detect timecode and select TC or system clock automatically.","Ein: Timecode erkennen und TC- oder Systemuhr automatisch wählen.","Be: felismeri a timecode-ot, és automatikusan TC- vagy rendszerórát választ."},

  s_muted={"Muted", "Stumm", "Némítva"},
  s_unmuted={"Unmuted", "Aktiv", "Szól"},
  s_click_mute={"Click to mute this preset.", "Zum Stummschalten dieses Presets klicken.", "Kattints a preset némításához."},
  s_click_unmute={"Click to unmute this preset.", "Zum Aktivieren dieses Presets klicken.", "Kattints a preset visszakapcsolásához."},
  s_parameter={"Parameter", "Parameter", "Parameter"},
  s_start_value={"Start", "Start", "Start"},
  s_step_value={"Step", "Schritt", "Lépés"},
  s_send_osc={"Send OSC", "Send OSC", "Send OSC"},
  s_receive_osc={"Receive OSC", "Receive OSC", "Receive OSC"},
  s_ipv4_hint={"Enter the real MA3 IP as four numbers (0–255) separated by dots. 127.0.0.1 only works on the same computer.", "Reale MA3-IP: vier Zahlen (0–255), durch Punkte getrennt. 127.0.0.1 nur am selben Rechner.", "A valódi MA3 IP: négy 0–255 szám, pontokkal elválasztva. 127.0.0.1 csak ugyanazon a gépen jó."},
  s_port_hint={"Port number: 1–65535. Choose matching ports in MA3 and SE; no universal default is assigned.", "Portnummer: 1–65535. Passende Ports in MA3 und SE einstellen; kein universeller Standard.", "Portszám: 1–65535. MA3 és SE egyező portokat használjon; nincs mindenkinek jó alapérték."},
  s_check_update={"Check update", "Prüfen", "Frissítés"},
  s_playback_end={"Region end action","Aktion am Regionsende","Régióvégi művelet"},
  s_playback_after={"Playback on song change","Playback bei Songwechsel","Lejátszás dalváltáskor"},
  s_playback_clock={"Auto clock change","Automatischer Uhrwechsel","Automatikus óraváltás"},
  s_first_position={"First song\nposition","Erste Song-\nposition","Első dal\npozíciója"},
  s_song_gap={"Gap between songs", "Abstand zwischen Songs", "Dalok közti szünet"},
  s_song_duration={"Default region\nlength","Standard-\nRegionslänge","Alapértelmezett\nrégióhossz"},
  s_beat_unit={"Beat unit", "Schlagwert", "Ütemegység"},
  s_time_signature={"Time signature", "Taktart", "Ütemmutató"},
  s_tc_gap={"Timecode gap", "Timecode-Abstand", "Timecode lépésköz"},
  s_hd_layout={"HD audio layout", "HD-Audiolayout", "HD hang elosztása"},

  s_region_length={"Region length", "Regionlänge", "Régió hossza"},
  s_first_start_time={"First song start", "Erster Songstart", "Első dal kezdete"},
  s_gap_time={"Gap", "Abstand", "Szünet"},
  s_check_short={"Check", "Prüfen", "Ellenőrzés"},
  s_update_all={"Update all", "Alle aktualisieren", "Összes frissítése"},
  s_about_description={"Show control, song versions, setlists and exports for REAPER.", "Show-Steuerung, Songversionen, Setlisten und Exporte für REAPER.", "Show-vezérlés, dalverziók, setlistek és exportok a REAPERben."},
  s_invalid_input={"Check the highlighted fields.", "Die markierten Felder prüfen.", "Ellenőrizd a pirossal jelölt mezőket."},
  s_duration_format={"hh:mm:ss", "hh:mm:ss", "hh:mm:ss"},
  s_tc_format={"hh:mm:ss.ff", "hh:mm:ss.ff", "hh:mm:ss.ff"},
  s_bpm_format={"BPM: 1–4 digits, up to 3 decimals.", "BPM: 1–4 Stellen, bis zu 3 Dezimalstellen.", "BPM: 1–4 számjegy, legfeljebb 3 tizedes."},
  s_receive={"Receive", "Empfangen", "Fogadás"},
  s_send={"Send", "Senden", "Küldés"},
  s_variable_data={"Variable / data", "Variable / Daten", "Változó / adat"},
  s_network_hint={"Use the destination computer’s IP and matching OSC ports. No address is assigned automatically.", "Ziel-IP und passende OSC-Ports verwenden. Keine automatische Adresszuweisung.", "A célgép IP-címe és egyező OSC-portok kellenek. Nincs automatikusan kiosztott cím."},
  s_update_links={"Update buttons open the official download pages.", "Update öffnet die offiziellen Downloadseiten.", "A frissítőgombok a hivatalos letöltési oldalakat nyitják meg."},

  s_preferences={"Preferences","Preferences","Preferences"},
  s_tracks={"Track roles","Track roles","Track roles"},
  s_markers={"Marker roles","Marker roles","Marker roles"},
  s_control={"Control roles","Control roles","Control roles"},
  s_playback={"Playback","Playback","Playback"},
  s_standard={"Standard mode","Standard mode","Standard mode"},
  s_live={"Live","Live","Live"},
  s_songs={"Show setup","Show setup","Show setup"},
  s_export={"Export","Export","Export"},
  s_ma3={"GrandMA3","GrandMA3","GrandMA3"},
  s_customize={"Customization","Customization","Customization"},
  s_about={"About","About","About"},
  s_pin={"Pin","Pin","Pin"},
  s_master={"Master","Master","Master"},
  s_output={"Output","Ausgang","Kimenet"},
  s_no={"No.","Nr.","Sorszám"},
  s_name={"Name","Name","Név"},
  s_active={"Active","Aktiv","Aktív"},
  s_color={"Color","Farbe","Szín"},
  s_hotkey={"Hotkey","Hotkey","Hotkey"},
  s_cue_mode={"Cue mode","Cue mode","Cue mode"},
  s_time_base={"Time base","Time base","Time base"},
  s_base_names={"Unlock base marker names","Basis-Markernamen entsperren","Alapmarker-nevek feloldása"},
  s_global_hotkey={"Global Add Marker hotkey","Globaler Add Marker-Hotkey","Globális Add Marker hotkey"},
  s_midi_type={"MIDI Type (fixed)","MIDI Type (fest)","MIDI Type (rögzített)"},
  s_channel={"Channel","Channel","Channel"},
  s_note={"Note","Note","Note"},
  s_type={"Type","Typ","Típus"},
  s_no_control={"No tracks under MIDI control","Keine Spuren unter MIDI control","Nincs sáv a MIDI control csoport alatt"},
  s_locked={"Locked","Gesperrt","Zárolva"},
  s_unlocked={"Unlocked","Entsperrt","Feloldva"},
  s_patch={"Patch","Patch","Patch"},
  s_full_range={"Full range","Alle Spuren","Teljes tartomány"},
  s_range={"No range","Nr.-Bereich","Sorszámtartomány"},
  s_missing_control={"Missing control","Regler fehlt","Hiányzó vezérlő"},
  s_missing_fx={"No FX","Kein FX","Nincs FX"},
  s_gma3_mute_tip={"Programming mute preset: MA3 OSC Go only; restore after Stop. OSC is not connected yet.","Programmierungs-Mute: nur MA3 OSC Go; nach Stop zurücksetzen. OSC noch nicht verbunden.","Programozási mute: csak MA3 OSC Go esetén; Stop után visszaáll. Az OSC még nincs bekötve."},
  s_osc_data={"Variables","Variablen","Változók"},
  s_osc_details={"Details","Details","Részletek"},
  s_osc_address={"OSC address","OSC-Adresse","OSC-cím"},
  s_osc_payload={"Data","Daten","Adatok"},
  s_local_ip={"Local IP","Lokale IP","Helyi IP"},
  s_ma3_port={"MA3 port","MA3-Port","MA3 port"},
  s_se_port={"SE port","SE-Port","SE port"},
  s_ma3_plugin={"MA3 plugin","MA3-Plugin","MA3 plugin"},
  s_ma3_osc_line={"MA3 OSC line","MA3 OSC-Zeile","MA3 OSC sor"},
  s_osc_select_tip={"Song selection only; never starts REAPER playback.","Nur Songauswahl; startet niemals REAPER-Playback.","Csak dalt választ; nem indít REAPER-lejátszást."},
  s_osc_go_tip={"MA3 Go uses the programming mute preset; Stop restores it.","MA3 Go verwendet Programmierungs-Mute; Stop setzt es zurück.","Az MA3 Go programozási mute-ot használ; Stop visszaállítja."},
  s_auto_patch={"Auto Patch","Auto Patch","Auto Patch"},
  s_start_channel={"Start channel","Startchannel","Kezdő channel"},
  s_start_note={"Start note","Startnote","Kezdő note"},
  s_channel_step={"Channel step","Channel-Schritt","Channel lépésköz"},
  s_note_step={"Note step","Note-Schritt","Note lépésköz"},
  s_prev_next={"Prev / Next during playback","Prev / Next während Playback","Prev / Next lejátszás közben"},
  s_safety={"Safety","Safety","Safety"},
  s_basis={"Default BPM basis","BPM-Basis","Alap BPM basis"},
  s_meter={"Default time signature","Standard-Taktart","Alap ütemmutató"},
  s_hd_mode={"HD mode","HD mode","HD mode"},
  s_path={"Folder path","Ordnerpfad","Mappaútvonal"},
  s_ma3_enable={"GrandMA3 enable","GrandMA3 aktivieren","GrandMA3 engedélyezése"},
  s_network={"MIDI / Network / OSC","MIDI / Network / OSC","MIDI / Network / OSC"},
  s_midi_device={"MIDI output","MIDI-Ausgang","MIDI-kimenet"},
  s_osc_in_port={"OSC input port","OSC-Eingangsport","OSC-bemeneti port"},
  s_osc_out_port={"OSC output port","OSC-Ausgangsport","OSC-kimeneti port"},
  s_function={"Function","Funktion","Funkció"},
  s_direction={"Direction","Richtung","Irány"},
  s_command={"Command","Befehl","Parancs"},
  s_variables={"Variables","Variablen","Változók"},
  s_data={"Data","Daten","Adat"},
  s_variable={"Variable name","Variablenname","Változónév"},
  s_output_unavailable={"Output unavailable","Ausgang nicht verfügbar","A kimenet nem elérhető"},
  s_duplicate_role={"Multiple tracks match this name","Mehrere Spuren mit diesem Namen","Több sávnak is ez a neve"},
  s_route_write_error={"Could not apply output; changes reverted","Ausgang nicht gesetzt; zurückgesetzt","A kimenet beállítása sikertelen; visszaállítva"},
  s_route_restore_error={"Track restore failed; use REAPER Undo","Spur-Wiederherstellung fehlgeschlagen; REAPER Undo verwenden","A sáv visszaállítása sikertelen; használd a REAPER Undo-t"},
  s_control_root_changed={"Apply the Control lookup name separately before editing its tracks.","Control-Suchnamen vor den Track-Änderungen separat anwenden.","A Control keresőnevét külön alkalmazd a hozzá tartozó sávok szerkesztése előtt."},
  s_control_global_apply={"Control settings","Control-Einstellungen","Control beállítások"},
  s_control_type_add={"Add","Hinzufügen","Hozzáadás"},
  s_control_type_invalid={"Enter a valid Type name (not +).","Gültigen Typnamen eingeben (nicht +).","Adj meg érvényes típusnevet (nem +)."},
  s_control_missing_channel={"No channel","Kanal fehlt","Nincs CH"},
  s_control_missing_note={"No note","Note fehlt","Nincs note"},
  s_keep={"Keep","Behalten","Megtartás"},
  s_details={"Details","Details","Részletek"},
  s_control_apply_before_fix={"Apply or cancel pending Control edits before Fix.","Control-Änderungen vor Fix anwenden oder verwerfen.","Fix előtt alkalmazd vagy vond vissza a Control-módosításokat."},
  s_control_fix_manual={"Missing/incomplete or ambiguous FX needs manual repair; no existing FX was replaced.","Fehlendes/unvollständiges oder mehrdeutiges FX manuell reparieren; kein FX ersetzt.","Hiányzó/hiányos vagy többértelmű FX: kézi javítás szükséges; meglévő FX-et nem cseréltünk le."},
  s_action_write_error={"Could not register marker actions","Marker-Aktionen nicht registriert","A marker actionök regisztrálása sikertelen"},
  s_set_shortcut={"Set key…","Taste…","Billentyű…"},
  s_hotkey_reaper={"Click to assign a REAPER shortcut. REAPER owns these machine-wide bindings; Setup Cancel does not undo them. ShowEngine must be running.","REAPER-Tastenkürzel per Klick. Diese Rechner-Zuordnung wird durch Setup-Abbrechen nicht zurückgesetzt. ShowEngine muss laufen.","Kattints a REAPER-billentyű hozzárendeléséhez. Ez gépi REAPER-beállítás; a Setup Cancel nem vonja vissza. A ShowEngine-nek futnia kell."},
  s_export_palette={"Export color palette","Exportfarbpalette","Export színpaletta"},
  s_hide_inactive={"Hide inactive songs","Inaktive Songs ausblenden","Inaktív dalok rejtése"},
  s_live_fullscreen={"Full screen","Vollbild","Teljes képernyő"},
  s_pending_hint={"Grey controls show the planned Setup fields; their functions are not connected yet.","Graue Felder zeigen die geplanten Setup-Einstellungen; ihre Funktionen sind noch nicht angebunden.","A szürke vezérlők a tervezett Setup-mezőket mutatják; a funkciójuk még nincs bekötve."},

  hc_fx_channel_missing={"Output channel control missing","Ausgangskanal fehlt","Output channel vezérlő hiányzik"},
  hc_fx_note_missing={"Output note control missing","Ausgangsnote fehlt","Output note vezérlő hiányzik"},
  hc_device_closed={"Audio device is not open","Audiogerät nicht geöffnet","Az audioeszköz nincs megnyitva"},
  hc_api_unavailable={"REAPER did not provide this value","REAPER liefert diesen Wert nicht","A REAPER nem adta vissza ezt az értéket"},
  hc_timebase_ok={"Project timebase: time","Projektzeitbasis: Zeit","Projekt timebase: idő"},
  hc_midi_devices_found={"Named output slots","Benannte Ausgangsslots","Névvel rendelkező kimeneti slotok"},

  ex_section_data={"Data","Daten","Adatok"},ex_section_markers={"Markers","Marker","Markerek"},ex_section_custom={"Customization","Anpassung","Megjelenés"},ex_section_export={"Export","Export","Export"},
  ex_color_type={"Color type","Farbtyp","Színtípus"},
  ex_no_columns={"Enable at least one export field","Mindestens ein Exportfeld aktivieren","Legalább egy exportmezőt kapcsolj be"},

  manager_year={"Year","Jahr","Év"},manager_month={"Month","Monat","Hónap"},manager_day={"Day","Tag","Nap"},
  hc_before={"Before region","Vor Region","Régió előtt"},hc_after={"After region","Nach Region","Régió után"},
  hc_start_early={"Starts early by","Startet früher um","Korábban indul:"},hc_start_late={"Starts late by","Startet später um","Később indul:"},
  hc_end_late={"Ends late by","Endet später um","Később ér véget:"},
  hc_update_check={"Check updates","Updates prüfen","Frissítések ellenőrzése"},
  hc_update_busy={"Checking…","Prüfung…","Ellenőrzés…"},hc_update_failed={"Could not check","Prüfung fehlgeschlagen","Nem ellenőrizhető"},
  hc_update_current={"Up to date","Aktuell","Naprakész"},hc_update_available={"Update available","Update verfügbar","Van újabb verzió"},
  hc_update_local={"Local release folder","Lokaler Releaseordner","Helyi release mappa"},
  hc_update_no_source={"No release source configured","Keine Releasequelle eingerichtet","Nincs megadott kiadási forrás"},
  ex_info={"Info sheet","Info sheet","Info sheet"},ex_order={"No.","Nr.","Sorszám"},ex_note={"Note","Notiz","Jegyzet"},
  ex_tc_in={"Timecode start","Timecode Start","Timecode kezdete"},ex_tc_out={"Timecode end","Timecode Ende","Timecode vége"},ex_time_in={"Time start","Zeit Start","Idő kezdete"},ex_time_out={"Time end","Zeit Ende","Idő vége"},ex_duration={"Duration","Dauer","Időtartam"},ex_pyro={"Pyro indication","Pyro-Kennzeichnung","Pyro jelzés"},
  ex_all={"All","Alle","Mind"},ex_color={"Color","Farbe","Szín"},ex_song_slice={"Song slice","Songteilung","Dalonként"},ex_type_slice={"Type slice","Typteilung","Típusonként"},
  ex_type={"Export type","Exporttyp","Export típusa"},ex_format_label={"File format","Dateiformat","Fájlformátum"},
  ex_kind_setlist={"Setlist"},ex_kind_markers={"Markers","Marker","Markerek"},ex_kind_control={"Control"},
  ex_separator={"After songs","Nach Songs","Dalok után"},ex_separator_gap={"Space / empty","Leerraum","Üres hely"},
  ex_separator_too_large={"Spacer %s: song position %s is too large. Maximum: %s.","Trenner %s: Songposition %s ist zu groß. Maximum: %s.","Elválasztó %s: a(z) %s sorszám túl nagy. Maximum: %s."},
  ex_separator_too_small={"Spacer %s: song position %s must be at least 1.","Trenner %s: Songposition %s muss mindestens 1 sein.","Elválasztó %s: a(z) %s sorszámnak legalább 1-nek kell lennie."},
  ex_separator_invalid={"Use song positions, e.g. 1,7,9","Songpositionen verwenden, z.B. 1,7,9","Sorszámokat adj meg, pl. 1,7,9"},
  ex_go={"Export"},ex_not_ready={"This format follows in the next export round.","Dieses Format folgt im nächsten Exportschritt.","Ez a formátum a következő exportkörben készül el."},
  ex_folder_none={"Project export folder","Projekt-Exportordner","Projekt exportmappája"},
  ex_on={"On","Ein","Be"},ex_off={"Off","Aus","Ki"},ex_format_se={"ShowEngine file"},

  hc_item_timebase_issue={"Items use beat timebase / auto-stretch","Items verwenden Beat-Zeitbasis / Auto-Stretch","Itemek beat időalapot / auto-stretchet használnak"},
  hc_timebase_issue={"Track timebase is not Time","Spur-Zeitbasis ist nicht Time","A sáv időalapja nem Time"},
  hc_fx_offline={"Mapper is offline","Mapper ist offline","A mapper offline"},
  hc_fx_bypass={"Mapper is bypassed","Mapper ist deaktiviert","A mapper ki van kapcsolva"},
  hc_fx_duplicate={"Multiple mapper effects","Mehrere Mapper-Effekte","Több mapper effekt"},
  hc_midi_same={"Channel: Same (input-dependent)","Kanal: Same (eingangsabhängig)","Csatorna: Same (bemenettől függ)"},
  split_hd_link={"Timecode audio uses the HD file (stereo split)","Timecode-Audio verwendet die HD-Datei (Stereo-Split)","A timecode audio a HD-fájlt használja (stereo split)"},
  version_bounds_confirm={"Source items cross the song region. These entire items will NOT be copied. Continue?","Quell-Items überschreiten die Song-Region. Diese Items werden NICHT kopiert. Fortfahren?","A forrás itemjei kilógnak a dal régiójából. Ezek az itemek egyáltalán NEM lesznek másolva. Folytatod?"},
  manager_selected_tag={"Selected","Auswahl","Kijelölt"},
  manager_loaded_tag={"Loaded","Geladen","Betöltött"},
  manager_date_choose={"Choose date","Datum wählen","Dátum kiválasztása"},
  manager_date_none={"Any / omitted","Beliebig / ohne","Bármely / kihagyva"},
  manager_date_apply={"Apply date","Datum übernehmen","Dátum alkalmazása"},
  manager_clear_search={"Clear search","Suche leeren","Keresők törlése"},
  hc_late_start={"Main item starts after region","Haupt-Item beginnt nach der Region","A fő item később indul a régiónál"},
  hc_route_mismatch={"Configured output not found","Konfigurierter Ausgang fehlt","A beállított kimenet nem található"},
  hc_route_unchecked={"Output could not be verified","Ausgang nicht geprüft","A kimenet nem ellenőrizhető"},

  manager_required={"Band, venue and a valid date are required.","Band, Ort und ein gültiges Datum sind erforderlich.","Előadó, helyszín és érvényes dátum szükséges."},
  hc_current_setlist={"Current setlist","Aktuelle Setlist","Aktuális setlist"},
  hc_song_counts={"Songs"},

  hc_update_action={"Update","Update","Frissítés"},
  manager_date_optional={"Year / month / day: each can be omitted.","Jahr / Monat / Tag: einzeln optional.","Év / hónap / nap: külön-külön elhagyhatók."},
  hc_role={"Role","Rolle","Szerepkör"},
  hc_expected={"Expected name","Erwarteter Name","Elvárt név"},
  hc_found={"Found name","Gefundener Name","Talált név"},
  hc_route={"Configured route","Konfig. Route","Beállított routing"},
  hc_result={"Issue","Problem","Hiba"},
  hc_track={"Track","Spur","Sáv"},
  hc_channel={"Channel","Kanal","Csatorna"},
  hc_note={"Note","Note","Note"},
  hc_name_empty={"Expected track name is empty","Erwarteter Spurname leer","Üres elvárt sávnév"},
  hc_unique={"Name is not unique","Name nicht eindeutig","Nem egyértelmű sávnév"},
  hc_name_diff={"Name differs","Name abweichend","Eltérő sávnév"},
  hc_completed_ok={"No issues found in the completed checks.","Keine Fehler in den ausgeführten Prüfungen.","Az elvégzett ellenőrzések nem találtak hibát."},
  hc_partial={"No known issues; remaining checks pending.","Keine bekannten Fehler; weitere Prüfungen folgen.","Nincs ismert hiba; a többi ellenőrzés még készül."},
  hc_scope={"Track names, configured output paths and MIDI mapper values are checked. Open audio device, named MIDI output slots and project timebase are inspected.","Spurnamen, konfigurierte Ausgangswege und MIDI-Mapper werden geprüft. Offenes Audiogerät, benannte MIDI-Ausgänge und Projektzeitbasis werden geprüft.","Sávnevek, beállított kimeneti útvonalak és MIDI mapperértékek ellenőrizve. Nyitott audioeszköz, elnevezett MIDI-kimenetek és projekt timebase ellenőrizve."},
  hc_empty_control={"No MIDI control leaf tracks","Keine MIDI-Control-Endspuren","Nincsenek MIDI control alsávok"},
  hc_layout={"Region bounds","Regionsgrenzen","Régióhatárok"},
  hc_outside_marker={"Marker outside song regions","Marker außerhalb Songregionen","Dalrégión kívüli marker"},
  hc_outside_item={"Item outside/crossing a song region","Item außerhalb/über Songgrenze","Dalrégión kívüli vagy túlnyúló item"},
  hc_no_regions={"No song regions; boundary check unavailable.","Keine Songregionen; Grenzprüfung nicht möglich.","Nincs dalrégió; határellenőrzés nem végezhető."},
  hc_layout_scope={"Read-only boundary warnings; intentional outside content may also be listed.","Nur lesende Grenzwarnungen; beabsichtigte externe Inhalte möglich.","Csak olvasó határjelzés; szándékosan külső tartalom is szerepelhet."},
  hc_checked_tracks={"Inspected track roles","Geprüfte Spurenrollen","Vizsgált sávszerepek"},
  hc_checked_control={"Inspected MIDI control tracks","Geprüfte MIDI-Control-Spuren","Vizsgált MIDI control sávok"},
  manager_weekdays={"Mo,Tu,We,Th,Fr,Sa,Su","Mo,Di,Mi,Do,Fr,Sa,So","H,K,Sze,Cs,P,Szo,V"},
  manager_export_path={"File path","Dateipfad","Fájlútvonal"},
  manager_overwrite={"Replace existing file?","Vorhandene Datei ersetzen?","Felülírjuk a meglévő fájlt?"},
  manager_band={"Band","Band","Előadó"},
  manager_not_loaded={"Not loaded","Nicht geladen","Nincs betöltve"},
  manager_se_import={"Import for\nShowEngine"},
  manager_se_export={"Export for\nShowEngine"},
  manager_import_title={"SE setlist import","SE Setlist-Import","SE setlist import"},
  manager_transfer_tip={"ShowEngine setlist data only; no media or document export.","Nur ShowEngine-Setlistdaten; keine Medien oder Dokumente.","Csak ShowEngine setlistadatok; nem média- vagy dokumentumexport."},
  manager_import_ready={"Matches found. Import adds a saved list; Load applies it.","Zuordnungen gefunden. Import speichert eine Liste; Laden wendet sie an.","Megfeleltetés kész. Az Import mentett listát ad hozzá; a Load alkalmazza."},
  manager_import_missing={"Missing or ambiguous song/version; import blocked.","Fehlender oder mehrdeutiger Song/Version; Import gesperrt.","Hiányzó vagy nem egyértelmű dal/verzió; import letiltva."},
  manager_no_info={"No info","Keine Info","Nincs infó"},
  manager_info={"Info"},
  manager_info_limit={"Info: maximum 120 characters; existing longer notes are preserved.","Info: maximal 120 Zeichen; längere vorhandene Notizen bleiben erhalten.","Info: legfeljebb 120 karakter; a régi hosszabb szöveg megmarad."},
  manager_date_invalid={"Invalid date combination","Ungültige Datumskombination","Érvénytelen dátumkombináció"},
  manager_date_hint={"Year / month / day (month and day optional)","Jahr / Monat / Tag (Monat und Tag optional)","Év / hónap / nap (hónap és nap elhagyható)"},
  manager_delete_pick={"Select setlists to delete; press Delete again. Esc cancels.","Setlists auswählen; erneut Löschen drücken. Esc bricht ab.","Jelöld ki a törlendő setlisteket, majd újra Törlés. Esc megszakítja."},
  manager_deleted={"Saved setlists deleted. Songs and media preserved.","Gespeicherte Setlists gelöscht. Songs und Medien bleiben erhalten.","Mentett setlistek törölve. Dalok és média megmaradtak."},
  hc_setup={"Project timebase","Projektzeitbasis","Projekt timebase"},
  hc_track_names={"Role assignments / track names","Rollenzuordnung / Spurnamen","Szerepkörök / sávnevek"},
  hc_control_fx={"Mapper JSFX presence and channel support","Mapper-JSFX und Kanalsteuerung","Mapper JSFX jelenléte és csatornaállítás"},
  hc_control_values={"Empty / invalid channel and note values","Leere / ungültige Kanal- und Notenwerte","Üres / hibás channel és note értékek"},
  hc_control_route={"Control MIDI output / routing","Control-MIDI-Ausgang / Routing","Control MIDI kimenet / routing"},
  hc_category_pending={"Preparation in progress","In Vorbereitung","Előkészítés alatt"},
  manager_no_match={"No matching setlists","Keine passenden Setlists","Nincs megfelelő setlist"},
  manager_unsaved={"Current setlist has unsaved changes","Aktuelle Setlist hat ungespeicherte Änderungen","A jelenlegi setlist módosításai nincsenek mentve"},
  manager_selection_tip={"Selected for Load. Update applies to the loaded setlist (green outline).","Auswahl für Laden. Aktualisieren betrifft die geladene Setlist (grüner Rahmen).","Kijelölés: Load célja. Az Update a betöltött setlistet frissíti (zöld keret)."},
  meter_help={"Numerator: 1–64. Denominator: 1, 2, 4, 8, 16, 32, 64.","Zähler: 1–64. Nenner: 1, 2, 4, 8, 16, 32, 64.","Számláló: 1–64. Nevező: 1, 2, 4, 8, 16, 32, 64."},
  meter_invalid_value={"Invalid time signature: ","Ungültige Taktart: ","Érvénytelen ütemmutató: "},
  export_csv_setlist={"Export setlist CSV","Setlist CSV export","Setlist CSV export"},
  export_csv_markers={"Export markers CSV","Marker CSV export","Marker CSV export"},
  export_csv_hint={"CSV: active songs from the selected saved setlist. Logo applies to future visual exports.","CSV: aktive Songs der gespeicherten Setlist. Logo für spätere visuelle Exporte.","CSV: a kiválasztott mentett setlist aktív dalai. A logó a későbbi képes exportokhoz tartozik."},
  hc_preparation={"Preparation — checks not enabled","Vorbereitung — Prüfungen nicht aktiv","Előkészítés — ellenőrzések még nem aktívak"},
  pos_BOTTOM_RIGHT={"Bottom right","Unten rechts","Jobb lent"},
  pos_BOTTOM_CENTER={"Bottom center","Unten mittig","Közép lent"},
  pos_BOTTOM_LEFT={"Bottom left","Unten links","Bal lent"},
  pos_TOP_RIGHT={"Top right","Oben rechts","Jobb fent"},
  pos_TOP_CENTER={"Top center","Oben mittig","Közép fent"},
  pos_TOP_LEFT={"Top left","Oben links","Bal fent"},
  export_pending={"Export engine follows in the export round. Setlist selection and logo import are ready.","Exportmodul folgt im Export-Schritt. Setlistwahl und Logoimport sind bereit.","Az exportmotor az exportkörben készül el. A setlistválasztás és logóimport működik."},
  logo_missing={"Logo file missing or unreadable","Logodatei fehlt oder ist unlesbar","A logófájl hiányzik vagy nem olvasható"},
  logo_invalid={"Use a valid PNG or JPEG image (max 10 MB).","Gültiges PNG/JPEG verwenden (max. 10 MB).","Érvényes PNG/JPEG kép kell (max. 10 MB)."},
  logo_save_project={"Save the REAPER project before importing a logo.","REAPER-Projekt vor dem Logoimport speichern.","Logóimport előtt mentsd a REAPER-projektet."},
  info_position={"Info position","Infoposition","Infó helye"},
  logo_position={"Logo position","Logoposition","Logó helye"},
  logo_title={"Export logo","Exportlogo","Exportlogó"},
  logo_remove={"Remove logo","Logo entfernen","Logó eltávolítás"},
  logo_import={"Import logo","Logo importieren","Logó import"},
  hc_setlists={"Saved setlists","Gespeicherte Setlists","Mentett setlistek"},
  hc_counts={"Songs / active / inactive","Songs / aktiv / inaktiv","Dalok / aktív / passzív"},
  hc_midi_device={"MIDI device","MIDI-Gerät","MIDI eszköz"},
  hc_audio={"Audio device","Audiogerät","Audioeszköz"},
  hc_no_errors={"No detected errors in this view.","Keine erkannten Fehler in dieser Ansicht.","Nincs észlelt hiba ebben a nézetben."},
  hc_update_unknown={"Update availability not checked","Update-Verfügbarkeit nicht geprüft","Frissítés elérhetősége nem ellenőrzött"},
  hc_midi_collision={"Same channel + note","Gleicher Kanal + Note","Azonos channel + note"},
  hc_midi_setup={"Invalid channel/note settings","Ungültige Kanal-/Notenwerte","Hibás channel/note beállítás"},
  hc_fx_old={"FX needs both output note and channel controls","FX benötigt Ausgangsnote und Ausgangskanal","Az FX-ben output note és channel állítás is kell"},
  hc_fx_missing={"No output note/channel FX","Kein Ausgangsnote/Kanal-FX","Nincs output note/channel FX"},
  hc_master_error={"Master send differs","Master-Send abweichend","Eltérő Master send"},
  hc_route_pending={"Output routing not verified","Ausgangsrouting nicht geprüft","Kimeneti routing nem ellenőrzött"},
  hc_fix_timebase={"Restore timebase","Zeitbasis herstellen","Timebase helyreállítás"},
  hc_project_timebase={"Project timebase is not Time; review Project Settings.","Projektzeitbasis ist nicht Time; Projekteinstellungen prüfen.","A projekt timebase nem Time; ellenőrizd a Project Settingsben."},
  hc_timebase_error={"Timebase/stretch differs","Zeitbasis/Stretch abweichend","Eltérő timebase/nyújtás"},
  hc_timebase={"Timebase / stretch","Zeitbasis / Stretch","Timebase / nyújtás"},
  hc_duplicates={"Duplicate track name","Doppelter Spurname","Több azonos sávnév"},
  hc_missing={"Missing","Fehlt","Hiányzik"},
  hc_unknown={"Not checked","Nicht geprüft","Nem ellenőrzött"},

  hc_updates={"Updates","Updates","Frissítések"},
  hc_control={"MIDI control","MIDI control","MIDI vezérlés"},
  hc_tracks={"Tracks","Spuren","Sávok"},
  hc_summary={"Summary","Übersicht","Összegzés"},
  clock_muted_tip={"Timecode exists; both TC tracks are muted.","Timecode vorhanden; beide TC-Spuren stumm.","Van timecode; mindkét TC-sáv néma."},
  live_hold_tip={"Hold for 0.7 s","0,7 s gedrückt halten","Tartsd nyomva 0,7 másodpercig"},
  live_step_KEEP={"Keep playing","Weiterspielen","Lejátszás folytatása"},
  live_step_STOP={"Stop","Stopp","Megáll"},
  live_step={"After song/marker navigation","Nach Song-/Markerwechsel","Dal-/markerlépés után"},
  live_access_HOLD={"Hold","Gedrückt halten","Hosszú nyomás"},
  live_access_DOUBLE={"Double click","Doppelklick","Dupla kattintás"},
  live_access_ON={"On","Ein","Engedélyezve"},
  live_access_OFF={"Off","Aus","Tiltva"},
  live_clock={"Clock switch","Uhr umschalten","Óra váltása"},
  live_clean={"Clean"},
  live_custom={"Custom presets / save","Custom-Presets / Speichern","Custom mentés / előhívás"},
  live_mutes={"Mute buttons","Mute-Tasten","Némítógombok"},
  live_nav={"Prev / Next song","Vorheriger / nächster Song","Előző / következő dal"},
  live_transport={"Go / Stop"},
  live_setlist={"Setlist buttons","Setlist-Tasten","Setlist gombok"},
  live_controls={"Live controls","Live-Bedienung","Live vezérlés"},
  manager_selected_label={"Selected: ","Ausgewählt: ","Kijelölve: "},
  manager_loaded_label={"Loaded: ","Geladen: ","Betöltve: "},
  manager_stale={"Songs or versions are missing. Nothing was loaded; update or save a corrected setlist.","Songs oder Versionen fehlen. Nichts geladen; Setlist korrigieren.","Hiányzó dal vagy verzió. Nem történt betöltés; javítsd és mentsd a setlistet."},
  manager_corrupt={"Saved setlist data is invalid; nothing was overwritten.","Ungültige Setlistdaten; nichts überschrieben.","Hibás setlistadat; semmit nem írtunk felül."},
  manager_busy={"Stop playback and finish editing first.","Wiedergabe stoppen und Bearbeitung abschließen.","Előbb állítsd le a lejátszást és zárd le a szerkesztést."},
  manager_name_required={"Enter a setlist name.","Setlistname eingeben.","Adj nevet a setlistnek."},
  manager_loaded_msg={"Setlist loaded.","Setlist geladen.","Setlist betöltve."},
  manager_saved={"Setlist saved.","Setlist gespeichert.","Setlist elmentve."},
  manager_empty={"No saved setlists yet.","Noch keine Setlists gespeichert.","Még nincs mentett setlist."},

  manager_date={"Date","Datum","Dátum"},
  manager_venue={"Venue","Spielort","Helyszín"},

  manager_name={"Setlist name","Setlistname","Setlist neve"},
  manager_new={"Save new","Neu speichern","Új mentése"},
  manager_update={"Update","Aktualisieren","Felülírás"},
  manager_load={"Load","Laden","Betöltés"},
  tab_export={"Export"},
  tab_manager={"Setlist manager","Setlist manager","Setlist kezelő"},
  setup_custom_2={"Custom mute 2"},
  version_unknown_markers={"Unclassified","Ohne Typ","Típus nélküli"},
  version_no_control={"No Control group tracks","Keine Control-Gruppenspuren","Nincsenek Control csoportsávok"},
  version_select_none={"None","Keine","Egyik sem"},
  version_select_all={"ALL","Alle","Mind"},
  version_copy_midi={"Copy MIDI items","MIDI-Items kopieren","MIDI itemek másolása"},
  version_copy_markers={"Copy markers","Marker kopieren","Markerek másolása"},
  version_custom={"Custom","Eigene Werte","Egyéni"},
  custom_overwrite_tip={"Replace saved preset","Gespeichertes Preset ersetzen","Mentett beállítás felülírása"},
  custom_empty_tip={"Empty preset","Leerer Speicherplatz","Üres mentési hely"},
  custom_save_tip={"Choose a slot to save. Esc cancels.","Speicherplatz wählen. Esc bricht ab.","Válassz mentési helyet. Esc: mégsem."},
  marker_selector={"Marker type","Markertyp","Markertípus"},
  marker_next={"Next\nmarker","Nächster\nmarker","Következő\nmarker"},
  marker_prev={"Prev\nmarker","Vorheriger\nmarker","Előző\nmarker"},
  version_copy_all={"Copy all","Alle kopieren","Mindet másol"},
  import_state_track={"Role track is missing or disabled","Rollenspur fehlt oder ist deaktiviert","A szerep sávja hiányzik vagy ki van kapcsolva"},
  import_state_disabled={"Generation / import is switched off","Generierung / Import ist ausgeschaltet","A generálás / import ki van kapcsolva"},
  import_state_unsupported={"Unsupported media for this role","Ungeeignetes Medienformat","Ehhez a szerephez nem megfelelő média"},
  import_state_missing={"Missing or empty media","Fehlende oder leere Medien","Hiányzó vagy üres média"},
  import_state_ok={"Import ready","Import bereit","Importálható"},
  import_state_empty={"No file selected","Keine Datei gewählt","Nincs kiválasztott fájl"},
  version_generate={"Generate","Generieren","Generálás"},
  settings_applied={"Applied.","Übernommen.","Alkalmazva."},
  settings_saved={"Saved.","Gespeichert.","Mentve."},
  settings_write_error={"Settings could not be saved.","Einstellungen konnten nicht gespeichert werden.","Nem sikerült menteni a beállításokat."},
  ns_custom_length={"Custom","Eigene","Egyéni"},
  ns_import_length={"Song length","Songlänge","Dalhossz"},
  ns_basis={"BPM basis","BPM-Basis","BPM-alap"},
  es_basis={"BPM basis","BPM-Basis","BPM-alap"},
  ns_meter={"Time signature","Taktart","Ütemmutató"},
  es_meter={"Time signature","Taktart","Ütemmutató"},
  invalid_basis={"Invalid BPM basis.","Ungültige BPM-Basis.","Hibás BPM-alap."},
  tempo_write_error={"Could not write the tempo marker.","Tempomarker konnte nicht geschrieben werden.","A tempómarker írása nem sikerült."},
  version_title={"Create song version","Songversion erstellen","Új dalverzió"},
  version_version_note={"Version note","Versionsnotiz","Verzió megjegyzés"},
  version_general_note={"Note","Notiz","Megjegyzés"},
  version_length={"Region length","Regionslänge","Régió hossza"},

  version_copy={"Copy original","Original kopieren","Eredeti másolása"},

  version_import={"Import new","Neu importieren","Új importálása"},
  version_tc_start={"Timecode"},
  version_fps={"FPS"},
  version_bpm={"BPM"},
  version_basis={"BPM basis","BPM-Basis","BPM-alap"},
  version_meter={"Time signature","Taktart","Ütemmutató"},
  version_cancel={"Cancel","Abbrechen","Mégse"},
  ns_import_SONG={"Song"},
  ns_import_LIVE={"Live"},
  ns_import_HD_AUDIO={"HD"},
  ns_import_DRUM_STEM={"Stem"},
  ns_import_TC_SMPTE={"Timecode"},
  ns_import_TC_MIDI={"MIDI TC"},
  ns_import_CLICK={"Click"},
  ns_import_VISUAL={"Visual"},
  ns_import_TEMPO={"BPM"},
  ns_import_MARKERS={"Markers"},
  ns_import_MIDI_CTRL={"MIDI Control"},
  es_import_SONG={"Song"},
  es_import_LIVE={"Live"},
  es_import_HD_AUDIO={"HD"},
  es_import_DRUM_STEM={"Stem"},
  es_import_TC_SMPTE={"Timecode"},
  es_import_TC_MIDI={"MIDI TC"},
  es_import_CLICK={"Click"},
  es_import_VISUAL={"Visual"},
  es_import_TEMPO={"BPM"},
  es_import_MARKERS={"Markers"},
  es_import_MIDI_CTRL={"MIDI Control"},
  version_SONG={"Song"},
  version_LIVE={"Live"},
  version_HD_AUDIO={"HD"},
  version_DRUM_STEM={"Stem"},
  version_TC_SMPTE={"SMPTE"},
  version_TC_MIDI={"MIDI TC"},
  version_CLICK={"Click"},
  version_VISUAL={"Visual"},
  version_TEMPO={"BPM"},
  version_MARKERS={"Markers"},
  version_MIDI_CTRL={"MIDI Control"},
  ns_tc_import_tip={"Imported SMPTE: set its start and FPS manually. MIDI uses these values; audio is not decoded.","SMPTE-Import: Start und FPS manuell setzen. MIDI nutzt diese Werte; Audio wird nicht dekodiert.","Importált SMPTE: kézzel add meg a kezdést és az FPS-t. A MIDI ezeket használja; a hangból nem olvasunk timecode-ot."},
  es_tc_import_tip={"Imported SMPTE: set its start and FPS manually. MIDI uses these values; audio is not decoded.","SMPTE-Import: Start und FPS manuell setzen. MIDI nutzt diese Werte; Audio wird nicht dekodiert.","Importált SMPTE: kézzel add meg a kezdést és az FPS-t. A MIDI ezeket használja; a hangból nem olvasunk timecode-ot."},
  version_tc_import_tip={"Imported SMPTE: set its start and FPS manually. MIDI uses these values; audio is not decoded.","SMPTE-Import: Start und FPS manuell setzen. MIDI nutzt diese Werte; Audio wird nicht dekodiert.","Importált SMPTE: kézzel add meg a kezdést és az FPS-t. A MIDI ezeket használja; a hangból nem olvasunk timecode-ot."},
  invalid_meter={"Invalid time signature","Ungültige Taktart","Érvénytelen ütemmutató"},
  marker_all={"ALL","Alle","Mind"},
  context_prev={"Prev song","Vorheriger song","Előző dal"},
  context_next={"Next song","Nächster song","Következő dal"},
  home_new_version={"Create song\nversion","Songversion\nerstellen","Új dalverzió\nlétrehozása"},
  es_save_default={"Save default","Standard","Alap mentés"},

  es_length={"Region length","Regionslänge","Régióhossz"},
  es_bpm={"BPM"},
  ns_bpm={"BPM"},
  es_timecode={"Timecode"},
  es_fps={"FPS"},
  ns_fps={"FPS"},
  es_midi={"MIDI"},
  ns_midi={"MIDI"},
  setup_presets={"Mute presets (checked = audible)","Mute-Presets (Haken = hörbar)","Némítási beállítások (pipa = szól)"},
  setup_live={"Show mode"},
  setup_custom={"Custom mute 1"},
  setup_pins={"Clean: pin tracks to top","Clean: Spuren oben fixieren","Clean: sávok felülre rögzítése"},
  about_title={"About ShowEngine","Über ShowEngine","ShowEngine névjegy"},
  about_close={"Close","Schliessen","Bezárás"},
  import_SONG={"Song"},
  import_HD_AUDIO={"HD"},
  import_LIVE={"Live"},
  import_DRUM_STEM={"Stem"},
  import_TC_SMPTE={"TC"},
  import_CLICK={"Click"},
  import_VISUAL={"Visual"},

  mute_song={"Official\nsong","Official\nsong","Eredeti\ndal"},mute_live={"Live\nrecording","Live\naufnahme","Élő\nfelvétel"},
  invalid_bpm={"Invalid BPM / basis","Invalid BPM / basis","Érvénytelen BPM / alapérték"},
  invalid_tc={"Invalid timecode","Invalid timecode","Érvénytelen timecode"},
  song_changed={"Song boundaries changed; reopen Edit Song","Song boundaries changed; reopen Edit Song","Megváltoztak a dalhatárok; nyisd újra az Edit Song ablakot"},
  stop_before_edit={"Stop playback before changing song data.","Stop playback before changing song data.","Daladatok módosítása előtt állítsd le a lejátszást."},
  app_name={"ShowEngine"},
  role_song={"Official song","Official song","Eredeti dal"},
  role_live={"Live recording","Live recording","Élő felvétel"},
  clock_auto={"Automatic clock","Automatic clock","Automatikus óra"},
  grid_cols={"Grid columns","Grid columns","Rács oszlopai"},
  grid_rows={"Visible grid rows","Visible grid rows","Látható sorok"},
  custom={"Custom","Custom","Egyéni"},
  song_length={"Song length","Song length","Dal hossza"},
  save_custom={"Save custom","Save custom","Custom ment"},
  live_mode={"Live"},
  clean={"Restore pinned tracks","Restore pinned tracks","Rögzített sávok helyreállítása"},
  saved_state={"Saved","Saved","Mentve"},
  not_saved={"Not saved","Not saved","Nincs mentve"},
  edit_cancel={"Esc: cancel all setlist changes","Esc: cancel all setlist changes","Esc: setlist módosítások elvetése"},
  save_setlist={"Save","Save","Mentés"},
  tc_import_tip={"Imported TC: set the matching start time and FPS above. The audio timecode is not decoded.","Imported TC: set the matching start time and FPS above. The audio timecode is not decoded.","Importált TC: fent add meg az egyező kezdőidőt és FPS-t. A hang timekódját nem dekódolja."},
  file_clear={"Right-click: clear selection","Right-click: clear selection","Jobb klikk: fájlválasztás törlése"},
  missing_track={"Enabled, track missing","Enabled, track missing","Bekapcsolva, sáv hiányzik"},
  role_disabled={"Disabled in Setup","Disabled in Setup","Setupban kikapcsolva"},
  role_ready={"Track ready","Track ready","Sáv elérhető"},
  file_invalid={"Missing, empty or unsupported file","Missing, empty or unsupported file","Hiányzó, üres vagy nem támogatott fájl"},
  tc_off_import={"Enable TC generation/import before using a TC file.","Enable TC generation/import before using a TC file.","TC-fájlhoz engedélyezd a TC generálást/importot."},
  new_version={"New version","New version","Új verzió"},
  version_name={"Version name","Version name","Verziónév"},
  copy_parts={"Copy from source","Copy from source","Átvétel az eredetiből"},
  version_create={"Create","Erstellen","Létrehozás"},
  default_version={"Default","Default","Alap"},
  markers={"Markers","Markers","Markerek"},
  tempo={"Tempo / meter","Tempo / meter","Tempó / ütemmutató"},
  other_tracks={"Other tracks","Other tracks","Egyéb sávok"},
  busy_edit={"Save or cancel the open editor first.","Save or cancel the open editor first.","Előbb mentsd vagy zárd be a nyitott szerkesztőt."},
  invalid_preset={"SONG and LIVE cannot both be unmuted.","SONG and LIVE cannot both be unmuted.","SONG és LIVE egyszerre nem szólhat."},
  unsupported_copy={"A selected item crosses the song boundary. Trim it before copying a version.","A selected item crosses the song boundary. Trim it before copying a version.","Egy kiválasztott elem átnyúlik a dalhatáron. Verziómásolás előtt igazítsd a határhoz."},
  setup_title={"Setup","Setup","Beállítások"},
  basis={"BPM basis","BPM basis","BPM alapérték"},
  go={"GO"},
  stop={"Stop"},
  midi={"MIDI"},
  fps={"FPS"},
  pin_setup={"Clean / pinned tracks","Clean / pinned tracks","Clean / rögzített sávok"},
  live_setup={"Live / Custom mute presets","Live / Custom mute presets","Live / Custom némítások"},
  marker_install={"Repair marker shortcuts","Repair marker shortcuts","Marker gyorsműveletek javítása"},
  hc_pending={"Not checked","Not checked","Nincs ellenőrizve"},
  version_note_short={"Version","Version","Verzió"},
  btn_hd={"HD"}, btn_stem={"Stem","Stem","Stem"}, btn_visual={"Visual","Visual","Visual"},
  song_current={"Current","Aktuell","Aktuális"},
  song_note={"Note","Notiz","Megjegyzés"},
  length_manual={"Minutes","Minuten","Perc"}, length_hd={"HD length","HD-Länge","HD hossza"},
  media_pick={"File","Datei","Fájl"}, media_clear={"Clear","Leeren","Elvet"},
  import_replace={"Selected files replace this song's media on Apply.","Dateien ersetzen die Song-Medien beim Anwenden.","Alkalmazáskor a kiválasztott fájl lecseréli a dal adott sávjának anyagát."},
  clock_system={"System clock — click for timecode","Systemzeit — Klick für Timecode","Rendszeridő — kattintás: timekód"},
  clock_tc={"Generator timecode — click for system clock","Generator-Timecode — Klick für Systemzeit","Generált timekód — kattintás: rendszeridő"},
  clock_missing={"No readable 24/25/30 fps generator here. Audio LTC and drop-frame are not decoded.","Kein lesbarer 24/25/30-fps-Generator. Kein Audio-LTC/Drop-Frame-Decoder.","Nincs kiolvasható 24/25/30 fps generátor. LTC-hangot és drop-frame-et nem dekódol."},
  clock_conflict={"Timecode generators disagree.","Timecode-Generatoren weichen ab.","Eltérő időt adnak a timekód-generátorok."},
  import_error={"Cannot import file / unavailable track: ","Datei/Spur nicht verfügbar: ","Nem importálható fájl / nem elérhető sáv: "},
  length_error={"Enter a positive region length, or select a readable HD file.","Positive Länge oder lesbare HD-Datei wählen.","Adj meg pozitív régióhosszt, vagy válassz beolvasható HD-fájlt."},
  import_overlap={"Import would cross a region boundary: ","Import würde Regionsgrenze überschreiten: ","Az import egy régióhatáron átnyúló elemet érintene: "},

  tab_songs ={"Songs", "Songs", "Dalok"},
  btn_create_song ={"Create\nsong", "Song\nerstellen", "Dal\nlétrehoz"},
  btn_edit_song ={"Edit\nsong", "Song\nbearbeiten", "Dal\nszerkeszt"},
  btn_edit_setlist={"Edit\nsetlist", "Setlist\nbearbeiten", "Setlist\nszerkeszt"},
  btn_reorder ={"Reorder", "Ordnen", "Sorrend"},
  btn_version ={"Version", "Version", "Verzió"},
  btn_active ={"Active", "Aktiv", "Aktív"},
  btn_delete ={"Delete", "Löschen", "Töröl"},
  reorder_sel_fmt ={"Reorder\n%d/%d", "Ordnen\n%d/%d", "Sorrend\n%d/%d"},
  delete_sel_fmt ={"DELETE\n%d sel.", "LÖSCHEN\n%d gew.", "TÖRÖL\n%d kiv."},
  inactive_sep ={"— inactive —", "— inaktiv —", "— inaktív —"},
  btn_tc_midi={"Timecode\n[MIDI]","Timecode\n[MIDI]","Timekód\n[MIDI]"},
  btn_tc_smpte={"Timecode\n[LTC]","Timecode\n[LTC]","Timekód\n[LTC]"},
  btn_tc_both={"Timecode\n[All]"},
  btn_click={"Click"},
  btn_msc={"Control\ngroup","Control\ngruppe","Control\ncsoport"},
  btn_add_marker ={"Add marker", "Marker hinzuf.", "Marker hozzáad"},
  btn_prev ={"Prev", "Zurück", "Előző"},
  btn_next ={"Next", "Weiter", "Következő"},
  ns_title ={"New song", "Neuer song", "Új dal"},
  ns_name ={"Name", "Name", "Név"},

  ns_length={"Region length","Regionslänge","Régióhossz"},
  ns_timecode ={"Timecode", "Timecode", "Timekód"},
  ns_save_default ={"Save default", "Als standard", "Alapért. ment"},
  ns_create_exit ={"Create + exit", "Erstellen + exit", "Létrehoz + kilép"},
  ns_create_next={"Create","Erstellen","Létrehozás"},
  ns_exit ={"Exit", "Exit", "Kilép"},
  es_title ={"Edit song", "Song bearbeiten", "Dal szerkesztése"},
  es_name ={"Name", "Name", "Név"},
  es_version_note ={"Version note", "Versionsnotiz", "Verzió megjegyzés"},
  es_prev ={"Prev song", "Vor. song", "Előző dal"},
  es_next ={"Next song", "Nächster song", "Következő dal"},

  es_apply={"Apply","Anwenden","Alkalmaz"},
  es_apply_exit ={"Apply + exit", "Anwenden + exit", "Alkalmaz + kilép"},
  es_exit ={"Exit", "Exit", "Kilép"},
  mk_type_filter ={"Type", "TYP", "Típus"},
  mk_all_filter ={"ALL", "Alle", "Összes"},
  mk_song_filter ={"Song", "Song", "DAL"},
  mk_export ={"Export", "Exportieren", "Exportál"},
  mk_active_group ={"Active: %s", "Aktiv: %s", "Aktív: %s"},
  mk_all_info ={"All markers", "Alle Marker", "Összes marker"},
  mk_song_info ={"Song %s markers", "Song %s Marker", "%s. dal markerei"},
  stab_basic ={"Basic", "Grundein.", "Alap"},
  stab_create ={"Create Song", "Song erstellen", "Dal létrehozás"},
  stab_export ={"Export"},
  stab_customize ={"Customization", "Anpassung", "Testreszabás"},
  stab_advanced ={"Advanced", "Erweitert", "Speciális"},
  bs_track_role ={"Track role", "Spurrolle", "Sáv szerepe"},
  bs_used ={"Used", "Aktiv", "Aktív"},
  bs_track_name ={"Track name", "Spurname", "Sáv neve"},
  bs_route ={"Route", "Route", "Útvonal"},
  bs_region_end ={"Region end behaviour", "Regionsende", "Régió vége"},
  bs_show_data ={"Show data", "Show-Daten", "Show adatok"},
  bs_band_name ={"Band name", "Bandname", "Együttes neve"},
  bs_venue ={"Venue", "Veranstaltungsort", "Helyszín"},
  bs_date ={"Date", "Datum", "Dátum"},

  bs_reset ={"↺"},
  role_hd ={"HD track", "HD-Spur", "HD sáv"},
  role_smpte ={"Timecode SMPTE", "Timecode SMPTE", "Timekód SMPTE"},
  role_tcmidi ={"Timecode MIDI", "Timecode MIDI", "Timekód MIDI"},
  role_drum ={"Drum stem", "Drum-Stem", "Dob stem"},
  role_click ={"Click", "Click", "Klikk"},
  role_msc ={"Show Control", "Show Control", "Show vezérlés"},
  role_visual ={"Visual", "Visual", "Vizuális"},
  cs_defaults ={"Create Song defaults", "Song-Standardwerte", "Dal létrehozás alapértékek"},
  cs_first_start ={"First song start (min)", "Erster Start (min)", "Első dal kezdete (perc)"},
  cs_gap ={"Gap between songs (min)", "Lücke (min)", "Rés (perc)"},
  cs_length ={"Default length (min)", "Standardlänge (min)", "Alapértelmezett hossz (perc)"},
  cs_bpm ={"Default BPM", "Standard-BPM", "Alap BPM"},
  cs_click ={"Default click", "Standard-Click", "Alap klikk"},
  cs_first_tc ={"First timecode", "Erster Timecode", "Első timekód"},
  cs_tc_step ={"Timecode step per song", "TC-Schritt pro Song", "TC lépés dalanként"},
  cs_fps ={"Default FPS", "Standard-FPS", "Alap FPS"},
  cs_import ={"Import defaults", "Import-Standardwerte", "Import alapértékek"},
  cs_split_mode ={"Stereo split mode", "Stereo-Split", "Sztereó osztás"},
  ex_global ={"Global export settings", "Globale Exporteinst.", "Globális export"},
  ex_folder ={"Output folder", "Ausgabeordner", "Kimeneti mappa"},
  ex_format ={"File format", "Dateiformat", "Fájlformátum"},
  ex_theme ={"Theme", "Thema", "Téma"},
  ex_include ={"Include in export", "In Export", "Exportba bevon"},
  ex_tracklist ={"Tracklist", "Spurliste", "Számlista"},
  ex_markerlist ={"Markerlist", "Markerliste", "Markerlista"},
  ex_browse ={"Browse", "Suchen", "Tallóz"},
  ex_showcaller ={"Showcaller export", "Showcaller-Export", "Showcaller export"},
  ex_cc_cue_mode ={"Cue mode", "Cue-Modus", "Cue mód"},
  ex_cc_label_mode={"Label", "Bezeichnung", "Megnevezés"},
  ex_cc_include ={"Include", "Einschl.", "Bevon"},
  cu_language ={"Language", "Sprache", "Nyelv"},
  cu_brightness ={"Brightness", "Helligkeit", "Fényerő"},
  cu_palette ={"Palette pack", "Palette-Pack", "Paletta csomag"},
  cu_palette_prev ={"Palette preview", "Palette-Vorschau", "Paletta előnézet"},
  cu_show_inactive={"Show inactive songs", "Inaktive Songs anzeigen", "Inaktív dalok megjelenítése"},
  cu_mk_no ={"#"},
  cu_mk_en ={"On","An","Be"},
  cu_mk_type ={"Type name","Typ-Name","Típus neve"},
  cu_mk_color ={"Color","Farbe","Szín"},
  cu_mk_hotkey ={"Hotkey","Hotkey","Gyorsbillentyű"},
  adv_title ={"Advanced execution rules", "Erweiterte Regeln", "Speciális futási szabályok"},
  adv_timebase ={"Project/track/item timebase", "Zeitbasis", "Időalap"},
  adv_master_send ={"Show-ctrl master send OFF", "Master-Send AUS", "Master küldés KI"},
  adv_midi_force ={"MIDI output force", "MIDI erzwingen", "MIDI kényszerítés"},
  adv_tc_force ={"TC output force", "TC erzwingen", "TC kényszerítés"},
  adv_marker_disp ={"Marker display safety", "Marker-Sicherheit", "Marker biztonság"},
  adv_lock ={"Lock/snap safety", "Sperr-Sicherheit", "Zárolás biztonság"},
  adv_health ={"Health check", "Health check", "Állapot check"},
  adv_ver_info ={"Version info", "Versionsinformation", "Verzió info"},
  mg_director ={"Director note", "Regisseurnotiz", "Rendezői megjegyzés"},
  mg_light ={"Light", "Licht", "Fény"},
  mg_follow ={"Follow Spot", "Verfolger", "Követőfény"},
  mg_sfx ={"SFX"},
  mg_laser ={"Laser", "Laser", "Lézer"},
  mg_visual ={"Visual", "Visual", "Vizuális"},
  mg_motion ={"Motion", "Motion", "Mozgás"},
  mg_sound ={"Sound", "Sound", "Hang"},
  mg_custom ={"Custom", "Benutzerdefiniert", "Egyéni"},
  setup_save ={"Save", "Speichern", "Mentés"},
  setup_apply ={"Apply", "Anwenden", "Alkalmaz"},
  setup_cancel ={"Cancel", "Abbrechen", "Mégsem"},
  hc_title ={"Show Health Check", "Health Check", "Állapotellenőrzés"},
  hc_close ={"Close", "Schliessen", "Bezár"},
  lbl_na ={"—"},
  ghost_tip ={"Ghost Mode", "Ghost-Modus", "Ghost mód"},
  status_ok ={"OK", "OK", "OK"},
  status_warn ={"Warning", "Warnung", "Figyelmeztetés"},
  status_error ={"Error", "Fehler", "Hiba"},
  ex_color_row_short={"Row","Zeile","Sor"},
  ex_color_column_short={"Column","Spalte","Oszlop"},
  ex_separator_line={"Thin line","Dünne Linie","Vékony vonal"},
  ex_separator_thick_short={"Thick line","Dicke Linie","Vastag vonal"},
  ex_marker_type={"Type","Typ","Típus"},
  ex_song_label={"Song","Song","Dal"},
  ex_marker_label={"Marker","Marker","Marker"},
  ex_untyped={"Untyped","Ohne Typ","Típus nélkül"},
  ex_sorting={"Sort","Sort.","Rend"},
  ex_by_song={"Song","Song","Dal"},
  ex_by_type={"Type","Typ","Típus"},
  ex_color_row={"Whole row","Ganze Zeile","Teljes sor"},
  ex_color_column={"Color column","Farbspalte","Színoszlop"},
  ex_spacer_1={"Spacer 1","Trenner 1","Elválasztó 1"},
  ex_spacer_2={"Spacer 2","Trenner 2","Elválasztó 2"},
  ex_separator_thick={"Thick line","Dicke Linie","Vastag vonal"},
  ex_coming_soon={"MA3 export coming soon","MA3 export coming soon","MA3 export coming soon"},
  ex_csv_plain={"CSV stores data; images, row colors and page positions belong to formatted exports.","CSV enthält Daten; Bilder, Zeilenfarben und Seitenpositionen benötigen formatierte Exporte.","A CSV adatokat tárol; képek, sorszínek és oldalpozíciók a formázott exportokban jelennek meg."},
  live_step_START={"Start song","Song starten","Dal indítása"},
  browser_failed={"The system file browser could not open.","Der Systemdateidialog konnte nicht geöffnet werden.","A rendszer fájlböngészője nem nyílt meg."},
  browser_missing={"Update REAPER or install js_ReaScriptAPI to use the system browser.","Für den Systemdialog REAPER aktualisieren oder js_ReaScriptAPI installieren.","A böngészőhöz frissítsd a REAPER-t vagy telepítsd a js_ReaScriptAPI-t."},
  ex_font_missing={"A TrueType font is required for PDF export.","Für PDF wird eine TrueType-Schrift benötigt.","A PDF-exporthoz TrueType betűkészlet szükséges."},
  ex_pdf_logo={"PDF logo conversion failed.","PDF-Logokonvertierung fehlgeschlagen.","A PDF-logó átalakítása sikertelen."},
  path_outputs={"Default output folders","Standard-Ausgabeordner","Alap kimeneti mappák"},
  path_inputs={"Default input folders","Standard-Eingabeordner","Alap bemeneti mappák"},
  path_setlist={"Setlist documents","Setlist-Dokumente","Setlist dokumentumok"},
  path_markers={"Marker documents","Marker-Dokumente","Marker dokumentumok"},
  path_se={"ShowEngine setlist files","ShowEngine-Setlistdateien","ShowEngine setlistfájlok"},
  path_ma3_tc={"MA3 timecode","MA3 timecode","MA3 timecode"},
  path_ma3_midi={"MA3 MIDI remote","MA3 MIDI remote","MA3 MIDI remote"},
  path_ma3_osc={"MA3 OSC remote","MA3 OSC remote","MA3 OSC remote"},
  path_audio={"Audio files","Audiodateien","Audiofájlok"},
  path_tc={"Timecode files","Timecode-Dateien","Timecode-fájlok"},
  path_midi={"MIDI / control files","MIDI / Control-Dateien","MIDI / control fájlok"},
  path_video={"Video files","Videodateien","Videofájlok"},
  path_logo={"Band logo","Bandlogo","Zenekari logó"},

}

function mg_name(group)
  local n=CONFIG["MARKER_SETUP_NAME_"..group.key] or "";
  if n~="" then
    return n
  end
  return T(group.name_key) or group.key
end

-- =============================================================================
-- [06] RUNTIME STATE AND FORWARD REFERENCES
-- =============================================================================

-- SESSION

local SONGS_EXT = "HORPI_SHOWENGINE"

local TRACK_TC_MIDI,TRACK_TC_SMPTE,TRACK_MIDI_CTRL,TRACK_CLICK
local TRACK_HD_AUDIO,TRACK_DRUM_STEM,TRACK_SHOW_ROOT,TRACK_VISUAL

-- UI state
local setup_inputs={};
local setup_input_errors={};
local setup_validation_attempted=false;
local setup_open=false;
local setup_draft=nil;
local setup_message=""
local setup_page="TRACKS";
local setup_category="PREFERENCES";
local setup_last_pages={};
local main_tab="HOME"

-- Edit Setlist mode
local setlist_edit_mode=false;
local setlist_sub_mode=""
local setlist_draft=nil
local live_enabled=false;
local live_snapshot=nil;
local live_project=nil
local transport_song=nil;
local transport_last_pos=nil
local clock_signature=nil;
local clock_manual=false;
local clock_manual_pos=nil
local ns_imports={};
local ns_basis="1/4";
local ns_midi_on=true;
local es_midi_on=true
local ns_manual_len="5";
local ns_import_signature=""
local vf={};
local import_errors={ns={},es={},version={}};
local ns_split_issues={};
local es_basis="1/4"
local header_action=nil
local custom_save_pending=nil
local version_source=nil;
local version_name="";
local version_note=""
local cached_project=nil
local asset_images={};
local about_open=false;
local edit_default_override=nil

-- Song selection state
local reorder_sel={};
local reorder_order={}
local delete_sel={};
local delete_order={}
local last_reorder_click_idx=nil;
local last_reorder_click_time=0

-- Clock state (the readout describes generators, not hardware output monitoring).
local tc_clock_str="--:--:--:--";
local tc_clock_active=false
local tc_clock_present=false;
local tc_clock_muted=false
local clock_mode=reaper.GetExtState(UI_SECTION,"CLOCK_MODE")=="SYSTEM" and "SYSTEM" or "TC"
local tc_clock_hint="clock_missing"

-- Status (placeholder)
local status_level=0;
local status_messages={}

-- Marker state
local MARKER_GROUPS=DATA.MARKER_GROUPS
local active_marker_group_id=tonumber(reaper.GetExtState(SONGS_EXT,"ACTIVE_MARKER_GROUP_ID")) or 1
local marker_filter_mode=reaper.GetExtState(SONGS_EXT,"MARKER_FILTER_MODE")
if marker_filter_mode=="" then
  marker_filter_mode="TYPE"
end

-- Health check popup
local health_check_open=false;
local health_page="SUMMARY"
local health_rows={};
local health_last_scan=-10
local health_updates={latest={},errors={},running=false}
local manager={records={},selected=nil,loaded=nil,draft={name="",info="",venue="",date=""},filter="",message="",delete_mode=false,delete_sel={},validation_attempted=false,errors={}}
local live_gestures={};
local live_hold_fired=false;
local live_hold_released=false
local export_message=""
local export_setlist=nil
local export_logo={path="",image=nil,width=0,height=0,error=""}

-- New Song dialog
local NS_DEF_TC_ON=(reaper.GetExtState(SONGS_EXT,"NS_TC_ON")~="0")
local NS_DEF_BPM_ON=(reaper.GetExtState(SONGS_EXT,"NS_BPM_ON")~="0")
local NS_DEF_CLICK_ON=(reaper.GetExtState(SONGS_EXT,"NS_CLICK_ON")~="0")
local NS_DEF_TS=reaper.GetExtState(SONGS_EXT,"NS_TS");
if NS_DEF_TS=="" then
  NS_DEF_TS="4/4"
end

local new_song_open=false
local ns_name="";
local ns_bpm="120";
local ns_len="5"
local ns_tc="";
local ns_ts=NS_DEF_TS;
local ns_fps="25"
local ns_length_mode="preset"
local ns_tc_on=NS_DEF_TC_ON;
local ns_bpm_on=NS_DEF_BPM_ON;
local ns_click_on=NS_DEF_CLICK_ON

-- Edit Song dialog
local edit_song_open=false;
local es_song_idx=nil
local es_name="";
local es_bpm="";
local es_tc="";
local es_ts="4/4";
local es_fps="25"
local es_has_bpm=false;
local es_has_tc=false;
local es_has_click=false
local es_region_start=0.0;
local es_region_end=0.0;
local es_version_note=""
local es_note="";
local es_imports={}

-- Active physical version per logical song
local active_version={}

-- Note Matrix (placeholder)

-- Log

-- Shared subsystem state: initialized once, accessed by its owning functions.
CONTROL_SETUP={draft={},patch={},global={}}
CONFIG_CORE={}
SETUP_RUNTIME={master_changes={},route_initial={},action_ids={},window=nil,restore=nil,restore_pending=false}
SETUP_MIDI_ENABLE_CACHE={}
EXPORT_ENGINE = {}

-- FORWARD DECLARATIONS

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
-- [07] SETTINGS INITIALIZATION
-- =============================================================================
function sync_track_vars_from_config()
  TRACK_TC_MIDI=CONFIG.TRACK_TC_MIDI;
  TRACK_TC_SMPTE=CONFIG.TRACK_TC_SMPTE
  TRACK_MIDI_CTRL=CONFIG.TRACK_MIDI_CTRL;
  TRACK_CLICK=CONFIG.TRACK_CLICK
  TRACK_HD_AUDIO=CONFIG.TRACK_HD_AUDIO;
  TRACK_DRUM_STEM=CONFIG.TRACK_DRUM_STEM
  TRACK_SHOW_ROOT=CONFIG.TRACK_SHOW_ROOT;
  TRACK_VISUAL=CONFIG.TRACK_VISUAL
end

function role_enabled(role)
  for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do
    if row.key==role then
      return cfg_bool(row.enable)
    end
  end
  return true
end

-- FUTURE STORAGE: choose local/show snapshot here after validation, before applying styles/routes.
function load_config_full()
  load_config();
  sync_track_vars_from_config();
  apply_language();
  apply_style()
end

function save_config_full()
  for k,_ in pairs(DEFAULT_CONFIG) do
    cfg_set(k,CONFIG[k] or DEFAULT_CONFIG[k])
  end
  cfg_set("MARKER_PALETTE_DEFAULTS_SCHEMA","0833")
  sync_track_vars_from_config();
  apply_language();
  apply_style()
end


load_config_full()

-- =============================================================================
-- [08] SHARED HELPERS AND REAPER ADAPTERS
-- =============================================================================

-- UTILITY

function clamp(v,lo,hi)
  return v<lo and lo or v>hi and hi or v
end
function trim(s)
  return (tostring(s or ""):gsub("^%s+",""):gsub("%s+$",""))
end
function bool_to_flag(v)
  return v and "1" or "0"
end

function split_csv_numbers(csv)
  local out,seen={},{}
  for token in tostring(csv or ""):gmatch("[^,]+") do
    local n=tonumber(token)
    if n and not seen[n] then
      out[#out+1]=n;
      seen[n]=true
    end
  end;
  return out
end

function join_csv_numbers(list)
  local t={};
  for _,n in ipairs(list or {}) do
    t[#t+1]=tostring(n)
  end
  return table.concat(t,",")
end

fps_label_to_chunk_values = function(label)
  label=tostring(label or "25")
  if label=="23.976" then
    return "23.976023976024",0
  end
  if label=="24" then
    return "24",0
  end
  if label=="25" then
    return "25",0
  end
  if label=="29.97 DF" then
    return "30",1
  end
  if label=="29.97 ND" then
    return "29.970029970030",0
  end
  if label=="30" then
    return "30",0
  end
  return "25",0
end

fps_label_to_number = function(label)
  local base,flag=fps_label_to_chunk_values(label)
  return tonumber(base)/(flag~=0 and 1.001 or 1)
end

function safe_call(fn,label)
  local ok,err=xpcall(fn,debug.traceback)
  if not ok then
    reaper.ShowMessageBox("Error in: "..(label or "ShowEngine").."\n\n"..tostring(err),"ShowEngine Error",0)
  end
end

function copy_table(source)
  local result={};
  for k,v in pairs(source or {}) do
    result[k]=type(v)=="table" and copy_table(v) or v
  end;
  return result
end

FORMAT = {}
function FORMAT.bpm(value)
  local number=tonumber(value)
  if not number or number~=number or math.abs(number)==math.huge then return tostring(value or "") end
  return (string.format("%.3f",number):gsub("0+$",""):gsub("%.$",""))
end
function FORMAT.integer(value,missing)
  local number=tonumber(value)
  if not number or number~=number or number==math.huge or number==-math.huge then
    return missing or "—"
  end
  return string.format("%.0f",number)
end

-- Display conventions are independent of stored values and generator chunks.
function FORMAT.timecode(value)
  return (tostring(value or ""):gsub("^(%d+:%d+:%d+)[:;](%d+)$","%1.%2"))
end

function format_duration(seconds)
  seconds=math.max(0,math.floor((seconds or 0)+0.5))
  return string.format("%02d:%02d:%02d",math.floor(seconds/3600),math.floor(seconds/60)%60,seconds%60)
end

function parse_duration(text)
  local h,m,s=tostring(text):match("^(%d+):(%d%d):(%d%d)$")
  if h then return tonumber(m)<60 and tonumber(s)<60 and tonumber(h)*3600+tonumber(m)*60+tonumber(s) or nil end
  local minutes,seconds=tostring(text):match("^(%d+):(%d%d)$")
  if minutes then return tonumber(seconds)<60 and tonumber(minutes)*60+tonumber(seconds) or nil end
  local n=tonumber(text)
  return n and n>0 and n*60 or nil
end

function validated_bpm(bpm,basis)
  if not DATA.BPM_BASES[basis] then
    return nil
  end
  return tonumber(bpm) -- User-facing BPM, expressed in the selected beat basis.
end

-- REAPER TRACKS TIMELINE

function normalize_name(name)
  return tostring(name or ""):upper():gsub("^%s+",""):gsub("%s+$","")
end

function find_track_by_name(name)
  local target=normalize_name(name)
  for i=0,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,i);
    local _,tr_name=reaper.GetTrackName(tr)
    if normalize_name(tr_name)==target then
      return tr
    end
  end;
  return nil
end

find_track_by_role = function(role)
  if not role_enabled(role) then
    return nil
  end
  for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do
    if row.key==role then
      return find_track_by_name(CONFIG[row.name])
    end
  end
  if role=="SHOW_ROOT" then
    return find_track_by_name(CONFIG.TRACK_SHOW_ROOT)
  end
end

function set_mute(tr,v)
  if tr then
    reaper.SetMediaTrackInfo_Value(tr,"B_MUTE",v)
  end
end
function get_mute(tr)
  if not tr then
    return 1
  end
  return reaper.GetMediaTrackInfo_Value(tr,"B_MUTE")
end
function select_only(tr)
  reaper.SetOnlyTrackSelected(tr)
end

function apply_timebase_safety()
  if not cfg_bool("FORCE_TIMEBASE") then
    return
  end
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
  if not root_tr then
    return
  end
  local root_idx=math.floor(reaper.GetMediaTrackInfo_Value(root_tr,"IP_TRACKNUMBER"))-1
  local root_depth=reaper.GetTrackDepth(root_tr)
  setup_auto_master_off(root_tr)
  for i=root_idx+1,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,i)
    if (reaper.GetTrackDepth(tr) or 0)<=root_depth then
      break
    end
    setup_auto_master_off(tr)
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
    if rv and id then
      snap.markers[#snap.markers+1]={isrgn=isrgn,pos=pos,rgnend=rgnend,name=name or "",id=id}
    end
  end
  local cnt=reaper.CountTempoTimeSigMarkers(0)
  for i=0,cnt-1 do
    local rv,tpos,_,_,bpm,ts_num,ts_den,linear=reaper.GetTempoTimeSigMarker(0,i)
    if rv then
      snap.tempos[#snap.tempos+1]={i=i,pos=tpos,bpm=bpm,ts_num=ts_num,ts_den=ts_den,linear=linear,basis=reaper.GetSetTempoTimeSigMarkerBasis(0,i,0,false)}
    end
  end;
  return snap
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
    if pos>=(r.pos or 0)-0.000001 and pos<(r.rgnend or 0)-0.000001 then
      return true
    end
  end;
  return false
end

function restore_surviving_tempos(snap,deleted_ranges)
  if not snap then
    return
  end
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
            if same and d<best_d then
              best_d=d;
              best_i=i
            end
          end
        end
      end
      if best_i then
        used[best_i]=true
        reaper.SetTempoTimeSigMarker(0,best_i,t.pos,-1,-1,t.bpm,t.ts_num,t.ts_den,t.linear or false)
        reaper.GetSetTempoTimeSigMarkerBasis(0,best_i,t.basis or 1,true)
      else
        reaper.SetTempoTimeSigMarker(0,-1,t.pos,-1,-1,t.bpm,t.ts_num,t.ts_den,t.linear or false)
      end
    end
  end
end

function add_or_set_tempo(pos,bpm,ts_num,ts_den,basis)
  local quarter_bpm=bpm*(basis and DATA.BPM_BASES[basis] or 1)
  local index=-1
  for i=0,reaper.CountTempoTimeSigMarkers(0)-1 do
    local ok,tpos=reaper.GetTempoTimeSigMarker(0,i)
    if ok and math.abs(tpos-pos)<0.0005 then
      index=i;
      break
    end
  end
  if not reaper.SetTempoTimeSigMarker(0,index,pos,-1,-1,quarter_bpm,ts_num,ts_den,false) then
    error(T("tempo_write_error"))
  end
  if basis then
    for i=0,reaper.CountTempoTimeSigMarkers(0)-1 do
      local ok,tpos=reaper.GetTempoTimeSigMarker(0,i)
      if ok and math.abs(tpos-pos)<0.0005 then
        reaper.GetSetTempoTimeSigMarkerBasis(0,i,DATA.BPM_BASES[basis],true)
        local _,_,_,_,written=reaper.GetTempoTimeSigMarker(0,i)
        local written_basis=reaper.GetSetTempoTimeSigMarkerBasis(0,i,0,false)
        if not written or math.abs(written-quarter_bpm)>0.000001 or written_basis~=DATA.BPM_BASES[basis] then
          error(T("tempo_write_error"))
        end
        break
      end
    end
  end
end

get_tempo_marker_exact = function(pos)
  local cnt=reaper.CountTempoTimeSigMarkers(0)
  for i=0,cnt-1 do
    local rv,tpos,_,_,bpm,ts_num,ts_den=reaper.GetTempoTimeSigMarker(0,i)
    if rv and math.abs(tpos-pos)<0.0005 then
      return i,bpm,ts_num,ts_den
    end
  end;
  return nil,nil,nil,nil
end

-- PATHS

function path_directory(path)
  return tostring(path or ''):match('^(.*)[/\\][^/\\]*$') or ''
end

function path_store(path)
  path=tostring(path or ""):gsub("\\","/")
  local dir=logo_project_dir();
  if dir then
    dir=dir:gsub("\\","/"):gsub("/+$","")
  end
  if dir and path:sub(1,#dir):lower()==dir:lower() and (path:sub(#dir+1,#dir+1)=='/' or path:sub(#dir+1,#dir+1)=='\\') then
    return path:sub(#dir+2)
  end
  if dir and path:lower()==dir:lower() then
    return '.'
  end
  return path
end

function path_default(key,data)
  local value=(data or CONFIG)[key] or ''
  if value=='' then
    return logo_project_dir() or reaper.GetProjectPath('') or ''
  end
  return logo_file_path(value)
end

-- Reserve a file in an absolute, writable directory. Windows os.tmpname may
-- return a rooted path on the current drive, which is not a writable TEMP path.
function se_export_temp()
  local candidates={os.getenv('TEMP') or '',os.getenv('TMP') or ''}
  if reaper.GetResourcePath then
    local resource=reaper.GetResourcePath()
    if type(resource)=='string' and resource~='' then
      local dir=resource..'/ShowEngine/Temp'
      if reaper.RecursiveCreateDirectory then
        reaper.RecursiveCreateDirectory(dir,0)
      end
      candidates[#candidates+1]=dir
    end
  end
  for _,dir in ipairs(candidates) do
    if dir:match('^%a:[/\\]') or dir:sub(1,2)=='\\\\' or (not reaper.GetOS():find('Win') and dir:sub(1,1)=='/') then
      for attempt=1,8 do
        local token=tostring({}):gsub('[^%w]','')..'_'..tostring(math.floor(os.clock()*1000000))..'_'..attempt
        local path=dir:gsub('[/\\]+$','')..'/ShowEngine_'..token
        local exists=io.open(path,'rb')
        if exists then
          exists:close()
        else
          local f=io.open(path,'wb');
          if f then
            f:close();
            return path
          end
        end
      end
    end
  end
  error('ShowEngine: no writable temporary folder')
end

function path_browse(mode,title,initial,extension)
  if reaper.GetUserFileName then
    local filter=extension and extension~='' and (extension:upper()..' files|*.'..extension..'|All files|*.*') or ''
    local ok,path=reaper.GetUserFileName(mode,title,initial or '',filter)
    return ok and path~='' and path or nil
  end
  if mode==1 then
    local ok,path=reaper.GetUserFileNameForRead(initial or '',title,extension and '.'..extension or '')
    return ok and path~='' and path or nil
  elseif mode==3 and reaper.JS_Dialog_BrowseForFolder then
    local status,path=reaper.JS_Dialog_BrowseForFolder(title,initial or '')
    return (status==true or type(status)=='number' and status>0) and path~='' and path or nil
  elseif mode==0 and reaper.JS_Dialog_BrowseForSaveFile then
    local filter=extension and (extension:upper()..' files\0*.'..extension..'\0\0') or ''
    local status,path=reaper.JS_Dialog_BrowseForSaveFile(title,path_directory(initial),initial:match('[^/\\]+$') or '',filter)
    return (status==true or type(status)=='number' and status>0) and path~='' and path or nil
  end
  -- Older Windows REAPER without js_ReaScriptAPI still gets a real system dialog.
  if reaper.ExecProcess and reaper.GetOS():find('Win') then
    local function ps(value)
      return "'"..tostring(value or ''):gsub("'","''").."'"
    end
    local temp=se_export_temp();
    local script,result=temp..'.ps1',temp..'.txt';
    os.remove(temp)
    local source="Add-Type -AssemblyName System.Windows.Forms;[System.Windows.Forms.Application]::EnableVisualStyles();"
    if mode==3 then
      source=source.."$d=New-Object System.Windows.Forms.FolderBrowserDialog;$d.Description="..ps(title)..";$d.SelectedPath="..ps(initial)
    else
      source=source.."$d=New-Object System.Windows.Forms.SaveFileDialog;$d.Title="..ps(title)..";$d.FileName="..ps(initial)..";$d.Filter="..ps((extension or '*')..' files|*.'..(extension or '*'))
    end
    source=source..";try{if($d.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK){[System.IO.File]::WriteAllText("..ps(result)..",$d."..(mode==3 and 'SelectedPath' or 'FileName')..",(New-Object System.Text.UTF8Encoding($false)))}}finally{$d.Dispose()}"
    local f=assert(io.open(script,'wb'));
    f:write('\239\187\191'..source);
    f:close()
    local ok,response=pcall(reaper.ExecProcess,'powershell.exe -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File "'..script..'"',0)
    local f=io.open(result,'rb');
    local path=f and f:read('*a');
    if f then
      f:close()
    end;
    os.remove(script);
    os.remove(result)
    if not ok or tonumber(tostring(response or ''):match('^([%-]?%d+)'))~=0 then
      error(T('browser_failed'))
    end
    return path and path~='' and path or nil
  end
  error(T('browser_missing'))
end

function export_choose_folder()
  local key=EXPORT_ENGINE.folder_key(CONFIG.EXPORT_KIND,CONFIG.EXPORT_FORMAT)
  local folder=path_browse(3,T('ex_folder'),EXPORT_ENGINE.folder(CONFIG.EXPORT_KIND,CONFIG.EXPORT_FORMAT))
  if folder then
    export_set_option('EXPORT_OVERRIDE_'..key,path_store(folder))
  end
end

function browse_file(title,key,extension)
  key=key or 'INPUT_AUDIO'
  local initial=CONFIG['LAST_'..key] or '';
  if initial=='' then
    initial=path_default(key)
  else
    initial=logo_file_path(initial)
  end
  local path=path_browse(1,title or T('ex_browse'),initial,extension)
  if path then
    local folder=path_store(path_directory(path));
    CONFIG['LAST_'..key]=folder;
    cfg_set('LAST_'..key,folder)
  end
  return path
end

-- MEDIA

function set_item_pos_len(it,pos,len)
  reaper.SetMediaItemInfo_Value(it,"D_POSITION",pos)
  reaper.SetMediaItemInfo_Value(it,"D_LENGTH",len)
end

-- Read only a single active LTC source; do not mistake audio offsets for timecode.
-- Source fields: https://github.com/ReaTeam/Doc/blob/master/State%20Chunk%20Definitions
function read_tc_generator(item)
  if not item or reaper.CountTakes(item)~=1 then
    return nil
  end
  local take=reaper.GetActiveTake(item);
  if not take then
    return nil
  end
  local src=reaper.GetMediaItemTake_Source(take)
  if not src or reaper.GetMediaSourceType(src)~="LTC" then
    return nil
  end
  local ok,chunk=reaper.GetItemStateChunk(item,"",false);
  if not ok then
    return nil
  end
  local block=chunk:match("<SOURCE LTC%s*\n(.-)\n%s*>")
  if not block then
    return nil
  end
  local start=tonumber(block:match("STARTTIME%s+([%d%.%-]+)"))
  local fps,drop=block:match("FRAMERATE%s+([%d%.]+)%s+(%d+)")
  if not start or not fps then
    return nil
  end
  return {start=start+reaper.GetMediaItemTakeInfo_Value(take,"D_STARTOFFS"),
    fps=tonumber(fps)/((tonumber(drop) or 0)~=0 and 1.001 or 1),base=tonumber(fps),drop=tonumber(drop) or 0,rate=reaper.GetMediaItemTakeInfo_Value(take,"D_PLAYRATE"),
    take=take,chunk=chunk}
end

parse_tc_item_starttime = function(item)
  local tc=read_tc_generator(item);
  return tc and tc.start or nil
end

seconds_to_tc = function(sec,fps,drop)
  fps=fps or 25;
  local base=math.floor(fps+0.5)
  local frames=math.floor(math.max(0,sec)*fps+0.0001)
  if drop==1 then
    local tens=math.floor(frames/17982);
    local rest=frames%17982
    frames=frames+18*tens+2*math.max(0,math.floor((rest-2)/1798))
  end
  local f=frames%base;
  local total=math.floor(frames/base)
  return string.format("%02d:%02d:%02d:%02d",math.floor(total/3600)%24,math.floor(total/60)%60,total%60,f)
end

parse_tc_to_seconds = function(tc,fps,drop)
  fps=fps or 25;
  local h,m,s,f=tostring(tc or ""):match("^(%d+):(%d+):(%d+)[:;%.](%d+)$")
  if not h then
    return nil
  end
  h,m,s,f=tonumber(h),tonumber(m),tonumber(s),tonumber(f)
  local base=math.floor(fps+0.5)
  if h>=24 or m>=60 or s>=60 or f>=base then
    return nil
  end
  local frames=((h*60+m)*60+s)*base+f
  if drop==1 then
    if m%10~=0 and s==0 and f<2 then
      return nil
    end
    local minutes=h*60+m;
    frames=frames-2*(minutes-math.floor(minutes/10))
  end
  return frames/fps
end

function parse_tc_label(text,label)
  local _,drop=fps_label_to_chunk_values(label)
  return parse_tc_to_seconds(text,fps_label_to_number(label),drop)
end

find_track_item_at_pos = function(track_name,pos)
  local tr=find_track_by_name(track_name);
  if not tr then
    return nil
  end
  for i=0,reaper.CountTrackMediaItems(tr)-1 do
    local it=reaper.GetTrackMediaItem(tr,i)
    if math.abs(reaper.GetMediaItemInfo_Value(it,"D_POSITION")-pos)<0.0005 then
      return it
    end
  end;
  return nil
end

function configure_tc_item(item,tc_sec,send_mode,fps_label)
  local tc=read_tc_generator(item);
  if not tc then
    return
  end
  local fps,drop=fps_label_to_chunk_values(fps_label)
  local chunk,count=tc.chunk:gsub("(<SOURCE LTC%s*\n)(.-)(\n%s*>)",function(head,body,tail)
    body=body:gsub("STARTTIME%s+[%d%.%-]+",function()
      return "STARTTIME "..string.format("%.12f",tc_sec or 0)
    end
    )
    body=body:gsub("FRAMERATE%s+[%d%.]+%s+%d+",function()
      return "FRAMERATE "..fps.." "..drop
    end
    )
    local changed
    body,changed=body:gsub("SEND%s+%d+",function()
      return "SEND "..tostring(send_mode or 0)
    end
    )
    if changed==0 then
      body=body.."\nSEND "..tostring(send_mode or 0)
    end
    return head..body..tail
  end
  ,1)
  if count~=1 or not reaper.SetItemStateChunk(item,chunk,false) then
    error("Could not configure timecode source")
  end
  local take=reaper.GetActiveTake(item)
  reaper.SetMediaItemTakeInfo_Value(take,"D_STARTOFFS",0)
  reaper.SetMediaItemTakeInfo_Value(take,"D_PLAYRATE",1)
  reaper.SetMediaItemInfo_Value(item,"C_BEATATTACHMODE",0)
  reaper.SetMediaItemInfo_Value(item,"C_AUTOSTRETCH",0)
end

function insert_generator_item(track,action_id,pos,len)
  local before={}
  for i=0,reaper.CountTrackMediaItems(track)-1 do
    before[reaper.GetTrackMediaItem(track,i)]=true
  end
  select_only(track);
  reaper.SetEditCurPos(pos,false,false);
  reaper.Main_OnCommand(action_id,0)
  for i=0,reaper.CountTrackMediaItems(track)-1 do
    local it=reaper.GetTrackMediaItem(track,i)
    if not before[it] then
      set_item_pos_len(it,pos,len);
      reaper.SetMediaItemInfo_Value(it,"C_BEATATTACHMODE",0);
      return it
    end
  end
  error("Could not create generator item")
end

function resize_generator_only(item,pos,len)
  if not item then
    return
  end
  local take=reaper.GetActiveTake(item)
  local src=take and reaper.GetMediaItemTake_Source(take)
  local kind=src and reaper.GetMediaSourceType(src)
  if kind=="LTC" or kind=="CLICK" then
    set_item_pos_len(item,pos,len)
  end
end

function import_media_to_track(path,role,pos)
  if not path or path=="" then
    return nil,"no file"
  end
  local tr=find_track_by_role(role);
  if not tr then
    return nil,"missing track"
  end
  local before={}
  for i=0,reaper.CountTrackMediaItems(tr)-1 do
    before[reaper.GetTrackMediaItem(tr,i)]=true
  end
  select_only(tr);
  reaper.SetEditCurPos(pos or 0,false,false);
  reaper.InsertMedia(path,0)
  for i=0,reaper.CountTrackMediaItems(tr)-1 do
    local it=reaper.GetTrackMediaItem(tr,i)
    if not before[it] then
      reaper.SetMediaItemInfo_Value(it,"D_POSITION",pos or 0)
      reaper.SetMediaItemInfo_Value(it,"C_BEATATTACHMODE",0)
      reaper.SetMediaItemInfo_Value(it,"C_AUTOSTRETCH",0)
      reaper.UpdateItemInProject(it);
      return it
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
      if not tr or not reaper.file_exists(entry.path) then
        error(T("import_error")..entry.role.." / "..entry.path)
      end
      if used[tr] then
        error(T("import_error")..entry.role.." (duplicate track)")
      end
      used[tr]=true
      if not valid_media_length(entry.path,entry.role) then
        error(T("file_invalid")..": "..entry.path)
      end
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
      local tr=find_track_by_role(entry.role);
      local old={}
      for i=0,reaper.CountTrackMediaItems(tr)-1 do
        local it=reaper.GetTrackMediaItem(tr,i)
        local p=reaper.GetMediaItemInfo_Value(it,"D_POSITION")
        local e=p+reaper.GetMediaItemInfo_Value(it,"D_LENGTH")
        if p>=pos-0.000001 and p<rend-0.000001 and e<=rend+0.000001 then
          old[#old+1]=it
        end
      end
      local it,err=import_media_to_track(entry.path,entry.role,pos)
      if not it then
        error(T("import_error")..entry.role.." / "..tostring(err))
      end
      if entry.channel then
        local take=reaper.GetActiveTake(it);
        if not take then
          error(T("import_error")..entry.role)
        end
        reaper.SetMediaItemTakeInfo_Value(take,"I_CHANMODE",entry.channel)
      end
      local len=reaper.GetMediaItemInfo_Value(it,"D_LENGTH")
      reaper.SetMediaItemInfo_Value(it,"D_LENGTH",(inspect_media(entry.path,entry.role) or {}).still and (rend-pos) or math.min(len,rend-pos))
      reaper.SetMediaItemInfo_Value(it,"B_LOOPSRC",0)
      for _,previous in ipairs(old) do
        reaper.DeleteTrackMediaItem(tr,previous)
      end
    end
  end
end

function with_song_undo(label,action)
  local cursor=reaper.GetCursorPosition();
  local tracks={}
  for i=0,reaper.CountSelectedTracks(0)-1 do
    tracks[#tracks+1]=reaper.GetSelectedTrack(0,i)
  end
  reaper.Undo_BeginBlock();
  reaper.PreventUIRefresh(1)
  local ok,err=xpcall(action,debug.traceback)
  reaper.SetEditCurPos(cursor,false,false)
  for i=0,reaper.CountTracks(0)-1 do
    reaper.SetTrackSelected(reaper.GetTrack(0,i),false)
  end
  for _,tr in ipairs(tracks) do
    reaper.SetTrackSelected(tr,true)
  end
  reaper.PreventUIRefresh(-1)
  reaper.Undo_EndBlock(label..(ok and "" or " (incomplete)"),-1);
  reaper.UpdateArrange()
  if not ok then
    error(err,0)
  end
end

function import_entries(selection,split)
  local out={}
  for _,role in ipairs(DATA.IMPORT_ROLES) do
    local entry={role=role,path=selection[role]}
    if split then
      if role=="HD_AUDIO" then
        entry.channel=CONFIG.CREATE_SPLIT_MODE=="LEFT_HD_RIGHT_TC" and 3 or 4
      elseif role=="TC_SMPTE" then
        entry.channel=CONFIG.CREATE_SPLIT_MODE=="LEFT_HD_RIGHT_TC" and 4 or 3
      end
    end
    out[#out+1]=entry
  end
  return out
end

function new_song_import_selection()
  local effective={};
  for role,path in pairs(ns_imports) do
    effective[role]=path
  end
  local split=CONFIG.CREATE_SPLIT_MODE~="KEEP_STEREO" and effective.HD_AUDIO~=nil and effective.HD_AUDIO~=""
  if split then
    effective.TC_SMPTE=effective.HD_AUDIO
  end
  return effective,split
end

function inspect_media(path,role)
  if not path or path=="" or not reaper.file_exists(path) then
    return nil,"missing"
  end
  local source=reaper.PCM_Source_CreateFromFile(path);
  if not source then
    return nil,"unsupported"
  end
  local kind=reaper.GetMediaSourceType(source)
  local length,beats=reaper.GetMediaSourceLength(source)
  local channels=reaper.GetMediaSourceNumChannels(source)
  reaper.PCM_Source_Destroy(source)
  local ext=path:lower():match("%.([^%.\\/]+)$") or ""
  local still=DATA.IMAGE_EXTENSIONS[ext]==true
  if beats or kind=="MIDI" or kind=="LTC" or kind=="CLICK" or kind=="EMPTY" then
    return nil,"unsupported"
  end
  if role=="VISUAL" then
    if kind~="VIDEO" and not still then
      return nil,"unsupported"
    end
  elseif role and (still or kind=="VIDEO" or not channels or channels<1) then
    return nil,"unsupported"
  end
  if not still and (not length or length<=0) then
    return nil,"missing"
  end
  return {length=still and 0 or length,still=still,kind=kind,channels=channels}
end
function role_available(role)
  return role_enabled(role) and find_track_by_role(role)~=nil
end

function valid_media_length(path,role)
  local media=inspect_media(path,role);
  return media and media.length or nil
end

function refresh_import_length()
  local paths={};
  for _,role in ipairs(DATA.IMPORT_ROLES) do
    paths[#paths+1]=ns_imports[role] or ""
  end
  local signature=table.concat(paths,"\n")
  if signature==ns_import_signature then
    return
  end
  ns_import_signature=signature;
  local longest=0
  for role,path in pairs(ns_imports) do
    longest=math.max(longest,valid_media_length(path,role) or 0)
  end
  if longest>0 then
    if ns_length_mode~="import" then
      ns_manual_len=ns_len
    end
    ns_length_mode="import";
    ns_len=format_duration(longest)
  elseif ns_length_mode=="import" then
    ns_length_mode="custom";
    ns_len=ns_manual_len
  end
end

function sync_song_generators(pos,length,tc_on,midi_on,click_on,selection,tc_text,fps,basis)
  local tc_sec=parse_tc_label(tc_text,fps)
  if tc_on and (role_available("TC_SMPTE") or (midi_on and role_available("TC_MIDI"))) and not tc_sec then
    error(T("invalid_tc"))
  end
  for _,spec in ipairs({{"TC_MIDI",tc_on and midi_on,"LTC",2},{"TC_SMPTE",tc_on,"LTC",0},{"CLICK",click_on,"CLICK",0}}) do
    local role,wanted,kind,send=table.unpack(spec);
    local tr=find_track_by_role(role)
    if tr and role_enabled(role) and not selection[role] then
      local existing=nil
      for i=reaper.CountTrackMediaItems(tr)-1,0,-1 do
        local item=reaper.GetTrackMediaItem(tr,i)
        if math.abs(reaper.GetMediaItemInfo_Value(item,"D_POSITION")-pos)<0.0005 then
          local take=reaper.GetActiveTake(item);
          local src=take and reaper.GetMediaItemTake_Source(take)
          if src and reaper.GetMediaSourceType(src)==kind then
            if wanted then
              existing=item
            else
              reaper.DeleteTrackMediaItem(tr,item)
            end
          else
            existing=item
          end
        end
      end
      if wanted then
        local item=existing or insert_generator_item(tr,kind=="LTC" and ACT_INSERT_TIMECODE_GEN or ACT_INSERT_CLICK_SOURCE,pos,length)
        resize_generator_only(item,pos,length)
        if kind=="LTC" then
          configure_tc_item(item,tc_sec,send,fps)
        end
      end
    end
  end
end

function preflight_imports(selection,scope,tc_on)
  local valid=true;
  local errors=import_errors[scope]
  for role,path in pairs(selection) do
    local media,reason=inspect_media(path,role)
    if not role_enabled(role) or not find_track_by_role(role) then
      errors[role]="track"
    elseif role=="TC_SMPTE" and not tc_on then
      errors[role]="disabled"
    elseif not media then
      errors[role]=reason or "unsupported"
    elseif errors[role]=="track" or errors[role]=="disabled" then
      errors[role]=nil
    end
    if errors[role] then
      valid=false
    end
  end
  -- A failed new selection is also blocking when no previous file existed.
  for _,issue in pairs(errors) do
    if issue then
      valid=false
    end
  end
  return valid
end

-- One strict meter parser for all dialogs. Spaces from pasted input are harmless;
-- invalid and incomplete edits remain visible, never silently become 4/4.

-- MIDI MAPPER

function control_mapper_values(track)
  -- Render-time snapshots only. Apply/Fix/Health always perform fresh reads.
  if not CONTROL_SETUP or not CONTROL_SETUP.rendering then
    return control_mapper_values_uncached(track)
  end
  local now=reaper.time_precise();
  local cache=CONTROL_SETUP.mapper_cache
  local item=cache[track]
  if (not item or now-item.time>=1) and CONTROL_SETUP.scan_budget>0 and (not CONTROL_SETUP.scan_allowed or CONTROL_SETUP.scan_allowed[track]) then
    CONTROL_SETUP.scan_budget=CONTROL_SETUP.scan_budget-1
    item={time=now,values=table.pack(control_mapper_values_uncached(track))};
    cache[track]=item
  end
  if item then
    return table.unpack(item.values,1,item.values.n)
  end
  return nil,nil,'hc_fx_scan_pending'
end
function control_mapper_values_uncached(track)
  local complete,partials,seen={},{},{};
  local visited,parameters,limited=0,0,false
  local function role(label)
    local s=tostring(label or ''):lower():gsub('[_%-]',' '):gsub('%s+',' ')
    if s:find('input',1,true) or s:match('^in%s') or s:find('velocity',1,true) then
      return
    end
    local output=s:find('output',1,true) or s:match('%f[%a]out%f[%A]') or s:find('midi out',1,true)
    if (output or s=='channel' or s=='ch' or s=='midi channel') and (s:find('channel',1,true) or s:match('%f[%a]ch%f[%A]')) then
      return 'channel'
    end
    if (output or s=='note' or s=='midi note' or s=='note number' or s=='midi note number') and s:find('note',1,true) then
      return 'note'
    end
  end
  local function inspect(fx)
    if seen[fx] then
      return
    end;
    seen[fx]=true
    visited=visited+1;
    if visited>256 then
      limited=true;
      return
    end
    if reaper.TrackFX_GetNamedConfigParm then
      local ok,count=reaper.TrackFX_GetNamedConfigParm(track,fx,'container_count');
      count=ok and tonumber(count)
      if count and count>0 then
        if count>256 then
          limited=true;
          return
        end;
        for i=0,count-1 do
          local good,id=reaper.TrackFX_GetNamedConfigParm(track,fx,'container_item.'..i);
          if good and tonumber(id) then
            inspect(tonumber(id))
          end
        end;
        return
      end
    end
    local p={fx=fx}
    local count=reaper.TrackFX_GetNumParams(track,fx)
    if count<0 or count>4096 or parameters+count>4096 then
      limited=true;
      return
    end
    parameters=parameters+count
    for i=0,count-1 do
      local _,name=reaper.TrackFX_GetParamName(track,fx,i,'');
      local key=role(name)
      if key then
        if p[key]~=nil then
          p.ambiguous=true
        end;
        p[key]=i
      end
    end
    if p.channel~=nil and p.note~=nil then
      complete[#complete+1]=p
    elseif p.channel~=nil or p.note~=nil then
      partials[#partials+1]=p
    end
  end
  local count=reaper.TrackFX_GetCount(track)
  if count>256 then
    return nil,nil,'hc_fx_scan_limit'
  end
  for fx=0,count-1 do
    inspect(fx)
  end
  if limited then
    return nil,nil,'hc_fx_scan_limit'
  end
  if #complete>1 or #complete==0 and #partials>1 then
    return nil,nil,'hc_fx_duplicate'
  end
  local p=complete[1] or partials[1]
  if not p then
    return nil,nil,'hc_fx_missing'
  end
  if p.ambiguous then
    return nil,nil,'hc_fx_duplicate'
  end
  local function value(param)
    if param==nil then
      return
    end
    local raw,minimum,maximum=reaper.TrackFX_GetParam(track,p.fx,param)
    if reaper.TrackFX_GetFormattedParamValue then
      local ok,text=reaper.TrackFX_GetFormattedParamValue(track,p.fx,param,'')
      local numeric=ok and type(text)=='string' and tonumber(text:match('^%s*(%d+)%s*$'))
      if numeric then
        return numeric
      end
    end
    return raw
  end
  local ch=value(p.channel);
  local note=value(p.note)
  local function valid(v,max)
    return type(v)=='number' and v==v and v>=0 and v<=max and v%1==0
  end
  local channel_ok=valid(ch,16);
  local note_ok=valid(note,127)
  if not channel_ok then
    ch=nil
  end;
  if not note_ok then
    note=nil
  end
  if reaper.TrackFX_GetOffline(track,p.fx) then
    return ch,note,'hc_fx_offline',p
  end
  if not reaper.TrackFX_GetEnabled(track,p.fx) then
    return ch,note,'hc_fx_bypass',p
  end
  if p.channel==nil then
    return nil,note,'hc_fx_channel_missing',p
  end
  if p.note==nil then
    return ch,nil,'hc_fx_note_missing',p
  end
  if not channel_ok or not note_ok then
    return ch,note,'hc_midi_setup',p
  end
  return ch,note,nil,p
end

-- Shared Control draft/validation/write path. GUIDs identify tracks; names never do.

-- =============================================================================
-- [09] SHOW FUNCTIONS: SONGS, TIMELINE, PLAYBACK, HEALTH
-- =============================================================================

-- SONG METRICS

function meter_values(value)
  local text=tostring(value or ""):gsub("\194\160"," ")
  local n,d=text:match("^%s*(%d+)%s*/%s*(%d+)%s*$")
  n,d=tonumber(n),tonumber(d)
  if not n or n<1 or n>64 or not d or d<1 or d>64 or (d & (d-1))~=0 then
    return nil
  end
  return n,d,string.format("%d/%d",n,d)
end

function validate_song_metrics(bpm,basis,meter)
  local value=tonumber(bpm)
  if not value or value<=0 or value>960 then
    error(T("invalid_bpm"))
  end
  if not validated_bpm(bpm,basis) then
    error(T("invalid_basis"))
  end
  local n,d=meter_values(meter)
  if not n then
    error(T("invalid_meter")..": "..tostring(meter))
  end
  return value,n,d
end

-- SONGS

function set_meta(key,value)
  reaper.SetProjExtState(0,SONGS_EXT,tostring(key),tostring(value or ""))
end
function get_meta(key,default)
  local rv,val=reaper.GetProjExtState(0,SONGS_EXT,tostring(key))
  return (rv==1 and val and val~="") and val or (default or "")
end

function meta_key(idx,field)
  return string.format("SONG_%03d_%s",tonumber(idx) or 0,field)
end

default_tc_for_index = function(idx)
  local fps=CONFIG.DEFAULT_FPS or "25"
  local first=parse_tc_label(CONFIG.FIRST_TIMECODE or "01:00:00:00",fps) or 3600
  local step=parse_tc_label(CONFIG.TIMECODE_STEP or "00:30:00:00",fps) or 1800
  local base,drop=fps_label_to_chunk_values(fps)
  return seconds_to_tc(first+math.max(0,(tonumber(idx) or 1)-1)*step,tonumber(base),drop)
end

strip_song_prefix = function(name)
  local s=(name or ""):match("^%s*%d+%s*%-%s*(.*)$");
  return (s and s~="") and s or (name or "")
end

function normalize_song_name(idx,base_name)
  return string.format("%02d - %s",idx,(base_name~="" and base_name or "Song "..idx))
end

function parse_time_signature(ts)
  local n,d,canonical=meter_values(ts)
  if n then
    return n,d,canonical
  end
  error(T("invalid_meter")..": "..tostring(ts))
end

function read_song_core_values(pos,idx,fallback_name)
  local clean=strip_song_prefix(fallback_name or ("Song "..idx))
  local tempo_idx,bpm,ts_num,ts_den=get_tempo_marker_exact(pos)
  local basis=get_meta(meta_key(idx,"BPM_BASIS"),"1/4")
  if tempo_idx then
    local native_basis=reaper.GetSetTempoTimeSigMarkerBasis(0,tempo_idx,0,false)
    for label,value in pairs(DATA.BPM_BASES) do
      if value==native_basis then
        basis=label;
        break
      end
    end
  end
  local tc_item=find_track_item_at_pos(TRACK_TC_SMPTE,pos)
  if not read_tc_generator(tc_item) then
    tc_item=find_track_item_at_pos(TRACK_TC_MIDI,pos)
  end
  local tc_start=parse_tc_item_starttime(tc_item);
  local fps_val="25"
  local tc=read_tc_generator(tc_item)
  if tc then
    fps_val=tc.drop==1 and "29.97 DF" or math.abs(tc.fps-24000/1001)<0.001 and "23.976" or math.abs(tc.fps-30000/1001)<0.001 and "29.97 ND" or string.format("%g",tc.fps)
  end
  return {
    basis=basis,name=clean, bpm=bpm and string.format("%.10g",bpm/(DATA.BPM_BASES[basis] or 1)) or "",
    time_signature=(ts_num and ts_den) and string.format("%d/%d",ts_num,ts_den) or "4/4",
    tc=tc_start and seconds_to_tc(tc_start,fps_label_to_number(fps_val),tc and tc.drop or 0) or get_meta(meta_key(idx,"TC"),""),
    fps=tc and fps_val or get_meta(meta_key(idx,"FPS"),fps_val), has_bpm=bpm~=nil, has_tc=tc_start~=nil or find_track_item_at_pos(TRACK_TC_SMPTE,pos)~=nil,
    has_click=find_track_item_at_pos(TRACK_CLICK,pos)~=nil,
  }
end

sync_song_metadata = function(idx,pos,name,overrides)
  if not idx or not pos then
    return
  end
  local v=read_song_core_values(pos,idx,name)
  if overrides then
    for k,val in pairs(overrides) do
      v[k]=val
    end
  end
  set_meta(meta_key(idx,"INDEX"),idx);
  set_meta(meta_key(idx,"NAME"),v.name or "")
  set_meta(meta_key(idx,"BPM"),v.bpm or "");
  set_meta(meta_key(idx,"TIME_SIGNATURE"),v.time_signature or "4/4")
  set_meta(meta_key(idx,"TC"),v.tc or "");
  set_meta(meta_key(idx,"FPS"),v.fps or "25")
  set_meta(meta_key(idx,"BPM_ON"),bool_to_flag(v.has_bpm))
  set_meta(meta_key(idx,"TC_ON"),bool_to_flag(v.has_tc))
  set_meta(meta_key(idx,"CLICK_ON"),bool_to_flag(v.has_click))
end

sync_all_song_metadata = function()
  local songs=get_song_regions_sorted and get_song_regions_sorted() or {}
  set_meta("SONG_COUNT",#songs)
  for _,s in ipairs(songs) do
    sync_song_metadata(s.id,s.pos,s.name)
  end
end

-- Version system helpers
function song_shared_note(idx)
  local root=song_root(idx)
  return get_meta(meta_key(root,"COMMON_NOTE"),get_meta(meta_key(root,"NOTE"),""))
end

function song_set_shared_note(idx,value)
  local root=song_root(idx)
  for _,version in ipairs(get_versions_of_song(root)) do
    local old=get_meta(meta_key(version,"NOTE"),"")
    if get_meta(meta_key(version,"NOTE_ARCHIVED"),"")~="1" then
      set_meta(meta_key(version,"LEGACY_NOTE"),old)
      set_meta(meta_key(version,"NOTE_ARCHIVED"),"1")
      if version~=root and old~="" and old~=get_meta(meta_key(root,"NOTE"),"") then
        local note=song_get_version_note(version)
        set_meta(meta_key(version,"VERSION_NOTE"),note=="" and old or (note.."\n"..old))
      end
    end
  end
  set_meta(meta_key(root,"COMMON_NOTE"),value)
end

function song_set_shared_name(idx,name)
  for _,version in ipairs(get_versions_of_song(song_root(idx))) do
    local start,finish=get_song_region_by_index(version)
    if start then
      local label=normalize_song_name(version,name)
      reaper.SetProjectMarker2(0,version,true,start,finish,label)
      local _,nm,nr=reaper.CountProjectMarkers(0)
      for i=0,nm+nr-1 do
        local ok,region,pos,_,_,id=reaper.EnumProjectMarkers(i)
        if ok and not region and id==version and math.abs(pos-start)<0.0005 then
          reaper.SetProjectMarker2(0,id,false,pos,0,label)
        end
      end
      sync_song_metadata(version,start,name)
    end
  end
end

function song_get_parent(idx)
  return tonumber(get_meta(meta_key(idx,"PARENT_IDX"),"0")) or 0
end
function song_get_version_num(idx)
  return tonumber(get_meta(meta_key(idx,"VERSION_NUM"),"1")) or 1
end
function song_get_version_note(idx)
  return get_meta(meta_key(idx,"VERSION_NOTE"),"")
end
function song_set_version_meta(idx,parent,vnum,vnote)
  set_meta(meta_key(idx,"PARENT_IDX"),tostring(parent or 0))
  set_meta(meta_key(idx,"VERSION_NUM"),tostring(vnum or 1))
  set_meta(meta_key(idx,"VERSION_NOTE"),tostring(vnote or ""))
end

function get_versions_of_song(parent_idx)
  local results={parent_idx}
  local songs=get_song_regions_sorted and get_song_regions_sorted() or {}
  for _,s in ipairs(songs) do
    if song_get_parent(s.id)==parent_idx then
      results[#results+1]=s.id
    end
  end;
  table.sort(results);
  return results
end

function get_active_version(parent_idx)
  local versions=setlist_draft and setlist_draft.versions or active_version
  local id=versions[parent_idx] or parent_idx
  return get_song_region_by_index(id) and song_root(id)==parent_idx and id or parent_idx
end

function set_active_version(parent_idx,region_idx)
  if get_active_version(parent_idx)==region_idx then
    return
  end
  if setlist_draft then
    setlist_draft.versions[parent_idx]=region_idx;
    return
  end
  active_version[parent_idx]=region_idx;
  set_meta("ACTIVE_VERSION_"..parent_idx,region_idx)
end

function load_active_versions()
  local songs=get_song_regions_sorted and get_song_regions_sorted() or {}
  for _,s in ipairs(songs) do
    if song_get_parent(s.id)==0 then
      local saved=tonumber(get_meta("ACTIVE_VERSION_"..tostring(s.id),""))
      if saved then
        active_version[s.id]=saved
      end
    end
  end
end

get_song_regions_sorted = function()
  local _,nm,nr=reaper.CountProjectMarkers(0);
  local songs={}
  for i=0,nm+nr-1 do
    local rv,isrgn,pos,rgnend,name,id=reaper.EnumProjectMarkers(i)
    if rv and isrgn and id and id>=1 then
      local nm_trim=trim(name or "")
      if nm_trim~="" then
        songs[#songs+1]={id=id,pos=pos,rgnend=rgnend,name=nm_trim}
      end
    end
  end
  table.sort(songs,function(a,b)
    return a.pos<b.pos
  end
  );
  return songs
end

get_song_region_by_index = function(idx)
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do
    local rv,isrgn,pos,rgnend,name,id=reaper.EnumProjectMarkers(i)
    if rv and isrgn and id==idx then
      return pos,rgnend,name
    end
  end;
  return nil,nil,nil
end

function goto_index(n)
  local id=get_active_version(song_root(n));
  local pos=get_song_region_by_index(id)
  if pos then
    navigate_to_position(pos)
  end
end

function get_name_for_index(n)
  local id=get_active_version(song_root(n));
  local _,_,name=get_song_region_by_index(id)
  return name or ("Song "..tostring(n))
end

get_current_region_index = function()
  local cur=reaper.GetCursorPosition();
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do
    local rv,isrgn,pos,rgnend,_,id=reaper.EnumProjectMarkers(i)
    if rv and isrgn and cur>=pos and cur<rgnend then
      return id
    end
  end;
  return nil
end

function get_show_song_context()
  local pos=(reaper.GetPlayState() & 1)==1 and reaper.GetPlayPosition() or reaper.GetCursorPosition()
  local current=song_at_position(pos);
  if not current then
    return nil,nil,nil
  end
  current=song_root(current)
  local order=get_active_logical_order()
  for i,id in ipairs(order) do
    if id==current then
      return order[i-1],current,order[i+1]
    end
  end
  return nil,current,nil
end

function get_physical_song_indices()
  local _,nm,nr=reaper.CountProjectMarkers(0);
  local seen={}
  for i=0,nm+nr-1 do
    local rv,isrgn,_,_,name,idx=reaper.EnumProjectMarkers(i)
    if rv and isrgn and idx and idx>=1 and trim(name or "")~="" and song_get_parent(idx)==0 then
      seen[idx]=true
    end
  end
  local list={};
  for k in pairs(seen) do
    list[#list+1]=k
  end;
  table.sort(list);
  return list
end

get_logical_song_order = function()
  if setlist_draft then
    return copy_table(setlist_draft.order)
  end
  local physical=get_physical_song_indices();
  local exists={}
  for _,idx in ipairs(physical) do
    exists[idx]=true
  end
  local saved=split_csv_numbers(project_song_state("SETLIST_ORDER"))
  local out,used={},{}
  for _,idx in ipairs(saved) do
    if exists[idx] and not used[idx] then
      out[#out+1]=idx;
      used[idx]=true
    end
  end
  for _,idx in ipairs(physical) do
    if not used[idx] then
      out[#out+1]=idx;
      used[idx]=true
    end
  end
  return out
end

function save_logical_song_order(order)
  if setlist_draft then
    setlist_draft.order=copy_table(order);
    return
  end
  set_meta("SETLIST_ORDER",join_csv_numbers(order or {}))
end

function get_passive_song_set()
  if setlist_draft then
    return copy_table(setlist_draft.passive)
  end
  local set={}
  for _,idx in ipairs(split_csv_numbers(project_song_state("PASSIVE_SONGS"))) do
    set[idx]=true
  end
  return set
end

function save_passive_song_set(set)
  if setlist_draft then
    setlist_draft.passive=copy_table(set);
    return
  end
  local list={};
  for idx,v in pairs(set) do
    if v then
      list[#list+1]=idx
    end
  end
  table.sort(list);
  set_meta("PASSIVE_SONGS",join_csv_numbers(list))
end

function toggle_passive_song(idx)
  local set=get_passive_song_set();
  local activating=set[idx];
  set[idx]=not set[idx];
  save_passive_song_set(set)
  reorder_sel[idx]=nil
  local cleaned={};
  for _,v in ipairs(reorder_order) do
    if v~=idx then
      cleaned[#cleaned+1]=v
    end
  end;
  reorder_order=cleaned
  if activating then
    local active,inactive={},{}
    for _,id in ipairs(get_logical_song_order()) do
      if id~=idx then
        local target=set[id] and inactive or active;
        target[#target+1]=id
      end
    end
    active[#active+1]=idx;
    for _,id in ipairs(inactive) do
      active[#active+1]=id
    end
    save_logical_song_order(active)
  end
end

get_active_logical_order = function()
  local passive=get_passive_song_set();
  local out={}
  for _,idx in ipairs(get_logical_song_order()) do
    if not passive[idx] then
      out[#out+1]=idx
    end
  end;
  return out
end

function navigate_live_song(target)
  if target then
    goto_index(target)
  end
end

next_region = function()
  local _,id,next_id=get_show_song_context()
  if not id and not next_id then
    next_id=get_active_logical_order()[1]
  end
  if id and not next_id then
    next_id=get_active_logical_order()[1]
  end
  navigate_live_song(next_id)
end

prev_region = function()
  local prev_id,id=get_show_song_context()
  if not id and not prev_id then
    local order=get_active_logical_order();
    prev_id=order[#order]
  end
  if id and not prev_id then
    local order=get_active_logical_order();
    prev_id=order[#order]
  end
  navigate_live_song(prev_id)
end

function song_root(id)
  local parent=song_get_parent(id);
  return parent>0 and parent or id
end

function song_at_position(pos)
  for _,song in ipairs(get_song_regions_sorted()) do
    if pos>=song.pos and pos<song.rgnend then
      return song.id,song.pos,song.rgnend
    end
  end
end

function song_slot()
  local id=0;
  local last=nil;
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do
    local ok,region,_,finish,_,number=reaper.EnumProjectMarkers(i)
    if ok and region then
      id=math.max(id,number);
      last=math.max(last or 0,finish)
    end
  end
  return id+1,last and last+(tonumber(CONFIG.SONG_GAP_MIN) or 5)*60 or (tonumber(CONFIG.FIRST_START_MIN) or 5)*60
end

function project_song_state(key)
  local ok,value=reaper.GetProjExtState(0,SONGS_EXT,key)
  if ok==1 then
    return value
  end
  return reaper.GetExtState(SONGS_EXT,key) or ""
end

-- TIMECODE

function update_tc_clock()
  local playing=(reaper.GetPlayState() & 1)==1
  local pos=playing and reaper.GetPlayPosition() or reaper.GetCursorPosition()
  local value,frame,label;
  local conflict=false
  for _,role in ipairs({"TC_SMPTE","TC_MIDI"}) do
    local tr=find_track_by_role(role)
    if tr then
      for i=0,reaper.CountTrackMediaItems(tr)-1 do
        local it=reaper.GetTrackMediaItem(tr,i);
        local start=reaper.GetMediaItemInfo_Value(it,"D_POSITION")
        if pos>=start and pos<start+reaper.GetMediaItemInfo_Value(it,"D_LENGTH") then
          local tc=read_tc_generator(it)
          if tc then
            local seconds=tc.start+(pos-start)*tc.rate
            if value and math.abs(value-seconds)>1/tc.fps then
              conflict=true
            end
            value=seconds;
            frame=tc.fps;
            label=seconds_to_tc(math.max(0,seconds),tc.fps,tc.drop)
          end
        end
      end
    end
  end
  local signature=(label and "TC" or "SYSTEM")..(playing and ":PLAY" or ":STOP")..(conflict and ":CONFLICT" or "")
  if cfg_bool(live_enabled and "LIVE_CLOCK_AUTO" or "CLOCK_AUTO") and
  (signature~=clock_signature or (not playing and clock_manual_pos and math.abs(pos-clock_manual_pos)>0.0001)) then
    clock_manual=false;
    clock_manual_pos=nil
  end
  clock_signature=signature
  if cfg_bool(live_enabled and "LIVE_CLOCK_AUTO" or "CLOCK_AUTO") and not clock_manual then
    clock_mode=label and not conflict and "TC" or "SYSTEM"
  end
  tc_clock_present=label~=nil and not conflict
  tc_clock_muted=tc_clock_present and get_mute(find_track_by_role("TC_SMPTE"))==1 and get_mute(find_track_by_role("TC_MIDI"))==1
  tc_clock_active=tc_clock_present and playing
  tc_clock_hint=conflict and "clock_conflict" or (label and "clock_tc" or "clock_missing")
  tc_clock_str=clock_mode=="SYSTEM" and os.date("%H:%M:%S") or (not conflict and label or "--:--:--:--")
end

function toggle_clock_mode()
  clock_manual=true;
  clock_manual_pos=reaper.GetCursorPosition()
  clock_mode=clock_mode=="SYSTEM" and "TC" or "SYSTEM"
  reaper.SetExtState(UI_SECTION,"CLOCK_MODE",clock_mode,true);
  update_tc_clock()
end

-- CLICK

-- Shared role mute operations for buttons, presets and Live mode.
function set_role_unmuted(role,on)
  local tr=find_track_by_role(role);
  if not tr then
    return
  end
  if on and (role=="SONG" or role=="LIVE") then
    local other=find_track_by_role(role=="SONG" and "LIVE" or "SONG")
    if other==tr then
      error(T("invalid_preset"))
    end
    if other then
      set_mute(other,1)
    end
  end
  set_mute(tr,on and 0 or 1)
end

function capture_role_mutes()
  local out={}
  for _,r in ipairs(DATA.TRACK_ROLE_ROWS) do
    local tr=find_track_by_role(r.key);
    if tr then
      out[#out+1]=r.key.."="..get_mute(tr)
    end
  end
  return table.concat(out,",")
end

function decode_mutes(text)
  local result={};
  for key,val in tostring(text):gmatch("([%w_]+)=([01])") do
    result[key]=tonumber(val)
  end
  if result.SONG==0 and result.LIVE==0 then
    error(T("invalid_preset"))
  end
  return result
end

function apply_mute_preset(text)
  local values=decode_mutes(text)
  for role,mute in pairs(values) do
    if mute==1 then
      local tr=find_track_by_role(role);
      if tr then
        set_mute(tr,1)
      end
    end
  end
  for role,mute in pairs(values) do
    if mute==0 then
      set_role_unmuted(role,true)
    end
  end
end

function save_custom_mutes()
  if custom_save_pending then
    custom_save_pending=nil;
    return
  end
  local value=capture_role_mutes();
  decode_mutes(value)
  if value~="" then
    custom_save_pending=value
  end
end

function custom_mute_slot(slot)
  local key=slot==1 and "CUSTOM_MUTES" or "CUSTOM_MUTES_2"
  if custom_save_pending then
    cfg_set(key,custom_save_pending);
    CONFIG[key]=custom_save_pending
    if setup_draft then
      setup_draft[key]=custom_save_pending
    end
    custom_save_pending=nil
  elseif CONFIG[key]~="" then
    apply_mute_preset(CONFIG[key])
  end
end

function preset_matches(text)
  if not text or text=="" then
    return false
  end
  local ok,values=pcall(decode_mutes,text);
  if not ok then
    return false
  end
  for role,mute in pairs(values) do
    local tr=find_track_by_role(role);
    if not tr or get_mute(tr)~=mute then
      return false
    end
  end
  return true
end

-- MARKERS

function get_marker_group_by_id(id)
  id=tonumber(id) or 1
  for _,g in ipairs(MARKER_GROUPS) do
    if g.id==id then
      return g
    end
  end
  return MARKER_GROUPS[1]
end

function marker_group_rgb(group)
  group=group or MARKER_GROUPS[1]
  local r,g,b=tostring(CONFIG["MARKER_SETUP_COLOR_"..group.key] or ""):match("(%d+),(%d+),(%d+)")
  return tonumber(r) or group.r,tonumber(g) or group.g,tonumber(b) or group.b
end
function marker_group_color(group)
  local r,g,b=marker_group_rgb(group);
  return reaper.ColorToNative(r,g,b)|0x1000000
end
function marker_ui_color(group)
  local r,g,b=marker_group_rgb(group);
  return col(r,g,b)
end

function set_active_marker_group(id)
  active_marker_group_id=tonumber(id) or 1;
  marker_filter_mode="TYPE"
  reaper.SetExtState(SONGS_EXT,"ACTIVE_MARKER_GROUP_ID",tostring(active_marker_group_id),true)
  reaper.SetExtState(SONGS_EXT,"MARKER_FILTER_MODE",marker_filter_mode,true)
end

function set_marker_filter(mode)
  marker_filter_mode=mode or "TYPE"
  reaper.SetExtState(SONGS_EXT,"MARKER_FILTER_MODE",marker_filter_mode,true)
end

function add_cue_marker(group_id)
  local group=get_marker_group_by_id(group_id or active_marker_group_id)
  local cur=reaper.GetCursorPosition();
  local _,nm,nr=reaper.CountProjectMarkers(0)
  local region_idx=nil
  for i=0,nm+nr-1 do
    local rv,isrgn,pos,rgnend,_,idx=reaper.EnumProjectMarkers(i)
    if rv and isrgn and cur>=pos and cur<rgnend then
      region_idx=idx;
      break
    end
  end
  if not region_idx then
    return
  end
  local base=(region_idx*1000)+((group.id or 1)*100);
  local used={}
  for i=0,nm+nr-1 do
    local rv,isrgn,_,_,_,idx=reaper.EnumProjectMarkers(i)
    if rv and not isrgn and idx and idx>base and idx<(base+100) then
      used[idx]=true
    end
  end
  local new_idx=nil;
  for k=1,99 do
    if not used[base+k] then
      new_idx=base+k;
      break
    end
  end
  if not new_idx then
    return
  end
  reaper.Undo_BeginBlock()
  reaper.AddProjectMarker2(0,false,cur,0,"",new_idx,marker_group_color(group))
  reaper.SetProjExtState(0,"HORPI_SHOWENGINE_MARKER_TYPES",tostring(new_idx),tostring(group.id))
  reaper.Undo_EndBlock("ShowEngine - Add "..mg_name(group).." Marker "..new_idx,-1)
  marker_page_message="Added "..mg_name(group).." marker #"..new_idx
  reaper.UpdateArrange()
end

function marker_navigation_available()
  local cur=(reaper.GetPlayState() & 1)==1 and reaper.GetPlayPosition() or reaper.GetCursorPosition()
  local id,p,e=song_at_position(cur);
  if not id then
    return false
  end
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do
    local ok,region,pos,_,_,idx=reaper.EnumProjectMarkers(i)
    if ok and not region and idx~=id and pos>=p-0.0001 and pos<e then
      local _,kind=reaper.GetProjExtState(0,"HORPI_SHOWENGINE_MARKER_TYPES",tostring(idx))
      if marker_filter_mode~="TYPE" or tonumber(kind)==active_marker_group_id then
        return true
      end
    end
  end
  return false
end

function goto_marker(delta)
  local cur=(reaper.GetPlayState() & 1)==1 and reaper.GetPlayPosition() or reaper.GetCursorPosition()
  local id,p,e=song_at_position(cur);
  if not id then
    return
  end
  local list={};
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do
    local rv,isrgn,pos,_,_,idx=reaper.EnumProjectMarkers(i)
    if rv and not isrgn and idx~=id and pos>=p-0.0001 and pos<e then
      local _,kind=reaper.GetProjExtState(0,"HORPI_SHOWENGINE_MARKER_TYPES",tostring(idx))
      if marker_filter_mode~="TYPE" or tonumber(kind)==active_marker_group_id then
        list[#list+1]=pos
      end
    end
  end
  table.sort(list)
  if #list==0 then
    return
  end
  if delta>0 then
    for _,pos in ipairs(list) do
      if pos>cur+0.0001 then
        navigate_to_position(pos);
        return
      end
    end
    navigate_to_position(list[1])
  else
    for i=#list,1,-1 do
      if list[i]<cur-0.0001 then
        navigate_to_position(list[i]);
        return
      end
    end
    navigate_to_position(list[#list])
  end
end

-- PLAYBACK CLEAN

function update_layout_sizes()
  local scale=live_enabled and 1.5 or 1
  ROW_W_TOTAL=BASE_ROW_W*scale;
  CTRL_H=UI_METRICS.button_height*scale
  if live_enabled and cfg_bool("LIVE_FULLSCREEN") and SETUP_RUNTIME and SETUP_RUNTIME.restore then
    local width=SETUP_RUNTIME.restore.work_w
    if width and width>0 then
      ROW_W_TOTAL=math.max(BASE_ROW_W,width-16)
    end
  end
  ROW1_BTN_W=(ROW_W_TOTAL-SPACING*3)/4
  BTN3_W=math.floor((ROW_W_TOTAL-SPACING*2)/3);
  BTN2_W=math.floor((ROW_W_TOTAL-SPACING)/2)
end

function leave_live_mode()
  if not live_enabled then
    return
  end
  local project_exists=false;
  local index=0
  repeat
    local project=reaper.EnumProjects(index,"");
    if project==live_project then
      project_exists=true;
      break
    end;
    index=index+1
  until not project
  if project_exists then
    for i=0,reaper.CountTracks(live_project)-1 do
      local tr=reaper.GetTrack(live_project,i);
      local value=live_snapshot and live_snapshot[reaper.GetTrackGUID(tr)]
      if value~=nil then
        set_mute(tr,value)
      end
    end
  end
  SETUP_RUNTIME.restore_pending=cfg_bool("LIVE_FULLSCREEN") and SETUP_RUNTIME.restore~=nil
  if not SETUP_RUNTIME.restore_pending then
    SETUP_RUNTIME.restore=nil
  end
  live_enabled=false;
  live_snapshot=nil;
  live_project=nil;
  live_gestures={};
  live_hold_fired=false;
  live_hold_released=false;
  update_layout_sizes()
end

function navigate_to_position(pos)
  local mode=CONFIG[live_enabled and "LIVE_STEP_PLAYBACK" or "STANDARD_STEP_PLAYBACK"] or "KEEP"
  local stop=mode~="KEEP"
  if stop and reaper.GetPlayState()~=0 then
    reaper.OnStopButton()
  end
  reaper.SetEditCurPos(pos,true,not stop)
  if mode=="START" then
    reaper.OnPlayButton()
  end
  transport_song=nil;
  transport_last_pos=nil
end

function live_access_key(label)
  local id=label:match("###(.+)$") or ""
  if id:match("^song_%d+$") then
    return "LIVE_SETLIST"
  elseif id=="context_prev" or id=="context_next" or id=="btn_prev" or id=="btn_next" then
    return "LIVE_NAV"
  elseif id:match("^mute_custom_") or id=="save_custom" then
    return "LIVE_CUSTOM"
  elseif id:match("^mute_") or id:match("^tc_mute_") then
    return "LIVE_MUTES_ACCESS"
  elseif id=="clean" then
    return "LIVE_CLEAN"
  elseif id=="clock" then
    return "LIVE_CLOCK"
  end
end

function live_access_for(label)
  if not live_enabled or (reaper.GetPlayState() & 1)==0 then
    return "ON"
  end
  local key=live_access_key(label);
  return key and CONFIG[key] or "ON"
end

function live_accept_gesture(id,mode,pressed)
  -- Consume the release as well as the hold, even if navigation stopped playback
  -- and live_access_for now returns ON. Reset only after all widgets have run.
  if live_hold_fired then
    if not reaper.ImGui_IsMouseDown(ctx,0) then
      live_hold_released=true
    end
    return false
  end
  if mode=="OFF" then
    live_gestures[id]=nil;
    return false
  end
  if mode=="ON" then
    live_gestures[id]=nil;
    return pressed
  end
  if mode=="DOUBLE" then
    return reaper.ImGui_IsItemHovered(ctx) and reaper.ImGui_IsMouseDoubleClicked(ctx,0)
  end
  if mode=="HOLD" then
    if not reaper.ImGui_IsMouseDown(ctx,0) then
      live_gestures[id]=nil;
      return false
    end
    if reaper.ImGui_IsItemActive(ctx) and reaper.ImGui_IsItemHovered(ctx) then
      local now=reaper.time_precise();
      local state=live_gestures[id] or {start=now}
      live_gestures[id]=state
      if now-state.start>=0.7 then
        live_hold_fired=true;
        return true
      end
    else
      live_gestures[id]=nil
    end
  end
  return false
end

function live_finish_gestures()
  if live_hold_released or not reaper.ImGui_IsMouseDown(ctx,0) then
    live_hold_fired=false;
    live_hold_released=false;
    live_gestures={}
  end
end

function toggle_live_mode()
  if live_enabled then
    leave_live_mode();
    return
  end
  if setlist_edit_mode or new_song_open or edit_song_open or setup_open then
    error(T("busy_edit"))
  end
  decode_mutes(CONFIG.LIVE_MUTES)
  live_snapshot={};
  live_project=reaper.EnumProjects(-1,"")
  for i=0,reaper.CountTracks(0)-1 do
    local tr=reaper.GetTrack(0,i);
    live_snapshot[reaper.GetTrackGUID(tr)]=get_mute(tr)
  end
  custom_save_pending=nil
  SETUP_RUNTIME.restore=SETUP_RUNTIME.window;
  SETUP_RUNTIME.restore_pending=false
  apply_mute_preset(CONFIG.LIVE_MUTES);
  live_enabled=true;
  main_tab="HOME";
  update_layout_sizes()
end

-- Future visibility rule (not enabled while testing): Clean only when a track
-- outside its saved pin layout is pinned; Health only when an issue is present.
function clean_needed()
  local saved={};
  for guid in tostring(CONFIG.CLEAN_PINS):gmatch("{[^}]+}") do
    saved[guid]=true
  end
  local expected={}
  for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do
    local track=find_track_by_role(row.key)
    if track then
      local guid=reaper.GetTrackGUID(track);
      expected[guid]=saved[guid]==true
    end
  end
  for i=0,reaper.CountTracks(0)-1 do
    local track=reaper.GetTrack(0,i)
    if (reaper.GetMediaTrackInfo_Value(track,"B_TCPPIN")>0)~=(expected[reaper.GetTrackGUID(track)]==true) then
      return true
    end
  end
  return false
end

function clean_pins()
  local saved={};
  for guid in tostring(CONFIG.CLEAN_PINS):gmatch("{[^}]+}") do
    saved[guid]=true
  end
  local selected={}
  for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do
    local track=find_track_by_role(row.key)
    if track then
      local guid=reaper.GetTrackGUID(track);
      selected[guid]=saved[guid]
    end
  end
  with_song_undo("ShowEngine - Clean pins",function()
    for i=0,reaper.CountTracks(0)-1 do
      local tr=reaper.GetTrack(0,i)
      reaper.SetMediaTrackInfo_Value(tr,"B_TCPPIN",selected[reaper.GetTrackGUID(tr)] and 1 or 0)
    end
    reaper.TrackList_AdjustWindows(false)
  end
  )
end

function transport_go_stop()
  local playing=(reaper.GetPlayState() & 1)==1
  if playing then
    local id=song_at_position(reaper.GetPlayPosition()) or transport_song
    reaper.OnStopButton();
    if id then
      local p=get_song_region_by_index(id);
      if p then
        reaper.SetEditCurPos(p,true,false)
      end
    end
    transport_song=nil;
    transport_last_pos=nil
  else
    local id=song_at_position(reaper.GetCursorPosition());
    if not id then
      return
    end
    id=get_active_version(song_root(id));
    local p=get_song_region_by_index(id)
    reaper.SetEditCurPos(p,true,false);
    transport_song=id;
    transport_last_pos=p;
    reaper.OnPlayButton()
  end
end

-- HEALTH INSPECTIONS

function health_add(category,label,detail,level,attention)
  health_rows[#health_rows+1]={category=category,label=label,detail=detail,level=level,attention=attention~=false}
end

function health_track_route(track,expected)
  if expected=="None" then
    return 0,""
  end
  if not reaper.GetTrackNumSends or not reaper.GetTrackSendInfo_Value then
    return -1,T("hc_route_unchecked")
  end
  local midi=expected:match("^MIDI")~=nil;
  local expected_device=tonumber(expected:match("^MIDI DEVICE (%d+)$"));
  local output=tonumber(expected:match("^OUT (%d+)"))
  local queue,seen,observed={track},{},{};
  local index=1
  while index<=#queue and index<=256 do
    local current=queue[index];
    index=index+1
    if not seen[current] then
      seen[current]=true
      if midi then
        local hw=reaper.GetMediaTrackInfo_Value(current,"I_MIDIHWOUT")
        -- MIDI OUT/2 are logical Setup labels: no device-slot binding is saved.
        -- A valid assigned REAPER device must not be falsely required to be slot 0/1.
        if hw and hw>=0 and (not expected_device or ((math.floor(hw)>>5)&31)==expected_device-1) then
          local device=(math.floor(hw)>>5)&31;
          local label="MIDI #"..(device+1)
          if reaper.GetMIDIOutputName then
            local ok,name=reaper.GetMIDIOutputName(device,"");
            if ok and name~="" then
              label=name
            end
          end
          if setup_midi_output_enabled(device) then
            local available=reaper.GetMIDIOutputName(device,"")
            if available then
              return 0,label
            end
          end
        end
      else
        for i=0,reaper.GetTrackNumSends(current,1)-1 do
          local dst=reaper.GetTrackSendInfo_Value(current,1,i,"I_DSTCHAN");
          local src=reaper.GetTrackSendInfo_Value(current,1,i,"I_SRCCHAN")
          local muted=reaper.GetTrackSendInfo_Value(current,1,i,"B_MUTE")
          if dst and src and src>=0 and (not muted or muted==0) then
            local channel=math.floor(dst)&1023;
            local mono=(math.floor(dst)&1024)~=0
            observed[#observed+1]="OUT "..(channel+1)..(mono and " (mono)" or "/"..(channel+2))
            if output and ((mono and channel>=output-1 and channel<=output) or (not mono and channel==output-1)) then
              return 0,observed[#observed]
            end
          end
        end
      end
      local main=reaper.GetMediaTrackInfo_Value(current,"B_MAINSEND")
      if main and main>0 then
        local parent=reaper.GetParentTrack(current)
        if parent then
          queue[#queue+1]=parent
        elseif not midi and expected=="MASTER 1/2" then
          return 0,"MASTER 1/2"
        elseif not midi and output and reaper.GetMasterTrack then
          local master=reaper.GetMasterTrack(0);
          if master and master~=current then
            queue[#queue+1]=master
          end
        end
      end
      for i=0,reaper.GetTrackNumSends(current,0)-1 do
        local muted=reaper.GetTrackSendInfo_Value(current,0,i,"B_MUTE")
        local src=reaper.GetTrackSendInfo_Value(current,0,i,"I_SRCCHAN")
        local flags=reaper.GetTrackSendInfo_Value(current,0,i,"I_MIDIFLAGS")
        local allowed=midi and flags and (math.floor(flags)&31)~=31 or (not midi and src and src>=0)
        if allowed and (not muted or muted==0) then
          local target=reaper.GetTrackSendInfo_Value(current,0,i,"P_DESTTRACK");
          if target and target~=0 then
            queue[#queue+1]=target
          end
        end
      end
    end
  end
  return index>256 and -1 or 2,T(index>256 and "hc_route_unchecked" or "hc_route_mismatch")..": "..expected.."; "..T("hc_found")..": "..(#observed>0 and table.concat(observed,", ") or T("hc_missing"))
end

function health_inspect_tracks()
  health_details={TRACKS={},CONTROL={},LAYOUT={}};
  health_inspected_roles=0;
  health_inspected_control=0
  for _,role in ipairs(DATA.TRACK_ROLE_ROWS) do
    if role_enabled(role.key) then
      health_inspected_roles=health_inspected_roles+1
      local expected=CONFIG[role.name] or "";
      local matches={}
      for i=0,reaper.CountTracks(0)-1 do
        local tr=reaper.GetTrack(0,i);
        local _,name=reaper.GetTrackName(tr)
        if trim(expected)~="" and normalize_name(name)==normalize_name(expected) then
          matches[#matches+1]={track=tr,name=name}
        end
      end
      local level,issue=0,""
      if trim(expected)=="" then
        level,issue=2,T("hc_name_empty")
      elseif #matches==0 then
        level,issue=2,T("hc_missing")
      elseif #matches>1 then
        level,issue=2,T("hc_unique")
      elseif matches[1].name~=expected then
        level,issue=1,T("hc_name_diff")
      end
      if #matches==1 then
        local route_level,route_issue=health_track_route(matches[1].track,CONFIG[role.route] or "None")
        if route_level<0 then
          health_add("TRACKS",T(role.label_key),route_issue,-1,false)
        elseif route_level>0 then
          level=math.max(level,route_level);
          issue=issue~="" and (issue.."; "..route_issue) or route_issue
        end
        if cfg_bool("FORCE_TIMEBASE") then
          local timebase=reaper.GetMediaTrackInfo_Value(matches[1].track,"C_BEATATTACHMODE")
          if timebase and timebase<0 and reaper.GetSetProjectInfo then
            timebase=reaper.GetSetProjectInfo(0,"PROJECT_TIMEBASE",0,false)
          end
          if timebase and timebase>0 then
            level=math.max(level,1);
            issue=issue~="" and (issue.."; "..T("hc_timebase_issue")) or T("hc_timebase_issue")
          end
          local bad_items=0
          for i=0,reaper.CountTrackMediaItems(matches[1].track)-1 do
            local item=reaper.GetTrackMediaItem(matches[1].track,i)
            local mode=reaper.GetMediaItemInfo_Value(item,"C_BEATATTACHMODE")
            local stretch=reaper.GetMediaItemInfo_Value(item,"C_AUTOSTRETCH")
            if (mode and mode>0) or (stretch and stretch>0) then
              bad_items=bad_items+1
            end
          end
          if bad_items>0 then
            level=math.max(level,1);
            local detail=T("hc_item_timebase_issue")..": "..bad_items
            issue=issue~="" and (issue.."; "..detail) or detail
          end
        end
      end
      local names={};
      for _,match in ipairs(matches) do
        names[#names+1]=match.name
      end
      health_details.TRACKS[#health_details.TRACKS+1]={level=level,cells={T(role.label_key),expected,table.concat(names," / "),CONFIG[role.route] or "—",issue}}
      health_add("TRACKS",T(role.label_key),issue,level,level>0)
    end
  end
  if role_enabled("MIDI_CTRL") then
    local root=find_track_by_role("MIDI_CTRL")
    if not root then
      health_details.CONTROL[#health_details.CONTROL+1]={level=2,cells={CONFIG.TRACK_MIDI_CTRL or "MIDI CONTROL","—","—",T("hc_missing")}}
      health_add("CONTROL",CONFIG.TRACK_MIDI_CTRL or "MIDI CONTROL",T("hc_missing"),2,true)
    else
      local leaves={};
      local collisions={}
      for _,entry in ipairs(control_copy_tracks()) do
        if reaper.GetMediaTrackInfo_Value(entry.track,"I_FOLDERDEPTH")<=0 then
          health_inspected_control=health_inspected_control+1
          local channel,note,reason=control_mapper_values(entry.track)
          local row={level=reason and (reason=="hc_midi_same" and 1 or 2) or 0,cells={entry.name,FORMAT.integer(channel),FORMAT.integer(note),reason and T(reason) or ""}}
          leaves[#leaves+1]=row
          if channel and channel>0 and note then
            local key=channel..":"..note;
            collisions[key]=collisions[key] or {};
            collisions[key][#collisions[key]+1]=row
          end
        end
      end
      for _,rows in pairs(collisions) do
        if #rows>1 then
          for _,row in ipairs(rows) do
            row.level=2;
            row.cells[4]=T("hc_midi_collision")
          end
        end
      end
      if #leaves==0 then
        leaves[1]={level=1,cells={CONFIG.TRACK_MIDI_CTRL or "MIDI CONTROL","—","—",T("hc_empty_control")}}
      end
      for _,row in ipairs(leaves) do
        health_details.CONTROL[#health_details.CONTROL+1]=row;
        health_add("CONTROL",row.cells[1],row.cells[4],row.level,row.level>0)
      end
    end
  end
end

function region_contains_range(start,finish,region_start,region_finish)
  return start>=region_start-0.000001 and finish<=region_finish+0.000001
end

function health_inspect_region_bounds()
  local regions=get_song_regions_sorted();
  local epsilon=0.001
  if #regions==0 then
    health_add("LAYOUT",T("hc_layout"),T("hc_no_regions"),-1,false);
    return
  end
  local function contains(start,finish)
    for _,r in ipairs(regions) do
      if start>=r.pos-epsilon and finish<=r.rgnend+epsilon then
        return r
      end
    end
  end
  local function nearest(start,finish)
    local best,score
    for _,r in ipairs(regions) do
      local overlap=math.max(0,math.min(finish,r.rgnend)-math.max(start,r.pos))
      local distance=math.max(r.pos-finish,start-r.rgnend,0)
      local value=overlap>0 and -overlap or distance
      if not score or value<score then
        best,score=r,value
      end
    end
    return best
  end
  local function issue(kind,label,start,finish,item,track,region,detail)
    local range=string.format("%.3f–%.3f",start,finish)
    local text=label.." ["..range.."]"..(region and " / "..(region.name or tostring(region.id or "")) or "")..(detail and " — "..detail or "")
    health_details.LAYOUT[#health_details.LAYOUT+1]={level=1,cells={kind,text},pos=start,finish=finish,item=item,track=track}
    health_add("LAYOUT",kind,text,1,true)
  end
  local _,markers,count=reaper.CountProjectMarkers(0)
  for i=0,markers+count-1 do
    local ok,is_region,pos,_,name,id=reaper.EnumProjectMarkers(i)
    if ok and not is_region and not contains(pos,pos) then
      local region=nearest(pos,pos);
      local delta=pos<region.pos and pos-region.pos or pos-region.rgnend
      issue(T("hc_outside_marker"),tostring(id).." "..name,pos,pos,nil,nil,region,T(delta<0 and "hc_before" or "hc_after").." "..string.format("%.3f s",math.abs(delta)))
    end
  end
  for i=0,reaper.CountTracks(0)-1 do
    local track=reaper.GetTrack(0,i);
    local _,name=reaper.GetTrackName(track)
    for j=0,reaper.CountTrackMediaItems(track)-1 do
      local item=reaper.GetTrackMediaItem(track,j);
      local start=reaper.GetMediaItemInfo_Value(item,"D_POSITION");
      local finish=start+reaper.GetMediaItemInfo_Value(item,"D_LENGTH")
      if not contains(start,finish) then
        local region=nearest(start,finish);
        local parts={}
        if start<region.pos-epsilon then
          parts[#parts+1]=T("hc_start_early").." "..string.format("%.3f s",region.pos-start)
        end
        if finish>region.rgnend+epsilon then
          parts[#parts+1]=T("hc_end_late").." "..string.format("%.3f s",finish-region.rgnend)
        end
        if finish<region.pos-epsilon then
          parts={T("hc_before").." "..string.format("%.3f s",region.pos-finish)}
        elseif start>region.rgnend+epsilon then
          parts={T("hc_after").." "..string.format("%.3f s",start-region.rgnend)}
        end
        issue(T("hc_outside_item"),name.." #"..(j+1),start,finish,item,track,region,table.concat(parts,"; "))
      end
    end
  end
  -- Only continuous backing/clock sources have a region-start requirement.
  -- Notes, cues and other short MIDI items may intentionally start later.
  for _,role in ipairs({"SONG","HD_AUDIO","TC_SMPTE","TC_MIDI","CLICK"}) do
    local track=find_track_by_role(role)
    if track then
      local _,name=reaper.GetTrackName(track)
      for _,region in ipairs(regions) do
        local first,first_item,continuous
        for i=0,reaper.CountTrackMediaItems(track)-1 do
          local item=reaper.GetTrackMediaItem(track,i);
          local pos=reaper.GetMediaItemInfo_Value(item,"D_POSITION");
          local finish=pos+reaper.GetMediaItemInfo_Value(item,"D_LENGTH")
          local take=reaper.GetActiveTake(item);
          local source=take and reaper.GetMediaItemTake_Source(take)
          local kind=source and reaper.GetMediaSourceType(source) or ""
          local required=kind=="LTC" or kind=="CLICK" or ((role=="SONG" or role=="HD_AUDIO") and kind~="MIDI" and kind~="")
          if pos<region.rgnend-epsilon and finish>region.pos+epsilon and (not first or pos<first) then
            first,first_item,continuous=pos,item,required
          end
        end
        if continuous and first>region.pos+epsilon and contains(first,first+reaper.GetMediaItemInfo_Value(first_item,"D_LENGTH")) then
          issue(T("hc_late_start"),name,first,first+reaper.GetMediaItemInfo_Value(first_item,"D_LENGTH"),first_item,track,region,T("hc_start_late").." "..string.format("%.3f s",first-region.pos))
        end
      end
    end
  end
  health_add("LAYOUT",T("hc_layout"),T("status_ok"),0,false)
end

-- Manual, asynchronous update checks. No installers are downloaded or run.
-- Only version numbers are read from the official release pages.

-- UPDATE CHECKS

function health_version_parts(text)
  local version=tostring(text or ""):match("[vV]?(%d+[%d%.]*)")
  if not version then
    return nil
  end
  local parts={};
  for value in version:gmatch("%d+") do
    parts[#parts+1]=tonumber(value)
  end
  return parts,version
end

function health_compare_versions(installed,latest)
  local a=health_version_parts(installed);
  local b=health_version_parts(latest)
  if not a or not b then
    return nil
  end
  for i=1,math.max(#a,#b) do
    if (a[i] or 0)<(b[i] or 0) then
      return -1
    elseif (a[i] or 0)>(b[i] or 0) then
      return 1
    end
  end
  return 0
end

function health_local_release()
  if not reaper.get_action_context or not reaper.EnumerateSubdirectories then
    return nil
  end
  local _,filename=reaper.get_action_context()
  local root=tostring(filename):match("^(.-)[/\\]Release_[%d%.]+[/\\]02 %- Code[/\\]")
  if not root then
    return nil
  end
  local latest;
  local i=0
  while i<1000 do
    local name=reaper.EnumerateSubdirectories(root,i);
    if not name then
      break
    end
    local version=name:match("^Release_(%d+%.%d+%.%d+%.%d+)$") or name:match("^Release_(%d+%.%d+%.%d+)$")
    local file=version and root.."/"..name.."/02 - Code/ShowEngine_by_Horpi_v"..version:gsub("%.","_")..".lua"
    if version and reaper.file_exists(file) and (not latest or health_compare_versions(latest,version)==-1) then
      latest=version
    end
    i=i+1
  end
  return latest
end

function health_updates_rows()
  local imgui=T("hc_unknown")
  if reaper.ImGui_GetVersion then
    local a,b,c=reaper.ImGui_GetVersion();
    imgui=c or a or imgui
  end
  local installed={REAPER=reaper.GetAppVersion(),SWS=reaper.CF_GetSWSVersion and reaper.CF_GetSWSVersion() or T("hc_unknown"),ReaImGui=imgui,ShowEngine=VERSION.plugin}
  local urls={REAPER="https://www.reaper.fm/download.php",SWS="https://github.com/reaper-oss/sws/releases/latest",ReaImGui="https://gitlab.com/cfillion/reaimgui/-/tags"}
  for _,name in ipairs({"REAPER","SWS","ReaImGui","ShowEngine"}) do
    local latest=name=="ShowEngine" and health_local_release() or health_updates.latest[name]
    local comparison=latest and health_compare_versions(installed[name],latest)
    local level,detail=-1,tostring(installed[name]).." — "..T("hc_update_unknown")
    if comparison then
      level=comparison<0 and 1 or 0;
      detail=tostring(installed[name]).." → "..latest.." — "..T(comparison<0 and "hc_update_available" or "hc_update_current")
      if name=="ShowEngine" then
        detail=detail.." ("..T("hc_update_local")..")"
      end
    elseif name=="ShowEngine" then
      detail=tostring(installed[name]).." — "..T("hc_update_no_source")
    elseif health_updates.running then
      detail=tostring(installed[name]).." — "..T("hc_update_busy")
    elseif health_updates.errors[name] then
      detail=tostring(installed[name]).." — "..T("hc_update_failed")
    end
    health_add("UPDATES",name,detail,level,false)
    health_rows[#health_rows].url=urls[name];
    health_rows[#health_rows].update=comparison and comparison<0;
    health_rows[#health_rows].installed=tostring(installed[name])
    if name=="ShowEngine" then
      for _,component in ipairs({{"SE Core",VERSION.plugin},{"Marker Engine","1.0.0.0"},{"MIDI note force","1.0.0.0"},{"GrandMA3 Remote","0.1.0.0"}}) do
        health_add("UPDATES",component[1],component[2],-1,false)
        health_rows[#health_rows].child=true
      end
    end
  end
end

function health_update_launcher(command,result_path)
  local function quoted(value) return '"'..value:gsub('"','""')..'"' end
  return 'On Error Resume Next\r\n'..
    'CreateObject("WScript.Shell").Run '..quoted(command)..', 0, False\r\n'..
    'If Err.Number <> 0 Then\r\n'..
    ' Set output = CreateObject("Scripting.FileSystemObject").CreateTextFile('..quoted(result_path)..', True)\r\n'..
    ' output.WriteLine "REAPER=ERROR"\r\n output.WriteLine "SWS=ERROR"\r\n output.WriteLine "ReaImGui=ERROR"\r\n output.Close\r\nEnd If\r\n'
end

function health_write_windows_launcher(path,text)
  local file=io.open(path,"wb")
  if not file then return false end
  file:write("\255\254")
  for _,codepoint in utf8.codes(text) do
    if codepoint<=0xffff then file:write(string.pack("<I2",codepoint))
    else
      codepoint=codepoint-0x10000
      file:write(string.pack("<I2I2",0xd800+(codepoint>>10),0xdc00+(codepoint&0x3ff)))
    end
  end
  file:close()
  return true
end

function health_updates_start()
  if health_updates.running then
    return
  end
  health_updates.latest={};
  health_updates.errors={}
  if not reaper.ExecProcess or not tostring(reaper.GetOS()):match("Win") then
    for _,name in ipairs({"REAPER","SWS","ReaImGui"}) do
      health_updates.errors[name]=true
    end
    health_last_scan=-10;
    return
  end
  local directory=(os.getenv("TEMP") or reaper.GetResourcePath()).."/ShowEngine"
  reaper.RecursiveCreateDirectory(directory,0)
  local base=directory.."/update_"..os.date("%Y%m%d_%H%M%S").."_"..math.random(100000,999999)
  local script_path,result_path=base..".ps1",base..".txt"
  local result_literal="'"..result_path:gsub("'","''").."'"
  local script=[[
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$result = RESULT_PATH
$lines = New-Object System.Collections.Generic.List[string]
$sources = @(
  @{ Name='REAPER'; Url='https://www.reaper.fm/download.php'; Pattern='(?i)Version\s+([0-9]+\.[0-9.]+)' },
  @{ Name='SWS'; Url='https://api.github.com/repos/reaper-oss/sws/releases/latest'; Pattern='"tag_name"\s*:\s*"v(\d+\.\d+\.\d+\.\d+)"' },
  @{ Name='ReaImGui'; Url='https://gitlab.com/cfillion/reaimgui/-/tags'; Pattern='/-/tags/v(\d+(?:\.\d+)+)' }
)
foreach ($entry in $sources) {
  try {
    $html = (Invoke-WebRequest -UseBasicParsing -Uri $entry.Url -TimeoutSec 12 -Headers @{'User-Agent'='ShowEngine version check'}).Content
    $matchesFound = [regex]::Matches($html, $entry.Pattern)
    if ($matchesFound.Count -eq 0) { throw 'No version found' }
    $versions = @($matchesFound | ForEach-Object { $_.Groups[1].Value })
    # SWS links include stable builds. REAPER/ImGui pages list newest releases first.
    $version = $versions[0]
    $lines.Add($entry.Name + '=' + $version)
  } catch { $lines.Add($entry.Name + '=ERROR') }
}
$temporary = $result + '.partial'
[IO.File]::WriteAllLines($temporary, $lines, [Text.Encoding]::ASCII)
Move-Item -LiteralPath $temporary -Destination $result
]]
  script=script:gsub("RESULT_PATH",function()
    return result_literal
  end
  )
  local file=io.open(script_path,"wb")
  if not file then
    for _,name in ipairs({"REAPER","SWS","ReaImGui"}) do
      health_updates.errors[name]=true
    end;
    health_last_scan=-10;
    return
  end
  file:write("\239\187\191"..script);
  file:close()
  local command='powershell.exe -NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File "'..script_path..'"'
  local launcher_path=base..".vbs"
  local written=health_write_windows_launcher(launcher_path,health_update_launcher(command,result_path))
  local ok,response=false,nil
  if written then ok,response=pcall(reaper.ExecProcess,'wscript.exe //B //NoLogo "'..launcher_path..'"',-1) end
  if not ok or response==nil then
    os.remove(script_path);
    os.remove(launcher_path);
    for _,name in ipairs({"REAPER","SWS","ReaImGui"}) do
      health_updates.errors[name]=true
    end
  else
    health_updates.running=true;
    health_updates.started=reaper.time_precise();
    health_updates.script=script_path;
    health_updates.launcher=launcher_path;
    health_updates.result=result_path
  end
  health_last_scan=-10
end

function health_updates_poll()
  if not health_updates.running then
    return
  end
  local file=io.open(health_updates.result,"rb")
  if file then
    local text=file:read(4096);
    file:close()
    for name,value in text:gmatch("([%a]+)=([^\r\n]+)") do
      if name=="REAPER" or name=="SWS" or name=="ReaImGui" then
        if value:match("^%d+[%d%.]+$") then
          health_updates.latest[name]=value
        else
          health_updates.errors[name]=true
        end
      end
    end
    for _,name in ipairs({"REAPER","SWS","ReaImGui"}) do
      if not health_updates.latest[name] then
        health_updates.errors[name]=true
      end
    end
    os.remove(health_updates.result);
    os.remove(health_updates.script);
    if health_updates.launcher then os.remove(health_updates.launcher) end
    health_updates.running=false;
    health_last_scan=-10
  elseif reaper.time_precise()-health_updates.started>50 then
    health_updates.running=false;
    for _,name in ipairs({"REAPER","SWS","ReaImGui"}) do
      health_updates.errors[name]=true
    end;
    health_last_scan=-10
  end
end

function health_open_update(url)
  if not url then
    return
  end
  if reaper.CF_ShellExecute then
    reaper.CF_ShellExecute(url)
  elseif reaper.ExecProcess and tostring(reaper.GetOS()):match("Win") then
    reaper.ExecProcess('explorer.exe "'..url..'"',-1)
  end
end

-- HEALTH ENVIRONMENT

function health_inspect_environment()
  local ok,mode=false,''
  if reaper.GetAudioDeviceInfo then
    ok,mode=reaper.GetAudioDeviceInfo('MODE')
  end
  if ok==true then
    local _,name=reaper.GetAudioDeviceInfo('IDENT_OUT');
    local _,rate=reaper.GetAudioDeviceInfo('SRATE')
    health_add('SUMMARY',T('hc_audio'),tostring(mode)..' / '..tostring(name or '')..' / '..tostring(rate or '')..' Hz',0,false)
  else
    health_add('SUMMARY',T('hc_audio'),T('hc_device_closed'),1,true)
  end
  local names={};
  local present=0;
  local required=false
  for _,role in ipairs(DATA.TRACK_ROLE_ROWS) do
    if role_enabled(role.key) and tostring(CONFIG[role.route] or ''):match('^MIDI') then
      required=true
    end
  end
  if reaper.GetNumMIDIOutputs and reaper.GetMIDIOutputName then
    local count=reaper.GetNumMIDIOutputs()
    if type(count)=='number' then
      for i=0,math.min(count,32)-1 do
        local available,name=reaper.GetMIDIOutputName(i,'')
        if available==true and setup_midi_output_enabled(i) then
          present=present+1;
          if type(name)=='string' and name~='' then
            names[#names+1]=(i+1)..': '..name
          end
        end
      end
    end
  end
  local midi_level=required and present==0 and 1 or 0
  local missing_routes={}
  if reaper.GetMIDIOutputName then
    for i=0,reaper.CountTracks(0)-1 do
      local track=reaper.GetTrack(0,i);
      local assigned=reaper.GetMediaTrackInfo_Value(track,'I_MIDIHWOUT')
      if type(assigned)=='number' and assigned>=0 then
        local device=math.floor(assigned)//32
        local available=reaper.GetMIDIOutputName(device,'')
        if available~=true or not setup_midi_output_enabled(device) then
          local _,name=reaper.GetTrackName(track);
          missing_routes[#missing_routes+1]=tostring(name);
          midi_level=1
        end
      end
    end
  end
  health_add('SUMMARY',T('hc_midi_device'),T('hc_midi_devices_found')..': '..present..' / '..#names..(#names>0 and (' / '..table.concat(names,' / ')) or ''),midi_level,midi_level>0)
  for _,name in ipairs(missing_routes) do
    local detail=T('hc_missing')..': '..T('hc_midi_device')
    health_details.CONTROL[#health_details.CONTROL+1]={level=1,cells={name,'','',detail}}
    health_add('CONTROL',name,detail,1,true)
  end
  local timebase=reaper.GetSetProjectInfo and reaper.GetSetProjectInfo(0,'PROJECT_TIMEBASE',0,false)
  if type(timebase)=='number' and timebase>=0 and timebase<=2 then
    local level=cfg_bool('FORCE_TIMEBASE') and timebase~=0 and 1 or 0
    local detail=timebase==0 and T('hc_timebase_ok') or (T('hc_timebase')..': '..timebase)
    health_add('SUMMARY',T('hc_setup'),detail,level,level>0)
    health_add('TRACKS',T('hc_timebase'),detail,level,level>0)
    if level>0 then
      health_details.TRACKS[#health_details.TRACKS+1]={level=level,cells={T('hc_timebase'),'0',tostring(timebase),'',detail}}
    end
  else
    health_add('SUMMARY',T('hc_setup'),T('hc_api_unavailable'),-1,false)
  end
end

function health_scan()
  health_rows={};
  health_last_scan=reaper.time_precise()
  local pending=T("hc_category_pending")
  health_add("SUMMARY",T("hc_song_counts"),"All: "..#get_logical_song_order().."   active: "..#get_active_logical_order().." / passive: "..(#get_logical_song_order()-#get_active_logical_order()),0,false)
  health_add("SUMMARY",T("hc_setlists"),tostring(#manager.records),0,false)
  local loaded=manager_record(manager.loaded)
  health_add("SUMMARY",T("hc_current_setlist"),loaded and loaded.name or get_meta("SETLIST_CURRENT_NAME","")~="" and get_meta("SETLIST_CURRENT_NAME","") or "—",0,false)

  health_inspect_tracks();
  health_inspect_region_bounds();
  health_inspect_environment()

  health_add("SUMMARY",T("hc_checked_tracks"),tostring(health_inspected_roles),0,false)
  health_add("SUMMARY",T("hc_checked_control"),tostring(health_inspected_control),0,false)
  health_updates_rows()
  health_refresh_status()
end

function health_category_state(category)
  local state={level=0,pending=0,count=0,issues=0}
  for _,row in ipairs(health_rows) do
    if row.category==category and not row.child then
      state.count=state.count+1
      if row.level<0 then
        state.pending=state.pending+1
      end
      if row.attention and row.level>0 then
        state.level=math.max(state.level,row.level);
        state.issues=state.issues+1
      end
    end
  end
  return state
end

function health_refresh_status()
  status_level=0;
  status_messages={}
  for _,row in ipairs(health_rows) do
    if row.attention and row.level>0 then
      status_level=math.max(status_level,row.level);
      status_messages[#status_messages+1]=row.label..": "..row.detail
    end
  end
end

function status_check_quick()
  if reaper.time_precise()-health_last_scan>=2 then
    health_scan()
  end
end

function run_health_check_report()
  health_scan();
  health_page="SUMMARY";
  health_check_open=true
end

-- =============================================================================
-- [10] SETUP FUNCTIONS AND CONTROL OPERATIONS
-- =============================================================================

-- CONTROL OPERATIONS


function control_setup_seed()
  CONTROL_SETUP.mapper_cache={};
  CONTROL_SETUP.rendering=nil;
  CONTROL_SETUP.draft={};
  CONTROL_SETUP.patch={};
  CONTROL_SETUP.global={guid='GLOBAL',OUTPUT='',MA3_OBJECT='',MA3_KEY='',PYRO_TYPE='',FROM='',TO='',original={},changed={}}
  CONTROL_SETUP.types={};
  CONTROL_SETUP.types_dirty=false;
  CONTROL_SETUP.type_inputs={}
  local packed=get_meta('CONTROL_CUSTOM_TYPES','')
  if packed~='' then
    local ok,values=pcall(setlist_unpack,packed)
    if ok then
      CONTROL_SETUP.types=values
    else
      setup_message=T('manager_corrupt')
    end
  end
end

function control_setup_row(entry)
  local row=CONTROL_SETUP.draft[entry.guid]
  local now=reaper.time_precise()
  if row and (next(row.changed) or (CONTROL_SETUP.rendering and row.read_at and now-row.read_at<0.5)) then
    return row
  end
  -- Pending scans must not replace a previously read clean row with empty fields.
  local cached=CONTROL_SETUP.rendering and CONTROL_SETUP.mapper_cache[entry.track]
  if CONTROL_SETUP.rendering and not cached then
    control_mapper_values(entry.track);
    cached=CONTROL_SETUP.mapper_cache[entry.track]
  end
  if row and CONTROL_SETUP.rendering and not cached then
    return row
  end
  local ch,note=control_mapper_values(entry.track)
  local function meta(key)
    local _,value=reaper.GetSetMediaTrackInfo_String(entry.track,'P_EXT:SHOWENGINE_'..key,'',false)
    return value or ''
  end
  local midi=reaper.GetMediaTrackInfo_Value(entry.track,'I_MIDIHWOUT')
  row={track=entry.track,guid=entry.guid,read_at=now,original={},changed={}}
  row.CHANNEL=ch and string.format('%d',ch) or '';
  row.NOTE=note and string.format('%d',note) or ''
  row.OUTPUT=midi>=0 and ('MIDI DEVICE '..(((math.floor(midi)>>5)&31)+1)) or 'None'
  for _,key in ipairs({'PYRO','PYRO_TYPE','MA3_OBJECT','MA3_NUMBER','MA3_KEY'}) do
    row[key]=meta(key)
  end
  if row.PYRO_TYPE~='' then
    local found=false;
    for _,value in ipairs(CONTROL_SETUP.types or {}) do
      if value==row.PYRO_TYPE then
        found=true
      end
    end
    if not found then
      CONTROL_SETUP.types[#CONTROL_SETUP.types+1]=row.PYRO_TYPE
    end
  end
  for key,value in pairs(row) do
    if type(value)=='string' then
      row.original[key]=value
    end
  end
  CONTROL_SETUP.draft[entry.guid]=row;
  return row
end

function control_setup_set(row,key,value)
  row[key]=value;
  row.changed[key]=value~=row.original[key] or nil
end

function control_integer(value,minimum,maximum,label)
  local number=tonumber(value)
  if not number or number%1~=0 or number<minimum or number>maximum then
    error(label..': '..minimum..'–'..maximum..' ('..tostring(value)..')')
  end
  return number
end

function control_setup_plan()
  local live={};
  for _,entry in ipairs(control_copy_tracks()) do
    live[entry.guid]=entry
  end
  local plan={}
  for guid,row in pairs(CONTROL_SETUP.draft) do
    if next(row.changed) then
      if setup_draft and setup_draft.TRACK_MIDI_CTRL~=CONFIG.TRACK_MIDI_CTRL then
        return nil,T('s_control_root_changed')
      end
      local entry=live[guid]
      if not entry or entry.track~=row.track then
        return nil,'Control track changed: '..guid
      end
      local ok,item=pcall(function()
        local control={values={},metadata={}};
        local ch,note,reason,mapper=control_mapper_values(row.track)
        for _,key in ipairs({'CHANNEL','NOTE'}) do
          if row.changed[key] then
            if not mapper or (reason and reason~='hc_fx_channel_missing' and reason~='hc_fx_note_missing' and reason~='hc_midi_setup') then
              error(entry.name..': '..T(reason or 'hc_fx_missing'))
            end
            local param=mapper[key=='CHANNEL' and 'channel' or 'note']
            if param==nil then
              error(entry.name..': '..T(key=='CHANNEL' and 'hc_fx_channel_missing' or 'hc_fx_note_missing'))
            end
            local value=control_integer(row[key],key=='CHANNEL' and 0 or 0,key=='CHANNEL' and 16 or 127,key)
            local raw,minimum,maximum=reaper.TrackFX_GetParam(row.track,mapper.fx,param)
            -- Raw integer sliders can be safely written; unknown normalized/nonlinear controls cannot.
            local shown=key=='CHANNEL' and ch or note
            if raw~=shown or value<minimum or value>maximum then
              error(entry.name..': unsupported '..key..' parameter scale')
            end
            control.values[#control.values+1]={fx=mapper.fx,param=param,value=value,key=key}
          end
        end
        if row.changed.OUTPUT then
          if not mapper then
            error(entry.name..': '..T(reason or 'hc_fx_missing'))
          end
          if row.OUTPUT~='None' and not row.OUTPUT:match('^MIDI DEVICE %d+$') then
            error('Control output must be MIDI')
          end
          local spec,err=setup_route_spec(row.OUTPUT);
          if not spec then
            error(err)
          end
          control.output=spec
        end
        local allowed={MA3_OBJECT={['']=true,SEQ=true,macro=true,plugin=true,group=true,world=true},
          MA3_KEY={['']=true,flash=true,['go+']=true,['go-']=true,kill=true,learn=true,on=true,off=true,temp=true,toggle=true,top=true,['goto']=true,load=true}}
        for _,key in ipairs({'PYRO','PYRO_TYPE','MA3_OBJECT','MA3_NUMBER','MA3_KEY'}) do
          if row.changed[key] then
            if key=='PYRO' and row[key]~='0' and row[key]~='1' then
              error('Invalid Pyro value')
            end
            if key=='MA3_NUMBER' and row[key]~='' then
              control_integer(row[key],1,2147483647,'MA3 item number')
            end
            if allowed[key] and not allowed[key][row[key]] then
              error('Invalid '..key)
            end
            if key=='PYRO_TYPE' and (#row[key]>480 or row[key]:find('[%z\r\n]')) then
              error('Invalid Type label')
            end
            control.metadata[key]=row[key]
          end
        end
        return {track=row.track,control=control}
      end
      )
      if not ok then
        return nil,tostring(item)
      end
      plan[#plan+1]=item
    end
  end
  return plan
end

function control_setup_add_type(row,value)
  value=trim(value)
  if value=='' or value=='+' or #value>480 or value:find('[%z\r\n]') then
    setup_message=T('s_control_type_invalid');
    return false
  end
  local found=false;
  for _,name in ipairs(CONTROL_SETUP.types) do
    if name==value then
      found=true
    end
  end
  if not found then
    CONTROL_SETUP.types[#CONTROL_SETUP.types+1]=value;
    CONTROL_SETUP.types_dirty=true
  end
  control_setup_set(row,'PYRO_TYPE',value);
  return true
end

function control_setup_write(entry)
  local track,control=entry.track,entry.control
  for _,value in ipairs(control.values or {}) do
    if not reaper.TrackFX_SetParam(track,value.fx,value.param,value.value) then
      error('Could not write '..value.key)
    end
    local ch,note,reason=control_mapper_values(track)
    local actual=value.key=='CHANNEL' and ch or note
    if actual~=value.value then
      error('Control parameter readback failed')
    end
  end
  if control.output then
    -- Control edits MIDI output only; preserve hardware audio sends and Master settings.
    local old=reaper.GetMediaTrackInfo_Value(track,'I_MIDIHWOUT')
    local channel=old>=0 and (math.floor(old)&31) or 0
    local value=control.output.kind=='midi' and ((control.output.device<<5)|channel) or -1
    if not reaper.SetMediaTrackInfo_Value(track,'I_MIDIHWOUT',value) or reaper.GetMediaTrackInfo_Value(track,'I_MIDIHWOUT')~=value then
      error('MIDI output readback failed')
    end
  end
  for key,value in pairs(control.metadata or {}) do
    local ok=reaper.GetSetMediaTrackInfo_String(track,'P_EXT:SHOWENGINE_'..key,value,true)
    local good,actual=reaper.GetSetMediaTrackInfo_String(track,'P_EXT:SHOWENGINE_'..key,'',false)
    if not ok or not good or actual~=value then
      error('Control metadata write failed: '..key)
    end
  end
  if control.replace_fx then
    control_setup_replace_fx(track,control.replace_fx)
  end
  if control.fix then
    local mapper=control.fix.mapper
    reaper.TrackFX_SetOffline(track,mapper.fx,false);
    reaper.TrackFX_SetEnabled(track,mapper.fx,true)
    for _,key in ipairs({'channel','note'}) do
      if control.fix[key]~=nil and not reaper.TrackFX_SetParam(track,mapper.fx,mapper[key],control.fix[key]) then
        error('FX repair failed')
      end
    end
    local _,_,reason=control_mapper_values(track);
    if reason then
      error(T(reason))
    end
  end
end

function control_midi_options(current,allow_empty)
  return setup_route_options(current,'MIDI',allow_empty)
end

function control_setup_range(kind)
  local entries=control_copy_tracks();
  local patch=CONTROL_SETUP.patch
  local first=kind=='global' and (CONTROL_SETUP.global.FROM or '') or (patch['4_1'] or '')
  local last=kind=='global' and (CONTROL_SETUP.global.TO or '') or (patch['4_2'] or '')
  if #entries==0 then
    error(T('s_no_control'))
  end
  local a=first=='' and 1 or control_integer(first,1,#entries,'From')
  local b=last=='' and #entries or control_integer(last,1,#entries,'To')
  if b<a then
    error('Range: From > To')
  end
  return entries,a,b
end

-- FUTURE CONTROL_BATCH: add Pyro and MA3 number start/step here, through this same validated transaction.
function control_setup_batch(kind,key)
  local ok,err=pcall(function()
    local entries,first,last=control_setup_range(kind);
    local changes={}
    if kind=='patch' then
      for i,name in ipairs({'CHANNEL','NOTE','MA3_NUMBER'}) do
        local start=CONTROL_SETUP.patch[i..'_1'] or '';
        local step=CONTROL_SETUP.patch[i..'_2'] or ''
        if start=='' and step~='' then
          error(name..': start value is empty')
        end
        if start~='' then
          local maximum=name=='CHANNEL' and 16 or name=='NOTE' and 127 or 2147483647
          local minimum=name=='MA3_NUMBER' and 1 or 0
          local value=control_integer(start,minimum,maximum,name)
          local increment=step=='' and 0 or control_integer(step,-maximum,maximum,name..' step')
          for index=first,last do
            local next_value=value+(index-first)*increment
            control_integer(next_value,minimum,maximum,name)
            changes[#changes+1]={entry=entries[index],key=name,value=tostring(next_value)}
          end
        end
      end
    else
      for _,field in ipairs({'OUTPUT','MA3_OBJECT','MA3_KEY','PYRO_TYPE'}) do
        local value=CONTROL_SETUP.global[field] or ''
        if value~='' then
          for index=first,last do
            changes[#changes+1]={entry=entries[index],key=field,value=value}
          end
        end
      end
    end
    if #changes==0 then
      error('No patch values entered')
    end
    -- Stage the whole batch, validate once, then use the same transactional Apply.
    local saved={}
    for guid,row in pairs(CONTROL_SETUP.draft) do
      local copy={};
      for k,v in pairs(row) do
        copy[k]=v
      end;
      copy.changed={};
      for k,v in pairs(row.changed) do
        copy.changed[k]=v
      end;
      saved[guid]=copy
    end
    CONTROL_SETUP.draft={}
    for _,change in ipairs(changes) do
      local row=control_setup_row(change.entry);
      control_setup_set(row,change.key,change.value)
      row.changed[change.key]=true -- Explicit batch Apply also updates a value changed outside SE since opening Setup.
    end
    local plan,err=control_setup_plan();
    if not plan then
      CONTROL_SETUP.draft=saved;
      error(err)
    end
    local success;
    success,err=setup_apply_routes(plan)
    CONTROL_SETUP.draft=saved
    if not success then
      error(err)
    end
    local changed={}
    for _,change in ipairs(changes) do
      changed[change.entry.guid]=true
    end
    -- Refresh clean rows; leave unrelated pending per-row edits intact.
    for guid in pairs(changed) do
      local old=saved[guid]
      CONTROL_SETUP.draft[guid]=nil
      if old and next(old.changed) then
        local fresh=control_setup_row({track=old.track,guid=guid})
        for field in pairs(old.changed) do
          control_setup_set(fresh,field,old[field])
        end
      end
    end
    if CONTROL_SETUP.types_dirty then
      set_meta('CONTROL_CUSTOM_TYPES',setlist_pack(CONTROL_SETUP.types));
      CONTROL_SETUP.types_dirty=false
    end
    health_last_scan=-10;
    setup_message=T('settings_applied')
  end
  )
  if not ok then
    setup_message=tostring(err)
  end
end

-- Generated from the supplied base JSFX; no external download or FX-name guess is required.

-- CONTROL FIX

function control_setup_install_mapper()
  for _,api in ipairs({'TrackFX_Delete','TrackFX_AddByName','TrackFX_SetParam','RecursiveCreateDirectory'}) do
    if type(reaper[api])~='function' then
      error('Missing REAPER API: '..api)
    end
  end
  local separator=package.config:sub(1,1)
  local root=reaper.GetResourcePath():gsub('[/\\]',separator):gsub('[/\\]+$','')
  local directory=root..separator..'Effects'..separator..'ShowEngine'
  if not setup_ensure_directory(directory) then
    error('Could not create JSFX directory: '..directory)
  end
  local path=directory..separator..'FixedNoteMapper_withChannel_v1.jsfx'
  CONTROL_SETUP.mapper_path=path
  local f=io.open(path,'rb');
  local previous=f and f:read('*a');
  if f then
    f:close()
  end
  if previous~=SE_FIXED_MAPPER_SOURCE then
    local err;
    f,err=io.open(path,'wb');
    if not f then
      error('Could not install JSFX: '..tostring(err))
    end
    local written,write_error=f:write(SE_FIXED_MAPPER_SOURCE);
    local closed,close_error=f:close()
    if not written or not closed then
      error('Could not write JSFX: '..tostring(write_error or close_error))
    end
  end
  f=io.open(path,'rb');
  local actual=f and f:read('*a');
  if f then
    f:close()
  end
  if actual~=SE_FIXED_MAPPER_SOURCE then
    error('JSFX installation verification failed')
  end
end

function control_setup_replace_fx(track,values)
  for fx=reaper.TrackFX_GetCount(track)-1,0,-1 do
    if not reaper.TrackFX_Delete(track,fx) then
      error('Could not remove Control FX')
    end
  end
  local fx=reaper.TrackFX_AddByName(track,'JS: '..SE_FIXED_MAPPER_FILE,false,-1)
  if not fx or fx<0 then
    local _,name=reaper.GetTrackName(track)
    error(tostring(name)..': Could not insert ShowEngine note/channel JSFX ('..tostring(CONTROL_SETUP.mapper_path or SE_FIXED_MAPPER_FILE)..')')
  end
  reaper.TrackFX_SetOffline(track,fx,false);
  reaper.TrackFX_SetEnabled(track,fx,true)
  if not reaper.TrackFX_SetParam(track,fx,0,values.note) or not reaper.TrackFX_SetParam(track,fx,1,values.channel) then
    error('Could not configure ShowEngine JSFX')
  end
  local ch,note,reason=control_mapper_values(track)
  if reason or ch~=values.channel or note~=values.note or reaper.TrackFX_GetCount(track)~=1 then
    error('ShowEngine JSFX verification failed')
  end
end

function control_setup_fix(guid)
  for _,row in pairs(CONTROL_SETUP.draft) do
    if next(row.changed) then
      setup_message=T('s_control_apply_before_fix');
      return
    end
  end
  local plan={}
  local function integer(value,maximum)
    value=tonumber(value)
    return value and value==value and math.max(0,math.min(maximum,math.floor(value+.5))) or 0
  end
  for _,entry in ipairs(control_copy_tracks()) do
    if not guid or entry.guid==guid then
      local ch,note,reason,mapper=control_mapper_values(entry.track)
      if reason=='hc_fx_scan_limit' then
        setup_message=entry.name..': '..T(reason);
        return
      end
      if reason or not control_setup_parameter_editable(entry.track,'CHANNEL') or not control_setup_parameter_editable(entry.track,'NOTE') then
        if mapper then
          for _,key in ipairs({'channel','note'}) do
            if mapper[key]~=nil then
              local raw,minimum,maximum=reaper.TrackFX_GetParam(entry.track,mapper.fx,mapper[key])
              if minimum==0 and maximum==(key=='channel' and 16 or 127) then
                if key=='channel' and ch==nil then
                  ch=raw
                elseif key=='note' and note==nil then
                  note=raw
                end
              end
            end
          end
        end
        -- User-authorized repair: replace the entire normal track FX chain only on faulty Control tracks.
        plan[#plan+1]={track=entry.track,control={values={},metadata={},replace_fx={channel=integer(ch,16),note=integer(note,127)}}}
      end
    end
  end
  if #plan==0 then
    setup_message=T('status_ok');
    return
  end
  local installed,install_error=pcall(control_setup_install_mapper)
  if not installed then
    setup_message=tostring(install_error);
    return
  end
  local ok,err=setup_apply_routes(plan)
  setup_message=ok and (T('settings_applied')..' ('..#plan..')') or err
  if ok then
    CONTROL_SETUP.draft={};
    health_last_scan=-10
  end
end

-- OPERATIONS

function reset_setup_draft()
  control_setup_seed()
  setup_inputs={};
  setup_input_errors={};
  setup_validation_attempted=false;
  SETUP_RUNTIME.master_changes={};
  setup_message=""
  setup_draft={};
  for k,v in pairs(DEFAULT_CONFIG) do
    setup_draft[k]=CONFIG[k] or v
  end
  for _,key in ipairs({"LIVE_MUTES"}) do
    if setup_draft[key]=="" then
      local values={};
      for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do
        local tr=find_track_by_role(row.key);
        values[row.key]=tr and get_mute(tr) or 1
      end
      if values.SONG==0 and values.LIVE==0 then
        values.LIVE=1
      end
      local entries={};
      for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do
        entries[#entries+1]=row.key.."="..values[row.key]
      end
      setup_draft[key]=table.concat(entries,",")
    end
  end
  if setup_draft.CLEAN_PINS_SET~="1" then
    setup_draft.CLEAN_PINS_SET="1"
  end
  setup_seed_route_draft()
end


-- Shared local Setup operations. No audio driver changes and no track renaming.


function setup_seed_route_draft()
  SETUP_RUNTIME.route_initial={}
  for _,role in ipairs(DATA.TRACK_ROLE_ROWS) do
    local track=setup_route_track(role,setup_draft)
    if track and reaper.GetNumAudioOutputs and reaper.GetNumMIDIOutputs then
      local count=reaper.GetTrackNumSends(track,1)
      local midi=reaper.GetMediaTrackInfo_Value(track,'I_MIDIHWOUT')
      local route
      if count==1 then
        local dst=math.floor(reaper.GetTrackSendInfo_Value(track,1,0,'I_DSTCHAN'))
        local src=reaper.GetTrackSendInfo_Value(track,1,0,'I_SRCCHAN')
        local muted=reaper.GetTrackSendInfo_Value(track,1,0,'B_MUTE')
        if dst<1024 and src==0 and muted==0 then
          route='OUT '..(dst+1)..'/'..(dst+2)
        end
      elseif count==0 then
        if midi>=0 then
          route='MIDI DEVICE '..(((math.floor(midi)>>5)&31)+1)
        elseif reaper.GetMediaTrackInfo_Value(track,'B_MAINSEND')==1 then
          route='MASTER 1/2'
        else
          route='None'
        end
      end
      if route then
        setup_draft[role.route]=route=='MASTER 1/2' and 'None' or route
      end
    end
    local type_key='ROUTE_TYPE_'..role.key
    if setup_draft[role.route]=='MASTER 1/2' then
      setup_draft[role.route]='None'
    end
    if (setup_draft[role.route] or ''):match('^MIDI DEVICE') then
      setup_draft[type_key]='MIDI'
    elseif (setup_draft[role.route] or ''):match('^OUT ') then
      setup_draft[type_key]='Audio'
    end
    SETUP_RUNTIME.route_initial[role.key]=setup_draft[role.route]
  end
end

-- One enable-mask read per refresh, shared by all rows and Health.

function setup_midi_output_enabled(device)
  local now=reaper.time_precise()
  if not SETUP_MIDI_ENABLE_CACHE.until_time or now>=SETUP_MIDI_ENABLE_CACHE.until_time then
    SETUP_MIDI_ENABLE_CACHE={until_time=now+1}
    -- The getter returns one bitmap. Read it once, not once per device/row.
    SETUP_MIDI_ENABLE_CACHE.collect=true
    setup_midi_output_enabled_uncached(0)
    SETUP_MIDI_ENABLE_CACHE.collect=nil
  end
  local bits=SETUP_MIDI_ENABLE_CACHE.bits
  return device>=0 and device<=31 and bits~=nil and (bits&(1<<device))~=0 or false
end
function setup_midi_enable_bit(mask,device)
  local bits=mask and math.tointeger(mask)
  if SETUP_MIDI_ENABLE_CACHE.collect then
    SETUP_MIDI_ENABLE_CACHE.bits=bits
  end
  return bits~=nil and (bits&(1<<device))~=0 or false
end
-- Device presence is not the same as Enable output.
function setup_midi_output_enabled_uncached(device)
  if device<0 or device>31 then
    return false
  end
  if type(reaper.SNM_GetLongConfigVar)=='function' then
    local called,ok,high,low=pcall(reaper.SNM_GetLongConfigVar,'midiouts')
    if called and ok==true and type(low)=='number' then
      return setup_midi_enable_bit(math.floor(low),device)
    end
  end
  if type(reaper.get_config_var_string)=='function' then
    local called,ok,value=pcall(reaper.get_config_var_string,'midiouts')
    local mask=called and ok==true and type(value)=='string' and tonumber(value)
    local bits=mask and math.tointeger(mask)
    if bits then
      return setup_midi_enable_bit(bits,device)
    end
  end
  -- Read-only fallback for installations without SWS. Never edit REAPER device preferences.
  if type(reaper.get_ini_file)=='function' then
    local f=io.open(reaper.get_ini_file(),'r')
    if f then
      local in_section=false;
      local mask
      for line in f:lines() do
        local section=line:match('^%s*%[([^%]]+)%]')
        if section then
          in_section=section:lower()=='reaper'
        elseif in_section then
          local value=line:match('^midiouts%s*=%s*([+-]?%d+)');
          if value then
            mask=tonumber(value);
            break
          end
        end
      end
      f:close()
      local bits=mask and math.tointeger(mask)
      if bits then
        return setup_midi_enable_bit(bits,device)
      end
    end
  end
  return false
end

function setup_midi_output_catalog()
  local now=reaper.time_precise()
  local cache=SETUP_MIDI_ENABLE_CACHE
  if cache.catalog and now<(cache.catalog_until or 0) then
    return cache.catalog
  end
  local result={}
  if type(reaper.GetNumMIDIOutputs)=='function' and type(reaper.GetMIDIOutputName)=='function' then
    -- Refreshing the bitmap may replace the cache, so attach the catalogue afterwards.
    setup_midi_output_enabled(0)
    for device=0,math.min(32,reaper.GetNumMIDIOutputs())-1 do
      local present,name=reaper.GetMIDIOutputName(device,'')
      if present and setup_midi_output_enabled(device) then
        result[#result+1]={key='MIDI DEVICE '..(device+1),caption='MIDI '..(device+1)..' · '..name}
      end
    end
  end
  SETUP_MIDI_ENABLE_CACHE.catalog=result;
  SETUP_MIDI_ENABLE_CACHE.catalog_until=now+1
  return result
end
function setup_route_options(current,kind,allow_empty)
  local options,captions={},{}
  if allow_empty then
    options[#options+1]='';
    captions[#captions+1]=T('s_keep')
  end
  options[#options+1]='None';
  captions[#captions+1]=T('ex_off')
  if kind~='MIDI' and type(reaper.GetNumAudioOutputs)=='function' then
    for channel=0,reaper.GetNumAudioOutputs()-2,2 do
      local key='OUT '..(channel+1)..'/'..(channel+2)
      local a=type(reaper.GetOutputChannelName)=='function' and reaper.GetOutputChannelName(channel) or ''
      local b=type(reaper.GetOutputChannelName)=='function' and reaper.GetOutputChannelName(channel+1) or ''
      options[#options+1]=key
      captions[#captions+1]=key..((a~='' and b~='') and (' · '..a..' / '..b) or '')
    end
  end
  if kind~='Audio' then
    for _,device in ipairs(setup_midi_output_catalog()) do
      options[#options+1]=device.key;
      captions[#captions+1]=device.caption
    end
  end
  return options,captions
end

function control_setup_parameter_editable(track,key)
  local ch,note,reason,mapper=control_mapper_values(track)
  if not mapper or (reason and reason~='hc_fx_channel_missing' and reason~='hc_fx_note_missing' and reason~='hc_midi_setup') then
    return false
  end
  local param=mapper[key=='CHANNEL' and 'channel' or 'note']
  if param==nil then
    return false
  end
  local raw=reaper.TrackFX_GetParam(track,mapper.fx,param)
  return raw==(key=='CHANNEL' and ch or note)
end

function control_setup_output_editable(track)
  local _,_,_,mapper=control_mapper_values(track)
  return mapper~=nil
end

function setup_route_spec(route)
  if route=="MASTER 1/2" then
    return {kind="master"}
  end
  if route=="None" then
    return {kind="none"}
  end
  local first,last=route:match("^OUT (%d+)/(%d+)$")
  if first then
    first,last=tonumber(first),tonumber(last)
    if first<1 or last~=first+1 or not reaper.GetNumAudioOutputs or last>reaper.GetNumAudioOutputs() then
      return nil,T("s_output_unavailable")..": "..route
    end
    return {kind="audio",channel=first-1}
  end
  local number=tonumber(route:match("^MIDI DEVICE (%d+)$"))
  if number and number>=1 and number<=32 and reaper.GetMIDIOutputName then
    local present=reaper.GetMIDIOutputName(number-1,"")
    if present and setup_midi_output_enabled(number-1) then
      return {kind="midi",device=number-1}
    end
  end
  return nil,T("s_output_unavailable")..": "..route
end

function setup_route_track(role,data)
  local matches={}
  for i=0,reaper.CountTracks(0)-1 do
    local track=reaper.GetTrack(0,i)
    local _,name=reaper.GetSetMediaTrackInfo_String(track,"P_NAME","",false)
    if name==data[role.name] then
      matches[#matches+1]=track
    end
  end
  if #matches>1 then
    return nil,T("s_duplicate_role")..": "..data[role.name]
  end
  return matches[1]
end

function setup_control_shared_routes(data)
  for _,role in ipairs(DATA.TRACK_ROLE_ROWS) do
    if role.key=='MIDI_CTRL' and data[role.enable]=='1' and data['ROUTE_TYPE_MIDI_CTRL']=='MIDI' then
      local root,err=setup_route_track(role,data)
      if err then
        return nil,err
      end
      if not root then
        return {}
      end
      local spec;
      spec,err=setup_route_spec(data[role.route])
      if not spec then
        return nil,err
      end
      if spec.kind~='midi' and spec.kind~='none' then
        return {}
      end
      local result={}
      for _,entry in ipairs(control_copy_tracks(root)) do
        local old=reaper.GetMediaTrackInfo_Value(entry.track,'I_MIDIHWOUT')
        local channel=old>=0 and (math.floor(old)&31) or 0
        local wanted=spec.kind=='midi' and ((spec.device<<5)|channel) or -1
        if old~=wanted then
          result[#result+1]={track=entry.track,control={values={},metadata={},output=spec},shared_control_output=true}
        end
      end
      return result,nil,spec,root
    end
  end
  return {}
end
function setup_route_plan(data)
  local plan={}
  for _,role in ipairs(DATA.TRACK_ROLE_ROWS) do
    local master=SETUP_RUNTIME.master_changes[role.key]
    if master~=nil then
      data['MASTER_SEND_'..role.key]=master and '1' or '0'
    end
    -- Name is solely a lookup. Changing it must never route or rename a track.
    local initial=SETUP_RUNTIME.route_initial[role.key]
    local changed
    if initial~=nil then
      changed=data[role.route]~=initial
    else
      changed=data[role.route]~=CONFIG[role.route]
    end
    if (changed or master~=nil) and data[role.enable]=="1" then
      local track,err=setup_route_track(role,data)
      if err then
        return nil,err
      end
      local spec
      if changed then
        spec,err=setup_route_spec(data[role.route]);
        if not spec then
          return nil,err
        end
      end
      if track and master==nil then
        data['MASTER_SEND_'..role.key]=reaper.GetMediaTrackInfo_Value(track,'B_MAINSEND')==1 and '1' or '0'
      end
      if track then
        plan[#plan+1]={track=track,spec=spec,master=master}
      end
    end
  end
  return plan
end

function setup_auto_master_off(track)
  for _,role in ipairs(DATA.TRACK_ROLE_ROWS) do
    if CONFIG['MASTER_SEND_'..role.key]=='1' and find_track_by_role(role.key)==track then
      return
    end
  end
  reaper.SetMediaTrackInfo_Value(track,'B_MAINSEND',0)
end

function setup_write_route(track,spec,master)
  if spec then
    -- Hardware outputs are replaced only for an explicitly edited role route.
    -- Track-to-track sends, their envelopes and channel layout are preserved.
    for index=reaper.GetTrackNumSends(track,1)-1,0,-1 do
      if not reaper.RemoveTrackSend(track,1,index) then
        error(T("s_route_write_error"))
      end
    end
    local midi=reaper.GetMediaTrackInfo_Value(track,"I_MIDIHWOUT")
    local channel=midi>=0 and (math.floor(midi)&31) or 0
    local midi_out=spec.kind=="midi" and ((spec.device<<5)|channel) or -1
    if not reaper.SetMediaTrackInfo_Value(track,"I_MIDIHWOUT",midi_out) or reaper.GetMediaTrackInfo_Value(track,"I_MIDIHWOUT")~=midi_out then
      error(T("s_route_write_error"))
    end
    if spec.kind=="audio" then
      local index=reaper.CreateTrackSend(track,nil)
      if not index or index<0 then
        error(T("s_route_write_error"))
      end
      if not reaper.SetTrackSendInfo_Value(track,1,index,"I_SRCCHAN",0)
      or not reaper.SetTrackSendInfo_Value(track,1,index,"I_DSTCHAN",spec.channel)
      or not reaper.SetTrackSendInfo_Value(track,1,index,'B_MUTE',0)
      or not reaper.SetTrackSendInfo_Value(track,1,index,'D_VOL',1) then
        error(T('s_route_write_error'))
      end
      if reaper.GetTrackSendInfo_Value(track,1,index,'I_SRCCHAN')~=0 or reaper.GetTrackSendInfo_Value(track,1,index,'I_DSTCHAN')~=spec.channel then
        error(T('s_route_write_error'))
      end
    end
    -- Choosing a hardware output never changes the independent Master/parent send.
  end
  if master~=nil then
    if not reaper.SetMediaTrackInfo_Value(track,"B_MAINSEND",master and 1 or 0) or reaper.GetMediaTrackInfo_Value(track,"B_MAINSEND")~=(master and 1 or 0) then
      error(T("s_route_write_error"))
    end
  end
end

function setup_apply_routes(plan)
  if #plan==0 then
    return true
  end
  local snapshots={}
  for _,entry in ipairs(plan) do
    local ok,chunk=reaper.GetTrackStateChunk(entry.track,'',false)
    if not ok or type(chunk)~='string' then
      return false,T('s_route_write_error')
    end
    snapshots[#snapshots+1]={track=entry.track,chunk=chunk}
  end
  reaper.Undo_BeginBlock2(0);
  reaper.PreventUIRefresh(1)
  local ok,err=xpcall(function()
    for _,entry in ipairs(plan) do
      if entry.control then
        control_setup_write(entry)
      else
        setup_write_route(entry.track,entry.spec,entry.master)
      end
    end
  end
  ,debug.traceback)
  if not ok then
    -- Restore exact preflight snapshots, never undo an unrelated earlier action.
    local restored=true
    for _,snapshot in ipairs(snapshots) do
      local called,result=pcall(reaper.SetTrackStateChunk,snapshot.track,snapshot.chunk,false)
      if not called or not result then
        restored=false
      end
    end
    if not restored then
      err=err..'\n'..T('s_route_restore_error')
    end
  end
  reaper.PreventUIRefresh(-1);
  reaper.Undo_EndBlock2(0,"ShowEngine - Setup outputs / master",-1)
  if not ok then
    reaper.UpdateArrange();
    return false,err
  end
  reaper.UpdateArrange();
  return true
end

function setup_export_color(index,native)
  local palette=DATA.PALETTES[CONFIG.EXPORT_PALETTE_PACK or "Horpi"] or DATA.PALETTES.Horpi
  local rgb=palette[((index or 1)-1)%#palette+1]
  return reaper.ColorToNative(rgb[1],rgb[2],rgb[3])|0x1000000
end

function setup_growth_x(previous,current,direction)
  local delta=current.w-previous.w
  local x=previous.x
  if direction=="LEFT" then x=x-delta
  elseif direction=="CENTER" then x=x-delta/2 end
  if current.work_x and current.work_w then
    x=math.max(current.work_x,math.min(x,current.work_x+math.max(0,current.work_w-current.w)))
  end
  return x
end

function setup_capture_main_window()
  local x,y=reaper.ImGui_GetWindowPos(ctx);
  local w,h=reaper.ImGui_GetWindowSize(ctx)
  local info={x=x,y=y,w=w,h=h}
  -- A ReaImGui platform viewport belongs to this window, not to the monitor.
  if reaper.my_getViewport then
    local left,top,right,bottom=x,y,x+w,y+h
    if reaper.ImGui_PointConvertNative then
      left,top=reaper.ImGui_PointConvertNative(ctx,left,top,true)
      right,bottom=reaper.ImGui_PointConvertNative(ctx,right,bottom,true)
    end
    left,top,right,bottom=reaper.my_getViewport(0,0,0,0,math.floor(left),math.floor(top),math.ceil(right),math.ceil(bottom),true)
    if reaper.ImGui_PointConvertNative then
      left,top=reaper.ImGui_PointConvertNative(ctx,left,top,false)
      right,bottom=reaper.ImGui_PointConvertNative(ctx,right,bottom,false)
    end
    if right>left and bottom>top then
      info.work_x,info.work_y=left,top;
      info.work_w,info.work_h=right-left,bottom-top
    end
  end
  local previous=SETUP_RUNTIME.window
  if previous and previous.w>100 and not SETUP_RUNTIME.restore
      and not (live_enabled and cfg_bool("LIVE_FULLSCREEN")) and math.abs(w-previous.w)>1 then
    SETUP_RUNTIME.growth_pos={x=setup_growth_x(previous,info,CONFIG.UI_OPEN_DIRECTION),y=y}
  end
  if not setup_open and not live_enabled and main_tab~="EXPORT" and h>200 then
    SETUP_RUNTIME.main_height=h
  end
  SETUP_RUNTIME.window=info
end

function setup_live_window_flags()
  if live_enabled and cfg_bool("LIVE_FULLSCREEN") and SETUP_RUNTIME.restore then
    SETUP_RUNTIME.growth_pos=nil
    local area=SETUP_RUNTIME.restore
    if area.work_w and area.work_w>0 and area.work_h>0 then
      reaper.ImGui_SetNextWindowPos(ctx,area.work_x,area.work_y,reaper.ImGui_Cond_Always())
      reaper.ImGui_SetNextWindowSize(ctx,area.work_w,area.work_h,reaper.ImGui_Cond_Always())
      return reaper.ImGui_WindowFlags_NoTitleBar()|reaper.ImGui_WindowFlags_NoResize()|reaper.ImGui_WindowFlags_NoMove()
    end
  elseif SETUP_RUNTIME.restore_pending and SETUP_RUNTIME.restore then
    SETUP_RUNTIME.growth_pos=nil
    SETUP_RUNTIME.window=nil
    local area=SETUP_RUNTIME.restore
    reaper.ImGui_SetNextWindowPos(ctx,area.x,area.y,reaper.ImGui_Cond_Always())
    reaper.ImGui_SetNextWindowSize(ctx,area.w,area.h,reaper.ImGui_Cond_Always())
    SETUP_RUNTIME.restore_pending=false;
    SETUP_RUNTIME.restore=nil
    return reaper.ImGui_WindowFlags_NoTitleBar()
  end
  local requested_pos=SETUP_RUNTIME.growth_pos
  if SETUP_RUNTIME.growth_pos then
    local pos=SETUP_RUNTIME.growth_pos
    reaper.ImGui_SetNextWindowPos(ctx,pos.x,pos.y,reaper.ImGui_Cond_Always())
    SETUP_RUNTIME.growth_pos=nil
  end
  if main_tab=="EXPORT" and not setup_open and not live_enabled then
    local viewport=reaper.ImGui_GetMainViewport(ctx)
    local _,screen_h=reaper.ImGui_Viewport_GetWorkSize(viewport)
    local wx,wy=reaper.ImGui_Viewport_GetWorkPos(viewport)
    local area=SETUP_RUNTIME.window
    screen_h=area and area.work_h or screen_h
    wy=area and area.work_y or wy or 0
    wx=area and area.work_x or wx or 0
    local height=math.max(300,math.min(SETUP_RUNTIME.main_height or 934,screen_h-32))
    local pos=requested_pos or area or {x=wx,y=wy}
    local y=math.max(wy,math.min(pos.y,wy+math.max(0,screen_h-height)))
    if not area or math.abs(y-pos.y)>0.5 then
      reaper.ImGui_SetNextWindowPos(ctx,pos.x,y,reaper.ImGui_Cond_Always())
    end
    reaper.ImGui_SetNextWindowSize(ctx,ROW_W_TOTAL+16,height,reaper.ImGui_Cond_Always())
    return reaper.ImGui_WindowFlags_NoTitleBar()
  end
  return FLAGS
end

-- Native REAPER actions use a bounded, project/session-scoped request queue.
-- Shortcuts are assigned by REAPER itself; never edit reaper-kb.ini.
function setup_marker_action_source(id)
  return '-- ShowEngine marker action v1\nlocal section="HORPI_SHOWENGINE_ACTIONS"\n'..
  'local owner=reaper.GetExtState(section,"OWNER")\n'..
  'local heartbeat=tonumber(reaper.GetExtState(section,"HEARTBEAT")) or -100\n'..
  'if owner=="" or reaper.time_precise()-heartbeat>3 then reaper.MB("Start ShowEngine first.","ShowEngine",0);return end\n'..
  'local project=tostring(reaper.EnumProjects(-1,""))\n'..
  'local queue=reaper.GetExtState(section,"QUEUE")\n'..
  'if #queue>16000 then return end\n'..
  'reaper.SetExtState(section,"QUEUE",queue..'..string.format('%q',tostring(id)..'\t')..
  '..project.."\\t"..owner.."\\n",false)\n'
end

function setup_directory_exists(path)
  if type(reaper.EnumerateSubdirectories)~='function' then
    return false
  end
  local parent,name=path:match('^(.*)[/\\]([^/\\]+)$')
  if not parent then
    return false
  end
  for index=0,4095 do
    local child=reaper.EnumerateSubdirectories(parent,index)
    if type(child)~='string' then
      return false
    end
    if child:lower()==name:lower() then
      return true
    end
  end
  return false
end
function setup_ensure_directory(path)
  if setup_directory_exists(path) then
    return true
  end
  local result=reaper.RecursiveCreateDirectory(path,0)
  return type(result)=='number' and result>0 or setup_directory_exists(path)
end

function setup_register_marker_actions()
  SETUP_RUNTIME.action_error=nil;
  SETUP_RUNTIME.action_ids={}
  local registered={}
  for _,api in ipairs({'AddRemoveReaScript','RecursiveCreateDirectory','EnumProjects'}) do
    if type(reaper[api])~='function' then
      SETUP_RUNTIME.action_error=T('s_action_write_error')..': '..api;
      return
    end
  end
  local separator=package.config:sub(1,1)
  local resource=reaper.GetResourcePath():gsub('[/\\]',separator):gsub('[/\\]+$','')
  local directory=resource
  for _,part in ipairs({'Scripts','ShowEngine','Actions'}) do
    directory=directory..separator..part
    local created=setup_ensure_directory(directory)
    if not created then
      SETUP_RUNTIME.action_error=T('s_action_write_error')..'\nCreate directory: '..directory;
      return
    end
  end
  local names={[0]="Selected type"}
  for _,group in ipairs(DATA.MARKER_GROUPS) do
    names[group.id]=group.key
  end
  for id=0,#DATA.MARKER_GROUPS do
    local path=directory..separator..'ShowEngine - Add marker '..names[id]..'.lua'
    local source=setup_marker_action_source(id)
    local f=io.open(path,'rb');
    local previous=f and f:read('*a');
    if f then
      f:close()
    end
    if previous~=source then
      local write_error;
      f,write_error=io.open(path,'wb')
      if not f then
        SETUP_RUNTIME.action_error=T('s_action_write_error')..'\nWrite: '..path..'\n'..tostring(write_error);
        return
      end
      local written,err=f:write(source);
      local closed,close_error=f:close()
      if not written or not closed then
        SETUP_RUNTIME.action_error=T('s_action_write_error')..'\nWrite/close: '..path..'\n'..tostring(err or close_error);
        return
      end
    end
    local command=reaper.AddRemoveReaScript(true,0,path,id==#DATA.MARKER_GROUPS)
    if not command or command==0 then
      SETUP_RUNTIME.action_error=T('s_action_write_error')..'\nRegister action: '..path;
      return
    end
    registered[id]=command
  end
  SETUP_RUNTIME.action_ids=registered
  SETUP_RUNTIME.action_owner=tostring({})
  reaper.SetExtState('HORPI_SHOWENGINE_ACTIONS','QUEUE','',false)
  reaper.SetExtState('HORPI_SHOWENGINE_ACTIONS','OWNER',SETUP_RUNTIME.action_owner,false)
  reaper.SetExtState('HORPI_SHOWENGINE_ACTIONS','HEARTBEAT',tostring(reaper.time_precise()),false)
end

function setup_clear_marker_actions()
  if SETUP_RUNTIME.action_owner and reaper.GetExtState('HORPI_SHOWENGINE_ACTIONS','OWNER')==SETUP_RUNTIME.action_owner then
    reaper.SetExtState('HORPI_SHOWENGINE_ACTIONS','OWNER','',false)
    reaper.SetExtState('HORPI_SHOWENGINE_ACTIONS','QUEUE','',false)
  end
end

function setup_poll_marker_actions()
  local owner=SETUP_RUNTIME.action_owner
  if not owner or reaper.GetExtState('HORPI_SHOWENGINE_ACTIONS','OWNER')~=owner then
    return
  end
  reaper.SetExtState('HORPI_SHOWENGINE_ACTIONS','HEARTBEAT',tostring(reaper.time_precise()),false)
  local queue=reaper.GetExtState('HORPI_SHOWENGINE_ACTIONS','QUEUE')
  if queue=='' then
    return
  end
  reaper.SetExtState('HORPI_SHOWENGINE_ACTIONS','QUEUE','',false)
  local project=tostring(reaper.EnumProjects(-1,''))
  for id,guid,session in queue:gmatch('(%d+)\t([^\t\n]+)\t([^\t\n]+)\n') do
    if guid==project and session==owner then
      if setup_open or new_song_open or edit_song_open or setlist_edit_mode then
        marker_page_message=T('busy_edit')
      else
        local group=get_marker_group_by_id(tonumber(id)==0 and active_marker_group_id or tonumber(id))
        if cfg_bool('MARKER_SETUP_ENABLE_'..group.key) then
          safe_call(function()
            add_cue_marker(group.id)
          end
          ,'Marker shortcut')
        end
      end
    end
  end
end

function setup_edit_pending_shortcut()
  local id=SETUP_RUNTIME.shortcut_pending
  if id==nil then
    return
  end
  SETUP_RUNTIME.shortcut_pending=nil
  if not SETUP_RUNTIME.action_ids[id] then
    setup_register_marker_actions()
  end
  local command=SETUP_RUNTIME.action_ids[id]
  if not command or not reaper.DoActionShortcutDialog or not reaper.SectionFromUniqueID then
    reaper.MB(SETUP_RUNTIME.action_error or T('s_action_write_error'),'ShowEngine',0);
    return
  end
  local section=reaper.SectionFromUniqueID(0)
  local count=reaper.CountActionShortcuts(section,command)
  -- Open only after ending the ImGui frame; edit the existing key instead of accumulating bindings.
  reaper.DoActionShortcutDialog(reaper.GetMainHwnd(),section,command,count>0 and 0 or -1)
end

function CONFIG_CORE.copy_config_to_draft()
  control_setup_seed()
  setup_inputs={};
  setup_input_errors={};
  setup_validation_attempted=false;
  SETUP_RUNTIME.master_changes={}
  setup_draft=setup_draft or {};
  for k,v in pairs(DEFAULT_CONFIG) do
    setup_draft[k]=CONFIG[k] or v
  end
  setup_seed_route_draft()
end
function CONFIG_CORE.copy_draft_to_config()
  if not setup_draft then
    CONFIG_CORE.copy_config_to_draft()
  end
  for k,v in pairs(DEFAULT_CONFIG) do
    CONFIG[k]=setup_draft[k] or v
  end
end
function CONFIG_CORE.apply(close_after)
  if not setup_validate_inputs() then
    return false
  end
  decode_mutes(sd_str("LIVE_MUTES"));
  decode_mutes(sd_str("CUSTOM_MUTES"));
  decode_mutes(sd_str("CUSTOM_MUTES_2"))
  local plan,err=setup_route_plan(setup_draft)
  if not plan then
    setup_message=err;
    return false
  end
  local controls;
  controls,err=control_setup_plan()
  if not controls then
    setup_message=err;
    return false
  end
  local shared,spec,root
  shared,err,spec,root=setup_control_shared_routes(setup_draft)
  if not shared then
    setup_message=err;
    return false
  end
  if spec and root then
    -- The Track roles common output wins over a concurrent per-row Output edit.
    local members={};
    for _,entry in ipairs(control_copy_tracks(root)) do
      members[entry.track]=true
    end
    for _,entry in ipairs(controls) do
      if members[entry.track] and entry.control.output then
        entry.control.output=spec
      end
    end
  end
  for _,entry in ipairs(controls) do
    plan[#plan+1]=entry
  end
  for _,entry in ipairs(shared) do
    plan[#plan+1]=entry
  end
  local ok;
  ok,err=setup_apply_routes(plan)
  if not ok then
    setup_message=err;
    return false
  end
  CONFIG_CORE.copy_draft_to_config();
  save_config_full();
  SETUP_RUNTIME.master_changes={};
  CONTROL_SETUP.draft={};
  health_last_scan=-10
  if CONTROL_SETUP.types_dirty then
    set_meta('CONTROL_CUSTOM_TYPES',setlist_pack(CONTROL_SETUP.types));
    CONTROL_SETUP.types_dirty=false
  end
  for _,role in ipairs(DATA.TRACK_ROLE_ROWS) do
    SETUP_RUNTIME.route_initial[role.key]=setup_draft[role.route]
  end
  setup_message=T(close_after and "settings_saved" or "settings_applied")
  if close_after then
    setup_open=false
  end
end
function CONFIG_CORE.cancel()
  CONFIG_CORE.copy_config_to_draft();
  setup_open=false
end

function apply_basic_track_routes()
  for _,r in ipairs(DATA.TRACK_ROLE_ROWS) do
    if cfg_bool(r.enable) then
      local tr=find_track_by_role(r.key)
      if tr and (r.key=="TC_MIDI" or r.key=="TC_SMPTE" or r.key=="MIDI_CTRL" or r.key=="VISUAL") then
        setup_auto_master_off(tr)
      end
    end
  end
end

function check_region_end_behavior()
  if (reaper.GetPlayState() & 1)==0 then
    transport_song=nil;
    transport_last_pos=nil;
    return
  end
  local pos=reaper.GetPlayPosition();
  local current=song_at_position(pos)
  if transport_song and transport_last_pos then
    local first,last=get_song_region_by_index(transport_song)
    if last and transport_last_pos<last and pos>=last and pos-transport_last_pos<1 then
      local behavior=CONFIG[live_enabled and "LIVE_REGION_END_BEHAVIOR" or "REGION_END_BEHAVIOR"]
      local target=last
      if behavior=="BACK_TO_START" then
        target=first
      elseif behavior=="NEXT_SONG" then
        local root=song_root(transport_song);
        local order=get_active_logical_order()
        for i,id in ipairs(order) do
          if id==root then
            if order[i+1] then
              target=get_song_region_by_index(get_active_version(order[i+1])) or last
            end
            break
          end
        end
      end
      -- REAPER's Stop may restore the old edit cursor. Set the requested final position afterwards.
      reaper.OnStopButton();
      reaper.SetEditCurPos(target,true,false)
      transport_song=nil;
      transport_last_pos=nil;
      return
    end
  end
  if current then
    transport_song=current
  end
  transport_last_pos=pos
end

ensure_runtime_project_setup = function()
  if not cfg_bool("AUTO_RUNTIME_SAFETY") then
    return
  end
  load_config_full();
  apply_timebase_safety();
  apply_basic_track_routes()
  if cfg_bool("SHOW_CONTROL_MASTER_OFF") then
    local tr_root=find_track_by_role("SHOW_ROOT")
    if tr_root then
      set_track_master_off_and_children(tr_root)
    end
    for _,role in ipairs({"MIDI_CTRL","TC_MIDI","TC_SMPTE","VISUAL"}) do
      local tr=find_track_by_role(role)
      if tr then
        setup_auto_master_off(tr)
      end
    end
  end
end

-- FORM VALIDATION

function setup_dimensions()
  local total=BASE_ROW_W*(setup_category=="PREFERENCES" and 2 or 1)
  local sidebar=97
  return sidebar,total-sidebar-SPACING
end

function setup_window_width()
  local sidebar,content=setup_dimensions();
  return sidebar+content+SPACING
end

function setup_duration_display(minutes)
  local seconds=math.floor(math.max(0,tonumber(minutes) or 0)*60+0.5)
  return string.format("%02d:%02d:%02d",math.floor(seconds/3600),math.floor(seconds/60)%60,seconds%60)
end

function setup_duration_parse(value)
  local h,m,s=tostring(value):match("^(%d+):(%d%d):(%d%d)$")
  if not h or tonumber(m)>=60 or tonumber(s)>=60 then
    return nil
  end
  return tostring((tonumber(h)*3600+tonumber(m)*60+tonumber(s))/60)
end

function setup_value_parse(value,kind)
  if kind=="duration" then
    return setup_duration_parse(value)
  end
  if kind=="bpm" then
    local whole,fraction=tostring(value):match("^(%d+)%.(%d+)$")
    whole=whole or tostring(value):match("^(%d+)$")
    if not whole or #whole>4 or (fraction and #fraction>3) or tonumber(value)<=0 then
      return nil
    end
    return value
  end
  local stored=tostring(value):gsub("^(%d%d:%d%d:%d%d)%.(%d%d)$","%1:%2")
  if parse_tc_label(stored,sd_str("DEFAULT_FPS")) then
    return stored
  end
end



function setup_validate_inputs()
  setup_validation_attempted=true;
  local valid=true
  for _,row in ipairs({{"FIRST_START_MIN","duration"},{"SONG_GAP_MIN","duration"},{"SONG_LEN_MIN","duration"},{"DEFAULT_BPM","bpm"},{"FIRST_TIMECODE","tc"},{"TIMECODE_STEP","tc"}}) do
    local value=setup_inputs[row[1]]
    if value~=nil then
      local parsed=setup_value_parse(value,row[2]);
      setup_input_errors[row[1]]=parsed==nil
      if not parsed then
        valid=false
      elseif row[2]~="duration" or setup_duration_display(sd_str(row[1]))~=value then
        setup_draft[row[1]]=parsed
      end
    end
  end
  if not valid then
    setup_message=T("s_invalid_input")
  end
  return valid
end

function health_updates_open_all()
  local opened={}
  for _,row in ipairs(health_rows) do
    if row.category=="UPDATES" and row.update and row.url and not opened[row.url] then
      health_open_update(row.url);
      opened[row.url]=true
    end
  end
end

-- Setup uses the existing table, input, combo, color picker and button widgets.
-- Future controls are drawn in place, disabled; they never write live settings.
function setup_select_category(key)
  for _,category in ipairs(DATA.SETUP_CATEGORIES) do
    if category.key==key then
      setup_last_pages[setup_category]=setup_page
      setup_category=key;
      setup_page=setup_last_pages[key] or category.pages[1][1]
      return
    end
  end
end

function setup_select_page(key)
  for _,category in ipairs(DATA.SETUP_CATEGORIES) do
    if category.key==setup_category then
      for _,page in ipairs(category.pages) do
        if page[1]==key then
          setup_page=key;
          setup_last_pages[setup_category]=key;
          return
        end
      end
    end
  end
end



-- The same On/Off button as Export, with its state supplied by the caller.

-- =============================================================================
-- [11] SETLIST, EXPORT AND SONG EDITING FUNCTIONS
-- =============================================================================

-- SETLISTS

function clear_reorder()
  reorder_sel={};
  reorder_order={};
  last_reorder_click_idx=nil;
  last_reorder_click_time=0
end
function clear_delete()
  delete_sel={};
  delete_order={}
end

function toggle_pick(map,order,idx)
  if map[idx] then
    map[idx]=nil;
    local new={}
    for _,v in ipairs(order) do
      if v~=idx then
        new[#new+1]=v
      end
    end;
    return new
  else
    map[idx]=true;
    order[#order+1]=idx;
    return order
  end
end

function preview_setlist_order()
  local picked,result={},{}
  for _,id in ipairs(reorder_order) do
    if not picked[id] then
      result[#result+1]=id;
      picked[id]=true
    end
  end
  for _,id in ipairs(get_logical_song_order()) do
    if not picked[id] then
      result[#result+1]=id
    end
  end
  return result
end

function apply_reorder()
  save_logical_song_order(preview_setlist_order())
end

function delete_selected_songs()
  local selected={};
  local remove={}
  for _,song in ipairs(get_song_regions_sorted()) do
    if delete_sel[song_root(song.id)] then
      selected[#selected+1]=song;
      remove[song_root(song.id)]=true
    end
  end
  if #selected==0 then
    return
  end
  for _,song in ipairs(selected) do
    for _,other in ipairs(get_song_regions_sorted()) do
      if other.id~=song.id and other.pos<song.rgnend and other.rgnend>song.pos then
        error("Overlapping regions cannot be deleted")
      end
    end
  end
  table.sort(selected,function(a,b)
    return a.pos>b.pos
  end
  )
  for i=1,#selected-1 do
    if selected[i+1].rgnend>selected[i].pos then
      error("Overlapping regions cannot be deleted together")
    end
  end
  local order={};
  for _,id in ipairs(get_logical_song_order()) do
    if not remove[id] then
      order[#order+1]=id
    end
  end
  local ts,te=reaper.GetSet_LoopTimeRange(false,false,0,0,false)
  local ls,le=reaper.GetSet_LoopTimeRange(false,true,0,0,false)
  local ok,err=xpcall(function()
    with_song_undo("ShowEngine - Delete Song(s), close exact duration",function()
      for _,song in ipairs(selected) do
        reaper.DeleteProjectMarker(0,song.id,true)
        reaper.GetSet_LoopTimeRange(true,false,song.pos,song.rgnend,false)
        reaper.Main_OnCommand(40201,0)
      end
      save_logical_song_order(order);
      sync_all_song_metadata()
    end
    )
  end
  ,debug.traceback)
  reaper.GetSet_LoopTimeRange(true,false,ts,te,false);
  reaper.GetSet_LoopTimeRange(true,true,ls,le,false)
  if not ok then
    error(err,0)
  end
end

-- Length-prefixed strings: names/newlines/delimiters round-trip without executable deserialization.
function setlist_pack(values)
  local out={};
  for _,value in ipairs(values) do
    value=tostring(value);
    out[#out+1]=#value..":"..value
  end
  return table.concat(out)
end

function setlist_unpack(text)
  local values,pos={},1
  while pos<=#text do
    local a,b,length=text:find("(%d+):",pos)
    length=tonumber(length)
    if a~=pos or not length or length>10000000 or b+length>#text then
      error(T("manager_corrupt"))
    end
    values[#values+1]=text:sub(b+1,b+length);
    pos=b+length+1
  end
  return values
end

function manager_encode(records)
  local out={"SE_SETLISTS_1"}
  for _,r in ipairs(records) do
    local songs={}
    for _,id in ipairs(r.order) do
      songs[#songs+1]=id..","..(r.passive[id] and "1" or "0")..","..(r.versions[id] or id)
    end
    out[#out+1]=setlist_pack({r.id,r.name,(r.info or ""),r.venue,r.date,(r.version or ""),(r.band or ""),setlist_pack(songs)})
  end
  return setlist_pack(out)
end

function manager_decode(value)
  if value=="" then
    return {}
  end
  local fields=setlist_unpack(value);
  if fields[1]~="SE_SETLISTS_1" then
    error(T("manager_corrupt"))
  end
  local records,seen={},{}
  for i=2,#fields do
    local f=setlist_unpack(fields[i]);
    local id=tonumber(f[1])
    if #f~=8 or not id or id<1 or id%1~=0 or seen[id] then
      error(T("manager_corrupt"))
    end
    seen[id]=true
    local r={id=id,name=f[2],info=f[3],venue=f[4],date=f[5],version=f[6],band=f[7],order={},passive={},versions={}}
    local used={}
    for _,song in ipairs(setlist_unpack(f[8])) do
      local n,p,v=song:match("^(%d+),([01]),(%d+)$");
      n,v=tonumber(n),tonumber(v)
      if not n or n<1 or not v or v<1 or used[n] then
        error(T("manager_corrupt"))
      end
      used[n]=true;
      r.order[#r.order+1]=n;
      r.passive[n]=p=="1";
      r.versions[n]=v
    end
    records[#records+1]=r
  end
  return records
end

function manager_info_length(value)
  local ok,length=pcall(utf8.len,value or "")
  return ok and length or #(value or "")
end

function manager_date_parts(value)
  value=trim(value or "");
  if value=="" then
    return "","",""
  end
  local y,m,d=value:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
  if y then
    return y,m,d
  end
  y,m=value:match("^(%d%d%d%d)%-(%d%d)$");
  if y then
    return y,m,""
  end
  y,d=value:match("^(%d%d%d%d)%-%-(%d%d)$");
  if y then
    return y,"",d
  end
  y=value:match("^(%d%d%d%d)$");
  if y then
    return y,"",""
  end
  m,d=value:match("^%-%-(%d%d)%-(%d%d)$");
  if not m then
    m,d=value:match("^(%d%d)%-(%d%d)$")
  end
  if m then
    return "",m,d
  end
  m=value:match("^%-%-(%d%d)$");
  if m then
    return "",m,""
  end
  d=value:match("^%-%-%-(%d%d)$");
  if d then
    return "","",d
  end
  return nil
end

function manager_date_build(y,m,d)
  y,m,d=trim(y or ""),trim(m or ""),trim(d or "")
  local function pad(value,length)
    if value:match("^%d+$") and #value<=length then
      return string.format("%0"..length.."d",tonumber(value))
    end;
    return value
  end
  y,m,d=pad(y,4),pad(m,2),pad(d,2)
  if y~="" then
    return y..((m~="" or d~="") and ("-"..m) or "")..(d~="" and ("-"..d) or "")
  end
  if m~="" then
    return "--"..m..(d~="" and ("-"..d) or "")
  end
  return d~="" and ("---"..d) or ""
end

function manager_validate_date(value)
  local y,m,d=manager_date_parts(value);
  if not y then
    return nil
  end
  local year,month,day=tonumber(y),tonumber(m),tonumber(d)
  if (year and (year<1 or year>9999)) or (month and (month<1 or month>12)) or (day and (day<1 or day>31)) then
    return nil
  end
  if month and day then
    local leap=not year or (year%4==0 and (year%100~=0 or year%400==0))
    local days={31,leap and 29 or 28,31,30,31,30,31,31,30,31,30,31}
    if day>days[month] then
      return nil
    end
  end
  return manager_date_build(y,m,d)
end

function manager_date_matches(value,query)
  if trim(query or "")=="" then
    return true
  end
  local y,m,d=manager_date_parts(query);
  local vy,vm,vd=manager_date_parts(value)
  if not y or not vy then
    return false
  end
  return (y=="" or y==vy) and (m=="" or m==vm) and (d=="" or d==vd)
end

function manager_delete_action()
  if not manager_can_change() then
    error(T("manager_busy"))
  end
  if manager.error then
    error(T("manager_corrupt"))
  end
  if not manager.delete_mode then
    manager.delete_mode=true;
    manager.delete_sel={};
    manager.message="";
    return
  end
  local records={};
  local deleted_loaded=false
  for _,r in ipairs(manager.records) do
    if not manager.delete_sel[r.id] then
      records[#records+1]=r
    elseif r.id==manager.loaded then
      deleted_loaded=true
    end
  end
  local encoded=manager_encode(records)
  with_song_undo("ShowEngine - Delete Saved Setlists",function()
    set_meta("SETLIST_LIBRARY",encoded)
    if get_meta("SETLIST_LIBRARY","")~=encoded then
      error(T("settings_write_error"))
    end
    if deleted_loaded then
      set_meta("SETLIST_LOADED","")
    end
  end
  )
  manager.records=records;
  manager.library=encoded
  if deleted_loaded then
    manager.loaded=nil
  end
  if not manager_record(manager.selected) then
    manager.selected=nil
  end
  manager.delete_mode=false;
  manager.delete_sel={};
  manager.message=T("manager_deleted");
  health_last_scan=-10
end

function manager_record(id)
  for _,r in ipairs(manager.records) do
    if r.id==id then
      return r
    end
  end
end

function manager_select(id)
  manager.selected=manager_record(id) and id or nil
  manager.message="";
  health_last_scan=-10
end

function manager_reload()
  manager.library=get_meta("SETLIST_LIBRARY","")
  local ok,result=pcall(manager_decode,manager.library)
  manager.records=ok and result or {};
  manager.error=not ok
  manager.loaded=tonumber(get_meta("SETLIST_LOADED",""))
  if not manager_record(manager.loaded) then
    manager.loaded=nil
  end
  manager.selected=manager.loaded;
  manager.filter="";
  manager.filters={name="",venue="",date=""};
  manager.import_preview=nil;
  manager.delete_mode=false;
  manager.delete_sel={}
  manager_edit_loaded();
  manager.message=ok and "" or T("manager_corrupt")
end

function manager_can_change()
  return not live_enabled and not setlist_edit_mode and not new_song_open and not edit_song_open and reaper.GetPlayState()==0
end

function manager_validate_record(record)
  for _,id in ipairs(record.order) do
    local version=record.versions[id]
    if not version or not get_song_region_by_index(id) or song_root(id)~=id or not get_song_region_by_index(version) or song_root(version)~=id then
      return false
    end
  end
  return true
end

function manager_current_matches(record)
  if not record or not manager_validate_record(record) then
    return false
  end
  local order=get_logical_song_order();
  local passive=get_passive_song_set()
  if #order~=#record.order or CONFIG.SHOW_VENUE~=record.venue or CONFIG.SHOW_DATE~=record.date then
    return false
  end
  for i,id in ipairs(order) do
    if record.order[i]~=id or (passive[id]==true)~=(record.passive[id]==true) or get_active_version(id)~=record.versions[id] then
      return false
    end
  end
  return true
end

-- FUTURE SETLIST_COPY: Copy actual must reuse this save transaction, preserving loaded vs selected semantics.
function manager_save(update,target_id)
  if not manager_can_change() then
    error(T("manager_busy"))
  end
  if manager.error then
    error(T("manager_corrupt"))
  end
  manager.validation_attempted=true
  if not manager_validate_draft() then
    manager.message="";
    return false
  end
  local date=manager_validate_date(manager.draft.date or "")
  local original=manager_record(manager.loaded)
  if manager_info_length(manager.draft.info or "")>120 and (not original or manager.draft.info~=original.info) then
    manager.errors.info=true;
    return false
  end
  local current=update and manager_record(target_id or manager.loaded) or nil
  if update and not current then
    return false
  end
  local records=copy_table(manager.records);
  local id=current and current.id or 0
  if not current then
    for _,r in ipairs(records) do
      id=math.max(id,r.id)
    end;
    id=id+1
  end
  local record={id=id,name=trim(manager.draft.name),info=manager.draft.info or "",venue=manager.draft.venue,
    date=date,version=current and current.version or "",band=manager.draft.band or CONFIG.SHOW_BAND_NAME or "",
    order=get_logical_song_order(),passive=get_passive_song_set(),versions={}}
  for _,song in ipairs(record.order) do
    record.versions[song]=get_active_version(song)
  end
  if not manager_validate_record(record) then
    error(T("manager_stale"))
  end
  if current then
    for i,r in ipairs(records) do
      if r.id==id then
        records[i]=record;
        break
      end
    end
  else
    records[#records+1]=record
  end
  local encoded=manager_encode(records)
  with_song_undo("ShowEngine - Save Setlist",function()
    set_meta("SETLIST_LIBRARY",encoded)
    if get_meta("SETLIST_LIBRARY","")~=encoded then
      error(T("settings_write_error"))
    end
    for key,value in pairs({SHOW_BAND_NAME=record.band,SHOW_VENUE=record.venue,SHOW_DATE=record.date}) do
      cfg_set(key,value);
      CONFIG[key]=value
    end
    set_meta("SETLIST_CURRENT_NAME",record.name);
    set_meta("SETLIST_CURRENT_INFO",record.info)
    set_meta("SETLIST_LOADED",id)
  end
  )
  manager.library=encoded;
  manager.records=records;
  manager.loaded=id;
  manager.selected=id
  manager_edit_loaded();
  manager.message=T("manager_saved");
  health_last_scan=-10
  return true
end

function manager_load(target_id)
  if not manager_can_change() then
    error(T("manager_busy"))
  end
  local r=manager_record(target_id or manager.selected);
  if not r then
    return false
  end
  if not manager_validate_record(r) then
    error(T("manager_stale"))
  end
  local used={};
  for _,id in ipairs(r.order) do
    used[id]=true
  end
  local order,passive=copy_table(r.order),copy_table(r.passive)
  for _,id in ipairs(get_physical_song_indices()) do
    if not used[id] then
      order[#order+1]=id;
      passive[id]=true
    end
  end
  with_song_undo("ShowEngine - Load Setlist",function()
    save_logical_song_order(order);
    save_passive_song_set(passive)
    for _,id in ipairs(order) do
      set_active_version(id,r.versions[id] or id)
    end
    for key,value in pairs({SHOW_BAND_NAME=manager_record_band(r),SHOW_VENUE=r.venue,SHOW_DATE=r.date}) do
      cfg_set(key,value);
      CONFIG[key]=value
    end
    set_meta("SETLIST_CURRENT_NAME",r.name);
    set_meta("SETLIST_CURRENT_INFO",r.info or "")
    set_meta("SETLIST_LOADED",r.id)
  end
  )
  manager.loaded=r.id;
  manager.selected=r.id;
  manager_edit_loaded();
  manager.message=T("manager_loaded_msg");
  health_last_scan=-10
  return true
end

function manager_edit_loaded()
  manager.form_revision=(manager.form_revision or 0)+1
  local r=manager_record(manager.loaded)
  local name=r and r.name or get_meta("SETLIST_CURRENT_NAME","")
  manager.name_auto=not r and trim(name)==""
  manager.draft={band=r and manager_record_band(r) or CONFIG.SHOW_BAND_NAME,name=manager.name_auto and manager_default_name(CONFIG.SHOW_VENUE,CONFIG.SHOW_DATE) or name,info=r and r.info or get_meta("SETLIST_CURRENT_INFO",""),venue=CONFIG.SHOW_VENUE,date=CONFIG.SHOW_DATE}
  manager.auto_meta={band=CONFIG.SHOW_BAND_NAME,venue=CONFIG.SHOW_VENUE,date=CONFIG.SHOW_DATE}
  manager.calendar=nil;
  manager.validation_attempted=false;
  manager.errors={}
end

function manager_default_name(venue,date,band)
  local values={}
  for _,v in ipairs({band or CONFIG.SHOW_BAND_NAME or "",venue or "",date or ""}) do
    if trim(v)~="" then
      values[#values+1]=trim(v)
    end
  end
  return table.concat(values," / ")
end

function manager_validate_draft()
  local draft=manager.draft;
  local errors={}
  errors.name=trim(draft.name or "")==""
  errors.band=draft.band~=nil and trim(draft.band)==""
  errors.venue=trim(draft.venue or "")==""
  errors.date=trim(draft.date or "")=="" or manager_validate_date(draft.date)==nil
  local original=manager_record(manager.loaded)
  errors.info=manager_info_length(draft.info or "")>120 and (not original or draft.info~=original.info)
  manager.errors=errors
  return not (errors.name or errors.band or errors.venue or errors.date or errors.info)
end

function manager_search_text(value)
  local text=tostring(value or "")
  for _,pair in ipairs({{"Á","a"},{"á","a"},{"É","e"},{"é","e"},{"Í","i"},{"í","i"},{"Ó","o"},{"ó","o"},{"Ö","o"},{"ö","o"},{"Ő","o"},{"ő","o"},{"Ú","u"},{"ú","u"},{"Ü","u"},{"ü","u"},{"Ű","u"},{"ű","u"},{"Ä","a"},{"ä","a"},{"À","a"},{"à","a"},{"Â","a"},{"â","a"},{"È","e"},{"è","e"},{"Ê","e"},{"ê","e"},{"Ô","o"},{"ô","o"},{"ß","ss"}}) do
    text=text:gsub(pair[1],pair[2])
  end
  return text:gsub("[A-Z]",function(c)
    return string.char(c:byte()+32)
  end
  ):gsub("%s",""):gsub("\194\160","")
end

function manager_record_band(record)
  if record.band and record.band~="" then
    return record.band
  end
  -- Only infer legacy generated titles; preserve unrelated custom titles.
  local band,venue,date=record.name:match("^(.-) / (.-) / (.-)$")
  if band and venue==record.venue and date==record.date then
    return band
  end
  return CONFIG.SHOW_BAND_NAME or ""
end

function manager_button_name(record)
  local band=manager_record_band(record)
  if record.name==manager_default_name(record.venue,record.date,band) then
    return band
  end
  return record.name
end

function manager_filtered_records()
  local result={};
  local f=manager.filters or {name=manager.filter or "",venue="",date=""}
  for _,r in ipairs(manager.records) do
    local matches=true
    for _,key in ipairs({"name","venue","date"}) do
      local query=manager_search_text(f[key] or "")
      if key=="date" then
        if not manager_date_matches(r.date,f.date) then
          matches=false
        end
      elseif query~="" then
        local haystack=key=="name" and manager_button_name(r) or (r[key] or "")
        if not manager_search_text(haystack):find(query,1,true) then
          matches=false
        end
      end
    end
    if matches then
      result[#result+1]=r
    end
  end
  return result
end

-- A portable setlist contains names/version identities, never media or executable code.
function manager_transfer_payload(record)
  if not manager_validate_record(record) then
    error(T("manager_stale"))
  end
  local identities={}
  for _,root in ipairs(record.order) do
    local version=record.versions[root]
    identities[#identities+1]=setlist_pack({root,version,strip_song_prefix(get_meta(meta_key(root,"NAME"),select(3,get_song_region_by_index(root)) or "")),song_get_version_num(version),get_meta(meta_key(version,"VERSION_NAME"),"")})
  end
  return setlist_pack({"SE_TRANSFER_1",manager_encode({record}),setlist_pack(identities)})
end

function manager_transfer_preview(payload)
  if #payload>10000000 then
    error(T("manager_corrupt"))
  end
  local fields=setlist_unpack(payload)
  if #fields~=3 or fields[1]~="SE_TRANSFER_1" then
    error(T("manager_corrupt"))
  end
  local records=manager_decode(fields[2]);
  if #records~=1 then
    error(T("manager_corrupt"))
  end
  local source=records[1];
  local rows=setlist_unpack(fields[3])
  if #rows~=#source.order then
    error(T("manager_corrupt"))
  end
  local target=copy_table(source);
  target.order={};
  target.passive={};
  target.versions={}
  local preview={record=target,rows={},missing=false};
  local used={}
  for i,row in ipairs(rows) do
    local identity=setlist_unpack(row)
    if #identity~=5 then
      error(T("manager_corrupt"))
    end
    local oldroot,oldversion=tonumber(identity[1]),tonumber(identity[2])
    if oldroot~=source.order[i] or oldversion~=source.versions[oldroot] or not tonumber(identity[4]) then
      error(T("manager_corrupt"))
    end
    local roots={}
    for _,root in ipairs(get_physical_song_indices()) do
      if strip_song_prefix(get_meta(meta_key(root,"NAME"),select(3,get_song_region_by_index(root)) or ""))==identity[3] then
        roots[#roots+1]=root
      end
    end
    local found,versions=nil,{}
    if #roots==1 and not used[roots[1]] then
      for _,v in ipairs(get_versions_of_song(roots[1])) do
        if tostring(song_get_version_num(v))==identity[4] and get_meta(meta_key(v,"VERSION_NAME"),"")==identity[5] then
          versions[#versions+1]=v
        end
      end
      if #versions==1 then
        found=roots[1]
      end
    end
    preview.rows[#preview.rows+1]={label=identity[3].." / v"..identity[4].." "..identity[5],ok=found~=nil}
    if found then
      used[found]=true;
      target.order[#target.order+1]=found;
      target.passive[found]=source.passive[oldroot];
      target.versions[found]=versions[1]
    else
      preview.missing=true
    end
  end
  return preview
end

function manager_import_commit()
  if not manager_can_change() or manager.error then
    error(T("manager_busy"))
  end
  local preview=manager.import_preview;
  if not preview then
    return false
  end
  -- Rebuild mapping immediately before writing; project may have changed since preview.
  local payload=preview.payload;
  preview=manager_transfer_preview(payload);
  preview.payload=payload;
  manager.import_preview=preview
  if preview.missing then
    return false
  end
  local records=copy_table(manager.records);
  local record=preview.record;
  local id=0
  for _,r in ipairs(records) do
    id=math.max(id,r.id)
  end;
  record.id=id+1;
  records[#records+1]=record
  local encoded=manager_encode(records)
  with_song_undo("ShowEngine - Import SE Setlist",function()
    set_meta("SETLIST_LIBRARY",encoded)
    if get_meta("SETLIST_LIBRARY","")~=encoded then
      error(T("settings_write_error"))
    end
  end
  )
  manager.records=records;
  manager.library=encoded;
  manager.selected=record.id;
  manager.import_preview=nil
  manager.message=T("manager_saved");
  health_last_scan=-10;
  return true
end

function manager_import_file()
  local path=browse_file(T('manager_import_title'),'INPUT_SE','sesetlist');
  if not path then
    return false
  end
  local file,err=io.open(path,'rb');
  if not file then
    error(err or T('settings_write_error'))
  end
  local payload=file:read(10000001);
  file:close();
  local preview=manager_transfer_preview(payload or '')
  preview.payload=payload;
  manager.import_preview=preview;
  return true
end

function manager_export_file()
  local record=manager_record(manager.selected);
  if not record then
    return false
  end
  local folder=path_default('OUTPUT_SE');
  local filename=record.name:gsub('[<>:"/\\|?*%c]','_')..'.sesetlist'
  local path=path_browse(0,T('manager_se_export'),folder..'/'..filename,'sesetlist');
  if not path then
    return false
  end
  if not path:lower():match('%.sesetlist$') then
    path=path..'.sesetlist'
  end
  -- Also protect older browser implementations which do not ask before replacing a file.
  if reaper.file_exists(path) and reaper.ShowMessageBox(T('manager_overwrite')..'\n'..path,T('manager_se_export'),4)~=6 then
    return false
  end
  local file,err=io.open(path,'wb');
  if not file then
    error(err or T('settings_write_error'))
  end
  local ok,e=file:write(manager_transfer_payload(record));
  local closed,ce=file:close();
  if not ok or not closed then
    error(e or ce or T('settings_write_error'))
  end
  manager.message=T('manager_se_export')..': '..path;
  return true
end

function manager_draft_changed()
  local r=manager_record(manager.loaded)
  if not r then
    return trim(manager.draft.name or "")~=""
  end
  if manager.draft.name~=r.name or (manager.draft.info or "")~=(r.info or "") or manager.draft.venue~=r.venue or manager.draft.date~=r.date then
    return true
  end
  local revision=reaper.GetProjectStateChangeCount and reaper.GetProjectStateChangeCount(0)
  local cache=manager.dirty_cache
  if type(revision)~="number" or not cache or cache.record~=r or cache.revision~=revision or cache.venue~=CONFIG.SHOW_VENUE or cache.date~=CONFIG.SHOW_DATE then
    cache={record=r,revision=revision,venue=CONFIG.SHOW_VENUE,date=CONFIG.SHOW_DATE,dirty=not manager_current_matches(r)}
    manager.dirty_cache=cache
  end
  return cache.dirty
end

function begin_setlist_edit()
  local order=get_logical_song_order();
  local passive=get_passive_song_set()
  setlist_draft={order=order,passive=passive,versions=copy_table(active_version)}
  setlist_draft.original=copy_table(setlist_draft)
  setlist_edit_mode=true;
  setlist_sub_mode="";
  clear_reorder();
  clear_delete()
end

function cancel_setlist_edit()
  setlist_draft=nil;
  setlist_edit_mode=false;
  setlist_sub_mode="";
  clear_reorder();
  clear_delete()
end

function setlist_changes()
  if not setlist_draft then
    return {}
  end
  local out={};
  local d=setlist_draft
  if #reorder_order>0 then
    out[#out+1]="reorder"
  end
  local function differs(a,b)
    for k,v in pairs(a) do
      if (v or false)~=(b[k] or false) then
        return true
      end
    end;
    for k,v in pairs(b) do
      if (v or false)~=(a[k] or false) then
        return true
      end
    end
  end
  if differs(d.passive,d.original.passive) then
    out[#out+1]="active"
  end
  for _,id in ipairs(d.order) do
    if (d.versions[id] or id)~=(d.original.versions[id] or id) then
      out[#out+1]="version";
      break
    end
  end
  if #delete_order>0 then
    out[#out+1]="delete"
  end
  return out
end

function save_setlist_edit()
  if not setlist_draft then
    return
  end
  if reaper.GetPlayState()~=0 then
    error(T("stop_before_edit"))
  end
  apply_reorder();
  local d=setlist_draft
  -- Deletion is executed once at Save, never while previewing.
  if #delete_order>0 then
    delete_selected_songs()
  end
  setlist_draft=nil
  save_logical_song_order(d.order);
  save_passive_song_set(d.passive)
  for id,version in pairs(d.versions) do
    if get_song_region_by_index(id) then
      set_active_version(id,version)
    end
  end
  cancel_setlist_edit()
end

-- EXPORT

function logo_project_dir()
  local _,file=reaper.EnumProjects(-1,"")
  return type(file)=="string" and file:match("^(.*)[/\\][^/\\]+$") or nil
end

function logo_file_path(path)
  if path:match("^%a:[/\\]") or path:match("^[/\\]") then
    return path
  end
  local dir=logo_project_dir();
  return dir and dir.."/"..path or path
end

function logo_reset()
  if export_logo.image then
    reaper.ImGui_Detach(ctx,export_logo.image)
  end
  export_logo={path="",image=nil,width=0,height=0,error=""}
end

function logo_load(path)
  if path==export_logo.path then
    return export_logo.image~=nil
  end
  logo_reset();
  export_logo.path=path
  if path=="" then
    return false
  end
  local full=logo_file_path(path)
  if not reaper.file_exists(full) then
    export_logo.error=T("logo_missing");
    return false
  end
  local ok,img=pcall(reaper.ImGui_CreateImage,full)
  if not ok or not img then
    export_logo.error=T("logo_invalid");
    return false
  end
  local size_ok,w,h=pcall(reaper.ImGui_Image_GetSize,img)
  if not size_ok or w<=0 or h<=0 then
    export_logo.error=T("logo_invalid");
    return false
  end
  reaper.ImGui_Attach(ctx,img);
  export_logo.image=img;
  export_logo.width=w;
  export_logo.height=h
  return true
end

function logo_import()
  local directory=logo_project_dir();
  if not directory then
    error(T("logo_save_project"))
  end
  local path=browse_file(T("logo_import"),"INPUT_LOGO")
  if not path then
    return false
  end
  local extension=path:lower():match("%.([a-z]+)$")
  if extension~="png" and extension~="jpg" and extension~="jpeg" then
    error(T("logo_invalid"))
  end
  local file=io.open(path,"rb");
  if not file then
    error(T("logo_invalid"))
  end
  local bytes=file:read(10*1024*1024+1);
  file:close()
  if not bytes or #bytes>10*1024*1024 then
    error(T("logo_invalid"))
  end
  -- Validate before copying or changing the saved logo reference.
  local loaded,img=pcall(reaper.ImGui_CreateImageFromMem,bytes)
  if not loaded or not img then
    error(T("logo_invalid"))
  end
  local size_ok,w,h=pcall(reaper.ImGui_Image_GetSize,img)
  if not size_ok or w<=0 or h<=0 then
    error(T("logo_invalid"))
  end
  local folder=directory.."/ShowEngine Assets";
  reaper.RecursiveCreateDirectory(folder,0)
  local name="logo_"..os.date("%Y%m%d_%H%M%S");
  local relative="ShowEngine Assets/"..name.."."..extension;
  local n=1
  while reaper.file_exists(directory.."/"..relative) do
    n=n+1;
    relative="ShowEngine Assets/"..name.."_"..n.."."..extension
  end
  local output=io.open(directory.."/"..relative,"wb");
  if not output then
    error(T("settings_write_error"))
  end
  local written=output:write(bytes);
  local closed=output:close()
  if not written or not closed then
    error(T("settings_write_error"))
  end
  cfg_set("EXPORT_LOGO_PATH",relative);
  CONFIG.EXPORT_LOGO_PATH=relative
  if setup_draft then
    setup_draft.EXPORT_LOGO_PATH=relative
  end
  logo_reset();
  logo_load(relative);
  health_last_scan=-10
  return true
end

function logo_remove()
  cfg_set("EXPORT_LOGO_PATH","");
  CONFIG.EXPORT_LOGO_PATH=""
  if setup_draft then
    setup_draft.EXPORT_LOGO_PATH=""
  end
  logo_reset();
  health_last_scan=-10
end

-- CSV exports resolve the saved version of every active song without loading it.
-- Export formats share one immutable document model; no renderer reads live selection.


function EXPORT_ENGINE.xml(value)
  return tostring(value or ""):gsub('[%z\1-\8\11\12\14-\31]',''):gsub('&','&amp;'):gsub('<','&lt;'):gsub('>','&gt;'):gsub('"','&quot;'):gsub("'",'&apos;')
end

function EXPORT_ENGINE.read(path)
  local f=io.open(path,"rb");
  if not f then
    return nil
  end;
  local b=f:read("*a");
  f:close();
  return b
end

function EXPORT_ENGINE.clock(seconds)
  local s=math.max(0,math.floor((tonumber(seconds) or 0)+0.5))
  return string.format('%02d:%02d:%02d',s//3600,(s//60)%60,s%60)
end

function EXPORT_ENGINE.folder_key(kind,format)
  if format=="SHOWENGINE" then
    return "OUTPUT_SE"
  end
  if kind=="CONTROL" then
    return ({MA3_TIMECODE="OUTPUT_MA3_TC",MA3_MIDI="OUTPUT_MA3_MIDI",MA3_OSC="OUTPUT_MA3_OSC"})[format]
  end
  return kind=="MARKERS" and "OUTPUT_MARKERS" or "OUTPUT_SETLIST"
end

function EXPORT_ENGINE.folder(kind,format)
  local key=EXPORT_ENGINE.folder_key(kind,format)
  local override=CONFIG["EXPORT_OVERRIDE_"..key] or ""
  local value=override~="" and override or (CONFIG[key] or "")
  if value=="" then
    value="ShowEngine Exports/"..(kind=="MARKERS" and "Markers" or format=="SHOWENGINE" and "Setlists SE" or "Setlists")
  end
  return logo_file_path(value)
end

function EXPORT_ENGINE.color(native)
  if not native or native==0 then
    return "FFFFFF"
  end
  local r,g,b=reaper.ColorFromNative(native);
  return string.format('%02X%02X%02X',r,g,b)
end

function EXPORT_ENGINE.pyro(start,finish,version)
  local names,seen={},{};
  local configured=false
  for _,entry in ipairs(control_copy_tracks()) do
    local _,flag=reaper.GetSetMediaTrackInfo_String(entry.track,"P_EXT:SHOWENGINE_PYRO","",false)
    if flag=="0" or flag=="1" then
      configured=true
    end
    if flag=="1" then
      for i=0,reaper.CountTrackMediaItems(entry.track)-1 do
        local item=reaper.GetTrackMediaItem(entry.track,i)
        local p=reaper.GetMediaItemInfo_Value(item,"D_POSITION");
        local length=reaper.GetMediaItemInfo_Value(item,"D_LENGTH")
        if p<finish and p+length>start then
          local _,kind=reaper.GetSetMediaTrackInfo_String(entry.track,"P_EXT:SHOWENGINE_PYRO_TYPE","",false)
          kind=trim(kind or "");
          if kind=="" then
            kind=entry.name
          end
          if not seen[kind] then
            names[#names+1]=kind;
            seen[kind]=true
          end;
          break
        end
      end
    end
  end
  if #names>0 then
    return table.concat(names," / ")
  end
  if configured then
    return ""
  end
  return get_meta(meta_key(version,"PYRO"),"")
end

-- Separate show-saved document preferences. Legacy 0.7.3 options are deliberately
-- kept intact; new defaults follow the reviewed 0.7.4 specification.
function export_profile(kind)
  local marker=kind=='MARKERS'
  local p={INFO='1',INFO_POS='TOP_CENTER',ORDER='1',NOTE=marker and '0' or '1',PYRO=marker and '1' or '0',
    TC_IN=marker and '1' or '0',TC_OUT=marker and '1' or '0',TIME_IN='0',TIME_OUT='0',DURATION='0',
    COLOR=marker and '1' or '0',COLOR_MODE='ROW',STYLE='BASIC',SONG_SLICE='1',TYPE_SLICE='0'}
  for key,value in pairs(p) do
    p[key]=cfg_get('EXPORT_'..kind..'_'..key,value)
  end
  p.ORDER='1'
  if not marker then
    p.COLOR=p.STYLE=='COLOR' and '1' or '0';
    p.COLOR_MODE='ROW';
    p.TC_OUT='0';
    p.TIME_IN='0';
    p.TIME_OUT='0'
  else
    p.DURATION='0'
  end
  return p
end

function EXPORT_ENGINE.model(kind)
  local opt=export_profile(kind)
  local record=manager_record(export_setlist);
  if not record then
    error(T("manager_empty"))
  end
  local model={title=record.name,record=record,kind=kind,columns={},rows={},info=opt.INFO=="1",info_pos=opt.INFO_POS,
    color=opt.COLOR=="1",color_mode=opt.COLOR_MODE}
  local fields=kind=="MARKERS" and {{"ORDER",T("ex_order")},{"SONG",T("ex_song_label")},{"TYPE",T("ex_marker_type")},{"MARKER",T("ex_marker_label")},{"NOTE",T("ex_note")},{"TC_IN",T("ex_tc_in")},{"TC_OUT",T("ex_tc_out")},{"TIME_IN",T("ex_time_in")},{"TIME_OUT",T("ex_time_out")},{"DURATION",T("ex_duration")},{"PYRO",T("ex_pyro")}}
  or {{"ORDER",T("ex_order")},{"SONG",T("ex_song_label")},{"NOTE",T("ex_note")},{"TC_IN",T("ex_tc_in")},{"TC_OUT",T("ex_tc_out")},{"TIME_IN",T("ex_time_in")},{"TIME_OUT",T("ex_time_out")},{"DURATION",T("ex_duration")},{"PYRO",T("ex_pyro")}}
  for _,f in ipairs(fields) do
    if f[1]=="ORDER" or f[1]=="SONG" or f[1]=="TYPE" or f[1]=="MARKER" or opt[f[1]]=="1" then
      model.columns[#model.columns+1]={key=f[1],label=f[2]}
    end
  end
  if model.color and model.color_mode=="COLUMN" then
    model.columns[#model.columns+1]={key="COLOR",label=T("ex_color")}
  end
  local spacers={}
  for i=1,2 do
    local after=kind=="SETLIST" and (CONFIG["EXPORT_SPACER_"..i.."_AFTER"] or "") or ""
    local problem
    spacers[i],problem=export_separator_positions(after,export_active_song_count(record));
    if not spacers[i] then
      error(export_separator_error(i,problem))
    end
  end
  local entries={};
  local position=0
  for _,root in ipairs(record.order) do
    if not record.passive[root] then
      local version=record.versions[root] or root;
      local start,finish,name=get_song_region_by_index(version)
      if not start or song_root(version)~=root then
        error(T("manager_stale"))
      end
      position=position+1
      local core=read_song_core_values(start,version,name);
      local tc=parse_tc_label(core.tc,core.fps);
      local fps,drop=fps_label_to_chunk_values(core.fps)
      local pyro=EXPORT_ENGINE.pyro(start,finish,version)
      local function values(time,label,group,color,id)
        local relative=time and time-start or 0
        color=setup_export_color(group and group.id or position,color)
        return {ORDER=position,SONG=strip_song_prefix(name or ""),NOTE=song_shared_note(root),TYPE=group and mg_name(group) or T("ex_untyped"),MARKER=label or "",
          TC_IN=(time and (tc and seconds_to_tc(tc+relative,fps,drop) or "") or core.tc or ""):gsub("([:;])(%d+)$", ".%2"),
          TC_OUT=tc and seconds_to_tc(tc+finish-start,fps,drop):gsub("([:;])(%d+)$", ".%2") or "",TIME_IN=EXPORT_ENGINE.clock(relative),TIME_OUT=EXPORT_ENGINE.clock(finish-start),
          DURATION=EXPORT_ENGINE.clock(finish-start),PYRO=pyro,COLOR=EXPORT_ENGINE.color(color),
          _color=EXPORT_ENGINE.color(color),_song=position,_type=group and group.id or 0,_time=time or start,_id=id or version,
          _cue_mode=group and CONFIG['MARKER_CUE_MODE_'..group.key] or '',_time_base=group and CONFIG['MARKER_TIME_BASE_'..group.key] or ''}
      end
      if kind=="SETLIST" then
        local native=0
        local _,nm,nr=reaper.CountProjectMarkers(0)
        for i=0,nm+nr-1 do
          local found,region,_,_,_,id,color=reaper.EnumProjectMarkers3(0,i);
          if found and region and id==version then
            native=color or 0;
            break
          end
        end
        entries[#entries+1]=values(nil,nil,nil,native)
      else
        local _,nm,nr=reaper.CountProjectMarkers(0)
        for i=0,nm+nr-1 do
          local ok,region,time,_,label,id,native=reaper.EnumProjectMarkers3(0,i)
          if ok and not region and id~=version and time>=start and time<finish then
            local _,type_id=reaper.GetProjExtState(0,"HORPI_SHOWENGINE_MARKER_TYPES",tostring(id));
            local group
            for _,candidate in ipairs(DATA.MARKER_GROUPS) do
              if candidate.id==tonumber(type_id) then
                group=candidate;
                break
              end
            end
            if not group or cfg_bool("MARKER_EXPORT_INCLUDE_"..group.key) then
              entries[#entries+1]=values(time,label,group,group and marker_group_color(group) or native,id)
            end
          end
        end
      end
    end
  end
  local bysong=kind=="MARKERS" and opt.SONG_SLICE=="1";
  local bytype=kind=="MARKERS" and opt.TYPE_SLICE=="1"
  table.sort(entries,function(a,b)
    if bysong and a._song~=b._song then
      return a._song<b._song
    end
    if bytype and a._type~=b._type then
      return a._type<b._type
    end
    if a._song~=b._song then
      return a._song<b._song
    end
    if a._time~=b._time then
      return a._time<b._time
    end;
    return a._id<b._id
  end
  )
  local previous
  local function add_spacers(number)
    for i=1,2 do
      if spacers[i][number] then
        model.rows[#model.rows+1]={kind="separator",style=CONFIG["EXPORT_SPACER_"..i.."_STYLE"] or "SPACE"}
      end
    end
  end
  for _,entry in ipairs(entries) do
    if kind=="MARKERS" and previous and previous._song~=entry._song then
      add_spacers(previous._song)
    end
    local group=(bysong and entry.SONG or "")..(bytype and ((bysong and " / " or "")..entry.TYPE) or "")
    if group~="" and (not previous or group~=previous._group) then
      model.rows[#model.rows+1]={kind="heading",text=group}
    end
    entry._group=group;
    local row={kind="data",values={},color=entry._color,cue_mode=entry._cue_mode,time_base=entry._time_base}
    for _,f in ipairs(model.columns) do
      row.values[#row.values+1]=tostring(entry[f.key] or "")
    end
    model.rows[#model.rows+1]=row
    if kind=="SETLIST" then
      add_spacers(entry._song)
    end
    previous=entry
  end
  if kind=="MARKERS" and previous then
    add_spacers(previous._song)
  end
  model.basic=kind=="SETLIST" and opt.STYLE=="BASIC"
  if model.info then
    local band=manager_record_band(record)
    model.info_lines=model.basic and {band,record.venue,record.date} or {table.concat({band,record.venue,record.date}," / ")}
    if not model.basic and trim(record.info or "")~="" then
      model.info_lines[#model.info_lines+1]=record.info
    end
  end
  if model.info and cfg_bool("EXPORT_LOGO_ON") and CONFIG.EXPORT_LOGO_PATH~="" then
    local path=logo_file_path(CONFIG.EXPORT_LOGO_PATH);
    local bytes=EXPORT_ENGINE.read(path);
    if not bytes then
      error(T("logo_missing"))
    end
    local ext=path:lower():match('%.([a-z]+)$');
    if ext=="jpeg" then
      ext="jpg"
    end
    local w,h,components
    if ext=="png" and bytes:sub(1,8)=="\137PNG\13\10\26\10" then
      w,h=string.unpack('>I4I4',bytes,17)
    elseif ext=='jpg' and bytes:sub(1,2)=='\255\216' then
      local n=3;
      while n+9<#bytes do
        local marker=bytes:byte(n+1);
        local len=string.unpack('>I2',bytes,n+2);
        if len<2 then
          break
        end;
        if marker==0xC0 or marker==0xC2 then
          h,w=string.unpack('>I2I2',bytes,n+5);
          components=bytes:byte(n+9);
          break
        end;
        n=n+len+2
      end
    end
    if not w or not h then
      error(T("logo_invalid"))
    end
    model.logo={path=path,bytes=bytes,ext=ext,w=w,h=h,components=components,pos=CONFIG.EXPORT_LOGO_POS}
  end
  return model
end

function EXPORT_ENGINE.widths(model,available)
  if model.basic then
    local widths={};
    local extra=math.max(0,#model.columns-3)*60
    for i,c in ipairs(model.columns) do
      widths[i]=c.key=='ORDER' and 25 or c.key=='SONG' and available*.57-25 or c.key=='NOTE' and math.max(60,available*.43-extra) or 60
    end
    local total=0;
    for _,w in ipairs(widths) do
      total=total+w
    end
    for i,w in ipairs(widths) do
      widths[i]=w*available/total
    end;
    return widths
  end
  local weights={};
  local fixed=0;
  local flexible=0
  for i,c in ipairs(model.columns) do
    local w=c.key=='ORDER' and 25 or c.key=='COLOR' and 42 or (c.key:find('TC_') and 78) or ((c.key:find('TIME_') or c.key=='DURATION') and 64) or c.key=='TYPE' and 75 or c.key=='SONG' and 145 or nil
    weights[i]=w or false;
    if w then
      fixed=fixed+w
    else
      flexible=flexible+1
    end
  end
  local rest=flexible>0 and math.max(80,available-fixed) or 0;
  local total=fixed+rest
  for i,w in ipairs(weights) do
    weights[i]=(w or rest/math.max(1,flexible))*available/total
  end
  return weights
end

function EXPORT_ENGINE.csv(model)
  local rows={}
  if model.info then
    for _,line in ipairs(model.info_lines) do
      rows[#rows+1]={line}
    end;
    rows[#rows+1]={}
  end
  local head={};
  for _,c in ipairs(model.columns) do
    head[#head+1]=c.label
  end;
  rows[#rows+1]=head
  for _,row in ipairs(model.rows) do
    if row.kind=="data" then
      rows[#rows+1]=row.values
    elseif row.kind=="heading" then
      rows[#rows+1]={row.text}
    else
      local cells={};
      for i=1,#head do
        cells[i]=row.style=="LINE" and "_________" or row.style=="THICK" and "========= " or ""
      end;
      rows[#rows+1]=cells
    end
  end
  local lines={};
  for _,row in ipairs(rows) do
    local cells={};
    for _,v in ipairs(row) do
      cells[#cells+1]=export_csv_cell(v)
    end;
    lines[#lines+1]=table.concat(cells,",")
  end
  return "\239\187\191"..table.concat(lines,"\r\n").."\r\n"
end

function EXPORT_ENGINE.base64(bytes)
  local chars='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
  local out={};
  for i=1,#bytes,3 do
    local a,b,c=bytes:byte(i,i+2);
    local n=(a<<16)|((b or 0)<<8)|(c or 0)
    out[#out+1]=chars:sub((n>>18)+1,(n>>18)+1)..chars:sub(((n>>12)&63)+1,((n>>12)&63)+1)..(b and chars:sub(((n>>6)&63)+1,((n>>6)&63)+1) or '=')..(c and chars:sub((n&63)+1,(n&63)+1) or '=')
  end;
  return table.concat(out)
end

function EXPORT_ENGINE.html(model)
  local x=EXPORT_ENGINE.xml;
  local n=#model.columns
  local info=''
  if model.info then
    local text={};
    for i,line in ipairs(model.info_lines) do
      text[#text+1]=(i==1 and '<h1>' or '<div>')..x(line)..(i==1 and '</h1>' or '</div>')
    end
    local pos=model.info_pos or 'TOP_CENTER';
    local align=pos:match('_(%w+)$'):lower()
    info='<section class="info" style="text-align:'..align..'">'..table.concat(text)..'</section>'
  end
  local logo=''
  if model.logo then
    local im=model.logo;
    logo='<div class="logo" style="text-align:'..(im.pos:find('RIGHT') and 'right' or 'left')..'"><img alt="Logo" src="data:image/'..(im.ext=='jpg' and 'jpeg' or im.ext)..';base64,'..EXPORT_ENGINE.base64(im.bytes)..'"></div>'
  end
  local top=(model.logo and not model.logo.pos:find('BOTTOM') and logo or '')..(model.info and not model.info_pos:find('BOTTOM') and info or '')
  local bottom=(model.info and model.info_pos:find('BOTTOM') and info or '')..(model.logo and model.logo.pos:find('BOTTOM') and logo or '')
  local widths=EXPORT_ENGINE.widths(model,1000);
  local cols={'<table><colgroup>'};
  for i,w in ipairs(widths) do
    cols[#cols+1]='<col style="width:'..(w/10)..'%">'
  end;
  cols[#cols+1]='</colgroup><thead><tr>';
  local content={table.concat(cols)};
  for _,c in ipairs(model.columns) do
    content[#content+1]='<th>'..x(c.label)..'</th>'
  end;
  content[#content+1]='</tr></thead><tbody>'
  for _,r in ipairs(model.rows) do
    if r.kind=='heading' then
      content[#content+1]='<tr><th colspan="'..n..'">'..x(r.text)..'</th></tr>'
    elseif r.kind=='separator' then
      content[#content+1]='<tr class="spacer '..r.style:lower()..'"><td colspan="'..n..'">&#160;</td></tr>'
    else
      content[#content+1]='<tr'..(model.color and model.color_mode=='ROW' and ' style="background:#'..r.color..';color:#'..EXPORT_ENGINE.ink(r.color)..'"' or '')..'>'
      for i,v in ipairs(r.values) do
        local c=model.columns[i];
        content[#content+1]='<td'..(c.key=='COLOR' and ' style="background:#'..r.color..';color:#'..EXPORT_ENGINE.ink(r.color)..'"' or '')..'>'..x(model.basic and c.key=='NOTE' and v~='' and ('note : '..v) or v):gsub('\n','<br>')..'</td>'
      end;
      content[#content+1]='</tr>'
    end
  end
  content[#content+1]='</tbody></table>'
  return '<!doctype html><html><head><meta charset="utf-8"><title>'..x(model.title)..'</title><style>body{font:12px Arial,sans-serif;color:#111;margin:24px}h1{font-size:22px;margin:0 0 8px}.info{margin:12px 0;overflow-wrap:anywhere}.logo img{max-width:110px;max-height:70px}table{width:100%;border-collapse:collapse;table-layout:fixed}th,td{padding:6px;border:1px solid #aaa;overflow-wrap:anywhere;white-space:pre-wrap}thead{display:table-header-group}th{background:#e8edf2}.spacer td{height:10px;border:0}.line td{border-bottom:1px solid #333}.thick td{border-bottom:3px solid #333}@media print{tr{break-inside:avoid}@page{size:'..(n>7 and 'A4 landscape' or 'A4')..';margin:12mm}}</style></head><body>'..top..table.concat(content)..bottom..'</body></html>'
end

function EXPORT_ENGINE.ink(hex)
  local r,g,b=tonumber(hex:sub(1,2),16),tonumber(hex:sub(3,4),16),tonumber(hex:sub(5,6),16)
  return r*0.299+g*0.587+b*0.114<125 and 'FFFFFF' or '111111'
end

-- Stored ZIP entries keep the exporters self-contained: no Python, Office or network dependency.
function EXPORT_ENGINE.zip(files)
  local crc_table={};
  for n=0,255 do
    local c=n;
    for _=1,8 do
      c=(c&1)~=0 and ((c>>1)~0xEDB88320) or (c>>1)
    end;
    crc_table[n]=c
  end
  local chunks,central={},{};
  local offset=0
  for _,f in ipairs(files) do
    local name,b=f[1],f[2];
    local crc=0xFFFFFFFF;
    for i=1,#b do
      crc=(crc>>8)~crc_table[(crc~b:byte(i))&255]
    end;
    crc=(~crc)&0xFFFFFFFF
    local local_head=string.pack('<I4I2I2I2I2I2I4I4I4I2I2',0x04034B50,20,0x800,0,0,33,crc,#b,#b,#name,0)..name
    chunks[#chunks+1]=local_head..b
    central[#central+1]=string.pack('<I4I2I2I2I2I2I2I4I4I4I2I2I2I2I2I4I4',0x02014B50,20,20,0x800,0,0,33,crc,#b,#b,#name,0,0,0,0,0,offset)..name
    offset=offset+#local_head+#b
  end
  local directory=table.concat(central)
  return table.concat(chunks)..directory..string.pack('<I4I2I2I2I2I4I4I2',0x06054B50,0,0,#files,#files,#directory,offset,0)
end

function EXPORT_ENGINE.relationships(entries)
  local x=EXPORT_ENGINE.xml;
  local out={'<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'}
  for _,e in ipairs(entries) do
    out[#out+1]='<Relationship Id="'..e[1]..'" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/'..e[2]..'" Target="'..x(e[3])..'"/>'
  end
  out[#out+1]='</Relationships>';
  return table.concat(out)
end

function EXPORT_ENGINE.content_types(parts,logo)
  local out={'<?xml version="1.0" encoding="UTF-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/>'}
  if logo then
    out[#out+1]='<Default Extension="'..logo.ext..'" ContentType="image/'..(logo.ext=='jpg' and 'jpeg' or 'png')..'"/>'
  end
  for _,p in ipairs(parts) do
    out[#out+1]='<Override PartName="/'..p[1]..'" ContentType="application/vnd.openxmlformats-officedocument.'..p[2]..'+xml"/>'
  end
  out[#out+1]='</Types>';
  return table.concat(out)
end

function EXPORT_ENGINE.xlsx(model)
  local x=EXPORT_ENGINE.xml;
  local n=#model.columns;
  local files={};
  local colors={'FFFFFF','E8EDF2'};
  local lookup={FFFFFF=0,E8EDF2=1}
  for _,r in ipairs(model.rows) do
    if r.kind=='data' and model.color and not lookup[r.color] then
      lookup[r.color]=#colors;
      colors[#colors+1]=r.color
    end
  end
  local fills={'<fill><patternFill patternType="none"/></fill>','<fill><patternFill patternType="gray125"/></fill>'}
  local styles={'<xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>'}
  for _,color in ipairs(colors) do
    fills[#fills+1]='<fill><patternFill patternType="solid"><fgColor rgb="FF'..color..'"/><bgColor indexed="64"/></patternFill></fill>';
    styles[#styles+1]='<xf numFmtId="0" fontId="'..(EXPORT_ENGINE.ink(color)=='FFFFFF' and 1 or 0)..'" fillId="'..(#fills-1)..'" borderId="1" xfId="0" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>'
  end
  local line_style=#styles;
  styles[#styles+1]='<xf numFmtId="0" fontId="0" fillId="0" borderId="2" xfId="0"/>';
  local thick_style=#styles;
  styles[#styles+1]='<xf numFmtId="0" fontId="0" fillId="0" borderId="3" xfId="0"/>'
  local info_style=#styles
  local alignment=(model.info_pos:match('_(%w+)$') or 'LEFT'):lower()
  styles[#styles+1]='<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0" applyAlignment="1"><alignment horizontal="'..alignment..'" vertical="top" wrapText="1"/></xf>'
  local basic_info_styles={}
  local basic_note_style
  if model.basic then
    for i=1,3 do
      basic_info_styles[i]=#styles
      styles[#styles+1]='<xf numFmtId="0" fontId="'..(i+1)..'" fillId="0" borderId="0" xfId="0" applyAlignment="1"><alignment horizontal="center" vertical="top" wrapText="1"/></xf>'
    end
    basic_note_style=#styles
    styles[#styles+1]='<xf numFmtId="0" fontId="5" fillId="0" borderId="0" xfId="0" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>'
  end
  local sx='<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><fonts count="2"><font><sz val="11"/><name val="Arial"/><color rgb="FF111111"/></font><font><sz val="11"/><name val="Arial"/><color rgb="FFFFFFFF"/></font></fonts><fills count="'..#fills..'">'..table.concat(fills)..'</fills><borders count="4"><border/><border><left style="thin"/><right style="thin"/><top style="thin"/><bottom style="thin"/></border><border><bottom style="thin"/></border><border><bottom style="thick"/></border></borders><cellStyleXfs count="1"><xf/></cellStyleXfs><cellXfs count="'..#styles..'">'..table.concat(styles)..'</cellXfs><cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles></styleSheet>'
  if model.basic then
    sx=sx:gsub('borderId="1"','borderId="0"'):gsub('<sz val="11"/>','<sz val="20"/><b/>')
  end
  if model.basic then
    sx=sx:gsub('<fonts count="2">','<fonts count="6">'):gsub('</fonts>','<font><sz val="34"/><name val="Arial"/></font><font><sz val="26"/><name val="Arial"/></font><font><sz val="18"/><name val="Arial"/></font><font><sz val="20"/><name val="Arial"/></font></fonts>')
  end
  local widths=EXPORT_ENGINE.widths(model,100)
  local sheet={'<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheetPr><pageSetUpPr fitToPage="1"/></sheetPr><cols>'}
  for i,c in ipairs(model.columns) do
    sheet[#sheet+1]='<col min="'..i..'" max="'..i..'" width="'..widths[i]..'" customWidth="1"/>'
  end
  sheet[#sheet+1]='</cols><sheetData>';
  local rownum=0;
  local merges={}
  local function letter(i)
    local s='';
    repeat
      i=i-1;
      s=string.char(65+i%26)..s;
      i=i//26
    until i==0;
    return s
  end
  local function row(values,style,height)
    rownum=rownum+1;
    sheet[#sheet+1]='<row r="'..rownum..'" ht="'..(height or 30)..'" customHeight="1">'
    for i,v in ipairs(values) do
      sheet[#sheet+1]='<c r="'..letter(i)..rownum..'" s="'..(type(style)=='table' and style[i] or style or 0)..'" t="inlineStr"><is><t xml:space="preserve">'..x(v)..'</t></is></c>'
    end;
    sheet[#sheet+1]='</row>'
  end
  local logo_row=0
  local function reserve_logo()
    logo_row=rownum;
    row({''},0,70)
  end
  local function info()
    for i,line in ipairs(model.info_lines or {}) do
      row({line},model.basic and basic_info_styles[i] or info_style,model.basic and ({48,38,28})[i] or 24);
      merges[#merges+1]='<mergeCell ref="A'..rownum..':'..letter(n)..rownum..'"/>'
    end
  end
  if model.logo and not model.logo.pos:find('BOTTOM') then
    reserve_logo()
  end
  if model.info and not model.info_pos:find('BOTTOM') then
    info()
  end
  local head={};
  for _,c in ipairs(model.columns) do
    head[#head+1]=c.label
  end;
  if not model.basic then
    row(head,2,30)
  end;
  local header_rownum=math.max(1,rownum)
  for _,r in ipairs(model.rows) do
    if r.kind=='heading' then
      row({r.text},2,26);
      merges[#merges+1]='<mergeCell ref="A'..rownum..':'..letter(n)..rownum..'"/>'
    elseif r.kind=='separator' then
      local vals={};
      for i=1,n do
        vals[i]=''
      end;
      row(vals,r.style=='THICK' and thick_style or r.style=='LINE' and line_style or 0,14)
    else
      local st={};
      for i,c in ipairs(model.columns) do
        st[i]=model.color and (model.color_mode=='ROW' or c.key=='COLOR') and lookup[r.color]+1 or (model.basic and c.key=='NOTE' and basic_note_style or 0)
      end
      local chars=0;
      for _,v in ipairs(r.values) do
        chars=math.max(chars,utf8.len(v) or #v)
      end;
      row(r.values,st,math.max(model.basic and 38 or 30,math.min(409,math.ceil(chars/28)*(model.basic and 28 or 15))))
    end
  end
  if model.info and model.info_pos:find('BOTTOM') then
    info()
  end
  if model.logo and model.logo.pos:find('BOTTOM') then
    reserve_logo()
  end
  sheet[#sheet+1]='</sheetData>'..(#merges>0 and '<mergeCells count="'..#merges..'">'..table.concat(merges)..'</mergeCells>' or '')..'<pageSetup paperSize="9" orientation="'..(n>7 and 'landscape' or 'portrait')..'" fitToWidth="1" fitToHeight="0"/>'..(model.logo and '<drawing r:id="rLogo"/>' or '')..'</worksheet>'
  files[#files+1]={'xl/worksheets/sheet1.xml',table.concat(sheet)};
  files[#files+1]={'xl/styles.xml',sx}
  files[#files+1]={'xl/workbook.xml','<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="ShowEngine" sheetId="1" r:id="rSheet"/></sheets><definedNames><definedName name="_xlnm.Print_Titles" localSheetId="0">ShowEngine!$'..header_rownum..':$'..header_rownum..'</definedName></definedNames></workbook>'}
  files[#files+1]={'xl/_rels/workbook.xml.rels',EXPORT_ENGINE.relationships({{'rSheet','worksheet','worksheets/sheet1.xml'},{'rStyle','styles','styles.xml'}})}
  files[#files+1]={'_rels/.rels',EXPORT_ENGINE.relationships({{'rMain','officeDocument','xl/workbook.xml'}})}
  local parts={{'xl/workbook.xml','spreadsheetml.sheet.main'},{'xl/worksheets/sheet1.xml','spreadsheetml.worksheet'},{'xl/styles.xml','spreadsheetml.styles'}}
  if model.logo then
    local logo=model.logo;
    local scale=math.min(100/logo.w,65/logo.h);
    local col=logo.pos:find('RIGHT') and math.max(0,n-1) or 0;
    local rr=logo_row
    files[#files+1]={'xl/media/logo.'..logo.ext,logo.bytes};
    files[#files+1]={'xl/worksheets/_rels/sheet1.xml.rels',EXPORT_ENGINE.relationships({{'rLogo','drawing','../drawings/drawing1.xml'}})}
    files[#files+1]={'xl/drawings/_rels/drawing1.xml.rels',EXPORT_ENGINE.relationships({{'rImage','image','../media/logo.'..logo.ext}})}
    files[#files+1]={'xl/drawings/drawing1.xml','<xdr:wsDr xmlns:xdr="http://schemas.openxmlformats.org/drawingml/2006/spreadsheetDrawing" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><xdr:oneCellAnchor><xdr:from><xdr:col>'..col..'</xdr:col><xdr:colOff>0</xdr:colOff><xdr:row>'..rr..'</xdr:row><xdr:rowOff>0</xdr:rowOff></xdr:from><xdr:ext cx="'..math.floor(logo.w*scale*9525)..'" cy="'..math.floor(logo.h*scale*9525)..'"/><xdr:pic><xdr:nvPicPr><xdr:cNvPr id="1" name="Logo"/><xdr:cNvPicPr/></xdr:nvPicPr><xdr:blipFill><a:blip r:embed="rImage"/><a:stretch><a:fillRect/></a:stretch></xdr:blipFill><xdr:spPr><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></xdr:spPr></xdr:pic><xdr:clientData/></xdr:oneCellAnchor></xdr:wsDr>'}
    parts[#parts+1]={'xl/drawings/drawing1.xml','drawing'}
  end
  files[#files+1]={'[Content_Types].xml',EXPORT_ENGINE.content_types(parts,model.logo)}
  return EXPORT_ENGINE.zip(files)
end

function EXPORT_ENGINE.docx(model)
  local x=EXPORT_ENGINE.xml;
  local files={};
  local n=#model.columns;
  local width=n>7 and 15120 or 10440;
  local widths=EXPORT_ENGINE.widths(model,width);
  local cell=math.floor(width/n)
  local function paragraph(text,align)
    local runs={};
    for part in (tostring(text)..'\n'):gmatch('(.-)\n') do
      runs[#runs+1]='<w:r><w:t xml:space="preserve">'..x(part)..'</w:t><w:br/></w:r>'
    end
    return '<w:p><w:pPr><w:jc w:val="'..(align or 'left')..'"/><w:spacing w:after="60"/></w:pPr>'..table.concat(runs)..'</w:p>'
  end
  local function info()
    local a=(model.info_pos:match('_(%w+)$') or 'LEFT'):lower();
    local out={}
    for i,line in ipairs(model.info_lines or {}) do
      local p=paragraph(line,model.basic and 'center' or a)
      local sz=model.basic and ({68,52,36})[i] or (i==1 and 32 or 20)
      p=p:gsub('<w:r>','<w:r><w:rPr><w:sz w:val="'..sz..'"/></w:rPr>')
      out[#out+1]=p
    end;
    return table.concat(out)
  end
  local function logo()
    if not model.logo then
      return ''
    end
    local l=model.logo;
    local scale=math.min(110/l.w,70/l.h);
    local cx,cy=math.floor(l.w*scale*9525),math.floor(l.h*scale*9525)
    return '<w:p><w:pPr><w:jc w:val="'..(l.pos:find('RIGHT') and 'right' or 'left')..'"/></w:pPr><w:r><w:drawing><wp:inline><wp:extent cx="'..cx..'" cy="'..cy..'"/><wp:docPr id="1" name="Logo"/><a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:pic><pic:nvPicPr><pic:cNvPr id="1" name="Logo"/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill><a:blip r:embed="rLogo"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill><pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="'..cx..'" cy="'..cy..'"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>'
  end
  local body={}
  if model.logo and not model.logo.pos:find('BOTTOM') then
    body[#body+1]=logo()
  end
  if model.info and not model.info_pos:find('BOTTOM') then
    body[#body+1]=info()
  end
  body[#body+1]='<w:tbl><w:tblPr><w:tblW w:w="'..width..'" w:type="dxa"/><w:tblLayout w:type="fixed"/><w:tblBorders><w:top w:val="single" w:sz="4"/><w:left w:val="single" w:sz="4"/><w:bottom w:val="single" w:sz="4"/><w:right w:val="single" w:sz="4"/><w:insideH w:val="single" w:sz="4"/><w:insideV w:val="single" w:sz="4"/></w:tblBorders></w:tblPr><w:tblGrid>'
  for i=1,n do
    body[#body+1]='<w:gridCol w:w="'..math.floor(widths[i])..'"/>'
  end;
  body[#body+1]='</w:tblGrid>'
  local function row(values,header,color,span,separator)
    local out={'<w:tr><w:trPr><w:cantSplit/>'..(header and '<w:tblHeader/>' or '')..'</w:trPr>'}
    for i,v in ipairs(values) do
      local fill=color and (model.color_mode=='ROW' or model.columns[i].key=='COLOR') and color or header and 'E8EDF2' or 'FFFFFF'
      local border=separator and '<w:tcBorders><w:bottom w:val="'..(separator=='SPACE' and 'nil' or 'single')..'" w:sz="'..(separator=='THICK' and 18 or 4)..'"/></w:tcBorders>' or ''
      local p=paragraph(model.basic and model.columns[i] and model.columns[i].key=='NOTE' and v~='' and ('note : '..v) or v);
      if model.basic then
        p=p:gsub('<w:r>','<w:r><w:rPr><w:sz w:val="40"/>'..(model.columns[i] and model.columns[i].key=='SONG' and '<w:b/>' or '')..'</w:rPr>')
      end;
      if fill~='FFFFFF' then
        p=p:gsub('<w:r>','<w:r><w:rPr><w:color w:val="'..EXPORT_ENGINE.ink(fill)..'"/></w:rPr>')
      end
      out[#out+1]='<w:tc><w:tcPr><w:tcW w:w="'..(span and width or math.floor(widths[i]))..'" w:type="dxa"/>'..(span and '<w:gridSpan w:val="'..n..'"/>' or '')..'<w:shd w:fill="'..fill..'"/>'..border..'</w:tcPr>'..p..'</w:tc>'
    end;
    out[#out+1]='</w:tr>';
    return table.concat(out)
  end
  local head={};
  for _,c in ipairs(model.columns) do
    head[#head+1]=c.label
  end;
  if not model.basic then
    body[#body+1]=row(head,true)
  end
  for _,r in ipairs(model.rows) do
    body[#body+1]=r.kind=='data' and row(r.values,false,model.color and r.color or nil) or r.kind=='heading' and row({r.text},false,nil,true) or row({''},false,nil,true,r.style)
  end
  body[#body+1]='</w:tbl>'
  if model.basic then
    for i,v in ipairs(body) do
      body[i]=v:gsub('<w:tblBorders>.-</w:tblBorders>','<w:tblBorders><w:top w:val="nil"/><w:left w:val="nil"/><w:bottom w:val="nil"/><w:right w:val="nil"/><w:insideH w:val="nil"/><w:insideV w:val="nil"/></w:tblBorders>')
    end
  end
  if model.info and model.info_pos:find('BOTTOM') then
    body[#body+1]=info()
  end
  if model.logo and model.logo.pos:find('BOTTOM') then
    body[#body+1]=logo()
  end
  body[#body+1]='<w:sectPr><w:pgSz w:w="'..(n>7 and 16838 or 11906)..'" w:h="'..(n>7 and 11906 or 16838)..'"'..(n>7 and ' w:orient="landscape"' or '')..'/><w:pgMar w:top="720" w:right="720" w:bottom="720" w:left="720"/></w:sectPr>'
  files[#files+1]={'word/document.xml','<?xml version="1.0" encoding="UTF-8"?><w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"><w:body>'..table.concat(body)..'</w:body></w:document>'}
  files[#files+1]={'_rels/.rels',EXPORT_ENGINE.relationships({{'rMain','officeDocument','word/document.xml'}})}
  local rels={{'rStyles','styles','styles.xml'}}
  files[#files+1]={'word/styles.xml','<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial"/><w:sz w:val="18"/></w:rPr></w:rPrDefault></w:docDefaults><w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/></w:style></w:styles>'}
  if model.logo then
    files[#files+1]={'word/media/logo.'..model.logo.ext,model.logo.bytes};
    rels[#rels+1]={'rLogo','image','media/logo.'..model.logo.ext}
  end
  files[#files+1]={'word/_rels/document.xml.rels',EXPORT_ENGINE.relationships(rels)}
  files[#files+1]={'[Content_Types].xml',EXPORT_ENGINE.content_types({{'word/document.xml','wordprocessingml.document.main'},{'word/styles.xml','wordprocessingml.styles'}},model.logo)}
  return EXPORT_ENGINE.zip(files)
end

-- PDF uses a system TrueType font with a Unicode map; Hungarian accents remain searchable.
function EXPORT_ENGINE.pdf_font()
  local candidates={(os.getenv('WINDIR') or 'C:/Windows')..'/Fonts/arial.ttf','/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf','/Library/Fonts/Arial.ttf'}
  local bytes;
  for _,path in ipairs(candidates) do
    bytes=EXPORT_ENGINE.read(path);
    if bytes then
      break
    end
  end
  if not bytes then
    error(T('ex_font_missing'))
  end
  local function u16(p)
    return string.unpack('>I2',bytes,p)
  end
  local function i16(p)
    return string.unpack('>i2',bytes,p)
  end
  local function u32(p)
    return string.unpack('>I4',bytes,p)
  end
  local tables={};
  for i=0,u16(5)-1 do
    local p=13+i*16;
    tables[bytes:sub(p,p+3)]=u32(p+8)+1
  end
  for _,tag in ipairs({'head','hhea','maxp','hmtx','cmap'}) do
    if not tables[tag] then
      error(T('ex_font_missing'))
    end
  end
  local units=u16(tables.head+18);
  local metrics=u16(tables.hhea+34);
  local cmap=tables.cmap;
  local format4
  for i=0,u16(cmap+2)-1 do
    local p=cmap+4+i*8;
    local off=cmap+u32(p+4);
    if u16(off)==4 and (u16(p)==0 or u16(p)==3) then
      format4=off
    end
  end
  if not format4 then
    error(T('ex_font_missing'))
  end
  local segments=u16(format4+6)//2;
  local ends=format4+14;
  local starts=ends+segments*2+2;
  local deltas=starts+segments*2;
  local offsets=deltas+segments*2
  local function glyph(cp)
    if cp>65535 then
      return 0
    end
    for i=0,segments-1 do
      if cp<=u16(ends+i*2) then
        if cp<u16(starts+i*2) then
          return 0
        end
        local delta=i16(deltas+i*2);
        local ro=u16(offsets+i*2)
        if ro==0 then
          return (cp+delta)&65535
        end
        local p=offsets+i*2+ro+2*(cp-u16(starts+i*2));
        if p+1>#bytes then
          return 0
        end
        local g=u16(p);
        return g==0 and 0 or (g+delta)&65535
      end
    end;
    return 0
  end
  local function width(g)
    return u16(tables.hmtx+math.min(g,metrics-1)*4)*1000/units
  end
  return {bytes=bytes,glyph=glyph,width=width,used={},bbox={i16(tables.head+36)*1000/units,i16(tables.head+38)*1000/units,i16(tables.head+40)*1000/units,i16(tables.head+42)*1000/units}}
end

function EXPORT_ENGINE.pdf_logo(logo)
  if not logo then
    return nil
  end
  if logo.ext=='jpg' and logo.components==3 then
    return logo.bytes
  end
  if not reaper.ExecProcess or not reaper.GetOS():find('Win') then
    error(T('ex_pdf_logo'))
  end
  local temp=se_export_temp();
  local script,jpeg=temp..'.ps1',temp..'.jpg';
  os.remove(temp)
  local function ps(v)
    return "'"..v:gsub("'","''").."'"
  end
  local source="$ErrorActionPreference='Stop';Add-Type -AssemblyName System.Drawing;$im=[System.Drawing.Image]::FromFile("..ps(logo.path)..");try{$b=New-Object System.Drawing.Bitmap($im.Width,$im.Height);$g=[System.Drawing.Graphics]::FromImage($b);try{$g.Clear([System.Drawing.Color]::White);$g.DrawImage($im,0,0,$im.Width,$im.Height);$b.Save("..ps(jpeg)..",[System.Drawing.Imaging.ImageFormat]::Jpeg)}finally{$g.Dispose();$b.Dispose()}}finally{$im.Dispose()}"
  local f=assert(io.open(script,'wb'));
  f:write('\239\187\191'..source);
  f:close()
  local launched,status=pcall(reaper.ExecProcess,'powershell.exe -NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File "'..script..'"',25000)
  local bytes=EXPORT_ENGINE.read(jpeg);
  os.remove(script);
  os.remove(jpeg)
  local exit_code=tonumber(tostring(status or ''):match('^([%-]?%d+)'))
  if not launched or exit_code~=0 or not bytes then
    error(T('ex_pdf_logo'))
  end;
  return bytes
end

function EXPORT_ENGINE.pdf(model)
  local font=EXPORT_ENGINE.pdf_font();
  local objects={};
  local pages={}
  local function add(body)
    objects[#objects+1]=body;
    return #objects
  end
  local function stream(bytes,attributes)
    return (attributes or '')..' /Length '..#bytes..' >>\nstream\n'..bytes..'\nendstream'
  end
  local catalog=add('');
  local page_root=add('');
  local font_id=add('');
  local descriptor=add('');
  local cid=add('');
  local unicode=add('')
  local fontfile=add(stream(font.bytes,'<< /Length1 '..#font.bytes))
  local image_id
  if model.logo then
    image_id=add(stream(EXPORT_ENGINE.pdf_logo(model.logo),'<< /Type /XObject /Subtype /Image /Width '..model.logo.w..' /Height '..model.logo.h..' /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /DCTDecode'))
  end
  local n=#model.columns;
  local pw,ph=n>7 and 842 or 595,n>7 and 595 or 842;
  local margin=32;
  local available=pw-margin*2
  local widths=EXPORT_ENGINE.widths(model,available)
  local commands,y={},margin;
  local size=8
  local function num(v)
    return string.format('%.3f',v)
  end
  local function rgb(hex)
    return num(tonumber(hex:sub(1,2),16)/255)..' '..num(tonumber(hex:sub(3,4),16)/255)..' '..num(tonumber(hex:sub(5,6),16)/255)
  end
  local function measure(text,s)
    local w=0;
    for _,cp in utf8.codes(text) do
      w=w+font.width(font.glyph(cp))*s/1000
    end;
    return w
  end
  local function text(value,x,top,s,color)
    local parts={};
    for _,cp in utf8.codes(tostring(value)) do
      local g=font.glyph(cp);
      font.used[g]=cp;
      parts[#parts+1]=string.format('%04X',g)
    end
    commands[#commands+1]='BT /F1 '..s..' Tf '..rgb(color or '111111')..' rg 1 0 0 1 '..num(x)..' '..num(ph-top-s)..' Tm <'..table.concat(parts)..'> Tj ET'
  end
  local function wrap(value,width,s)
    local result={};
    for paragraph in (tostring(value)..'\n'):gmatch('(.-)\n') do
      local line='';
      for _,cp in utf8.codes(paragraph) do
        local char=utf8.char(cp)
        if line~='' and measure(line..char,s)>width then
          local last_space=line:match('^.*()%s')
          if last_space and last_space>1 then
            result[#result+1]=line:sub(1,last_space-1);
            line=line:sub(last_space+1)..char
          else
            result[#result+1]=line;
            line=char
          end
        elseif line~='' or char~=' ' then
          line=line..char
        end
      end
      result[#result+1]=line
    end;
    return result
  end
  local function info(top)
    local yy=top;
    for index,line in ipairs(model.info_lines or {}) do
      local fs=model.basic and ({34,26,18})[index] or (index==1 and 16 or 10)
      for _,part in ipairs(wrap(line,available-120,fs)) do
        local w=measure(part,fs);
        local pos=model.basic and 'TOP_CENTER' or model.info_pos or 'TOP_CENTER';
        local x=pos:find('RIGHT') and pw-margin-w or pos:find('CENTER') and (pw-w)/2 or margin
        if model.logo and not pos:find('CENTER') and ((pos:find('RIGHT') and model.logo.pos:find('RIGHT')) or (pos:find('LEFT') and model.logo.pos:find('LEFT'))) then
          x=pos:find('RIGHT') and x-115 or x+115
        end
        text(part,x,yy,fs);
        yy=yy+fs+5
      end
    end;
    return yy+8
  end
  local function logo(top)
    if not image_id then
      return
    end
    local l=model.logo;
    local scale=math.min(100/l.w,60/l.h);
    local w,h=l.w*scale,l.h*scale;
    local x=l.pos:find('RIGHT') and pw-margin-w or margin
    commands[#commands+1]='q '..num(w)..' 0 0 '..num(h)..' '..num(x)..' '..num(ph-top-h)..' cm /Logo Do Q'
  end
  local function header()
    y=margin
    if model.info and not model.info_pos:find('BOTTOM') then
      y=math.max(info(y),margin+70)
    end
    if model.logo and not model.logo.pos:find('BOTTOM') then
      logo(margin);
      y=math.max(y,margin+70)
    end
    if model.basic then
      y=y+24;
      return
    end
    local x=margin;
    for i,c in ipairs(model.columns) do
      commands[#commands+1]=rgb('E8EDF2')..' rg '..num(x)..' '..num(ph-y-32)..' '..num(widths[i])..' 32 re f'
      for j,line in ipairs(wrap(c.label,widths[i]-8,size)) do
        text(line,x+4,y+4+(j-1)*10,size)
      end;
      x=x+widths[i]
    end;
    y=y+32
  end
  local function finish()
    if model.info and model.info_pos:find('BOTTOM') then
      info(ph-margin-85)
    end
    if model.logo and model.logo.pos:find('BOTTOM') then
      logo(ph-margin-65)
    end
    local content=add(stream(table.concat(commands,'\n'),'<<'));
    local page=add('<< /Type /Page /Parent '..page_root..' 0 R /MediaBox [0 0 '..pw..' '..ph..'] /Resources << /Font << /F1 '..font_id..' 0 R >>'..(image_id and ' /XObject << /Logo '..image_id..' 0 R >>' or '')..' >> /Contents '..content..' 0 R >>')
    pages[#pages+1]=page;
    commands={}
  end
  local bottom=(model.info and model.info_pos:find('BOTTOM') or model.logo and model.logo.pos:find('BOTTOM')) and 125 or margin
  header()
  for _,row in ipairs(model.rows) do
    if row.kind=='separator' then
      if y+16>ph-bottom then
        finish();
        header()
      end
      if row.style~='SPACE' then
        commands[#commands+1]='0.2 0.2 0.2 RG '..(row.style=='THICK' and 3 or 1)..' w '..margin..' '..num(ph-y-8)..' m '..(pw-margin)..' '..num(ph-y-8)..' l S'
      end;
      y=y+16
    elseif model.basic and row.kind=='data' then
      local number,song,details='', '', {}
      for i,c in ipairs(model.columns) do
        local value=row.values[i]
        if c.key=='ORDER' then
          number=value
        elseif c.key=='SONG' then
          song=value
        elseif value~='' then
          details[#details+1]=(c.key=='NOTE' and 'note' or c.label)..' : '..value
        end
      end
      local songlines=wrap(song,available*.57-35,20)
      local notelines=wrap(table.concat(details,' / '),available*.43-10,20)
      local offset=1;
      local count=math.max(#songlines,#notelines)
      while offset<=count do
        local capacity=math.floor((ph-bottom-y-12)/26)
        if capacity<1 then
          finish();
          header();
          capacity=math.floor((ph-bottom-y-12)/26)
        end
        local take=math.min(capacity,count-offset+1)
        if offset==1 then
          text(number..'.',margin,y,20)
        end
        for j=offset,offset+take-1 do
          if songlines[j] then
            -- A second close pass gives the established font a bold appearance.
            text(songlines[j],margin+35,y+(j-offset)*26,20)
            text(songlines[j],margin+35+.4,y+(j-offset)*26,20)
          end
        end
        local first=offset;
        local last=math.min(#notelines,offset+take-1)
        for j=first,last do
          text(notelines[j],margin+available*.57,y+(j-first)*26,20)
        end
        y=y+take*26+12;
        offset=offset+take
      end
    else
      local lines={};
      local maxlines=1
      if row.kind=='heading' then
        lines[1]=wrap(row.text,available-8,9);
        maxlines=#lines[1]
      else
        for i,v in ipairs(row.values) do
          lines[i]=wrap(v,widths[i]-8,size);
          maxlines=math.max(maxlines,#lines[i])
        end
      end
      local offset=1
      repeat
        local capacity=math.floor((ph-bottom-y-8)/11)
        if capacity<1 then
          finish();
          header();
          capacity=math.floor((ph-bottom-y-8)/11)
        end
        local count=math.min(maxlines-offset+1,capacity);
        local height=count*11+8;
        local x=margin
        local cols=row.kind=='heading' and 1 or n
        for i=1,cols do
          local w=row.kind=='heading' and available or widths[i];
          local fill=row.kind=='heading' and 'E8EDF2' or model.color and (model.color_mode=='ROW' or model.columns[i].key=='COLOR') and row.color or 'FFFFFF'
          commands[#commands+1]=rgb(fill)..' rg '..num(x)..' '..num(ph-y-height)..' '..num(w)..' '..num(height)..' re f 0.7 0.7 0.7 RG 0.3 w '..num(x)..' '..num(ph-y-height)..' '..num(w)..' '..num(height)..' re S'
          for j=0,count-1 do
            if lines[i][offset+j] then
              text(lines[i][offset+j],x+4,y+4+j*11,row.kind=='heading' and 9 or size,EXPORT_ENGINE.ink(fill))
            end
          end;
          x=x+w
        end
        y=y+height;
        offset=offset+count
      until offset>maxlines
    end
  end
  finish()
  local cmap={'/CIDInit /ProcSet findresource begin 12 dict begin begincmap /CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def /CMapName /ShowEngineUnicode def /CMapType 2 def 1 begincodespacerange <0000> <FFFF> endcodespacerange'}
  local used={};
  for g in pairs(font.used) do
    used[#used+1]=g
  end;
  table.sort(used);
  local widths_pdf={}
  for start=1,#used,100 do
    local count=math.min(100,#used-start+1);
    cmap[#cmap+1]=count..' beginbfchar'
    for i=start,start+count-1 do
      local g=used[i];
      local cp=font.used[g];
      local unicode_hex=cp<=65535 and string.format('%04X',cp) or string.format('%04X%04X',0xD800+((cp-65536)>>10),0xDC00+((cp-65536)&1023))
      cmap[#cmap+1]=string.format('<%04X> <%s>',g,unicode_hex);
      widths_pdf[#widths_pdf+1]=g..' ['..num(font.width(g))..']'
    end;
    cmap[#cmap+1]='endbfchar'
  end
  cmap[#cmap+1]='endcmap CMapName currentdict /CMap defineresource pop end end'
  objects[unicode]=stream(table.concat(cmap,'\n'),'<<')
  local bbox={};
  for _,b in ipairs(font.bbox) do
    bbox[#bbox+1]=num(b)
  end
  objects[descriptor]='<< /Type /FontDescriptor /FontName /ShowEngineFont /Flags 32 /FontBBox ['..table.concat(bbox,' ')..'] /ItalicAngle 0 /Ascent 950 /Descent -250 /CapHeight 700 /StemV 80 /FontFile2 '..fontfile..' 0 R >>'
  objects[cid]='<< /Type /Font /Subtype /CIDFontType2 /BaseFont /ShowEngineFont /CIDSystemInfo << /Registry (Adobe) /Ordering (Identity) /Supplement 0 >> /FontDescriptor '..descriptor..' 0 R /CIDToGIDMap /Identity /W ['..table.concat(widths_pdf,' ')..'] >>'
  objects[font_id]='<< /Type /Font /Subtype /Type0 /BaseFont /ShowEngineFont /Encoding /Identity-H /DescendantFonts ['..cid..' 0 R] /ToUnicode '..unicode..' 0 R >>'
  local kids={};
  for _,p in ipairs(pages) do
    kids[#kids+1]=p..' 0 R'
  end
  objects[page_root]='<< /Type /Pages /Kids ['..table.concat(kids,' ')..'] /Count '..#pages..' >>';
  objects[catalog]='<< /Type /Catalog /Pages '..page_root..' 0 R >>'
  local out={'%PDF-1.4\n%\226\227\207\211\n'};
  local offsets={};
  local length=#out[1]
  for i,o in ipairs(objects) do
    offsets[i]=length;
    local chunk=i..' 0 obj\n'..o..'\nendobj\n';
    out[#out+1]=chunk;
    length=length+#chunk
  end
  out[#out+1]='xref\n0 '..(#objects+1)..'\n0000000000 65535 f \n';
  for _,off in ipairs(offsets) do
    out[#out+1]=string.format('%010d 00000 n \n',off)
  end
  out[#out+1]='trailer\n<< /Size '..(#objects+1)..' /Root '..catalog..' 0 R >>\nstartxref\n'..length..'\n%%EOF\n';
  return table.concat(out)
end

function export_set_option(key,value)
  value=tostring(value)
  if cfg_get("EXPORT_SCHEMA_VERSION","")~="1" then
    for _,migrated in ipairs({"EXPORT_SPACER_1_AFTER","EXPORT_SPACER_1_STYLE","OUTPUT_SETLIST"}) do
      cfg_set(migrated,CONFIG[migrated] or "")
    end
    cfg_set("EXPORT_SCHEMA_VERSION","1")
  end
  if CONFIG[key]~=value then
    cfg_set(key,value);
    CONFIG[key]=value
    if setup_draft then
      setup_draft[key]=value
    end
  end
end

function export_formats(kind)
  if kind=="CONTROL" then
    return {"MA3_TIMECODE","MA3_MIDI","MA3_OSC"}
  end
  if kind=="MARKERS" then
    return {"XLSX","CSV","HTML","DOCX","PDF"}
  end
  return {"SHOWENGINE","XLSX","DOCX","PDF","HTML","CSV"}
end

function export_format_name(format)
  if format=="SHOWENGINE" then
    return T("ex_format_se")
  end
  return ({MA3_TIMECODE="MA3 timecode",MA3_MIDI="MA3 MIDI remote",MA3_OSC="MA3 OSC remote"})[format] or format
end

function export_active_song_count(record)
  if not record then return nil end
  local count=0
  for _,root in ipairs(record.order or {}) do
    if not (record.passive or {})[root] then count=count+1 end
  end
  return count
end

function export_separator_positions(value,max_count)
  local s=trim(tostring(value or ''))
  if s:sub(1,1)=='[' and s:sub(-1)==']' then s=trim(s:sub(2,-2)) end
  if s=='' then return {} end
  -- Separators are a list, never a numeric range: 1-3 means after 1 and 3.
  if s:find('[^%d%s,;%.%-]') or not s:match('^%d') then return nil end
  local result={}
  for token in s:gmatch('%d+') do
    local n=tonumber(token)
    if n<1 then return nil,{kind='too_small',number=token} end
    if n>(max_count or 99999) then
      return nil,{kind='too_large',number=token,maximum=max_count or 99999}
    end
    result[n]=true
  end
  return next(result) and result or nil
end

function export_separator_error(index,problem)
  if problem and problem.kind=='too_large' then
    return string.format(T('ex_separator_too_large'),tostring(index),problem.number,tostring(problem.maximum))
  elseif problem and problem.kind=='too_small' then
    return string.format(T('ex_separator_too_small'),tostring(index),problem.number)
  end
  return T('ex_separator_invalid')
end

-- FUTURE EXPORT_IMPORT: agreed format restrictions and post-export default reset belong here.
function export_selected()
  if CONFIG.EXPORT_KIND=="CONTROL" then
    export_message=T("ex_coming_soon");
    return false
  end
  local record=manager_record(export_setlist);
  if not record then
    error(T("manager_empty"))
  end
  local kind,format=CONFIG.EXPORT_KIND,CONFIG.EXPORT_FORMAT
  if kind=="SETLIST" and format=="SHOWENGINE" then
    export_message=write_project_output("ShowEngine Exports","setlist","sesetlist",manager_transfer_payload(record));
    return true
  end
  if format=="DOC" then
    format="DOCX"
  end
  local renderers={CSV=EXPORT_ENGINE.csv,HTML=EXPORT_ENGINE.html,XLSX=EXPORT_ENGINE.xlsx,DOCX=EXPORT_ENGINE.docx,PDF=EXPORT_ENGINE.pdf}
  local render=renderers[format];
  if not render then
    error(T("ex_not_ready"))
  end
  local model=EXPORT_ENGINE.model(kind);
  local bytes=render(model)
  export_message=write_project_output("ShowEngine Exports",kind:lower(),format:lower(),bytes);
  return true
end

function export_csv_cell(value)
  value=tostring(value or "")
  -- Spreadsheet applications must not interpret user labels as formulas.
  if value:match("^[%s]*[=+@%-]") then
    value="'"..value
  end
  return '"'..value:gsub('"','""')..'"'
end

function write_project_output(subfolder,prefix,extension,bytes)
  local folder=EXPORT_ENGINE.folder(CONFIG.EXPORT_KIND,CONFIG.EXPORT_FORMAT)
  if not folder or folder=="" or not (folder:match("^%a:[/\\]") or folder:match("^[/\\]")) then
    error(T("logo_save_project"))
  end
  reaper.RecursiveCreateDirectory(folder,0)
  local base=folder.."/"..prefix.."_"..os.date("%Y%m%d_%H%M%S")
  local path=base.."."..extension;
  local n=1
  while reaper.file_exists(path) do
    n=n+1;
    path=base.."_"..n.."."..extension
  end
  local file=io.open(path,"wb");
  if not file then
    error(T("settings_write_error"))
  end
  local ok=file:write(bytes);
  local closed=file:close()
  if not ok or not closed then
    error(T("settings_write_error"))
  end
  return path
end

-- SONG EDITING

function prefill_next_song_fields(keep_settings)
  local idx=song_slot();
  ns_name="Song "..idx;
  ns_tc=default_tc_for_index(idx)
  ns_imports={};
  import_errors.ns={};
  ns_import_signature="";
  ns_length_mode="custom";
  version_source=nil
  do
    -- Both Create and Create + Next start from explicitly saved defaults.
    ns_bpm=FORMAT.bpm(CONFIG.DEFAULT_BPM or "120");
    ns_len=format_duration((tonumber(CONFIG.SONG_LEN_MIN) or 5)*60)
    ns_basis=CONFIG.DEFAULT_BASIS or "1/4";
    ns_ts=CONFIG.DEFAULT_CLICK or NS_DEF_TS;
    ns_fps=CONFIG.DEFAULT_FPS or "25"
    ns_tc_on=NS_DEF_TC_ON;
    ns_midi_on=cfg_bool("DEFAULT_MIDI");
    ns_bpm_on=true;
    ns_click_on=NS_DEF_CLICK_ON
  end
  ns_manual_len=ns_len
  ns_length_mode=CONFIG.DEFAULT_LENGTH_MODE=="custom" and "custom" or "preset"
end

function save_ns_defaults()
  if not meter_values(ns_ts) then
    return false
  end
  CONFIG.DEFAULT_BPM=ns_bpm;
  CONFIG.DEFAULT_BASIS=ns_basis;
  CONFIG.DEFAULT_FPS=ns_fps;
  CONFIG.DEFAULT_CLICK=ns_ts
  if ns_length_mode~="import" and parse_duration(ns_len) then
    CONFIG.SONG_LEN_MIN=tostring(parse_duration(ns_len)/60);
    CONFIG.DEFAULT_LENGTH_MODE=ns_length_mode
  end
  CONFIG.DEFAULT_MIDI=bool_to_flag(ns_midi_on)
  for _,key in ipairs({"DEFAULT_BPM","DEFAULT_BASIS","DEFAULT_FPS","DEFAULT_CLICK","SONG_LEN_MIN","DEFAULT_LENGTH_MODE","DEFAULT_MIDI"}) do
    cfg_set(key,CONFIG[key])
  end
  reaper.SetExtState(SONGS_EXT,"NS_TC_ON",bool_to_flag(ns_tc_on),true)
  reaper.SetExtState(SONGS_EXT,"NS_BPM_ON",bool_to_flag(ns_bpm_on),true)
  reaper.SetExtState(SONGS_EXT,"NS_CLICK_ON",bool_to_flag(ns_click_on),true)
  reaper.SetExtState(SONGS_EXT,"NS_TS",ns_ts or "4/4",true)
  NS_DEF_TC_ON=ns_tc_on;
  NS_DEF_BPM_ON=ns_bpm_on;
  NS_DEF_CLICK_ON=ns_click_on;
  NS_DEF_TS=ns_ts or "4/4"
end

function open_new_song_dialog()
  prefill_next_song_fields(false);
  new_song_open=true
end

function get_best_edit_idx()
  local cur=reaper.GetCursorPosition();
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do
    local rv,isrgn,pos,rend,_,id=reaper.EnumProjectMarkers(i)
    if rv and isrgn and cur>=pos and cur<rend then
      return id
    end
  end
  local songs=get_song_regions_sorted();
  return #songs>0 and songs[1].id or nil
end

function open_edit_song_dialog()
  local idx=get_best_edit_idx();
  if not idx then
    return
  end
  es_song_idx=idx
  local pos,rend,name=get_song_region_by_index(idx);
  if not pos then
    return
  end
  es_region_start=pos;
  es_region_end=rend or pos
  local vals=read_song_core_values(pos,idx,name)
  es_name=strip_song_prefix(vals.name or "");
  es_bpm=FORMAT.bpm(vals.bpm or "")
  es_tc=vals.tc or "";
  es_ts=vals.time_signature or "4/4";
  es_fps=vals.fps or "25"
  es_has_bpm=vals.has_bpm;
  es_has_tc=vals.has_tc;
  es_has_click=vals.has_click
  es_version_note=song_get_version_note(idx)
  es_note=song_shared_note(idx);
  es_imports={};
  import_errors.es={}
  es_basis=vals.basis or "1/4"
  es_midi_on=find_track_item_at_pos(TRACK_TC_MIDI,pos)~=nil
  version_source=nil
  if edit_default_override then
    es_fps=edit_default_override.fps;
    es_midi_on=edit_default_override.midi
  end
  edit_song_open=true
end

function load_edit_song_by_index(idx)
  if not idx then
    return
  end
  goto_index(idx);
  open_edit_song_dialog()
end

function edit_song_step(delta)
  if not es_song_idx then
    return
  end;
  local order=get_active_logical_order()
  for i,idx in ipairs(order) do
    if idx==song_root(es_song_idx) then
      if order[i+delta] then
        load_edit_song_by_index(order[i+delta])
      end;
      return
    end
  end
end

function save_edit_defaults()
  CONFIG.DEFAULT_FPS=es_fps;
  cfg_set("DEFAULT_FPS",es_fps)
  NS_DEF_TC_ON=es_has_tc;
  NS_DEF_CLICK_ON=es_has_click
  reaper.SetExtState(SONGS_EXT,"NS_TC_ON",bool_to_flag(es_has_tc),true)
  reaper.SetExtState(SONGS_EXT,"NS_CLICK_ON",bool_to_flag(es_has_click),true)
  edit_default_override={fps=es_fps,midi=es_midi_on,tc=es_has_tc}
end

function edit_song_tempo(pos,rend,bpm,basis,meter)
  local value,n,d=validate_song_metrics(bpm,basis,meter)
  local after_n,after_d,after_bpm=reaper.TimeMap_GetTimeSigAtTime(0,rend)
  local snap=capture_timeline();
  local items={}
  for t=0,reaper.CountTracks(0)-1 do
    local track=reaper.GetTrack(0,t)
    for i=0,reaper.CountTrackMediaItems(track)-1 do
      local item=reaper.GetTrackMediaItem(track,i)
      items[#items+1]={item=item,mode=reaper.GetMediaItemInfo_Value(item,"C_BEATATTACHMODE"),pos=reaper.GetMediaItemInfo_Value(item,"D_POSITION"),length=reaper.GetMediaItemInfo_Value(item,"D_LENGTH")}
      reaper.SetMediaItemInfo_Value(item,"C_BEATATTACHMODE",0)
    end
  end
  local ok,err=xpcall(function()
    add_or_set_tempo(rend,after_bpm,after_n,after_d)
    add_or_set_tempo(pos,value,n,d,basis)
    restore_surviving_tempos(snap,{{pos=pos,rgnend=pos+0.0005}})
  end
  ,debug.traceback)
  for _,data in ipairs(items) do
    reaper.SetMediaItemInfo_Value(data.item,"D_POSITION",data.pos);
    reaper.SetMediaItemInfo_Value(data.item,"D_LENGTH",data.length)
    reaper.SetMediaItemInfo_Value(data.item,"C_BEATATTACHMODE",data.mode)
  end
  for _,m in ipairs(snap.markers) do
    reaper.SetProjectMarker2(0,m.id,m.isrgn,m.pos,m.rgnend,m.name)
  end
  if not ok then
    error(err,0)
  end
end

function apply_edit_song()
  if reaper.GetPlayState()~=0 then
    error(T("stop_before_edit"))
  end
  if not es_song_idx then
    return
  end
  local pos,rend=get_song_region_by_index(es_song_idx)
  if not pos or pos~=es_region_start or rend~=es_region_end then
    error(T("song_changed"))
  end
  if not preflight_imports(es_imports,"es",es_has_tc) then
    return false
  end
  local original=read_song_core_values(pos,es_song_idx,es_name)
  es_bpm=FORMAT.bpm(original.bpm);
  es_has_bpm=original.has_bpm
  if not meter_values(es_ts) then
    return false
  end
  if es_has_bpm then
    validate_song_metrics(es_bpm,es_basis,es_ts)
  end
  if es_has_tc and not parse_tc_label(es_tc,es_fps) then
    error(T("invalid_tc"))
  end
  local imports=import_entries(es_imports);
  validate_song_imports(imports,pos,rend)
  with_song_undo("ShowEngine - Edit Song "..es_song_idx,function()
    local name=normalize_song_name(es_song_idx,trim(es_name))
    reaper.SetProjectMarker2(0,es_song_idx,true,pos,rend,name)
    local _,nm,nr=reaper.CountProjectMarkers(0)
    for i=0,nm+nr-1 do
      local ok,region,p,_,_,id=reaper.EnumProjectMarkers(i)
      if ok and not region and id==es_song_idx and math.abs(p-pos)<0.0005 then
        reaper.SetProjectMarker2(0,id,false,p,0,name)
      end
    end
    if es_has_bpm and (es_basis~=original.basis or es_ts~=original.time_signature) then
      edit_song_tempo(pos,rend,es_bpm,es_basis,es_ts)
    end
    set_meta(meta_key(es_song_idx,"BPM_BASIS"),es_basis)
    apply_song_imports(imports,pos,rend)
    sync_song_generators(pos,rend-pos,es_has_tc,es_midi_on,es_has_click,es_imports,es_tc,es_fps,es_basis)
    set_meta(meta_key(es_song_idx,"VERSION_NOTE"),es_version_note)
    song_set_shared_note(es_song_idx,es_note);
    song_set_shared_name(es_song_idx,trim(es_name))
    sync_song_metadata(es_song_idx,pos,trim(es_name),{tc=es_tc,fps=es_fps,has_tc=es_has_tc})
  end
  )
  es_imports={};
  return true
end

function create_song_from_dialog()
  if reaper.GetPlayState()~=0 then
    error(T("stop_before_edit"))
  end
  refresh_import_length()
  local idx,pos=song_slot();
  local length=parse_duration(ns_len)
  if ns_length_mode=="import" then
    length=0;
    for role,path in pairs(ns_imports) do
      length=math.max(length,valid_media_length(path,role) or 0)
    end
  end
  if not length or length<=0 then
    error(T("length_error"))
  end
  for role,reason in pairs(ns_split_issues) do
    if import_errors.ns[role]==reason then
      import_errors.ns[role]=nil
    end
  end
  ns_split_issues={}
  local selection,split=new_song_import_selection()
  if split then
    import_errors.ns.TC_SMPTE=nil
    local media=inspect_media(selection.HD_AUDIO,"HD_AUDIO")
    if not media or (media.channels or 0)<2 then
      import_errors.ns.HD_AUDIO="unsupported";
      ns_split_issues.HD_AUDIO="unsupported";
      return false
    end
    if not ns_tc_on or not role_available("TC_SMPTE") then
      import_errors.ns.TC_SMPTE="track";
      ns_split_issues.TC_SMPTE="track";
      return false
    end
  end
  if not preflight_imports(selection,"ns",ns_tc_on) then
    return false
  end
  local bpm=validated_bpm(ns_bpm,ns_basis)
  if ns_bpm_on and (not bpm or bpm<=0 or bpm>960) then
    error(T("invalid_bpm"))
  end
  if ns_tc_on and not parse_tc_label(ns_tc,ns_fps) then
    error(T("invalid_tc"))
  end
  local numerator,denominator=meter_values(ns_ts)
  if not numerator then
    return false
  end
  local imports=import_entries(selection,split);
  validate_song_imports(imports,pos,pos+length)
  with_song_undo("ShowEngine - Create Song "..idx,function()
    local name=normalize_song_name(idx,trim(ns_name))
    reaper.AddProjectMarker2(0,true,pos,pos+length,name,idx,0)
    reaper.AddProjectMarker2(0,false,pos,0,name,idx,0)
    if ns_bpm_on then
      local n,d=parse_time_signature(ns_ts);
      add_or_set_tempo(pos,bpm,n,d,ns_basis)
    end
    apply_song_imports(imports,pos,pos+length)
    sync_song_generators(pos,length,ns_tc_on,ns_midi_on,ns_click_on,selection,ns_tc,ns_fps,ns_basis)
    song_set_version_meta(idx,0,1,"");
    set_meta(meta_key(idx,"VERSION_NAME"),T("default_version"))
    set_meta(meta_key(idx,"BPM_BASIS"),ns_basis);
    sync_song_metadata(idx,pos,trim(ns_name),{tc=ns_tc,fps=ns_fps,has_tc=ns_tc_on})
    save_logical_song_order(get_logical_song_order())
  end
  )
  return true
end

function control_copy_tracks(root)
  root=root or find_track_by_role("MIDI_CTRL");
  local result={}
  if not root then
    return result
  end
  for i=0,reaper.CountTracks(0)-1 do
    local track=reaper.GetTrack(0,i);
    local parent=reaper.GetParentTrack(track)
    local seen={};
    local depth=0
    while parent and parent~=root and not seen[parent] and depth<256 do
      seen[parent]=true;
      depth=depth+1;
      parent=reaper.GetParentTrack(parent)
    end
    if parent==root then
      local _,name=reaper.GetTrackName(track)
      result[#result+1]={track=track,guid=reaper.GetTrackGUID(track),name=name,index=i+1}
    end
  end
  return result
end

function create_version_dialog(source_idx)
  if not source_idx then
    return
  end
  local pos,rend,name=get_song_region_by_index(source_idx);
  if not pos then
    return
  end
  local values=read_song_core_values(pos,source_idx,name)
  version_source=source_idx;
  version_name="";
  version_note=""
  vf={modes={},imports={},marker_types={},control_tracks={},length_mode="copy",length=tostring((rend-pos)/60),
    bpm=FORMAT.bpm(values.bpm~="" and values.bpm or CONFIG.DEFAULT_BPM),meter=values.time_signature,
    basis=values.basis or CONFIG.DEFAULT_BASIS,
    tc=values.tc~="" and values.tc or default_tc_for_index(source_idx),fps=values.fps}
  for _,role in ipairs({"SONG","LIVE","HD_AUDIO","DRUM_STEM","VISUAL","TC_SMPTE","TC_MIDI","CLICK","TEMPO","MARKERS","MIDI_CTRL"}) do
    vf.modes[role]=(role=="TEMPO" or role=="MARKERS" or role_available(role)) and "copy" or "omit"
  end
  for _,group in ipairs(DATA.MARKER_GROUPS) do
    vf.marker_types[group.id]=true
  end
  for _,entry in ipairs(control_copy_tracks()) do
    vf.control_tracks[entry.guid]=true
  end
  vf.marker_types[0]=true
  vf.modes.BASIS="copy";
  vf.modes.METER="copy"
  import_errors.version={}
end

function version_choose_mode(role,mode)
  if mode~="omit" and role~="TEMPO" and role~="BASIS" and role~="METER" and role~="MARKERS" and not role_available(role) then
    return
  end
  vf.modes[role]=mode
  if mode~="import" then
    vf.imports[role]=nil;
    import_errors.version[role]=nil
  end
  if mode=="copy" and (role=="TEMPO" or role=="BASIS" or role=="METER" or role=="TC_SMPTE" or role=="TC_MIDI") then
    local pos,_,name=get_song_region_by_index(version_source)
    if pos then
      local values=read_song_core_values(pos,version_source,name)
      if role=="TEMPO" then
        vf.bpm=FORMAT.bpm(values.bpm~="" and values.bpm or CONFIG.DEFAULT_BPM)
      elseif role=="BASIS" then
        vf.basis=values.basis
      elseif role=="METER" then
        vf.meter=values.time_signature
      elseif role=="TC_SMPTE" then
        vf.tc=values.tc~="" and values.tc or default_tc_for_index(version_source)
      else
        vf.fps=values.fps
      end
    end
  end
end

function version_region_length()
  local pos,rend=get_song_region_by_index(version_source)
  if not pos then
    return nil
  end
  if vf.length_mode=="copy" then
    return rend-pos
  end
  if vf.length_mode=="custom" then
    return vf.auto_length and vf.length==vf.auto_length.text and vf.auto_length.seconds or parse_duration(vf.length)
  end
  local longest=0
  for role,path in pairs(vf.imports) do
    if vf.modes[role]=="import" then
      longest=math.max(longest,valid_media_length(path,role) or 0)
    end
  end
  return longest>0 and longest or nil
end

function region_crossing_items(start,finish,include)
  local rows={};
  local epsilon=0.000001
  for t=0,reaper.CountTracks(0)-1 do
    local track=reaper.GetTrack(0,t);
    local _,name=reaper.GetTrackName(track)
    for i=0,reaper.CountTrackMediaItems(track)-1 do
      local item=reaper.GetTrackMediaItem(track,i);
      local p=reaper.GetMediaItemInfo_Value(item,"D_POSITION");
      local e=p+reaper.GetMediaItemInfo_Value(item,"D_LENGTH")
      if p<finish-epsilon and e>start+epsilon and not region_contains_range(p,e,start,finish) and (not include or include(track,item)) then
        rows[#rows+1]={track=track,item=item,pos=p,finish=e,label=name.." #"..(i+1)}
      end
    end
  end
  return rows
end

function create_song_version()
  if vf.modes.METER=="custom" and not meter_values(vf.meter) then
    return false
  end
  if reaper.GetPlayState()~=0 then
    error(T("stop_before_edit"))
  end
  local source=version_source;
  if not source then
    return false
  end
  local start,finish,name=get_song_region_by_index(source);
  if not start then
    error(T("song_changed"))
  end
  local length=version_region_length();
  if not length or length<=0 then
    error(T("length_error"))
  end
  local imports={}
  for role,path in pairs(vf.imports) do
    if vf.modes[role]=="import" then
      imports[role]=path
    end
  end
  if not preflight_imports(imports,"version",true) then
    return false
  end
  local custom_tc=vf.modes.TC_MIDI=="custom" or vf.modes.TC_SMPTE=="custom"
  local tc_sec=parse_tc_label(vf.tc,vf.fps)
  if custom_tc and not tc_sec then
    error(T("invalid_tc"))
  end
  local bpm=validated_bpm(vf.bpm,vf.basis)
  if vf.modes.TEMPO=="custom" or vf.modes.BASIS=="custom" or vf.modes.METER=="custom" then
    validate_song_metrics(vf.bpm,vf.basis,vf.meter)
  end
  local idx,pos=song_slot();
  local offset=pos-start;
  local items,markers,tempos={},{},{}
  local role_tracks={}
  for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do
    local tr=find_track_by_role(row.key);
    if tr then
      role_tracks[tr]=row.key
    end
  end
  local function copy_role(track)
    local role=role_tracks[track];
    local parent=reaper.GetParentTrack(track)
    while not role and parent do
      if role_tracks[parent]=="MIDI_CTRL" then
        role="MIDI_CTRL"
      end;
      parent=reaper.GetParentTrack(parent)
    end
    return role
  end
  local crossing=region_crossing_items(start,finish,function(track,item)
    local role=copy_role(track);
    local take=reaper.GetActiveTake(item)
    return role and role_available(role) and vf.modes[role]=="copy" and (role~="MIDI_CTRL" or (vf.control_tracks[reaper.GetTrackGUID(track)]==true and take and reaper.TakeIsMIDI(take)))
  end
  )
  if #crossing>0 then
    local text={T("version_bounds_confirm")}
    for i,row in ipairs(crossing) do
      if i<=20 then
        text[#text+1]=row.label.." ["..string.format("%.3f - %.3f",row.pos,row.finish).."]"
      end
    end
    if #crossing>20 then
      text[#text+1]="+ "..(#crossing-20)
    end
    if reaper.ShowMessageBox(table.concat(text,"\n"),T("version_title"),4)~=6 then
      return false
    end
  end
  for t=0,reaper.CountTracks(0)-1 do
    local track=reaper.GetTrack(0,t);
    local role=role_tracks[track];
    local parent=reaper.GetParentTrack(track)
    -- Only MIDI Control inherits its role to child tracks.
    while not role and parent do
      if role_tracks[parent]=="MIDI_CTRL" then
        role="MIDI_CTRL"
      end;
      parent=reaper.GetParentTrack(parent)
    end
    if role and role_available(role) and vf.modes[role]=="copy" and (role~="MIDI_CTRL" or vf.control_tracks[reaper.GetTrackGUID(track)]==true) then
      for i=0,reaper.CountTrackMediaItems(track)-1 do
        local item=reaper.GetTrackMediaItem(track,i);
        local p=reaper.GetMediaItemInfo_Value(item,"D_POSITION");
        local e=p+reaper.GetMediaItemInfo_Value(item,"D_LENGTH")
        local take=reaper.GetActiveTake(item)
        local allowed=role~="MIDI_CTRL" or (take and reaper.TakeIsMIDI(take))
        if allowed and p<finish-0.000001 and e>start+0.000001 then
          if region_contains_range(p,e,start,finish) and p<start+length-0.000001 then
            local ok,chunk=reaper.GetItemStateChunk(item,"",false);
            if not ok then
              error("Could not read source item")
            end
            for _,key in ipairs({"GUID","IGUID","FXID","POOLEDEVTS"}) do
              chunk=chunk:gsub("(\n%s*"..key.."%s+){[^}]+}",function(prefix)
                return prefix..reaper.genGuid()
              end
              )
            end
            items[#items+1]={track=track,chunk=chunk,pos=p+offset,length=math.min(e,start+length)-p}
          end
        end
      end
    end
  end
  local limit=math.min(finish,start+length)
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do
    local ok,region,p,_,label,id,color=reaper.EnumProjectMarkers3(0,i)
    if ok and not region and p>=start and p<limit and id~=source and vf.modes.MARKERS=="copy" then
      local _,kind=reaper.GetProjExtState(0,"HORPI_SHOWENGINE_MARKER_TYPES",tostring(id));
      if vf.marker_types[tonumber(kind) or 0] then
        markers[#markers+1]={p+offset,label,color,kind}
      end
    end
  end
  -- Preserve source tempo events; override only the independently selected components.
  if vf.modes.TEMPO=="copy" or vf.modes.TEMPO=="custom" then
    for i=0,reaper.CountTempoTimeSigMarkers(0)-1 do
      local ok,p,_,_,b,n,d,linear=reaper.GetTempoTimeSigMarker(0,i)
      if ok and p>=start and p<limit then
        tempos[#tempos+1]={p+offset,b,n,d,linear,reaper.GetSetTempoTimeSigMarkerBasis(0,i,0,false)}
      end
    end
    if #tempos==0 or tempos[1][1]>pos then
      local n,d,b=reaper.TimeMap_GetTimeSigAtTime(0,start)
      table.insert(tempos,1,{pos,b,n,d,false,DATA.BPM_BASES[vf.basis] or 1})
    end
    for _,tempo in ipairs(tempos) do
      local original_basis=tempo[6] or 1
      local basis=vf.modes.BASIS=="custom" and DATA.BPM_BASES[vf.basis] or original_basis
      local value=vf.modes.TEMPO=="custom" and bpm or tempo[2]/original_basis
      tempo[2]=value*basis;
      tempo[6]=basis
      if vf.modes.METER=="custom" then
        tempo[3],tempo[4]=parse_time_signature(vf.meter)
      end
      if vf.modes.TEMPO=="custom" then
        tempo[5]=false
      end
    end
  end
  for _,role in ipairs({"TC_SMPTE","TC_MIDI","CLICK"}) do
    if vf.modes[role]=="custom" and not role_available(role) then
      import_errors.version[role]="track";
      return false
    end
  end
  validate_song_imports(import_entries(imports),pos,pos+length)
  local root=song_root(source);
  local number=1
  for _,id in ipairs(get_versions_of_song(root)) do
    number=math.max(number,song_get_version_num(id)+1)
  end
  with_song_undo("ShowEngine - New Version "..idx,function()
    local label=normalize_song_name(idx,strip_song_prefix(name))
    reaper.AddProjectMarker2(0,true,pos,pos+length,label,idx,0);
    reaper.AddProjectMarker2(0,false,pos,0,label,idx,0)
    for _,t in ipairs(tempos) do
      reaper.SetTempoTimeSigMarker(0,-1,t[1],-1,-1,t[2],t[3],t[4],t[5])
      for i=0,reaper.CountTempoTimeSigMarkers(0)-1 do
        local ok,p=reaper.GetTempoTimeSigMarker(0,i)
        if ok and math.abs(p-t[1])<0.0005 then
          reaper.GetSetTempoTimeSigMarkerBasis(0,i,t[6] or 1,true);
          break
        end
      end
    end
    for _,data in ipairs(items) do
      local item=reaper.AddMediaItemToTrack(data.track)
      if not reaper.SetItemStateChunk(item,data.chunk,false) then
        reaper.DeleteTrackMediaItem(data.track,item);
        error("Could not copy item; undo this operation")
      end
      reaper.SetMediaItemInfo_Value(item,"D_POSITION",data.pos);
      reaper.SetMediaItemInfo_Value(item,"D_LENGTH",data.length)
      reaper.SetMediaItemInfo_Value(item,"C_BEATATTACHMODE",0)
    end
    apply_song_imports(import_entries(imports),pos,pos+length)
    for _,spec in ipairs({{"TC_SMPTE",0},{"TC_MIDI",2},{"CLICK",0}}) do
      local role=spec[1]
      if vf.modes[role]=="custom" then
        local track=find_track_by_role(role)
        if not track then
          error(T("import_error")..role)
        end
        local item=insert_generator_item(track,role=="CLICK" and ACT_INSERT_CLICK_SOURCE or ACT_INSERT_TIMECODE_GEN,pos,length)
        if role~="CLICK" then
          configure_tc_item(item,tc_sec,spec[2],vf.fps)
        end
      end
    end
    for _,m in ipairs(markers) do
      local marker_id=reaper.AddProjectMarker2(0,false,m[1],0,m[2],-1,m[3])
      if m[4]~="" then
        reaper.SetProjExtState(0,"HORPI_SHOWENGINE_MARKER_TYPES",tostring(marker_id),m[4])
      end
    end
    song_set_version_meta(idx,root,number,version_note)
    set_meta(meta_key(idx,"VERSION_NAME"),trim(version_name)~="" and version_name or tostring(number))
    song_set_shared_note(idx,es_note);
    set_meta(meta_key(idx,"BPM_BASIS"),vf.basis)
    sync_song_metadata(idx,pos,strip_song_prefix(name),(custom_tc or vf.modes.TC_SMPTE=="import") and {tc=vf.tc,fps=vf.fps,has_tc=true} or nil)
  end
  )
  version_source=nil;
  edit_song_open=false;
  return true
end

-- =============================================================================
-- [12] GUI COMPONENTS: SHARED CONTROLS AND DRAWING
-- =============================================================================

-- WIDGETS

push_button_color = function(bg)
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_Button(), bg)
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_ButtonHovered(),bg)
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_ButtonActive(), bg)
  local red,green,blue=(bg>>24)&255,(bg>>16)&255,(bg>>8)&255
  local light_text=bg==C_INPUT or (red*299+green*587+blue*114)<128000
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_Text(),light_text and C_TEXT_LIGHT or C_TEXT)
end
pop_button_color = function()
  reaper.ImGui_PopStyleColor(ctx,4)
end

-- Always begin/end compact conditional scopes, even when the condition is false.
-- This keeps clicks which mutate state from unbalancing the ImGui stack.
function ui_begin_disabled(disabled)
  reaper.ImGui_BeginDisabled(ctx,not not disabled)
end
function ui_end_disabled()
  reaper.ImGui_EndDisabled(ctx)
end


-- The same selection widget serves Setup, Export and song dialogs.
function ui_choice(id,value,options,width,captions,default_index)
  local labels={}
  for i,option in ipairs(options) do labels[i]=captions and captions[i] or tostring(option) end
  reaper.ImGui_SetNextItemWidth(ctx,width or -1)
  local changed,index=reaper.ImGui_Combo(ctx,id,data_combo_idx(options,value,default_index or 0),table.concat(labels,"\0").."\0")
  return changed and options[index+1]~=nil,options[index+1] or value,index
end

function ui_timecode_input(id,value)
  local changed,edited=reaper.ImGui_InputText(ctx,id,FORMAT.timecode(value))
  if not changed then return false,value end
  -- Keep the existing project storage convention; accept both input separators.
  return true,(edited:gsub("^(%d+:%d+:%d+)%.(%d+)$","%1:%2"))
end

function ui_position_arrow(position,x,y,width,height,draw,color)
  local dx=position:find('LEFT',1,true) and -1 or position:find('RIGHT',1,true) and 1 or 0
  local dy=position:find('TOP',1,true) and -1 or 1
  local length=math.sqrt(dx*dx+dy*dy);dx=dx/length;dy=dy/length
  local cx,cy=x+width/2,y+height/2
  local radius=math.min(7,(height-4)/2)
  draw=draw or reaper.ImGui_GetWindowDrawList(ctx)
  color=color or reaper.ImGui_GetColor(ctx,reaper.ImGui_Col_Text())
  reaper.ImGui_DrawList_AddRect(draw,cx-radius-2,cy-radius-2,cx+radius+2,cy+radius+2,color,0,0,1)
  local sx,sy=cx-dx*radius*0.5,cy-dy*radius*0.5
  local ex,ey=cx+dx*radius*0.65,cy+dy*radius*0.65
  reaper.ImGui_DrawList_AddLine(draw,sx,sy,ex,ey,color,1.5)
  for _,side in ipairs({-1,1}) do
    reaper.ImGui_DrawList_AddLine(draw,ex,ey,ex-dx*4+side*dy*3,ey-dy*4-side*dx*3,color,1.5)
  end
end

function ui_position_choice(id,value,options,width)
  reaper.ImGui_SetNextItemWidth(ctx,width)
  local parent_draw=reaper.ImGui_GetWindowDrawList(ctx)
  local parent_color=reaper.ImGui_GetColor(ctx,reaper.ImGui_Col_Text())
  local popup=reaper.ImGui_BeginCombo(ctx,id,'')
  local x,y=reaper.ImGui_GetItemRectMin(ctx)
  local right,bottom=reaper.ImGui_GetItemRectMax(ctx)
  ui_position_arrow(value,x,y,math.max(10,right-x-20),bottom-y,parent_draw,parent_color)
  local changed=false
  if popup then
    for i,option in ipairs(options) do
      local pressed=reaper.ImGui_Selectable(ctx,'###position_'..i,option==value,0,0,UI_METRICS.control_height)
      local px,py=reaper.ImGui_GetItemRectMin(ctx)
      local pr,pb=reaper.ImGui_GetItemRectMax(ctx)
      ui_position_arrow(option,px,py,pr-px,pb-py)
      if pressed then value=option;changed=true end
    end
    reaper.ImGui_EndCombo(ctx)
  end
  return changed,value
end

-- One version panel is used by About and Health. Availability is data, not URL presence.
function health_draw_update_panel(id)
  local available=reaper.ImGui_GetContentRegionAvail(ctx)
  local button_w=math.max(UI_METRICS.update_button_width,reaper.ImGui_CalcTextSize(ctx,T("hc_update_action"))+12)
  local version_w=62
  local name_w=math.max(95,available-button_w-version_w-16)
  reaper.ImGui_PushStyleVar(ctx,reaper.ImGui_StyleVar_CellPadding(),2,1)
  if begin_table(id,3,name_w,version_w,button_w,{fixed=true,width=available}) then
    for _,row in ipairs(health_rows) do
      if row.category=="UPDATES" then health_draw_update_row(row,true) end
    end
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0)
    ui_begin_disabled(health_updates.running)
    btn(T(health_updates.running and "hc_update_busy" or "s_check_update").."###"..id.."_check",C_BLUE,
      math.min(name_w,math.max(button_w,reaper.ImGui_CalcTextSize(ctx,T("s_check_update"))+12)),UI_METRICS.update_row_height,health_updates_start)
    ui_end_disabled()
    reaper.ImGui_TableSetColumnIndex(ctx,2)
    local available_update=false
    for _,row in ipairs(health_rows) do
      if row.category=="UPDATES" and row.update and row.url then available_update=true end
    end
    ui_begin_disabled(not available_update or health_updates.running)
    btn(T("s_update_all").."###"..id.."_all",C_BLUE,-1,UI_METRICS.update_row_height,health_updates_open_all)
    ui_end_disabled()
    reaper.ImGui_EndTable(ctx)
  end
  reaper.ImGui_PopStyleVar(ctx)
end

function btn(label,bg,w,h,action,action_label,keep_disabled_color)
  label=label:gsub("([^#])##([^#])","%1###%2")
  local caption=label:match("^[^#]*") or label
  local multiline=caption:find("\n",1,true) and label:find("###",1,true)
  local widget=multiline and label:sub((label:find("###",1,true))) or label
  local access=live_access_for(widget)
  if access=="OFF" then
    if keep_disabled_color then
      reaper.ImGui_PushStyleVar(ctx,reaper.ImGui_StyleVar_DisabledAlpha(),1)
    end
    reaper.ImGui_BeginDisabled(ctx)
  end
  push_button_color(bg);
  local pressed=reaper.ImGui_Button(ctx,widget,w,h)
  if multiline then
    local x,y=reaper.ImGui_GetItemRectMin(ctx);
    local right,bottom=reaper.ImGui_GetItemRectMax(ctx)
    local _,line_h=reaper.ImGui_CalcTextSize(ctx,"Ag");
    local lines={}
    for line in (caption.."\n"):gmatch("(.-)\n") do
      lines[#lines+1]=line
    end
    local top=y+(bottom-y-line_h*#lines)/2
    local draw=reaper.ImGui_GetWindowDrawList(ctx)
    local color=reaper.ImGui_GetColor(ctx,reaper.ImGui_Col_Text())
    for i,line in ipairs(lines) do
      local fitted=fitted_text(line,math.max(1,right-x-6));
      local tw=reaper.ImGui_CalcTextSize(ctx,fitted)
      reaper.ImGui_DrawList_AddText(draw,x+(right-x-tw)/2,top+(i-1)*line_h,color,fitted)
    end
  end
  pop_button_color()
  if live_access_key(widget) then
    pressed=live_accept_gesture(widget,access,pressed)
  end
  if access=="OFF" then
    reaper.ImGui_EndDisabled(ctx)
    if keep_disabled_color then
      reaper.ImGui_PopStyleVar(ctx)
    end
  end
  if pressed and action then
    safe_call(action,action_label or caption)
  end
  return pressed
end

function draw_clock_mute_icon()
  local x,y=reaper.ImGui_GetItemRectMin(ctx)
  local _,bottom=reaper.ImGui_GetItemRectMax(ctx)
  local cx,cy=x+12,(y+bottom)/2
  local draw=reaper.ImGui_GetWindowDrawList(ctx)
  local c=action_color("clock_mute_icon",C_TEXT)
  reaper.ImGui_DrawList_AddRectFilled(draw,cx-5,cy-3,cx-1,cy+3,c)
  reaper.ImGui_DrawList_AddLine(draw,cx-1,cy-3,cx+3,cy-7,c,2)
  reaper.ImGui_DrawList_AddLine(draw,cx+3,cy-7,cx+3,cy+7,c,2)
  reaper.ImGui_DrawList_AddLine(draw,cx+3,cy+7,cx-1,cy+3,c,2)
  reaper.ImGui_DrawList_AddLine(draw,cx-7,cy-8,cx+7,cy+8,c,2)
  if reaper.ImGui_IsItemHovered(ctx) then reaper.ImGui_SetTooltip(ctx,T("clock_muted_tip")) end
end

function table_row_label(label,id)
  -- Static row header: visual frame without button focus, hover or click behavior.
  local width=reaper.ImGui_GetContentRegionAvail(ctx);
  local x,y=reaper.ImGui_GetCursorScreenPos(ctx)
  reaper.ImGui_Dummy(ctx,width,24)
  local draw=reaper.ImGui_GetWindowDrawList(ctx)
  reaper.ImGui_DrawList_AddRectFilled(draw,x,y,x+width,y+24,C_INPUT)
  local short=fitted_text(label,width-6);
  local tw,th=reaper.ImGui_CalcTextSize(ctx,short)
  reaper.ImGui_DrawList_AddText(draw,x+(width-tw)/2,y+(24-th)/2,C_TEXT_LIGHT,short)
end

-- Embedded runtime graphics keep this release portable as one Lua file.
function decode_asset_base64(encoded)
  local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
  local values={};
  for i=1,#alphabet do
    values[alphabet:sub(i,i)]=i-1
  end
  return (encoded:gsub("%s",""):gsub("....",function(block)
    local a,b,c,d=block:sub(1,1),block:sub(2,2),block:sub(3,3),block:sub(4,4)
    local n=(values[a]<<18)|(values[b]<<12)|((values[c] or 0)<<6)|(values[d] or 0)
    local bytes=string.char((n>>16)&255)
    if c~="=" then
      bytes=bytes..string.char((n>>8)&255)
    end
    if d~="=" then
      bytes=bytes..string.char(n&255)
    end
    return bytes
  end
  ))
end




function load_gui_assets()
  if not reaper.ImGui_CreateImageFromMem then
    return
  end
  for key,spec in pairs(DATA.ASSETS) do
    local ok,img=pcall(reaper.ImGui_CreateImageFromMem,decode_asset_base64(spec.data))
    if ok and img then
      asset_images[key]=img;
      reaper.ImGui_Attach(ctx,img)
    end
  end
end

function asset_draw(name,x,y,w,h,tint)
  local rect=DATA.ASSET_RECTS[name];
  local image=rect and asset_images[rect[1]]
  if not image then
    return false
  end
  local spec=DATA.ASSETS[rect[1]];
  local ratio=(rect[4]-rect[2])/(rect[5]-rect[3])
  local rw=math.min(w,h*ratio);
  local rh=rw/ratio;
  x=x+(w-rw)/2;
  y=y+(h-rh)/2
  reaper.ImGui_DrawList_AddImage(reaper.ImGui_GetWindowDrawList(ctx),image,x,y,x+rw,y+rh,
  rect[2]/spec.width,rect[3]/spec.height,rect[4]/spec.width,rect[5]/spec.height,tint or 0xFFFFFFFF)
  return true
end

function icon_button(id,kind,bg,w,h,action)
  local background=kind=="live" and C_BLUE or (kind=="header" or kind=="play" or kind=="stop" or kind=="load" or kind=="update") and 0x00000000 or bg
  local hit=btn("###"..id,background,w,h)
  local x,y=reaper.ImGui_GetItemRectMin(ctx)
  local right,bottom=reaper.ImGui_GetItemRectMax(ctx)
  local inset=kind=="import" and 4 or 1
  asset_draw(kind,x+inset,y+inset,right-x-inset*2,bottom-y-inset*2,(kind=="import" or kind=="live") and bg or 0xFFFFFFFF)
  if kind=="import" then
    reaper.ImGui_DrawList_AddRect(reaper.ImGui_GetWindowDrawList(ctx),x,y,right,bottom,bg,0,0,3)
  end
  if hit and action then
    safe_call(action,id)
  end
  return hit
end

function sd_bool(key)
  return tostring(setup_draft[key] or "0")=="1"
end
function sd_str(key)
  return tostring(setup_draft[key] or "")
end

function cell_checkbox(key,cell_w)
  local changed,on=io_button(key,sd_bool(key),cell_w or -1)
  if changed then
    setup_draft[key]=on and "1" or "0"
  end
  if key:match("^ENABLE_") and reaper.ImGui_IsItemHovered(ctx) then
    reaper.ImGui_SetTooltip(ctx,T("s_tip_role"))
  end
  return changed
end

function cell_input(key,width)
  if width and width>0 then
    width=math.min(width,reaper.ImGui_GetContentRegionAvail(ctx))
  end
  reaper.ImGui_SetNextItemWidth(ctx,width or 120)
  local changed,val=reaper.ImGui_InputText(ctx,"##"..key,sd_str(key))
  if changed then
    setup_draft[key]=val
  end;
  return changed
end

function cell_combo(key,options,width,captions)
  if width and width>0 then
    width=math.min(width,reaper.ImGui_GetContentRegionAvail(ctx))
  end
  local current=sd_str(key);
  local changed,selected,new_idx=ui_choice("##combo_"..key,current,options,width or 120,captions)
  if changed and options[new_idx+1] then
    if options[new_idx+1]:match("^Custom") then
      local ok,value=reaper.GetUserInputs(T("custom"),1,T("cs_click")..":",current)
      if ok and value:match("^%d+/%d+$") then
        setup_draft[key]=value
      end
    else
      setup_draft[key]=options[new_idx+1]
    end
  end;
  return changed
end

function cell_color_swatch(color_key,swatch_w)
  local raw=sd_str(color_key);
  local r,g,b=raw:match("^(%d+),(%d+),(%d+)$")
  r,g,b=tonumber(r) or 128,tonumber(g) or 128,tonumber(b) or 128
  push_button_color(col(r,g,b,255))
  local clicked=reaper.ImGui_Button(ctx,"##sw_"..color_key,swatch_w or UI_METRICS.marker_color_width,0)
  pop_button_color()
  if clicked then
    reaper.ImGui_OpenPopup(ctx,"cp_"..color_key)
  end
  if reaper.ImGui_BeginPopup(ctx,"cp_"..color_key) then
    local row_count=0
    for _,preset in ipairs(DATA.MARKER_COLOR_PRESETS) do
      local pr,pg,pb=preset[2],preset[3],preset[4]
      push_button_color(col(pr,pg,pb,255))
      if reaper.ImGui_Button(ctx,preset[1].."##cp_"..color_key.."_"..preset[1],58,0) then
        setup_draft[color_key]=string.format("%d,%d,%d",pr,pg,pb)
        reaper.ImGui_CloseCurrentPopup(ctx)
      end
      pop_button_color();
      row_count=row_count+1
      if row_count%4~=0 then
        reaper.ImGui_SameLine(ctx)
      end
    end
    reaper.ImGui_EndPopup(ctx)
  end
end

function draw_palette_preview(theme_name)
  local pal=DATA.PALETTES[theme_name] or DATA.PALETTES["Horpi"]
  for i,c in ipairs(pal) do
    push_button_color(col(c[1],c[2],c[3],255))
    local width=math.min(28,math.max(8,(reaper.ImGui_GetContentRegionAvail(ctx)-(#pal-i)*SPACING)/(#pal-i+1)))
    reaper.ImGui_Button(ctx,"##pal_"..i,width,16);
    pop_button_color()
    if i<#pal then
      reaper.ImGui_SameLine(ctx)
    end
  end
end

function header_row(cols,centered)
  local flags=reaper.ImGui_TableRowFlags_Headers and reaper.ImGui_TableRowFlags_Headers() or 0
  reaper.ImGui_TableNextRow(ctx,flags,20)
  for i,label in ipairs(cols) do
    reaper.ImGui_TableSetColumnIndex(ctx,i-1)
    if centered and centered[i] then
      local x=reaper.ImGui_GetCursorPosX(ctx)
      local available=reaper.ImGui_GetContentRegionAvail(ctx)
      for line in (tostring(label).."\n"):gmatch("([^\n]*)\n") do
        local width=reaper.ImGui_CalcTextSize(ctx,line)
        reaper.ImGui_SetCursorPosX(ctx,x+math.max(0,(available-width)/2))
        reaper.ImGui_Text(ctx,line)
      end
    else
      reaper.ImGui_TextWrapped(ctx,label)
    end
  end
end

function section_divider()
  reaper.ImGui_Dummy(ctx,0,3);
  reaper.ImGui_Separator(ctx);
  reaper.ImGui_Dummy(ctx,0,3)
end

function draw_role_mute(role,label)
  local tr=find_track_by_role(role);
  local on=tr and get_mute(tr)==0
  ui_begin_disabled(not tr)
  btn(T(label).."###mute_"..role,not tr and C_GREY or (on and C_CYAN or C_BLUE),ROW1_BTN_W,CTRL_H,function()
    set_role_unmuted(role,not on)
  end
  )
  ui_end_disabled()
end

function fitted_text(text,width)
  text=tostring(text or ""):gsub("[\r\n]"," ")
  local original=text
  while #text>0 and reaper.ImGui_CalcTextSize(ctx,text)>width do
    local p=utf8.offset(text,-1);
    text=text:sub(1,(p or 1)-1)
  end
  if text~=original then
    while #text>0 and reaper.ImGui_CalcTextSize(ctx,text.."…")>width do
      local p=utf8.offset(text,-1);
      text=text:sub(1,(p or 1)-1)
    end
    text=text.."…"
  end
  return text,original
end

function info_line(text,width,color,id)
  local short,full=fitted_text(text,width-8)
  push_button_color(color)
  reaper.ImGui_Button(ctx,short.."###"..id,width,18)
  pop_button_color()
  if short~=full and reaper.ImGui_IsItemHovered(ctx) then
    reaper.ImGui_BeginTooltip(ctx);
    reaper.ImGui_Text(ctx,full);
    reaper.ImGui_EndTooltip(ctx)
  end
end

function ui_centered_text(value,width,height,bg,id,scale)
  value=tostring(value or "")
  if bg then btn("###"..id,bg,width,height) else reaper.ImGui_Dummy(ctx,width,height) end
  local x,y=reaper.ImGui_GetItemRectMin(ctx)
  local right,bottom=reaper.ImGui_GetItemRectMax(ctx)
  local tw,th=reaper.ImGui_CalcTextSize(ctx,value)
  local factor=math.min(scale or 1.15,(width-12)/math.max(1,tw),(height-6)/math.max(1,th))
  local draw=reaper.ImGui_GetWindowDrawList(ctx)
  if reaper.ImGui_DrawList_AddTextEx and reaper.ImGui_GetFont then
    local left=x+(right-x-tw*factor)/2
    local top=y+(bottom-y-th*factor)/2
    local size=reaper.ImGui_GetFontSize(ctx)*factor
    reaper.ImGui_DrawList_AddTextEx(draw,reaper.ImGui_GetFont(ctx),size,left,top,C_TEXT_LIGHT,value)
    reaper.ImGui_DrawList_AddTextEx(draw,reaper.ImGui_GetFont(ctx),size,left+0.4,top,C_TEXT_LIGHT,value)
  else
    reaper.ImGui_DrawList_AddText(draw,x+(right-x-tw)/2,y+(bottom-y-th)/2,C_TEXT_LIGHT,value)
  end
  if reaper.ImGui_IsItemHovered(ctx) then reaper.ImGui_SetTooltip(ctx,value) end
end

function draw_show_info()
  local show={};
  for _,value in ipairs({CONFIG.SHOW_BAND_NAME,CONFIG.SHOW_VENUE,CONFIG.SHOW_DATE}) do
    if value and value~="" then
      show[#show+1]=value
    end
  end
  ui_centered_text(table.concat(show,"   /   "),ROW_W_TOTAL,30,C_BLUE,"show_details",1.15)
  local prev,current,next_song=get_show_song_context();
  local ids={prev,current,next_song}
  local x,y=reaper.ImGui_GetCursorPos(ctx);
  local go=74*(live_enabled and 1.5 or 1)
  local h=28*(live_enabled and 1.5 or 1);
  local width=(ROW_W_TOTAL-go-SPACING*3)/3
  icon_button("transport_go_stop",(reaper.GetPlayState() & 1)==1 and "stop" or "play",(reaper.GetPlayState() & 1)==1 and C_RED or C_GREEN,go,go,transport_go_stop)
  for i=1,3 do
    reaper.ImGui_SetCursorPos(ctx,x+go+SPACING+(i-1)*(width+SPACING),y+(i==2 and 0 or h/2))
    local name=ids[i] and strip_song_prefix(get_name_for_index(ids[i])) or ""
    btn(fitted_text(name,width-8).."##context_"..i,i==1 and C_PREVIOUS or (i==2 and C_CYAN or C_NEXT),width,h)

  end
  local nav=(ROW_W_TOTAL-go-SPACING*2)/2
  reaper.ImGui_SetCursorPos(ctx,x+go+SPACING,y+h*1.5+SPACING)
  btn(T("context_prev").."###context_prev",C_BLUE,nav,go-h*1.5-SPACING,prev_region);
  reaper.ImGui_SameLine(ctx)
  btn(T("context_next").."###context_next",C_BLUE,nav,go-h*1.5-SPACING,next_region)
  reaper.ImGui_SetCursorPos(ctx,x,y+go+SPACING);
  reaper.ImGui_Separator(ctx)
end

function table_span_text(text,columns,span_width)
  local available=reaper.ImGui_GetContentRegionAvail(ctx);
  local width=span_width or (available*columns+8*(columns-1))
  local x,y=reaper.ImGui_GetCursorScreenPos(ctx);
  local tw,th=reaper.ImGui_CalcTextSize(ctx,text)
  local draw=reaper.ImGui_GetWindowDrawList(ctx);
  reaper.ImGui_Dummy(ctx,1,th)
  if reaper.ImGui_DrawList_PushClipRect then
    if span_width then
      local wx,wy=reaper.ImGui_GetWindowPos(ctx);
      local ww,wh=reaper.ImGui_GetWindowSize(ctx)
      reaper.ImGui_DrawList_PushClipRect(draw,math.max(x,wx),math.max(y,wy),math.min(x+width,wx+ww),math.min(y+th,wy+wh),false)
    else
      reaper.ImGui_DrawList_PushClipRect(draw,x,y,x+width,y+th,true)
    end
  end
  local line_y=y
  for line in (tostring(text).."\n"):gmatch("([^\n]*)\n") do
    local line_w,line_h=reaper.ImGui_CalcTextSize(ctx,line)
    reaper.ImGui_DrawList_AddText(draw,x+math.max(0,(width-line_w)/2),line_y,C_TEXT_LIGHT,line)
    line_y=line_y+math.max(line_h,reaper.ImGui_GetTextLineHeight(ctx))
  end
  if reaper.ImGui_DrawList_PushClipRect then
    reaper.ImGui_DrawList_PopClipRect(draw)
  end
end

function begin_table(id,col_count,...)
  local widths={...};
  local options=type(widths[#widths])=="table" and table.remove(widths) or nil
  local flags=options and (reaper.ImGui_TableFlags_SizingFixedFit() | (options.fixed and 0 or reaper.ImGui_TableFlags_ScrollX())) or reaper.ImGui_TableFlags_SizingStretchProp()
  if options and options.scroll_y then flags=flags | reaper.ImGui_TableFlags_ScrollY() end
  if id:match("^setup_") then
    flags=flags | reaper.ImGui_TableFlags_NoSavedSettings()
  end
  local outer_w=options and (options.width or reaper.ImGui_GetContentRegionAvail(ctx)) or 0
  local inner_w=0;
  for _,width in ipairs(widths) do
    inner_w=inner_w+width+4
  end
  if not reaper.ImGui_BeginTable(ctx,id,col_count,flags,outer_w,options and options.height or 0,options and inner_w or 0) then
    return false
  end
  for _,width in ipairs(widths) do
    reaper.ImGui_TableSetupColumn(ctx,"",options and reaper.ImGui_TableColumnFlags_WidthFixed() or reaper.ImGui_TableColumnFlags_WidthStretch(),width)
  end
  return true
end

function dialog_text(label,id,value)
  reaper.ImGui_Text(ctx,label);
  reaper.ImGui_SameLine(ctx,100);
  reaper.ImGui_SetNextItemWidth(ctx,-1)
  local _,result=reaper.ImGui_InputText(ctx,"##"..id,value);
  return result
end

function compact_combo(id,value,choices,width,allow_custom)
  width=math.min(width,reaper.ImGui_GetContentRegionAvail(ctx))
  local list={};
  local selected=0
  for _,v in ipairs(choices) do
    if not v:match("^Custom") then
      list[#list+1]=v;
      if v==value then
        selected=#list-1
      end
    end
  end
  if allow_custom then
    reaper.ImGui_SetNextItemWidth(ctx,width-22)
    local _,text=reaper.ImGui_InputText(ctx,"##"..id.."_input",value);
    value=text
    reaper.ImGui_SameLine(ctx,0,0);
    reaper.ImGui_SetNextItemWidth(ctx,22)
  else
    reaper.ImGui_SetNextItemWidth(ctx,width)
  end
  local changed,index=reaper.ImGui_Combo(ctx,"##"..id.."_list",selected,table.concat(list,"\0").."\0")
  if changed and list[index+1] then
    value=list[index+1]
  end
  return value
end

function meter_input(id,value,width)
  local n,d=tostring(value):match("^([^/]*)/([^/]*)$")
  n=n or tostring(value or "");
  d=d or ""
  local invalid=not meter_values(value)
  if invalid then
    reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_FrameBg(),action_color("meter_invalid",C_RED))
  end
  local slash=reaper.ImGui_CalcTextSize(ctx,"/")
  local w=math.max(18,(width-slash-8)/2)
  reaper.ImGui_SetNextItemWidth(ctx,w);
  local _,numerator=reaper.ImGui_InputText(ctx,"##"..id.."_numerator",n)
  reaper.ImGui_SameLine(ctx,0,2);
  reaper.ImGui_Text(ctx,"/");
  reaper.ImGui_SameLine(ctx,0,2)
  reaper.ImGui_SetNextItemWidth(ctx,w);
  local _,denominator=reaper.ImGui_InputText(ctx,"##"..id.."_denominator",d)
  if invalid then
    reaper.ImGui_PopStyleColor(ctx,1)
  end

  return numerator.."/"..denominator
end

function draw_song_metrics(edit)
  local id=edit and "es" or "ns"
  if not edit then
    refresh_import_length()
  end
  if not begin_table(id.."_metrics",5,130,110,64,154,32) then
    return
  end
  reaper.ImGui_TableNextRow(ctx)
  for i,key in ipairs({"length","bpm","meter","timecode","midi"}) do
    reaper.ImGui_TableSetColumnIndex(ctx,i-1);
    reaper.ImGui_Text(ctx,T(id.."_"..key))
  end
  reaper.ImGui_TableNextRow(ctx);
  reaper.ImGui_TableSetColumnIndex(ctx,0)
  local width=reaper.ImGui_GetContentRegionAvail(ctx)
  if edit then
    reaper.ImGui_BeginDisabled(ctx);
    reaper.ImGui_SetNextItemWidth(ctx,-1)
    reaper.ImGui_InputText(ctx,"##es_length",format_duration(es_region_end-es_region_start));
    reaper.ImGui_EndDisabled(ctx)
  else
    local choices={};
    for _,v in ipairs(DATA.LENGTH_OPTIONS) do
      choices[#choices+1]=v
    end
    choices[#choices+1]=T("ns_custom_length");
    choices[#choices+1]=T("ns_import_length")
    local selected=ns_length_mode=="import" and #choices-1 or #choices-2
    if ns_length_mode=="preset" then
      for i,v in ipairs(DATA.LENGTH_OPTIONS) do
        if parse_duration(ns_len)==tonumber(v)*60 then
          selected=i-1
        end
      end
    end
    ui_begin_disabled(ns_length_mode=="import")
    local list_w=width*0.56
    reaper.ImGui_SetNextItemWidth(ctx,list_w)
    local changed,index=reaper.ImGui_Combo(ctx,"##ns_length_mode",selected,table.concat(choices,"\0").."\0")
    if changed and index<#DATA.LENGTH_OPTIONS then
      ns_length_mode="preset";
      ns_len=format_duration(tonumber(choices[index+1])*60)
    elseif changed and index==#DATA.LENGTH_OPTIONS then
      ns_length_mode="custom"
    end
    ui_end_disabled()
    reaper.ImGui_SameLine(ctx,0,3)
    ui_begin_disabled(ns_length_mode~="custom")
    reaper.ImGui_SetNextItemWidth(ctx,width-list_w-3)
    local _,length=reaper.ImGui_InputText(ctx,"##ns_length_value",ns_len)
    if ns_length_mode=="custom" then
      ns_len=length
    end
    ui_end_disabled()
  end
  reaper.ImGui_TableSetColumnIndex(ctx,1);
  width=reaper.ImGui_GetContentRegionAvail(ctx)
  local bpm_w=width*0.44
  ui_begin_disabled(edit)
  reaper.ImGui_SetNextItemWidth(ctx,bpm_w)
  local _,bpm=reaper.ImGui_InputText(ctx,"##"..id.."_bpm_input",edit and es_bpm or ns_bpm)
  ui_end_disabled()
  if not edit then
    ns_bpm=bpm;
    ns_bpm_on=true
  end
  reaper.ImGui_SameLine(ctx,0,3)
  local basis=compact_combo(id.."_basis",edit and es_basis or ns_basis,DATA.BASIS_OPTIONS,width-bpm_w-3,false)
  if edit then
    es_basis=basis
  else
    ns_basis=basis
  end
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  local meter=meter_input(id.."_meter",edit and es_ts or ns_ts,reaper.ImGui_GetContentRegionAvail(ctx))
  if edit then
    es_ts=meter
  else
    ns_ts=meter
  end
  reaper.ImGui_TableSetColumnIndex(ctx,3);
  width=reaper.ImGui_GetContentRegionAvail(ctx)
  local on=edit and es_has_tc or (not edit and ns_tc_on)
  local tc_available=on and (role_available("TC_SMPTE") or role_available("TC_MIDI"))
  ui_begin_disabled(not tc_available)
  local tc_w=width*0.60
  reaper.ImGui_SetNextItemWidth(ctx,tc_w)
  local _,tc=ui_timecode_input("##"..id.."_tc",edit and es_tc or ns_tc)
  if edit then
    es_tc=tc
  else
    ns_tc=tc
  end
  reaper.ImGui_SameLine(ctx,0,3)
  ui_begin_disabled(edit)
  local fps=compact_combo(id.."_fps",edit and es_fps or ns_fps,DATA.FPS_OPTIONS,width-tc_w-3,false)
  if not edit then
    ns_fps=fps
  end
  ui_end_disabled()
  ui_end_disabled()
  reaper.ImGui_TableSetColumnIndex(ctx,4)
  local midi_available=on and role_available("TC_MIDI")
  ui_begin_disabled(not midi_available)
  local _,midi=reaper.ImGui_Checkbox(ctx,"##"..id.."_midi",edit and es_midi_on or (not edit and ns_midi_on))
  if edit then
    es_midi_on=midi
  else
    ns_midi_on=midi
  end
  ui_end_disabled()
  reaper.ImGui_EndTable(ctx)
end

function draw_meter_feedback(value)
  if not meter_values(value) then
    reaper.ImGui_TextWrapped(ctx,T("meter_invalid_value")..tostring(value))
    reaper.ImGui_TextWrapped(ctx,T("meter_help"))
  end
end

function version_copy_toggle(role,width)
  local available=role=="TEMPO" or role=="BASIS" or role=="METER" or role=="MARKERS" or role_available(role)
  ui_begin_disabled(not available)
  local copy=vf.modes[role]=="copy"
  if btn((copy and "✓" or "").."###version_copy_"..role,copy and C_CYAN or C_INPUT,width,24) then
    local fallback=(role=="TEMPO" or role=="BASIS" or role=="METER") and "custom" or "omit"
    version_choose_mode(role,copy and fallback or "copy")
  end
  ui_end_disabled()
end

function version_import_button(role,width)
  local state=import_state(vf.imports,"version",role,true)
  local available=role_available(role)
  ui_begin_disabled(not available)
  if icon_button("version_import_"..role,"import",IMPORT_COLORS[state],width,24) then
    if choose_import(vf.imports,"version",role,true,T("version_"..role)) then
      vf.modes[role]="import"
      local longest=0
      for key,path in pairs(vf.imports) do
        if vf.modes[key]=="import" then
          longest=math.max(longest,valid_media_length(path,key) or 0)
        end
      end
      if longest>0 then
        vf.length_mode="custom";
        vf.length=format_duration(longest);
        vf.auto_length={text=vf.length,seconds=longest}
      end
    end
  end
  if reaper.ImGui_IsItemClicked(ctx,1) then
    version_choose_mode(role,"omit")
  end
  ui_end_disabled()
  import_tooltip(state,vf.imports[role])
end

function version_copy_group(roles,include_length)
  local all=not include_length or vf.length_mode=="copy"
  for _,role in ipairs(roles) do
    if role=="TEMPO" or role=="BASIS" or role=="METER" or role_available(role) then
      all=all and vf.modes[role]=="copy"
    end
  end
  if include_length then
    vf.length_mode=all and "custom" or "copy"
  end
  for _,role in ipairs(roles) do
    local mode=all and ((role=="TEMPO" or role=="BASIS" or role=="METER") and "custom" or "omit") or "copy"
    version_choose_mode(role,mode)
  end
end

function draw_version_matrix()
  local roles={"SONG","LIVE","HD_AUDIO","DRUM_STEM","VISUAL","CLICK"}
  local label_w=math.max(94,reaper.ImGui_CalcTextSize(ctx,T("version_copy_all"))+12)
  local w=(VERSION_DIALOG_W-16-label_w-SPACING*6)/6
  if begin_table("version_media",7,label_w,w,w,w,w,w,w) then
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0)
    reaper.ImGui_TextWrapped(ctx,T("version_audio_title"))
    for i,role in ipairs(roles) do
      reaper.ImGui_TableSetColumnIndex(ctx,i);
      reaper.ImGui_TextWrapped(ctx,T("version_"..role))
    end
    reaper.ImGui_TableNextRow(ctx);
    reaper.ImGui_TableSetColumnIndex(ctx,0)
    if btn(T("version_copy_all").."###version_media_copy_all",action_color("version_copy_media",C_BLUE),-1,24) then
      version_copy_group(roles,false)
    end
    for i,role in ipairs(roles) do
      reaper.ImGui_TableSetColumnIndex(ctx,i);
      version_copy_toggle(role,-1)
    end
    reaper.ImGui_TableNextRow(ctx);
    reaper.ImGui_TableSetColumnIndex(ctx,0);
    table_row_label(T("version_import"),"version_media_import")
    for i,role in ipairs(roles) do
      reaper.ImGui_TableSetColumnIndex(ctx,i);
      version_import_button(role,reaper.ImGui_GetContentRegionAvail(ctx))
    end
    reaper.ImGui_TableNextRow(ctx);
    reaper.ImGui_TableSetColumnIndex(ctx,0);
    table_row_label(T("version_generate"),"version_media_generate")
    reaper.ImGui_TableSetColumnIndex(ctx,6)
    ui_begin_disabled(not role_available("CLICK"))
    local generate=vf.modes.CLICK=="custom"
    if btn((generate and "✓" or "").."###version_generate_CLICK",generate and C_GREEN or C_INPUT,-1,24) then
      version_choose_mode("CLICK",generate and "omit" or "custom")
    end
    ui_end_disabled()
    reaper.ImGui_EndTable(ctx)
  end
  reaper.ImGui_Separator(ctx)
  local lower={"LENGTH","TC_SMPTE","TC_MIDI","TEMPO","BASIS","METER"}
  local labels={"version_length","version_TC_SMPTE","version_TC_MIDI","version_bpm","version_basis","version_meter"}
  if begin_table("version_metrics",7,label_w,w,w,w,w,w,w) then
    for row=1,5 do
      reaper.ImGui_TableNextRow(ctx);
      reaper.ImGui_TableSetColumnIndex(ctx,0)
      if row==1 then
        reaper.ImGui_TextWrapped(ctx,T("version_metrics_title"))
      elseif row==2 then
        if btn(T("version_copy_all").."###version_metrics_copy_all",action_color("version_copy_metrics",C_BLUE),-1,24) then
          version_copy_group({"TC_SMPTE","TC_MIDI","TEMPO","BASIS","METER"},true)
        end
      elseif row==3 then
        table_row_label(T("version_generate"),"version_metrics_generate")
      elseif row==4 then
        table_row_label(T("version_custom"),"version_metrics_custom")
      elseif row==5 then
        table_row_label(T("version_import"),"version_metrics_import")
      end
      for i,role in ipairs(lower) do
        reaper.ImGui_TableSetColumnIndex(ctx,i)
        local width=reaper.ImGui_GetContentRegionAvail(ctx)
        local available=role~="TC_SMPTE" and role~="TC_MIDI" or role_available(role)
        if row==4 and role=="TC_MIDI" and role_available("TC_SMPTE") and (vf.modes.TC_SMPTE=="custom" or vf.modes.TC_SMPTE=="import") then
          available=true
        end
        if row==1 then
          reaper.ImGui_TextWrapped(ctx,T(labels[i]))
        else
          ui_begin_disabled(not available)
          local mode=role=="LENGTH" and vf.length_mode or vf.modes[role]
          if row==2 then
            if role=="LENGTH" then
              if btn((mode=="copy" and "✓" or "").."###version_length_copy",mode=="copy" and C_CYAN or C_INPUT,-1,24) then
                vf.length_mode=mode=="copy" and "custom" or "copy"
              end
            else
              version_copy_toggle(role,-1)
            end
          elseif row==3 then
            if btn((mode=="custom" and "✓" or "").."###version_generate_"..role,mode=="custom" and C_GREEN or C_INPUT,-1,24) then
              if role=="LENGTH" then
                vf.length_mode="custom"
              else
                version_choose_mode(role,mode=="custom" and ((role=="TC_SMPTE" or role=="TC_MIDI") and "omit" or "copy") or "custom")
              end
            end
          elseif row==4 then
            local editable=mode=="custom" or (role=="TC_SMPTE" and mode=="import") or (role=="TC_MIDI" and (vf.modes.TC_SMPTE=="custom" or vf.modes.TC_SMPTE=="import"))
            ui_begin_disabled(not editable)
            reaper.ImGui_SetNextItemWidth(ctx,-1)
            if role=="LENGTH" then
              local _,v=reaper.ImGui_InputText(ctx,"##version_length",mode=="copy" and format_duration(version_region_length()) or vf.length);
              if mode~="copy" then
                vf.length=v
              end
            elseif role=="TC_SMPTE" then
              local _,v=ui_timecode_input("##version_tc_start",vf.tc);
              vf.tc=v
            elseif role=="TC_MIDI" then
              vf.fps=compact_combo("version_fps",vf.fps,DATA.FPS_OPTIONS,width,false)
            elseif role=="TEMPO" then
              local _,v=reaper.ImGui_InputText(ctx,"##version_bpm_input",vf.bpm);
              vf.bpm=v
            elseif role=="BASIS" then
              vf.basis=compact_combo("version_basis",vf.basis,DATA.BASIS_OPTIONS,width,false)
            else
              vf.meter=meter_input("version_meter",vf.meter,width)
            end
            ui_end_disabled()
          elseif role=="TC_SMPTE" then
            version_import_button(role,width)
          end
          ui_end_disabled()
        end
      end
    end
    reaper.ImGui_EndTable(ctx)
  end
  reaper.ImGui_Separator(ctx)
  draw_version_copy_lists()

end

function draw_version_copy_lists()
  local tracks=control_copy_tracks()
  local groups={};
  for _,group in ipairs(DATA.MARKER_GROUPS) do
    groups[#groups+1]={id=group.id,name=mg_name(group),color=marker_ui_color(group)}
  end
  -- Legacy markers without type metadata remain explicitly selectable.
  local start,finish=get_song_region_by_index(version_source);
  local _,nm,nr=reaper.CountProjectMarkers(0)
  for i=0,nm+nr-1 do
    local ok,region,p,_,_,id=reaper.EnumProjectMarkers3(0,i)
    if ok and not region and id~=version_source and p>=start and p<finish then
      local _,kind=reaper.GetProjExtState(0,"HORPI_SHOWENGINE_MARKER_TYPES",tostring(id))
      if not tonumber(kind) then
        groups[#groups+1]={id=0,name=T("version_unknown_markers")};
        break
      end
    end
  end
  if not begin_table("version_extras",2,1,1) then
    return
  end
  reaper.ImGui_TableNextRow(ctx)
  for column,role in ipairs({"MARKERS","MIDI_CTRL"}) do
    reaper.ImGui_TableSetColumnIndex(ctx,column-1)
    local entries=column==1 and groups or tracks;
    local selected=column==1 and vf.marker_types or vf.control_tracks
    local available=column==1 or role_available("MIDI_CTRL")
    ui_begin_disabled(not available)
    local changed,on=reaper.ImGui_Checkbox(ctx,T(column==1 and "version_copy_markers" or "version_copy_midi").."##version_main_"..role,vf.modes[role]=="copy")
    if changed then
      version_choose_mode(role,on and "copy" or "omit")
    end
    ui_begin_disabled(vf.modes[role]~="copy")
    local visible=reaper.ImGui_BeginChild(ctx,"version_list_"..role,0,112,0)
    if visible then
      if #entries==0 then
        reaper.ImGui_TextWrapped(ctx,T("version_no_control"))
      end
      for _,entry in ipairs(entries) do
        local key=column==1 and entry.id or entry.guid
        local label=(column==1 and (entry.id>0 and entry.id..". " or "") or entry.index..". ")..entry.name
        local width=reaper.ImGui_GetContentRegionAvail(ctx)
        local reserve=column==1 and 24 or 90
        local x,y=reaper.ImGui_GetCursorPos(ctx)
        local changed,value=reaper.ImGui_Checkbox(ctx,fitted_text(label,width-28-reserve).."##version_select_"..role.."_"..key,selected[key]==true)
        if changed then
          selected[key]=value
        end
        local next_y=reaper.ImGui_GetCursorPosY(ctx)
        reaper.ImGui_SetCursorPos(ctx,x+width-reserve,y)
        if column==1 then
          local sx,sy=reaper.ImGui_GetCursorScreenPos(ctx)
          reaper.ImGui_DrawList_AddRectFilled(reaper.ImGui_GetWindowDrawList(ctx),sx,sy+3,sx+16,sy+15,entry.color or C_GREY)
          reaper.ImGui_Dummy(ctx,16,18)
        else
          local ch,note=control_mapper_values(entry.track)
          reaper.ImGui_Text(ctx,"CH "..FORMAT.integer(ch).." / "..FORMAT.integer(note))
        end
        reaper.ImGui_SetCursorPos(ctx,x,next_y);
        reaper.ImGui_Dummy(ctx,0,0)
        if reaper.ImGui_IsItemHovered(ctx) then
          reaper.ImGui_BeginTooltip(ctx);
          reaper.ImGui_Text(ctx,label);
          reaper.ImGui_EndTooltip(ctx)
        end
      end
      reaper.ImGui_EndChild(ctx)
    end
    local width=(reaper.ImGui_GetContentRegionAvail(ctx)-SPACING)/2
    if btn(T("version_select_all").."###version_all_"..role,C_BLUE,width,22) then
      for _,entry in ipairs(entries) do
        selected[column==1 and entry.id or entry.guid]=true
      end
    end
    reaper.ImGui_SameLine(ctx)
    if btn(T("version_select_none").."###version_none_"..role,C_BLUE,width,22) then
      for _,entry in ipairs(entries) do
        selected[column==1 and entry.id or entry.guid]=false
      end
    end
    ui_end_disabled()
    ui_end_disabled()
  end
  reaper.ImGui_EndTable(ctx)
end

function draw_version_fields()
  local line=reaper.ImGui_GetTextLineHeight(ctx)
  local compact=false;
  local height=700
  if reaper.ImGui_GetMainViewport and reaper.ImGui_Viewport_GetWorkSize then
    local _,h=reaper.ImGui_Viewport_GetWorkSize(reaper.ImGui_GetMainViewport(ctx));
    height=h;
    compact=h<700
  end
  local visible=true
  if compact then
    visible=reaper.ImGui_BeginChild(ctx,"version_content",0,math.max(160,height-130),0)
  end
  if visible then
    ui_centered_text(es_name,reaper.ImGui_GetContentRegionAvail(ctx),30,nil,"version_song_name",1.15)
    es_note=dialog_text(T("version_general_note"),"version_general_note",es_note)
    version_name=dialog_text(T("version_name"),"version_name",version_name)
    version_note=dialog_text(T("version_version_note"),"version_note",version_note)
    draw_version_matrix()
    if vf.modes.METER=="custom" then
      draw_meter_feedback(vf.meter)
    end
    if vf.modes.TC_SMPTE=="import" then
      reaper.ImGui_TextWrapped(ctx,T("version_tc_import_tip"))
    end
    if compact then
      reaper.ImGui_EndChild(ctx)
    end
  end
  local width=(VERSION_DIALOG_W-16-SPACING)/2
  local invalid_meter=vf.modes.METER=="custom" and not meter_values(vf.meter)
  ui_begin_disabled(invalid_meter)
  btn(T("version_create").."###version_create",action_color("version_create",C_GREEN),width,24,create_song_version);
  reaper.ImGui_SameLine(ctx)
  ui_end_disabled()
  btn(T("version_cancel").."###version_cancel",action_color("version_cancel",C_RED),width,24,function()
    version_source=nil
  end
  )
end

function import_state(selection,scope,role,on)
  if not on then
    return "disabled"
  end
  if not role_enabled(role) or not find_track_by_role(role) then
    return "track"
  end
  local issue=import_errors[scope][role]
  if issue then
    return type(issue)=="string" and issue or "unsupported"
  end
  local path=selection[role]
  if not path then
    return "empty"
  end
  local media,reason=inspect_media(path,role)
  return media and "ok" or reason or "unsupported"
end

function choose_import(selection,scope,role,on,label)
  if not on then
    import_errors[scope][role]="disabled";
    return false
  end
  if not role_enabled(role) or not find_track_by_role(role) then
    import_errors[scope][role]="track";
    return false
  end
  local input_key=(role=="TC_SMPTE" or role=="TC_MIDI") and "INPUT_TC" or role=="MIDI_CTRL" and "INPUT_MIDI" or role=="VISUAL" and "INPUT_VIDEO" or "INPUT_AUDIO"
  local file=browse_file(label,input_key)
  if not file or file=="" then
    return false
  end
  if scope=="ns" then
    ns_split_issues[role]=nil
  end
  local media,reason=inspect_media(file,role)
  if not media then
    import_errors[scope][role]=reason or "unsupported";
    return false
  end
  selection[role]=file;
  import_errors[scope][role]=nil;
  return true
end

function import_tooltip(state,path)
  if reaper.ImGui_IsItemHovered(ctx) then
    reaper.ImGui_BeginTooltip(ctx);
    reaper.ImGui_Text(ctx,T("import_state_"..state))
    if path then
      reaper.ImGui_Text(ctx,path)
    end
    reaper.ImGui_EndTooltip(ctx)
  end
end

function draw_import_matrix(selection,edit)
  local width=(DIALOG_W-16-SPACING*6)/7;
  local prefix=edit and "es" or "ns"
  for row=1,3 do
    for i,role in ipairs(DATA.IMPORT_ROLES) do
      local track=find_track_by_role(role);
      local generated=role=="TC_SMPTE" or role=="CLICK"
      local on=role_enabled(role)
      if role=="TC_SMPTE" then
        on=edit and es_has_tc or not edit and ns_tc_on
      elseif role=="CLICK" then
        on=edit and es_has_click or not edit and ns_click_on
      end
      local id=prefix.."_"..role
      local available=role_available(role)
      ui_begin_disabled(row~=1 and not available)
      if row==1 then
        btn(T(prefix.."_import_"..role).."###name_"..id,C_INPUT,width,20)
      elseif row==2 then
        if btn((on and "✓" or "").."###state_"..id,selection[role] and C_GREY or (track and (on and C_GREEN or C_RED) or C_YELL),width,22) and generated then
          if role=="TC_SMPTE" then
            if edit then
              es_has_tc=not on
            else
              ns_tc_on=not on
            end
          else
            if edit then
              es_has_click=not on
            else
              ns_click_on=not on
            end
          end
          if import_errors[prefix][role]=="disabled" then
            import_errors[prefix][role]=nil
          end
        end
      else
        local effective,split=new_song_import_selection()
        local linked=not edit and split and role=="TC_SMPTE"
        local state=import_state(selection,prefix,role,on)
        if generated and not on then
          state="empty"
        end
        ui_begin_disabled(linked)
        if icon_button("import_"..id,"import",linked and C_CYAN or IMPORT_COLORS[state],width,UI_METRICS.control_height) then
          choose_import(selection,prefix,role,on,T(prefix.."_import_"..role))
        end
        if reaper.ImGui_IsItemClicked(ctx,1) then
          selection[role]=nil;
          import_errors[prefix][role]=nil
        end
        ui_end_disabled()
        import_tooltip(state,linked and effective.HD_AUDIO or selection[role])
      end
      ui_end_disabled()
      if i<#DATA.IMPORT_ROLES then
        reaper.ImGui_SameLine(ctx)
      end
    end
  end
  if not edit then
    local _,split=new_song_import_selection();
    if split then
      reaper.ImGui_TextWrapped(ctx,T("split_hd_link"))
    end
  end
  if selection.TC_SMPTE then
    reaper.ImGui_TextWrapped(ctx,T(prefix.."_tc_import_tip"))
  end
end

function control_setup_input(row,key,id,width)
  reaper.ImGui_SetNextItemWidth(ctx,width)
  local disabled=(key=='NOTE' or key=='CHANNEL') and not control_setup_parameter_editable(row.track,key)
  ui_begin_disabled(disabled)
  local changed,value=reaper.ImGui_InputText(ctx,'##'..id,row[key] or '')
  ui_end_disabled()
  if changed then
    control_setup_set(row,key,value)
  end
end

function control_setup_combo(row,key,id,options,width,captions)
  local disabled=key=='OUTPUT' and row.track and not control_setup_output_editable(row.track)
  ui_begin_disabled(disabled)
  local labels={}
  for i,option in ipairs(options) do
    labels[i]=captions and captions[i] or (option=='' and T('s_keep') or option)
  end
  local changed,value=ui_choice('##'..id,row[key] or '',options,width,labels,-1)
  ui_end_disabled()
  if changed then
    control_setup_set(row,key,value)
  end
end

function setup_output_cell(key,kind,width)
  local current=sd_str(key);
  local options,captions=setup_route_options(current,kind)
  local index=data_combo_idx(options,current,-1)
  reaper.ImGui_SetNextItemWidth(ctx,width)
  local changed,new_index=reaper.ImGui_Combo(ctx,'##combo_'..key,index,table.concat(captions,'\0')..'\0')
  if changed and options[new_index+1] then
    setup_draft[key]=options[new_index+1]
  end
  if index<0 and reaper.ImGui_IsItemHovered(ctx) then
    reaper.ImGui_SetTooltip(ctx,T('s_output_unavailable')..': '..current)
  end
end

function setup_master_cell(role,track,width)
  local value=SETUP_RUNTIME.master_changes[role.key]
  if value==nil then
    value=track~=nil and reaper.GetMediaTrackInfo_Value(track,"B_MAINSEND")==1
  end
  ui_begin_disabled(not track)
  local changed,on=io_button("setup_master_"..role.key,value,width)
  ui_end_disabled()
  if changed and track then
    SETUP_RUNTIME.master_changes[role.key]=on
  end
end

function setup_marker_shortcut_cell(id,key,width)
  local command=SETUP_RUNTIME.action_ids[id];
  local description=''
  if command and reaper.SectionFromUniqueID and reaper.CountActionShortcuts then
    local section=reaper.SectionFromUniqueID(0);
    local labels={}
    for index=0,reaper.CountActionShortcuts(section,command)-1 do
      local ok,label=reaper.GetActionShortcutDesc(section,command,index,'')
      if ok then
        labels[#labels+1]=label
      end
    end
    description=table.concat(labels,' / ')
  end
  -- Same button component as other setup pickers; no inert read-only input.
  btn((description~='' and description or T('s_set_shortcut'))..'###'..key,C_INPUT,width,reaper.ImGui_GetFrameHeight(ctx),function()
    SETUP_RUNTIME.shortcut_pending=id
  end
  )
  if reaper.ImGui_IsItemHovered(ctx) then
    reaper.ImGui_SetTooltip(ctx,SETUP_RUNTIME.action_error or T('s_hotkey_reaper'))
  end
end

function setup_marker_name_cell(group,width)
  local key='MARKER_SETUP_NAME_'..group.key
  local locked=group.key~='CUSTOM' and not sd_bool('MARKER_NAMES_UNLOCKED')
  reaper.ImGui_SetNextItemWidth(ctx,width)
  ui_begin_disabled(locked)
  local changed,value=reaper.ImGui_InputTextWithHint(ctx,'##'..key,mg_name(group),sd_str(key))
  if changed then
    setup_draft[key]=value
  end
  ui_end_disabled()
end

function control_setup_type_cell(row,width)
  local options={''};
  for _,name in ipairs(CONTROL_SETUP.types) do
    options[#options+1]=name
  end;
  options[#options+1]='+'
  local id='control_type_'..row.guid;
  reaper.ImGui_SetNextItemWidth(ctx,width)
  local changed,index=reaper.ImGui_Combo(ctx,'##'..id,data_combo_idx(options,row.PYRO_TYPE),table.concat(options,'\0')..'\0')
  if changed then
    if options[index+1]=='+' then
      CONTROL_SETUP.type_inputs[row.guid]='';
      reaper.ImGui_OpenPopup(ctx,id)
    else
      control_setup_set(row,'PYRO_TYPE',options[index+1])
    end
  end
  if reaper.ImGui_BeginPopup(ctx,id,0) then
    reaper.ImGui_SetNextItemWidth(ctx,220)
    local edited,value=reaper.ImGui_InputTextWithHint(ctx,'##new_type',T('s_name'),CONTROL_SETUP.type_inputs[row.guid] or '')
    if edited then
      CONTROL_SETUP.type_inputs[row.guid]=value
    end
    btn(T('s_control_type_add')..'###add_type',C_BLUE,100,UI_METRICS.control_height,function()
      if control_setup_add_type(row,CONTROL_SETUP.type_inputs[row.guid] or '') then
        reaper.ImGui_CloseCurrentPopup(ctx)
      end
    end
    )
    reaper.ImGui_SameLine(ctx)
    btn(T('version_cancel')..'###cancel_type',C_BLUE,100,UI_METRICS.control_height,function()
      reaper.ImGui_CloseCurrentPopup(ctx)
    end
    )
    reaper.ImGui_EndPopup(ctx)
  end
end

function export_profile_toggle(kind,key,width)
  local p=export_profile(kind);
  local on=p[key]=='1'
  if key=='ORDER' then
    on=kind~='CONTROL'
  elseif not export_field_applicable(kind,key) then
    on=false
  end
  local caption=key=='SONG_SLICE' and T('ex_by_song') or key=='TYPE_SLICE' and T('ex_by_type') or T(on and 'ex_on' or 'ex_off')
  if not export_field_applicable(kind,key) and key~='ORDER' then
    caption=T('ex_off')
  end
  if btn(caption..'###export_'..kind..'_'..key,on and C_CYAN or C_BLUE,width,UI_METRICS.control_height) then
    export_set_option('EXPORT_'..kind..'_'..key,on and '0' or '1');
    export_message=''
  end
end

function export_profile_combo(kind,key,options,width,labels)
  local p=export_profile(kind);
  if key=='INFO_POS' and export_field_applicable(kind,key) then
    local changed,value=ui_position_choice('##export_'..kind..'_'..key,p[key],options,width)
    if changed then export_set_option('EXPORT_'..kind..'_'..key,value);export_message='' end
    return
  end
  local names={}
  if not export_field_applicable(kind,key) then
    options={'0'};
    labels={T('ex_off')};
    p[key]='0'
  end
  for i,v in ipairs(options) do
    names[i]=labels and labels[i] or v
  end
  reaper.ImGui_SetNextItemWidth(ctx,width)
  local changed,index=reaper.ImGui_Combo(ctx,'##export_'..kind..'_'..key,data_combo_idx(options,p[key]),table.concat(names,'\0')..'\0')
  if changed then
    export_set_option('EXPORT_'..kind..'_'..key,options[index+1]);
    export_message=''
  end
end

function status_icon_button()
  local pressed=btn("###health",C_BLUE,HDR_ICON_H,HDR_ICON_H)
  local x,y=reaper.ImGui_GetItemRectMin(ctx);
  local r,b=reaper.ImGui_GetItemRectMax(ctx)
  local draw=reaper.ImGui_GetWindowDrawList(ctx);
  local color=status_level>1 and C_RED or (status_level==1 and C_YELL or C_GREEN)
  local cx,cy=(x+r)/2,(y+b)/2;
  local size=math.min(r-x,b-y)*0.27
  if status_level==0 then
    reaper.ImGui_DrawList_AddLine(draw,cx-size,cy,cx-size*0.25,cy+size*0.6,color,2.5)
    reaper.ImGui_DrawList_AddLine(draw,cx-size*0.25,cy+size*0.6,cx+size,cy-size*0.7,color,2.5)
  else
    if status_level==1 then
      reaper.ImGui_DrawList_AddLine(draw,cx-size,cy+size,cx,cy-size,color,2)
      reaper.ImGui_DrawList_AddLine(draw,cx,cy-size,cx+size,cy+size,color,2)
      reaper.ImGui_DrawList_AddLine(draw,cx-size,cy+size,cx+size,cy+size,color,2)
    else
      reaper.ImGui_DrawList_AddRect(draw,cx-size,cy-size,cx+size,cy+size,color,3,0,2)
    end
    reaper.ImGui_DrawList_AddRectFilled(draw,cx-1.5,cy-size*0.5,cx+1.5,cy+size*0.25,color)
    reaper.ImGui_DrawList_AddRectFilled(draw,cx-1.5,cy+size*0.5,cx+1.5,cy+size*0.8,color)
  end
  if pressed then
    safe_call(run_health_check_report,T("hc_title"))
  end
end

-- SETUP WIDGETS

function io_button(id,on,width)
  if btn(T(on and "ex_on" or "ex_off").."###"..id,on and C_CYAN or C_BLUE,width or 72,UI_METRICS.control_height) then
    return true,not on
  end
  return false,on
end

function setup_future(kind,id,value,options,width)
  reaper.ImGui_BeginDisabled(ctx)
  if kind=="io" then
    io_button(id,value==true or value=="1",width or 72)
  elseif kind=="combo" then
    reaper.ImGui_SetNextItemWidth(ctx,width or 120)
    local captions={};
    for i,option in ipairs(options) do
      captions[i]=option=="" and T("ex_off") or (TEXTS["s_option_"..option] and T("s_option_"..option) or option:gsub(" ",""))
    end
    reaper.ImGui_Combo(ctx,"##"..id,data_combo_idx(options,tostring(value or "")),table.concat(captions,"\0").."\0")
  else
    reaper.ImGui_SetNextItemWidth(ctx,width or 120)
    reaper.ImGui_InputText(ctx,"##"..id,tostring(value or ""))
  end
  reaper.ImGui_EndDisabled(ctx)
  if reaper.ImGui_IsItemHovered(ctx,reaper.ImGui_HoveredFlags_AllowWhenDisabled()) then
    reaper.ImGui_SetTooltip(ctx,T("s_tip_future"))
  end
end

function setup_fields(id,rows,layout)
  local label_w=80
  for _,row in ipairs(rows) do
    label_w=math.max(label_w,reaper.ImGui_CalcTextSize(ctx,T(row[1]))+8)
  end
  local avail=reaper.ImGui_GetContentRegionAvail(ctx)
  local control_w=110
  for _,row in ipairs(rows) do
    if row[3]=="combo" then
      for _,option in ipairs(row.options or {}) do
        local caption=TEXTS["s_option_"..option] and T("s_option_"..option) or option
        control_w=math.max(control_w,reaper.ImGui_CalcTextSize(ctx,caption)+30)
      end
    end
  end
  control_w=layout and layout.control_width or math.min(control_w,math.max(110,avail-100))
  label_w=layout and layout.label_width or math.min(label_w,avail-control_w-8)
  if not begin_table(id,2,label_w,control_w,{fixed=true,width=math.min(avail,label_w+control_w+8)}) then
    return
  end
  for i,row in ipairs(rows) do
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0);
    reaper.ImGui_TextWrapped(ctx,T(row[1]))
    reaper.ImGui_TableSetColumnIndex(ctx,1)
    local key,kind=row[2],row[3] or "input"
    local width=math.min(row.width or control_w,reaper.ImGui_GetContentRegionAvail(ctx))
    if row.pending then
      setup_future(kind,id.."_pending_"..i,row.value,row.options,kind=="io" and (layout and layout.io_width or setup_io_width(false)) or width)
    elseif kind=="combo" then
      local captions={};
      for n,option in ipairs(row.options) do
        captions[n]=TEXTS["s_option_"..option] and T("s_option_"..option) or option
      end
      cell_combo(key,row.options,width,captions)
    elseif kind=="io" then
      cell_checkbox(key,layout and layout.io_width or setup_io_width(false))
    elseif kind=="palette" then
      draw_palette_preview(sd_str(key))
    elseif kind=="hide" then
      local changed,on=io_button(key,not sd_bool(key),layout and layout.io_width or setup_io_width(false))
      if changed then
        setup_draft[key]=on and "0" or "1"
      end
    elseif kind=="meter" then
      setup_draft[key]=meter_input("setup_"..key,sd_str(key),width)
    else
      cell_input(key,width)
    end
    if row.tip and reaper.ImGui_IsItemHovered(ctx,reaper.ImGui_HoveredFlags_AllowWhenDisabled()) then
      reaper.ImGui_SetTooltip(ctx,T(row.tip))
    end
  end
  reaper.ImGui_EndTable(ctx)
end

function setup_preset_cell(row,key,width)
  local values={};
  for role,mute in sd_str(key):gmatch("([%w_]+)=([01])") do
    values[role]=tonumber(mute)
  end
  local tr=find_track_by_role(row.key);
  local mute=values[row.key]
  if mute==nil then
    mute=key=="LIVE_MUTES" and tr and get_mute(tr) or 1
  end
  local changed,on=setup_mute_button("setup_"..key.."_"..row.key,mute==0,width or 64)
  if changed then
    for _,role in ipairs(DATA.TRACK_ROLE_ROWS) do
      if values[role.key]==nil then
        local track=find_track_by_role(role.key);
        values[role.key]=track and get_mute(track) or 1
      end
    end
    values[row.key]=on and 0 or 1
    if on and row.key=="SONG" then
      values.LIVE=1
    elseif on and row.key=="LIVE" then
      values.SONG=1
    end
    local entries={};
    for _,role in ipairs(DATA.TRACK_ROLE_ROWS) do
      entries[#entries+1]=role.key.."="..values[role.key]
    end
    setup_draft[key]=table.concat(entries,",")
  end
end

function setup_pin_cell(row,width)
  local tr=find_track_by_role(row.key)
  if not tr then
    setup_future("io","setup_pin_"..row.key,false,nil,width or 60);
    return
  end
  local guid=reaper.GetTrackGUID(tr);
  local selected={}
  for id in sd_str("CLEAN_PINS"):gmatch("{[^}]+}") do
    selected[id]=true
  end
  local changed,on=io_button("setup_pin_"..row.key,selected[guid]==true,width or 60)
  if reaper.ImGui_IsItemHovered(ctx) then
    reaper.ImGui_SetTooltip(ctx,T("s_tip_pin"))
  end
  if changed then
    selected[guid]=on or nil;
    local ids={}
    for n=0,reaper.CountTracks(0)-1 do
      local id=reaper.GetTrackGUID(reaper.GetTrack(0,n));
      if selected[id] then
        ids[#ids+1]=id
      end
    end
    setup_draft.CLEAN_PINS=table.concat(ids,",");
    setup_draft.CLEAN_PINS_SET="1"
  end
end

function setup_role_height(rows,reserve,header_height)
  local _,available=reaper.ImGui_GetContentRegionAvail(ctx)
  return math.min(rows*30+(header_height or 78),math.max(120,available-(reserve or 0)))
end

function setup_group_headers(groups,widths)
  reaper.ImGui_TableNextRow(ctx,reaper.ImGui_TableRowFlags_Headers(),22)
  local marks={}
  for _,group in ipairs(groups) do
    reaper.ImGui_TableSetColumnIndex(ctx,group[2])
    local width=0;
    for i=group[2]+1,group[2]+group[3] do
      width=width+widths[i]+4
    end
    local x,y=reaper.ImGui_GetCursorScreenPos(ctx)
    marks[#marks+1]={x=x,y=y,width=width-4,label=group[1]}
    reaper.ImGui_Dummy(ctx,1,18)
  end
  return marks
end

function setup_header_boundaries(marks)
  -- Draw spanning titles after the individual header cells, whose backgrounds
  -- would otherwise cover text drawn from an earlier column's draw channel.
  local _,bottom=reaper.ImGui_GetItemRectMax(ctx)
  local draw=reaper.ImGui_GetWindowDrawList(ctx)
  local wx,wy=reaper.ImGui_GetWindowPos(ctx)
  local ww,wh=reaper.ImGui_GetWindowSize(ctx)
  reaper.ImGui_DrawList_PushClipRect(draw,wx,wy,wx+ww,wy+wh,false)
  for n,mark in ipairs(marks) do
    local tw=reaper.ImGui_CalcTextSize(ctx,mark.label)
    reaper.ImGui_DrawList_AddText(draw,mark.x+math.max(0,(mark.width-tw)/2),mark.y,C_TEXT_LIGHT,mark.label)
    if n>1 then
      reaper.ImGui_DrawList_AddLine(draw,mark.x-2,mark.y-2,mark.x-2,bottom+4,action_color("table_divider",C_GREY),1)
    end
  end
  reaper.ImGui_DrawList_PopClipRect(draw)
end

function setup_io_width(mute)
  local labels=mute and {T("s_muted"),T("s_unmuted")} or {T("ex_on"),T("ex_off")}
  local width=mute and 48 or 36
  for _,label in ipairs(labels) do
    width=math.max(width,reaper.ImGui_CalcTextSize(ctx,label)+8)
  end
  return math.ceil(width)
end

function setup_mute_button(id,unmuted,width)
  local state=T(unmuted and "s_unmuted" or "s_muted")
  local clicked=btn(state.."###"..id,unmuted and C_CYAN or C_BLUE,width or 64,UI_METRICS.control_height)
  if reaper.ImGui_IsItemHovered(ctx) then
    reaper.ImGui_SetTooltip(ctx,T(unmuted and "s_click_mute" or "s_click_unmute"))
  end
  if clicked then
    return true,not unmuted
  end
  return false,unmuted
end

function setup_time_input(key,kind)
  if setup_inputs[key]==nil then
    local current=sd_str(key)
    setup_inputs[key]=kind=="duration" and setup_duration_display(current) or (kind=="tc" and FORMAT.timecode(current) or (kind=="bpm" and FORMAT.bpm(current) or current))
  end
  local invalid=setup_validation_attempted and setup_input_errors[key]
  if invalid then
    reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_FrameBg(),C_RED)
  end
  reaper.ImGui_SetNextItemWidth(ctx,-1)
  local changed,value=reaper.ImGui_InputTextWithHint(ctx,"##setup_value_"..key,kind=="bpm" and "120.000" or T(kind=="tc" and "s_tc_format" or "s_duration_format"),setup_inputs[key])
  if invalid then
    reaper.ImGui_PopStyleColor(ctx)
  end
  if changed then
    setup_inputs[key]=value;
    local parsed=setup_value_parse(value,kind);
    setup_input_errors[key]=parsed==nil
    if parsed then
      setup_draft[key]=parsed
    end
  end
  if reaper.ImGui_IsItemHovered(ctx) then
    reaper.ImGui_SetTooltip(ctx,T(kind=="bpm" and "s_bpm_format" or (kind=="tc" and "s_tc_format" or "s_duration_format")))
  end
end

function draw_setup_tabs()
  for _,category in ipairs(DATA.SETUP_CATEGORIES) do
    if category.key==setup_category and #category.pages>1 then
      local width=100
      for i,page in ipairs(category.pages) do
        btn(T(page[2]).."###setup_tab_"..page[1],setup_page==page[1] and C_CYAN or C_BLUE,width,36,function()
          setup_select_page(page[1])
        end
        )
        if i<#category.pages then
          reaper.ImGui_SameLine(ctx)
        end
      end
      section_divider()
    end
  end
end

-- =============================================================================
-- [13] GUI PAGES AND DIALOGS
-- =============================================================================

-- SETLIST MANAGER

function manager_input_text(key,hint,value,width,suffix)
  local invalid=manager.validation_attempted and manager.errors[key]
  local color=invalid and action_color("manager_invalid",C_RED) or C_INPUT
  local suffix_w=suffix and reaper.ImGui_CalcTextSize(ctx,suffix)+12 or 0
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_FrameBg(),color)
  reaper.ImGui_SetNextItemWidth(ctx,width-suffix_w)
  local changed,result=reaper.ImGui_InputTextWithHint(ctx,"##manager_"..key,hint,value)
  reaper.ImGui_PopStyleColor(ctx)
  if suffix then
    local _,top=reaper.ImGui_GetItemRectMin(ctx);
    local right,bottom=reaper.ImGui_GetItemRectMax(ctx)
    local draw=reaper.ImGui_GetWindowDrawList(ctx);
    local _,text_h=reaper.ImGui_CalcTextSize(ctx,"Ag")
    reaper.ImGui_DrawList_AddRectFilled(draw,right,top,right+suffix_w,bottom,color)
    reaper.ImGui_DrawList_AddText(draw,right+6,top+(bottom-top-text_h)/2,C_TEXT_LIGHT,suffix)
  end
  return changed,result
end

function manager_preview_field(text,width,color,id,reserve,height)
  btn("###"..id,color,width,height or 20)
  local left,top=reaper.ImGui_GetItemRectMin(ctx);
  local _,bottom=reaper.ImGui_GetItemRectMax(ctx)
  local fitted=fitted_text(text,width-6-(reserve or 0));
  local _,height=reaper.ImGui_CalcTextSize(ctx,fitted)
  reaper.ImGui_DrawList_AddText(reaper.ImGui_GetWindowDrawList(ctx),left+3,top+(bottom-top-height)/2,reaper.ImGui_GetColor(ctx,reaper.ImGui_Col_Text()),fitted)
end

function manager_labeled_input(key,label,value,width,suffix)
  local x,y=reaper.ImGui_GetCursorPos(ctx);
  local sx,sy=reaper.ImGui_GetCursorScreenPos(ctx)
  local prefix=label..": ";
  local pw=reaper.ImGui_CalcTextSize(ctx,prefix)+6
  reaper.ImGui_SetCursorPos(ctx,x+pw,y)
  local changed,result=manager_input_text(key,label,value,math.max(25,width-pw),suffix)
  local _,top=reaper.ImGui_GetItemRectMin(ctx);
  local _,bottom=reaper.ImGui_GetItemRectMax(ctx)
  local invalid=manager.validation_attempted and manager.errors[key]
  local color=invalid and action_color("manager_invalid",C_RED) or C_INPUT
  local draw=reaper.ImGui_GetWindowDrawList(ctx)
  reaper.ImGui_DrawList_AddRectFilled(draw,sx,top,sx+pw,bottom,color)
  local _,th=reaper.ImGui_CalcTextSize(ctx,prefix)
  reaper.ImGui_DrawList_AddText(draw,sx+3,top+(bottom-top-th)/2,reaper.ImGui_GetColor(ctx,reaper.ImGui_Col_Text()),prefix)
  return changed,result
end

function calendar_button(id,height)
  local pressed=btn("###"..id,C_BLUE,height or 21,height or 20)
  local x,y=reaper.ImGui_GetItemRectMin(ctx);
  local r,b=reaper.ImGui_GetItemRectMax(ctx)
  local draw=reaper.ImGui_GetWindowDrawList(ctx)
  reaper.ImGui_DrawList_AddRect(draw,x+4,y+4,r-4,b-3,C_TEXT,0,0,1)
  reaper.ImGui_DrawList_AddLine(draw,x+4,y+8,r-4,y+8,C_TEXT,1)
  reaper.ImGui_DrawList_AddLine(draw,x+7,y+2,x+7,y+6,C_TEXT,1)
  reaper.ImGui_DrawList_AddLine(draw,r-7,y+2,r-7,y+6,C_TEXT,1)
  for row=0,1 do
    for col=0,2 do
      reaper.ImGui_DrawList_AddRectFilled(draw,x+6+col*3,y+10+row*3,x+7+col*3,y+11+row*3,C_TEXT)
    end
  end
  return pressed
end

function manager_date_widget(key,value,width,label,height)
  local changed,result=false,value
  local x,y=reaper.ImGui_GetCursorPos(ctx)
  local calendar_w=height or 21
  local invalid=manager.validation_attempted and manager.errors[key]
  local caption=(label and label..": " or "")..(value~="" and value or T("manager_date"))
  manager_preview_field(caption,math.max(20,width-calendar_w-3),invalid and C_RED or C_INPUT,"date_value_"..key,nil,height)
  reaper.ImGui_SetCursorPos(ctx,x+width-calendar_w,y)
  if calendar_button("calendar_"..key,height) then
    manager.calendar=manager.calendar or {}
    local yy,mm,dd=manager_date_parts(value)
    manager.calendar[key]={y=tonumber(yy) or 0,m=tonumber(mm) or 0,d=tonumber(dd) or 0}
    reaper.ImGui_OpenPopup(ctx,"calendar_"..key)
  end
  local right,top=reaper.ImGui_GetItemRectMax(ctx)
  local popup_x,popup_y=right-300,top+2
  if reaper.ImGui_GetMainViewport and reaper.ImGui_Viewport_GetWorkPos then
    local viewport=reaper.ImGui_GetMainViewport(ctx);
    local vx,vy=reaper.ImGui_Viewport_GetWorkPos(viewport);
    local vw,vh=reaper.ImGui_Viewport_GetWorkSize(viewport)
    if type(vx)=="number" and type(vy)=="number" and type(vw)=="number" and type(vh)=="number" then
      popup_x=math.max(vx,math.min(popup_x,vx+vw-300));
      popup_y=math.max(vy,math.min(popup_y,vy+vh-210))
    end
  end
  reaper.ImGui_SetNextWindowPos(ctx,popup_x,popup_y,reaper.ImGui_Cond_Always())
  reaper.ImGui_SetNextWindowSize(ctx,300,0,reaper.ImGui_Cond_Always())
  if reaper.ImGui_BeginPopup(ctx,"calendar_"..key,0) then
    manager.calendar=manager.calendar or {}
    if not manager.calendar[key] or manager.calendar[key].y==nil then
      local yy,mm,dd=manager_date_parts(value);
      manager.calendar[key]={y=tonumber(yy) or 0,m=tonumber(mm) or 0,d=tonumber(dd) or 0}
    end
    local state=manager.calendar[key]
    reaper.ImGui_Text(ctx,T("manager_date_choose"))

    local labels={T("manager_year"),T("manager_month"),T("manager_day")}
    for i,entry in ipairs({{"y",9999},{"m",12},{"d",31}}) do
      reaper.ImGui_Text(ctx,labels[i]);
      reaper.ImGui_SameLine(ctx,100)
      local choices={T("manager_date_none")}
      for n=1,entry[2] do
        choices[#choices+1]=string.format(entry[1]=="y" and "%04d" or "%02d",n)
      end
      reaper.ImGui_SetNextItemWidth(ctx,180)
      local c,index=reaper.ImGui_Combo(ctx,"##date_part_"..key.."_"..entry[1],state[entry[1]],table.concat(choices,"\0").."\0",8)
      if c then
        state[entry[1]]=index
      end
    end
    reaper.ImGui_Separator(ctx)
    local draft=manager_date_build(state.y>0 and tostring(state.y) or "",state.m>0 and tostring(state.m) or "",state.d>0 and tostring(state.d) or "")
    local valid=manager_validate_date(draft)~=nil
    if not valid then
      reaper.ImGui_TextColored(ctx,C_RED,T("manager_date_invalid"))
    end
    ui_begin_disabled(not valid)
    if btn(T("manager_date_apply").."###date_apply_"..key,C_BLUE,280,24) then
      result=draft;
      changed=true;
      reaper.ImGui_CloseCurrentPopup(ctx)
    end
    ui_end_disabled()
    reaper.ImGui_EndPopup(ctx)
  end
  return changed,result
end

function manager_status_badge(text,width)
  local x,y=reaper.ImGui_GetCursorScreenPos(ctx);
  local tw,th=reaper.ImGui_CalcTextSize(ctx,text)
  local draw=reaper.ImGui_GetWindowDrawList(ctx)
  reaper.ImGui_DrawList_AddRectFilled(draw,x+width-tw-8,y,x+width,y+20,C_INPUT)
  reaper.ImGui_DrawList_AddText(draw,x+width-tw-4,y+(20-th)/2,C_CYAN,text)
end

function manager_view_toggle()
  local pressed=btn("###manager_view",manager.list_view and C_CYAN or C_BLUE,21,20)
  local x,y=reaper.ImGui_GetItemRectMin(ctx);
  local r,b=reaper.ImGui_GetItemRectMax(ctx)
  local draw=reaper.ImGui_GetWindowDrawList(ctx)
  if manager.list_view then
    for i=0,2 do
      reaper.ImGui_DrawList_AddRectFilled(draw,x+4,y+4+i*4,r-4,y+6+i*4,C_TEXT)
    end
  else
    for row=0,1 do
      for col=0,1 do
        reaper.ImGui_DrawList_AddRectFilled(draw,x+4+col*7,y+4+row*7,x+9+col*7,y+9+row*7,C_TEXT)
      end
    end
  end
  if pressed then
    manager.list_view=not manager.list_view
  end
end

function manager_record_tooltip(record)
  if reaper.ImGui_IsItemHovered(ctx) then
    reaper.ImGui_BeginTooltip(ctx);
    reaper.ImGui_Text(ctx,manager_button_name(record));
    reaper.ImGui_Text(ctx,record.venue);
    reaper.ImGui_Text(ctx,record.date)
    reaper.ImGui_TextWrapped(ctx,record.info~="" and record.info or T("manager_no_info"));
    reaper.ImGui_EndTooltip(ctx)
  end
end

function manager_choose_record(record)
  if manager.delete_mode then
    manager.delete_sel[record.id]=not manager.delete_sel[record.id] or nil
  else
    manager_select(record.id)
  end
end

function manager_render_records(visible,tile_height)
  if #visible==0 then
    reaper.ImGui_TextWrapped(ctx,T(#manager.records==0 and "manager_empty" or "manager_no_match"));
    return
  end
  if manager.list_view then
    local row_width=reaper.ImGui_GetContentRegionAvail(ctx)
    if reaper.ImGui_BeginTable(ctx,"manager_list",3,reaper.ImGui_TableFlags_SizingStretchProp() | reaper.ImGui_TableFlags_RowBg() | reaper.ImGui_TableFlags_BordersInnerH()) then
      for _,key in ipairs({"manager_name","manager_venue","manager_date"}) do
        reaper.ImGui_TableSetupColumn(ctx,T(key),reaper.ImGui_TableColumnFlags_WidthStretch(),1)
      end
      reaper.ImGui_TableHeadersRow(ctx)
      for _,record in ipairs(visible) do
        reaper.ImGui_TableNextRow(ctx,0,math.max(40,reaper.ImGui_GetTextLineHeight(ctx)*2+10))
        if record.id==manager.loaded then
          reaper.ImGui_TableSetBgColor(ctx,reaper.ImGui_TableBgTarget_RowBg0(),0x18502FFF)
        end
        reaper.ImGui_TableSetColumnIndex(ctx,0)
        local selected=manager.delete_mode and manager.delete_sel[record.id] or record.id==manager.selected
        if reaper.ImGui_Selectable(ctx,fitted_text(manager_button_name(record),reaper.ImGui_GetContentRegionAvail(ctx)-8).."###setlist_row_"..record.id,selected,reaper.ImGui_SelectableFlags_SpanAllColumns(),0,reaper.ImGui_GetTextLineHeight(ctx)*2+4) then
          manager_choose_record(record)
        end
        local lx,ly=reaper.ImGui_GetItemRectMin(ctx);
        local draw=reaper.ImGui_GetWindowDrawList(ctx)
        local info=fitted_text(T("manager_info")..": "..(record.info~="" and record.info or T("manager_no_info")),row_width-14)
        if reaper.ImGui_DrawList_PushClipRect then
          reaper.ImGui_DrawList_PushClipRect(draw,lx,ly,lx+row_width-8,ly+reaper.ImGui_GetTextLineHeight(ctx)*2+6,false)
        end
        reaper.ImGui_DrawList_AddText(draw,lx,ly+reaper.ImGui_GetTextLineHeight(ctx)+3,C_TEXT_LIGHT,info)
        if reaper.ImGui_DrawList_PushClipRect then
          reaper.ImGui_DrawList_PopClipRect(draw)
        end
        manager_record_tooltip(record)
        reaper.ImGui_TableSetColumnIndex(ctx,1);
        reaper.ImGui_Text(ctx,(fitted_text(record.venue,reaper.ImGui_GetContentRegionAvail(ctx)-4)))
        reaper.ImGui_TableSetColumnIndex(ctx,2);
        reaper.ImGui_Text(ctx,(fitted_text(record.date,reaper.ImGui_GetContentRegionAvail(ctx)-4)))
      end
      reaper.ImGui_EndTable(ctx)
    end
  else
    local width=(reaper.ImGui_GetContentRegionAvail(ctx)-SPACING*3)/4
    for i,record in ipairs(visible) do
      local color=manager.delete_mode and manager.delete_sel[record.id] and C_RED or (record.id==manager.loaded and C_CYAN or C_BLUE)
      local caption=fitted_text(manager_button_name(record),width-8).."\n"..fitted_text(record.venue,width-8).."\n"..fitted_text(record.date,width-8)
      if btn(caption.."###setlist_"..record.id,color,width,tile_height) then
        manager_choose_record(record)
      end
      if record.id==manager.selected then
        local x,y=reaper.ImGui_GetItemRectMin(ctx);
        local r,b=reaper.ImGui_GetItemRectMax(ctx);
        reaper.ImGui_DrawList_AddRect(reaper.ImGui_GetWindowDrawList(ctx),x,y,r,b,C_GREEN,0,0,2)
      end
      manager_record_tooltip(record)
      if i%4~=0 and i<#visible then
        reaper.ImGui_SameLine(ctx)
      end
    end
  end
end

function render_manager_page()
  local selected=manager_record(manager.selected);
  local loaded=manager_record(manager.loaded)
  local busy=not manager_can_change() or manager.error;
  local editing_busy=busy or manager.delete_mode
  local load_requested,pending=nil,nil
  if not manager.draft.band then
    manager.draft.band=CONFIG.SHOW_BAND_NAME or ""
  end
  if not loaded and manager.auto_meta then
    for _,pair in ipairs({{"band","SHOW_BAND_NAME"},{"venue","SHOW_VENUE"},{"date","SHOW_DATE"}}) do
      if manager.draft[pair[1]]==manager.auto_meta[pair[1]] then
        manager.draft[pair[1]]=CONFIG[pair[2]]
      end
      manager.auto_meta[pair[1]]=CONFIG[pair[2]]
    end
  end
  local bw=74;
  local tw=ROW_W_TOTAL-bw-SPACING;
  local half=(tw-SPACING)/2
  local x,y=reaper.ImGui_GetCursorPos(ctx);
  local rx=x+bw+SPACING
  ui_begin_disabled(busy or not selected or manager.delete_mode)
  if icon_button("manager_load","load",C_BLUE,bw,74) then
    load_requested=selected.id
  end
  ui_end_disabled()
  local tag="["..T(selected and selected.id==manager.loaded and "manager_loaded_tag" or "manager_selected_tag").."]"
  local tagw=reaper.ImGui_CalcTextSize(ctx,tag)+8
  for _,entry in ipairs({{0,T("manager_band"),selected and manager_record_band(selected) or "—"},{26,T("manager_venue"),selected and selected.venue or "—"}}) do
    reaper.ImGui_SetCursorPos(ctx,rx,y+entry[1]);
    manager_preview_field(entry[2]..": "..entry[3],entry[1]==0 and tw or half,C_INPUT,"preview_"..entry[1],entry[1]==0 and tagw or 0)
  end
  reaper.ImGui_SetCursorPos(ctx,rx,y);
  manager_status_badge(tag,tw)
  reaper.ImGui_SetCursorPos(ctx,rx+half+SPACING,y+26);
  manager_preview_field(T("manager_date")..": "..(selected and selected.date or "—"),half,C_INPUT,"preview_date")
  reaper.ImGui_SetCursorPos(ctx,rx,y+52);
  manager_preview_field(T("manager_info")..": "..(selected and selected.info~="" and selected.info or T("manager_no_info")),tw,C_INPUT,"preview_info")
  if selected and selected.info~="" and reaper.ImGui_IsItemHovered(ctx) then
    reaper.ImGui_BeginTooltip(ctx);
    reaper.ImGui_TextWrapped(ctx,selected.info);
    reaper.ImGui_EndTooltip(ctx)
  end
  reaper.ImGui_SetCursorPos(ctx,x,y+80);
  reaper.ImGui_Dummy(ctx,0,0)
  manager.filters=manager.filters or {name="",venue="",date=""}
  local search_w=(ROW_W_TOTAL-SPACING*4-42)/3
  for i,key in ipairs({"name","venue","date"}) do
    if i>1 then
      reaper.ImGui_SameLine(ctx)
    end
    if key=="date" then
      local _,value=manager_date_widget("manager_filter_date",manager.filters.date,search_w);
      manager.filters.date=value
    else
      reaper.ImGui_SetNextItemWidth(ctx,search_w)
      local _,value=reaper.ImGui_InputTextWithHint(ctx,"##manager_filter_"..key,T("manager_"..key),manager.filters[key]);
      manager.filters[key]=value
    end
  end
  reaper.ImGui_SameLine(ctx)
  if btn("×###manager_clear_search",C_BLUE,21,20) then
    manager.filters={name="",venue="",date=""};
    manager.calendar=nil
  end
  if reaper.ImGui_IsItemHovered(ctx) then
    reaper.ImGui_BeginTooltip(ctx);
    reaper.ImGui_Text(ctx,T("manager_clear_search"));
    reaper.ImGui_EndTooltip(ctx)
  end
  reaper.ImGui_SameLine(ctx);
  manager_view_toggle()
  if manager.delete_mode then
    reaper.ImGui_TextWrapped(ctx,T("manager_delete_pick"));
    if reaper.ImGui_IsKeyPressed(ctx,reaper.ImGui_Key_Escape()) then
      manager.delete_mode=false;
      manager.delete_sel={}
    end
  end
  local visible=manager_filtered_records();
  local tile_height=math.max(BTN_H,reaper.ImGui_GetTextLineHeight(ctx)*3+8)
  local gh=11*(BTN_H+SPACING)-SPACING
  local footer=BTN_H+80+26+SPACING*6+reaper.ImGui_GetTextLineHeight(ctx)*2+16
  if reaper.ImGui_GetMainViewport and reaper.ImGui_Viewport_GetWorkSize then
    local _,sh=reaper.ImGui_Viewport_GetWorkSize(reaper.ImGui_GetMainViewport(ctx))
    gh=math.min(gh,math.max(BTN_H,sh-40-reaper.ImGui_GetCursorPosY(ctx)-footer))
  end
  if reaper.ImGui_BeginChild(ctx,"manager_grid",ROW_W_TOTAL,gh,0) then
    manager_render_records(visible,tile_height);
    reaper.ImGui_EndChild(ctx)
  end
  section_divider()
  ui_begin_disabled(editing_busy)
  local aw=(ROW_W_TOTAL-SPACING*3)/4
  btn(T("manager_se_import").."###manager_import",C_BLUE,aw,BTN_H,manager_import_file);
  reaper.ImGui_SameLine(ctx)
  ui_begin_disabled(not selected)
  btn(T("manager_se_export").."###manager_export",C_BLUE,aw,BTN_H,manager_export_file)
  ui_end_disabled()
  reaper.ImGui_SameLine(ctx);
  if btn(T("manager_new").."###manager_new",C_GREEN,aw,BTN_H) then
    pending=false
  end
  ui_end_disabled()
  reaper.ImGui_SameLine(ctx);
  ui_begin_disabled(busy)
  btn(T("btn_delete").."###manager_delete",manager.delete_mode and C_RED or C_BLUE,aw,BTN_H,manager_delete_action)
  ui_end_disabled()
  section_divider()
  x,y=reaper.ImGui_GetCursorPos(ctx);
  rx=x+bw+SPACING
  ui_begin_disabled(editing_busy or not loaded)
  if icon_button("manager_update","update",C_YELL,bw,74) then
    pending=true
  end
  ui_end_disabled()
  ui_begin_disabled(editing_busy)
  reaper.ImGui_PushID(ctx,"manager_form_"..(manager.form_revision or 0))
  reaper.ImGui_SetCursorPos(ctx,rx,y)
  local loaded_tag="["..T(loaded and "manager_loaded_tag" or "manager_not_loaded").."]";
  local loaded_tagw=reaper.ImGui_CalcTextSize(ctx,loaded_tag)+8
  local _,band=manager_labeled_input("band",T("manager_band"),manager.draft.band,tw-loaded_tagw);
  manager.draft.band=band
  reaper.ImGui_SetCursorPos(ctx,rx,y);
  manager_status_badge(loaded_tag,tw)
  reaper.ImGui_SetCursorPos(ctx,rx,y+26)
  local _,venue=manager_labeled_input("venue",T("manager_venue"),manager.draft.venue or "",half);
  manager.draft.venue=venue
  reaper.ImGui_SetCursorPos(ctx,rx+half+SPACING,y+26)
  local _,date=manager_date_widget("date",manager.draft.date or "",half,T("manager_date"));
  manager.draft.date=date
  reaper.ImGui_SetCursorPos(ctx,rx,y+52)
  local info=manager.draft.info or "";
  local _,value=manager_labeled_input("info",T("manager_info"),info,tw,manager_info_length(info).."/120")
  local original=manager_record(manager.loaded)
  if manager_info_length(value)<=120 or (original and value==original.info) then
    manager.draft.info=value
  else
    manager.message=T("manager_info_limit")
  end
  reaper.ImGui_PopID(ctx);
  ui_end_disabled()
  reaper.ImGui_SetCursorPos(ctx,x,y+80);
  reaper.ImGui_Dummy(ctx,0,0)
  if not loaded or manager.draft.band~=manager_record_band(loaded) or manager.draft.venue~=loaded.venue or manager.draft.date~=loaded.date then
    manager.draft.name=manager_default_name(manager.draft.venue,manager.draft.date,manager.draft.band)
  end
  if manager.validation_attempted then
    manager_validate_draft()
  end
  if load_requested then
    safe_call(function()
      manager_load(load_requested)
    end
    ,T("manager_load"))
  elseif pending~=nil then
    local target=loaded and loaded.id;
    safe_call(function()
      manager_save(pending,target)
    end
    ,T(pending and "manager_update" or "manager_new"))
  end
  if manager.validation_attempted and (manager.errors.name or manager.errors.venue or manager.errors.date or trim(manager.draft.band)=="") then
    reaper.ImGui_TextColored(ctx,C_RED,T("manager_required"))
  end
  if manager.message~="" then
    reaper.ImGui_TextWrapped(ctx,manager.message)
  elseif manager_draft_changed() then
    reaper.ImGui_TextWrapped(ctx,T("manager_unsaved"))
  end
  if manager.import_preview then
    reaper.ImGui_OpenPopup(ctx,"manager_transfer_preview")
  end
  if reaper.ImGui_BeginPopup(ctx,"manager_transfer_preview",0) then
    if not manager.import_preview then
      reaper.ImGui_CloseCurrentPopup(ctx);
      reaper.ImGui_EndPopup(ctx);
      return
    end
    local preview=manager.import_preview
    reaper.ImGui_Separator(ctx);
    reaper.ImGui_TextWrapped(ctx,T("manager_import_title")..": "..preview.record.name)
    reaper.ImGui_TextWrapped(ctx,T(preview.missing and "manager_import_missing" or "manager_import_ready"))
    if reaper.ImGui_BeginChild(ctx,"manager_import_preview",ROW_W_TOTAL,100,0) then
      for _,row in ipairs(preview.rows) do
        reaper.ImGui_TextColored(ctx,row.ok and C_GREEN or C_RED,(row.ok and "✓ " or "! ")..row.label)
      end
      reaper.ImGui_EndChild(ctx)
    end
    ui_begin_disabled(preview.missing or busy)
    btn(T("manager_se_import").."###manager_import_confirm",C_GREEN,ROW_W_TOTAL/2-SPACING/2,28,function()
      if manager_import_commit() then
        reaper.ImGui_CloseCurrentPopup(ctx)
      end
    end
    )
    ui_end_disabled()
    reaper.ImGui_SameLine(ctx);
    btn(T("setup_cancel").."###manager_import_cancel",C_BLUE,ROW_W_TOTAL/2-SPACING/2,28,function()
      manager.import_preview=nil;
      reaper.ImGui_CloseCurrentPopup(ctx)
    end
    )
    reaper.ImGui_EndPopup(ctx)
  end
end

-- Export selections are show-owned configuration. Saving the RPP persists them.

-- ---- Export controls (shared buttons/tables; document mechanics are in section 22) ----

-- EXPORT

function export_toggle(key,width)
  local on=cfg_bool(key)
  if key:match('^MARKER_EXPORT_INCLUDE_') and CONFIG.EXPORT_KIND~='MARKERS' then
    on=false
  end
  local changed,value=io_button(key,on,width);
  if changed then
    export_set_option(key,value and "1" or "0")
  end
end

function export_combo(key,options,width,labels)
  if key:match('^EXPORT_SPACER_') and CONFIG.EXPORT_KIND~='SETLIST' then
    options={'0'};
    labels={T('ex_off')}
  end
  local changed,value,index=ui_choice("##"..key,CONFIG[key],options,width,labels)
  if changed then
    export_set_option(key,options[index+1]);
    export_message=""
  end
end

function draw_export_info(record)
  local x,y=reaper.ImGui_GetCursorPos(ctx);
  local bw=74;
  local rx=x+bw+SPACING;
  local tw=ROW_W_TOTAL-bw-SPACING;
  local half=(tw-SPACING)/2
  local clicked=btn("###export_logo_preview",C_INPUT,bw,74)
  local sx,sy=reaper.ImGui_GetItemRectMin(ctx)
  local remove=reaper.ImGui_IsItemClicked(ctx,1)
  if logo_load(CONFIG.EXPORT_LOGO_PATH or "") then
    local scale=math.min((bw-8)/export_logo.width,66/export_logo.height)
    local w,h=export_logo.width*scale,export_logo.height*scale
    reaper.ImGui_DrawList_AddImage(reaper.ImGui_GetWindowDrawList(ctx),export_logo.image,sx+(bw-w)/2,sy+(74-h)/2,sx+(bw+w)/2,sy+(74+h)/2)
  else
    local draw=reaper.ImGui_GetWindowDrawList(ctx);
    local caption="Logo";
    local w,h=reaper.ImGui_CalcTextSize(ctx,caption)
    reaper.ImGui_DrawList_AddText(draw,sx+(bw-w)/2,sy+(74-h)/2,C_TEXT_LIGHT,caption)
  end
  if clicked then
    safe_call(logo_import,T("logo_import"))
  elseif remove then
    safe_call(logo_remove,T("logo_remove"))
  end
  reaper.ImGui_SetCursorPos(ctx,rx,y);
  manager_preview_field(T("manager_band")..": "..(record and manager_record_band(record) or T("manager_no_info")),tw,C_INPUT,"export_band")
  reaper.ImGui_SetCursorPos(ctx,rx,y+26);
  manager_preview_field(T("manager_info")..": "..(record and record.info~="" and record.info or T("manager_no_info")),tw,C_INPUT,"export_info")
  reaper.ImGui_SetCursorPos(ctx,rx,y+52);
  manager_preview_field(T("manager_venue")..": "..(record and record.venue or ""),half,C_INPUT,"export_venue")
  reaper.ImGui_SetCursorPos(ctx,rx+half+SPACING,y+52);
  manager_preview_field(T("manager_date")..": "..(record and record.date or ""),half,C_INPUT,"export_date")
  reaper.ImGui_SetCursorPos(ctx,x,y+80);
  reaper.ImGui_Dummy(ctx,0,0)
end

-- Same label-row/control-row table pattern as Create/Edit song.
function export_grid_row(labels)
  reaper.ImGui_TableNextRow(ctx)
  for i,label in ipairs(labels) do
    reaper.ImGui_TableSetColumnIndex(ctx,i-1);
    if label~='' then
      reaper.ImGui_TextWrapped(ctx,label)
    end
  end
end

function export_spacer(index,width)
  export_combo('EXPORT_SPACER_'..index..'_STYLE',{'SPACE','LINE','THICK'},width,{T('ex_separator_gap'),T('ex_separator_line'),T('ex_separator_thick_short')})
  reaper.ImGui_SetNextItemWidth(ctx,width)
  local key='EXPORT_SPACER_'..index..'_AFTER'
  local changed,value=reaper.ImGui_InputTextWithHint(ctx,'##'..key,'1,7,9',CONFIG.EXPORT_KIND=='SETLIST' and (CONFIG[key] or '') or T('ex_off'))
  if changed then
    export_set_option(key,value);
    export_message=''
  end
end

function export_path_lines(path,width)
  local lines,line={},''
  for _,cp in utf8.codes(path) do
    local char=utf8.char(cp)
    local measured=reaper.ImGui_CalcTextSize(ctx,line..char)
    if line~='' and measured>width then
      lines[#lines+1]=line;
      line=char
    else
      line=line..char
    end
  end
  lines[#lines+1]=line;
  return lines
end

-- The reviewed field lists determine editing, independently of file format.
-- SE/CSV keep the document preferences editable; their file formats simply
-- omit unsupported presentation features when serializing data.
function export_field_applicable(kind,key)
  local fields={
    SETLIST={INFO=true,INFO_POS=true,NOTE=true,TC_IN=true,DURATION=true,PYRO=true,STYLE=true,SPACERS=true},
    MARKERS={INFO=true,INFO_POS=true,NOTE=true,PYRO=true,TC_IN=true,TC_OUT=true,TIME_IN=true,TIME_OUT=true,
      COLOR=true,COLOR_MODE=true,SONG_SLICE=true,TYPE_SLICE=true,MARKER_FILTER=true},
    CONTROL={}
  }
  return fields[kind] and fields[kind][key]==true or false
end

function render_export_content()
  reaper.ImGui_PushStyleVar(ctx,reaper.ImGui_StyleVar_FramePadding(),4,math.max(0,(26-reaper.ImGui_GetTextLineHeight(ctx))/2))
  local kind=CONFIG.EXPORT_KIND or 'SETLIST'
  local document=kind~='CONTROL'
  local marker=document and kind=='MARKERS'
  local setlist=document and kind=='SETLIST'
  local function cell(enabled,render)
    ui_begin_disabled(not enabled)
    render()
    ui_end_disabled()
  end
  local function field(key)
    cell(export_field_applicable(kind,key),function()
      export_profile_toggle(kind,key,-1)
    end
    )
  end
  local labels,ids={},{}
  for _,record in ipairs(manager.records) do
    labels[#labels+1]=record.name;
    ids[#ids+1]=record.id
  end
  if not manager_record(export_setlist) then
    export_setlist=manager.loaded or ids[1]
  end
  reaper.ImGui_SetNextItemWidth(ctx,ROW_W_TOTAL)
  if #ids>0 then
    local changed,index=reaper.ImGui_Combo(ctx,'##export_setlist',data_combo_idx(ids,export_setlist),table.concat(labels,'\0')..'\0')
    if changed then
      export_setlist=ids[index+1]
    end
  else
    manager_preview_field(T('manager_empty'),ROW_W_TOTAL,C_INPUT,'export_empty')
  end
  cell(document,function()
    draw_export_info(manager_record(export_setlist))
  end
  );
  section_divider()
  reaper.ImGui_TextDisabled(ctx,T('ex_section_data'))
  -- Info sheet occupies two adjacent cells; both rows have exactly five cells.
  if begin_table('export_fields_1',5,1,1,1,1,1) then
    reaper.ImGui_TableNextRow(ctx);
    reaper.ImGui_TableSetColumnIndex(ctx,0);
    table_span_text(T('ex_info'),2)
    for i,label in ipairs({T('ex_order'),T('ex_note'),T('ex_pyro')}) do
      reaper.ImGui_TableSetColumnIndex(ctx,i+1);
      reaper.ImGui_TextWrapped(ctx,label)
    end
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0);
    field('INFO')
    reaper.ImGui_TableSetColumnIndex(ctx,1);
    cell(document,function()
      export_profile_combo(kind,'INFO_POS',{'TOP_LEFT','TOP_CENTER','TOP_RIGHT','BOTTOM_LEFT','BOTTOM_CENTER','BOTTOM_RIGHT'},-1,{'↖','↑','↗','↙','↓','↘'})
    end
    )
    for i,key in ipairs({'ORDER','NOTE','PYRO'}) do
      reaper.ImGui_TableSetColumnIndex(ctx,i+1);
      field(key)
    end
    reaper.ImGui_EndTable(ctx)
  end
  if begin_table('export_fields_2',5,1,1,1,1,1) then
    export_grid_row({T('ex_tc_in'),T('ex_tc_out'),T('ex_time_in'),T('ex_time_out'),T('ex_duration')});
    reaper.ImGui_TableNextRow(ctx)
    for i,key in ipairs({'TC_IN','TC_OUT','TIME_IN','TIME_OUT','DURATION'}) do
      reaper.ImGui_TableSetColumnIndex(ctx,i-1);
      field(key)
    end
    reaper.ImGui_EndTable(ctx)
  end
  section_divider()
  reaper.ImGui_TextDisabled(ctx,T('ex_section_markers'))
  ui_begin_disabled(not marker)
  for row=1,2 do
    if begin_table('export_markers_'..row,5,1,1,1,1,1) then
      local labels={}
      for i=1,5 do
        local index=(row-1)*5+i-1;
        labels[i]=index==0 and T('ex_all') or mg_name(DATA.MARKER_GROUPS[index])
      end
      export_grid_row(labels);
      reaper.ImGui_TableNextRow(ctx)
      for i=1,5 do
        reaper.ImGui_TableSetColumnIndex(ctx,i-1);
        local index=(row-1)*5+i-1
        if index==0 then
          local all=marker;
          for _,g in ipairs(DATA.MARKER_GROUPS) do
            all=all and cfg_bool('MARKER_EXPORT_INCLUDE_'..g.key)
          end
          if btn(T(all and 'ex_on' or 'ex_off')..'###export_all',all and C_CYAN or C_BLUE,-1,UI_METRICS.control_height) then
            for _,g in ipairs(DATA.MARKER_GROUPS) do
              export_set_option('MARKER_EXPORT_INCLUDE_'..g.key,all and '0' or '1')
            end
          end
        else
          export_toggle('MARKER_EXPORT_INCLUDE_'..DATA.MARKER_GROUPS[index].key,-1)
        end
      end
      reaper.ImGui_EndTable(ctx)
    end
  end
  section_divider()
  ui_end_disabled()
  reaper.ImGui_TextDisabled(ctx,T('ex_section_custom'))
  if begin_table('export_options_grid',5,1,1,1,1,1) then
    export_grid_row({T('ex_color'),T('ex_sorting'),T('ex_spacer_1'),T('ex_spacer_2'),''});
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0)
    field('COLOR')
    cell(document,function()
      if kind=='SETLIST' then
        export_profile_combo(kind,'STYLE',{'BASIC','COLOR'},-1)
      else
        export_profile_combo(kind,'COLOR_MODE',{'ROW','COLUMN'},-1,{T('ex_color_row_short'),T('ex_color_column_short')})
      end
    end
    )
    reaper.ImGui_TableSetColumnIndex(ctx,1)
    field('SONG_SLICE');
    field('TYPE_SLICE')
    for i=1,2 do
      reaper.ImGui_TableSetColumnIndex(ctx,i+1);
      cell(export_field_applicable(kind,'SPACERS'),function()
        export_spacer(i,-1)
      end
      )
    end
    reaper.ImGui_EndTable(ctx)
  end
  -- Every type renders the same grids and cells; only applicability changes.
  section_divider()
  reaper.ImGui_TextDisabled(ctx,T('ex_section_export'))
  if begin_table('export_target',3,1,2,2) then
    export_grid_row({T('ex_type'),T('ex_format_label'),T('ex_folder')});
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0)
    export_combo('EXPORT_KIND',{'SETLIST','MARKERS','CONTROL'},-1,{T('ex_kind_setlist'),T('ex_kind_markers'),T('ex_kind_control')})
    local formats=export_formats(CONFIG.EXPORT_KIND);
    local names={};
    local valid=false
    for _,f in ipairs(formats) do
      names[#names+1]=export_format_name(f);
      if CONFIG.EXPORT_FORMAT==f then
        valid=true
      end
    end
    if not valid then
      export_set_option('EXPORT_FORMAT',formats[1])
    end
    reaper.ImGui_TableSetColumnIndex(ctx,1);
    export_combo('EXPORT_FORMAT',formats,-1,names)
    reaper.ImGui_TableSetColumnIndex(ctx,2)
    if btn(T('ex_browse')..'###output_folder',C_BLUE,-1,UI_METRICS.control_height) then
      safe_call(export_choose_folder,T('ex_folder'))
    end
    reaper.ImGui_EndTable(ctx)
  end
  local invalid=false
  local invalid_message
  if setlist then
    for i=1,2 do
      local positions,problem=export_separator_positions(CONFIG['EXPORT_SPACER_'..i..'_AFTER'],export_active_song_count(manager_record(export_setlist)))
      if not positions then
        invalid=true
        if not invalid_message then invalid_message=export_separator_error(i,problem) end
      end
    end
  end
  if reaper.ImGui_BeginChild(ctx,"export_validation",0,40,0) then
  if invalid then
    reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_Text(),C_RED);
    reaper.ImGui_TextWrapped(ctx,invalid_message or T('ex_separator_invalid'));
    reaper.ImGui_PopStyleColor(ctx)
  end
  reaper.ImGui_EndChild(ctx)
  end
  if begin_table('export_command',2,3,2) then
    reaper.ImGui_TableNextRow(ctx);
    reaper.ImGui_TableSetColumnIndex(ctx,1)
    local folder=EXPORT_ENGINE.folder(CONFIG.EXPORT_KIND,CONFIG.EXPORT_FORMAT)
    local width=reaper.ImGui_GetContentRegionAvail(ctx)
    local lines=export_path_lines(folder,math.max(20,width-12))
    local line_h=reaper.ImGui_GetTextLineHeight(ctx)
    local height=UI_METRICS.export_action_height
    reaper.ImGui_TableSetColumnIndex(ctx,0)
    cell(kind=='CONTROL' or (not invalid or CONFIG.EXPORT_FORMAT=='SHOWENGINE') and manager_record(export_setlist)~=nil,function()
      btn(T('ex_go')..'###export_go',C_BLUE,-1,height,export_selected)
    end
    )
    reaper.ImGui_TableSetColumnIndex(ctx,1)
    btn('###export_folder_display',C_INPUT,-1,height)
    local left,top=reaper.ImGui_GetItemRectMin(ctx)
    local right,bottom=reaper.ImGui_GetItemRectMax(ctx)
    local draw=reaper.ImGui_GetWindowDrawList(ctx)
    reaper.ImGui_DrawList_PushClipRect(draw,left+4,top+4,right-4,bottom-4,true)
    for i,line in ipairs(lines) do
      if top+6+i*line_h>bottom-4 then break end
      reaper.ImGui_DrawList_AddText(draw,left+6,top+6+(i-1)*line_h,C_TEXT_LIGHT,line)
    end
    reaper.ImGui_DrawList_PopClipRect(draw)
    if reaper.ImGui_IsItemHovered(ctx) then
      reaper.ImGui_SetTooltip(ctx,folder)
    end
    reaper.ImGui_EndTable(ctx)
  end
  if reaper.ImGui_BeginChild(ctx,'export_messages',0,48,0) then
  if CONFIG.EXPORT_FORMAT=='CSV' then
    reaper.ImGui_TextWrapped(ctx,T('ex_csv_plain'))
  end
  if export_logo.error~='' then
    reaper.ImGui_TextWrapped(ctx,export_logo.error)
  end
  if export_message~='' then
    reaper.ImGui_TextWrapped(ctx,export_message)
  end
  reaper.ImGui_EndChild(ctx)
  end
  reaper.ImGui_PopStyleVar(ctx)
end

function render_export_page()
  local _,height=reaper.ImGui_GetContentRegionAvail(ctx)
  if reaper.ImGui_BeginChild(ctx,"export_content",ROW_W_TOTAL,math.max(80,height-UI_METRICS.control_height-SPACING*3),0) then
    render_export_content()
    reaper.ImGui_EndChild(ctx)
  end
end

-- HEALTH ABOUT

function render_health_popup()
  if not health_check_open then
    return
  end
  local width,height=BASE_ROW_W+16,520
  if reaper.ImGui_GetMainViewport and reaper.ImGui_Viewport_GetWorkSize then
    local w,h=reaper.ImGui_Viewport_GetWorkSize(reaper.ImGui_GetMainViewport(ctx));
    width=math.min(width,w-40);
    height=math.min(height,h-40)
  end
  reaper.ImGui_SetNextWindowSize(ctx,width,height,reaper.ImGui_Cond_Always())
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_WindowBg(),action_color("health_background",C_INPUT))
  local visible,open=reaper.ImGui_Begin(ctx,T("hc_title").."###health_window",true,reaper.ImGui_WindowFlags_AlwaysAutoResize())
  reaper.ImGui_PopStyleColor(ctx)
  health_check_open=open
  if not visible then return end
  health_updates_poll();
  status_check_quick();
  health_refresh_status()
  if health_page=="TRACKS" or health_page=="CONTROL" then
    reaper.ImGui_TextWrapped(ctx,T("hc_scope"))
  end
  if health_page=="LAYOUT" then
    reaper.ImGui_TextWrapped(ctx,T("hc_layout_scope"))
  end
  if reaper.ImGui_BeginChild(ctx,"health_rows",0,math.max(80,height-reaper.ImGui_GetCursorPosY(ctx)-BTN_H-SPACING*3-32),0) then
    if health_page=="UPDATES" then
      health_draw_update_panel("health_updates")
    elseif health_page=="TRACKS" or health_page=="CONTROL" or health_page=="LAYOUT" then
      health_render_details(health_page)
    else
      local table_open=begin_table("health_details",2,155,350)
      if table_open then
        if health_page=="SUMMARY" then
          local function category_row(category,key)
            local state=health_category_state(category)
            local level=state.level>0 and state.level or ((state.pending>0 or state.count==0) and -1 or 0)
            local detail=state.issues>0 and (state.issues.." — "..T(level>1 and "status_error" or "status_warn")) or (level<0 and T(state.count>state.pending and "hc_partial" or "hc_category_pending") or T("status_ok"))
            if category=="UPDATES" and level<0 then
              detail=T("hc_update_unknown")
            end
            health_draw_row(T(key),detail,level)
          end
          local function summary_row(key)
            for _,row in ipairs(health_rows) do
              if row.category=="SUMMARY" and row.label==T(key) then
                health_draw_row(row.label,row.detail,row.level);
                return
              end
            end
          end
          category_row("UPDATES","hc_updates");
          summary_row("hc_setup")
          summary_row("hc_audio")
          summary_row("hc_checked_tracks")
          category_row("TRACKS","hc_tracks")
          summary_row("hc_midi_device")
          summary_row("hc_checked_control")
          category_row("CONTROL","hc_control")
          summary_row("hc_song_counts")
          category_row("LAYOUT","hc_layout");
          summary_row("hc_setlists");
          summary_row("hc_current_setlist")

        end
        for _,row in ipairs(health_rows) do
          if health_page~="SUMMARY" and row.category==health_page and (health_page=="UPDATES" or row.level~=0) then
            health_draw_row(row.label,row.detail,row.level)
          end
        end
        reaper.ImGui_EndTable(ctx)
      end
    end
    reaper.ImGui_EndChild(ctx)
  end
  section_divider()
  local width=(reaper.ImGui_GetContentRegionAvail(ctx)-SPACING*4)/5
  for i,tab in ipairs({{"SUMMARY","hc_summary"},{"TRACKS","hc_tracks"},{"CONTROL","hc_control"},{"LAYOUT","hc_layout"},{"UPDATES","hc_updates"}}) do
    local level=tab[1]=="SUMMARY" and status_level or health_category_state(tab[1]).level
    local color=health_page==tab[1] and C_CYAN or C_BLUE
    btn(T(tab[2]):gsub(" ","\n").."###health_tab_"..tab[1],color,width,BTN_H,function()
      health_page=tab[1]
    end
    )
    if level>0 then
      local x,y=reaper.ImGui_GetItemRectMin(ctx);
      local r,b=reaper.ImGui_GetItemRectMax(ctx);
      reaper.ImGui_DrawList_AddRect(reaper.ImGui_GetWindowDrawList(ctx),x,y,r,b,level>1 and C_RED or C_YELL,0,0,2)
    end
    if i<5 then
      reaper.ImGui_SameLine(ctx)
    end
  end
  reaper.ImGui_End(ctx)
end

function health_jump(row)
  if not row or not row.pos then
    return
  end
  if row.item and reaper.ValidatePtr2(0,row.item,"MediaItem*") then
    reaper.SelectAllMediaItems(0,false);
    reaper.SetMediaItemSelected(row.item,true)
  end
  if row.track and reaper.ValidatePtr2(0,row.track,"MediaTrack*") then
    reaper.SetOnlyTrackSelected(row.track);
    reaper.Main_OnCommand(40913,0)
  end
  reaper.SetEditCurPos(row.pos,true,false)
  if reaper.GetSet_ArrangeView2 then
    reaper.GetSet_ArrangeView2(0,true,0,0,math.max(0,row.pos-2),math.max(row.pos+5,(row.finish or row.pos)+2))
  end
  reaper.UpdateArrange()
end

function health_render_details(category)
  local columns=category=="TRACKS" and {"hc_role","hc_expected","hc_found","hc_route","hc_result"} or (category=="CONTROL" and {"hc_track","hc_channel","hc_note","hc_result"} or {"hc_result","hc_track"})
  local rows=health_details and health_details[category] or {};
  local shown=0
  if reaper.ImGui_BeginTable(ctx,"health_"..category,#columns,reaper.ImGui_TableFlags_SizingStretchProp()) then
    for _,key in ipairs(columns) do
      reaper.ImGui_TableSetupColumn(ctx,T(key),reaper.ImGui_TableColumnFlags_WidthStretch(),1)
    end
    reaper.ImGui_TableHeadersRow(ctx)
    for _,row in ipairs(rows) do
      if row.level>0 then
        shown=shown+1;
        reaper.ImGui_TableNextRow(ctx)
        reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_Text(),row.level>1 and C_RED or C_YELL)
        for i,cell in ipairs(row.cells) do
          reaper.ImGui_TableSetColumnIndex(ctx,i-1)
          if i==1 and category=="LAYOUT" and row.pos then
            if reaper.ImGui_Selectable(ctx,fitted_text(cell,reaper.ImGui_GetContentRegionAvail(ctx)-4).."###health_jump_"..shown,false,reaper.ImGui_SelectableFlags_SpanAllColumns()) then
              health_jump(row)
            end
          else
            reaper.ImGui_TextWrapped(ctx,cell)
          end
        end
        reaper.ImGui_PopStyleColor(ctx)
      end
    end
    reaper.ImGui_EndTable(ctx)
  end
  if shown==0 then
    local state=health_category_state(category)
    reaper.ImGui_TextWrapped(ctx,T(state.count>0 and category=="LAYOUT" and state.pending>0 and "hc_no_regions" or "hc_completed_ok"))
  end
end

function health_draw_row(label,detail,level)
  local color=action_color(level>1 and "health_error" or (level==1 and "health_warning" or (level<0 and "health_unknown" or "health_ok")),C_GREY)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_Text(),color)
  reaper.ImGui_TableSetColumnIndex(ctx,0);
  reaper.ImGui_TextWrapped(ctx,label)
  reaper.ImGui_TableSetColumnIndex(ctx,1);
  reaper.ImGui_TextWrapped(ctx,detail)
  reaper.ImGui_PopStyleColor(ctx)
end

function render_about()
  if not about_open then
    return
  end
  local visible,open=reaper.ImGui_Begin(ctx,T("about_title").."###about",true,reaper.ImGui_WindowFlags_AlwaysAutoResize())
  about_open=open
  if visible then
    local x,y=reaper.ImGui_GetCursorScreenPos(ctx);
    asset_draw("about",x,y,300,180);
    reaper.ImGui_Dummy(ctx,300,180)
    reaper.ImGui_Text(ctx,"ShowEngine "..VERSION.plugin.." — by Horpi")
    btn(T("about_close").."###about_close",C_BLUE,300,24,function()
      about_open=false
    end
    )
    reaper.ImGui_End(ctx)
  end
end

-- ---- New Song modal ----

-- SONG DIALOGS

function render_new_song_modal()
  if not new_song_open then
    return
  end
  reaper.ImGui_SetNextWindowSize(ctx,DIALOG_W,0,reaper.ImGui_Cond_Always())
  local visible,open=reaper.ImGui_Begin(ctx,T("ns_title").."###new_song",true,reaper.ImGui_WindowFlags_AlwaysAutoResize())
  new_song_open=open
  if visible then
    ns_name=dialog_text(T("ns_name"),"ns_name",ns_name)
    draw_song_metrics(false);
    draw_meter_feedback(ns_ts)
    draw_import_matrix(ns_imports,false)
    reaper.ImGui_Separator(ctx)
    local width=(DIALOG_W-16-SPACING*3)/4
    ui_begin_disabled(not meter_values(ns_ts))
    btn(T("ns_save_default").."###ns_save_default",action_color("ns_save",C_BLUE),width,22,save_ns_defaults);
    reaper.ImGui_SameLine(ctx)
    btn(T("ns_create_next").."###ns_create_next",action_color("ns_create_next",C_GREEN),width,22,function()
      if create_song_from_dialog() then
        prefill_next_song_fields(true)
      end
    end
    );
    reaper.ImGui_SameLine(ctx)
    btn(T("ns_create_exit").."###ns_create_exit",action_color("ns_create_exit",C_GREEN),width,22,function()
      if create_song_from_dialog() then
        new_song_open=false
      end
    end
    );
    reaper.ImGui_SameLine(ctx)
    ui_end_disabled()
    btn(T("ns_exit").."###ns_exit",action_color("ns_exit",C_RED),width,22,function()
      new_song_open=false
    end
    )
    reaper.ImGui_End(ctx)
  end
end

-- ---- Edit Song modal ----
function render_edit_song_modal()
  if not edit_song_open then
    return
  end
  local version_height=0
  if version_source then
    local line=reaper.ImGui_GetTextLineHeight(ctx)
    version_height=math.max(650,570+line*6)
    if reaper.ImGui_GetMainViewport and reaper.ImGui_Viewport_GetWorkSize then
      local _,h=reaper.ImGui_Viewport_GetWorkSize(reaper.ImGui_GetMainViewport(ctx));
      version_height=math.min(version_height,h-40)
    end
  end
  reaper.ImGui_SetNextWindowSize(ctx,version_source and VERSION_DIALOG_W or DIALOG_W,version_height,reaper.ImGui_Cond_Always())
  local visible,open=reaper.ImGui_Begin(ctx,(version_source and T("version_title") or T("es_title")).."###edit_song",true,reaper.ImGui_WindowFlags_AlwaysAutoResize())
  edit_song_open=open
  if visible then
    if version_source then
      draw_version_fields()
    else
      es_name=dialog_text(T("es_name"),"es_name",es_name)
      es_version_note=dialog_text(T("es_version_note"),"es_version_note",es_version_note)
      es_note=dialog_text(T("song_note"),"es_note",es_note)
      draw_song_metrics(true);
      draw_meter_feedback(es_ts)
      draw_import_matrix(es_imports,true)
      reaper.ImGui_TextWrapped(ctx,T("import_replace"));
      reaper.ImGui_Separator(ctx)
      local width=(DIALOG_W-16-SPACING)/2
      btn(T("es_prev").."###es_prev",action_color("es_previous",C_NEXT),width,22,function()
        edit_song_step(-1)
      end
      );
      reaper.ImGui_SameLine(ctx)
      btn(T("es_next").."###es_next",action_color("es_next",C_NEXT),width,22,function()
        edit_song_step(1)
      end
      )
      width=(DIALOG_W-16-SPACING*3)/4
      btn(T("es_save_default").."###es_save_default",action_color("es_save",C_BLUE),width,22,save_edit_defaults);
      reaper.ImGui_SameLine(ctx)
      ui_begin_disabled(not meter_values(es_ts))
      btn(T("es_apply").."###es_apply",action_color("es_apply",C_GREEN),width,22,apply_edit_song);
      reaper.ImGui_SameLine(ctx)
      btn(T("es_apply_exit").."###es_apply_exit",action_color("es_apply_exit",C_GREEN),width,22,function()
        if apply_edit_song() then
          edit_song_open=false
        end
      end
      );
      reaper.ImGui_SameLine(ctx)
      ui_end_disabled()
      btn(T("es_exit").."###es_exit",action_color("es_exit",C_RED),width,22,function()
        edit_song_open=false
      end
      )
    end
    reaper.ImGui_End(ctx)
  end
end

-- Draft adapters retain the existing numeric-minute/timecode storage contract.


-- PREFERENCES

function setup_track_roles()
  local role_w=110
  for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do
    role_w=math.max(role_w,reaper.ImGui_CalcTextSize(ctx,T(row.label_key))+8)
  end
  local io_w=setup_io_width(true)
  for _,label in ipairs({T("bs_used"),"Pin","Live","Custom 1","Custom 2","GMA3","Type","Master","Audio","MIDI"}) do
    io_w=math.max(io_w,reaper.ImGui_CalcTextSize(ctx,label)+8)
  end
  io_w=math.ceil(io_w)
  local mute_w,type_w=io_w,io_w
  local widths={role_w,146,io_w,io_w,mute_w,mute_w,mute_w,mute_w,type_w,io_w,100}
  local options={height=setup_role_height(#DATA.TRACK_ROLE_ROWS)}
  if not begin_table("setup_track_roles",11,role_w,146,io_w,io_w,mute_w,mute_w,mute_w,mute_w,type_w,io_w,100,options) then
    return
  end
  local marks=setup_group_headers({{"Basic",0,4},{"Mute",4,4},{"Route",8,3}},widths)
  header_row({"Role",T("s_name"),T("bs_used"),"Pin","Live","Custom 1","Custom 2","GMA3","Type","Master",T("s_output")},{[3]=true,[4]=true,[5]=true,[6]=true,[7]=true,[8]=true,[9]=true,[10]=true})
  setup_header_boundaries(marks)
  for _,row in ipairs(DATA.TRACK_ROLE_ROWS) do
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0);
    reaper.ImGui_Text(ctx,T(row.label_key))
    reaper.ImGui_TableSetColumnIndex(ctx,1);
    cell_input(row.name,-1)
    reaper.ImGui_TableSetColumnIndex(ctx,2);
    cell_checkbox(row.enable,io_w)
    reaper.ImGui_TableSetColumnIndex(ctx,3);
    setup_pin_cell(row,io_w)
    for column,key in ipairs({"LIVE_MUTES","CUSTOM_MUTES","CUSTOM_MUTES_2","GMA3_MUTES"}) do
      reaper.ImGui_TableSetColumnIndex(ctx,column+3);
      setup_preset_cell(row,key,mute_w)
      if key=="GMA3_MUTES" and reaper.ImGui_IsItemHovered(ctx) then
        reaper.ImGui_SetTooltip(ctx,T("s_gma3_mute_tip"))
      end
    end
    local tr=find_track_by_role(row.key);
    local route=sd_str(row.route)
    reaper.ImGui_TableSetColumnIndex(ctx,8)
    local type_key='ROUTE_TYPE_'..row.key
    if btn(sd_str(type_key)..'###setup_midi_'..row.key,C_BLUE,type_w,UI_METRICS.control_height) then
      setup_draft[type_key]=sd_str(type_key)=='MIDI' and 'Audio' or 'MIDI'
      setup_draft[row.route]='None';
      route='None'
    end
    reaper.ImGui_TableSetColumnIndex(ctx,9);
    setup_master_cell(row,tr,io_w)
    reaper.ImGui_TableSetColumnIndex(ctx,10)
    setup_output_cell(row.route,sd_str(type_key),-1)
  end
  reaper.ImGui_EndTable(ctx)
end

function setup_marker_roles()
  local available=reaper.ImGui_GetContentRegionAvail(ctx)
  local no_width=math.max(28,reaper.ImGui_CalcTextSize(ctx,T("s_no"))+4)
  local name_width=math.max(90,available-(no_width+52*3+85*3)-8*4)
  local widths={no_width,name_width,52,52,52,85,85,85}
  if begin_table("setup_marker_roles",8,no_width,name_width,52,52,52,85,85,85,{fixed=true,width=available,height=setup_role_height(#DATA.MARKER_GROUPS+1,0,58)}) then
    local marks=setup_group_headers({{"Basic",0,4},{"REAPER",4,2},{"Show caller",6,2}},widths)
    header_row({T("s_no"),T("s_name"),T("s_active"),"Export",T("s_color"),T("s_hotkey"),T("s_cue_mode"),T("s_time_base")},{[3]=true,[4]=true,[5]=true,[6]=true,[7]=true,[8]=true})
    setup_header_boundaries(marks)
    for _,group in ipairs(DATA.MARKER_GROUPS) do
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0);
      reaper.ImGui_Text(ctx,tostring(group.id))
      reaper.ImGui_TableSetColumnIndex(ctx,1)
      setup_marker_name_cell(group,-1)
      reaper.ImGui_TableSetColumnIndex(ctx,2);
      cell_checkbox("MARKER_SETUP_ENABLE_"..group.key,52)
      reaper.ImGui_TableSetColumnIndex(ctx,3);
      cell_checkbox("MARKER_EXPORT_INCLUDE_"..group.key,52)
      reaper.ImGui_TableSetColumnIndex(ctx,4);
      cell_color_swatch("MARKER_SETUP_COLOR_"..group.key,52)
      reaper.ImGui_TableSetColumnIndex(ctx,5);
      setup_marker_shortcut_cell(group.id,"MARKER_SETUP_HOTKEY_"..group.key,-1)
      reaper.ImGui_TableSetColumnIndex(ctx,6);
      cell_combo("MARKER_CUE_MODE_"..group.key,{"","timecode","time","manual","feedback","info"},-1)
      reaper.ImGui_TableSetColumnIndex(ctx,7);
      cell_combo("MARKER_TIME_BASE_"..group.key,{"","timecode","song time"},-1)
    end
    reaper.ImGui_TableNextRow(ctx);
    reaper.ImGui_TableSetColumnIndex(ctx,5)
    reaper.ImGui_SetNextItemWidth(ctx,-1)
    setup_marker_shortcut_cell(0,"MARKER_SETUP_HOTKEY_GLOBAL",-1)
    reaper.ImGui_EndTable(ctx)
  end
  section_divider();
  reaper.ImGui_Text(ctx,T("s_base_names"));
  reaper.ImGui_SameLine(ctx)
  btn((sd_bool("MARKER_NAMES_UNLOCKED") and T("s_unlocked") or T("s_locked")).."###setup_base_names_lock",C_BLUE,80,UI_METRICS.control_height,function()
    setup_draft.MARKER_NAMES_UNLOCKED=sd_bool("MARKER_NAMES_UNLOCKED") and "0" or "1"
  end
  )
end

function setup_control_roles()
  CONTROL_SETUP.mapper_cache=CONTROL_SETUP.mapper_cache or {}
  CONTROL_SETUP.scan_budget=2;
  CONTROL_SETUP.rendering=true
  local ok,err=pcall(setup_control_roles_draw)
  CONTROL_SETUP.rendering=nil
  if not ok then
    error(err,0)
  end
end
function control_setup_schedule(entries)
  local now=reaper.time_precise();
  local pending={}
  for index,entry in ipairs(entries) do
    local cached=CONTROL_SETUP.mapper_cache[entry.track]
    if not cached or now-cached.time>=1 then
      pending[#pending+1]={track=entry.track,time=cached and cached.time or -math.huge,index=index}
    end
  end
  table.sort(pending,function(a,b)
    if a.time==b.time then
      return a.index<b.index
    end;
    return a.time<b.time
  end
  )
  CONTROL_SETUP.scan_allowed={}
  for index=1,math.min(2,#pending) do
    CONTROL_SETUP.scan_allowed[pending[index].track]=true
  end
end
-- FUTURE MIDI_ITEM: length + hotkey controls belong below these fixed Auto Patch / batch tools.
function setup_control_roles_draw()
  local entries=control_copy_tracks()
  control_setup_schedule(entries)
  local table_x=reaper.ImGui_GetCursorScreenPos(ctx)
  local table_width=reaper.ImGui_GetContentRegionAvail(ctx)
  local fix_x
  if begin_table("setup_control_roles",12,28,120,96,58,52,84,76,40,84,48,84,UI_METRICS.control_fix_width,{height=setup_role_height(math.max(1,#entries),300,28)}) then
    header_row({T("s_no"),T("s_name"),"Status",T("s_channel"),T("s_note"),T("s_output"),T("s_type"),"Pyro","MA3 Object","Number","Key",T("s_fix")})
    if #entries==0 then
      entries={{name=T("s_no_control"),empty=true}}
    end
    for row_no,entry in ipairs(entries) do
      local draft=not entry.empty and control_setup_row(entry)
      local channel,note,error_key
      if not entry.empty then
        channel,note,error_key=control_mapper_values(entry.track)
      end
      local function metadata(key)
        if entry.empty then
          return ""
        end
        local _,value=reaper.GetSetMediaTrackInfo_String(entry.track,"P_EXT:SHOWENGINE_"..key,"",false)
        return type(value)=="string" and value or ""
      end
      reaper.ImGui_TableNextRow(ctx)
      if not entry.empty and reaper.GetTrackColor and reaper.ImGui_TableSetBgColor then
        local color=reaper.GetTrackColor(entry.track)
        if type(color)=='number' and color~=0 then
          local r,g,b=reaper.ColorFromNative(color);
          reaper.ImGui_TableSetBgColor(ctx,reaper.ImGui_TableBgTarget_RowBg0(),col(r,g,b,UI_METRICS.table_track_tint_alpha))
        end
      end
      reaper.ImGui_TableSetColumnIndex(ctx,0);
      reaper.ImGui_Text(ctx,entry.index and tostring(row_no) or "")
      reaper.ImGui_TableSetColumnIndex(ctx,1);
      reaper.ImGui_TextWrapped(ctx,entry.name)
      reaper.ImGui_TableSetColumnIndex(ctx,2)
      if not entry.empty and error_key then
        local error_color=math.floor(reaper.time_precise()*2)%2==0 and C_YELL or C_RED
        local status=error_key=="hc_fx_missing" and T("s_missing_fx")
        or error_key=="hc_fx_bypass" and "Bypassed"
        or error_key=="hc_fx_offline" and "Offline"
        or error_key=="hc_fx_duplicate" and "Multiple FX"
        or error_key=="hc_midi_setup" and "Invalid value"
        or error_key=='hc_fx_scan_pending' and T('hc_fx_scan_pending')
        or error_key=='hc_fx_scan_limit' and T('hc_fx_scan_limit')
        or error_key=='hc_fx_channel_missing' and T('s_control_missing_channel')
        or error_key=='hc_fx_note_missing' and T('s_control_missing_note')
        or T("s_missing_control")
        btn(status.."###setup_jsfx_error_"..entry.index,error_color,-1,UI_METRICS.control_height)
        if reaper.ImGui_IsItemHovered(ctx) then
          reaper.ImGui_SetTooltip(ctx,T(error_key))
        end
      else
        reaper.ImGui_TextColored(ctx,C_GREEN,entry.empty and "" or T("status_ok"))
      end
      reaper.ImGui_TableSetColumnIndex(ctx,3);
      if draft then
        control_setup_input(draft,"CHANNEL","setup_CHANNEL_"..entry.guid,-1)
      end
      reaper.ImGui_TableSetColumnIndex(ctx,4);
      if draft then
        control_setup_input(draft,"NOTE","setup_NOTE_"..entry.guid,-1)
      end
      reaper.ImGui_TableSetColumnIndex(ctx,5)
      if draft then
        local options,captions=control_midi_options(draft.OUTPUT);
        control_setup_combo(draft,"OUTPUT","setup_out_"..entry.guid,options,-1,captions)
      end
      reaper.ImGui_TableSetColumnIndex(ctx,7)
      if draft then
        local changed,on=io_button("setup_pyro_"..entry.guid,draft.PYRO=="1",40);
        if changed then
          control_setup_set(draft,"PYRO",on and "1" or "0")
        end
      end
      reaper.ImGui_TableSetColumnIndex(ctx,6);
      if draft then
        control_setup_type_cell(draft,-1)
      end
      reaper.ImGui_TableSetColumnIndex(ctx,8);
      if draft then
        control_setup_combo(draft,"MA3_OBJECT","setup_object_"..entry.guid,{"","SEQ","macro","plugin","group","world"},-1)
      end
      reaper.ImGui_TableSetColumnIndex(ctx,9);
      if draft then
        control_setup_input(draft,"MA3_NUMBER","setup_number_"..entry.guid,-1)
      end
      reaper.ImGui_TableSetColumnIndex(ctx,10);
      if draft then
        control_setup_combo(draft,"MA3_KEY","setup_key_"..entry.guid,{"","flash","go+","go-","kill","learn","on","off","temp","toggle","top","goto","load"},-1)
      end
      reaper.ImGui_TableSetColumnIndex(ctx,11);
      fix_x=reaper.ImGui_GetCursorScreenPos(ctx)
      if draft then
        btn(T("s_fix").."###setup_fix_"..entry.guid,C_BLUE,UI_METRICS.control_fix_width,UI_METRICS.control_height,function()
          CONTROL_SETUP.fix_pending=entry.guid
        end
        )
      end
    end
    reaper.ImGui_EndTable(ctx)
  end
  -- Footer follows the existing Fix column's horizontal scroll, outside the vertically scrolling rows.
  if fix_x and fix_x>=table_x and fix_x+UI_METRICS.control_fix_width<=table_x+table_width then
    local parent_x=reaper.ImGui_GetCursorScreenPos(ctx)
    reaper.ImGui_SetCursorPosX(ctx,reaper.ImGui_GetCursorPosX(ctx)+fix_x-parent_x)
    btn(T("s_fix_all").."###setup_fix_jsfx",C_BLUE,UI_METRICS.control_fix_width,UI_METRICS.control_height,function()
      CONTROL_SETUP.fix_pending="ALL"
    end
    )
  else
    reaper.ImGui_Dummy(ctx,0,UI_METRICS.control_height)
  end

  section_divider()
  local available=reaper.ImGui_GetContentRegionAvail(ctx)
  local patch_w=math.min(340,available)
  local setter_w=available-patch_w-SPACING
  local function patch_table()
    reaper.ImGui_Text(ctx,T("s_auto_patch"))
    if begin_table("setup_auto_patch",3,110,110,110,{fixed=true,width=patch_w-4}) then
      header_row({T("s_parameter"),T("s_start_value"),T("s_step_value")},{false,true,true})
      for i,label in ipairs({T("s_channel"),T("s_note"),"MA3 item number",T("s_range")}) do
        reaper.ImGui_TableNextRow(ctx)
        reaper.ImGui_TableSetColumnIndex(ctx,0);
        reaper.ImGui_TextWrapped(ctx,label)
        for column=1,2 do
          reaper.ImGui_TableSetColumnIndex(ctx,column);
          reaper.ImGui_SetNextItemWidth(ctx,-1)
          local key=i.."_"..column
          local changed,value=reaper.ImGui_InputTextWithHint(ctx,"##setup_patch_"..key,i==4 and (column==1 and "From" or "To") or "",CONTROL_SETUP.patch[key] or "")
          if changed then
            CONTROL_SETUP.patch[key]=value
          end
          if reaper.ImGui_IsItemHovered(ctx,reaper.ImGui_HoveredFlags_AllowWhenDisabled()) then
            reaper.ImGui_SetTooltip(ctx,i==4 and "Empty From/To = full range." or "Empty parameter = keep its current values.")
          end
        end
      end
      reaper.ImGui_TableNextRow(ctx);
      reaper.ImGui_TableSetColumnIndex(ctx,2)
      local width=reaper.ImGui_GetContentRegionAvail(ctx);
      reaper.ImGui_SetCursorPosX(ctx,reaper.ImGui_GetCursorPosX(ctx)+math.max(0,width-72))
      btn(T("s_patch").."###setup_patch_apply",C_BLUE,72,UI_METRICS.control_height,function()
        CONTROL_SETUP.batch_pending={kind="patch"}
      end
      )
      reaper.ImGui_EndTable(ctx)
    end
  end
  local function setter_table()
    reaper.ImGui_Text(ctx,T('s_control_global_apply'))
    local width=math.min(336,(reaper.ImGui_GetContentRegionAvail(ctx)));
    local column=math.max(60,(width-20)/4)
    if begin_table('setup_control_global',4,column,column,column,column,{fixed=true,width=width}) then
      local values=CONTROL_SETUP.global
      header_row({'MA3 Object','Key','Number from','Number step'},{true,true,true,true})
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0)
      control_setup_combo(values,'MA3_OBJECT','setup_global_object',{'','SEQ','macro','plugin','group','world'},-1)
      reaper.ImGui_TableSetColumnIndex(ctx,1)
      control_setup_combo(values,'MA3_KEY','setup_global_key',{'','flash','go+','go-','kill','learn','on','off','temp','toggle','top','goto','load'},-1)
      reaper.ImGui_TableSetColumnIndex(ctx,2)
      setup_pending_control('Number from','global_number_pending','text','',nil,-1)
      reaper.ImGui_TableSetColumnIndex(ctx,3)
      setup_pending_control('Number step','global_step_pending','text','1',nil,-1)
      header_row({'Pyro',T('s_type'),'',T('s_output')},{true,true,true,true})
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0)
      setup_pending_control('Pyro','global_pyro_pending','combo','Off',{'Off','On'},-1)
      reaper.ImGui_TableSetColumnIndex(ctx,1)
      control_setup_type_cell(values,-1)
      reaper.ImGui_TableSetColumnIndex(ctx,3)
      local options,captions=control_midi_options(values.OUTPUT,true)
      control_setup_combo(values,'OUTPUT','setup_global_output',options,-1,captions)
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0)
      reaper.ImGui_Text(ctx,T('s_range'))
      for column,key in ipairs({'FROM','TO'}) do
        reaper.ImGui_TableSetColumnIndex(ctx,column)
        reaper.ImGui_SetNextItemWidth(ctx,-1)
        local changed,value=reaper.ImGui_InputTextWithHint(ctx,'##setup_global_'..key,key=='FROM' and 'From' or 'To',values[key] or '')
        if changed then values[key]=value end
      end
      reaper.ImGui_TableSetColumnIndex(ctx,3)
      btn(T('setup_apply')..'###setup_global_apply',C_BLUE,-1,UI_METRICS.control_height,function()
        CONTROL_SETUP.batch_pending={kind='global'}
      end)
      reaper.ImGui_EndTable(ctx)
    end
  end

  if setter_w>=340 then
    if reaper.ImGui_BeginChild(ctx,"setup_patch_panel",patch_w,245,0) then
      patch_table();
      reaper.ImGui_EndChild(ctx)
    end
    reaper.ImGui_SameLine(ctx)
    if reaper.ImGui_BeginChild(ctx,"setup_global_panel",setter_w,245,0) then
      setter_table();
      reaper.ImGui_EndChild(ctx)
    end
  else
    patch_table();
    section_divider();
    setter_table()
  end
end

-- SETUP PAGES

function setup_playback(live)
  local playback_options={"STOP","KEEP"}
  if live and sd_str("LIVE_STEP_PLAYBACK")=="START" then
    playback_options[#playback_options+1]="START"
  end
  local shared_layout
  if live then
    local label_width=0;
    local control_width=110
    for _,key in ipairs({"s_playback_end","s_playback_after","s_playback_clock","live_setlist","live_nav","live_mutes"}) do
      label_width=math.max(label_width,reaper.ImGui_CalcTextSize(ctx,T(key))+8)
    end
    for _,options in ipairs({DATA.REGION_END_OPTIONS,playback_options,DATA.LIVE_ACCESS_OPTIONS}) do
      for _,option in ipairs(options) do
        local caption=TEXTS["s_option_"..option] and T("s_option_"..option) or option;
        control_width=math.max(control_width,reaper.ImGui_CalcTextSize(ctx,caption)+30)
      end
    end
    local available=reaper.ImGui_GetContentRegionAvail(ctx)
    shared_layout={label_width=math.min(label_width,available-control_width-8),control_width=control_width}
  end
  setup_fields("setup_playback_"..(live and "live" or "standard"),{
    {"s_playback_end",live and "LIVE_REGION_END_BEHAVIOR" or "REGION_END_BEHAVIOR","combo",options=DATA.REGION_END_OPTIONS,tip="s_tip_end"},
    {"s_playback_after",live and "LIVE_STEP_PLAYBACK" or "STANDARD_STEP_PLAYBACK","combo",options=playback_options,tip="s_tip_after"},
    {"s_playback_clock",live and "LIVE_CLOCK_AUTO" or "CLOCK_AUTO","io",tip="s_tip_clock"},
  },shared_layout)
  if live then
    section_divider();
    reaper.ImGui_Text(ctx,T("s_safety"))
    setup_fields("setup_live_safety",{
      {"live_setlist","LIVE_SETLIST","combo",options=DATA.LIVE_ACCESS_OPTIONS,tip="s_tip_safety"},
      {"live_nav","LIVE_NAV","combo",options=DATA.LIVE_ACCESS_OPTIONS,tip="s_tip_safety"},
      {"live_mutes","LIVE_MUTES_ACCESS","combo",options=DATA.LIVE_ACCESS_OPTIONS,tip="s_tip_safety"},
    },shared_layout)
  end
end

function setup_song_management()
  reaper.ImGui_Text(ctx,T("bs_show_data"))
  if begin_table("setup_band",1,1) then
    export_grid_row({T("bs_band_name")});
    reaper.ImGui_TableNextRow(ctx);
    reaper.ImGui_TableSetColumnIndex(ctx,0);
    cell_input("SHOW_BAND_NAME",-1);
    reaper.ImGui_EndTable(ctx)
  end
  if begin_table("setup_venue_date",2,1,1) then
    export_grid_row({T("bs_venue"),T("bs_date")});
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0);
    cell_input("SHOW_VENUE",-1)
    reaper.ImGui_TableSetColumnIndex(ctx,1)
    local date_width=reaper.ImGui_GetContentRegionAvail(ctx)
    local changed,value=manager_date_widget("setup_date",sd_str("SHOW_DATE"),date_width,nil,UI_METRICS.control_height)
    if changed then
      setup_draft.SHOW_DATE=value
    end
    reaper.ImGui_EndTable(ctx)
  end
  section_divider();
  reaper.ImGui_Text(ctx,T("cs_defaults"))
  if begin_table("setup_defaults_grid",3,1,1,1) then
    export_grid_row({T("s_first_position"),T("s_song_gap"),T("s_song_duration")})
    reaper.ImGui_TableNextRow(ctx)
    for i,key in ipairs({"FIRST_START_MIN","SONG_GAP_MIN","SONG_LEN_MIN"}) do
      reaper.ImGui_TableSetColumnIndex(ctx,i-1);
      setup_time_input(key,"duration")
    end
    export_grid_row({"BPM",T("s_beat_unit"),T("s_time_signature")})
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0);
    setup_time_input("DEFAULT_BPM","bpm")
    reaper.ImGui_TableSetColumnIndex(ctx,1);
    cell_combo("DEFAULT_BASIS",DATA.BASIS_OPTIONS,-1)
    reaper.ImGui_TableSetColumnIndex(ctx,2);
    setup_draft.DEFAULT_CLICK=meter_input("setup_DEFAULT_CLICK",sd_str("DEFAULT_CLICK"),reaper.ImGui_GetContentRegionAvail(ctx))
    export_grid_row({T("cs_first_tc"),T("s_tc_gap"),"Timecode FPS"})
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0);
    setup_time_input("FIRST_TIMECODE","tc")
    reaper.ImGui_TableSetColumnIndex(ctx,1);
    setup_time_input("TIMECODE_STEP","tc")
    reaper.ImGui_TableSetColumnIndex(ctx,2);
    cell_combo("DEFAULT_FPS",DATA.FPS_OPTIONS,-1)
    reaper.ImGui_EndTable(ctx)
  end
  section_divider();
  setup_fields("setup_hd_mode",{{"s_hd_layout","CREATE_SPLIT_MODE","combo",options=DATA.SPLIT_MODE_OPTIONS}})
end

function setup_export_folders()
  local selected_block=setup_page=="IMPORT" and 2 or 1
  for block=selected_block,selected_block do
    reaper.ImGui_Text(ctx,T(block==1 and "path_outputs" or "path_inputs"))
    if begin_table("setup_folders_"..block,3,90,130,72) then
      header_row({T("s_type"),T("s_path"),""})
      for i=(block-1)*6+1,block*6 do
        local row=DATA.PATH_ROWS[i]
        reaper.ImGui_TableNextRow(ctx)
        reaper.ImGui_TableSetColumnIndex(ctx,0);
        reaper.ImGui_Text(ctx,({"Setlist","Markers","SE setlist","MA3 TC","MA3 MIDI","MA3 OSC","SE setlist","Audio","Timecode","MIDI / control","Video","Logo"})[i]);
        if reaper.ImGui_IsItemHovered(ctx) then
          reaper.ImGui_SetTooltip(ctx,T(row.label))
        end
        reaper.ImGui_TableSetColumnIndex(ctx,1)
        reaper.ImGui_SetNextItemWidth(ctx,-1)
        local changed,value=reaper.ImGui_InputTextWithHint(ctx,"##"..row.key,path_default(row.key,setup_draft),sd_str(row.key))
        if changed then
          setup_draft[row.key]=value;
          if row.key:match("^INPUT_") then
            setup_draft["LAST_"..row.key]=""
          end
        end
        if reaper.ImGui_IsItemHovered(ctx) then
          reaper.ImGui_SetTooltip(ctx,path_default(row.key,setup_draft))
        end
        reaper.ImGui_TableSetColumnIndex(ctx,2)
        btn(T("ex_browse").."###setup_browse_"..row.key,C_BLUE,72,UI_METRICS.control_height,function()
          local folder=path_browse(3,T(row.label),path_default(row.key,setup_draft))
          if folder then
            setup_draft[row.key]=path_store(folder);
            if row.key:match("^INPUT_") then
              setup_draft["LAST_"..row.key]=""
            end
          end
        end
        )
      end
      reaper.ImGui_EndTable(ctx)
    end
  end
end

function setup_ma3()
  if begin_table("setup_ma3_switches",3,1,1,1) then
    reaper.ImGui_TableNextRow(ctx)
    for i,label in ipairs({"GrandMA3",T("s_send_osc"),T("s_receive_osc")}) do
      reaper.ImGui_TableSetColumnIndex(ctx,i-1);
      table_row_label(label,"setup_ma3_label_"..i)
    end
    reaper.ImGui_TableNextRow(ctx)
    for i,key in ipairs({"enable","send","receive"}) do
      reaper.ImGui_TableSetColumnIndex(ctx,i-1);
      setup_future("io","setup_ma3_"..key,false,nil,-1)
    end
    reaper.ImGui_EndTable(ctx)
  end
  section_divider()
  if begin_table("setup_ma3_network",2,1,1) then
    export_grid_row({"MA3 IP",T("s_midi_device")});
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0);
    reaper.ImGui_SetNextItemWidth(ctx,-1);
    reaper.ImGui_BeginDisabled(ctx)
    reaper.ImGui_InputTextWithHint(ctx,"##setup_osc_ma3_ip","127.0.0.1","");
    reaper.ImGui_EndDisabled(ctx)
    if reaper.ImGui_IsItemHovered(ctx,reaper.ImGui_HoveredFlags_AllowWhenDisabled()) then
      reaper.ImGui_SetTooltip(ctx,"Same computer: 127.0.0.1. Separate computer/console: MA3 network IP.")
    end
    reaper.ImGui_TableSetColumnIndex(ctx,1);
    setup_future("combo","setup_ma3_midi","",{""},-1)
    export_grid_row({T("s_osc_out_port"),T("s_osc_in_port")});
    reaper.ImGui_TableNextRow(ctx)
    for i,hint in ipairs({"8000","8001"}) do
      reaper.ImGui_TableSetColumnIndex(ctx,i-1);
      reaper.ImGui_SetNextItemWidth(ctx,-1);
      reaper.ImGui_BeginDisabled(ctx)
      reaper.ImGui_InputTextWithHint(ctx,"##setup_osc_port_"..i,hint,"");
      reaper.ImGui_EndDisabled(ctx)
      if reaper.ImGui_IsItemHovered(ctx,reaper.ImGui_HoveredFlags_AllowWhenDisabled()) then
        reaper.ImGui_SetTooltip(ctx,i==1 and "SE send destination port = MA3 receive port." or "SE receive port = MA3 send destination port. Same-computer listeners need distinct ports.")
      end
    end
    reaper.ImGui_EndTable(ctx)
  end
  section_divider();
  reaper.ImGui_Text(ctx,T("s_controls"))
  local available,remaining_h=reaper.ImGui_GetContentRegionAvail(ctx)
  local io_w=setup_io_width(false)
  local command_w=math.max(70,available-70-io_w-74-16)
  local rows={}
  for i,row in ipairs(DATA.SETUP_OSC_ROWS) do
    rows[#rows+1]={name=({"Create song","Edit song","Delete song","Go","Stop","Prev song","Next song","Add Light","Select song","Current song","Setlist"})[i],direction=row.direction,tip=row.tip,example=row.command or row.address,active=false,kind="command"}
  end
  for _,row in ipairs({{"Name",true,"NAME"},{"BPM",true,"BPM"},{"Info",true,"INFO"},{"Actual",true,"ACTUAL"},{"Duration",false,"DURATION"},{"Timecode start",false,"TC_START"}}) do
    rows[#rows+1]={name=row[1],active=row[2],direction="SE → MA",kind="variable",variable_key="OSC_VARIABLE_"..row[3]}
  end
  if begin_table("setup_osc_control",4,70,io_w,74,command_w,{fixed=true,width=available,height=math.max(50,math.min(setup_role_height(#rows,70,28),remaining_h-UI_METRICS.control_height-SPACING*4-10)),scroll_y=true}) then
    header_row({T("s_name"),T("s_active"),T("s_direction"),"Command /\nVariable"})
    for i,row in ipairs(rows) do
      reaper.ImGui_TableNextRow(ctx)
      reaper.ImGui_TableSetColumnIndex(ctx,0);
      reaper.ImGui_TextWrapped(ctx,row.name)
      if row.tip and reaper.ImGui_IsItemHovered(ctx) then
        reaper.ImGui_SetTooltip(ctx,T(row.tip))
      end
      reaper.ImGui_TableSetColumnIndex(ctx,1);
      setup_future("io","setup_osc_active_"..i,row.active,nil,io_w)
      reaper.ImGui_TableSetColumnIndex(ctx,2);
      setup_future("combo","setup_osc_direction_"..i,row.direction,{row.direction},-1)
      reaper.ImGui_TableSetColumnIndex(ctx,3);
      reaper.ImGui_SetNextItemWidth(ctx,-1)
      if row.variable_key then
        local changed,value=reaper.ImGui_InputTextWithHint(ctx,"##setup_osc_variable_"..i,"[variable]",sd_str(row.variable_key))
        if changed then
          setup_draft[row.variable_key]=value
        end
      else
        reaper.ImGui_BeginDisabled(ctx);
        reaper.ImGui_InputTextWithHint(ctx,"##setup_osc_command_"..i,"[command]","");
        reaper.ImGui_EndDisabled(ctx)
      end
      if reaper.ImGui_IsItemHovered(ctx,reaper.ImGui_HoveredFlags_AllowWhenDisabled()) then
        reaper.ImGui_SetTooltip(ctx,row.kind=="command" and (row.example or "") or (row.name=="Actual" and "Selected song name. Variable naming is not connected yet." or T("s_tip_variable")))
      end
    end
    reaper.ImGui_EndTable(ctx)
  end
  section_divider();
  reaper.ImGui_BeginDisabled(ctx);
  btn(T("s_setup_export").."###setup_ma3_export",C_BLUE,110,UI_METRICS.control_height);
  reaper.ImGui_EndDisabled(ctx)
end


function setup_pending_control(label,id,kind,value,options,width)
  reaper.ImGui_BeginDisabled(ctx)
  if kind=="combo" then ui_choice("##"..id,value,options,width)
  else btn(value.."###"..id,C_INPUT,width,UI_METRICS.control_height) end
  reaper.ImGui_EndDisabled(ctx)
  if reaper.ImGui_IsItemHovered(ctx,reaper.ImGui_HoveredFlags_AllowWhenDisabled()) then
    reaper.ImGui_SetTooltip(ctx,T("s_not_connected").." — "..label)
  end
end

function setup_customization()
  local available=reaper.ImGui_GetContentRegionAvail(ctx)
  local label_w=74
  local cell_w=math.max(50,(available-label_w-12)/2)
  local function grid(id)
    return begin_table(id,3,label_w,cell_w,cell_w,{fixed=true,width=available})
  end
  if grid("setup_language") then
    header_row({"Basic",T("cu_language"),T("s_open_direction")},{false,true,true})
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,1);cell_combo("UI_LANGUAGE",DATA.LANGUAGE_OPTIONS,-1)
    reaper.ImGui_TableSetColumnIndex(ctx,2)
    cell_combo("UI_OPEN_DIRECTION",{"LEFT","RIGHT","CENTER"},-1,{T("s_direction_left"),T("s_direction_right"),T("s_direction_center")})
    reaper.ImGui_EndTable(ctx)
  end
  section_divider()
  if grid("setup_palettes") then
    header_row({"",T("cu_palette"),T("s_export_palette")},{false,true,true})
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,1);cell_combo("UI_PALETTE_PACK",DATA.PALETTE_OPTIONS,-1)
    reaper.ImGui_TableSetColumnIndex(ctx,2);cell_combo("EXPORT_PALETTE_PACK",DATA.PALETTE_OPTIONS,-1)
    reaper.ImGui_TableNextRow(ctx)
    for column=1,2 do
      reaper.ImGui_TableSetColumnIndex(ctx,column)
      reaper.ImGui_PushID(ctx,"setup_palette_"..column)
      draw_palette_preview(sd_str(column==1 and "UI_PALETTE_PACK" or "EXPORT_PALETTE_PACK"))
      reaper.ImGui_PopID(ctx)
    end
    reaper.ImGui_EndTable(ctx)
  end
  section_divider()
  if grid("setup_mode_grid") then
    header_row({"","Standard","Live"},{false,true,true})
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0);reaper.ImGui_TextWrapped(ctx,T("grid_cols"))
    reaper.ImGui_TableSetColumnIndex(ctx,1);cell_combo("GRID_COLUMNS",{"1","2","3","4","5","6","7","8"},-1)
    reaper.ImGui_TableSetColumnIndex(ctx,2);cell_combo("LIVE_GRID_COLUMNS",{"1","2","3","4","5","6","7","8"},-1)
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0);reaper.ImGui_TextWrapped(ctx,T("s_hide_inactive"))
    for column,key in ipairs({"SHOW_INACTIVE_SONGS","LIVE_SHOW_INACTIVE_SONGS"}) do
      reaper.ImGui_TableSetColumnIndex(ctx,column)
      local changed,hidden=io_button("hide_"..key,not sd_bool(key),-1)
      if changed then setup_draft[key]=hidden and "0" or "1" end
    end
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0);reaper.ImGui_TextWrapped(ctx,T("s_live_fullscreen"))
    reaper.ImGui_TableSetColumnIndex(ctx,1);ui_begin_disabled(true);io_button("standard_fullscreen",false,-1);ui_end_disabled()
    reaper.ImGui_TableSetColumnIndex(ctx,2);cell_checkbox("LIVE_FULLSCREEN",-1)
    reaper.ImGui_EndTable(ctx)
  end
end


function health_draw_update_row(row,compact)
  reaper.ImGui_TableNextRow(ctx)
  reaper.ImGui_TableSetColumnIndex(ctx,0)
  local color=row.child and C_GREY or (row.level==0 and C_GREEN or row.level==1 and C_YELL or row.level>1 and C_RED or C_GREY)
  reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_Text(),color)
  reaper.ImGui_Text(ctx,(row.child and " > " or "")..row.label)
  reaper.ImGui_TableSetColumnIndex(ctx,1)
  reaper.ImGui_Text(ctx,row.installed or row.detail)
  if reaper.ImGui_IsItemHovered(ctx) then reaper.ImGui_SetTooltip(ctx,row.detail) end
  reaper.ImGui_PopStyleColor(ctx)
  if row.child then return end
  reaper.ImGui_TableSetColumnIndex(ctx,2)
  ui_begin_disabled(not row.update or not row.url or health_updates.running)
  btn(T("hc_update_action").."###hc_update_"..row.label,C_BLUE,-1,UI_METRICS.update_row_height,function()
    health_open_update(row.url)
  end)
  ui_end_disabled()
end

function setup_about()
  if begin_table("setup_about_intro",2,160,300) then
    reaper.ImGui_TableNextRow(ctx)
    reaper.ImGui_TableSetColumnIndex(ctx,0)
    local logo_w=math.min(120,reaper.ImGui_GetContentRegionAvail(ctx));
    local x,y=reaper.ImGui_GetCursorScreenPos(ctx);
    if asset_draw("setup_b2",x,y,logo_w,80) then
      reaper.ImGui_Dummy(ctx,logo_w,80)
    end
    reaper.ImGui_TableSetColumnIndex(ctx,1)
    reaper.ImGui_TextWrapped(ctx,"ShowEngine by Horpi");
    reaper.ImGui_TextWrapped(ctx,T("s_about_description"))
    reaper.ImGui_EndTable(ctx)
  end
  section_divider();
  status_check_quick()
  health_draw_update_panel("setup_updates")
  section_divider();
  local health_w=math.max(UI_METRICS.update_button_width,reaper.ImGui_CalcTextSize(ctx,T("adv_health"))+12)
  reaper.ImGui_SetCursorPosX(ctx,reaper.ImGui_GetCursorPosX(ctx)+math.max(0,(reaper.ImGui_GetContentRegionAvail(ctx)-health_w)/2))
  btn(T("adv_health").."###setup_health",C_BLUE,health_w,UI_METRICS.update_row_height,run_health_check_report)
  local help_w=health_w
  reaper.ImGui_SetCursorPosX(ctx,reaper.ImGui_GetCursorPosX(ctx)+math.max(0,(reaper.ImGui_GetContentRegionAvail(ctx)-help_w)/2))
  btn(T("s_help").."###setup_help",C_BLUE,help_w,UI_METRICS.update_row_height,function()
    reaper.ShowMessageBox(T("s_quick_help"),T("s_help").." — ShowEngine",0)
  end)
end

function draw_setup_page()
  if setup_page=="TRACKS" then
    setup_track_roles()
  elseif setup_page=="MARKERS" then
    setup_marker_roles()
  elseif setup_page=="CONTROL" then
    setup_control_roles()
  elseif setup_page=="STANDARD" or setup_page=="LIVE" then
    setup_playback(setup_page=="LIVE")
  elseif setup_page=="SONGS" then
    setup_song_management()
  elseif setup_page=="IMPORT" or setup_page=="EXPORT" then
    setup_export_folders()
  elseif setup_page=="MA3" then
    setup_ma3()
  elseif setup_page=="CUSTOMIZE" then
    setup_customization()
  elseif setup_page=="ABOUT" then
    setup_about()
  end
end

function render_setup()
  if not setup_draft then
    reset_setup_draft()
  end
  local screen_w,screen_h=reaper.ImGui_Viewport_GetWorkSize(reaper.ImGui_GetMainViewport(ctx))
  local sidebar_w,content_w=setup_dimensions()
  -- One height for every category, using the base 11-row GUI dimensions.
  local base_height=11*(BTN_H+SPACING)-SPACING+5*BTN_H
  local pane_h=math.max(270,math.min(base_height,screen_h-220))
  reaper.ImGui_Text(ctx,T("setup_title"));
  section_divider()
  if reaper.ImGui_BeginChild(ctx,"setup_sidebar",sidebar_w,pane_h,0) then
    for _,category in ipairs(DATA.SETUP_CATEGORIES) do
      btn(T(category.label).."###setup_category_"..category.key,setup_category==category.key and C_CYAN or C_BLUE,sidebar_w-8,36,function()
        setup_select_category(category.key)
      end
      )
    end
    reaper.ImGui_EndChild(ctx)
  end
  reaper.ImGui_SameLine(ctx)
  if reaper.ImGui_BeginChild(ctx,"setup_right",content_w,pane_h,0) then
    draw_setup_tabs()
    local _,height=reaper.ImGui_GetContentRegionAvail(ctx)
    local fixed_page=setup_page=="CONTROL" or setup_page=="MA3"
    local content_flags=fixed_page and (reaper.ImGui_WindowFlags_NoScrollbar() | reaper.ImGui_WindowFlags_NoScrollWithMouse()) or 0
    if reaper.ImGui_BeginChild(ctx,"setup_content_"..setup_page,content_w,math.max(80,height-4),0,content_flags) then
      reaper.ImGui_PushStyleVar(ctx,reaper.ImGui_StyleVar_CellPadding(),2,2)
      reaper.ImGui_PushStyleVar(ctx,reaper.ImGui_StyleVar_FramePadding(),4,math.max(0,(26-reaper.ImGui_GetTextLineHeight(ctx))/2))
      draw_setup_page()
      reaper.ImGui_PopStyleVar(ctx,2)
      reaper.ImGui_EndChild(ctx)
    end
    reaper.ImGui_EndChild(ctx)
  end
  if setup_message~="" then
    local summary=tostring(setup_message):match('^[^\r\n]+') or T('s_route_write_error')
    summary=summary:gsub('^.-%.lua:%d+:%s*','')
    local valid,stop=pcall(utf8.offset,summary,181)
    if valid and stop then
      summary=summary:sub(1,stop-1)..'…'
    elseif not valid then
      summary=summary:sub(1,180)..'…'
    end
    reaper.ImGui_TextWrapped(ctx,summary)
    if summary~=setup_message then
      btn(T('s_details')..'###setup_error_details',C_BLUE,72,UI_METRICS.control_height,function()
        reaper.ImGui_OpenPopup(ctx,'setup_error_details')
      end
      )
      if reaper.ImGui_BeginPopup(ctx,'setup_error_details') then
        if reaper.ImGui_BeginChild(ctx,'setup_error_text',480,160,0) then
          reaper.ImGui_TextWrapped(ctx,tostring(setup_message));
          reaper.ImGui_EndChild(ctx)
        end
        reaper.ImGui_EndPopup(ctx)
      end
    end
  end
  section_divider()
  local width=math.floor((sidebar_w+content_w-SPACING)/3)
  btn(T("setup_save").."###setup_save",C_GREEN,width,BTN_H,function()
    CONFIG_CORE.apply(true)
  end
  );
  reaper.ImGui_SameLine(ctx)
  btn(T("setup_apply").."###setup_apply",C_YELL,width,BTN_H,function()
    CONFIG_CORE.apply(false)
  end
  );
  reaper.ImGui_SameLine(ctx)
  btn(T("setup_cancel").."###setup_cancel",C_RED,width,BTN_H,CONFIG_CORE.cancel)
end

-- ---- Main tabs ----

-- MAIN

function draw_main_tabs()
  reaper.ImGui_Separator(ctx)
  local width=math.floor((ROW_W_TOTAL-SPACING*2)/3)
  for i,entry in ipairs({{"HOME","tab_songs"},{"MANAGER","tab_manager"},{"EXPORT","tab_export"}}) do
    local blocked=setlist_edit_mode or new_song_open or edit_song_open
    ui_begin_disabled(blocked)
    btn(T(entry[2]).."###main_tab_"..entry[1],main_tab==entry[1] and C_CYAN or C_BLUE,width,UI_METRICS.control_height,function()
      main_tab=entry[1]
    end
    )
    ui_end_disabled()
    if i<3 then
      reaper.ImGui_SameLine(ctx)
    end
  end
end

-- ---- Header ----
function clock_display_color()
  if clock_mode=="SYSTEM" then
    return C_CLOCK_SYSTEM
  end
  if not tc_clock_active then
    return C_CLOCK_PASSIVE
  end
  if tc_clock_muted and math.floor(reaper.time_precise()*2)%2~=0 then
    return C_YELL
  end
  return C_CLOCK_ACTIVE
end


-- All header glyphs use the same centered bounds and stroke; no font-dependent emoji.
function ui_symbol_button(id,symbol,bg,action)
  local pressed=btn("###"..id,bg,HDR_ICON_W,HDR_ICON_H)
  local x,y=reaper.ImGui_GetItemRectMin(ctx)
  local right,bottom=reaper.ImGui_GetItemRectMax(ctx)
  local cx,cy=(x+right)/2,(y+bottom)/2
  local radius=math.min(right-x,bottom-y)*0.30
  local draw=reaper.ImGui_GetWindowDrawList(ctx)
  local color=C_TEXT
  local function line(ax,ay,bx,by)
    reaper.ImGui_DrawList_AddLine(draw,cx+ax,cy+ay,cx+bx,cy+by,color,UI_METRICS.icon_stroke)
  end
  if symbol=="close" then
    line(-radius,-radius,radius,radius);line(-radius,radius,radius,-radius)
  elseif symbol=="live" then
    line(-radius,-radius*0.7,radius,-radius*0.7)
    line(radius,-radius*0.7,radius,radius*0.5)
    line(radius,radius*0.5,-radius,radius*0.5)
    line(-radius,radius*0.5,-radius,-radius*0.7)
    line(-radius*0.45,radius,radius*0.45,radius)
    line(0,radius*0.5,0,radius)
    line(-radius*0.15,-radius*0.35,radius*0.35,-radius*0.1)
    line(radius*0.35,-radius*0.1,-radius*0.15,radius*0.15)
    line(-radius*0.15,radius*0.15,-radius*0.15,-radius*0.35)
  elseif symbol=="setup" then
    for i=0,7 do
      local angle=i*math.pi/4
      line(math.cos(angle)*radius*0.6,math.sin(angle)*radius*0.6,math.cos(angle)*radius,math.sin(angle)*radius)
      local next_angle=angle+math.pi/4
      line(math.cos(angle)*radius*0.6,math.sin(angle)*radius*0.6,math.cos(next_angle)*radius*0.6,math.sin(next_angle)*radius*0.6)
    end
  elseif symbol=="clean" then
    line(-radius,-radius*0.7,radius,-radius*0.7)
    line(-radius*0.65,-radius*0.4,-radius*0.5,radius)
    line(radius*0.65,-radius*0.4,radius*0.5,radius)
    line(-radius*0.5,radius,radius*0.5,radius)
    line(-radius*0.3,-radius,radius*0.3,-radius)
    line(0,-radius*0.2,0,radius*0.7)
  end
  if pressed and action then safe_call(action,id) end
  return pressed
end

function ui_large_clock(width,height)
  local value=tc_clock_str
  -- Keep formatting separate from the stored/generator timecode.
  if clock_mode=="TC" then value=FORMAT.timecode(tc_clock_str) else value=tc_clock_str end
  local can_scale=reaper.ImGui_DrawList_AddTextEx and reaper.ImGui_GetFont and reaper.ImGui_GetFontSize
  btn((can_scale and "" or value).."###clock",clock_display_color(),width,height,toggle_clock_mode,nil,true)
  if can_scale then
    local x,y=reaper.ImGui_GetItemRectMin(ctx)
    local right,bottom=reaper.ImGui_GetItemRectMax(ctx)
    local text_w,text_h=reaper.ImGui_CalcTextSize(ctx,value)
    local factor=math.max(1,math.min(2.5,(width-28)/math.max(1,text_w),(height-6)/math.max(1,text_h)))
    local size=reaper.ImGui_GetFontSize(ctx)*factor
    local left=x+(right-x-text_w*factor)/2
    local top=y+(bottom-y-text_h*factor)/2
    local draw=reaper.ImGui_GetWindowDrawList(ctx)
    reaper.ImGui_DrawList_AddTextEx(draw,reaper.ImGui_GetFont(ctx),size,left,top,C_TEXT,value)
    reaper.ImGui_DrawList_AddTextEx(draw,reaper.ImGui_GetFont(ctx),size,left+0.4,top,C_TEXT,value)
  end
end

function draw_header()
  local fullscreen=live_enabled and cfg_bool("LIVE_FULLSCREEN")
  local clock_w=fullscreen and UI_METRICS.fullscreen_clock_width or UI_METRICS.header_clock_width
  if fullscreen then
    ui_large_clock(clock_w,UI_METRICS.fullscreen_clock_height)
  else
    local display=clock_mode=="TC" and FORMAT.timecode(tc_clock_str) or tc_clock_str
    btn(display.."###clock",clock_display_color(),clock_w,HDR_ICON_H,toggle_clock_mode,nil,true)
  end
  if clock_mode=="TC" and tc_clock_muted then
    draw_clock_mute_icon()
  end
  reaper.ImGui_SameLine(ctx)
  icon_button("header_logo","header",0x00000000,42,HDR_ICON_H,function()
    about_open=true
  end
  );
  reaper.ImGui_SameLine(ctx)
  local x,y=reaper.ImGui_GetCursorScreenPos(ctx)
  local show_clean=clean_needed()
  local title_w=(setup_open and setup_window_width() or ROW_W_TOTAL)-clock_w-42-HDR_ICON_W*(show_clean and 5 or 4)-SPACING*(show_clean and 7 or 6)
  if not asset_draw("title",x,y,title_w,HDR_ICON_H) then
    reaper.ImGui_Text(ctx,T("app_name"))
  else
    reaper.ImGui_Dummy(ctx,title_w,HDR_ICON_H)
  end
  reaper.ImGui_SameLine(ctx)
  local busy=setlist_edit_mode or new_song_open or edit_song_open or setup_open
  ui_begin_disabled(busy and not live_enabled)
  ui_symbol_button("header_live","live",live_enabled and C_RED or C_BLUE,function()
    header_action=toggle_live_mode
  end
  )
  ui_end_disabled()
  reaper.ImGui_SameLine(ctx)
  if show_clean then
    ui_symbol_button("clean","clean",C_BLUE,clean_pins);
    reaper.ImGui_SameLine(ctx)
  end
  status_check_quick();
  status_icon_button();
  reaper.ImGui_SameLine(ctx)
  ui_begin_disabled(live_enabled)
  ui_symbol_button("setup","setup",setup_open and C_CYAN or C_BLUE,function()
    if setlist_edit_mode then
      return
    end
    setup_open=not setup_open;
    if setup_open then
      reset_setup_draft()
    end
  end
  )
  ui_end_disabled()
  reaper.ImGui_SameLine(ctx);
  local close=ui_symbol_button("close","close",C_RED)
  reaper.ImGui_Separator(ctx);
  return close
end

-- ---- Home page ----
function render_home_page()
  if custom_save_pending and reaper.ImGui_IsKeyPressed(ctx,reaper.ImGui_Key_Escape()) then
    custom_save_pending=nil
  end
  draw_show_info()
  local _,current=get_show_song_context();
  local passive=get_passive_song_set();
  local order=setlist_edit_mode and preview_setlist_order() or get_logical_song_order()
  local columns=clamp(math.floor(tonumber(CONFIG[live_enabled and "LIVE_GRID_COLUMNS" or "GRID_COLUMNS"]) or 4),1,8)
  local rows=11 -- The agreed home grid cap is eleven rows; viewport may require fewer.
  local width=(ROW_W_TOTAL-SPACING*(columns-1))/columns;
  local height=BTN_H*(live_enabled and 1.5 or 1)
  local active,inactive={},{}
  for _,id in ipairs(order) do
    local list=passive[id] and inactive or active;
    list[#list+1]=id
  end
  local show_inactive=setlist_edit_mode or cfg_bool(live_enabled and "LIVE_SHOW_INACTIVE_SONGS" or "SHOW_INACTIVE_SONGS")
  local content_rows=math.ceil(#active/columns)+(show_inactive and math.ceil(#inactive/columns) or 0)
  local reference_rows=content_rows
  if setlist_edit_mode then
    reference_rows=math.ceil(#active/columns)+(cfg_bool("SHOW_INACTIVE_SONGS") and math.ceil(#inactive/columns) or 0)
  end
  local grid_height=math.max(height,math.min(rows,reference_rows)*(height+SPACING)-(setlist_edit_mode and (CTRL_H+26+reaper.ImGui_GetTextLineHeight(ctx)+SPACING*3) or 0))
  if reaper.ImGui_GetMainViewport and reaper.ImGui_Viewport_GetWorkSize then
    local _,screen_h=reaper.ImGui_Viewport_GetWorkSize(reaper.ImGui_GetMainViewport(ctx))
    grid_height=math.min(grid_height,math.max(height,screen_h-(live_enabled and 440 or 460)))
  end
  if reaper.ImGui_BeginChild(ctx,"song_grid",ROW_W_TOTAL,grid_height,0) then
    local available=reaper.ImGui_GetContentRegionAvail(ctx)
    width=(available-SPACING*(columns-1))/columns
    local function grid(list)
      for i,id in ipairs(list) do
        local name=strip_song_prefix(get_name_for_index(id));
        local label=fitted_text(name,width-8)
        if setlist_edit_mode then
          label=fitted_text(name,width-37)
        end
        local color=passive[id] and C_GREY or (current==id and C_CYAN or C_BLUE)
        if setlist_edit_mode and delete_sel[id] then
          color=C_SEL_DELETE
        elseif setlist_edit_mode and reorder_sel[id] then
          color=C_SEL_REORDER
        elseif setlist_edit_mode and setlist_draft and (setlist_draft.versions[id] or id)~=(setlist_draft.original.versions[id] or id) then
          color=action_color("setlist_version",C_SEL_VERSION)
        end
        ui_begin_disabled(passive[id] and not setlist_edit_mode)
        local tile_x,tile_y=reaper.ImGui_GetCursorScreenPos(ctx)
        if btn((setlist_edit_mode and "" or label).."##song_"..id,color,width,height) then
          if not setlist_edit_mode then
            goto_index(id)
          elseif setlist_sub_mode=="REORDER" then
            reorder_order=toggle_pick(reorder_sel,reorder_order,id)
          elseif setlist_sub_mode=="ACTIVE" then
            toggle_passive_song(id)
          elseif setlist_sub_mode=="DELETE" then
            delete_order=toggle_pick(delete_sel,delete_order,id)
          elseif setlist_sub_mode=="VERSION" then
            reaper.ImGui_OpenPopup(ctx,"versions_"..id)
          end
        end
        if setlist_edit_mode then
          local number=i+(passive[id] and #active or 0)
          local dl=reaper.ImGui_GetWindowDrawList(ctx)
          local version=(setlist_draft and setlist_draft.versions[id]) or get_active_version(id)
          local lines={tostring(number)..". "..name,"v"..song_get_version_num(version).." "..get_meta(meta_key(version,"VERSION_NAME"),T("default_version"))}
          local _,text_h=reaper.ImGui_CalcTextSize(ctx,"Ag")
          for line,text in ipairs(lines) do
            local short=fitted_text(text,width-8);
            local tw=reaper.ImGui_CalcTextSize(ctx,short)
            reaper.ImGui_DrawList_AddText(dl,tile_x+(width-tw)/2,tile_y+height/2+(line-2)*text_h,C_TEXT,short)
          end
        end
        ui_end_disabled()
        if reaper.ImGui_BeginPopup(ctx,"versions_"..id) then
          for _,version in ipairs(get_versions_of_song(id)) do
            local label="["..song_get_version_num(version).."] "..get_meta(meta_key(version,"VERSION_NAME"),T("default_version")).."  "..song_get_version_note(version)
            if reaper.ImGui_Selectable(ctx,label,get_active_version(id)==version) then
              set_active_version(id,version)
            end
          end
          reaper.ImGui_EndPopup(ctx)
        end
        if i%columns~=0 and i<#list then
          reaper.ImGui_SameLine(ctx)
        end
      end
    end
    grid(active)
    if show_inactive and #inactive>0 then
      reaper.ImGui_Dummy(ctx,0,2);
      btn("##inactive_separator",C_INACTIVE_SEP,available,3);
      grid(inactive)
    end
    reaper.ImGui_EndChild(ctx)
  end
  reaper.ImGui_Separator(ctx)
  local midi=find_track_by_role("TC_MIDI");
  local smpte=find_track_by_role("TC_SMPTE")
  local m=midi and get_mute(midi)==0;
  local s=smpte and get_mute(smpte)==0
  for i,spec in ipairs({{"btn_tc_smpte",s,smpte},{"btn_tc_midi",m,midi},{"btn_tc_both",m and s,midi and smpte}}) do
    ui_begin_disabled(not spec[3])
    btn(T(spec[1]).."###tc_mute_"..i,not spec[3] and C_GREY or (spec[2] and C_CYAN or C_BLUE),ROW1_BTN_W,CTRL_H,function()
      if i==1 then
        set_mute(smpte,s and 1 or 0);
        if not s then
          set_mute(midi,1)
        end
      elseif i==2 then
        set_mute(midi,m and 1 or 0);
        if not m then
          set_mute(smpte,1)
        end
      else
        set_mute(midi,m and s and 1 or 0);
        set_mute(smpte,m and s and 1 or 0)
      end
    end
    )
    ui_end_disabled()
    reaper.ImGui_SameLine(ctx)
  end
  draw_role_mute("MIDI_CTRL","btn_msc")
  draw_role_mute("SONG","mute_song");
  reaper.ImGui_SameLine(ctx)
  draw_role_mute("LIVE","mute_live");
  reaper.ImGui_SameLine(ctx)
  draw_role_mute("HD_AUDIO","btn_hd");
  reaper.ImGui_SameLine(ctx)
  for slot=1,2 do
    local key=slot==1 and "CUSTOM_MUTES" or "CUSTOM_MUTES_2"
    local saved=CONFIG[key]~=""
    local color=action_color(saved and "custom_saved" or "custom_empty",saved and C_BLUE or C_GREY)
    if custom_save_pending then
      color=action_color(math.floor(reaper.time_precise()*2)%2==0 and (saved and "custom_save_overwrite" or "custom_save_empty") or "custom_save_idle",C_INPUT)
    elseif preset_matches(CONFIG[key]) then
      color=action_color("custom_active",C_CYAN)
    end
    btn(tostring(slot).."###mute_custom_"..slot,color,(ROW1_BTN_W-3)/2,CTRL_H,function()
      custom_mute_slot(slot)
    end
    )
    if reaper.ImGui_IsItemHovered(ctx) then
      reaper.ImGui_BeginTooltip(ctx);
      reaper.ImGui_Text(ctx,T(saved and "custom_overwrite_tip" or "custom_empty_tip"))
      if custom_save_pending then
        reaper.ImGui_Text(ctx,T("custom_save_tip"))
      end
      reaper.ImGui_EndTooltip(ctx)
    end
    if slot==1 then
      reaper.ImGui_SameLine(ctx,0,3)
    end
  end
  draw_role_mute("DRUM_STEM","btn_stem");
  reaper.ImGui_SameLine(ctx)
  draw_role_mute("CLICK","btn_click");
  reaper.ImGui_SameLine(ctx)
  draw_role_mute("VISUAL","btn_visual");
  reaper.ImGui_SameLine(ctx)
  btn(T("save_custom").."###save_custom",custom_save_pending and C_YELL or C_BLUE,ROW1_BTN_W,CTRL_H,save_custom_mutes)
  if not live_enabled then
    reaper.ImGui_Separator(ctx)
    ui_begin_disabled(setlist_edit_mode)
    btn(T("btn_create_song").."###btn_create_song",C_BLUE,ROW1_BTN_W,CTRL_H,open_new_song_dialog);
    reaper.ImGui_SameLine(ctx)
    btn(T("home_new_version").."###home_new_version",C_BLUE,ROW1_BTN_W,CTRL_H,function()
      open_edit_song_dialog();
      if es_song_idx then
        create_version_dialog(es_song_idx)
      end
    end
    );
    reaper.ImGui_SameLine(ctx)
    btn(T("btn_edit_song").."###btn_edit_song",C_BLUE,ROW1_BTN_W,CTRL_H,open_edit_song_dialog)
    ui_end_disabled()
    reaper.ImGui_SameLine(ctx)
    btn(T("btn_edit_setlist").."###btn_edit_setlist",setlist_edit_mode and C_CYAN or C_BLUE,ROW1_BTN_W,CTRL_H,function()
      if setlist_edit_mode then
        cancel_setlist_edit()
      elseif not new_song_open and not edit_song_open then
        begin_setlist_edit()
      end
    end
    )
    if setlist_edit_mode then
      for i,spec in ipairs({{"REORDER","btn_reorder",action_color("setlist_reorder",C_SEL_REORDER)},{"VERSION","btn_version",action_color("setlist_version",C_NEXT)},{"ACTIVE","btn_active",action_color("setlist_active",C_GREEN)},{"DELETE","btn_delete",action_color("setlist_delete",C_SEL_DELETE)}}) do
        local pending=false;
        for _,kind in ipairs(setlist_changes()) do
          if kind:upper()==spec[1] then
            pending=true
          end
        end
        btn((setlist_sub_mode==spec[1] and "• " or "")..T(spec[2]).."###setlist_mode_"..spec[1],(pending or setlist_sub_mode==spec[1]) and spec[3] or C_BLUE,ROW1_BTN_W,CTRL_H,function()
          setlist_sub_mode=spec[1]
        end
        )
        if i<4 then
          reaper.ImGui_SameLine(ctx)
        end
      end
      btn(T("save_setlist").." ["..table.concat(setlist_changes(),", ").."]###save_setlist",C_GREEN,ROW_W_TOTAL,UI_METRICS.control_height,save_setlist_edit)
      reaper.ImGui_Text(ctx,T("edit_cancel"))
      if reaper.ImGui_IsKeyPressed(ctx,reaper.ImGui_Key_Escape()) then
        cancel_setlist_edit()
      end
    else
      local all=marker_filter_mode=="ALL"
      local add_disabled=all or not song_at_position(reaper.GetCursorPosition())
      ui_begin_disabled(add_disabled)
      btn(T("btn_add_marker").."###btn_add_marker",all and C_BLUE or marker_ui_color(get_marker_group_by_id(active_marker_group_id)),ROW1_BTN_W,CTRL_H,function()
        add_cue_marker()
      end
      )
      ui_end_disabled()
      reaper.ImGui_SameLine(ctx)
      btn(T("marker_selector").."\n"..(all and T("marker_all") or mg_name(get_marker_group_by_id(active_marker_group_id))).."###marker_type",all and C_BLUE or marker_ui_color(get_marker_group_by_id(active_marker_group_id)),ROW1_BTN_W,CTRL_H,function()
        reaper.ImGui_OpenPopup(ctx,"marker_types")
      end
      )
      if reaper.ImGui_BeginPopup(ctx,"marker_types") then
        for i,group in ipairs(MARKER_GROUPS) do
          if btn(mg_name(group).."###marker_choice_"..group.id,marker_ui_color(group),100,UI_METRICS.control_height) then
            set_active_marker_group(group.id);
            set_marker_filter("TYPE");
            reaper.ImGui_CloseCurrentPopup(ctx)
          end
          if i%2==1 then
            reaper.ImGui_SameLine(ctx)
          end
        end
        if btn(T("marker_all").."###marker_all",C_BLUE,100,UI_METRICS.control_height) then
          set_marker_filter("ALL");
          reaper.ImGui_CloseCurrentPopup(ctx)
        end
        reaper.ImGui_EndPopup(ctx)
      end
      local nav_disabled=not marker_navigation_available()
      reaper.ImGui_SameLine(ctx);
      ui_begin_disabled(nav_disabled)
      btn(T("marker_prev").."###btn_prev",C_BLUE,ROW1_BTN_W,CTRL_H,function()
        goto_marker(-1)
      end
      )
      reaper.ImGui_SameLine(ctx);
      btn(T("marker_next").."###btn_next",C_BLUE,ROW1_BTN_W,CTRL_H,function()
        goto_marker(1)
      end
      )
      ui_end_disabled()
    end
    draw_main_tabs()
  end
  render_new_song_modal();
  render_edit_song_modal()
end

-- =============================================================================
-- [14] EMBEDDED GRAPHICS: BUILD GENERATED
-- =============================================================================
-- Optimized visible crops; original files are preserved beside this source.
DATA.ASSETS = {
  load={width=200,height=192,data=[=[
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
]=]},
  update={width=200,height=189,data=[=[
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
uPw6UUP//B9e5TOJHnHH3wAAAABJRU5ErkJggg==
]=]},
  header={width=100,height=60,data=[=[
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
]=]},
  about={width=439,height=289,data=[=[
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
]=]},
  title={width=571,height=80,data=[=[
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
]=]},
  live={width=100,height=52,data=[=[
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
]=]},
  import={width=100,height=83,data=[=[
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
rv8vFG4VXVHIfZYAAAAASUVORK5CYII=
]=]},
  play={width=87,height=87,data=[=[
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
]=]},
  stop={width=87,height=87,data=[=[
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
]=]},
  setup_b2={width=240,height=155,data=[=[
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
RU5ErkJggg==
]=]},
}
DATA.ASSET_RECTS = {
  load={"load",0,0,200,192},
  update={"update",0,0,200,189},
  header={"header",0,0,100,60},
  about={"about",0,0,439,289},
  title={"title",0,0,571,80},
  live={"live",0,0,100,52},
  import={"import",0,0,100,83},
  play={"play",0,0,87,87},
  stop={"stop",0,0,87,87},
  setup_b2={"setup_b2",0,0,240,155},
}


-- =============================================================================
-- [15] STARTUP, PROJECT SWITCHING AND MAIN LOOP
-- =============================================================================

-- STARTUP


-- FUTURE WORK OWNERS (not implemented by this structural release)
-- MIDI_ITEM: Control tools below Auto Patch. Selected REAPER track, one full-length
-- note, configured grid length and playback-position quantization. Register hotkey
-- through the shared action registry; create in one Undo transaction.
-- STORAGE: cfg_get/cfg_set/load_config_full. Show data + portable copy of local
-- preferences, local/show choice at load; old keys require a tested migration.
-- STARTUP_REPORT: run_startup/ensure_runtime_project_setup/health checks. Inspect
-- empty/SE/non-SE projects before conversion; default timebase and linked markers.
-- UPDATER: health_updates_start/poll + installer integration. Current Update opens
-- the source page; no automated installer is claimed. ReaPack integration pending.
-- MA3_OSC: setup_ma3 + playback. Select never starts REAPER; MA3 Go uses programming
-- mute, Stop restores it. Plugin endpoints and actual-device tests are outstanding.
-- CONTROL_BATCH: control_setup_batch + setup_control_roles_draw. Extend the shared
-- validated transaction with Pyro and MA3 number start/step before enabling fields.
-- CUSTOMIZATION: per-mode grid/hide + opening direction implemented in 0.8.4.2.
-- Future preference scope migration follows STORAGE; modern GUI reuses the shared widgets.
-- SETLIST_COPY: manager-save transaction; later replace SE export button with Copy
-- actual only when that function exists. Do not relabel Export as a working Copy.
-- EXPORT_IMPORT: format scope/default reset/missing-song mapping, dedicated round.
-- LANGUAGE: TEXTS is the sole caption catalog; final spreadsheet completion at 1.0.
-- HEALTH_ACCEPTANCE: per-finding show persistence and invalidation on relevant edit.
-- DISTRIBUTION: multi-product private source/public packages, installer and portable.

function run_startup()
  load_gui_assets()
  reaper.atexit(function()
    leave_live_mode();
    setup_clear_marker_actions()
  end
  )
  load_active_versions()
  manager_reload()
  ensure_runtime_project_setup()
  setup_register_marker_actions()
  status_check_quick()
  health_updates_start()
end

-- LOOP

function loop()
  local project=reaper.EnumProjects(-1,"")
  if cached_project and cached_project~=project then
    leave_live_mode();
    cancel_setlist_edit();
    new_song_open=false;
    edit_song_open=false;
    setup_open=false
    custom_save_pending=nil
    active_version={};
    load_config_full();
    load_active_versions();
    manager_reload();
    health_last_scan=-10;
    live_gestures={};
    logo_reset();
    export_setlist=nil;
    export_message="";
    transport_song=nil;
    transport_last_pos=nil
  end
  cached_project=project;
  update_layout_sizes()
  if manager.loaded~=tonumber(get_meta("SETLIST_LOADED","")) or manager.library~=get_meta("SETLIST_LIBRARY","") then
    active_version={};
    load_config_full();
    load_active_versions();
    manager_reload()
  end
  setup_poll_marker_actions()
  update_tc_clock()
  check_region_end_behavior()
  if main_tab=="MANAGER" and not setup_open then
    reaper.ImGui_PushStyleColor(ctx,reaper.ImGui_Col_WindowBg(),action_color("manager_background",C_INPUT))
  end
  local vis,open=reaper.ImGui_Begin(ctx,"##SE_MAIN",true,setup_live_window_flags())
  if main_tab=="MANAGER" and not setup_open then
    reaper.ImGui_PopStyleColor(ctx)
  end
  if open==nil then
    open=true
  end
  if vis then
    setup_capture_main_window()
    reaper.ImGui_PushStyleVar(ctx,reaper.ImGui_StyleVar_ItemSpacing(),SPACING,SPACING)
    local want_close=draw_header()
    if setup_open then
      render_setup()
    else
      if main_tab=="MANAGER" then
        render_manager_page();
        draw_main_tabs()
      elseif main_tab=="EXPORT" then
        render_export_page();
        draw_main_tabs()
      else
        render_home_page()
      end
    end
    render_health_popup();
    render_about()
    reaper.ImGui_PopStyleVar(ctx)
    if want_close then
      open=false
    end
    reaper.ImGui_End(ctx)
  end
  if CONTROL_SETUP.fix_pending then
    local id=CONTROL_SETUP.fix_pending;
    CONTROL_SETUP.fix_pending=nil;
    control_setup_fix(id~="ALL" and id or nil)
  end
  if CONTROL_SETUP.batch_pending then
    local batch=CONTROL_SETUP.batch_pending;
    CONTROL_SETUP.batch_pending=nil;
    control_setup_batch(batch.kind,batch.key)
  end
  setup_edit_pending_shortcut()
  live_finish_gestures()
  health_updates_poll()
  if header_action then
    local action=header_action;
    header_action=nil;
    safe_call(action,"Header")
  end
  if open then
    reaper.defer(loop)
  else
    leave_live_mode();
    if reaper.ImGui_DestroyContext then
      reaper.ImGui_DestroyContext(ctx)
    end
  end
end

-- LAUNCH

run_startup()
reaper.defer(loop)
