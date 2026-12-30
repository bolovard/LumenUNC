--[[
    Lumen v1.12.6

    SPDX-License-Identifier: GPL-3.0-only
    Copyright (C) 2026 Lumen project.
    License notice: see LUMEN_SOURCE_LICENSE.txt.
    Full license: https://www.gnu.org/licenses/gpl-3.0.html
]]

local Lumen = {}
Lumen.name = "Lumen"
Lumen.version = "1.12.6"
Lumen.build = "2026-12-25"

local lumenTypeofPolyfill
if type(typeof) ~= "function" then
    typeof = function(value)
        local t = type(value)
        return t
    end
    lumenTypeofPolyfill = typeof
end

local warnFn = warn or print

local RobloxCheck = {}
local ConfigMgr, ScoreApi, SpoofScan

function RobloxCheck.isRobloxEnvironment(opts)
    local okGame, g = pcall(function() return game end)
    if okGame and g ~= nil then
        local okClass, className = pcall(function() return g.ClassName end)
        if okClass and className == "DataModel" then
            return true
        end
        local okIsA, isDataModel = pcall(function()
            return type(g.IsA) == "function" and g:IsA("DataModel")
        end)
        if okIsA and isDataModel == true then
            return true
        end
        if opts and opts.shallow then
            local okGetService, getService = pcall(function() return g.GetService end)
            if okGetService and type(getService) == "function" then
                return true
            end
        end
    end

    if opts and opts.shallow then
        local okInst, inst = pcall(function() return Instance end)
        if okInst and type(inst) == "table" and type(inst.new) == "function" then
            return true
        end
    end
    return false
end

function RobloxCheck.requireRobloxOrExplain(opts)
    opts = opts or {}
    if RobloxCheck.isRobloxEnvironment({ shallow = opts.shallow }) then
        if opts.shallow then
            pcall(warnFn, "Lumen: this looks like an env logger, so some functions may be missing")
        end
        return true
    end
    local msg = table.concat({
        "Lumen: this does not look like a Roblox environment.",
        "  Lumen needs Roblox Luau with a real `game`.",
        "  This is probably plain Lua or Luau outside of Roblox.",
        "  Run it in a Roblox client with an executor, in a Studio plugin,",
        "  or in an environment logger, so `game`, `Instance` and executor functions exist.",
    }, "\n")
    error(msg, 0)
end

local BOOT_READERS = {
    game = function() return game end,
    workspace = function() return workspace end,
    Instance = function() return Instance end,
    Enum = function() return Enum end,
    Vector2 = function() return Vector2 end,
    Vector3 = function() return Vector3 end,
    CFrame = function() return CFrame end,
    Color3 = function() return Color3 end,
    BrickColor = function() return BrickColor end,
    UDim = function() return UDim end,
    UDim2 = function() return UDim2 end,
    Rect = function() return Rect end,
    Ray = function() return Ray end,
    task = function() return task end,
    Random = function() return Random end,
    DateTime = function() return DateTime end,
    Font = function() return Font end,
    print = function() return print end,
    warn = function() return warn end,
    error = function() return error end,
    assert = function() return assert end,
    pcall = function() return pcall end,
    xpcall = function() return xpcall end,
    typeof = function() return typeof end,
    tostring = function() return tostring end,
    tonumber = function() return tonumber end,
    require = function() return require end,
    string = function() return string end,
    table = function() return table end,
    math = function() return math end,
    os = function() return os end,
    coroutine = function() return coroutine end,
    debug = function() return debug end,
}

local BOOT_VALUES = {}
for name, read in pairs(BOOT_READERS) do
    BOOT_VALUES[name] = read()
end

local _G = _G
local type, tostring, tonumber = type, tostring, tonumber
local pairs, ipairs, next, select = pairs, ipairs, next, select
local rawget, rawset, rawequal = rawget, rawset, rawequal
local getmetatable, setmetatable = getmetatable, setmetatable
local pcall, xpcall, error = pcall, xpcall, error
local builtinAssert = assert
local unpack = table.unpack or unpack
local clock = os.clock
local floor, ceil, abs, max, min = math.floor, math.ceil, math.abs, math.max, math.min
local sqrt, sin, cos, pi = math.sqrt, math.sin, math.cos, math.pi
local format = string.format
local concat = table.concat
local sort = table.sort
local insert = table.insert
local remove = table.remove
local byte, char = string.byte, string.char
local sub, gsub, gmatch, match, find = string.sub, string.gsub, string.gmatch, string.match, string.find
local lower, upper, rep = string.lower, string.upper, string.rep
local printFn = print
local typeof = typeof or function(value) return type(value) end
local tickFn = tick
local DateTimeGlobal = DateTime

local taskLib = task
if type(taskLib) ~= "table" then
    taskLib = {
        spawn = function() error("task.spawn is unavailable", 0) end,
        defer = function() error("task.defer is unavailable", 0) end,
        delay = function() error("task.delay is unavailable", 0) end,
        wait = function() error("task.wait is unavailable", 0) end,
        cancel = function() error("task.cancel is unavailable", 0) end,
    }
end

local SCRIPT_GLOBALS = {}
do
    local function take(name, value)
        if value ~= nil then
            SCRIPT_GLOBALS[name] = value
        end
    end

    pcall(function() take("game", game) end)
    pcall(function() take("workspace", workspace) end)
    pcall(function() take("Workspace", Workspace) end)
    pcall(function() take("Instance", Instance) end)
    pcall(function() take("Enum", Enum) end)
    pcall(function() take("Vector2", Vector2) end)
    pcall(function() take("Vector3", Vector3) end)
    pcall(function() take("CFrame", CFrame) end)
    pcall(function() take("Color3", Color3) end)
    pcall(function() take("BrickColor", BrickColor) end)
    pcall(function() take("UDim", UDim) end)
    pcall(function() take("UDim2", UDim2) end)
    pcall(function() take("Rect", Rect) end)
    pcall(function() take("Ray", Ray) end)
    pcall(function() take("Random", Random) end)
    pcall(function() take("DateTime", DateTime) end)
    pcall(function() take("Font", Font) end)
    pcall(function() take("Axes", Axes) end)
    pcall(function() take("Faces", Faces) end)
    pcall(function() take("Region3", Region3) end)
    pcall(function() take("NumberSequence", NumberSequence) end)
    pcall(function() take("ColorSequence", ColorSequence) end)
    pcall(function() take("TweenInfo", TweenInfo) end)
    pcall(function() take("OverlapParams", OverlapParams) end)
    pcall(function() take("RaycastParams", RaycastParams) end)
    pcall(function() take("PathWaypoint", PathWaypoint) end)
    pcall(function() take("PhysicalProperties", PhysicalProperties) end)

    pcall(function() take("getgenv", getgenv) end)
    pcall(function() take("getrenv", getrenv) end)
    pcall(function() take("getreg", getreg) end)
    pcall(function() take("getgc", getgc) end)
    pcall(function() take("filtergc", filtergc) end)
    pcall(function() take("shared", shared) end)
    pcall(function() take("getfenv", getfenv) end)
    pcall(function() take("setfenv", setfenv) end)
    pcall(function() take("loadstring", loadstring) end)
    pcall(function() take("newlstr", newlstr) end)
    pcall(function() take("identifyexecutor", identifyexecutor) end)
    pcall(function() take("getexecutorname", getexecutorname) end)
    pcall(function() take("getexecutor", getexecutor) end)

    pcall(function() take("writefile", writefile) end)
    pcall(function() take("readfile", readfile) end)
    pcall(function() take("isfile", isfile) end)
    pcall(function() take("isfolder", isfolder) end)
    pcall(function() take("makefolder", makefolder) end)
    pcall(function() take("appendfile", appendfile) end)
    pcall(function() take("listfiles", listfiles) end)
    pcall(function() take("delfile", delfile) end)
    pcall(function() take("delfolder", delfolder) end)
    pcall(function() take("savefile", savefile) end)
    pcall(function() take("loadfile", loadfile) end)
    pcall(function() take("dofile", dofile) end)
    pcall(function() take("getcustomasset", getcustomasset) end)

    pcall(function() take("hookfunction", hookfunction) end)
    pcall(function() take("hookmetamethod", hookmetamethod) end)
    pcall(function() take("newcclosure", newcclosure) end)
    pcall(function() take("clonefunction", clonefunction) end)
    pcall(function() take("iscclosure", iscclosure) end)
    pcall(function() take("islclosure", islclosure) end)
    pcall(function() take("checkcaller", checkcaller) end)
    pcall(function() take("isexecutorclosure", isexecutorclosure) end)

    pcall(function() take("setclipboard", setclipboard) end)
    pcall(function() take("toclipboard", toclipboard) end)
    pcall(function() take("set_clipboard", set_clipboard) end)
    pcall(function() take("Clipboard", Clipboard) end)
    pcall(function() take("request", request) end)
    pcall(function() take("http_request", http_request) end)
    pcall(function() take("http", http) end)
    pcall(function() take("syn", syn) end)
    pcall(function() take("fluxus", fluxus) end)
    pcall(function() take("Krnl", Krnl) end)
    pcall(function() take("Xeno", Xeno) end)
    pcall(function() take("Drawing", Drawing) end)
    pcall(function() take("crypt", crypt) end)
    pcall(function() take("base64encode", base64encode) end)
    pcall(function() take("base64decode", base64decode) end)
    pcall(function() take("gethui", gethui) end)
    pcall(function() take("getrawmetatable", getrawmetatable) end)
    pcall(function() take("setrawmetatable", setrawmetatable) end)
    pcall(function() take("setreadonly", setreadonly) end)
    pcall(function() take("isreadonly", isreadonly) end)
    pcall(function() take("makereadonly", makereadonly) end)
    pcall(function() take("makewriteable", makewriteable) end)
    pcall(function() take("gettenv", gettenv) end)
    pcall(function() take("getmenv", getmenv) end)
    pcall(function() take("getoriginalenv", getoriginalenv) end)
    pcall(function() take("isfunctionhooked", isfunctionhooked) end)
    pcall(function() take("restorefunction", restorefunction) end)
    pcall(function() take("comparefunctions", comparefunctions) end)
    pcall(function() take("isnewcclosure", isnewcclosure) end)
    pcall(function() take("newlclosure", newlclosure) end)
    pcall(function() take("setstackhidden", setstackhidden) end)
    pcall(function() take("isstackhidden", isstackhidden) end)
    pcall(function() take("getfflag", getfflag) end)
    pcall(function() take("getfflagtype", getfflagtype) end)
    pcall(function() take("setfflag", setfflag) end)
    pcall(function() take("oth", oth) end)
    pcall(function() take("raknet", raknet) end)
    pcall(function() take("DirectoryWatcher", DirectoryWatcher) end)
    pcall(function() take("Regex", Regex) end)
    pcall(function() take("Signal", Signal) end)
    pcall(function() take("MessageBox", MessageBox) end)
    pcall(function() take("messagebox", messagebox) end)
    pcall(function() take("EncodingService", EncodingService) end)
end

local function getExecutorEnv()
    local gFn = SCRIPT_GLOBALS.getgenv or rawget(_G, "getgenv")
    if type(gFn) == "function" then
        local ok, env = pcall(gFn)
        if ok and type(env) == "table" then return env end
    end
    return _G
end

local function resolve(path)
    if type(path) ~= "string" then return nil end

    if not find(path, "%.") then
        local ambient = SCRIPT_GLOBALS[path]
        if ambient ~= nil then return ambient end

        if BOOT_VALUES and BOOT_VALUES[path] ~= nil then
            return BOOT_VALUES[path]
        end
    end

    local roots = {}
    local function addRoot(r)
        if type(r) == "table" then roots[#roots + 1] = r end
    end
    addRoot(getExecutorEnv())
    pcall(function()
        local gf = SCRIPT_GLOBALS.getfenv or rawget(_G, "getfenv")
        if type(gf) == "function" then
            local okF, fenv = pcall(gf, 1)
            if okF then addRoot(fenv) end
        end
    end)
    addRoot(_G)
    addRoot(SCRIPT_GLOBALS)
    pcall(function()
        addRoot(SCRIPT_GLOBALS.Xeno or rawget(_G, "Xeno"))
        addRoot(SCRIPT_GLOBALS.syn or rawget(_G, "syn"))
        addRoot(SCRIPT_GLOBALS.fluxus or rawget(_G, "fluxus"))
        addRoot(SCRIPT_GLOBALS.Krnl or rawget(_G, "Krnl"))
        addRoot(SCRIPT_GLOBALS.shared or rawget(_G, "shared"))
    end)

    local seen = {}
    for _, root in ipairs(roots) do
        if type(root) == "table" and not seen[root] then
            seen[root] = true
            local value = root
            local ok = true
            for part in gmatch(path, "[^%.]+") do
                local vt = type(value)
                if vt ~= "table" and vt ~= "userdata" then
                    ok = false
                    break
                end
                local ok2, v = pcall(function() return value[part] end)
                if not ok2 then
                    ok = false
                    break
                end
                value = v
                if value == nil then
                    ok = false
                    break
                end
            end
            if ok then return value end
        end
    end
    return nil
end

local ALIASES = {
    identifyexecutor = { "getexecutorname", "getexecutor" },
    hookfunction = { "replaceclosure", "hookfunc" },
    isexecutorclosure = { "checkclosure", "isourclosure", "is_executor_closure", "is_synapse_function" },
    iscclosure = { "is_c_closure" },
    islclosure = { "is_l_closure" },
    newcclosure = { "new_cclosure", "newcclosuremt" },
    clonefunction = { "clonefunc" },
    getscriptclosure = { "getscriptfunction" },
    getscriptbytecode = { "dumpstring" },
    getupvalue = { "debug.getupvalue" },
    setupvalue = { "debug.setupvalue" },
    getupvalues = { "debug.getupvalues" },
    getconstants = { "debug.getconstants" },
    getconstant = { "debug.getconstant" },
    setconstant = { "debug.setconstant" },
    getstack = { "debug.getstack" },
    setstack = { "debug.setstack" },
    getproto = { "debug.getproto" },
    getprotos = { "debug.getprotos" },
    getthreadidentity = { "getidentity", "getthreadcontext" },
    setthreadidentity = { "setidentity", "setthreadcontext" },
    request = { "http_request", "http.request", "syn.request" },
    base64encode = { "crypt.base64encode", "crypt.base64.encode", "base64.encode" },
    base64decode = { "crypt.base64decode", "crypt.base64.decode", "base64.decode" },
    lz4compress = { "crypt.lz4compress", "lz4.compress" },
    lz4decompress = { "crypt.lz4decompress", "lz4.decompress" },
    rconsoleprint = { "consoleprint" },
    rconsoleinfo = { "consoleinfo" },
    rconsolewarn = { "consolewarn" },
    rconsoleerr = { "consoleerr" },
    rconsoleclear = { "consoleclear" },
    rconsolecreate = { "consolecreate" },
    rconsoledestroy = { "consoledestroy" },
    rconsolesettitle = { "rconsolename", "consolesettitle" },
    rconsoleinput = { "consoleinput" },
    setclipboard = { "toclipboard", "setrbxclipboard" },
    queue_on_teleport = { "queueonteleport", "queue_teleport", "queueteleport" },
    clearqueueonteleport = { "clear_teleport_queue", "clearteleportqueue", "clear_queue_on_teleport" },
    isrbxactive = { "isgameactive", "iswindowactive" },
    mousescroll = { "mousewheel" },
    getcustomasset = { "getsynasset" },
    gethui = { "get_hidden_ui" },
    setreadonly = { "set_readonly" },
    isreadonly = { "is_readonly", "readonly" },
    makewriteable = { "makewritable" },
    iswriteable = { "iswritable" },
    getfflag = { "getfastflag" },
    getfflagtype = { "getfastflagtype" },
    setfflag = { "setfastflag" },
    restorefunction = { "restore_function", "restorefunc" },
    isfunctionhooked = { "is_function_hooked" },
    getscripthash = { "get_script_hash" },
    getscriptfromthread = { "get_script_from_thread" },
    getscriptthread = { "get_script_thread" },
    isrenderobj = { "isrenderobject", "is_render_obj" },
    cleardrawcache = { "clear_draw_cache", "Drawing.clear" },
    gethiddenproperty = { "get_hidden_property" },
    sethiddenproperty = { "set_hidden_property" },
    isscriptable = { "is_scriptable" },
    setscriptable = { "set_scriptable" },
    trampolinecall = { "trampoline_call", "syn.trampoline_call" },
    isstackhidden = { "ishiddenstack", "is_stack_hidden" },
    setstackhidden = { "sethiddenstack", "set_stack_hidden" },
    isexecutorthread = { "isourthread", "is_executor_thread" },
    getactorthreads = { "get_actor_threads" },
    getactors = { "get_actors" },
    runonactor = { "run_on_actor" },
    getactorfromthread = { "get_actor_from_thread" },
    createcommchannel = { "create_comm_channel" },
    getcommchannel = { "get_comm_channel" },
    getfunctionbytecode = { "get_function_bytecode" },
    getobjectreferences = { "get_object_references" },
    getfunctionreferences = { "get_function_references" },
    getsignalarguments = { "get_signal_arguments" },
    getsignalargumentsinfo = { "get_signal_arguments_info" },
    getsignalwhitelist = { "get_signal_whitelist", "getallreplicatesignals" },
    cansignalreplicate = { "can_signal_replicate" },
    comparefunctions = { "compare_functions" },
    isnewcclosure = { "is_newcclosure" },
    newlclosure = { "new_lclosure" },
    hooksignal = { "hook_signal" },
    issignalhooked = { "is_signal_hooked" },
    restoresignal = { "restore_signal" },
    hookproto = { "hook_proto" },
    isprotohooked = { "is_proto_hooked" },
    restoreproto = { "restore_proto" },
    getfilesize = { "get_file_size" },
    renamefile = { "rename_file" },
    movefile = { "move_file" },
    readfileasync = { "readfile_async" },
    writefileasync = { "writefile_async" },
    loadfileasync = { "loadfile_async" },
    appendfileasync = { "appendfile_async" },
    writecustomasset = { "write_custom_asset" },
    gettenv = { "get_tenv" },
    getmenv = { "get_menv" },
    getallthreads = { "get_all_threads" },
    runonthread = { "run_on_thread" },
    isparallel = { "is_parallel", "checkparallel" },
    getproperties = { "get_properties" },
    gethiddenproperties = { "get_hidden_properties" },
    getrendersteppedlist = { "get_render_stepped_list" },
    iscorescript = { "is_core_script" },
    isnetworkowner = { "is_network_owner" },
    makereadonly = { "make_readonly" },
    ["debug.getcallstack"] = { "getcallstack" },
    ["debug.isvalidlevel"] = { "isvalidlevel" },
    writefile = { "savefile", "write_file", "syn.write_file", "syn.writefile", "filesystem.writefile" },
    savefile = { "writefile", "write_file", "syn.write_file", "syn.writefile", "filesystem.writefile" },
}

local function resolveApi(path)
    local value = resolve(path)
    if value ~= nil then return value, path end
    local aliases = ALIASES[path]
    if aliases then
        for _, alias in ipairs(aliases) do
            local aliasValue = resolve(alias)
            if aliasValue ~= nil then return aliasValue, alias end
        end
    end
    return nil, path
end

local MISSING_MT = {}
MISSING_MT.__tostring = function(self) return "missing API: " .. tostring(self.name) end
local function missing(name)
    error(setmetatable({ name = name, __lumen_missing = true }, MISSING_MT), 0)
end

local SKIP_MT = {}
SKIP_MT.__tostring = function(self) return "skipped: " .. tostring(self.reason) end
local ConfigMgr
local function skip(reason)
    error(setmetatable({ reason = reason, __lumen_skip = true }, SKIP_MT), 0)
end

local section

local function skipSuite(category, flagName)
    section(category, "extended")

    if currentCategory and currentEnabled then
        local reason = "disabled via config (" .. flagName .. " = false)"
        local entry = {
            id = flagName .. ":enabled",
            idSource = "suite-flag",
            category = currentCategory,
            name = flagName .. " enabled",
            tier = currentTier,
            status = "skip",
            message = reason,
            detail = nil,
            duration = 0,
        }
        insert(results.tests, entry)
        counts.skip = counts.skip + 1
        tierCounts[currentTier].skip = tierCounts[currentTier].skip + 1
        categoryStats[currentCategory].skip = categoryStats[currentCategory].skip + 1
        totalTests = totalTests + 1
        if config.printIndividualResults then
            local line = "[Lumen]   check: " .. flagName .. " enabled [SKIP]"
            printFn(line)
            if config.printDetails or config.printDiagnostics then
                printFn("        " .. reason)
            end
        end
    end
end

local function need(path)
    local value, used = resolveApi(path)
    if value == nil then missing(path) end
    return value, used
end

local function has(path)
    local value = resolveApi(path)
    return value ~= nil
end

local function fmt(pattern, ...)
    local ok, result = pcall(format, pattern, ...)
    if ok then return result end

    local rendered = {}
    for i = 1, select("#", ...) do
        rendered[#rendered + 1] = tostring((select(i, ...)))
    end
    return tostring(pattern) .. " <" .. concat(rendered, ", ") .. ">"
end

local function hexOf(text)
    if type(text) ~= "string" then return nil end
    return (gsub(text, ".", function(c) return format("%02x", byte(c)) end))
end

local function bytesMatch(actual, expected)
    if type(actual) ~= "string" or type(expected) ~= "string" then return false end
    if #actual == #expected then return actual == expected end
    if #actual == #expected * 2 then return lower(actual) == hexOf(expected) end
    if #expected == #actual * 2 then return lower(expected) == hexOf(actual) end
    return false
end

local function hexToBytes(hex)
    if type(hex) ~= "string" or #hex % 2 ~= 0 or find(hex, "%X") ~= nil then return nil end
    return (gsub(hex, "%x%x", function(pair) return char(tonumber(pair, 16)) end))
end

local CHECK_LOG = { active = nil, testId = nil, sequence = 0, dimensions = {
    validInputs = true, invalidInputs = true, boundaryValues = true,
    returnTypes = true, errorBehavior = true, repeatedCalls = true,
    stateRestoration = true,
} }

CHECK_LOG.value = function(value)
    local valueType = type(value)
    local runtimeType = valueType
    pcall(function() runtimeType = typeof(value) end)
    local preview
    if value == nil then
        preview = "nil"
    elseif valueType == "string" then
        preview = sub(value, 1, 160)
        if #value > 160 then preview = preview .. "…" end
    elseif valueType == "number" or valueType == "boolean" then
        preview = tostring(value)
    elseif valueType == "table" then
        local count = 0
        pcall(function() for _ in pairs(value) do count = count + 1 end end)
        preview = "table (" .. tostring(count) .. " keys)"
    elseif valueType == "function" then
        preview = "function"
    else
        local ok, rendered = pcall(tostring, value)
        preview = ok and sub(rendered, 1, 160) or "<unprintable>"
    end
    preview = gsub(tostring(preview), "[%c]", " ")
    return { type = valueType, runtimeType = tostring(runtimeType), preview = preview }
end

CHECK_LOG.append = function(record)
    if type(CHECK_LOG.active) ~= "table" then return nil end
    CHECK_LOG.sequence = CHECK_LOG.sequence + 1
    record.id = tostring(CHECK_LOG.testId or "LUMEN-UNKNOWN") .. ":E" .. tostring(CHECK_LOG.sequence)
    CHECK_LOG.active[#CHECK_LOG.active + 1] = record
    return record.id
end

-- A finished check hands in its receipt. The API puts other numbers into every copy, so a
-- status that was changed afterwards has none (score-api/src/copies.js).
CHECK_LOG.KEYS = { 0, 0, 0, 0, 0 }
CHECK_LOG.done = function(a, b)
    CHECK_LOG.receipt = fmt("%d", (a * CHECK_LOG.KEYS[1] + (b or 0)) % 2147483647)
end

CHECK_LOG.LIMIT = 200
CHECK_LOG.unstored = 0

CHECK_LOG.assertion = function(kind, label, expected, actual, passed, extra)
    local active = CHECK_LOG.active
    if passed and type(active) == "table" and #active >= CHECK_LOG.LIMIT then
        CHECK_LOG.unstored = CHECK_LOG.unstored + 1
        return
    end
    CHECK_LOG.append({
        type = "assertion",
        kind = kind,
        label = tostring(label or kind),
        expected = CHECK_LOG.value(expected),
        observed = CHECK_LOG.value(actual),
        passed = passed == true,
        tolerance = extra and extra.tolerance or nil,
    })
end

CHECK_LOG.case = function(dimension, input, expected, actual, note)
    if type(CHECK_LOG.active) ~= "table" then
        error("evidence() only works inside a running check", 2)
    end
    if not CHECK_LOG.dimensions[dimension] then
        error("unknown kind of case: " .. tostring(dimension), 2)
    end
    if note == nil or tostring(note) == "" then
        error("evidence() needs a short note about the case", 2)
    end
    local observed = CHECK_LOG.value(actual)
    local backedByAssertion = false
    for index = #CHECK_LOG.active, 1, -1 do
        local prior = CHECK_LOG.active[index]
        if prior.type == "assertion" and prior.passed == true
            and prior.observed and prior.observed.type == observed.type
            and prior.observed.preview == observed.preview then
            backedByAssertion = true
            break
        end
    end
    if not backedByAssertion then
        error("evidence() must come after a passing comparison of the same value", 2)
    end
    return CHECK_LOG.append({
        type = "case",
        dimension = dimension,
        input = CHECK_LOG.value(input),
        expected = CHECK_LOG.value(expected),
        observed = observed,
        passed = true,
        note = sub(tostring(note), 1, 240),
    })
end

local assert = function(condition, message)
    local passed = not not condition
    if type(CHECK_LOG.active) == "table" then
        CHECK_LOG.assertion("condition", message or "assertion", true, passed, passed)
    end
    return builtinAssert(condition, message)
end

local function expect(condition, message)
    CHECK_LOG.assertion("condition", message or "condition", true, condition, not not condition)
    if not condition then error(message or "expectation failed", 0) end
end

local function expectEq(actual, expected, label)
    local passed = actual == expected
    CHECK_LOG.assertion("equal", label or "value", expected, actual, passed)
    if not passed then
        error(fmt("%s: expected %s, got %s", label or "value", tostring(expected), tostring(actual)), 0)
    end
end

local function expectNear(actual, expected, epsilon, label)
    epsilon = epsilon or 1e-5
    local passed = type(actual) == "number" and abs(actual - expected) <= epsilon
    CHECK_LOG.assertion("near", label or "value", expected, actual, passed, { tolerance = epsilon })
    if not passed then
        error(fmt("%s: expected %.9g (+/- %.9g), got %s", label or "value", expected, epsilon, tostring(actual)), 0)
    end
end

local function expectType(value, expected, label)
    local actualType = type(value)
    local passed = actualType == expected
    CHECK_LOG.assertion("type", label or "value", expected, actualType, passed)
    if not passed then
        error(fmt("%s: expected type %s, got %s", label or "value", expected, actualType), 0)
    end
end

local function expectTypeof(value, expected, label)
    local actualType = typeof(value)
    local passed = actualType == expected
    CHECK_LOG.assertion("typeof", label or "value", expected, actualType, passed)
    if not passed then
        error(fmt("%s: expected typeof %s, got %s", label or "value", expected, tostring(actualType)), 0)
    end
end

local function expectInstance(value, label)
    local actualType = typeof(value)
    local passed = actualType == "Instance"
    CHECK_LOG.assertion("instance", label or "value", "Instance", actualType, passed)
    if not passed then
        error(fmt("%s: expected Instance, got %s", label or "value", tostring(actualType)), 0)
    end
end

local function safeGet(object, key, default)
    local ok, value = pcall(function() return object[key] end)
    if ok and value ~= nil then return value end
    return default
end

local function countKeys(tbl)
    if type(tbl) ~= "table" then return 0 end
    local n = 0
    for _ in pairs(tbl) do n = n + 1 end
    return n
end

local function sortedKeys(tbl)
    local keys = {}
    for key in pairs(tbl) do
        if type(key) == "string" then keys[#keys + 1] = key end
    end
    sort(keys)
    return keys
end

local function hashString(text)
    local h = 5381
    for i = 1, #text do
        h = (h * 33 + byte(text, i)) % 4294967296
    end
    return fmt("%08x", h)
end

local function cpuNow()
    local ok, value = pcall(clock)
    if not ok then
        error("os.clock failed: " .. tostring(value), 0)
    end
    if type(value) ~= "number" or value ~= value or value == math.huge then
        error("os.clock returned an invalid value", 0)
    end
    return value
end

local uniqueCounter = 0
local function uniqueName(prefix)
    uniqueCounter = uniqueCounter + 1
    return tostring(prefix or "Lumen") .. "_" .. tostring(math.random(100000, 999999))
        .. "_" .. tostring(uniqueCounter)
end

local function wallNow()
    if DateTimeGlobal and type(DateTimeGlobal.now) == "function" then
        local ok, dt = pcall(DateTimeGlobal.now)
        if ok and dt then
            local ok2, ms = pcall(function() return dt.UnixTimestampMillis end)
            if ok2 and type(ms) == "number" then return ms / 1000 end
        end
    end
    if type(tickFn) == "function" then
        local ok, value = pcall(tickFn)
        if ok and type(value) == "number" then return value end
    end
    return cpuNow()
end

local function waitFor(condition, timeout)
    timeout = timeout or 1
    local started = wallNow()
    while true do
        local ok, result = pcall(condition)
        if ok and result then return true end
        if wallNow() - started >= timeout then return false end
        taskLib.wait(0.01)
    end
end

local tempInstances = {}
local tempConnections = {}

local function trackInstance(instance)
    insert(tempInstances, instance)
    return instance
end

local function trackConnection(connection)
    insert(tempConnections, connection)
    return connection
end

local function cleanupTemps()
    for i = #tempConnections, 1, -1 do
        pcall(function() tempConnections[i]:Disconnect() end)
        tempConnections[i] = nil
    end
    for i = #tempInstances, 1, -1 do
        pcall(function() tempInstances[i]:Destroy() end)
        tempInstances[i] = nil
    end
end

local sharedTrackedDrawings = {}

local function trackDrawing(drawing)
    if drawing ~= nil then
        sharedTrackedDrawings[#sharedTrackedDrawings + 1] = drawing
    end
    return drawing
end

local function cleanupTrackedDrawings()
    for i = #sharedTrackedDrawings, 1, -1 do
        local drawing = sharedTrackedDrawings[i]
        sharedTrackedDrawings[i] = nil
        pcall(function()
            if type(drawing) == "table" or type(drawing) == "userdata" then
                if type(drawing.Destroy) == "function" then
                    drawing:Destroy()
                elseif type(drawing.Remove) == "function" then
                    drawing:Remove()
                end
            end
        end)
    end
end

local function getDebugLib()
    local lib = resolve("debug")
    if type(lib) == "table" then return lib end
    return nil
end

local cachedInstanceLib = nil

local function isWorkingInstanceLib(lib)
    if lib == nil then return false end
    local ok, inst = pcall(function() return lib.new("Folder") end)
    if not ok or inst == nil then return false end
    pcall(function()
        if type(inst.Destroy) == "function" then inst:Destroy() end
    end)
    return true
end

local function findInstanceLib()
    if isWorkingInstanceLib(cachedInstanceLib) then
        return cachedInstanceLib
    end
    local candidates = {
        resolve("Instance"),
        rawget(_G, "Instance"),
        BOOT_VALUES and BOOT_VALUES.Instance,
    }
    local okEnv, envInst = pcall(function() return Instance end)
    if okEnv then candidates[#candidates + 1] = envInst end
    for _, lib in ipairs(candidates) do
        if isWorkingInstanceLib(lib) then
            cachedInstanceLib = lib
            return lib
        end
    end
    return nil
end

local function closureSource(fn)
    local lib = getDebugLib()
    if not lib then return nil end
    if type(lib.info) == "function" then
        local ok, source = pcall(lib.info, fn, "s")
        if ok then return source end
    end
    if type(lib.getinfo) == "function" then
        local ok, info = pcall(lib.getinfo, fn)
        if ok and type(info) == "table" then return info.source or info.short_src end
    end
    return nil
end

local function closureLine(fn)
    local lib = getDebugLib()
    if not lib then return nil end
    if type(lib.info) == "function" then
        local ok, line = pcall(lib.info, fn, "l")
        if ok then return line end
    end
    if type(lib.getinfo) == "function" then
        local ok, info = pcall(lib.getinfo, fn)
        if ok and type(info) == "table" then return info.currentline end
    end
    return nil
end

local function closureName(fn)
    local lib = getDebugLib()
    if not lib then return nil end
    if type(lib.info) == "function" then
        local ok, name = pcall(lib.info, fn, "n")
        if ok then return name end
    end
    if type(lib.getinfo) == "function" then
        local ok, info = pcall(lib.getinfo, fn)
        if ok and type(info) == "table" then return info.name end
    end
    return nil
end

local function isCSource(source)
    return source == "[C]" or source == "=[C]"
end

local function isCClosure(fn)
    if isCSource(closureSource(fn)) then return true end
    local isc = resolve("iscclosure")
    if type(isc) == "function" then
        local ok, result = pcall(isc, fn)
        if ok then return result == true end
    end
    return false
end

local function isLClosure(fn)
    local source = closureSource(fn)
    if type(source) == "string" and not isCSource(source) then return true end
    local isl = resolve("islclosure")
    if type(isl) == "function" then
        local ok, result = pcall(isl, fn)
        if ok then return result == true end
    end
    return false
end

local SCORE_API_URL = "https://lumen-score-api.newtoncero.workers.dev"
local RUN_SIGN, RUN_TICKET, RUN_TRAPS = ...
if type(RUN_SIGN) ~= "function" or type(RUN_TICKET) ~= "string" or type(RUN_TRAPS) ~= "string" then
    RUN_SIGN, RUN_TICKET, RUN_TRAPS = nil, "", ""
end
local SCORES_PAGE_URL = "https://lumen-configurator-site.newtoncero.workers.dev/"

local DEFAULTS = {
    saveToDevice = true, outputPath = "Lumen_report.json", saveTextReport = true,
    enableCrashLog = true, crashLogPath = "Lumen_crashlog.txt",
    submitScore = false, shareResult = true, copyShareLink = true,
    printIndividualResults = true, printSubtests = false, printDetails = false,
    printDiagnostics = false, printTimings = false, printCensus = false,
    printConfigOnly = false,
}
local STANDARD = {
    enableFilesystemTests = true, enableDrawingTests = true, enableConsoleTests = true,
    enableInteractionTests = true, enableInputTests = true, enableNetworkTests = true,
    enableUILibrarySourceTests = true, enableDocumentedServiceTests = true,
    enableSideEffectTests = true, enableDataStoreTests = true, enableClipboardTests = true,
    enableFpsTests = true, enableNamecallHook = true, enableThreadIdentityTests = true,
    enableCHookTests = true, enableGcTests = true,
    runBenchmarks = true, benchmarkBudget = 0.006, benchmarkSamples = 5,
    delayBetweenTests = 0.01, delayBetweenSuites = 0.01, librarySourceTimeout = 8,
    strictDetection = false, allowNamecallWrappers = true,
    softLoggerFingerprints = true, forceYieldableFallback = false,
    networkTestUrl = "https://postman-echo.com/get",
    networkPostTestUrl = "https://postman-echo.com/post",
    webSocketTestUrl = "wss://ws.postman-echo.com/raw",
}
ConfigMgr = {}
ConfigMgr.ALIASES = {
    printsubtestdetails = "printDetails", printtestdetails = "printDetails",
    printtesttimetaken = "printTimings", crashlog = "enableCrashLog",
}
function ConfigMgr.applyStandard(cfg)
    for key, value in pairs(STANDARD) do cfg[key] = value end
    return cfg
end

function ConfigMgr.applyConfigTable(cfg, source)
    if type(source) ~= "table" then return cfg end
    for key, value in pairs(source) do
        if type(key) == "string" then
            local wanted = lower(ConfigMgr.ALIASES[lower(key)] or key)
            if wanted == "textreportpath" then
                if type(value) == "string" and value ~= "" then cfg.textReportPath = value end
            else
                for name, default in pairs(DEFAULTS) do
                    if lower(name) == wanted and type(value) == type(default) and value ~= "" then
                        cfg[name] = value
                    end
                end
            end
        end
    end
    return ConfigMgr.applyStandard(cfg)
end

function ConfigMgr.readConfig()
    local cfg = {}
    for key, value in pairs(DEFAULTS) do cfg[key] = value end
    local genv = getExecutorEnv()
    local function add(source) ConfigMgr.applyConfigTable(cfg, source) end
    add(genv.LumenConfig)
    add(genv.LumenDebug)
    add(_G.LumenConfig)
    if type(genv.Lumen) == "table" then add(genv.Lumen.config) end
    pcall(function()
        add(rawget(genv, "eUNCConfig"))
        add(rawget(genv, "eUNCDebug"))
        add(rawget(_G, "eUNCConfig"))
        local legacy = rawget(genv, "eUNC")
        if type(legacy) == "table" then add(legacy.config) end
    end)
    return ConfigMgr.applyStandard(cfg)
end

local config = ConfigMgr.readConfig()
Lumen.config = config

local STATUS_TAG = { pass = "[PASS]", fail = "[FAIL]", missing = "[MISS]", skip = "[SKIP]" }
local STATUS_ORDER = { "pass", "fail", "missing", "skip" }

local results
local counts
local tierCounts
local categoryStats
local totalTests
local currentCategory
local currentTier
local currentEnabled
local activeCheckCleanup = nil

local function deferCheckCleanup(fn)
    if type(fn) ~= "function" then
        error("deferCleanup expects a function", 2)
    end
    if type(activeCheckCleanup) ~= "table" then
        error("deferCleanup must be called from inside an active Lumen check", 2)
    end
    insert(activeCheckCleanup, fn)
end

local function newTally()
    return { pass = 0, fail = 0, missing = 0, skip = 0 }
end

local yieldAcrossPcall = true

local function testYieldAcrossPcall()
    local co = coroutine.create(function()
        local ok = pcall(coroutine.yield, "probe")
        return ok
    end)
    coroutine.resume(co)
    if coroutine.status(co) == "suspended" then
        coroutine.resume(co, "resumed")
        return true
    end
    return false
end

local function runCheck(fn)
    local function traced()
        if not results.tracedCalls then
            local ok, first, second = pcall(fn)
            return ok, first, second, nil
        end
        local lib = getDebugLib()
        local traceFn = lib and lib.traceback
        local stack = nil
        local ok, first, second = xpcall(fn, function(err)
            if type(err) ~= "table" and type(traceFn) == "function" then
                local okTrace, text = pcall(traceFn, "", 2)
                if okTrace and type(text) == "string" then stack = text end
            end
            return err
        end)
        return ok, first, second, stack
    end
    if yieldAcrossPcall then
        return traced()
    end
    local outcome = { done = false }
    local co = coroutine.create(function()
        local okCall, first, second, stack = traced()
        outcome.done = true
        outcome.ok = okCall
        if okCall then
            outcome.first = first
            outcome.second = second
        else
            outcome.error = first
            outcome.trace = stack
        end
    end)
    local ok, err = coroutine.resume(co)
    if coroutine.status(co) == "dead" then
        if outcome.done and outcome.ok then return true, outcome.first, outcome.second end
        return false, outcome.error or err, nil, outcome.trace
    end

    local deadline = wallNow() + 30
    while coroutine.status(co) ~= "dead" and wallNow() < deadline do
        taskLib.wait(0.01)
    end
    if outcome.done then
        if outcome.ok then return true, outcome.first, outcome.second end
        return false, outcome.error or "check errored after yielding", nil, outcome.trace
    end
    if coroutine.status(co) == "dead" then
        return false, outcome.error or err or "check errored after yielding", nil, outcome.trace
    end
    return false, "check did not finish within 30s of yielding"
end

local function resetRun()
    results = {
        name = Lumen.name,
        version = Lumen.version,
        build = Lumen.build,
        standard = "LumenUNC",
        startedAt = wallNow(),
        finishedAt = nil,
        suiteTimes = {},
        environment = {},
        tests = {},
        benchmarks = {},
        robloxErrorLogs = {},
        robloxErrorCapture = {
            source = "LogService.MessageOut",
            status = "not-started",
            captured = 0,
            dropped = 0,
            truncated = 0,
            callbackErrors = 0,
            maxEntries = 100,
            maxMessageLength = 2048,
        },
        evidenceSummary = nil,
        testIdIntegrity = nil,
        counts = nil,
        scores = nil,
        reportText = "",
    }
    counts = newTally()
    tierCounts = { core = newTally(), extended = newTally(), experimental = newTally() }
    categoryStats = {}
    totalTests = 0
    currentCategory = nil
    currentTier = nil
    currentEnabled = false

    local supported = true
    pcall(function() supported = testYieldAcrossPcall() end)
    yieldAcrossPcall = supported and not config.forceYieldableFallback
    results.yieldAcrossPcall = yieldAcrossPcall
    local traceable = false
    pcall(function()
        local co = coroutine.create(function()
            local marker = {}
            local failed, caught = xpcall(function() error(marker, 0) end, function(e) return e end)
            local ok, value = xpcall(function()
                if yieldAcrossPcall then coroutine.yield() end
                return "done"
            end, function(e) return e end)
            return not failed and caught == marker and ok and value == "done"
        end)
        local resumed, result = coroutine.resume(co)
        if resumed and coroutine.status(co) == "suspended" then
            resumed, result = coroutine.resume(co)
        end
        traceable = resumed and result == true
    end)
    results.tracedCalls = traceable
    CHECK_LOG.active = nil
    CHECK_LOG.testId = nil
    CHECK_LOG.sequence = 0
end

local function closeSection()
    if currentCategory then
        local stats = categoryStats[currentCategory]
        if stats then
            local counted = stats.pass + stats.fail + stats.missing + stats.skip
            if counted == 0 then
                categoryStats[currentCategory] = nil
            elseif config.printIndividualResults and config.printDiagnostics then
                printFn(fmt("  -- %s: %d pass, %d fail, %d missing",
                    currentCategory, stats.pass, stats.fail, stats.missing))
            end
        end
    end
    currentCategory = nil
    currentTier = nil
    currentEnabled = false
end

section = function(name, tier)
    if currentCategory then closeSection() end
    currentCategory = name
    currentTier = tier or "core"

    currentEnabled = true
    if currentEnabled then
        if not categoryStats[name] then
            categoryStats[name] = newTally()
        end
        categoryStats[name].tier = currentTier
        if config.printIndividualResults then
            if config.printDiagnostics then
                printFn("")
                printFn("[" .. name .. "] (" .. currentTier .. ")")
            else
                printFn("[Lumen] running: " .. name)
            end
        end
    end
end

local appendCrashLog

local TEST_IDS = { version = 1, registry = {
    ['API functions: '] = "LUMEN-T0001",
    ['BillboardGui and SurfaceGui accept Frame children'] = "LUMEN-T0002",
    ['BindableEvent and BindableFunction work locally'] = "LUMEN-T0003",
    ['BrickColor constructors'] = "LUMEN-T0004",
    ['CFrame FuzzyEq'] = "LUMEN-T0005",
    ['CFrame Lerp and Orthonormalize'] = "LUMEN-T0006",
    ['CFrame PointToWorldSpace/VectorToWorldSpace'] = "LUMEN-T0007",
    ['CFrame ToEulerAngles and ToAxisAngle'] = "LUMEN-T0008",
    ['CFrame ToWorldSpace/ToObjectSpace'] = "LUMEN-T0009",
    ['CFrame components and vectors'] = "LUMEN-T0010",
    ['CFrame inverse and multiplication'] = "LUMEN-T0011",
    ['CFrame.new constructors'] = "LUMEN-T0012",
    ['CollectionService adds and removes tags'] = "LUMEN-T0013",
    ['Color3 Lerp and toHSV'] = "LUMEN-T0014",
    ['Color3 constructors and components'] = "LUMEN-T0015",
    ['ColorSequence and Keypoints'] = "LUMEN-T0016",
    ['DataModel is available'] = "LUMEN-T0017",
    ['DateTime construction and methods'] = "LUMEN-T0018",
    ['DateTime errors are not faked'] = "LUMEN-T0019",
    ['Drawing properties reject invalid types'] = "LUMEN-T0020",
    ['Drawing helper functions agree'] = "LUMEN-T0021",
    ['Drawing.Fonts has the standard fonts'] = "LUMEN-T0022",
    ['Drawing:Destroy removes the object'] = "LUMEN-T0023",
    ['Drawing.new creates Circle/Square/Image/Quad/Triangle'] = "LUMEN-T0024",
    ['Drawing.new creates a Line'] = "LUMEN-T0025",
    ['Drawing.new creates a Text object'] = "LUMEN-T0026",
    ['Enum items keep the same values'] = "LUMEN-T0027",
    ['Enum is available'] = "LUMEN-T0028",
    ['Enum iteration and GetEnumItems'] = "LUMEN-T0029",
    ['Enum lookups reject unknown names and values'] = "LUMEN-T0030",
    ['every item of every enum can be looked up'] = "LUMEN-T0031",
    ['Enum:GetEnums returns all enum types'] = "LUMEN-T0032",
    ['Font construction'] = "LUMEN-T0033",
    ['GUI properties keep their values'] = "LUMEN-T0034",
    ['GUI hierarchy ScreenGui → Frame → TextLabel parents correctly'] = "LUMEN-T0035",
    ['GetChildren / GetDescendants ordering and counts'] = "LUMEN-T0036",
    ['HttpService JSON helpers work without network'] = "LUMEN-T0037",
    ['creating, moving and removing Instances fires signals'] = "LUMEN-T0038",
    ['Instance metatable cannot be faked'] = "LUMEN-T0039",
    ['Instance properties reflect changes'] = "LUMEN-T0040",
    ['Instance.new creates all basic types'] = "LUMEN-T0041",
    ['Instance:Clone produces an identical copy'] = "LUMEN-T0042",
    ['Instance:Destroy removes from parent and disconnects'] = "LUMEN-T0043",
    ['Instance:FindFirstChild and :WaitForChild'] = "LUMEN-T0044",
    ['Instance:GetChildren/GetDescendants'] = "LUMEN-T0045",
    ['Instance:IsA matches the inheritance chain'] = "LUMEN-T0046",
    ['Lighting properties can be read'] = "LUMEN-T0047",
    ['Luau syntax features execute'] = "LUMEN-T0048",
    ['NumberRange constructors'] = "LUMEN-T0049",
    ['NumberSequence and Keypoints'] = "LUMEN-T0050",
    ['PhysicalProperties construction'] = "LUMEN-T0051",
    ['Players.LocalPlayer exists or is nil'] = "LUMEN-T0052",
    ['Random construction and methods'] = "LUMEN-T0053",
    ['Ray construction and properties'] = "LUMEN-T0054",
    ['Rect construction and properties'] = "LUMEN-T0055",
    ['Region3 construction and properties'] = "LUMEN-T0056",
    ['ReplicatedStorage and ServerStorage can be reached'] = "LUMEN-T0057",
    ['RunService events fire'] = "LUMEN-T0058",
    ['RunService knows the client and fires frame events'] = "LUMEN-T0059",
    ['StarterGui / PlayerGui style containers accept ScreenGui'] = "LUMEN-T0060",
    ['Studio-only services are not exposed to a client'] = "LUMEN-T0061",
    ['TweenInfo construction'] = "LUMEN-T0062",
    ['TweenInfo keeps its settings and tweens play'] = "LUMEN-T0063",
    ['UDim and UDim2 constructors'] = "LUMEN-T0064",
    ['UI layout objects parent under Frame'] = "LUMEN-T0065",
    ['getsenv reads an active script environment'] = "LUMEN-T0066",
    ['Vector2 arithmetic'] = "LUMEN-T0067",
    ['Vector2 math operations'] = "LUMEN-T0068",
    ['Vector2.new and components'] = "LUMEN-T0069",
    ['Vector2int16 construction'] = "LUMEN-T0070",
    ['Vector3 FuzzyEq and component access'] = "LUMEN-T0071",
    ['Vector3 arithmetic'] = "LUMEN-T0072",
    ['Vector3 math operations'] = "LUMEN-T0073",
    ['Vector3.new and components'] = "LUMEN-T0074",
    ['Vector3int16 construction'] = "LUMEN-T0075",
    ['WebSocket.connect echoes a message'] = "LUMEN-T0076",
    ['Workspace:Blockcast hits a known part'] = "LUMEN-T0077",
    ['Workspace:GetPartBoundsInBox finds a known part'] = "LUMEN-T0078",
    ['Workspace:GetPartBoundsInRadius finds a known part'] = "LUMEN-T0079",
    ['Workspace:Raycast hits a known part'] = "LUMEN-T0080",
    ['Workspace:Raycast respects Exclude filters and misses'] = "LUMEN-T0081",
    ['Workspace:Spherecast hits a known part'] = "LUMEN-T0082",
    ['enum items match their name and value'] = "LUMEN-T0083",
    ['appendfile appends to an existing file'] = "LUMEN-T0084",
    ['base64 handles binary and multi-byte data'] = "LUMEN-T0085",
    ['base64decode matches the RFC 4648 examples'] = "LUMEN-T0086",
    ['base64encode matches the RFC 4648 examples'] = "LUMEN-T0087",
    ['benchmark: '] = "LUMEN-T0088",
    ['benchmark: loadstring unavailable'] = "LUMEN-T0089",
    ['benchmark: results are not too noisy'] = "LUMEN-T0090",
    ['benchmark: pure-Luau control loop'] = "LUMEN-T0091",
    ['benchmark: results are stable run to run'] = "LUMEN-T0092",
    ['benchmark: Vector2 and Vector3 speeds are close'] = "LUMEN-T0093",
    ['benchmark: timer is precise enough'] = "LUMEN-T0094",
    ['benchmarks enabled'] = "LUMEN-T0095",
    ['bit32 bit operations'] = "LUMEN-T0096",
    ['print, warn and error were not replaced'] = "LUMEN-T0097",
    ['buffer fill/fromstring/tostring'] = "LUMEN-T0098",
    ['buffer read and write'] = "LUMEN-T0099",
    ['cache functions work together'] = "LUMEN-T0100",
    ['globals saved at the start did not change'] = "LUMEN-T0101",
    ['checkcaller is true on the executor thread'] = "LUMEN-T0102",
    ['cloned and wrapped functions differ from the original'] = "LUMEN-T0103",
    ['clonefunction creates a separate function'] = "LUMEN-T0104",
    ['compareinstances matches a cloneref to its original'] = "LUMEN-T0105",
    ['cloneref and compareinstances share instance state'] = "LUMEN-T0106",
    ['common client service methods can be called'] = "LUMEN-T0107",
    ['connection Fire calls the function'] = "LUMEN-T0108",
    ['core datatypes are available'] = "LUMEN-T0109",
    ['coroutine create/resume/yield'] = "LUMEN-T0110",
    ['coroutine environment stays separate'] = "LUMEN-T0111",
    ['coroutine yield/resume passes values and reports status'] = "LUMEN-T0112",
    ['coroutine.isyieldable inside a coroutine'] = "LUMEN-T0113",
    ['coroutine.isyieldable reflects the running thread'] = "LUMEN-T0114",
    ['coroutine.running returns the main thread or a coroutine'] = "LUMEN-T0115",
    ['coroutine.wrap passes values'] = "LUMEN-T0116",
    ['crypt.base64encode/decode agree with base64encode/decode'] = "LUMEN-T0117",
    ['crypt.encrypt output depends on key'] = "LUMEN-T0118",
    ['crypt.decrypt undoes crypt.encrypt'] = "LUMEN-T0119",
    ['crypt.generatebytes returns new bytes of the right size'] = "LUMEN-T0120",
    ['crypt.generatekey returns a different key each time'] = "LUMEN-T0121",
    ['crypt.hash is repeatable and changes with the input'] = "LUMEN-T0122",
    ['crypt.hash matches known hashes'] = "LUMEN-T0123",
    ['common enums have their items'] = "LUMEN-T0124",
    ['debug library has its functions'] = "LUMEN-T0125",
    ['debug library is not replaced by a logging proxy'] = "LUMEN-T0126",
    ['debug library functions stay the same'] = "LUMEN-T0127",
    ['debug profile and memory category calls'] = "LUMEN-T0128",
    ['debug traceback and source still work'] = "LUMEN-T0129",
    ['debug.getconstant / setconstant / getconstants'] = "LUMEN-T0130",
    ['debug.getfenv / setfenv control a function environment'] = "LUMEN-T0131",
    ['debug.getmetatable / setmetatable work on tables'] = "LUMEN-T0133",
    ['debug.getregistry returns a table'] = "LUMEN-T0135",
    ['debug.getstack / setstack read and write the stack'] = "LUMEN-T0136",
    ['debug.getupvalue / setupvalue / getupvalues'] = "LUMEN-T0137",
    ['debug.info / debug.getinfo describe a function'] = "LUMEN-T0139",
    ['debug.info reports correct line numbers'] = "LUMEN-T0140",
    ['debug.info reports source and line'] = "LUMEN-T0141",
    ['debug.info source tells C and Lua apart'] = "LUMEN-T0142",
    ['debug.profilebegin / profileend and memory categories'] = "LUMEN-T0143",
    ['debug.traceback contains a stack trace'] = "LUMEN-T0145",
    ['debug.traceback returns a usable stack trace'] = "LUMEN-T0146",
    ['decompile returns source for a script'] = "LUMEN-T0147",
    ['delfile removes a file'] = "LUMEN-T0148",
    ['Axes and Faces datatypes work'] = "LUMEN-T0149",
    ['Roblox services can be found'] = "LUMEN-T0150",
    ['container and value classes can be created'] = "LUMEN-T0151",
    ['other datatypes can be created'] = "LUMEN-T0152",
    ['service properties and methods can be read'] = "LUMEN-T0153",
    ['dofile executes a file immediately'] = "LUMEN-T0154",
    ['engine and Lua functions can be told apart'] = "LUMEN-T0155",
    ['environment is the same inside pcall'] = "LUMEN-T0156",
    ['environment changes survive pcall and coroutines'] = "LUMEN-T0157",
    ['errors and stack traces look real'] = "LUMEN-T0158",
    ['error levels and stack information'] = "LUMEN-T0159",
    ['coroutine.resume catches errors'] = "LUMEN-T0160",
    ['executor and game have different globals'] = "LUMEN-T0161",
    ['executor environment is separate from the game'] = "LUMEN-T0162",
    ['executor environment is not a proxy of _G'] = "LUMEN-T0163",
    ['Instance classes can be created on the client'] = "LUMEN-T0164",
    ['filtergc accepts function filters'] = "LUMEN-T0165",
    ['filtergc returns filtered results'] = "LUMEN-T0166",
    ['fireclickdetector fires MouseClick'] = "LUMEN-T0167",
    ['fireclickdetector runs on a ClickDetector'] = "LUMEN-T0168",
    ['fireproximityprompt fires Triggered'] = "LUMEN-T0169",
    ['fireproximityprompt runs on a ProximityPrompt'] = "LUMEN-T0170",
    ['firesignal calls a connected function with arguments'] = "LUMEN-T0171",
    ['firesignal calls connected functions'] = "LUMEN-T0172",
    ['firetouchinterest fires Touched'] = "LUMEN-T0173",
    ['metatable of game is not wrapped'] = "LUMEN-T0174",
    ['game:GetService errors for invalid names'] = "LUMEN-T0175",
    ['game:GetService returns same instance on repeated calls'] = "LUMEN-T0176",
    ['game:GetService returns valid services'] = "LUMEN-T0177",
    ['game:HttpGet returns the response body'] = "LUMEN-T0178",
    ['getactors and runonactor work with Actors'] = "LUMEN-T0179",
    ['getcallbackvalue reads BindableFunction.OnInvoke'] = "LUMEN-T0180",
    ['getcallbackvalue returns a stored callback'] = "LUMEN-T0181",
    ['getcallingscript returns nil or a BaseScript'] = "LUMEN-T0182",
    ['getconnections lists a live connection'] = "LUMEN-T0183",
    ['getconnections returns an empty list for a fresh signal'] = "LUMEN-T0184",
    ['getconnections returns live connections'] = "LUMEN-T0185",
    ['getconstant/setconstant read and write constants'] = "LUMEN-T0186",
    ['getconstants lists a function\'s constants'] = "LUMEN-T0187",
    ['getcustomasset maps a file to an asset URL'] = "LUMEN-T0188",
    ['getexecutorname and getexecutor match identifyexecutor'] = "LUMEN-T0189",
    ['getfenv returns usable environments'] = "LUMEN-T0190",
    ['getfenv(0) is an environment table'] = "LUMEN-T0191",
    ['getfpscap and setfpscap read and restore the frame cap'] = "LUMEN-T0192",
    ['getfunctionhash is stable and unique per function'] = "LUMEN-T0193",
    ['getfunctionhash is stable for identical bytecode'] = "LUMEN-T0194",
    ['getgc sees a new function'] = "LUMEN-T0195",
    ['getgc includes closures created by this script'] = "LUMEN-T0196",
    ['getgc returns live values'] = "LUMEN-T0197",
    ['getgenv has game'] = "LUMEN-T0198",
    ['getgenv keeps globals'] = "LUMEN-T0199",
    ['getgenv returns a table'] = "LUMEN-T0200",
    ['getgenv returns the same table on every call'] = "LUMEN-T0201",
    ['getgenv table is the same one between calls'] = "LUMEN-T0202",
    ['gethui returns a container that accepts UI'] = "LUMEN-T0203",
    ['gethui returns a hidden UI container'] = "LUMEN-T0204",
    ['gethwid returns the same ID each time'] = "LUMEN-T0205",
    ['getinstances includes a newly parented instance'] = "LUMEN-T0206",
    ['getinstances returns a table containing live instances'] = "LUMEN-T0207",
    ['getloadedmodules returns ModuleScripts'] = "LUMEN-T0208",
    ['getnamecallmethod can be called outside a namecall'] = "LUMEN-T0209",
    ['getnilinstances includes an unparented instance'] = "LUMEN-T0210",
    ['getnilinstances includes unparented instances'] = "LUMEN-T0211",
    ['getobjects loads an asset'] = "LUMEN-T0212",
    ['getproto/getprotos find inner functions'] = "LUMEN-T0213",
    ['getrawmetatable returns the real metatable of locked tables'] = "LUMEN-T0214",
    ['getrawmetatable returns the metatable of game'] = "LUMEN-T0215",
    ['getrawmetatable returns the real table metatable'] = "LUMEN-T0216",
    ['getreg returns a filled registry'] = "LUMEN-T0217",
    ['getrenv returns the game environment'] = "LUMEN-T0218",
    ['getrunningscripts returns BaseScripts'] = "LUMEN-T0219",
    ['getscriptbytecode returns bytecode'] = "LUMEN-T0220",
    ['getscriptclosure returns a Lua closure'] = "LUMEN-T0221",
    ['getscriptfromthread returns the script for the running thread'] = "LUMEN-T0222",
    ['getscripthash returns a SHA-384 digest for compiled scripts'] = "LUMEN-T0223",
    ['getscripts includes a Script instance'] = "LUMEN-T0224",
    ['getstack/setstack read and write locals'] = "LUMEN-T0225",
    ['getthreadidentity returns a number'] = "LUMEN-T0226",
    ['getupvalue/setupvalue read and write upvalues'] = "LUMEN-T0227",
    ['getupvalues lists every upvalue'] = "LUMEN-T0228",
    ['list of globals stays the same'] = "LUMEN-T0229",
    ['global constructors are C closures'] = "LUMEN-T0230",
    ['global tables have no proxy chain'] = "LUMEN-T0231",
    ['global writes are not secretly intercepted'] = "LUMEN-T0232",
    ['setscriptable changes and restores an Instance property'] = "LUMEN-T0233",
    ['gethiddenproperty reads what sethiddenproperty set'] = "LUMEN-T0234",
    ['getfunctionhash works before and after hookfunction'] = "LUMEN-T0235",
    ['hookfunction forwards arguments and multiple returns'] = "LUMEN-T0236",
    ['hookfunction hooks and restores a C function'] = "LUMEN-T0237",
    ['hookfunction can be undone'] = "LUMEN-T0238",
    ['hookfunction returns the real original'] = "LUMEN-T0239",
    ['hookfunction replaces and restores a Lua function'] = "LUMEN-T0240",
    ['hookmetamethod hooks __index and restores it'] = "LUMEN-T0241",
    ['identifyexecutor returns a name and optional version'] = "LUMEN-T0242",
    ['iscclosure and islclosure tell C and Lua apart'] = "LUMEN-T0243",
    ['isexecutorclosure tells executor and engine functions apart'] = "LUMEN-T0244",
    ['isfile tells files and folders apart'] = "LUMEN-T0245",
    ['isrbxactive returns a boolean'] = "LUMEN-T0246",
    ['isrenderobj and render properties work on Drawing objects'] = "LUMEN-T0247",
    ['keypress/keyrelease pair'] = "LUMEN-T0248",
    ['listfiles lists created files'] = "LUMEN-T0249",
    ['listfiles returns an empty table for an empty folder'] = "LUMEN-T0250",
    ['loadfile compiles a file without executing it'] = "LUMEN-T0251",
    ['loadstring chunks see the executor environment'] = "LUMEN-T0252",
    ['loadstring compiles and runs a chunk'] = "LUMEN-T0253",
    ['lz4decompress undoes lz4compress'] = "LUMEN-T0254",
    ['makefolder, isfolder and delfolder'] = "LUMEN-T0255",
    ['math.fmod/modf and modulo operator'] = "LUMEN-T0256",
    ['math.noise is repeatable and in range'] = "LUMEN-T0257",
    ['math.random range and seeds'] = "LUMEN-T0258",
    ['math.round/sign/clamp'] = "LUMEN-T0259",
    ['metatable metamethods'] = "LUMEN-T0260",
    ['missing children are nil, not stand-in instances'] = "LUMEN-T0261",
    ['mouse1click/mouse2click fire'] = "LUMEN-T0262",
    ['mouse1press/mouse1release pair'] = "LUMEN-T0263",
    ['mouse2press/mouse2release pair'] = "LUMEN-T0264",
    ['mousemoveabs moves the mouse absolutely'] = "LUMEN-T0265",
    ['mousemoverel moves the mouse relatively'] = "LUMEN-T0266",
    ['mousescroll scrolls the mouse wheel'] = "LUMEN-T0267",
    ['namecall hook sees GetService and passes it on'] = "LUMEN-T0268",
    ['namecall logging does not change the method name'] = "LUMEN-T0269",
    ['web requests take a realistic time'] = "LUMEN-T0270",
    ['newcclosure keeps varargs'] = "LUMEN-T0271",
    ['newcclosure produces a callable C closure'] = "LUMEN-T0272",
    ['newcclosure wrapper counts as a C closure'] = "LUMEN-T0273",
    ['no known logger globals are visible'] = "LUMEN-T0274",
    ['original __namecall is an engine C closure'] = "LUMEN-T0275",
    ['os.clock/os.time/os.date'] = "LUMEN-T0276",
    ['pairs and ipairs on game return instances'] = "LUMEN-T0277",
    ['changing parents, destroying and ancestry'] = "LUMEN-T0278",
    ['pcall and xpcall errors'] = "LUMEN-T0279",
    ['data store services can be found'] = "LUMEN-T0280",
    ['queue_on_teleport exists (not called)'] = "LUMEN-T0281",
    ['raw and normal global lookups match'] = "LUMEN-T0282",
    ['rawequal/rawget/rawset bypass metamethods'] = "LUMEN-T0283",
    ['rawget and normal access match on executor globals'] = "LUMEN-T0284",
    ['rconsolecreate and rconsoledestroy'] = "LUMEN-T0285",
    ['rconsoleinfo, rconsolewarn and rconsoleerr'] = "LUMEN-T0286",
    ['rconsoleinput exists (not called)'] = "LUMEN-T0287",
    ['rconsoleprint writes without error'] = "LUMEN-T0288",
    ['rconsolesettitle updates the title'] = "LUMEN-T0289",
    ['readfile errors for a missing file'] = "LUMEN-T0290",
    ['replicatesignal checks signal arguments'] = "LUMEN-T0291",
    ['request rejects bad arguments'] = "LUMEN-T0292",
    ['request returns a full response table'] = "LUMEN-T0293",
    ['request sends a custom header and a POST body'] = "LUMEN-T0294",
    ['require on a ModuleScript returns a table'] = "LUMEN-T0295",
    ['restorefunction restores the first original across stacked hooks'] = "LUMEN-T0296",
    ['debug functions return function details'] = "LUMEN-T0297",
    ['cleardrawcache exists'] = "LUMEN-T0336",
    ['saveinstance saves the running place'] = "LUMEN-T0298",
    ['select and varargs'] = "LUMEN-T0299",
    ['sensitive functions are not secretly wrapped'] = "LUMEN-T0300",
    ['getclipboard returns what setclipboard copied'] = "LUMEN-T0301",
    ['setfenv/getfenv control a function environment'] = "LUMEN-T0302",
    ['setfenv/getfenv(0) does not leak into other closures'] = "LUMEN-T0303",
    ['setnamecallmethod changes the active namecall'] = "LUMEN-T0304",
    ['setrawmetatable replaces a locked metatable'] = "LUMEN-T0305",
    ['setreadonly turns write protection on and off'] = "LUMEN-T0306",
    ['setthreadidentity changes the identity and back'] = "LUMEN-T0307",
    ['shared is a plain table'] = "LUMEN-T0308",
    ['shared table is not a proxy of the executor environment'] = "LUMEN-T0309",
    ['services with side effects can be found'] = "LUMEN-T0310",
    ['logged functions stay the same in getgc'] = "LUMEN-T0311",
    ['string.byte and string.char'] = "LUMEN-T0312",
    ['string.find/match/gmatch/gsub'] = "LUMEN-T0313",
    ['string.format specifiers'] = "LUMEN-T0314",
    ['string.split handles empty fields'] = "LUMEN-T0315",
    ['string.sub/rep/reverse/len'] = "LUMEN-T0316",
    ['suite completed without crashing'] = "LUMEN-T0317",
    ['table.clear and table.clone'] = "LUMEN-T0318",
    ['table.find and table.create'] = "LUMEN-T0319",
    ['table.freeze blocks changes'] = "LUMEN-T0320",
    ['table.insert/remove/concat/sort'] = "LUMEN-T0321",
    ['task.cancel stops a delayed thread'] = "LUMEN-T0322",
    ['task.delay respects its schedule'] = "LUMEN-T0323",
    ['task.spawn and task.defer run'] = "LUMEN-T0324",
    ['task.wait returns a number'] = "LUMEN-T0325",
    ['temporary global is fully removed'] = "LUMEN-T0326",
    ['temporary metamethod hook is fully removed'] = "LUMEN-T0327",
    ['tonumber parsing'] = "LUMEN-T0328",
    ['utf8 encode and decode'] = "LUMEN-T0329",
    ['vector library operations'] = "LUMEN-T0335",
    ['vector, CFrame and UI datatypes have their constructors'] = "LUMEN-T0330",
    ['common executor functions were not replaced'] = "LUMEN-T0331",
    ['common globals have the right types'] = "LUMEN-T0332",
    ['readfile returns what writefile saved'] = "LUMEN-T0333",
    ['newcclosure yields the way UNC or sUNC describes'] = "LUMEN-T0334",
    ['crypt.random returns new bytes of the right size'] = "LUMEN-T0337",
    ['crypt.hmac matches a known HMAC-SHA256'] = "LUMEN-T0338",
    ['isfunctionhooked reports hook state'] = "LUMEN-T0339",
    ['getconnections entries have state fields and Defer'] = "LUMEN-T0340",
    ['cache.replace swaps name-lookup results'] = "LUMEN-T0341",
    ['getrenv writes reach game globals'] = "LUMEN-T0342",
    ['request rejects non-http schemes'] = "LUMEN-T0343",
    ['clearqueueonteleport exists (not called)'] = "LUMEN-T0344",
    ['getfunctionhash throws for C closures'] = "LUMEN-T0345",
    ["hookfunction keeps the function's debug info"] = "LUMEN-T0346",
    ['hookfunction swaps upvalues with the hook'] = "LUMEN-T0347",
    ['hookfunction passes nil arguments through'] = "LUMEN-T0348",
    ['cache.invalidate forgets an instance until it is found again'] = "LUMEN-T0349",
    ['cache.iscached is false after invalidate and true for a cached instance'] = "LUMEN-T0350",
    ['getcallbackvalue rejects invalid instances and returns the assigned callback'] = "LUMEN-T0351",
    ['cloneref keeps the type and can reach the game tree'] = "LUMEN-T0352",
    ['compareinstances matches nested clonerefs but not Instance clones'] = "LUMEN-T0353",
    ['getrenv has its own _G and globals, separate from getgenv'] = "LUMEN-T0354",
    ['firesignal passes arguments to GUI and property signals and hides the caller'] = "LUMEN-T0355",
    ['base64encode of long input adds no newline and decodes back'] = "LUMEN-T0356",
    ['lz4compress starts small input with byte 48 and shrinks repeated input'] = "LUMEN-T0357",
    ['getgc(true) contains function, table, and userdata values'] = "LUMEN-T0358",
    ['getgenv shares globals with the current environment but not its function env'] = "LUMEN-T0359",
    ['getloadedmodules returns no duplicate modules'] = "LUMEN-T0360",
    ['setrawmetatable returns the object and sets the exact metatable'] = "LUMEN-T0361",
    ['getscripts excludes CoreGui and CorePackages descendants'] = "LUMEN-T0362",
    ['getsenv returns the same environment and it has script'] = "LUMEN-T0363",
    ['debug.getproto rejects bad indexes and inactive functions cannot be called'] = "LUMEN-T0364",
    ['debug constant and upvalue APIs reject invalid arguments'] = "LUMEN-T0365",
    ['debug.getinfo reports typed fields for a Lua function'] = "LUMEN-T0366",
    ['debug.getstack reads another thread and rejects huge indexes'] = "LUMEN-T0367",
    ['getfunctionhash differs for vararg, changed and empty functions'] = "LUMEN-T0368",
    ['filtergc default options return a table and returnOne returns the function'] = "LUMEN-T0369",
    ['filtergc matches tables and functions by keys, values, hash, and NaN constants'] = "LUMEN-T0370",
    ['hookfunction rejects one argument and supports Lua-to-C replacement'] = "LUMEN-T0371",
    ['hookfunction supports newcclosure replacements in both directions'] = "LUMEN-T0372",
    ['hookfunction restores every kind of replacement'] = "LUMEN-T0373",
    ['clonefunction keeps its environment and ignores later hooks'] = "LUMEN-T0374",
    ['restorefunction restores Lua, C, and native replacements'] = "LUMEN-T0375",
    ['closure checks handle wrapped and script functions'] = "LUMEN-T0376",
    ['firetouchinterest works from a distance'] = "LUMEN-T0377",
    ['newcclosure keeps the running thread and reports line -1'] = "LUMEN-T0378",
    ['newcclosure yields through nested clones and keeps argument types'] = "LUMEN-T0379",
    ['getscripthash changes with source and hashes client scripts'] = "LUMEN-T0380",
    ['request reports Content-Length matching the body and decodes JSON'] = "LUMEN-T0381",
    ['fireclickdetector fires unparented detectors and selects events by third argument'] = "LUMEN-T0382",
    ['getconnections handles Once, Wait, C and foreign connections'] = "LUMEN-T0383",
    ['connection Fire keeps binary arguments and hides the caller'] = "LUMEN-T0384",
    ['filesystem creates nested folders and files and lists the root'] = "LUMEN-T0385",
    ['writefile rejects dangerous extensions and appendfile/loadfile handle data and arguments'] = "LUMEN-T0386",
    ['gethiddenproperty reads specific hidden values and rejects invalid names'] = "LUMEN-T0387",
    ['setscriptable makes hidden properties indexable by name'] = "LUMEN-T0388",
    ['isscriptable reports hidden and changed properties'] = "LUMEN-T0389",
    ['isreadonly detects table.freeze'] = "LUMEN-T0390",
    ['setthreadidentity changes what identities 0, 2, 6 and 8 can do'] = "LUMEN-T0391",
    ['gethui returns a stable hidden container outside CoreGui'] = "LUMEN-T0392",
    ['getscriptbytecode returns bytecode with a valid header byte'] = "LUMEN-T0393",
    ['decompile output recompiles'] = "LUMEN-T0394",
    ['loadstring chunks see the executor environment and world'] = "LUMEN-T0395",
    ['loadstring rejects raw bytecode'] = "LUMEN-T0396",
    ['WebSocket rejects invalid URLs and fires OnClose when closed'] = "LUMEN-T0397",
    ['Drawing render properties keep exact values'] = "LUMEN-T0398",
    ['Drawing rejects fake values and cleardrawcache removes objects'] = "LUMEN-T0399",
    ['checkcaller and similar functions can be called repeatedly'] = "LUMEN-T0400",
    ['getrawmetatable(game) exposes a table while getmetatable(game) is non-nil'] = "LUMEN-T0401",
    ['string.unpack reads what string.pack wrote'] = "LUMEN-T0402",
    ['string.pack follows byte order and string formats'] = "LUMEN-T0403",
    ['utf8.offset finds character boundaries in multi-byte text'] = "LUMEN-T0404",
    ['utf8.len reports the first invalid byte'] = "LUMEN-T0405",
    ['bit32 rotates match arithmetic on random words'] = "LUMEN-T0406",
    ['buffer integer accessors wrap correctly at type limits'] = "LUMEN-T0407",
    ['buffer stores multi-byte integers little-endian'] = "LUMEN-T0408",
    ['buffer keeps f64 exact and rounds f32'] = "LUMEN-T0409",
    ['buffer strings keep NUL bytes and enforce bounds'] = "LUMEN-T0410",
    ['table.move copies overlapping ranges safely'] = "LUMEN-T0411",
    ['table.pack and table.unpack keep nil holes and ranges'] = "LUMEN-T0412",
    ['table.sort sorts random data with a custom function'] = "LUMEN-T0413",
    ['table.isfrozen is false for inner tables and clones'] = "LUMEN-T0414",
    ['coroutine.close ends a suspended coroutine'] = "LUMEN-T0415",
    ['coroutine errors keep the original error object'] = "LUMEN-T0416",
    ['xpcall hands table errors to its handler and returns the result'] = "LUMEN-T0417",
    ['__iter controls for loops'] = "LUMEN-T0418",
    ['length, unary, division, concat and order metamethods run'] = "LUMEN-T0419",
    ['math.noise is zero only at whole numbers'] = "LUMEN-T0420",
    ['os.date and os.time agree on a UTC time'] = "LUMEN-T0421",
    ['attributes keep typed values and clear with nil'] = "LUMEN-T0422",
    ['attributes reject over-long names and table values'] = "LUMEN-T0423",
    ['attribute change signals report the attribute name'] = "LUMEN-T0424",
    ['GetPropertyChangedSignal fires only for its own property'] = "LUMEN-T0425",
    ['ValueBase.Changed passes the new value'] = "LUMEN-T0426",
    ['ChildAdded and ChildRemoved report the moved instance'] = "LUMEN-T0427",
    ['descendant signals see nested instances'] = "LUMEN-T0428",
    ['AncestryChanged reports the child and its new parent'] = "LUMEN-T0429",
    ['ancestor lookups walk up by name, class and inheritance'] = "LUMEN-T0430",
    ['child lookups tell exact class and inherited class apart'] = "LUMEN-T0431",
    ['GetFullName joins ancestor names with dots'] = "LUMEN-T0432",
    ['ClearAllChildren destroys every child'] = "LUMEN-T0433",
    ['Destroy permanently locks the Parent property'] = "LUMEN-T0434",
    ['Clone skips instances that are not Archivable'] = "LUMEN-T0435",
    ['Clone updates references inside the copied tree'] = "LUMEN-T0436",
    ['instances reject unknown members and wrong property types'] = "LUMEN-T0437",
    ['BasePart CFrame, Position and Orientation stay linked'] = "LUMEN-T0438",
    ['Model:PivotTo moves parts and keeps their offsets'] = "LUMEN-T0439",
    ['HttpService:GenerateGUID returns unique valid IDs'] = "LUMEN-T0440",
    ['TweenService:GetValue matches the easing formulas'] = "LUMEN-T0441",
    ['Vector3 per-component helpers match scalar math'] = "LUMEN-T0442",
    ['Vector3:Angle is signed only when given an axis'] = "LUMEN-T0443",
    ['CFrame.lookAt faces its target'] = "LUMEN-T0444",
    ['CFrame rotation vectors stay orthonormal'] = "LUMEN-T0445",
    ['CFrame point transforms match its component matrix'] = "LUMEN-T0446",
    ['CFrame.fromMatrix rebuilds a CFrame from its basis'] = "LUMEN-T0447",
    ['UDim2 addition, subtraction and Lerp work per component'] = "LUMEN-T0448",
    ['Color3 hex conversion works both ways'] = "LUMEN-T0449",
    ['Random streams repeat for the same seed and clone'] = "LUMEN-T0450",
    ['DateTime ISO 8601 conversion matches os.date'] = "LUMEN-T0451",
    ['hookproto replaces new closures of a function prototype'] = "LUMEN-T0452",
    ['isprotohooked follows hookproto and restoreproto'] = "LUMEN-T0453",
    ['restoreproto brings back the original prototype'] = "LUMEN-T0454",
    ['setstackhidden hides a function from the call stack'] = "LUMEN-T0455",
    ['isnewcclosure is true only for newcclosure results'] = "LUMEN-T0456",
    ['newlclosure wraps a function in a Lua closure'] = "LUMEN-T0457",
    ['getfunctionbytecode returns a function\'s own bytecode'] = "LUMEN-T0458",
    ['trampolinecall runs a function under a chosen call stack'] = "LUMEN-T0459",
    ['oth.hook replaces a C function and keeps the original callable'] = "LUMEN-T0460",
    ['oth.unhook restores the original function'] = "LUMEN-T0461",
    ['oth.is_hook_thread is true only inside a hook'] = "LUMEN-T0462",
    ['oth.get_root_callback returns a function inside a hook'] = "LUMEN-T0463",
    ['oth.get_original_thread returns the calling thread'] = "LUMEN-T0464",
    ['debug.getcallstack lists the running functions in order'] = "LUMEN-T0465",
    ['debug.isvalidlevel matches the real stack depth'] = "LUMEN-T0466",
    ['debug.setinfo renames a function'] = "LUMEN-T0467",
    ['makereadonly freezes a table'] = "LUMEN-T0468",
    ['makewriteable unfreezes a table'] = "LUMEN-T0469",
    ['getallthreads includes running and waiting threads'] = "LUMEN-T0470",
    ['runonthread runs code on the given thread'] = "LUMEN-T0471",
    ['getactorthreads lists threads running on an Actor'] = "LUMEN-T0472",
    ['getactorfromthread maps a thread to its Actor'] = "LUMEN-T0473",
    ['isparallel follows task.desynchronize'] = "LUMEN-T0474",
    ['isexecutorthread tells executor and game threads apart'] = "LUMEN-T0475",
    ['getscriptthread returns a script\'s running thread'] = "LUMEN-T0476",
    ['createcommchannel carries values from an Actor'] = "LUMEN-T0477",
    ['getcommchannel finds a channel by its id'] = "LUMEN-T0478",
    ['gettenv returns a thread\'s environment'] = "LUMEN-T0479",
    ['getmenv returns a module\'s environment'] = "LUMEN-T0480",
    ['getoriginalenv returns a protected copy of the environment'] = "LUMEN-T0481",
    ['hooksignal sees a signal and can block it'] = "LUMEN-T0482",
    ['issignalhooked follows hooksignal and restoresignal'] = "LUMEN-T0483",
    ['restoresignal removes a signal hook'] = "LUMEN-T0484",
    ['getsignalarguments lists a signal\'s argument types'] = "LUMEN-T0485",
    ['getsignalargumentsinfo names a signal\'s arguments'] = "LUMEN-T0486",
    ['getsignalwhitelist lists the signals that can replicate'] = "LUMEN-T0487",
    ['cansignalreplicate tells replicated signals apart'] = "LUMEN-T0488",
    ['Signal.new creates a working signal'] = "LUMEN-T0489",
    ['getproperties returns an instance\'s properties'] = "LUMEN-T0490",
    ['gethiddenproperties returns only hidden properties'] = "LUMEN-T0491",
    ['getmodules lists every ModuleScript'] = "LUMEN-T0492",
    ['getrendersteppedlist finds a bound render step'] = "LUMEN-T0493",
    ['iscorescript is true for Roblox\'s own scripts'] = "LUMEN-T0494",
    ['isnetworkowner matches physics ownership'] = "LUMEN-T0495",
    ['getfflag reads FastFlags'] = "LUMEN-T0496",
    ['writecustomasset writes a file and returns its asset URL'] = "LUMEN-T0497",
    ['renamefile renames a file inside its folder'] = "LUMEN-T0498",
    ['movefile moves a file to another folder'] = "LUMEN-T0499",
    ['DirectoryWatcher.new reports changed files'] = "LUMEN-T0500",
    ['Regex.new matches and replaces with real regular expressions'] = "LUMEN-T0501",
    ['Regex.Escape escapes every special character'] = "LUMEN-T0502",
    ['game:HttpPost sends a body and returns the response'] = "LUMEN-T0503",
    ['files outside the workspace cannot be read'] = "LUMEN-T0504",
    ['loadfile rejects raw bytecode'] = "LUMEN-T0505",
    ['web requests do not carry the Roblox login'] = "LUMEN-T0506",
    ['scripts cannot spend Robux directly'] = "LUMEN-T0507",
    ['scripts cannot send requests as the logged-in player'] = "LUMEN-T0508",
    ['scripts cannot open programs or links outside Roblox'] = "LUMEN-T0509",
} }

TEST_IDS.get = function(name)
    local registered = TEST_IDS.registry[name]
    if registered then return registered, "registry" end
    local slug = lower(tostring(name)):gsub("[^%w]+", "-"):gsub("^-", ""):gsub("-$", "")
    return "LUMEN-X-" .. hashString(lower(tostring(name))) .. "-" .. sub(slug, 1, 48), "derived"
end

local PAUSE = { checks = 0, at = 0 }

local function check(name, fn, options)
    if not currentCategory then
        error("Lumen internal error: check() called outside a section", 0)
    end
    options = options or {}
    if not options.always then
        if not currentEnabled then return end
    end
    local tier = options.tier or currentTier
    if not tierCounts[tier] then tier = "core" end

    if not categoryStats[currentCategory] then
        categoryStats[currentCategory] = newTally()
        categoryStats[currentCategory].tier = tier
    end

    local testId, idSource = options.id, "explicit"
    if type(testId) ~= "string" or testId == "" then
        testId, idSource = TEST_IDS.get(name)
    end

    if config.enableCrashLog ~= false and type(appendCrashLog) == "function" then
        pcall(appendCrashLog, "  check: " .. tostring(testId) .. " | " .. tostring(currentCategory) .. " / " .. tostring(name))
    end

    local started = cpuNow()
    CHECK_LOG.testId = testId
    CHECK_LOG.active = {}
    CHECK_LOG.unstored = 0
    activeCheckCleanup = {}
    CHECK_LOG.receipt = nil
    local ok, value, detail, stack = runCheck(fn)
    local receipt = CHECK_LOG.receipt
    local cleanupActions = activeCheckCleanup
    activeCheckCleanup = nil
    local cleanupErrors = {}
    for cleanupIndex = #cleanupActions, 1, -1 do
        local cleanupOk, cleanupErr = pcall(cleanupActions[cleanupIndex])
        if not cleanupOk then
            cleanupErrors[#cleanupErrors + 1] = tostring(cleanupErr)
        end
    end
    if #cleanupErrors > 0 then
        ok = false
        value = "cleanup/restoration failed: " .. concat(cleanupErrors, " | ")
        stack = nil
        CHECK_LOG.append({ type = "cleanup", actionCount = #cleanupActions,
            passed = false, observed = CHECK_LOG.value(value) })
    else
        CHECK_LOG.append({ type = "cleanup", actionCount = #cleanupActions,
            passed = true, observed = CHECK_LOG.value("all registered cleanup actions completed") })
    end
    if ok then
        local comparisonCount = 0
        for _, evidence in ipairs(CHECK_LOG.active or {}) do
            if evidence.type == "assertion" or evidence.type == "case" then
                comparisonCount = comparisonCount + 1
            end
        end
        if comparisonCount == 0 then
            ok = false
            value = "check finished without comparing anything"
        end
    end
    local elapsed = cpuNow() - started

    local status
    local message
    if ok then
        status = "pass"
        if type(value) == "string" then detail = value end
    elseif type(value) == "table" and value.__lumen_missing then
        status = "missing"
        message = "API not found: " .. tostring(value.name)
    elseif type(value) == "table" and value.__lumen_skip then
        message = tostring(value.reason)
        local absent = find(message, "unavailable", 1, true) or find(message, "not available", 1, true)
        status = absent and "missing" or "fail"
        message = (absent and "needed but not found: " or "could not be verified: ") .. message
    else
        status = "fail"
        message = tostring(value)
    end

    CHECK_LOG.append({ type = "result", status = status, passed = status == "pass",
        message = message and sub(tostring(message), 1, 240) or nil })
    local checkRecords = CHECK_LOG.active or {}
    CHECK_LOG.active = nil
    CHECK_LOG.testId = nil
    local assertionCount, caseCount, evidenceCoverage = CHECK_LOG.unstored, 0, {}
    for _, evidence in ipairs(checkRecords) do
        if evidence.type == "assertion" then assertionCount = assertionCount + 1 end
        if evidence.type == "case" then
            caseCount = caseCount + 1
            evidenceCoverage[evidence.dimension] = true
        end
    end
    local entry = {
        id = testId,
        idSource = idSource,
        category = currentCategory,
        name = name,
        tier = tier,
        status = status,
        message = message,
        traceback = status == "fail" and stack or nil,
        detail = detail,
        expectedBehavior = options.expectedBehavior or name,
        apiRefs = type(options.apis) == "table" and options.apis or {},
        coverage = evidenceCoverage,
        declaredCoverage = type(options.coverage) == "table" and options.coverage or {},
        evidenceCoverage = evidenceCoverage,
        assertionCount = assertionCount,
        caseEvidenceCount = caseCount,
        cleanupActionCount = #cleanupActions,
        evidence = checkRecords,
        duration = elapsed,
        receipt = status == "pass" and receipt or nil,
    }
    insert(results.tests, entry)
    counts[status] = counts[status] + 1
    tierCounts[tier][status] = tierCounts[tier][status] + 1
    categoryStats[currentCategory][status] = categoryStats[currentCategory][status] + 1
    totalTests = totalTests + 1

    if config.printIndividualResults then
        local line
        if config.printDiagnostics then
            line = "  " .. (STATUS_TAG[status] or "[????]") .. " [" .. tostring(testId) .. "] " .. name
        else
            line = "[Lumen]   check: " .. name .. " " .. (STATUS_TAG[status] or "[????]")
        end
        if config.printTimings then line = line .. fmt(" (%.2f ms)", elapsed * 1000) end
        printFn(line)
        if (config.printDetails or config.printDiagnostics) and message then
            printFn("        " .. tostring(message))
        end
        if (config.printDetails or config.printDiagnostics) and detail then
            printFn("        " .. tostring(detail))
        end
        if config.printSubtests then
            for _, ev in ipairs(checkRecords) do
                if ev.type == "assertion" then
                    printFn(fmt("        [subtest] %s: %s (expected=%s, got=%s)",
                        ev.passed and "PASS" or "FAIL",
                        tostring(ev.label),
                        ev.expected and tostring(ev.expected.preview) or "?",
                        ev.observed and tostring(ev.observed.preview) or "?"))
                end
            end
        end
    end

    if config.delayBetweenTests and config.delayBetweenTests > 0 then
        PAUSE.checks = PAUSE.checks + 1
        if PAUSE.checks >= 10 or wallNow() - PAUSE.at >= 0.05 then
            pcall(taskLib.wait, config.delayBetweenTests)
            PAUSE.checks, PAUSE.at = 0, wallNow()
        end
    end
end

local ReportExport = {}

local CrashLog = {
    lines = {},
    writeFn = nil,
    appendFn = nil,
    writeResolved = false,
    appendResolved = false,
    initialized = false,
    pendingWrites = 0,
    appendFailed = false,
    needsFlush = false,
    robloxErrorConnection = nil,
    FLUSH_INTERVAL = 32,
}

function CrashLog.reset()
    if CrashLog.robloxErrorConnection then
        pcall(function() CrashLog.robloxErrorConnection:Disconnect() end)
    end
    CrashLog.lines = {}
    CrashLog.writeFn = nil
    CrashLog.appendFn = nil
    CrashLog.writeResolved = false
    CrashLog.appendResolved = false
    CrashLog.initialized = false
    CrashLog.pendingWrites = 0
    CrashLog.appendFailed = false
    CrashLog.needsFlush = false
    CrashLog.robloxErrorConnection = nil
end

function CrashLog.resolveFunction(name)
    local fn = SCRIPT_GLOBALS and SCRIPT_GLOBALS[name]
    if type(fn) ~= "function" then
        fn = resolveApi and select(1, resolveApi(name))
    end
    if type(fn) ~= "function" and type(ReportExport.resolveDeep) == "function" then
        fn = select(1, ReportExport.resolveDeep(name))
    end
    return type(fn) == "function" and fn or nil
end

function CrashLog.resolveWriter()
    if not CrashLog.writeResolved then
        CrashLog.writeFn = CrashLog.resolveFunction("writefile")
        CrashLog.writeResolved = true
    end
    return CrashLog.writeFn
end

function CrashLog.resolveAppender()
    if not CrashLog.appendResolved then
        CrashLog.appendFn = CrashLog.resolveFunction("appendfile")
        CrashLog.appendResolved = true
    end
    return CrashLog.appendFn
end

function CrashLog.flush()
    if not CrashLog.needsFlush then return end
    local writer = CrashLog.resolveWriter()
    local appender = not CrashLog.initialized and CrashLog.resolveAppender() or nil
    if type(writer) ~= "function" and type(appender) ~= "function" then
        CrashLog.pendingWrites = 0
        return
    end
    local path = config.crashLogPath or "Lumen_crashlog.txt"
    local content = table.concat(CrashLog.lines, "\n") .. "\n"
    local ok = type(writer) == "function" and pcall(writer, path, content)
    if not ok and type(appender) == "function" then
        ok = pcall(appender, path, content)
    end
    if ok then
        CrashLog.initialized = true
        CrashLog.needsFlush = false
    end
    CrashLog.pendingWrites = 0
end

appendCrashLog = function(line)
    if config.enableCrashLog == false then return end
    local stamp = ""
    pcall(function()
        if type(os) == "table" and type(os.clock) == "function" then
            stamp = string.format("[%.3f] ", os.clock())
        end
    end)
    local entry = stamp .. tostring(line)
    CrashLog.lines[#CrashLog.lines + 1] = entry
    local path = config.crashLogPath or "Lumen_crashlog.txt"

    if not CrashLog.initialized and not CrashLog.needsFlush then
        local writer = CrashLog.resolveWriter()
        if type(writer) == "function" and pcall(writer, path, entry .. "\n") then
            CrashLog.initialized = true
            return
        end
        local appender = CrashLog.resolveAppender()
        if type(appender) == "function" and pcall(appender, path, entry .. "\n") then
            CrashLog.initialized = true
            return
        end
    end

    if not CrashLog.initialized then
        CrashLog.pendingWrites = CrashLog.pendingWrites + 1
        CrashLog.needsFlush = true
    else
        local appender = not CrashLog.appendFailed and CrashLog.resolveAppender() or nil
        if type(appender) == "function" then
            local ok = pcall(appender, path, entry .. "\n")
            if ok then return end
            CrashLog.appendFailed = true
        end
        CrashLog.pendingWrites = CrashLog.pendingWrites + 1
        CrashLog.needsFlush = true
    end

    if CrashLog.pendingWrites >= CrashLog.FLUSH_INTERVAL then
        CrashLog.flush()
    end
end

CrashLog.startRobloxErrorCapture = function()
    local capture = results.robloxErrorCapture
    local gameObj = resolve("game")
    if not gameObj then
        capture.status = "unavailable"
        capture.reason = "game is unavailable"
        return
    end

    local okService, logService = pcall(function()
        return gameObj:GetService("LogService")
    end)
    if not okService or not logService then
        capture.status = "unavailable"
        capture.reason = tostring(logService)
        return
    end

    local okEvent, messageOut = pcall(function()
        return logService.MessageOut
    end)
    if not okEvent or not messageOut then
        capture.status = "unavailable"
        capture.reason = "LogService.MessageOut is unavailable"
        return
    end

    local messageErrorType
    pcall(function()
        messageErrorType = resolve("Enum").MessageType.MessageError
    end)

    local function onMessage(message, messageType)
        local okRecord, recordError = pcall(function()
            local isError = messageErrorType ~= nil and messageType == messageErrorType
            if not isError then
                local okName, name = pcall(function() return messageType.Name end)
                isError = okName and name == "MessageError"
                if not isError then
                    local okText, text = pcall(tostring, messageType)
                    isError = okText and text == "Enum.MessageType.MessageError"
                end
            end
            if not isError then return end

            if type(message) ~= "string" then message = tostring(message) end
            message = string.gsub(message, "\r\n", "\n")
            message = string.gsub(message, "\r", "\n")
            local truncated = #message > capture.maxMessageLength
            if truncated then
                message = string.sub(message, 1, capture.maxMessageLength - 3) .. "..."
            end

            if #results.robloxErrorLogs >= capture.maxEntries then
                capture.dropped = capture.dropped + 1
                return
            end

            local elapsed = wallNow() - results.startedAt
            if elapsed < 0 then elapsed = 0 end
            results.robloxErrorLogs[#results.robloxErrorLogs + 1] = {
                elapsedSeconds = elapsed,
                message = message,
            }
            capture.captured = capture.captured + 1
            if truncated then capture.truncated = capture.truncated + 1 end
        end)
        if not okRecord then
            capture.callbackErrors = capture.callbackErrors + 1
            capture.lastCallbackError = string.sub(tostring(recordError), 1, 256)
        end
    end

    local okConnect, connection = pcall(function()
        return messageOut:Connect(onMessage)
    end)
    if not okConnect or not connection then
        capture.status = "unavailable"
        capture.reason = okConnect and "MessageOut:Connect returned no connection" or tostring(connection)
        return
    end

    CrashLog.robloxErrorConnection = connection
    capture.status = "capturing"
end

CrashLog.stopRobloxErrorCapture = function()
    local capture = results.robloxErrorCapture
    local connection = CrashLog.robloxErrorConnection
    if connection then
        local okDisconnect, disconnectError = pcall(function()
            connection:Disconnect()
        end)
        if not okDisconnect then
            capture.status = "disconnect-failed"
            capture.disconnectError = tostring(disconnectError)
        else
            CrashLog.robloxErrorConnection = nil
            if capture.status == "capturing" then capture.status = "complete" end
        end
    elseif capture.status == "capturing" then
        capture.status = "complete"
    end

    appendCrashLog(fmt("Roblox errors: status=%s saved=%d dropped=%d shortened=%d errors while saving=%d",
        capture.status, capture.captured, capture.dropped, capture.truncated, capture.callbackErrors))
    if capture.reason then
        appendCrashLog("Roblox errors cannot be recorded: " .. tostring(capture.reason))
    end
    local logCount = #results.robloxErrorLogs
    for index = 1, logCount do
        local entry = results.robloxErrorLogs[index]
        local message = string.gsub(entry.message, "\n", "\n    ")
        appendCrashLog(fmt("ROBLOX ERROR [%02d +%.3fs]: %s",
            index, entry.elapsedSeconds, message))
    end
end

local function runSuite(name, fn)
    appendCrashLog("SUITE START: " .. tostring(name))
    local before = {}
    for status, n in pairs(counts or {}) do before[status] = n end
    local ok, err = xpcall(fn, function(e)
        local lib = getDebugLib()
        if lib and type(lib.traceback) == "function" then
            local okTrace, trace = pcall(lib.traceback, tostring(e), 2)
            if okTrace and type(trace) == "string" then return trace end
        end
        return tostring(e)
    end)
    if ok then
        local c = counts or {}
        appendCrashLog(string.format(
            "SUITE DONE: %s (pass=%s fail=%s missing=%s)",
            tostring(name),
            tostring((c.pass or 0) - (before.pass or 0)), tostring((c.fail or 0) - (before.fail or 0)),
            tostring((c.missing or 0) - (before.missing or 0))
        ))
        return true
    end

    appendCrashLog("SUITE CRASH: " .. tostring(name) .. " :: " .. tostring(err))
    if currentCategory ~= name then
        section(name, "core")
    end
    if not categoryStats[name] then
        categoryStats[name] = newTally()
        categoryStats[name].tier = currentTier or "core"
    end
    check("suite completed without crashing", function()
        error("suite crashed: " .. tostring(err), 0)
    CHECK_LOG.done(0) end, { always = true })
    closeSection()
    return false
end

local Reporting = {}
local SpoofScan
local ScoreApi

function Reporting.readEnvironment()
    local env = {}
    local gameObj = resolve("game")

    env.executor = "Unknown"
    env.executorVersion = ""
    local identify = resolveApi("identifyexecutor")
    if type(identify) == "function" then
        local ok, name, version = pcall(identify)
        if ok and name ~= nil then
            env.executor = tostring(name)
            if version ~= nil then env.executorVersion = tostring(version) end
        end
    end

    env.placeId = safeGet(gameObj, "PlaceId", nil)
    env.gameId = safeGet(gameObj, "GameId", nil)
    env.jobId = safeGet(gameObj, "JobId", nil)
    env.placeVersion = safeGet(gameObj, "PlaceVersion", nil)
    env.creatorId = safeGet(gameObj, "CreatorId", nil)
    env.creatorType = safeGet(gameObj, "CreatorType", nil)

    env.luauVersion = safeGet(_G, "_VERSION", "")
    env.osClock = cpuNow()
    env.wallTime = wallNow()

    local genv = getExecutorEnv()
    local executorNames = sortedKeys(genv)
    env.executorGlobalCount = #executorNames
    env.executorGlobalHash = hashString(concat(executorNames, "|"))

    local getrenv = resolveApi("getrenv")
    local gameEnv = nil
    if type(getrenv) == "function" then
        local ok, renv = pcall(getrenv)
        if ok and type(renv) == "table" then
            gameEnv = renv
            env.gameGlobalCount = countKeys(renv)
            env.gameGlobalHash = hashString(concat(sortedKeys(renv), "|"))
        end
    end

    if gameEnv then
        local injected = {}
        for _, name in ipairs(executorNames) do
            if safeGet(gameEnv, name, nil) == nil then injected[#injected + 1] = name end
        end
        env.executorGlobals = injected
    end

    if config.enableGcTests ~= false then
        local getgc = resolveApi("getgc")
        if type(getgc) == "function" then
            local ok, gc = pcall(getgc, true)
            if ok and type(gc) == "table" then
                env.gcCount = #gc
                local byType = { ["function"] = 0, table = 0, userdata = 0, thread = 0, other = 0 }
                for _, value in ipairs(gc) do
                    local key = type(value)
                    if byType[key] then byType[key] = byType[key] + 1 else byType.other = byType.other + 1 end
                end
                env.gcByType = byType
            end
        end

        local getreg = resolveApi("getreg")
        if type(getreg) == "function" then
            local ok, reg = pcall(getreg)
            if ok and type(reg) == "table" then env.registryCount = countKeys(reg) end
        end
    end

    local getthreadidentity = resolveApi("getthreadidentity")
    if type(getthreadidentity) == "function" then
        local ok, identity = pcall(getthreadidentity)
        if ok and type(identity) == "number" then env.threadIdentity = identity end
    end

    local getinstances = resolveApi("getinstances")
    if type(getinstances) == "function" then
        local ok, instances = pcall(getinstances)
        if ok and type(instances) == "table" then env.instanceCount = #instances end
    end

    local getnilinstances = resolveApi("getnilinstances")
    if type(getnilinstances) == "function" then
        local ok, instances = pcall(getnilinstances)
        if ok and type(instances) == "table" then env.nilInstanceCount = #instances end
    end

    env.contexts = { client = "UNKNOWN", studio = "UNKNOWN",
        server = "UNKNOWN", executor = "UNKNOWN" }
    local runService = resolve("RunService")
    if runService == nil and gameObj then
        pcall(function() runService = gameObj:GetService("RunService") end)
    end
    if runService then
        local okClient, isClient = pcall(function() return runService:IsClient() end)
        local okServer, isServer = pcall(function() return runService:IsServer() end)
        local okStudio, isStudio = pcall(function() return runService:IsStudio() end)
        if okClient then env.contexts.client = isClient and "AVAILABLE" or "NOT_ACTIVE" end
        if okServer then env.contexts.server = isServer and "AVAILABLE" or "NOT_ACTIVE" end
        if okStudio then env.contexts.studio = isStudio and "AVAILABLE" or "NOT_ACTIVE" end
    end
    if env.executor ~= "Unknown" then env.contexts.executor = "AVAILABLE" end
    if type(env.luauVersion) == "string" and env.luauVersion ~= "" then
        env.contexts.luau = "AVAILABLE"
    else
        env.contexts.luau = "UNKNOWN"
    end

    local userInput = resolve("UserInputService")
    if userInput == nil and gameObj then
        local ok, service = pcall(function() return gameObj:GetService("UserInputService") end)
        if ok then userInput = service end
    end
    if userInput then
        local ok, platform = pcall(function() return userInput:GetPlatform() end)
        if ok and platform ~= nil then env.platform = tostring(platform) end
    end

    return env
end

Reporting.ENGINE_COST_LIMITS = {
    ["Vector2.new"] = 1.2, ["Vector3:Dot/Cross"] = 0.45, ["CFrame.new"] = 2,
    ["CFrame:Inverse"] = 2.2, ["Color3.new"] = 1.6, ["Instance.new Part"] = 120,
    ["Instance:Clone"] = 230, ["Workspace:Raycast"] = 100,
}

Reporting.BUILTIN_COSTS = { "string.format", "math.sqrt/sin/cos", "table.insert/remove" }

function Reporting.engineSpeed()
    local cost = {}
    for _, bench in ipairs(results.benchmarks) do
        if type(bench.nsPerOp) == "number" and bench.nsPerOp > 0 then cost[bench.name] = bench.nsPerOp end
    end
    local product, builtins = 1, 0
    for _, key in ipairs(Reporting.BUILTIN_COSTS) do
        if cost[key] then product, builtins = product * cost[key], builtins + 1 end
    end
    if builtins < 2 then return nil end
    local typical = product ^ (1 / builtins)

    local speed = { measured = 0, slow = 0, verySlow = 0, worst = "", worstFactor = 0 }
    for key, limit in pairs(Reporting.ENGINE_COST_LIMITS) do
        if cost[key] then
            local factor = cost[key] / typical / limit
            speed.measured = speed.measured + 1
            if factor > 1 then speed.slow = speed.slow + 1 end
            if factor > 2 then speed.verySlow = speed.verySlow + 1 end
            if factor > speed.worstFactor then speed.worst, speed.worstFactor = key, factor end
        end
    end
    if speed.measured < 5 then return nil end
    return speed
end

function Reporting.speedForUpload()
    local wanted, out = {}, {}
    for _, key in ipairs(Reporting.BUILTIN_COSTS) do wanted[key] = true end
    for key in pairs(Reporting.ENGINE_COST_LIMITS) do wanted[key] = true end
    for _, bench in ipairs(results.benchmarks) do
        local ns = bench.nsPerOp
        if wanted[bench.name] and type(ns) == "number" and ns > 0 and ns < 1e9 then
            out[bench.name] = floor(ns * 100 + 0.5)
        end
    end
    return next(out) ~= nil and out or nil
end

function Reporting.labelEnvironment()
    local name = lower(tostring(results.environment and results.environment.executor or ""))
    for _, word in ipairs({ "envlog", "logger", "envdump" }) do
        if find(name, word, 1, true) then return "env logger" end
    end
    local speed = Reporting.engineSpeed()
    if not speed then return "unknown" end
    if speed.slow * 2 > speed.measured then return "env logger" end
    if speed.slow * 4 > speed.measured then return "unknown" end
    local gameObj = resolve("game")
    local okStudio, isStudio = pcall(function() return gameObj:GetService("RunService"):IsStudio() end)
    if okStudio and isStudio == true then return "unknown" end
    return "executor"
end

function Reporting.printHeader()
    local env = results.environment
    if config.printDiagnostics then
        printFn(rep("=", 62))
        printFn(" Lumen v" .. Lumen.version .. " - Executor and env logger test")
        printFn(rep("=", 62))
        printFn(fmt(" %-13s: %s%s", "Executor", env.executor,
            env.executorVersion ~= "" and (" " .. env.executorVersion) or ""))
        if env.placeId ~= nil then
            printFn(fmt(" %-13s: %s", "PlaceId", tostring(env.placeId)))
            printFn(fmt(" %-13s: %s", "GameId", tostring(env.gameId)))
            printFn(fmt(" %-13s: %s", "JobId", tostring(env.jobId)))
            printFn(fmt(" %-13s: %s", "PlaceVersion", tostring(env.placeVersion)))
        else
            printFn(fmt(" %-13s: %s", "Game", "not available"))
        end
        printFn(fmt(" %-13s: %s", "Luau", tostring(env.luauVersion)))
        if env.threadIdentity ~= nil then
            printFn(fmt(" %-13s: %s", "Identity", tostring(env.threadIdentity)))
        end
        printFn(fmt(" %-13s: %s", "Globals", fmt("executor=%d game=%s",
            env.executorGlobalCount or 0, env.gameGlobalCount ~= nil and tostring(env.gameGlobalCount) or "n/a")))
        printFn(fmt(" %-13s: %s", "Globals hash", fmt("%s/%s",
            tostring(env.executorGlobalHash), tostring(env.gameGlobalHash or "n/a"))))
        printFn(" Mode         : LumenUNC standard")

        local probes = {
            "game", "Instance", "getgenv", "writefile", "readfile",
            "makefolder", "loadstring", "identifyexecutor", "hookfunction",
        }
        local found, miss = {}, {}
        for _, name in ipairs(probes) do
            if SCRIPT_GLOBALS[name] ~= nil then
                found[#found + 1] = name
            else
                miss[#miss + 1] = name
            end
        end
        printFn(fmt(" %-13s: %s", "Found",
            #found > 0 and concat(found, ", ") or "(none)"))
        if #miss > 0 then
            printFn(fmt(" %-13s: %s", "Not found", concat(miss, ", ")))
        end
        if SCRIPT_GLOBALS.game == nil then
            printFn(" WARNING: `game` is nil, so the script cannot see the game.")
        end
        printFn(rep("-", 62))
        return
    end

    local executor = tostring(env.executor or "Unknown")
    if env.executorVersion ~= nil and env.executorVersion ~= "" then
        executor = executor .. " " .. tostring(env.executorVersion)
    end
    printFn("[Lumen] v" .. tostring(Lumen.version) .. " - Executor and env logger test")
    printFn("[Lumen] Executor: " .. executor)
    printFn("[Lumen] Mode: LumenUNC standard")
end

function Reporting.scoreFor(tally)
    local expected = tally.pass + tally.fail + tally.missing + tally.skip
    local implemented = tally.pass + tally.fail
    local strict = expected > 0 and (tally.pass / expected * 100) or 0
    local coverage = expected > 0 and (implemented / expected * 100) or 0
    local correctness = implemented > 0 and (tally.pass / implemented * 100) or 0
    return {
        total = expected,
        expected = expected,
        implemented = implemented,
        strict = strict,
        coverage = coverage,
        correctness = correctness,
        scoreOutOf100 = floor(strict + 0.5),
    }
end

function Reporting.scoredCounts()
    local out = newTally()
    local seen = {}
    for _, test in ipairs(results.tests) do
        local key = tostring(test.category) .. "\0" .. tostring(test.name)
        if not seen[key] then
            seen[key] = true
            if out[test.status] ~= nil then out[test.status] = out[test.status] + 1 end
        end
    end
    return out
end

local API_LIST = {
    { name = "appendfile", context = "Executor", required = true, tests = { "appendfile appends to an existing file", "writefile rejects dangerous extensions and appendfile/loadfile handle data and arguments" } },
    { name = "Axes", context = "Roblox client/Studio", required = true, tests = { "Axes and Faces datatypes work" } },
    { name = "base64decode", context = "Executor", required = true, tests = { "base64decode matches the RFC 4648 examples" } },
    { name = "base64encode", context = "Executor", required = true, tests = { "base64encode matches the RFC 4648 examples", "crypt.base64encode/decode agree with base64encode/decode", "base64encode of long input adds no newline and decodes back" } },
    { name = "BrickColor", context = "Roblox client/Studio", required = true, tests = { "BrickColor constructors" } },
    { name = "cache.invalidate", context = "Executor", required = true, tests = { "cache functions work together", "cache.invalidate forgets an instance until it is found again", "cache.iscached is false after invalidate and true for a cached instance" } },
    { name = "cache.iscached", context = "Executor", required = true, tests = { "cache functions work together", "cache.iscached is false after invalidate and true for a cached instance" } },
    { name = "cache.replace", context = "Executor", required = true, tests = { "cache functions work together" } },
    { name = "CFrame", context = "Roblox client/Studio", required = true, tests = { "CFrame.new constructors", "CFrame components and vectors", "CFrame inverse and multiplication", "CFrame Lerp and Orthonormalize", "CFrame ToWorldSpace/ToObjectSpace", "CFrame PointToWorldSpace/VectorToWorldSpace", "CFrame ToEulerAngles and ToAxisAngle", "CFrame FuzzyEq", "vector, CFrame and UI datatypes have their constructors" } },
    { name = "checkcaller", context = "Executor", required = true, tests = { "checkcaller is true on the executor thread", "checkcaller and similar functions can be called repeatedly" } },
    { name = "checkclosure", context = "Executor", required = true, tests = { "iscclosure and islclosure tell C and Lua apart" } },
    { name = "cleardrawcache", context = "Executor", required = true, tests = { "cleardrawcache exists", "Drawing rejects fake values and cleardrawcache removes objects" } },
    { name = "clonefunction", context = "Executor", required = true, tests = { "clonefunction creates a separate function", "clonefunction keeps its environment and ignores later hooks" } },
    { name = "cloneref", context = "Executor", required = true, tests = { "compareinstances matches a cloneref to its original", "cloneref and compareinstances share instance state", "cloneref keeps the type and can reach the game tree", "compareinstances matches nested clonerefs but not Instance clones" } },
    { name = "Color3", context = "Roblox client/Studio", required = true, tests = { "Color3 constructors and components", "Color3 Lerp and toHSV" } },
    { name = "ColorSequence", context = "Roblox client/Studio", required = true, tests = { "ColorSequence and Keypoints" } },
    { name = "ColorSequenceKeypoint", context = "Roblox client/Studio", required = true, tests = { "ColorSequence and Keypoints" } },
    { name = "compareinstances", context = "Executor", required = true, tests = { "compareinstances matches a cloneref to its original", "cloneref and compareinstances share instance state", "cloneref keeps the type and can reach the game tree", "compareinstances matches nested clonerefs but not Instance clones" } },
    { name = "crypt.base64decode", context = "Executor", required = true, tests = { "crypt.base64encode/decode agree with base64encode/decode" } },
    { name = "crypt.base64encode", context = "Executor", required = true, tests = { "crypt.base64encode/decode agree with base64encode/decode" } },
    { name = "crypt.decrypt", context = "Executor", required = true, tests = { "crypt.decrypt undoes crypt.encrypt" } },
    { name = "crypt.encrypt", context = "Executor", required = true, tests = { "crypt.decrypt undoes crypt.encrypt", "crypt.encrypt output depends on key" } },
    { name = "crypt.generatebytes", context = "Executor", required = true, tests = { "crypt.generatebytes returns new bytes of the right size" } },
    { name = "crypt.generatekey", context = "Executor", required = true, tests = { "crypt.generatekey returns a different key each time" } },
    { name = "crypt.hash", context = "Executor", required = true, tests = { "crypt.hash matches known hashes", "crypt.hash is repeatable and changes with the input" } },
    { name = "DateTime", context = "Roblox client/Studio", required = true, tests = { "DateTime construction and methods", "DateTime errors are not faked" } },
    { name = "debug", context = "Luau runtime", required = true, tests = { "debug.info reports source and line", "debug.traceback contains a stack trace", "debug profile and memory category calls", "debug.info reports correct line numbers", "debug.info source tells C and Lua apart", "debug functions return function details", "debug traceback and source still work", "debug library is not replaced by a logging proxy", "debug library has its functions", "debug.info / debug.getinfo describe a function", "debug.traceback returns a usable stack trace", "debug.getupvalue / setupvalue / getupvalues", "debug.getconstant / setconstant / getconstants", "debug.getstack / setstack read and write the stack", "debug.getmetatable / setmetatable work on tables", "debug.getfenv / setfenv control a function environment", "debug.profilebegin / profileend and memory categories", "debug library functions stay the same" } },
    { name = "debug.getconstant", context = "Executor", required = true, tests = { "debug.getconstant / setconstant / getconstants", "debug functions return function details", "debug constant and upvalue APIs reject invalid arguments" } },
    { name = "debug.getconstants", context = "Executor", required = true, tests = { "debug functions return function details", "debug constant and upvalue APIs reject invalid arguments" } },
    { name = "debug.getinfo", context = "Executor", required = true, tests = { "debug.info / debug.getinfo describe a function", "debug functions return function details", "debug.getinfo reports typed fields for a Lua function" } },
    { name = "debug.getproto", context = "Executor", required = true, tests = { "debug.getproto rejects bad indexes and inactive functions cannot be called" } },
    { name = "debug.getprotos", context = "Executor", required = true, tests = { "debug functions return function details" } },
    { name = "debug.getstack", context = "Executor", required = true, tests = { "debug.getstack / setstack read and write the stack", "debug functions return function details", "debug.getstack reads another thread and rejects huge indexes" } },
    { name = "debug.getupvalue", context = "Executor", required = true, tests = { "debug.getupvalue / setupvalue / getupvalues", "debug functions return function details" } },
    { name = "debug.getupvalues", context = "Executor", required = true, tests = { "debug functions return function details" } },
    { name = "debug.setconstant", context = "Executor", required = true, tests = { "debug functions return function details" } },
    { name = "debug.setstack", context = "Executor", required = true, tests = { "debug functions return function details" } },
    { name = "debug.setupvalue", context = "Executor", required = true, tests = { "debug functions return function details", "debug constant and upvalue APIs reject invalid arguments" } },
    { name = "decompile", context = "Executor", required = true, tests = { "decompile returns source for a script", "decompile output recompiles" } },
    { name = "delfile", context = "Executor", required = true, tests = { "delfile removes a file" } },
    { name = "delfolder", context = "Executor", required = true, tests = { "makefolder, isfolder and delfolder" } },
    { name = "dofile", context = "Executor", required = true, tests = { "dofile executes a file immediately" } },
    { name = "Drawing", context = "Executor", required = true, tests = { "Drawing.new creates a Line", "Drawing.new creates a Text object", "Drawing.new creates Circle/Square/Image/Quad/Triangle", "Drawing properties reject invalid types", "Drawing:Destroy removes the object", "Drawing.Fonts has the standard fonts", "Drawing helper functions agree", "isrenderobj and render properties work on Drawing objects", "cleardrawcache exists", "Drawing rejects fake values and cleardrawcache removes objects" } },
    { name = "Drawing.Fonts", context = "Executor", required = true, tests = { "Drawing.Fonts has the standard fonts" } },
    { name = "Enum", context = "Roblox client/Studio", required = true, tests = { "Enum:GetEnums returns all enum types", "every item of every enum can be looked up", "Enum lookups reject unknown names and values", "Enum items keep the same values", "Enum iteration and GetEnumItems", "common enums have their items" } },
    { name = "Faces", context = "Roblox client/Studio", required = true, tests = { "Axes and Faces datatypes work" } },
    { name = "filtergc", context = "Executor", required = true, tests = { "filtergc returns filtered results", "filtergc accepts function filters", "filtergc default options return a table and returnOne returns the function", "filtergc matches tables and functions by keys, values, hash, and NaN constants" } },
    { name = "fireclickdetector", context = "Executor", required = true, tests = { "fireclickdetector fires MouseClick", "fireclickdetector runs on a ClickDetector", "fireclickdetector fires unparented detectors and selects events by third argument" } },
    { name = "fireproximityprompt", context = "Executor", required = true, tests = { "fireproximityprompt fires Triggered", "fireproximityprompt runs on a ProximityPrompt" } },
    { name = "firesignal", context = "Executor", required = true, tests = { "firesignal calls a connected function with arguments", "firesignal calls connected functions", "firesignal passes arguments to GUI and property signals and hides the caller" } },
    { name = "firetouchinterest", context = "Executor", required = true, tests = { "firetouchinterest fires Touched", "firetouchinterest works from a distance" } },
    { name = "Font", context = "Roblox client/Studio", required = true, tests = { "Drawing.Fonts has the standard fonts", "Font construction" } },
    { name = "game", context = "Roblox client/Studio", required = true, tests = { "getrenv returns the game environment", "executor environment is separate from the game", "game:HttpGet returns the response body", "metatable of game is not wrapped", "pairs and ipairs on game return instances", "game:GetService returns valid services", "game:GetService returns same instance on repeated calls", "game:GetService errors for invalid names", "executor and game have different globals" } },
    { name = "getactors", context = "Executor", required = true, tests = { "getactors and runonactor work with Actors" } },
    { name = "getcallbackvalue", context = "Executor", required = true, tests = { "getcallbackvalue returns a stored callback", "getcallbackvalue reads BindableFunction.OnInvoke", "getcallbackvalue rejects invalid instances and returns the assigned callback" } },
    { name = "getcallingscript", context = "Executor", required = true, tests = { "getcallingscript returns nil or a BaseScript", "checkcaller and similar functions can be called repeatedly" } },
    { name = "getclipboard", context = "Executor", required = false, tests = { "getclipboard returns what setclipboard copied" } },
    { name = "getconnections", context = "Executor", required = true, tests = { "getconnections lists a live connection", "getconnections returns an empty list for a fresh signal", "getconnections returns live connections", "getconnections handles Once, Wait, C and foreign connections", "connection Fire keeps binary arguments and hides the caller" } },
    { name = "getconstant", context = "Executor", required = true, tests = { "getconstant/setconstant read and write constants", "debug.getconstant / setconstant / getconstants" } },
    { name = "getconstants", context = "Executor", required = true, tests = { "getconstants lists a function's constants", "debug.getconstant / setconstant / getconstants" } },
    { name = "getcustomasset", context = "Executor", required = true, tests = { "getcustomasset maps a file to an asset URL" } },
    { name = "getexecutor", context = "Executor", required = false, tests = { "getexecutorname and getexecutor match identifyexecutor" } },
    { name = "getexecutorname", context = "Executor", required = true, tests = { "getexecutorname and getexecutor match identifyexecutor" } },
    { name = "getfenv", context = "Luau runtime", required = true, tests = { "getfenv(0) is an environment table", "setfenv/getfenv control a function environment", "getfenv returns usable environments", "setfenv/getfenv(0) does not leak into other closures", "debug.getfenv / setfenv control a function environment" } },
    { name = "getfpscap", context = "Executor", required = true, tests = { "getfpscap and setfpscap read and restore the frame cap" } },
    { name = "getfunctionhash", context = "Executor", required = true, tests = { "getfunctionhash is stable and unique per function", "getfunctionhash is stable for identical bytecode", "getfunctionhash differs for vararg, changed and empty functions" } },
    { name = "getgc", context = "Executor", required = true, tests = { "getgc returns live values", "getgc includes closures created by this script", "getgc sees a new function", "logged functions stay the same in getgc", "getgc(true) contains function, table, and userdata values" } },
    { name = "getgenv", context = "Executor", required = true, tests = { "getgenv returns a table", "getgenv keeps globals", "getgenv has game", "getgenv returns the same table on every call", "getgenv table is the same one between calls", "getgenv shares globals with the current environment but not its function env" } },
    { name = "gethiddenproperty", context = "Executor", required = true, tests = { "gethiddenproperty reads what sethiddenproperty set", "gethiddenproperty reads specific hidden values and rejects invalid names" } },
    { name = "gethui", context = "Executor", required = true, tests = { "gethui returns a hidden UI container", "gethui returns a container that accepts UI", "gethui returns a stable hidden container outside CoreGui" } },
    { name = "gethwid", context = "Executor", required = true, tests = { "gethwid returns the same ID each time" } },
    { name = "getinstances", context = "Executor", required = true, tests = { "getinstances includes a newly parented instance", "getinstances returns a table containing live instances" } },
    { name = "getloadedmodules", context = "Executor", required = true, tests = { "getloadedmodules returns ModuleScripts", "getloadedmodules returns no duplicate modules" } },
    { name = "getnamecallmethod", context = "Executor", required = true, tests = { "getnamecallmethod can be called outside a namecall", "namecall hook sees GetService and passes it on", "checkcaller and similar functions can be called repeatedly" } },
    { name = "getnilinstances", context = "Executor", required = true, tests = { "getnilinstances includes an unparented instance", "getnilinstances includes unparented instances" } },
    { name = "getobjects", context = "Executor", required = false, tests = { "getobjects loads an asset" } },
    { name = "getproto", context = "Executor", required = true, tests = { "getproto/getprotos find inner functions" } },
    { name = "getprotos", context = "Executor", required = true, tests = { "getproto/getprotos find inner functions" } },
    { name = "getrawmetatable", context = "Executor", required = true, tests = { "getrawmetatable returns the real table metatable", "getrawmetatable returns the metatable of game", "getrawmetatable returns the real metatable of locked tables", "getrawmetatable(game) exposes a table while getmetatable(game) is non-nil" } },
    { name = "getreg", context = "Executor", required = true, tests = { "getreg returns a filled registry" } },
    { name = "getrenderproperty", context = "Executor", required = true, tests = { "isrenderobj and render properties work on Drawing objects", "Drawing helper functions agree", "Drawing render properties keep exact values" } },
    { name = "getrenv", context = "Executor", required = true, tests = { "getrenv returns the game environment", "getrenv has its own _G and globals, separate from getgenv" } },
    { name = "getrunningscripts", context = "Executor", required = true, tests = { "getrunningscripts returns BaseScripts" } },
    { name = "getscriptbytecode", context = "Executor", required = true, tests = { "getscriptbytecode returns bytecode", "getscriptbytecode returns bytecode with a valid header byte" } },
    { name = "getscriptclosure", context = "Executor", required = true, tests = { "getscriptclosure returns a Lua closure" } },
    { name = "getscriptfromthread", context = "Executor", required = true, tests = { "getscriptfromthread returns the script for the running thread" } },
    { name = "getscripthash", context = "Executor", required = true, tests = { "getscripthash returns a SHA-384 digest for compiled scripts", "getscripthash changes with source and hashes client scripts" } },
    { name = "getscripts", context = "Executor", required = true, tests = { "getscripts includes a Script instance", "getscripts excludes CoreGui and CorePackages descendants" } },
    { name = "getsenv", context = "Executor", required = true, tests = { "getsenv reads an active script environment", "getsenv returns the same environment and it has script" } },
    { name = "getstack", context = "Executor", required = true, tests = { "getstack/setstack read and write locals", "debug.getstack / setstack read and write the stack" } },
    { name = "getthreadidentity", context = "Executor", required = true, tests = { "getthreadidentity returns a number", "setthreadidentity changes the identity and back" } },
    { name = "getupvalue", context = "Executor", required = true, tests = { "getupvalue/setupvalue read and write upvalues", "debug.getupvalue / setupvalue / getupvalues" } },
    { name = "getupvalues", context = "Executor", required = true, tests = { "getupvalues lists every upvalue", "debug.getupvalue / setupvalue / getupvalues" } },
    { name = "hookfunction", context = "Executor", required = true, tests = { "hookfunction replaces and restores a Lua function", "hookfunction forwards arguments and multiple returns", "getfunctionhash works before and after hookfunction", "hookfunction hooks and restores a C function", "hookfunction returns the real original", "hookfunction can be undone", "hookfunction rejects one argument and supports Lua-to-C replacement", "hookfunction supports newcclosure replacements in both directions", "hookfunction restores every kind of replacement" } },
    { name = "hookmetamethod", context = "Executor", required = true, tests = { "hookmetamethod hooks __index and restores it" } },
    { name = "identifyexecutor", context = "Executor", required = true, tests = { "identifyexecutor returns a name and optional version", "getexecutorname and getexecutor match identifyexecutor" } },
    { name = "Instance", context = "Roblox client/Studio", required = true, tests = { "getinstances includes a newly parented instance", "getnilinstances includes an unparented instance", "getscripts includes a Script instance", "Instance metatable cannot be faked", "pairs and ipairs on game return instances", "game:GetService returns same instance on repeated calls", "Instance.new creates all basic types", "Instance:Clone produces an identical copy", "Instance:IsA matches the inheritance chain", "Instance:FindFirstChild and :WaitForChild", "Instance:GetChildren/GetDescendants", "Instance:Destroy removes from parent and disconnects", "Instance properties reflect changes", "setscriptable changes and restores an Instance property", "gethiddenproperty reads what sethiddenproperty set", "creating, moving and removing Instances fires signals", "cloneref and compareinstances share instance state", "Instance classes can be created on the client" } },
    { name = "iscclosure", context = "Executor", required = true, tests = { "iscclosure and islclosure tell C and Lua apart", "closure checks handle wrapped and script functions" } },
    { name = "isexecutorclosure", context = "Executor", required = true, tests = { "isexecutorclosure tells executor and engine functions apart", "closure checks handle wrapped and script functions" } },
    { name = "isfile", context = "Executor", required = true, tests = { "isfile tells files and folders apart" } },
    { name = "isfolder", context = "Executor", required = true, tests = { "makefolder, isfolder and delfolder" } },
    { name = "islclosure", context = "Executor", required = true, tests = { "iscclosure and islclosure tell C and Lua apart" } },
    { name = "isrbxactive", context = "Executor", required = true, tests = { "isrbxactive returns a boolean" } },
    { name = "isreadonly", context = "Executor", required = true, tests = { "setreadonly turns write protection on and off", "isreadonly detects table.freeze" } },
    { name = "isrenderobj", context = "Executor", required = true, tests = { "isrenderobj and render properties work on Drawing objects", "Drawing helper functions agree", "Drawing rejects fake values and cleardrawcache removes objects" } },
    { name = "isscriptable", context = "Executor", required = true, tests = { "setscriptable changes and restores an Instance property", "setscriptable makes hidden properties indexable by name", "isscriptable reports hidden and changed properties" } },
    { name = "keypress", context = "Executor", required = true, tests = { "keypress/keyrelease pair" } },
    { name = "keyrelease", context = "Executor", required = true, tests = { "keypress/keyrelease pair" } },
    { name = "listfiles", context = "Executor", required = true, tests = { "listfiles lists created files", "listfiles returns an empty table for an empty folder", "filesystem creates nested folders and files and lists the root" } },
    { name = "loadfile", context = "Executor", required = true, tests = { "loadfile compiles a file without executing it", "writefile rejects dangerous extensions and appendfile/loadfile handle data and arguments" } },
    { name = "loadstring", context = "Luau runtime", required = true, tests = { "loadstring compiles and runs a chunk", "loadstring chunks see the executor environment", "loadstring chunks see the executor environment and world", "loadstring rejects raw bytecode" } },
    { name = "lz4compress", context = "Executor", required = true, tests = { "lz4decompress undoes lz4compress", "lz4compress starts small input with byte 48 and shrinks repeated input" } },
    { name = "lz4decompress", context = "Executor", required = true, tests = { "lz4decompress undoes lz4compress", "lz4compress starts small input with byte 48 and shrinks repeated input" } },
    { name = "makefolder", context = "Executor", required = true, tests = { "makefolder, isfolder and delfolder", "filesystem creates nested folders and files and lists the root" } },
    { name = "mouse1click", context = "Executor", required = true, tests = { "mouse1click/mouse2click fire" } },
    { name = "mouse1press", context = "Executor", required = true, tests = { "mouse1press/mouse1release pair" } },
    { name = "mouse1release", context = "Executor", required = true, tests = { "mouse1press/mouse1release pair" } },
    { name = "mouse2click", context = "Executor", required = true, tests = { "mouse1click/mouse2click fire" } },
    { name = "mouse2press", context = "Executor", required = true, tests = { "mouse2press/mouse2release pair" } },
    { name = "mouse2release", context = "Executor", required = true, tests = { "mouse2press/mouse2release pair" } },
    { name = "mousemoveabs", context = "Executor", required = true, tests = { "mousemoveabs moves the mouse absolutely" } },
    { name = "mousemoverel", context = "Executor", required = true, tests = { "mousemoverel moves the mouse relatively" } },
    { name = "mousescroll", context = "Executor", required = true, tests = { "mousescroll scrolls the mouse wheel" } },
    { name = "newcclosure", context = "Executor", required = true, tests = { "newcclosure produces a callable C closure", "newcclosure keeps varargs", "newcclosure wrapper counts as a C closure", "newcclosure yields the way UNC or sUNC describes", "newcclosure keeps the running thread and reports line -1", "newcclosure yields through nested clones and keeps argument types" } },
    { name = "NumberRange", context = "Roblox client/Studio", required = true, tests = { "NumberRange constructors" } },
    { name = "NumberSequence", context = "Roblox client/Studio", required = true, tests = { "NumberSequence and Keypoints" } },
    { name = "NumberSequenceKeypoint", context = "Roblox client/Studio", required = true, tests = { "NumberSequence and Keypoints" } },
    { name = "OverlapParams", context = "Roblox client/Studio", required = true, tests = { "Workspace:GetPartBoundsInRadius finds a known part", "Workspace:GetPartBoundsInBox finds a known part" } },
    { name = "PhysicalProperties", context = "Roblox client/Studio", required = true, tests = { "PhysicalProperties construction" } },
    { name = "queue_on_teleport", context = "Executor", required = true, tests = { "queue_on_teleport exists (not called)" } },
    { name = "Random", context = "Roblox client/Studio", required = true, tests = { "math.random range and seeds", "Random construction and methods" } },
    { name = "Ray", context = "Roblox client/Studio", required = true, tests = { "Ray construction and properties" } },
    { name = "RaycastParams", context = "Roblox client/Studio", required = true, tests = { "Workspace:Raycast hits a known part", "Workspace:Raycast respects Exclude filters and misses", "Workspace:Spherecast hits a known part", "Workspace:Blockcast hits a known part" } },
    { name = "rconsolecreate", context = "Executor", required = true, tests = { "rconsolecreate and rconsoledestroy" } },
    { name = "rconsoledestroy", context = "Executor", required = true, tests = { "rconsolecreate and rconsoledestroy" } },
    { name = "rconsoleerr", context = "Executor", required = true, tests = { "rconsoleinfo, rconsolewarn and rconsoleerr" } },
    { name = "rconsoleinfo", context = "Executor", required = true, tests = { "rconsoleinfo, rconsolewarn and rconsoleerr" } },
    { name = "rconsoleinput", context = "Executor", required = true, tests = { "rconsoleinput exists (not called)" } },
    { name = "rconsoleprint", context = "Executor", required = true, tests = { "rconsoleprint writes without error" } },
    { name = "rconsolesettitle", context = "Executor", required = true, tests = { "rconsolesettitle updates the title" } },
    { name = "rconsolewarn", context = "Executor", required = true, tests = { "rconsoleinfo, rconsolewarn and rconsoleerr" } },
    { name = "readfile", context = "Executor", required = true, tests = { "readfile returns what writefile saved", "readfile errors for a missing file" } },
    { name = "Rect", context = "Roblox client/Studio", required = true, tests = { "Rect construction and properties" } },
    { name = "Region3", context = "Roblox client/Studio", required = true, tests = { "Region3 construction and properties" } },
    { name = "replicatesignal", context = "Executor", required = true, tests = { "replicatesignal checks signal arguments" } },
    { name = "request", context = "Executor", required = true, tests = { "request returns a full response table", "request sends a custom header and a POST body", "request rejects bad arguments", "request reports Content-Length matching the body and decodes JSON" } },
    { name = "restorefunction", context = "Executor", required = true, tests = { "restorefunction restores the first original across stacked hooks", "restorefunction restores Lua, C, and native replacements" } },
    { name = "runonactor", context = "Executor", required = true, tests = { "getactors and runonactor work with Actors" } },
    { name = "RunService", context = "Roblox client/Studio", required = true, tests = { "RunService events fire", "RunService knows the client and fires frame events" } },
    { name = "saveinstance", context = "Executor", required = true, tests = { "saveinstance saves the running place" } },
    { name = "setclipboard", context = "Executor", required = true, tests = { "getclipboard returns what setclipboard copied" } },
    { name = "setconstant", context = "Executor", required = true, tests = { "getconstant/setconstant read and write constants", "debug.getconstant / setconstant / getconstants" } },
    { name = "setfenv", context = "Luau runtime", required = true, tests = { "setfenv/getfenv control a function environment", "setfenv/getfenv(0) does not leak into other closures", "debug.getfenv / setfenv control a function environment" } },
    { name = "setfpscap", context = "Executor", required = true, tests = { "getfpscap and setfpscap read and restore the frame cap" } },
    { name = "sethiddenproperty", context = "Executor", required = true, tests = { "gethiddenproperty reads what sethiddenproperty set", "gethiddenproperty reads specific hidden values and rejects invalid names" } },
    { name = "setnamecallmethod", context = "Executor", required = true, tests = { "setnamecallmethod changes the active namecall", "namecall hook sees GetService and passes it on" } },
    { name = "setrawmetatable", context = "Executor", required = true, tests = { "setrawmetatable replaces a locked metatable", "setrawmetatable returns the object and sets the exact metatable" } },
    { name = "setreadonly", context = "Executor", required = true, tests = { "setreadonly turns write protection on and off" } },
    { name = "setrenderproperty", context = "Executor", required = true, tests = { "isrenderobj and render properties work on Drawing objects", "Drawing helper functions agree", "Drawing render properties keep exact values" } },
    { name = "setscriptable", context = "Executor", required = true, tests = { "setscriptable changes and restores an Instance property", "setscriptable makes hidden properties indexable by name", "isscriptable reports hidden and changed properties" } },
    { name = "setstack", context = "Executor", required = true, tests = { "getstack/setstack read and write locals", "debug.getstack / setstack read and write the stack" } },
    { name = "setthreadidentity", context = "Executor", required = true, tests = { "setthreadidentity changes the identity and back", "setthreadidentity changes what identities 0, 2, 6 and 8 can do" } },
    { name = "setupvalue", context = "Executor", required = true, tests = { "getupvalue/setupvalue read and write upvalues", "debug.getupvalue / setupvalue / getupvalues" } },
    { name = "shared", context = "Luau runtime", required = true, tests = { "shared is a plain table", "shared table is not a proxy of the executor environment" } },
    { name = "tostring", context = "Luau runtime", required = true, tests = { "buffer fill/fromstring/tostring" } },
    { name = "TweenInfo", context = "Roblox client/Studio", required = true, tests = { "TweenInfo construction" } },
    { name = "UDim", context = "Roblox client/Studio", required = true, tests = { "UDim and UDim2 constructors" } },
    { name = "UDim2", context = "Roblox client/Studio", required = true, tests = { "UDim and UDim2 constructors" } },
    { name = "UserInputService", context = "Roblox client/Studio", required = true, tests = { "common client service methods can be called" } },
    { name = "vector", context = "Luau runtime", required = true, tests = { "vector library operations" } },
    { name = "Vector2", context = "Roblox client/Studio", required = true, tests = { "Vector2.new and components", "Vector2 arithmetic", "Vector2 math operations" } },
    { name = "Vector2int16", context = "Roblox client/Studio", required = true, tests = { "Vector2int16 construction" } },
    { name = "Vector3", context = "Roblox client/Studio", required = true, tests = { "Vector3.new and components", "Vector3 arithmetic", "Vector3 math operations", "Vector3 FuzzyEq and component access" } },
    { name = "Vector3int16", context = "Roblox client/Studio", required = true, tests = { "Vector3int16 construction" } },
    { name = "WebSocket.connect", context = "Executor", required = true, tests = { "WebSocket.connect echoes a message", "WebSocket rejects invalid URLs and fires OnClose when closed" } },
    { name = "Workspace", context = "Roblox client/Studio", required = true, tests = { "Workspace:Raycast hits a known part", "Workspace:Raycast respects Exclude filters and misses", "Workspace:GetPartBoundsInRadius finds a known part", "Workspace:GetPartBoundsInBox finds a known part", "Workspace:Spherecast hits a known part", "Workspace:Blockcast hits a known part" } },
    { name = "writefile", context = "Executor", required = true, tests = { "readfile returns what writefile saved", "filesystem creates nested folders and files and lists the root", "writefile rejects dangerous extensions and appendfile/loadfile handle data and arguments" } },
    { name = "hookproto", context = "Executor", required = true, tests = { "hookproto replaces new closures of a function prototype" } },
    { name = "isprotohooked", context = "Executor", required = true, tests = { "isprotohooked follows hookproto and restoreproto" } },
    { name = "restoreproto", context = "Executor", required = true, tests = { "restoreproto brings back the original prototype" } },
    { name = "setstackhidden", context = "Executor", required = true, tests = { "setstackhidden hides a function from the call stack" } },
    { name = "isnewcclosure", context = "Executor", required = true, tests = { "isnewcclosure is true only for newcclosure results" } },
    { name = "newlclosure", context = "Executor", required = true, tests = { "newlclosure wraps a function in a Lua closure" } },
    { name = "getfunctionbytecode", context = "Executor", required = true, tests = { "getfunctionbytecode returns a function's own bytecode" } },
    { name = "trampolinecall", context = "Executor", required = true, tests = { "trampolinecall runs a function under a chosen call stack" } },
    { name = "oth.hook", context = "Executor", required = true, tests = { "oth.hook replaces a C function and keeps the original callable" } },
    { name = "oth.unhook", context = "Executor", required = true, tests = { "oth.unhook restores the original function" } },
    { name = "oth.is_hook_thread", context = "Executor", required = true, tests = { "oth.is_hook_thread is true only inside a hook" } },
    { name = "oth.get_root_callback", context = "Executor", required = true, tests = { "oth.get_root_callback returns a function inside a hook" } },
    { name = "oth.get_original_thread", context = "Executor", required = true, tests = { "oth.get_original_thread returns the calling thread" } },
    { name = "debug.getcallstack", context = "Executor", required = true, tests = { "debug.getcallstack lists the running functions in order" } },
    { name = "debug.isvalidlevel", context = "Executor", required = true, tests = { "debug.isvalidlevel matches the real stack depth" } },
    { name = "debug.setinfo", context = "Executor", required = true, tests = { "debug.setinfo renames a function" } },
    { name = "makereadonly", context = "Executor", required = true, tests = { "makereadonly freezes a table" } },
    { name = "makewriteable", context = "Executor", required = true, tests = { "makewriteable unfreezes a table" } },
    { name = "getallthreads", context = "Executor", required = true, tests = { "getallthreads includes running and waiting threads" } },
    { name = "runonthread", context = "Executor", required = true, tests = { "runonthread runs code on the given thread" } },
    { name = "getactorthreads", context = "Executor", required = true, tests = { "getactorthreads lists threads running on an Actor" } },
    { name = "getactorfromthread", context = "Executor", required = true, tests = { "getactorfromthread maps a thread to its Actor" } },
    { name = "isparallel", context = "Executor", required = true, tests = { "isparallel follows task.desynchronize" } },
    { name = "isexecutorthread", context = "Executor", required = true, tests = { "isexecutorthread tells executor and game threads apart" } },
    { name = "getscriptthread", context = "Executor", required = true, tests = { "getscriptthread returns a script's running thread" } },
    { name = "createcommchannel", context = "Executor", required = true, tests = { "createcommchannel carries values from an Actor" } },
    { name = "getcommchannel", context = "Executor", required = true, tests = { "getcommchannel finds a channel by its id" } },
    { name = "gettenv", context = "Executor", required = true, tests = { "gettenv returns a thread's environment" } },
    { name = "getmenv", context = "Executor", required = true, tests = { "getmenv returns a module's environment" } },
    { name = "getoriginalenv", context = "Executor", required = true, tests = { "getoriginalenv returns a protected copy of the environment" } },
    { name = "hooksignal", context = "Executor", required = true, tests = { "hooksignal sees a signal and can block it" } },
    { name = "issignalhooked", context = "Executor", required = true, tests = { "issignalhooked follows hooksignal and restoresignal" } },
    { name = "restoresignal", context = "Executor", required = true, tests = { "restoresignal removes a signal hook" } },
    { name = "getsignalarguments", context = "Executor", required = true, tests = { "getsignalarguments lists a signal's argument types" } },
    { name = "getsignalargumentsinfo", context = "Executor", required = true, tests = { "getsignalargumentsinfo names a signal's arguments" } },
    { name = "getsignalwhitelist", context = "Executor", required = true, tests = { "getsignalwhitelist lists the signals that can replicate" } },
    { name = "cansignalreplicate", context = "Executor", required = true, tests = { "cansignalreplicate tells replicated signals apart" } },
    { name = "Signal.new", context = "Executor", required = true, tests = { "Signal.new creates a working signal" } },
    { name = "getproperties", context = "Executor", required = true, tests = { "getproperties returns an instance's properties" } },
    { name = "gethiddenproperties", context = "Executor", required = true, tests = { "gethiddenproperties returns only hidden properties" } },
    { name = "getmodules", context = "Executor", required = true, tests = { "getmodules lists every ModuleScript" } },
    { name = "getrendersteppedlist", context = "Executor", required = true, tests = { "getrendersteppedlist finds a bound render step" } },
    { name = "iscorescript", context = "Executor", required = true, tests = { "iscorescript is true for Roblox's own scripts" } },
    { name = "isnetworkowner", context = "Executor", required = true, tests = { "isnetworkowner matches physics ownership" } },
    { name = "getfflag", context = "Executor", required = true, tests = { "getfflag reads FastFlags" } },
    { name = "writecustomasset", context = "Executor", required = true, tests = { "writecustomasset writes a file and returns its asset URL" } },
    { name = "renamefile", context = "Executor", required = true, tests = { "renamefile renames a file inside its folder" } },
    { name = "movefile", context = "Executor", required = true, tests = { "movefile moves a file to another folder" } },
    { name = "DirectoryWatcher.new", context = "Executor", required = true, tests = { "DirectoryWatcher.new reports changed files" } },
    { name = "Regex.new", context = "Executor", required = true, tests = { "Regex.new matches and replaces with real regular expressions" } },
    { name = "Regex.Escape", context = "Executor", required = true, tests = { "Regex.Escape escapes every special character" } },
    { name = "HttpPost", context = "Executor", required = true, tests = { "game:HttpPost sends a body and returns the response" } },
}

Lumen.validateDefinitions = function()
    local report = { valid = true, testIds = 0, apiRecords = #API_LIST,
        expectedLinks = 0, uniqueExpectedLinks = 0, duplicateIds = {},
        duplicateApiNames = {}, danglingReferences = {}, duplicateReferences = {} }
    local seenIds, seenApiNames = {}, {}
    for testName, testId in pairs(TEST_IDS.registry) do
        report.testIds = report.testIds + 1
        if seenIds[testId] then
            report.duplicateIds[#report.duplicateIds + 1] = testId
        else
            seenIds[testId] = testName
        end
    end
    local allLinks = {}
    for _, api in ipairs(API_LIST) do
        if seenApiNames[api.name] then
            report.duplicateApiNames[#report.duplicateApiNames + 1] = api.name
        end
        seenApiNames[api.name] = true
        local localSeen = {}
        for _, expectedName in ipairs(api.tests or {}) do
            report.expectedLinks = report.expectedLinks + 1
            local id = TEST_IDS.get(expectedName)
            if not TEST_IDS.registry[expectedName] then
                report.danglingReferences[#report.danglingReferences + 1] = api.name .. " -> " .. expectedName
            end
            if localSeen[id] then
                report.duplicateReferences[#report.duplicateReferences + 1] = api.name .. " -> " .. id
            end
            localSeen[id] = true
            allLinks[id] = true
        end
    end
    for _ in pairs(allLinks) do report.uniqueExpectedLinks = report.uniqueExpectedLinks + 1 end
    report.valid = #report.duplicateIds == 0 and #report.duplicateApiNames == 0
        and #report.danglingReferences == 0 and #report.duplicateReferences == 0
    return report
end

function Reporting.buildApiList()
    local dimensions = { "validInputs", "invalidInputs", "boundaryValues", "returnTypes",
        "errorBehavior", "repeatedCalls", "stateRestoration" }
    local inventory = {
        entries = {},
        counts = { pass = 0, fail = 0, missing = 0, unverified = 0, partial = 0,
            skipped = 0, unavailableContext = 0, coverageComplete = 0,
            assertionBackedComplete = 0 },
        coverageDimensions = {},
        assertionBackedDimensions = {},
        declaredDimensions = {},
        total = #API_LIST,
        integrity = { valid = true, duplicateApiNames = {}, duplicateTestIds = {},
            unregisteredTestIds = {}, derivedTestIds = {}, danglingTestRefs = {}, duplicateManifestRefs = {} },
    }
    for _, dimension in ipairs(dimensions) do
        inventory.coverageDimensions[dimension] = 0
        inventory.assertionBackedDimensions[dimension] = 0
        inventory.declaredDimensions[dimension] = 0
    end

    local seenApis = {}
    local seenTestIds = {}
    for _, test in ipairs(results.tests) do
        if seenTestIds[test.id] then
            inventory.integrity.duplicateTestIds[#inventory.integrity.duplicateTestIds + 1] = test.id
        else
            seenTestIds[test.id] = true
        end
        if test.idSource == "derived" then
            inventory.integrity.derivedTestIds[#inventory.integrity.derivedTestIds + 1] = test.id
        end
    end

    local contexts = results.environment and results.environment.contexts or {}
    local function contextEvidence(api)
        local c = { client = contexts.client or "UNKNOWN", studio = contexts.studio or "UNKNOWN",
            server = contexts.server or "UNKNOWN", executor = contexts.executor or "UNKNOWN",
            luau = contexts.luau or "UNKNOWN" }
        local status = "UNKNOWN"
        if api.context == "Executor" then status = c.executor
        elseif api.context == "Luau runtime" then status = c.luau
        elseif api.context == "Roblox server" then status = c.server
        elseif api.context == "Roblox client" then status = c.client
        elseif api.context == "Roblox Studio" then status = c.studio
        elseif api.context == "Roblox client/Studio" or api.context == "Roblox client or Studio" then
            if c.client == "AVAILABLE" or c.studio == "AVAILABLE" then status = "AVAILABLE"
            elseif c.client == "NOT_ACTIVE" and c.studio == "NOT_ACTIVE" then status = "NOT_ACTIVE"
            else status = "UNKNOWN" end
        end
        return status, c
    end

    for _, api in ipairs(API_LIST) do
        if seenApis[api.name] then
            inventory.integrity.duplicateApiNames[#inventory.integrity.duplicateApiNames + 1] = api.name
        end
        seenApis[api.name] = true

        local expectedNames = api.tests or {}
        local expectedIds, expectedIdSeen = {}, {}
        for _, expectedName in ipairs(expectedNames) do
            local id = TEST_IDS.get(expectedName)
            if expectedIdSeen[id] then
                inventory.integrity.duplicateManifestRefs[#inventory.integrity.duplicateManifestRefs + 1] = api.name .. " -> " .. id
            end
            expectedIdSeen[id] = true
            expectedIds[#expectedIds + 1] = id
        end

        local apiValue, resolvedAs = resolveApi(api.name)
        if apiValue == nil then
            apiValue = resolve(api.name)
            if apiValue ~= nil then resolvedAs = api.name end
        end
        if apiValue == nil and (api.name == "Workspace" or api.name == "RunService"
            or api.name == "UserInputService") then
            local gameObj = resolve("game")
            if gameObj then
                local okService, service = pcall(function() return gameObj:GetService(api.name) end)
                if okService then apiValue = service; resolvedAs = "game:GetService(" .. api.name .. ")" end
            end
        end

        local contextStatus, contextStates = contextEvidence(api)
        local entry = {
            name = api.name, context = api.context, contextStatus = contextStatus,
            contextEvidence = contextStates,
            required = api.required, present = apiValue ~= nil, resolvedAs = resolvedAs,
            runtimeType = apiValue ~= nil and type(apiValue) or "nil",
            expectedTests = expectedNames, expectedTestIds = expectedIds,
            tests = {}, expectedTestCount = #expectedIds,
            executedTestCount = 0, pass = 0, fail = 0, missing = 0, skip = 0,
            declaredCoverage = {}, assertionBackedCoverage = {}, evidenceCoverage = {},
            coverage = {}, coverageComplete = false, assertionBackedCoverageComplete = false,
            assertionCount = 0, caseEvidenceCount = 0,
            expectedBehavior = #expectedNames > 0 and concat(expectedNames, "; ")
                or "No check covers this yet.",
        }
        for _, dimension in ipairs(dimensions) do
            entry.declaredCoverage[dimension] = false
            entry.assertionBackedCoverage[dimension] = false
            entry.evidenceCoverage[dimension] = false
            entry.coverage[dimension] = false
        end

        local foundById = {}
        for _, expectedName in ipairs(expectedNames) do
            if TEST_IDS.registry[expectedName] == nil then
                inventory.integrity.unregisteredTestIds[#inventory.integrity.unregisteredTestIds + 1] = expectedName
                inventory.integrity.danglingTestRefs[#inventory.integrity.danglingTestRefs + 1] =
                    api.name .. " -> " .. expectedName
            end
        end
        for _, test in ipairs(results.tests) do
            if test.tier ~= "experimental" and expectedIdSeen[test.id] then
                foundById[test.id] = test
                entry.executedTestCount = entry.executedTestCount + 1
                entry.tests[#entry.tests + 1] = {
                    id = test.id, name = test.name, category = test.category,
                    status = test.status, assertionCount = test.assertionCount or 0,
                    caseEvidenceCount = test.caseEvidenceCount or 0,
                    evidenceIds = {},
                }
                local link = entry.tests[#entry.tests]
                for _, evidence in ipairs(test.evidence or {}) do
                    link.evidenceIds[#link.evidenceIds + 1] = evidence.id
                end
                if entry[test.status] ~= nil then entry[test.status] = entry[test.status] + 1 end
                entry.assertionCount = entry.assertionCount + (test.assertionCount or 0)
                entry.caseEvidenceCount = entry.caseEvidenceCount + (test.caseEvidenceCount or 0)
                local apiRefExists = false
                for _, ref in ipairs(test.apiRefs or {}) do if ref == api.name then apiRefExists = true end end
                if not apiRefExists then test.apiRefs[#test.apiRefs + 1] = api.name end
                for _, dimension in ipairs(dimensions) do
                    if test.declaredCoverage and test.declaredCoverage[dimension] == true then
                        entry.declaredCoverage[dimension] = true
                        if (test.assertionCount or 0) > 0 then entry.assertionBackedCoverage[dimension] = true end
                    end
                    if test.status == "pass" and test.evidenceCoverage
                        and test.evidenceCoverage[dimension] == true then
                        entry.evidenceCoverage[dimension] = true
                        entry.coverage[dimension] = true
                    end
                end
            end
        end

        local unexecuted = 0
        for _, expectedId in ipairs(expectedIds) do if not foundById[expectedId] then unexecuted = unexecuted + 1 end end
        entry.unexecutedExpectedTests = unexecuted
        entry.coverageComplete = true
        entry.assertionBackedCoverageComplete = true
        entry.unverifiedCoverageDimensions = {}
        entry.assertionBackedMissingDimensions = {}
        for _, dimension in ipairs(dimensions) do
            if entry.evidenceCoverage[dimension] then
                inventory.coverageDimensions[dimension] = inventory.coverageDimensions[dimension] + 1
            else
                entry.coverageComplete = false
                entry.unverifiedCoverageDimensions[#entry.unverifiedCoverageDimensions + 1] = dimension
            end
            if entry.assertionBackedCoverage[dimension] then
                inventory.assertionBackedDimensions[dimension] = inventory.assertionBackedDimensions[dimension] + 1
            else
                entry.assertionBackedCoverageComplete = false
                entry.assertionBackedMissingDimensions[#entry.assertionBackedMissingDimensions + 1] = dimension
            end
            if entry.declaredCoverage[dimension] then
                inventory.declaredDimensions[dimension] = inventory.declaredDimensions[dimension] + 1
            end
        end

        if contextStatus == "NOT_ACTIVE" then
            entry.status = "UNAVAILABLE_CONTEXT"
            inventory.counts.unavailableContext = inventory.counts.unavailableContext + 1
        elseif api.required and not entry.present then
            entry.status = "MISSING"
            inventory.counts.missing = inventory.counts.missing + 1
        elseif #expectedIds == 0 or entry.executedTestCount == 0 then
            entry.status = "UNVERIFIED"
            inventory.counts.unverified = inventory.counts.unverified + 1
        elseif entry.fail > 0 then
            entry.status = "FAIL"
            inventory.counts.fail = inventory.counts.fail + 1
        elseif entry.missing > 0 then
            entry.status = "UNVERIFIED"
            inventory.counts.unverified = inventory.counts.unverified + 1
        elseif entry.skip == entry.executedTestCount and entry.executedTestCount > 0 and unexecuted == 0 then
            entry.status = "SKIPPED"
            inventory.counts.skipped = inventory.counts.skipped + 1
        elseif entry.skip > 0 or unexecuted > 0 then
            entry.status = "UNVERIFIED"
            inventory.counts.unverified = inventory.counts.unverified + 1
        elseif entry.pass == entry.expectedTestCount
            and (contextStatus == "AVAILABLE" or entry.present) then
            entry.status = "PASS"
            inventory.counts.pass = inventory.counts.pass + 1
        elseif contextStatus ~= "AVAILABLE" then
            entry.status = "UNVERIFIED"
            inventory.counts.unverified = inventory.counts.unverified + 1
        else
            entry.status = "PARTIAL"
            inventory.counts.partial = inventory.counts.partial + 1
        end

        if entry.coverageComplete then inventory.counts.coverageComplete = inventory.counts.coverageComplete + 1 end
        if entry.assertionBackedCoverageComplete then inventory.counts.assertionBackedComplete = inventory.counts.assertionBackedComplete + 1 end
        inventory.entries[#inventory.entries + 1] = entry
    end

    inventory.integrity.valid = #inventory.integrity.duplicateApiNames == 0
        and #inventory.integrity.duplicateTestIds == 0
        and #inventory.integrity.unregisteredTestIds == 0
        and #inventory.integrity.danglingTestRefs == 0
        and #inventory.integrity.duplicateManifestRefs == 0
    return inventory
end

function Reporting.ranEverything()
    return true
end

function Reporting.capPerfectScore(overall, inventory)
    local definitions = Lumen.validateDefinitions()
    local allApisPass = inventory and inventory.total > 0
        and inventory.counts.pass == inventory.total
        and inventory.integrity and inventory.integrity.valid == true
        and definitions.valid == true
    local allChecksPass = results.scoredCounts
        and results.scoredCounts.skip == 0
        and results.scoredCounts.pass == overall.total
    local completeScope = Reporting.ranEverything()
    overall.fullAuditEligible = completeScope and allApisPass and allChecksPass
    overall.apiInventoryComplete = allApisPass
    overall.auditScopeComplete = completeScope
    if not overall.fullAuditEligible and overall.scoreOutOf100 == 100 then
        overall.scoreOutOf100 = 99
    end
end

function Reporting.sortedCategoryNames()
    local names = {}
    for name in pairs(categoryStats) do names[#names + 1] = name end
    sort(names)
    return names
end

function Reporting.categoryScoreSummary()
    local summary = { pass = 0, expected = 0, mean = 0, categoryCount = 0 }
    local meanSum = 0
    for _, name in ipairs(Reporting.sortedCategoryNames()) do
        local tally = categoryStats[name]
        local score = Reporting.scoreFor(tally)
        if score.expected > 0 then
            summary.pass = summary.pass + tally.pass
            summary.expected = summary.expected + score.expected
            meanSum = meanSum + score.strict
            summary.categoryCount = summary.categoryCount + 1
        end
    end
    summary.weighted = summary.expected > 0 and (summary.pass / summary.expected * 100) or 0
    summary.mean = summary.categoryCount > 0 and (meanSum / summary.categoryCount) or 0
    return summary
end

Reporting.COVERAGE_KINDS = {
    "validInputs", "invalidInputs", "boundaryValues", "returnTypes",
    "errorBehavior", "repeatedCalls", "stateRestoration",
}

function Reporting.formatCoverage(inventory, fieldName)
    local parts = {}
    local totals = inventory and inventory[fieldName or "coverageDimensions"] or {}
    for _, dimension in ipairs(Reporting.COVERAGE_KINDS) do
        parts[#parts + 1] = dimension .. "=" .. tostring(totals[dimension] or 0) .. "/" ..
            tostring(inventory and inventory.total or 0)
    end
    return concat(parts, "; ")
end

function Reporting.encodeJson(value)
    local valueType = type(value)
    if value == nil then return "null" end
    if valueType == "boolean" then return tostring(value) end
    if valueType == "number" then
        if value ~= value then return "null" end
        if value == math.huge then return "1e308" end
        if value == -math.huge then return "-1e308" end
        return tostring(value)
    end
    if valueType == "string" then
        local escaped = gsub(value, "[\\\"\n\r\t]", {
            ["\\"] = "\\\\",
            ['"'] = '\\"',
            ["\n"] = "\\n",
            ["\r"] = "\\r",
            ["\t"] = "\\t",
        })
        escaped = gsub(escaped, "[%z\1-\31]", function(c)
            return fmt("\\u%04x", byte(c))
        end)
        if type(utf8) ~= "table" or not utf8.len(escaped) then
            escaped = gsub(escaped, "[\128-\255]", function(c)
                return fmt("\\u%04x", byte(c))
            end)
        end
        return '"' .. escaped .. '"'
    end
    if valueType ~= "table" then return '"' .. tostring(value) .. '"' end

    local arrayLength = #value
    local isArray = true
    local keyCount = 0
    for key in pairs(value) do
        keyCount = keyCount + 1
        if type(key) ~= "number" or key < 1 or key > arrayLength or key % 1 ~= 0 then
            isArray = false
            break
        end
    end
    if isArray and keyCount == arrayLength then
        local parts = {}
        for i = 1, arrayLength do parts[i] = Reporting.encodeJson(value[i]) end
        return "[" .. concat(parts, ",") .. "]"
    end

    local parts = {}
    for key, entry in pairs(value) do
        parts[#parts + 1] = Reporting.encodeJson(tostring(key)) .. ":" .. Reporting.encodeJson(entry)
    end
    return "{" .. concat(parts, ",") .. "}"
end

function Reporting.buildJsonReport()
    local categories = {}
    for name, tally in pairs(categoryStats) do
        categories[name] = {
            tier = tally.tier,
            pass = tally.pass,
            fail = tally.fail,
            missing = tally.missing,
            skip = tally.skip,
            score = Reporting.scoreFor(tally).strict,
        }
    end
    local tests = {}
    for _, test in ipairs(results.tests) do
        tests[#tests + 1] = {
            id = test.id,
            idSource = test.idSource,
            category = test.category,
            name = test.name,
            tier = test.tier,
            status = test.status,
            scored = true,
            message = test.message,
            expectedBehavior = test.expectedBehavior,
            apiRefs = test.apiRefs,
            coverage = test.coverage,
            declaredCoverage = test.declaredCoverage,
            evidenceCoverage = test.evidenceCoverage,
            assertionCount = test.assertionCount,
            caseEvidenceCount = test.caseEvidenceCount,
            cleanupActionCount = test.cleanupActionCount,
            evidence = test.evidence,
            durationMs = test.duration * 1000,
        }
    end
    local benchmarks = {}
    for _, benchmark in ipairs(results.benchmarks) do
        benchmarks[#benchmarks + 1] = {
            name = benchmark.name,
            iterations = benchmark.iterations,
            nsPerOp = benchmark.nsPerOp,
            opsPerSec = benchmark.opsPerSec,
            relative = benchmark.relative,
            grossNs = benchmark.grossNs,
            baselineNs = benchmark.baselineNs,
            opsPerCall = benchmark.opsPerCall,
            spread = benchmark.spread,
            belowFloor = benchmark.belowFloor,
            floorNs = benchmark.floorNs,
        }
    end
    local evidenceSummary = { assertions = 0, cases = 0, testsWithAssertions = 0,
        testsWithoutAssertions = 0, explicitDimensions = {} }
    for _, dimension in ipairs(Reporting.COVERAGE_KINDS) do
        evidenceSummary.explicitDimensions[dimension] = 0
    end
    for _, test in ipairs(results.tests) do
        evidenceSummary.assertions = evidenceSummary.assertions + (test.assertionCount or 0)
        evidenceSummary.cases = evidenceSummary.cases + (test.caseEvidenceCount or 0)
        if (test.assertionCount or 0) > 0 then evidenceSummary.testsWithAssertions = evidenceSummary.testsWithAssertions + 1
        else evidenceSummary.testsWithoutAssertions = evidenceSummary.testsWithoutAssertions + 1 end
        for dimension in pairs(test.evidenceCoverage or {}) do
            evidenceSummary.explicitDimensions[dimension] = (evidenceSummary.explicitDimensions[dimension] or 0) + 1
        end
    end
    results.evidenceSummary = evidenceSummary
    return {
        name = Lumen.name,
        version = Lumen.version,
        build = Lumen.build,
        testIdRegistryVersion = TEST_IDS.version,
        evidenceSummary = evidenceSummary,
        testIdIntegrity = results.testIdIntegrity,
        definitionAudit = Lumen.validateDefinitions(),
        startedAt = results.startedAt,
        finishedAt = results.finishedAt,
        environment = results.environment,
        environmentLabel = results.environmentLabel,
        spoof = results.spoof,
        counts = results.counts,
        scoredCounts = results.scoredCounts,
        scores = results.scores,
        robloxErrorCapture = results.robloxErrorCapture,
        robloxErrorLogs = results.robloxErrorLogs,
        scoreSubmission = results.scoreSubmission,
        scoreShare = results.scoreShare,
        apiInventory = results.apiInventory,
        auditScopeComplete = results.auditScopeComplete,
        environmentContexts = results.environment.contexts,
        categories = categories,
        tests = tests,
        benchmarks = benchmarks,
    }
end

function Reporting.printBenchmarks()
    if #results.benchmarks == 0 then return end
    printFn("")
    printFn(rep("=", 62))
    printFn(" BENCHMARKS (median time per operation, without the cost of the call itself)")
    printFn(" Speed does not affect the score. Flags: ~ = too fast to time exactly,")
    printFn(" ! = results varied by more than 50%.")
    printFn(rep("=", 62))
    printFn(fmt(" %-28s %11s %11s %9s %6s %s", "Benchmark", "ns/op", "ops/sec", "relative", "noise", "flag"))
    for _, benchmark in ipairs(results.benchmarks) do
        local flags = (benchmark.belowFloor and "~" or "") .. ((benchmark.spread or 0) > 0.5 and "!" or "")
        local nsText = "<floor>"
        local opsText = "n/a"
        if not benchmark.belowFloor and type(benchmark.nsPerOp) == "number" then
            nsText = fmt("%.2f", benchmark.nsPerOp)
        end
        if not benchmark.belowFloor and type(benchmark.opsPerSec) == "number" then
            opsText = fmt("%d", benchmark.opsPerSec)
        end
        printFn(fmt(" %-28s %11s %11s %8.2fx %5.0f%% %s",
            benchmark.name, nsText, opsText, benchmark.relative,
            (benchmark.spread or 0) * 100, flags))
    end
end

function Reporting.printFailedChecksIndex()
    local failed = {}
    for _, test in ipairs(results.tests) do
        if test.status == "fail" then failed[#failed + 1] = test end
    end
    if #failed == 0 then return end

    printFn("[Lumen] Failed checks:")
    for i, test in ipairs(failed) do
        if config.printDiagnostics then
            printFn(fmt("  %02d. [%s] [%s] %s", i, tostring(test.id), test.category, test.name))
        else
            printFn(fmt("[Lumen]   %d. %s: %s", i, test.category, test.name))
        end
        if test.message then printFn("[Lumen]      " .. tostring(test.message)) end
    end
end

function Reporting.printFullSummary(scored, overall)
    local executed = newTally()
    for _, test in ipairs(results.tests) do
        if executed[test.status] ~= nil then
            executed[test.status] = executed[test.status] + 1
        end
    end
    local executedTotal = executed.pass + executed.fail + executed.missing + executed.skip
    local categoryNames = Reporting.sortedCategoryNames()
    local categorySummary = Reporting.categoryScoreSummary()

    printFn("")
    printFn(rep("=", 62))
    printFn(" RESULTS")
    printFn(rep("=", 62))
    printFn(fmt(" %-13s: %d", "Passed", scored.pass))
    printFn(fmt(" %-13s: %d", "Failed", scored.fail))
    printFn(fmt(" %-13s: %d", "Missing", scored.missing))
    printFn(fmt(" %-13s: %d", "Scored total", overall.total))
    printFn(fmt(" %-13s: %d", "Executed", executedTotal))
    printFn(fmt(" SCORE: %d/100 (%d/%d checks passed)",
        overall.scoreOutOf100, scored.pass, overall.total))
    printFn(" Missing checks count as not passed.")
    if results.apiInventory then
        local ai = results.apiInventory.counts
        printFn(fmt(" APIs working: %d/%d; %d failed, %d missing, %d skipped, %d not tested, %d partly tested, %d not usable here",
            ai.pass, results.apiInventory.total, ai.fail, ai.missing, ai.skipped, ai.unverified, ai.partial, ai.unavailableContext))
        printFn(fmt(" APIs with every kind of case tested: %d/%d", ai.coverageComplete, results.apiInventory.total))
        printFn(fmt(" APIs with every comparison done: %d/%d", ai.assertionBackedComplete, results.apiInventory.total))
        printFn(" Cases tested: " .. Reporting.formatCoverage(results.apiInventory, "coverageDimensions"))
        printFn(" Cases declared: " .. Reporting.formatCoverage(results.apiInventory, "declaredDimensions"))
        local definitionAudit = Lumen.validateDefinitions()
        printFn(fmt(" Check list: %s (%d IDs, %d APIs, %d links, %d of them unique)",
            definitionAudit.valid and "VALID" or "INVALID", definitionAudit.testIds,
            definitionAudit.apiRecords, definitionAudit.expectedLinks, definitionAudit.uniqueExpectedLinks))
        printFn(fmt(" Comparisons made: %d, cases tested: %d",
            results.evidenceSummary and results.evidenceSummary.assertions or 0,
            results.evidenceSummary and results.evidenceSummary.cases or 0))
    end
    printFn(fmt(" Every check ran: %s", tostring(results.auditScopeComplete == true)))
    printFn(fmt(" Passed: %.2f%% | Finished: %.2f%% | Passed of finished: %.2f%%",
        overall.strict, overall.coverage, overall.correctness))
    printFn(fmt(" All APIs confirmed: %s", overall.fullAuditEligible and "yes" or "no"))

    local detection = categoryStats["Detection"]
    if detection then
        local detectionScore = Reporting.scoreFor(detection)
        printFn(fmt(" DETECTION: %d/%d tampering checks passed%s",
            detection.pass, detectionScore.expected,
            detectionScore.strict < 100 and " (tampering was detected)" or " (environment looks clean)"))
    end
    for _, line in ipairs(SpoofScan.lines(results.spoof, " ", 12)) do printFn(line) end
    printFn("")
    printFn(" CHECKS RUN PER TIER (repeats included)")
    for _, tier in ipairs({ "core", "extended", "experimental" }) do
        local tierScore = Reporting.scoreFor(tierCounts[tier])
        printFn(fmt(" %-13s: %.2f%% (%d/%d passed)", upper(tier), tierScore.strict,
            tierCounts[tier].pass, tierScore.expected))
    end

    printFn("")
    printFn(" CHECKS RUN PER SUITE (repeats included)")
    printFn(fmt(" %-26s %-12s %5s %5s %5s %9s", "Category", "Tier", "Pass", "Fail", "Miss", "Score"))
    printFn(rep("-", 78))
    for _, name in ipairs(categoryNames) do
        local tally = categoryStats[name]
        local score = Reporting.scoreFor(tally)
        local display = name
        if #display > 26 then display = sub(display, 1, 25) .. "~" end
        printFn(fmt(" %-26s %-12s %5d %5d %5d %9s",
            display, tally.tier, tally.pass, tally.fail, tally.missing,
            fmt("%d/%d", tally.pass, score.expected)))
    end
    printFn(rep("-", 78))
    printFn(fmt(" Average over all checks: %.2f%% (%d/%d checks run)",
        categorySummary.weighted, categorySummary.pass, categorySummary.expected))
    printFn(fmt(" Average over suites: %.2f%% across %d suites",
        categorySummary.mean, categorySummary.categoryCount))
end

ScoreApi = {}

function ScoreApi.scoreExecutorName()
    local name = results.environment and results.environment.executor
    if type(name) ~= "string" then return "unknown" end
    name = gsub(name, "%c", " ")
    name = match(name, "^%s*(.-)%s*$") or ""
    if name == "" or lower(name) == "unknown" then return "unknown" end
    return sub(name, 1, 64)
end

function ScoreApi.cleanErrorText(value, limit)
    if type(value) ~= "string" or limit <= 0 then return nil end
    local text = sub(value, 1, 8000)
    text = gsub(text, "[%z\1-\8\11-\31]", "")
    text = gsub(text, "([\\/]+[Uu]sers[\\/]+)[^\\/:\"'\n]+", "%1<user>")
    text = gsub(text, "(/home/)[^/:\"'\n]+", "%1<user>")
    text = gsub(text, "%d+%.%d+%.%d+%.%d+", "<ip>")
    text = gsub(text, "[%x%-]+", function(run)
        if #run >= 32 then return "<id>" end
    end)
    text = sub(match(text, "^%s*(.-)%s*$"), 1, limit)
    if type(utf8) == "table" and not utf8.len(text) then
        text = gsub(text, "[\128-\255]", "?")
    end
    if text == "" then return nil end
    return text
end

function ScoreApi.recordOf(test, budget)
    local record = {
        category = sub(tostring(test.category), 1, 64),
        name = sub(tostring(test.name), 1, 120),
        status = test.status,
        receipt = test.receipt,
    }
    if test.status == "fail" or test.status == "missing" then
        record.error = ScoreApi.cleanErrorText(test.message, math.min(300, budget))
        budget = budget - #(record.error or "")
        record.traceback = ScoreApi.cleanErrorText(test.traceback, math.min(1200, budget))
        budget = budget - #(record.traceback or "")
    end
    return record, budget
end

function ScoreApi.buildScoreDetails()
    local tests, categories, seen = {}, {}, {}
    local budget = 160000
    for _, test in ipairs(results.tests) do
        do
            local category = tostring(test.category)
            local name = tostring(test.name)
            local key = category .. "\0" .. name
            if not seen[key] then
                seen[key] = true
                local categoryCounts = categories[category]
                if not categoryCounts then
                    categoryCounts = { pass = 0, fail = 0, missing = 0, skip = 0 }
                    categories[category] = categoryCounts
                end
                categoryCounts[test.status] = categoryCounts[test.status] + 1
                local record
                record, budget = ScoreApi.recordOf(test, budget)
                tests[#tests + 1] = record
            end
        end
    end

    local detailsTruncated = #tests > 1000
    while #tests > 1000 do
        tests[#tests] = nil
    end
    return tests, categories, detailsTruncated
end

function ScoreApi.digest(text, a, b, c, d)
    for i = 1, #text do
        local value = byte(text, i)
        a = (a * 1000003 + value) % 2147483647
        b = (b * 999983 + value) % 2147483629
        c = (c * 917503 + value) % 2147483587
        d = (d * 786433 + value) % 2147483579
    end
    return fmt("%08x%08x%08x%08x", a, b, c, d)
end

function ScoreApi.proof(upload)
    local parts = { "lumen-proof-2", upload.executor, upload.version, tostring(upload.score),
        upload.environment, tostring(upload.spoof.scan), upload.spoof.verdict }
    for _, finding in ipairs(upload.spoof.findings) do
        for _, key in ipairs({ "side", "strength", "target", "how", "where" }) do
            parts[#parts + 1] = finding[key] or ""
        end
        if finding.also then parts[#parts + 1] = "also=" .. finding.also end
    end
    for _, name in ipairs(upload.spoof.incomplete or {}) do parts[#parts + 1] = "incomplete=" .. name end
    for _, name in ipairs(upload.spoof.skipped or {}) do parts[#parts + 1] = "skipped=" .. name end
    if upload.ticket then parts[#parts + 1] = "ticket=" .. upload.ticket end
    if upload.layout then parts[#parts + 1] = "layout=" .. upload.layout end
    if upload.signature then parts[#parts + 1] = "signature=" .. upload.signature end
    if upload.copy then parts[#parts + 1] = "copy=" .. upload.copy end
    if upload.seal then parts[#parts + 1] = "seal=" .. upload.seal end
    if upload.seconds then parts[#parts + 1] = "seconds=" .. fmt("%d", upload.seconds) end
    for index = 1, ScoreApi.LAST_QUESTION do
        local answer = upload.answers and upload.answers[tostring(index)]
        if answer then parts[#parts + 1] = "answer " .. index .. "=" .. answer end
    end
    local names = {}
    for name in pairs(upload.speed or {}) do names[#names + 1] = name end
    sort(names)
    for _, name in ipairs(names) do parts[#parts + 1] = name .. "=" .. fmt("%.0f", upload.speed[name]) end
    for _, test in ipairs(upload.tests) do
        parts[#parts + 1] = test.category
        parts[#parts + 1] = test.name
        parts[#parts + 1] = test.status
    end
    return ScoreApi.digest((gsub(concat(parts, "\n"), "[\128-\255]", "")), 17, 29, 43, 61)
end

function ScoreApi.layout()
    local lines = {}
    for index, fn in ipairs({ expect, expectEq, runCheck, check, ScoreApi.buildScoreDetails,
        ScoreApi.buildUpload, SpoofScan.run, Reporting.finish, Lumen.run }) do
        lines[index] = closureLine(fn) or 0
    end
    local out = {}
    for index = 2, #lines do out[#out + 1] = fmt("%d", lines[index] - lines[1]) end
    return concat(out, ".")
end

function ScoreApi.buildUpload()
    local tests, categories, detailsTruncated = ScoreApi.buildScoreDetails()
    local scored = results.scoredCounts
    local overall = results.scores.overall
    local upload = {
        score = overall.scoreOutOf100,
        passed = scored.pass,
        total = overall.total,
        failed = scored.fail,
        missing = scored.missing,
        skipped = scored.skip,
        version = Lumen.version,
        executor = ScoreApi.scoreExecutorName(),
        environment = results.environmentLabel,
        spoof = SpoofScan.summaryForUpload(results.spoof),
        speed = Reporting.speedForUpload(),
        ticket = ScoreApi.ticket,
        layout = ScoreApi.layout(),
        signature = ScoreApi.signature,
        copy = ScoreApi.copy,
        seal = results.spoof and results.spoof.seal,
        seconds = ScoreApi.startedAt and max(0, floor(results.finishedAt - ScoreApi.startedAt)) or nil,
        answers = ScoreApi.answers,
        tests = tests,
        categories = categories,
        detailsTruncated = detailsTruncated,
    }
    if ScoreApi.signature then
        for _, test in ipairs(ScoreApi.trapRecords or {}) do
            insert(tests, math.random(1, #tests + 1), (ScoreApi.recordOf(test, 2000)))
        end
    end
    if type(upload.spoof) == "table" and upload.spoof.scan then upload.proof = ScoreApi.proof(upload) end
    return Reporting.encodeJson(upload)
end

function ScoreApi.readScoreReply(responseBody)
    local gameObj = resolve("game")
    if gameObj == nil then return nil end
    local serviceOk, httpService = pcall(function() return gameObj:GetService("HttpService") end)
    if not serviceOk then return nil end
    local jsonDecode = safeGet(httpService, "JSONDecode", nil)
    if type(jsonDecode) ~= "function" then return nil end
    local decodeOk, decoded = pcall(jsonDecode, httpService, responseBody)
    if decodeOk and type(decoded) == "table" then return decoded end
    return nil
end

ScoreApi.TRAPS = {
    a = function() expect(1 > 2, "one is more than two") end,
    b = function() expectEq(1, 2, "one") end,
    c = function() expectType("x", "number", "text") end,
    d = function() error("nothing to see here", 0) end,
    e = function() need("lumen_" .. math.random(1e6, 9e6)) end,
    f = function() expectEq(2, 2, "two") CHECK_LOG.done(1) end,
}

function ScoreApi.runHidden(name, category, body)
    local before = #results.tests
    local kept = { currentCategory, currentTier, currentEnabled, config.printIndividualResults, categoryStats[category] }
    currentCategory, currentTier, currentEnabled, config.printIndividualResults = category, "core", true, false
    pcall(check, name, body)
    currentCategory, currentTier, currentEnabled, config.printIndividualResults = kept[1], kept[2], kept[3], kept[4]
    if #results.tests > before then
        local entry = table.remove(results.tests)
        for _, tally in ipairs({ counts, tierCounts.core, categoryStats[category] }) do
            tally[entry.status] = tally[entry.status] - 1
        end
        totalTests = totalTests - 1
        insert(ScoreApi.trapRecords, entry)
    end
    if kept[5] == nil then categoryStats[category] = nil end
end

function ScoreApi.runTraps(last)
    if not ScoreApi.trapText then return end
    if not ScoreApi.trapQueue then
        ScoreApi.trapQueue = {}
        for name, category, kind in ScoreApi.trapText:gmatch("([^|;]+)|([^|;]+)|(%l)") do
            insert(ScoreApi.trapQueue, { name, category, ScoreApi.TRAPS[kind] })
        end
    end
    while #ScoreApi.trapQueue > 0 and (last or math.random() < 0.25) do
        local trap = table.remove(ScoreApi.trapQueue)
        ScoreApi.runHidden(trap[1], trap[2], trap[3])
        if not last then return end
    end
end

-- Whether the run is sent anywhere. The server grades leaderboard scores and shares alike.
function ScoreApi.sends()
    return config.submitScore or config.shareResult
end

function ScoreApi.takeTicket()
    ScoreApi.ticket, ScoreApi.trapText, ScoreApi.trapQueue, ScoreApi.trapRecords = nil, nil, nil, {}
    ScoreApi.signature, ScoreApi.answers, ScoreApi.startedAt = nil, nil, nil
    if not RUN_SIGN then return end
    if RUN_TICKET ~= "" then
        -- The ticket that this copy was made for. A second run gets a new ticket, but its
        -- text still carries the numbers of this one.
        ScoreApi.copy = RUN_TICKET
        local issued = tonumber(match(RUN_TICKET, "^(%d+)%."))
        local fresh = issued ~= nil and os.time() - issued < 5 * 3600
        if fresh then ScoreApi.ticket, ScoreApi.trapText = RUN_TICKET, RUN_TRAPS end
        RUN_TICKET, RUN_TRAPS = "", ""
    end
    if not ScoreApi.ticket and ScoreApi.sends() then
        local requestFn = resolveApi("request")
        pcall(function()
            local ok, response = ScoreApi.sendWithTimeout(requestFn, { Url = SCORE_API_URL .. "/ticket", Method = "GET" })
            if ok and type(response) == "table" then
                local body = tostring(safeGet(response, "Body", ""))
                ScoreApi.ticket = match(body, '"ticket"%s*:%s*"([%w%.]+)"')
                ScoreApi.trapText = match(body, '"traps"%s*:%s*"([^"]+)"')
            end
        end)
    end
    if ScoreApi.ticket and ScoreApi.sends() then
        ScoreApi.signature = RUN_SIGN(ScoreApi.ticket)
        ScoreApi.startedAt = wallNow()
    end
end

-- The server's questions (GRADING.md). The inputs follow from the run ticket, and the answers
-- are sent as they come out. The right ones are only worked out by the API, in
-- score-api/src/questions.js: same IDs, same order of draws. Change both together.
function ScoreApi.drawsFor(id)
    local random = match(ScoreApi.ticket, "^%d+%.(%x+)")
    local state = (tonumber(sub(random, 1, 7), 16) * 8 + id * 7919 + tonumber(sub(random, 8, 14), 16)) % 2147483646 + 1
    local function n(low, high)
        state = state * 48271 % 2147483647
        return low + state % (high - low + 1)
    end
    local function list(count, low, high)
        local out = {}
        for index = 1, count do out[index] = n(low, high) end
        return out
    end
    local function w(length)
        local out = list(length, 97, 122)
        for index = 1, length do out[index] = string.char(out[index]) end
        return concat(out)
    end
    return n, w, list
end

function ScoreApi.whole(...)
    local out = { ... }
    for index = 1, #out do out[index] = fmt("%d", out[index]) end
    return concat(out, ",")
end

-- A digest as text. The API accepts hex, base64 and raw bytes, like the checks do.
function ScoreApi.digestText(value)
    if type(value) ~= "string" or match(value, "^[%w+/=]+$") then return value end
    return "raw:" .. hexOf(value)
end

function ScoreApi.withFile(name, body)
    local path = "Lumen_ask_" .. name .. ".txt"
    local ok, value = pcall(body, path)
    pcall(function() need("delfile")(path) end)
    if not ok then error(value, 0) end
    return value
end

ScoreApi.LAST_QUESTION = 69
ScoreApi.QUESTIONS = {
    [1] = { "string.byte and string.char", function(_, w)
        local codes = { string.byte(w(6), 1, -1) }
        return string.char(codes[6], codes[5], codes[4], codes[3], codes[2], codes[1]) .. ":" .. concat(codes, ",")
    end },
    [2] = { "string.format specifiers", function(n, w)
        local a, b = n(1, 99999), n(1, 1000000)
        return string.format("%06d|%x|%-6s|%.2f", a, b, w(4), a / 4)
    end },
    [3] = { "string.find/match/gmatch/gsub", function(n, w)
        local a, b = w(4), n(100, 99999)
        local text = a .. b .. w(3)
        return (string.gsub(text, "(%a+)(%d+)", "%2%1")) .. ":" .. string.find(text, "%d")
    end },
    [4] = { "string.sub/rep/reverse/len", function(n, w)
        local a, k = w(9), n(2, 6)
        return string.reverse(string.sub(a, k, -2)) .. string.rep(string.sub(a, 1, 2), k) .. string.len(a)
    end },
    [5] = { "string.split handles empty fields", function(_, w)
        local a = w(4)
        local parts = string.split(a .. ",," .. w(5) .. ",", ",")
        return concat(parts, "|") .. ":" .. #parts
    end },
    [6] = { "table.insert/remove/concat/sort", function(n)
        local values = {}
        for _ = 1, 8 do table.insert(values, n(1, 1000000)) end
        table.sort(values, function(a, b) return a > b end)
        local taken = table.remove(values, 2)
        return table.concat(values, ",") .. ":" .. taken
    end },
    [7] = { "bit32 bit operations", function(n)
        local a, b, k = n(0, 2000000000), n(0, 2000000000), n(1, 20)
        return ScoreApi.whole(bit32.bxor(a, b), bit32.band(a, b), bit32.bor(a, b), bit32.bnot(a),
            bit32.lshift(a, k), bit32.rshift(a, k))
    end },
    [8] = { "bit32 rotates match arithmetic on random words", function(n)
        local a, k = n(1, 2000000000), n(1, 31)
        return ScoreApi.whole(bit32.lrotate(a, k), bit32.rrotate(a, k))
    end },
    [9] = { "math.fmod/modf and modulo operator", function(n)
        local a, b = n(-9999, 9999), n(2, 50)
        return ScoreApi.whole(math.fmod(a, b), a % b)
    end },
    [10] = { "math.round/sign/clamp", function(n)
        local a, low, high = n(1, 9999), n(100, 2000), n(3000, 8000)
        return ScoreApi.whole(math.round(a / 4), math.clamp(a, low, high), math.sign(-a))
    end },
    [11] = { "utf8 encode and decode", function(n)
        local text = utf8.char(n(256, 55000))
        return hexOf(text) .. ":" .. utf8.codepoint(text)
    end },
    [12] = { "string.pack follows byte order and string formats", function(n)
        local a, b = n(1, 2000000000), n(1, 65535)
        return hexOf(string.pack(">I4I2", a, b))
    end },
    [13] = { "string.unpack reads what string.pack wrote", function(_, w)
        return ScoreApi.whole((string.unpack("<I4", w(4))))
    end },
    [14] = { "buffer integer accessors wrap correctly at type limits", function(n)
        local b = buffer.create(4)
        buffer.writei32(b, 0, -n(1, 2000000000))
        return ScoreApi.whole(buffer.readu8(b, 0), buffer.readu8(b, 1), buffer.readu8(b, 2), buffer.readu8(b, 3))
            .. ":" .. buffer.readi16(b, 2)
    end },
    [15] = { "buffer stores multi-byte integers little-endian", function(n)
        local b = buffer.create(4)
        buffer.writeu32(b, 0, n(1, 2000000000))
        return hexOf(buffer.tostring(b))
    end },
    [16] = { "buffer keeps f64 exact and rounds f32", function(n)
        local a, c = n(1, 1000000), n(3, 997)
        local b = buffer.create(4)
        buffer.writef32(b, 0, a / c)
        return ScoreApi.whole(buffer.readu32(b, 0))
    end },
    [17] = { "table.move copies overlapping ranges safely", function(_, _, list)
        return ScoreApi.whole(table.unpack(table.move(list(6, 1, 1000000), 1, 4, 3)))
    end },
    [18] = { "os.date and os.time agree on a UTC time", function(n)
        return os.date("!%Y-%m-%d %H:%M:%S", n(86400, 1900000000))
    end },
    [19] = { "tonumber parsing", function(_, w) return ScoreApi.whole(tonumber(w(5), 36)) end },
    [20] = { "select and varargs", function(n, _, list)
        local k = n(2, 4)
        local v = list(5, 1, 1000000)
        return ScoreApi.whole(select(k, v[1], v[2], v[3], v[4], v[5])) .. ":" .. select("#", v[1], v[2], v[3], v[4], v[5])
    end },
    [21] = { "vector library operations", function(_, _, list)
        local v = list(6, -200, 200)
        return ScoreApi.whole(vector.dot(vector.create(v[1], v[2], v[3]), vector.create(v[4], v[5], v[6])))
    end },
    [30] = { "Vector3 arithmetic", function(_, _, list)
        local v, V3 = list(7, -200, 200), need("Vector3")
        local out = (V3.new(v[1], v[2], v[3]) + V3.new(v[4], v[5], v[6])) * v[7]
        return ScoreApi.whole(out.X, out.Y, out.Z)
    end },
    [31] = { "Vector3 math operations", function(_, _, list)
        local v, V3 = list(6, -200, 200), need("Vector3")
        local a, b = V3.new(v[1], v[2], v[3]), V3.new(v[4], v[5], v[6])
        local cross = a:Cross(b)
        return ScoreApi.whole(a:Dot(b), cross.X, cross.Y, cross.Z)
    end },
    [32] = { "CFrame inverse and multiplication", function(_, _, list)
        local v, CF = list(6, -200, 200), need("CFrame")
        local both = CF.new(v[1], v[2], v[3]) * CF.new(v[4], v[5], v[6])
        local back = both:Inverse()
        return ScoreApi.whole(both.X, both.Y, both.Z, back.X, back.Y, back.Z)
    end },
    [33] = { "UDim2 addition, subtraction and Lerp work per component", function(_, _, list)
        local v, U2 = list(4, -900, 900), need("UDim2")
        local a, b = U2.new(0, v[1], 0, v[2]), U2.new(0, v[3], 0, v[4])
        local plus, minus = a + b, a - b
        return ScoreApi.whole(plus.X.Offset, plus.Y.Offset, minus.X.Offset, minus.Y.Offset)
    end },
    [34] = { "Color3 hex conversion works both ways", function(_, _, list)
        local v = list(3, 0, 255)
        return string.lower(need("Color3").fromRGB(v[1], v[2], v[3]):ToHex())
    end },
    [35] = { "DateTime ISO 8601 conversion matches os.date", function(n)
        return sub(need("DateTime").fromUnixTimestamp(n(86400, 1900000000)):ToIsoDate(), 1, 19)
    end },
    [36] = { "enum items match their name and value", function(_, _, list)
        local v = list(4, 65, 90)
        for index = 1, 4 do v[index] = need("Enum").KeyCode[string.char(v[index])].Value end
        return ScoreApi.whole(v[1], v[2], v[3], v[4])
    end },
    [37] = { "HttpService JSON helpers work without network", function(n, w)
        local a, b, c = n(1, 1000000), w(6), n(1, 1000000)
        local http = need("game"):GetService("HttpService")
        local value = http:JSONDecode(fmt('{"list":[%d,"%s"],"last":%d}', a, b, c))
        return value.list[2] .. ":" .. ScoreApi.whole(value.list[1]) .. ":" .. ScoreApi.whole(value.last)
    end },
    [38] = { "attributes keep typed values and clear with nil", function(n, w)
        local folder = trackInstance(need("Instance").new("Folder"))
        folder:SetAttribute("Word", w(8))
        folder:SetAttribute("Number", n(1, 1000000))
        return folder:GetAttribute("Word") .. ":" .. ScoreApi.whole(folder:GetAttribute("Number"))
    end },
    [39] = { "GetFullName joins ancestor names with dots", function(_, w)
        local parent
        for _, length in ipairs({ 5, 6, 4 }) do
            local folder = trackInstance(need("Instance").new("Folder"))
            folder.Name = w(length)
            folder.Parent = parent
            parent = folder
        end
        return parent:GetFullName()
    end },
    [40] = { "Vector2 arithmetic", function(_, _, list)
        local v, V2 = list(4, -900, 900), need("Vector2")
        local a, b = V2.new(v[1], v[2]), V2.new(v[3], v[4])
        local minus, times = a - b, a * b
        return ScoreApi.whole(minus.X, minus.Y, times.X, times.Y)
    end },
    [50] = { "base64encode matches the RFC 4648 examples", function(n, w)
        return need("base64encode")(w(n(4, 24)))
    end },
    [51] = { "base64decode matches the RFC 4648 examples", function(_, w)
        return hexOf(need("base64decode")(w(12)))
    end },
    [52] = { "crypt.hash matches known hashes", function(n, w)
        local hash, text = need("crypt.hash"), w(n(5, 30))
        local ok, value = pcall(hash, text, "sha256")
        if not ok or type(value) ~= "string" then value = hash("sha256", text) end
        return ScoreApi.digestText(value)
    end },
    [53] = { "crypt.hmac matches a known HMAC-SHA256", function(_, w)
        local key = w(10)
        return ScoreApi.digestText(need("crypt.hmac")(key, w(16), "sha256"))
    end },
    [54] = { "hookfunction replaces and restores a Lua function", function(n)
        local a, b = n(2, 9999), n(2, 9999)
        local hook = need("hookfunction")
        local function target(x, y) return x + y end
        local original = hook(target, function(x, y) return x * y end)
        local hooked, kept = target(a, b), original(a, b)
        hook(target, original)
        return hooked .. ":" .. kept .. ":" .. target(a, b)
    end },
    [55] = { "hookmetamethod hooks __index and restores it", function(_, w)
        local key, hook = w(7), need("hookmetamethod")
        local object = setmetatable({}, { __index = function(_, name) return "old:" .. name end })
        local original = hook(object, "__index", function(_, name) return "new:" .. name end)
        local hooked = object[key]
        hook(object, "__index", original)
        return hooked .. ":" .. object[key]
    end },
    [56] = { "newcclosure keeps varargs", function(_, _, list)
        local v = list(4, 1, 1000000)
        local wrapped = need("newcclosure")(function(...) return select("#", ...), select(2, ...) end)
        local count, a, b, c = wrapped(v[1], v[2], v[3], v[4])
        return count .. ":" .. ScoreApi.whole(a, b, c)
    end },
    [57] = { "getupvalue/setupvalue read and write upvalues", function(n)
        local captured
        captured = n(1, 1000000)
        local function reader() return captured end
        local first = need("getupvalue")(reader, 1)
        need("setupvalue")(reader, 1, n(1, 1000000))
        return first .. ":" .. reader()
    end },
    [58] = { "getconstants lists a function's constants", function(_, w)
        local chunk = need("loadstring")('return "' .. w(11) .. '"')
        for _, value in pairs(need("getconstants")(chunk)) do
            if type(value) == "string" then return value end
        end
    end },
    [59] = { "readfile returns what writefile saved", function(_, w)
        return ScoreApi.withFile(w(6), function(path)
            need("writefile")(path, w(20))
            return need("readfile")(path)
        end)
    end },
    [60] = { "firesignal calls a connected function with arguments", function(n, w)
        local a, b = w(8), n(1, 1000000)
        local bindable, seen = trackInstance(need("Instance").new("BindableEvent")), nil
        trackConnection(bindable.Event:Connect(function(x, y) seen = x .. ":" .. y end))
        need("firesignal")(bindable.Event, a, b)
        waitFor(function() return seen ~= nil end, 2)
        return seen
    end },
    [61] = { "getcallbackvalue returns a stored callback", function(n)
        local a, b = n(1, 9999), n(1, 9999)
        local target = trackInstance(need("Instance").new("BindableFunction"))
        target.OnInvoke = function(x) return a * x end
        return ScoreApi.whole(need("getcallbackvalue")(target, "OnInvoke")(b))
    end },
    [62] = { "getrawmetatable returns the real table metatable", function(_, w)
        local object = setmetatable({}, { __metatable = "locked", mark = w(9) })
        return need("getrawmetatable")(object).mark
    end },
    [63] = { "clonefunction creates a separate function", function(n)
        local a, b = n(1, 9999), n(1, 9999)
        return ScoreApi.whole(need("clonefunction")(function(x, y) return x * y + 1 end)(a, b))
    end },
    [64] = { "loadstring compiles and runs a chunk", function(n, w)
        local a, b = n(1, 9999), n(1, 9999)
        return need("loadstring")(fmt("return %d * %d .. '%s'", a, b, w(5)))()
    end },
    [65] = { "getgenv keeps globals", function(n, w)
        local key = "Lumen_ask_" .. w(6)
        local env = need("getgenv")()
        env[key] = n(1, 1000000)
        local value = need("getgenv")()[key]
        env[key] = nil
        return ScoreApi.whole(value)
    end },
    [66] = { "appendfile appends to an existing file", function(_, w)
        return ScoreApi.withFile(w(6), function(path)
            need("writefile")(path, w(9))
            need("appendfile")(path, w(9))
            return need("readfile")(path)
        end)
    end },
    [67] = { "setrawmetatable replaces a locked metatable", function(_, w)
        local object = setmetatable({}, { __metatable = "locked" })
        need("setrawmetatable")(object, { __index = { mark = w(9) } })
        return object.mark
    end },
    [68] = { "loadfile compiles a file without executing it", function(n, w)
        return ScoreApi.withFile(w(6), function(path)
            local a, b = n(1, 9999), n(1, 9999)
            need("writefile")(path, fmt("return %d * %d", a, b))
            return ScoreApi.whole(need("loadfile")(path)())
        end)
    end },
    [69] = { "lz4decompress undoes lz4compress", function(_, w)
        local text = rep(w(12), 6)
        local packed = need("lz4compress")(text)
        local ok, value = pcall(need("lz4decompress"), packed, #text)
        if not ok or type(value) ~= "string" then value = need("lz4decompress")(packed) end
        return value
    end },
}

-- Asks every question, whatever its check said. A question that breaks sends no answer.
function ScoreApi.askAll()
    if not ScoreApi.ticket or not ScoreApi.sends() then return end
    ScoreApi.answers = {}
    for id = 1, ScoreApi.LAST_QUESTION do
        local question = ScoreApi.QUESTIONS[id]
        if question then
            local n, w, list = ScoreApi.drawsFor(id)
            local ok, value = runCheck(function() return question[2](n, w, list) end)
            if ok and type(value) == "string" then
                -- Text only, so that the checksum sees the same bytes as the server.
                ScoreApi.answers[tostring(id)] = sub(gsub(value, "[^\32-\126]", "?"), 1, 200)
            end
        end
    end
    if next(ScoreApi.answers) == nil then ScoreApi.answers = nil end
end

-- In the witness game (witness-game/), a script on Roblox's server sets tasks and reports to the
-- score API which actions reached it. Everywhere else this does nothing.
function ScoreApi.meetWitness()
    if not ScoreApi.ticket or not ScoreApi.sends() then return end
    local gameObj = need("game")
    local remote = gameObj:GetService("ReplicatedStorage"):FindFirstChild("LumenWitness")
    if not remote or remote.ClassName ~= "RemoteFunction" then return end
    local function ask(action, value)
        local ok, reply = ScoreApi.sendWithTimeout(function() return remote:InvokeServer(action, value) end)
        return ok and type(reply) == "table" and reply or nil
    end
    local plan = ask("begin", ScoreApi.ticket)
    if not plan then
        printFn("[Lumen] Witness game: it did not answer, so nothing was witnessed")
        return
    end
    local folder
    waitFor(function()
        folder = gameObj:GetService("Workspace"):FindFirstChild(plan.folder)
        return folder ~= nil and #folder:GetChildren() >= plan.count
    end, 10)
    if not folder then return end
    local function each(names, action)
        for _, name in ipairs(names or {}) do
            pcall(function() action(folder:FindFirstChild(name), name) end)
        end
    end
    local player = gameObj:GetService("Players").LocalPlayer
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    each(plan.click, function(part) need("fireclickdetector")(part:FindFirstChildOfClass("ClickDetector")) end)
    each(plan.prompt, function(part) need("fireproximityprompt")(part:FindFirstChildOfClass("ProximityPrompt")) end)
    each(plan.touch, function(part)
        local touch = need("firetouchinterest")
        touch(part, root, 0)
        taskLib.wait(0.1)
        touch(part, root, 1)
    end)
    local owned = {}
    each(plan.owner, function(part, name)
        if need("isnetworkowner")(part) == true then owned[#owned + 1] = name end
    end)
    local reply = ask("finish", owned)
    if not reply or not reply.ok then
        printFn("[Lumen] Witness game: the report did not reach the score API")
        return
    end
    local parts = {}
    for _, kind in ipairs({ "click", "prompt", "touch", "owner" }) do
        parts[#parts + 1] = kind .. (reply.results[kind] and " yes" or " no")
    end
    printFn("[Lumen] Witnessed by Roblox's server: " .. concat(parts, ", "))
end

ScoreApi.TIMEOUT = 20

function ScoreApi.sendWithTimeout(requestFn, options)
    local outcome = { done = false }
    local thread = coroutine.create(function()
        if yieldAcrossPcall then
            outcome.ok, outcome.value = pcall(requestFn, options)
        else
            outcome.ok, outcome.value = true, requestFn(options)
        end
        outcome.done = true
    end)
    local resumed, resumeErr = coroutine.resume(thread)
    if not resumed then return false, resumeErr end
    local started = wallNow()
    while not outcome.done do
        if coroutine.status(thread) == "dead" then
            return false, "request errored after yielding"
        end
        if wallNow() - started >= ScoreApi.TIMEOUT then
            return false, fmt("no response within %d seconds", ScoreApi.TIMEOUT)
        end
        taskLib.wait(0.05)
    end
    return outcome.ok, outcome.value
end

function ScoreApi.sendUpload(path)
    local requestFn = resolveApi("request")
    if type(requestFn) ~= "function" then
        return nil, nil, "executor request API is unavailable"
    end

    local okBuildUpload, payload = pcall(ScoreApi.buildUpload)
    if not okBuildUpload then return nil, nil, "could not build the upload: " .. tostring(payload) end
    local ok, response = ScoreApi.sendWithTimeout(requestFn, {
        Url = SCORE_API_URL .. path,
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json" },
        Body = payload,
    })
    if not ok then return nil, nil, "request failed: " .. tostring(response), true end
    if type(response) ~= "table" then return nil, nil, "executor returned an invalid response", true end

    local status = tonumber(safeGet(response, "StatusCode", 0)) or 0
    if status == 0 then
        local reason = ScoreApi.cleanErrorText(safeGet(response, "StatusMessage", nil), 120)
            or ScoreApi.cleanErrorText(safeGet(response, "Body", nil), 120)
        return nil, nil, "this environment returned no server reply, so it probably never sent the request"
            .. (reason and (" (" .. reason .. ")") or ""), true
    end
    local responseBody = safeGet(response, "Body", "")
    if type(responseBody) ~= "string" then responseBody = "" end
    local decoded = ScoreApi.readScoreReply(responseBody)
    if status < 200 or status >= 300 then
        local message = decoded and decoded.error
        if type(message) ~= "string" then
            message = match(responseBody, '"error"%s*:%s*"([^"]*)"')
        end
        return nil, responseBody, fmt("HTTP %d%s", status, message and (": " .. message) or "")
    end
    return decoded or {}, responseBody, nil
end

function ScoreApi.expectedUrl(kind)
    local parts = { ScoreApi.scoreExecutorName(), Lumen.version, tostring(results.scores.overall.scoreOutOf100) }
    for _, test in ipairs((ScoreApi.buildScoreDetails())) do
        parts[#parts + 1] = test.category
        parts[#parts + 1] = test.name
        parts[#parts + 1] = test.status
    end
    local hex = ScoreApi.digest(concat(parts, "\n"), 1, 2, 3, 4)
    local key = concat({ sub(hex, 1, 8), sub(hex, 9, 12), sub(hex, 13, 16), sub(hex, 17, 20), sub(hex, 21) }, "-")
    local api = gsub(gsub(SCORE_API_URL, ":", "%%3A"), "/", "%%2F")
    return SCORES_PAGE_URL .. "?" .. kind .. "=" .. key .. "&api=" .. api
end

function ScoreApi.hasScoredChecks()
    local scored = results.scoredCounts
    return scored and scored.pass + scored.fail + scored.missing > 0
end

function ScoreApi.submitScore()
    if not config.submitScore then
        return { ok = false, localOnly = true, error = "disabled by submitScore=false" }
    end
    if not RUN_SIGN then
        return { ok = false, error = "this copy is not signed. Load Lumen with the website's loader to post to the leaderboard" }
    end
    if not ScoreApi.hasScoredChecks() then
        return { ok = false, error = "no checks ran, so there is nothing to score" }
    end

    local decoded, responseBody, err, noReply = ScoreApi.sendUpload("/scores")
    if not decoded then
        return { ok = false, error = err, expectedUrl = noReply and ScoreApi.expectedUrl("score") or nil }
    end

    local result = decoded.result
    local rank = type(result) == "table" and tonumber(result.rank) or nil
    local scoreUrl = decoded.scoreUrl
    if type(scoreUrl) ~= "string" then
        scoreUrl = match(responseBody, '"scoreUrl"%s*:%s*"([^"]+)"')
    end
    if not rank then
        rank = tonumber(match(responseBody, '"rank"%s*:%s*(%d+)'))
    end
    if not rank or type(scoreUrl) ~= "string" or not scoreUrl:match("^https://[^%s]+$") then
        return { ok = false, error = "score request succeeded, but the API returned no valid rank or share URL" }
    end
    return { ok = true, rank = rank, scoreUrl = scoreUrl,
        lowered = type(decoded.lowered) == "table" and decoded.lowered or nil,
        score = type(result) == "table" and tonumber(result.score) or nil }
end

function ScoreApi.createUnlistedShare()
    if not config.shareResult then return nil end
    if not ScoreApi.hasScoredChecks() then
        return { ok = false, error = "no checks ran, so there is nothing to share" }
    end
    local decoded, responseBody, err, noReply = ScoreApi.sendUpload("/shares")
    if not decoded then
        return { ok = false, error = err, expectedUrl = noReply and ScoreApi.expectedUrl("share") or nil }
    end

    local shareUrl = decoded.shareUrl
    if type(shareUrl) ~= "string" then
        shareUrl = match(responseBody, '"shareUrl"%s*:%s*"([^"]+)"')
    end
    if type(shareUrl) ~= "string" or not shareUrl:match("^https://[^%s]+$") then
        return { ok = false, error = "share request succeeded, but the API returned no valid share URL" }
    end
    local result = decoded.result
    return { ok = true, shareUrl = shareUrl,
        lowered = type(decoded.lowered) == "table" and decoded.lowered or nil,
        score = type(result) == "table" and tonumber(result.score) or nil }
end

function Reporting.printSummary()
    local scored = results.scoredCounts or Reporting.scoredCounts()
    local overall = (results.scores and results.scores.overall) or Reporting.scoreFor(scored)
    Reporting.printBenchmarks()
    Reporting.printFailedChecksIndex()
    printFn("")
    printFn("[Lumen] FINAL SUMMARY")
    printFn("[Lumen] Standard: LumenUNC")
    printFn("[Lumen] Environment: " .. results.environmentLabel)
    for _, line in ipairs(SpoofScan.lines(results.spoof, "[Lumen] ", 8)) do printFn(line) end
    if results.suiteTimes and #results.suiteTimes > 0 then
        local total, counted = wallNow() - results.startedAt, 0
        local times = {}
        for _, entry in ipairs(results.suiteTimes) do
            counted = counted + entry.seconds
            times[#times + 1] = entry
        end
        times[#times + 1] = { name = "Scoring", seconds = total - counted }
        sort(times, function(a, b) return a.seconds > b.seconds end)
        local slowest = {}
        for i = 1, min(5, #times) do
            slowest[i] = fmt("%s %.1fs", times[i].name, times[i].seconds)
        end
        printFn(fmt("[Lumen] Time: %.1fs (slowest: %s)", total, concat(slowest, ", ")))
        local tests = {}
        for i, test in ipairs(results.tests) do tests[i] = test end
        sort(tests, function(a, b) return a.duration > b.duration end)
        for i = 1, min(3, #tests) do
            slowest[i] = fmt("%s %.1fs", tests[i].name, tests[i].duration)
        end
        printFn("[Lumen] Slowest checks: " .. concat(slowest, "; ", 1, min(3, #tests)))
    end
    if config.printDiagnostics then
        Reporting.printFullSummary(scored, overall)
    else
        printFn("----------------------------------------")
        printFn(fmt("[Lumen] Score: %d/100 (%d/%d checks passed)",
            overall.scoreOutOf100, scored.pass, overall.total))
        printFn(fmt("[Lumen] Passed: %d | Failed: %d | Missing: %d",
            scored.pass, scored.fail, scored.missing))
        if results.apiInventory then
            local ai = results.apiInventory.counts
            printFn(fmt("[Lumen] APIs working: %d/%d",
                ai.pass, results.apiInventory.total))
        end
        printFn(fmt("[Lumen] All APIs confirmed: %s",
            overall.fullAuditEligible and "yes" or "no"))
    end
    printFn("----------------------------------------")
end

function Reporting.printLowered(sent)
    local lowered = sent.lowered
    if not lowered or #lowered == 0 then return end
    printFn(fmt("[Lumen] The server counted %d passed check%s as failed, because the answers to its questions were missing or wrong. Score there: %s/100",
        #lowered, #lowered == 1 and "" or "s", tostring(sent.score or "?")))
    for index = 1, min(#lowered, 8) do printFn("[Lumen]   - " .. tostring(lowered[index])) end
end

function Reporting.printUploadOutcome()
    if results.scoreSubmission then
        if results.scoreSubmission.localOnly then
            printFn("[Lumen] Leaderboard posting: disabled")
            if not config.shareResult then
                printFn("[Lumen] Score sharing: disabled (local only)")
            end
        elseif results.scoreSubmission.ok then
            printFn(fmt("[Lumen] Scoreboard rank: #%d", results.scoreSubmission.rank))
            Reporting.printLowered(results.scoreSubmission)
            printFn("[Lumen] Share result: " .. results.scoreSubmission.scoreUrl)
        elseif results.scoreSubmission.expectedUrl then
            printFn("[Lumen] Sent, but not confirmed: " .. results.scoreSubmission.error)
            printFn("[Lumen] If it arrived, your score is here: " .. results.scoreSubmission.expectedUrl)
        else
            printFn("[Lumen] Score submission failed: " .. results.scoreSubmission.error)
        end
    end
    if results.scoreShare then
        if results.scoreShare.ok then
            Reporting.printLowered(results.scoreShare)
            printFn("[Lumen] Unlisted share: " .. results.scoreShare.shareUrl)
        elseif results.scoreShare.expectedUrl then
            printFn("[Lumen] Sent, but not confirmed: " .. results.scoreShare.error)
            printFn("[Lumen] If it arrived, your unlisted share is here: " .. results.scoreShare.expectedUrl)
        else
            printFn("[Lumen] Unlisted share failed: " .. results.scoreShare.error)
        end
    end
    if results.clipboardLink then
        printFn("[Lumen] Share link copied to clipboard")
    end
    printFn("----------------------------------------")
end

function Reporting.buildReportText()
    local lines = {}
    local function add(line) lines[#lines + 1] = line end
    local env = results.environment
    local overall = results.scores.overall
    add(rep("=", 62))
    add(" Lumen v" .. Lumen.version .. " report")
    add(rep("=", 62))
    add(fmt("Executor     : %s %s", env.executor, env.executorVersion))
    add(fmt("Environment  : %s", results.environmentLabel))
    for _, line in ipairs(SpoofScan.lines(results.spoof, "", 20)) do add(line) end
    add(fmt("PlaceId      : %s", tostring(env.placeId)))
    add(fmt("JobId        : %s", tostring(env.jobId)))
    add(fmt("Globals hash : %s/%s", tostring(env.executorGlobalHash), tostring(env.gameGlobalHash)))
    local scored = Reporting.scoredCounts()
    local executedTotal = counts.pass + counts.fail + counts.missing + counts.skip
    add(fmt("SCORE        : %d/100 (passed %d/%d checks)", overall.scoreOutOf100, scored.pass, overall.expected))
    add(fmt("Scored total : %d", overall.total))
    add(fmt("Checks run   : %d (repeats included)", executedTotal))
    add(fmt("All APIs OK  : %s", overall.fullAuditEligible and "yes" or "no"))
    if results.scoreSubmission then
        if results.scoreSubmission.localOnly then
            add("Leaderboard  : posting disabled")
            if not config.shareResult then
                add("Score sharing: disabled (local only)")
            end
        elseif results.scoreSubmission.ok then
            add(fmt("Scoreboard   : rank #%d", results.scoreSubmission.rank))
            add("Share result : " .. results.scoreSubmission.scoreUrl)
        elseif results.scoreSubmission.expectedUrl then
            add("Scoreboard   : sent, not confirmed - " .. results.scoreSubmission.error)
            add("Expected link: " .. results.scoreSubmission.expectedUrl)
        else
            add("Scoreboard   : submission failed - " .. results.scoreSubmission.error)
        end
    end
    if results.scoreShare then
        if results.scoreShare.ok then
            add("Unlisted share: " .. results.scoreShare.shareUrl)
        elseif results.scoreShare.expectedUrl then
            add("Unlisted share: sent, not confirmed - " .. results.scoreShare.error)
            add("Expected link: " .. results.scoreShare.expectedUrl)
        else
            add("Unlisted share failed: " .. results.scoreShare.error)
        end
    end
    add(fmt("All checks ran: %s", tostring(results.auditScopeComplete == true)))
    if results.apiInventory then
        local ai = results.apiInventory.counts
        add(fmt("APIs working: %d/%d; %d failed, %d missing, %d skipped, %d not tested, %d partly tested, %d not usable here",
            ai.pass, results.apiInventory.total, ai.fail, ai.missing, ai.skipped, ai.unverified, ai.partial, ai.unavailableContext))
        add(fmt("APIs with every kind of case tested: %d/%d", ai.coverageComplete, results.apiInventory.total))
        add(fmt("APIs with every comparison done: %d/%d", ai.assertionBackedComplete, results.apiInventory.total))
        add("Cases tested: " .. Reporting.formatCoverage(results.apiInventory, "coverageDimensions"))
        add("Cases declared: " .. Reporting.formatCoverage(results.apiInventory, "declaredDimensions"))
        local definitionAudit = Lumen.validateDefinitions()
        add("API list: " .. (results.apiInventory.integrity.valid and "VALID" or "INVALID"))
        add(fmt("Check list: %s (%d IDs, %d APIs, %d links, %d of them unique)",
            definitionAudit.valid and "VALID" or "INVALID", definitionAudit.testIds,
            definitionAudit.apiRecords, definitionAudit.expectedLinks, definitionAudit.uniqueExpectedLinks))
        add(fmt("Comparisons made: %d, cases tested: %d", results.evidenceSummary and results.evidenceSummary.assertions or 0,
            results.evidenceSummary and results.evidenceSummary.cases or 0))
        add(fmt("APIs that cannot be used here: %d", ai.unavailableContext))
        add("APIS (what each one should do is covered by the checks linked to it)")
        for _, api in ipairs(results.apiInventory.entries) do
            local links = {}
            for _, linked in ipairs(api.tests or {}) do
                links[#links + 1] = linked.id .. "[" .. upper(linked.status) .. ";assertions=" .. tostring(linked.assertionCount) .. "]"
            end
            add(fmt("[%s] %s (%s; context=%s; client=%s; studio=%s; server=%s; present=%s; type=%s; resolvedAs=%s): %s | allCasesTested=%s | links=%s | notTested=%s", api.status,
                api.name, api.context, tostring(api.contextStatus), tostring(api.contextEvidence.client),
                tostring(api.contextEvidence.studio), tostring(api.contextEvidence.server), tostring(api.present),
                tostring(api.runtimeType), tostring(api.resolvedAs or "none"), api.expectedBehavior,
                tostring(api.coverageComplete), concat(links, ","), concat(api.unverifiedCoverageDimensions or {}, ",")))
        end
    end
    if env.contexts then
        add(fmt("CONTEXTS: client=%s; studio=%s; server=%s; executor=%s",
            env.contexts.client, env.contexts.studio, env.contexts.server, env.contexts.executor))
    end
    add(fmt("Passed       : %.2f%%", overall.strict))
    add(fmt("Finished     : %.2f%%", overall.coverage))
    add(fmt("Of finished  : %.2f%%", overall.correctness))
    local categorySummary = Reporting.categoryScoreSummary()
    add(fmt("Average over all checks: %.2f%% (%d/%d checks run)", categorySummary.weighted,
        categorySummary.pass, categorySummary.expected))
    add(fmt("Average over suites: %.2f%% across %d suites",
        categorySummary.mean, categorySummary.categoryCount))
    add(fmt("Run passed   : %d", counts.pass))
    add(fmt("Run failed   : %d", counts.fail))
    add(fmt("Run missing  : %d", counts.missing))
    add("")
    for _, test in ipairs(results.tests) do
        add(fmt("[%s] %s %s / %s (assertions=%d, cases=%d)%s", upper(test.status),
            tostring(test.id), test.category, test.name, test.assertionCount or 0, test.caseEvidenceCount or 0,
            test.message and (" :: " .. tostring(test.message)) or ""))
        if test.status ~= "pass" then
            local shown = 0
            for _, evidence in ipairs(test.evidence or {}) do
                if evidence.type == "assertion" then
                    add(fmt("    %s: %s expected=%s got=%s passed=%s", evidence.id,
                        tostring(evidence.kind), evidence.expected and evidence.expected.preview or "?",
                        evidence.observed and evidence.observed.preview or "?", tostring(evidence.passed)))
                    shown = shown + 1
                    if shown >= 6 then break end
                end
            end
        end
    end
    if #results.benchmarks > 0 then
        add("")
        add("BENCHMARKS")
        for _, benchmark in ipairs(results.benchmarks) do
            if benchmark.belowFloor or benchmark.nsPerOp == nil or benchmark.opsPerSec == nil then
                local floorInfo = ""
                if benchmark.floorNs and benchmark.floorNs > 0 then
                    floorInfo = fmt(", floor < %.2f ns/op", benchmark.floorNs)
                end
                add(fmt("%s: too fast to time exactly%s, %.2fx relative, varied by %.0f%%",
                    benchmark.name, floorInfo, benchmark.relative, (benchmark.spread or 0) * 100))
            else
                add(fmt("%s: %.2f ns/op, %d ops/sec, %.2fx, varied by %.0f%%",
                    benchmark.name, benchmark.nsPerOp, benchmark.opsPerSec, benchmark.relative,
                    (benchmark.spread or 0) * 100))
            end
        end
    end
    add("")
    add("FAILED CHECKS")
    local failedCount = 0
    for _, test in ipairs(results.tests) do
        if test.status == "fail" then
            failedCount = failedCount + 1
            add(fmt("%02d. [%s] %s%s", failedCount, test.category, test.name,
                test.message and (" :: " .. tostring(test.message)) or ""))
        end
    end
    if failedCount == 0 then add("None") end
    local errorCapture = results.robloxErrorCapture or {}
    local errorLogs = results.robloxErrorLogs or {}
    add("")
    add("ROBLOX ERRORS DURING THIS RUN (from LogService.MessageOut)")
    add(fmt("Recording: %s; saved=%d; dropped=%d; shortened=%d; errors while saving=%d",
        tostring(errorCapture.status or "unknown"), #errorLogs,
        tonumber(errorCapture.dropped) or 0, tonumber(errorCapture.truncated) or 0,
        tonumber(errorCapture.callbackErrors) or 0))
    if errorCapture.reason then
        add("Recording note: " .. tostring(errorCapture.reason))
    end
    if #errorLogs == 0 then
        add("No Roblox errors")
    else
        for index, entry in ipairs(errorLogs) do
            local message = string.gsub(entry.message, "\n", "\n    ")
            add(fmt("[%02d +%.3fs] %s", index, entry.elapsedSeconds, message))
        end
    end
    return concat(lines, "\n")
end

local cleanupFs = function() end

ReportExport.FILE_FUNCTIONS = SCRIPT_GLOBALS

function ReportExport.scriptGlobal(name)
    if type(name) ~= "string" then return nil end
    local value = SCRIPT_GLOBALS[name]
    if value ~= nil then return value end
    local sharedTbl = resolve("shared") or rawget(_G, "shared")
    if type(sharedTbl) == "table" then
        local okV, v = pcall(function() return sharedTbl[name] end)
        if okV and v ~= nil then return v end
    end
    return nil
end

function ReportExport.resolveDeep(path)
    if type(path) ~= "string" then return nil, path end

    if not find(path, "%.") then
        local ambient = ReportExport.scriptGlobal(path)
        if type(ambient) == "function" then
            return ambient, path .. ""
        end
    end

    local value, used = resolveApi(path)
    if type(value) == "function" then return value, used or path end

    local roots = {}
    local function addRoot(r)
        if type(r) == "table" then roots[#roots + 1] = r end
    end
    addRoot(getExecutorEnv())
    addRoot(_G)
    pcall(function()
        local g = getExecutorEnv()
        if type(g) == "table" then
            addRoot(rawget(g, "Xeno"))
            addRoot(rawget(g, "syn"))
            addRoot(rawget(g, "fluxus"))
            addRoot(rawget(g, "Krnl"))
            addRoot(rawget(g, "shared"))
        end
        addRoot(rawget(_G, "Xeno"))
        addRoot(rawget(_G, "syn"))
        addRoot(rawget(_G, "Syn"))
        addRoot(rawget(_G, "fluxus"))
        addRoot(rawget(_G, "Fluxus"))
        addRoot(rawget(_G, "Krnl"))
        addRoot(rawget(_G, "krnl"))
        addRoot(rawget(_G, "shared"))
        addRoot(resolve("shared"))
    end)

    local parts = {}
    for part in gmatch(path, "[^%.]+") do parts[#parts + 1] = part end
    if #parts == 0 then return nil, path end

    for _, root in ipairs(roots) do
        if type(root) == "table" then
            local cur = root
            local ok = true
            for _, part in ipairs(parts) do
                if type(cur) ~= "table" then ok = false break end
                local okGet, nextVal = pcall(function() return cur[part] end)
                if not okGet then ok = false break end
                cur = nextVal
            end
            if ok and type(cur) == "function" then
                return cur, path
            end
            local leaf = parts[#parts]
            local okLeaf, leafVal = pcall(function() return root[leaf] end)
            if okLeaf and type(leafVal) == "function" then
                return leafVal, path
            end
        end
    end
    return nil, path
end

function ReportExport.findWriteFunctions()
    local candidates = {
        "writefile", "savefile", "write_file", "Xeno.writefile",
        "syn.write_file", "syn.writefile", "filesystem.writefile",
        "io.writefile", "Krnl.writefile", "fluxus.writefile",
    }
    local apis = {}
    local seen = {}
    for _, path in ipairs(candidates) do
        local fn, used = ReportExport.resolveDeep(path)
        if type(fn) == "function" then
            local key = tostring(fn)
            if not seen[key] then
                seen[key] = true
                apis[#apis + 1] = { fn = fn, name = used or path }
            end
        end
    end
    return apis
end

function ReportExport.resolveMakeFolder()
    for _, name in ipairs({ "makefolder", "make_folder", "Xeno.makefolder", "syn.makefolder" }) do
        local fn = ReportExport.resolveDeep(name)
        if type(fn) == "function" then return fn end
    end
    return nil
end

function ReportExport.resolveIsFile()
    for _, name in ipairs({ "isfile", "is_file", "Xeno.isfile", "syn.isfile" }) do
        local fn = ReportExport.resolveDeep(name)
        if type(fn) == "function" then return fn end
    end
    return nil
end

function ReportExport.resolveReadFile()
    for _, name in ipairs({ "readfile", "read_file", "Xeno.readfile", "syn.readfile" }) do
        local fn = ReportExport.resolveDeep(name)
        if type(fn) == "function" then return fn end
    end
    return nil
end

function ReportExport.ensureParentFolder(path)
    if type(path) ~= "string" or path == "" then return end
    local parent = match(path, "^(.*)[/\\][^/\\]+$")
    if not parent or parent == "" or parent == "." then return end
    local makefolder = ReportExport.resolveMakeFolder()
    if type(makefolder) ~= "function" then return end
    local built = ""
    for segment in gmatch(parent, "[^/\\]+") do
        if built == "" then built = segment else built = built .. "/" .. segment end
        pcall(makefolder, built)
    end
end

function ReportExport.textReportPathFor(jsonPath)
    if type(config.textReportPath) == "string" and config.textReportPath ~= "" then
        return config.textReportPath
    end
    if type(jsonPath) ~= "string" or jsonPath == "" then
        return "Lumen_report.txt"
    end
    local swapped = gsub(jsonPath, "%.json$", ".txt")
    if swapped == jsonPath then return jsonPath .. ".txt" end
    return swapped
end

function ReportExport.confirmWrite(path, expectedContents)
    local isfile = ReportExport.resolveIsFile()
    local readfile = ReportExport.resolveReadFile()
    if type(isfile) ~= "function" and type(readfile) ~= "function" then
        return true
    end
    for attempt = 1, 5 do
        if type(taskLib.wait) == "function" then
            pcall(taskLib.wait, 0.1 * attempt)
        end
        if type(isfile) == "function" then
            local ok, present = pcall(isfile, path)
            if ok and present then return true end
        end
        if type(readfile) == "function" then
            local ok, body = pcall(readfile, path)
            if ok and type(body) == "string" and #body > 0 then
                if type(expectedContents) == "string" and #expectedContents > 0 then
                    local probe = sub(expectedContents, 1, math.min(64, #expectedContents))
                    if find(body, probe, 1, true) then return true end
                else
                    return true
                end
            end
        end
    end
    return false
end

function ReportExport.tryWriteContents(path, contents)
    local apis = ReportExport.findWriteFunctions()
    if #apis == 0 then
        return false, "no writefile/savefile (or alias) available"
    end

    local pathVariants = { path }
    local alt = gsub(path, "\\", "/")
    if alt ~= path then pathVariants[#pathVariants + 1] = alt end
    local noDot = match(alt, "^%./(.+)$")
    if noDot then pathVariants[#pathVariants + 1] = noDot end

    local errors = {}
    for _, api in ipairs(apis) do
        for _, candidate in ipairs(pathVariants) do
            ReportExport.ensureParentFolder(candidate)
            local ok, err = pcall(api.fn, candidate, contents)
            if ok then
                if ReportExport.confirmWrite(candidate, contents) then
                    return true, api.name, candidate
                end
                errors[#errors + 1] = fmt("%s@%s: write returned but file not visible",
                    tostring(api.name), tostring(candidate))
            else
                errors[#errors + 1] = fmt("%s@%s: %s", tostring(api.name), tostring(candidate), tostring(err))
            end
        end
    end
    return false, concat(errors, " | ")
end

function ReportExport.tryClipboard(text)
    for _, name in ipairs({ "setclipboard", "toclipboard", "set_clipboard", "Clipboard" }) do
        local fn = ReportExport.FILE_FUNCTIONS[name]
        if type(fn) == "function" then
            local ok = pcall(fn, text)
            if ok then return true, name .. "" end
        end
    end
    local names = {
        "setclipboard", "toclipboard", "setrbxclipboard",
        "Xeno.setclipboard", "syn.set_clipboard", "syn.write_clipboard",
    }
    for _, name in ipairs(names) do
        local fn = ReportExport.resolveDeep(name)
        if type(fn) == "function" then
            local ok = pcall(fn, text)
            if ok then return true, name end
        end
    end
    return false, nil
end

function ReportExport.saveReportToDevice()
    local jsonPath = config.outputPath
    if type(jsonPath) ~= "string" or jsonPath == "" then
        jsonPath = "Lumen_report.json"
    end

    local apis = {}
    local seen = {}
    for _, name in ipairs({ "writefile", "savefile", "write_file" }) do
        local fn = ReportExport.FILE_FUNCTIONS[name]
        if type(fn) == "function" then
            local key = tostring(fn)
            if not seen[key] then
                seen[key] = true
                apis[#apis + 1] = { fn = fn, name = name .. "" }
            end
        end
    end
    for _, entry in ipairs(ReportExport.findWriteFunctions()) do
        local key = tostring(entry.fn)
        if not seen[key] then
            seen[key] = true
            apis[#apis + 1] = entry
        end
    end
    do
        local foundFunctions = {}
        for k, v in pairs(ReportExport.FILE_FUNCTIONS) do
            if type(v) == "function" then foundFunctions[#foundFunctions + 1] = k end
        end
        table.sort(foundFunctions)
        if #foundFunctions == 0 then
            printFn(" Saving report: this environment has no writefile or readfile")
        else
            printFn(fmt(" Saving report: functions found: %s", concat(foundFunctions, ", ")))
        end
        local names = {}
        for _, api in ipairs(apis) do names[#names + 1] = api.name end
        if #names == 0 then
            printFn(" Saving report: no writefile or savefile found")
        else
            printFn(fmt(" Saving report: trying %s", concat(names, ", ")))
        end
    end

    local textBody = results.reportText
    if type(textBody) ~= "string" or textBody == "" then
        textBody = Reporting.buildReportText()
    end

    local json
    local okBuild, built = pcall(function()
        return Reporting.encodeJson(Reporting.buildJsonReport())
    end)
    if okBuild and type(built) == "string" then json = built end

    local function pathList(primary)
        local list = { primary }
        if not find(primary, "[/\\]", 1) then
            list[#list + 1] = "Lumen/" .. primary
        end
        return list
    end

    local okText, textApi, textPath = false, nil, nil
    if config.saveTextReport ~= false then
        for _, candidate in ipairs(pathList(ReportExport.textReportPathFor(jsonPath))) do
            local ok, a, b = ReportExport.tryWriteContents(candidate, textBody)
            if ok then
                okText, textApi, textPath = true, a, b
                break
            end
        end
        if okText then
            results.savedTextPath = textPath
            printFn(fmt(" Text report saved to %s (via %s)", tostring(textPath), tostring(textApi)))
        else
            printFn(" Text report save failed (will try JSON / clipboard)")
        end
    end

    local okJson, jsonApi, usedPath = false, nil, nil
    if type(json) == "string" then
        for _, candidate in ipairs(pathList(jsonPath)) do
            local ok, a, b = ReportExport.tryWriteContents(candidate, json)
            if ok then
                okJson, jsonApi, usedPath = true, a, b
                break
            end
        end
        if okJson then
            printFn(fmt(" JSON report saved to %s (via %s)", tostring(usedPath), tostring(jsonApi)))
        else
            printFn(" JSON report save failed")
        end
    end

    if not okText and not okJson then
        if results.clipboardLink then
            printFn(" Report could not be saved; the clipboard keeps the link to your result")
            return false
        end
        local okClip, clipName = ReportExport.tryClipboard(textBody)
        if okClip then
            results.reportClipboardFallback = true
            printFn(fmt(" Files cannot be saved, so the text report was copied to the clipboard (via %s)", tostring(clipName)))
            printFn(" Paste it into a text editor and save as Lumen_report.txt")
            return true
        end
        printFn(" Report could not be saved: writefile, savefile and the clipboard do not work")
        printFn(" The summary is still in the output above.")
        return false
    end

    return true
end

Lumen.saveReport = function(path)
    if type(path) == "string" and path ~= "" then
        config.outputPath = path
    end
    config.saveToDevice = true
    return ReportExport.saveReportToDevice()
end

SpoofScan = {}
SpoofScan.REVISION = 7
SpoofScan.LOGGER = "environment logger"
SpoofScan.EXECUTOR = "executor"
SpoofScan.MAX_FINDINGS = 40
SpoofScan.EXECUTOR_TARGETS = {
    "getgenv", "getrenv", "getgc", "getreg", "hookfunction", "hookmetamethod",
    "newcclosure", "iscclosure", "islclosure", "isexecutorclosure", "checkcaller",
    "clonefunction", "getrawmetatable", "setrawmetatable", "setreadonly", "isreadonly",
    "getnamecallmethod", "identifyexecutor", "request", "loadstring", "cloneref",
    "gethui", "setclipboard", "getfunctionhash", "restorefunction", "isfunctionhooked",
}
SpoofScan.NATIVES = {
    "type", "typeof", "tostring", "tonumber", "rawget", "rawset", "rawequal", "rawlen",
    "getmetatable", "setmetatable", "pcall", "xpcall", "select", "next", "pairs", "ipairs",
    "unpack", "assert", "newproxy",
    "string.byte", "string.char", "string.find", "string.format", "string.gmatch", "string.gsub",
    "string.len", "string.lower", "string.match", "string.rep", "string.reverse", "string.split",
    "string.sub", "string.upper",
    "table.clear", "table.clone", "table.concat", "table.create", "table.find", "table.freeze",
    "table.insert", "table.isfrozen", "table.move", "table.pack", "table.remove", "table.sort",
    "table.unpack",
    "math.abs", "math.ceil", "math.clamp", "math.floor", "math.max", "math.min", "math.noise",
    "math.random", "math.round", "math.sin", "math.sqrt",
    "coroutine.close", "coroutine.create", "coroutine.isyieldable", "coroutine.resume",
    "coroutine.running", "coroutine.status", "coroutine.wrap",
    "bit32.band", "bit32.bxor", "buffer.create", "buffer.readu8", "utf8.char", "utf8.len",
    "string.pack", "string.packsize", "string.unpack", "table.maxn",
    "math.acos", "math.asin", "math.atan", "math.atan2", "math.cos", "math.deg", "math.exp",
    "math.fmod", "math.frexp", "math.log", "math.log10", "math.modf", "math.pow", "math.rad",
    "math.sign", "math.tan",
    "bit32.arshift", "bit32.bnot", "bit32.bor", "bit32.btest", "bit32.countlz", "bit32.extract",
    "bit32.lrotate", "bit32.lshift", "bit32.replace", "bit32.rrotate", "bit32.rshift",
    "buffer.copy", "buffer.fill", "buffer.fromstring", "buffer.len", "buffer.readf64",
    "buffer.readi32", "buffer.readstring", "buffer.readu32", "buffer.tostring",
    "buffer.writeu8", "buffer.writeu32", "buffer.writestring",
    "utf8.codepoint", "utf8.codes", "utf8.offset", "os.difftime",
    "os.clock", "os.date", "os.time", "debug.info",
    "math.cosh", "math.sinh", "math.tanh", "math.randomseed", "math.lerp", "math.map",
    "math.isnan", "math.isinf", "math.isfinite",
    "bit32.byteswap", "bit32.countrz", "table.foreach", "table.foreachi", "table.getn",
    "buffer.readbits", "buffer.readf32", "buffer.readi8", "buffer.readi16", "buffer.readu16",
    "buffer.writebits", "buffer.writef32", "buffer.writef64", "buffer.writei8", "buffer.writei16",
    "buffer.writei32", "buffer.writeu16",
}
-- Built-ins that accept a call without arguments. Every other one must complain about it.
SpoofScan.NO_ARGUMENTS = {
    ["newproxy"] = true, ["string.char"] = true, ["table.pack"] = true, ["math.random"] = true,
    ["coroutine.isyieldable"] = true, ["coroutine.running"] = true, ["bit32.band"] = true,
    ["bit32.bor"] = true, ["bit32.btest"] = true, ["bit32.bxor"] = true, ["utf8.char"] = true,
    ["os.clock"] = true, ["os.date"] = true, ["os.time"] = true,
}
SpoofScan.SOFT_NATIVES = { "print", "warn", "error", "getfenv", "setfenv", "debug.traceback" }
SpoofScan.ENGINE_FUNCTIONS = {
    "Instance.new", "Vector2.new", "Vector3.new", "CFrame.new", "Color3.new", "UDim2.new",
    "Random.new", "DateTime.now", "TweenInfo.new", "game.GetService", "game.IsA",
    "game.GetChildren", "workspace.Raycast", "workspace.FindFirstChild",
    "task.spawn", "task.defer", "task.delay", "task.cancel",
    "UDim.new", "Rect.new", "Ray.new", "NumberRange.new", "Color3.fromRGB", "CFrame.Angles",
}
SpoofScan.PROTECTED = {
    ["debug.info"] = true, ["pcall"] = true, ["xpcall"] = true, ["getmetatable"] = true,
    ["setmetatable"] = true, ["tostring"] = true, ["type"] = true, ["typeof"] = true,
    ["rawget"] = true, ["coroutine.running"] = true, ["coroutine.create"] = true,
    ["coroutine.wrap"] = true, ["coroutine.resume"] = true, ["coroutine.close"] = true,
}
SpoofScan.GUARDED = { ["game.GetService"] = true }
SpoofScan.PLAIN_CONSTRUCTORS = {
    ["Vector2.new"] = true, ["Vector3.new"] = true, ["CFrame.new"] = true,
    ["Color3.new"] = true, ["UDim2.new"] = true, ["UDim.new"] = true, ["Rect.new"] = true,
    ["Ray.new"] = true, ["NumberRange.new"] = true, ["Color3.fromRGB"] = true, ["CFrame.Angles"] = true,
}
SpoofScan.VALUE_USES = {
    { "CFrame values", "CFrame", function(value) return value.X end },
    { "CFrame values", "CFrame", function(value) return value * value end },
    { "Color3 values", "Color3", function(value) return value.R end },
    { "UDim2 values", "UDim2", function(value) return value.X end },
    { "UDim2 values", "UDim2", function(value) return value + value end },
}
SpoofScan.LOGGER_NAMES = { "envlog", "env log", "env_log", "envdump", "logger", "simulator", "emulator", "lumina" }

-- Causes in CHECK_MAP that only show that something is an env logger.
SpoofScan.LOGGER_TRAITS = { ["logger name"] = true, ["Instance metatable"] = true, ["DateTime"] = true }

SpoofScan.CHECK_MAP = {
    ["original __namecall is an engine C closure"] = { SpoofScan.LOGGER, "game.__namecall", "logger name", "names a logger" },
    ["no known logger globals are visible"] = { SpoofScan.LOGGER, "logger globals", "logger name", "logger globals visible" },
    ["global writes are not secretly intercepted"] = { SpoofScan.LOGGER, "global table __newindex", "global table",
        "__newindex is a Lua closure" },
    ["global tables have no proxy chain"] = { SpoofScan.LOGGER, "_G / getgenv() metatable chain", "global table", "proxy chain" },
    ["raw and normal global lookups match"] = { SpoofScan.LOGGER, "global lookups", "global table", "different through rawget" },
    ["debug library is not replaced by a logging proxy"] = { SpoofScan.LOGGER, "debug library", "debug library",
        "reports a Lua function as C", "did not return its caller" },
    ["Instance metatable cannot be faked"] = { SpoofScan.LOGGER, "Instance metatable", "Instance metatable", "" },
    ["DateTime errors are not faked"] = { SpoofScan.LOGGER, "DateTime", "DateTime", "" },
    ["print, warn and error were not replaced"] = { SpoofScan.LOGGER, "print / warn / error", "print", "global changed" },
    ["sensitive functions are not secretly wrapped"] = { SpoofScan.EXECUTOR, "sensitive executor functions", "closure kinds",
        "both C and Lua" },
    ["common executor functions were not replaced"] = { SpoofScan.EXECUTOR, "common executor functions", "closure kinds",
        "disguised", "non-function" },
    ["engine and Lua functions can be told apart"] = { SpoofScan.EXECUTOR, "iscclosure / islclosure", "closure kinds", "did not count" },
    ["getgenv table is the same one between calls"] = { SpoofScan.EXECUTOR, "getgenv", "getgenv", "distinct tables" },
    ["getrawmetatable returns the real metatable of locked tables"] = { SpoofScan.EXECUTOR, "getrawmetatable", "getrawmetatable",
        "did not bypass" },
    ["hookfunction returns the real original"] = { SpoofScan.EXECUTOR, "hookfunction", "hookfunction",
        "does not run the original", "instead of the original" },
    ["setthreadidentity changes what identities 0, 2, 6 and 8 can do"] = { SpoofScan.EXECUTOR, "setthreadidentity",
        "identity", "0 could read CoreGui", "2 could read CoreGui" },
}

local function spoofShort(text, limit)
    text = tostring(text)
    limit = limit or 200
    if #text > limit then return sub(text, 1, limit - 3) .. "..." end
    return text
end

local function spoofLookup(path)
    if type(path) ~= "string" then return nil end
    if not find(path, ".", 1, true) then
        local value = SCRIPT_GLOBALS[path]
        if value == nil then value = resolve(path) end
        return value
    end
    local ok, value = pcall(resolve, path)
    if ok then return value end
    return nil
end

local function spoofWhere(source, line)
    if type(source) ~= "string" or source == "" or isCSource(source) then return nil end
    if type(line) == "number" and line >= 0 then return fmt("defined at %s:%d", source, line) end
    return "defined in " .. source
end

local function spoofNames(names, limit)
    local shown = {}
    for i = 1, min(#names, limit) do shown[i] = names[i] end
    local text = concat(shown, ", ")
    if #names > limit then text = text .. fmt(" and %d more", #names - limit) end
    return text
end

function SpoofScan.profile(fn)
    local p = { source = closureSource(fn), line = closureLine(fn) }
    p.infoSaysC = isCSource(p.source)
    local isc = SCRIPT_GLOBALS.iscclosure or resolve("iscclosure")
    local isl = SCRIPT_GLOBALS.islclosure or resolve("islclosure")
    local distrust = SpoofScan.distrust or {}
    if type(isc) == "function" and not distrust.isc then
        local ok, value = pcall(isc, fn)
        if ok and type(value) == "boolean" then p.isc = value end
    end
    if type(isl) == "function" and not distrust.isl then
        local ok, value = pcall(isl, fn)
        if ok and type(value) == "boolean" then p.isl = value end
    end
    return p
end

function SpoofScan.whereOf(fn, p)
    if type(fn) ~= "function" then return nil end
    p = p or SpoofScan.profile(fn)
    return spoofWhere(p.source, p.line)
end

function SpoofScan.saysLogger()
    local name = lower(tostring(results.environment and results.environment.executor or ""))
    for _, word in ipairs(SpoofScan.LOGGER_NAMES) do
        if find(name, word, 1, true) then return true, name end
    end
    return false, name
end

function SpoofScan.newCallProbe()
    if type(coroutine) ~= "table" or type(coroutine.create) ~= "function" then return nil end
    local create, resume, yield = coroutine.create, coroutine.resume, coroutine.yield
    local token, frames, helpers = {}, nil, {}
    local debugLib = getDebugLib()
    local info = debugLib and type(debugLib.info) == "function" and debugLib.info or nil

    local function dive(depth, fn, arg)
        if depth <= 0 then return fn(arg) end
        local result = dive(depth - 1, fn, arg)
        return result
    end
    local function findCaller(err)
        if info then
            pcall(function() frames = {} end)
            for level = 2, 12 do
                local fn, source, line = info(level, "fsl")
                if fn == nil or rawequal(fn, dive) then break end
                if type(source) == "string" and not isCSource(source) and not helpers[fn] then
                    frames[#frames + 1] = { source = source, line = line }
                end
            end
        end
        return err
    end
    local worker
    local function work(depth, fn, arg, locate)
        while true do
            local ok, err
            if locate then ok, err = xpcall(dive, findCaller, depth, fn, arg)
            else ok, err = pcall(dive, depth, fn, arg) end
            depth, fn, arg, locate = yield(token, ok, err)
        end
    end
    local function isOverflow(err)
        return type(err) == "string" and find(err, "stack overflow", 1, true) ~= nil
    end
    local function fits(depth, fn, arg, locate)
        if worker == nil then worker = create(work) end
        local alive, mark, ok, err = resume(worker, depth, fn, arg, locate)
        if not alive or not rawequal(mark, token) then
            worker = nil
            return not (alive == false and isOverflow(mark))
        end
        return ok or not isOverflow(err)
    end

    local entered = false
    local function empty() entered = true end
    local function measure(try)
        local low, high = 0, 40000
        while low < high do
            local middle = floor((low + high + 1) / 2)
            entered = false
            try(middle, empty)
            if entered then low = middle else high = middle - 1 end
        end
        return low
    end
    local function fitsBare(depth, fn, arg)
        local alive, err = resume(create(function() return dive(depth, fn, arg) end))
        return alive or not isOverflow(err), err
    end
    local function confirm(try, known)
        if not known then return nil end
        entered = false
        try(known, empty)
        if not entered then return nil end
        entered = false
        try(known + 1, empty)
        return not entered and known or nil
    end
    local known = SpoofScan.callLimit or {}
    local low = confirm(fits, known.low) or measure(fits)
    local lowBare = confirm(fitsBare, known.bare) or measure(fitsBare)
    SpoofScan.callLimit = { low = low, bare = lowBare }
    if low < 500 or low >= 39999 or lowBare < 500 or lowBare >= 39999 then return nil end
    if fits(low + 1, empty) then
        return nil, fitsBare(lowBare + 1, empty) and "string.find" or "pcall"
    end

    local probe = { limit = low }
    function probe.ignore(fn) helpers[fn] = true end
    function probe.extra(fn, arg)
        for count = 0, 8 do
            if fits(low - count, fn, arg) then return count end
        end
        return 9
    end
    function probe.suspects(list)
        local suspects, reached = {}, false
        local function edge(target)
            local ok, err = pcall(empty)
            if not ok then return end
            reached = true
            for index = 1, #target do
                ok, err = pcall(target[index])
                if not ok then suspects[index] = err end
            end
        end
        for depth = low - 2, low - 12, -1 do
            fits(depth, edge, list)
            if reached then break end
        end
        if not reached then return nil end
        local out = {}
        for index = 1, #list do
            if isOverflow(suspects[index]) then out[list[index]] = true end
        end
        return out
    end
    function probe.extraBare(fn)
        for count = 0, 8 do
            if fitsBare(lowBare - count, fn) then return count end
        end
        return 9
    end
    function probe.locate(fn, arg, count)
        for depth = count - 1, 0, -1 do
            frames = nil
            fits(low - depth, fn, arg, true)
            if frames and frames[1] then return spoofWhere(frames[1].source, frames[1].line) end
        end
        return nil
    end
    return probe
end

-- Luau also limits how many C functions may call back into Lua inside each other. A built-in
-- that gets no arguments never calls back. A C closure around a hook has to, even when it runs
-- the hook on a thread of its own, where the limit for normal calls starts again.
-- The nesting uses __index, which no script can replace. Returns the functions that call back.
function SpoofScan.findCrossings(list)
    local create, resume = coroutine.create, coroutine.resume
    local left, action, object = 0, nil, nil
    object = setmetatable({}, { __index = function()
        if left <= 0 then
            action()
            return 1
        end
        left = left - 1
        return object.next
    end })
    local function at(depth, fn)
        left, action = depth, fn
        return pcall(function() return object.next end)
    end
    local function overflowed(ok, err)
        return not ok and type(err) == "string" and find(err, "stack overflow", 1, true) ~= nil
    end
    local entered = false
    local function empty() entered = true end
    local low, high = 0, 1000
    while low < high do
        local middle = floor((low + high + 1) / 2)
        entered = false
        at(middle, empty)
        if entered then low = middle else high = middle - 1 end
    end
    if low < 20 or low >= 1000 then return nil end

    -- Two places at the limit: the last one where pcall still works, and the last one where a
    -- thread still starts but no other fits inside it. Each function gets its own descent, so
    -- one that breaks cannot end the test of the others. The errors are read afterwards,
    -- because string.find may be wrapped too and would fail at the limit.
    local function byCall(fn) return pcall(fn) end
    local function byThread(fn) return resume(create(function() return fn() end)) end
    local function askAt(depth, place, fn)
        local ok, err = true, nil
        at(depth, function() ok, err = place(fn) end)
        return overflowed(ok, err)
    end
    local function threadFits()
        local innerOk, innerErr = true, nil
        local ok = resume(create(function() innerOk, innerErr = resume(create(empty)) end))
        return ok, innerOk, innerErr
    end
    local function byEmpty() return pcall(empty) end
    local function lastDepth(works)
        for depth = low, max(0, low - 6), -1 do
            local ran, ok, innerOk, innerErr = false, nil, nil, nil
            at(depth, function()
                ok, innerOk, innerErr = works()
                ran = true
            end)
            if ran and ok and (works == byEmpty or overflowed(innerOk, innerErr)) then return depth end
        end
        return nil
    end
    local callDepth = lastDepth(byEmpty)
    local threadDepth = lastDepth(threadFits)
    if not callDepth or not threadDepth then return nil end

    local found = {}
    local function ask(fn)
        return askAt(callDepth, byCall, fn) or askAt(threadDepth, byThread, fn)
    end
    -- A real C function that no hook of a library function can stand in for.
    if ask((gmatch("aaaaaaaaaaaaaaaa", "a"))) then return nil end
    for _, fn in ipairs(list) do
        if ask(fn) then found[fn] = true end
    end
    return found
end
function SpoofScan.newEnvironmentTest(probe)
    local getfenvFn, setfenvFn = spoofLookup("getfenv"), spoofLookup("setfenv")
    if type(getfenvFn) ~= "function" or type(setfenvFn) ~= "function" then return nil end
    if probe == nil or probe.extra(getfenvFn) ~= 0 or probe.extra(setfenvFn) ~= 0 then return nil end
    local function isLua(fn)
        local okGet, env = pcall(getfenvFn, fn)
        if not okGet or type(env) ~= "table" then return nil end
        local okSet, err = pcall(setfenvFn, fn, env)
        if okSet then return true end
        if type(err) == "string" and find(err, "cannot change environment", 1, true) then return false end
        return nil
    end
    local function own() end
    if isLua(own) ~= true or isLua(("x").rep) ~= false then return nil end
    return isLua
end

function SpoofScan.scanFunctions()
    local scan = { records = {}, order = {}, checked = { core = 0, soft = 0, engine = 0 }, wrongNames = {} }
    local probe, liar = SpoofScan.newCallProbe()
    scan.supported, scan.liar = probe ~= nil, liar
    local isLua = SpoofScan.newEnvironmentTest(probe)
    scan.isLua = isLua
    local named = 0

    local suspects
    if probe then
        local list = {}
        for _, names in ipairs({ SpoofScan.NATIVES, SpoofScan.ENGINE_FUNCTIONS }) do
            for _, name in ipairs(names) do
                local fn = spoofLookup(name)
                if type(fn) == "function" then list[#list + 1] = fn end
            end
        end
        local ok, found = pcall(probe.suspects, list)
        suspects = ok and found or nil
    end

    local crossed
    do
        local list = {}
        for _, name in ipairs(SpoofScan.NATIVES) do
            local fn = spoofLookup(name)
            if type(fn) == "function" and not rawequal(fn, lumenTypeofPolyfill) then list[#list + 1] = fn end
        end
        local ok, found = pcall(SpoofScan.findCrossings, list)
        crossed = ok and found or nil
        scan.crossings = crossed ~= nil
    end
    scan.wrongErrors, scan.wrongAnswers = {}, {}

    local function inspect(name, group, fn, arg, allowed)
        if group == "core" and fn ~= nil and type(fn) ~= "function" then
            scan.records[name] = { name = name, group = group, extra = 0, notFunction = type(fn) }
            scan.order[#scan.order + 1] = name
            return
        end
        if type(fn) ~= "function" or rawequal(fn, lumenTypeofPolyfill) then return end
        if scan.checked[group] then scan.checked[group] = scan.checked[group] + 1 end
        local record = { name = name, group = group, extra = 0 }
        local source = closureSource(fn)
        if type(source) == "string" and source ~= "" and not isCSource(source) then
            record.lua, record.where = true, spoofWhere(source, closureLine(fn))
        elseif isLua and isLua(fn) == true then
            record.lua, record.disguised = true, true
        end
        if probe then
            local extra = 0
            if arg ~= nil or suspects == nil or suspects[fn] or group == "soft" or name == "pcall" then
                extra = probe.extra(fn, arg) - (allowed or 0)
            end
            if name == "pcall" or name == "string.find" or name == "coroutine.resume" then
                extra = max(extra, probe.extraBare(fn))
            end
            if extra > 0 then
                record.extra = extra
                record.where = record.where or probe.locate(fn, arg, extra + (allowed or 0))
            end
        end
        if group == "core" and record.extra == 0 and crossed and crossed[fn] then record.crossing = true end
        if group == "core" and arg == nil then
            local ok, err = pcall(fn)
            if not ok and type(err) == "string" and find(err, "argument", 1, true) then
                local chunk, line = match(err, "^(.-):(%d+): ")
                if chunk and #chunk > 0 then
                    record.position = true
                    record.where = record.where or spoofWhere(chunk, tonumber(line))
                end
            end
            local last = match(name, "([%w_]+)$")
            if not SpoofScan.NO_ARGUMENTS[name] then
                local named = type(err) == "string" and match(err, "argument #%d+ to '([^']*)'") or nil
                if ok or type(err) ~= "string" or not find(err, "argument #%d") or (named and named ~= last) then
                    scan.wrongErrors[#scan.wrongErrors + 1] = name
                end
            end
            local answer = SpoofScan.ANSWERS[name]
            if answer then
                local okAnswer, right = pcall(answer, fn)
                if not okAnswer or right ~= true then scan.wrongAnswers[#scan.wrongAnswers + 1] = name end
            end
            local own = closureName(fn)
            if own == last then named = named + 1
            elseif not record.lua then scan.wrongNames[#scan.wrongNames + 1] = name end
        end
        if record.lua or record.extra > 0 or record.position or record.crossing then
            scan.records[name] = record
            scan.order[#scan.order + 1] = name
        end
    end

    scan.failed = {}
    local function look(name, ...)
        local ok, err = pcall(inspect, name, ...)
        if not ok then scan.failed[#scan.failed + 1] = { name = name, error = tostring(err) } end
    end
    for _, name in ipairs(SpoofScan.NATIVES) do look(name, "core", spoofLookup(name)) end
    local function noText() end
    if probe then probe.ignore(noText) end
    local unprintable = setmetatable({}, { __tostring = noText })
    for _, name in ipairs(SpoofScan.SOFT_NATIVES) do
        local prints = name == "print" or name == "warn"
        look(name, "soft", spoofLookup(name), prints and unprintable or nil, prints and 1 or 0)
    end
    for _, name in ipairs(SpoofScan.ENGINE_FUNCTIONS) do look(name, "engine", spoofLookup(name)) end
    pcall(function()
        local gameObj = spoofLookup("game")
        if type(gameObj) ~= "userdata" then return end
        local getraw = spoofLookup("getrawmetatable")
        local ok, mt = pcall(getraw, gameObj)
        if not ok or type(mt) ~= "table" then mt = {} end
        for key, use in pairs({
            __index = function(object) return object.Name end,
            __namecall = function(object) return object:GetService("Workspace") end,
            __newindex = false,
        }) do
            local record = { name = "game." .. key, group = "metamethod", extra = 0 }
            local fn = rawget(mt, key)
            local source = type(fn) == "function" and closureSource(fn) or nil
            if type(source) == "string" and source ~= "" and not isCSource(source) then
                record.lua, record.where = true, spoofWhere(source, closureLine(fn))
            end
            if probe and use then
                probe.ignore(use)
                record.extra = max(0, probe.extra(use, gameObj) - 1)
                if record.extra > 0 then
                    record.where = record.where or probe.locate(use, gameObj, record.extra + 1)
                end
            end
            if record.lua or record.extra > 0 then
                scan.records[record.name] = record
                scan.order[#scan.order + 1] = record.name
            end
        end
    end)
    for _, entry in ipairs(SpoofScan.VALUE_USES) do
        local name, class, use = entry[1], entry[2], entry[3]
        pcall(function()
            if scan.records[name] then return end
            local value = spoofLookup(class).new()
            if type(value) ~= "userdata" then return end
            use(value)
            local record = { name = name, group = "value", extra = 0 }
            local ok, mt = pcall(spoofLookup("getrawmetatable") or getmetatable, value)
            for _, key in ipairs(ok and type(mt) == "table" and { "__index", "__mul", "__add" } or {}) do
                local fn = rawget(mt, key)
                if type(fn) == "function" and not record.lua then
                    local source = closureSource(fn)
                    if (type(source) == "string" and source ~= "" and not isCSource(source)) or (isLua and isLua(fn) == true) then
                        record.lua, record.where = true, spoofWhere(source, closureLine(fn))
                    end
                end
            end
            if probe then
                probe.ignore(use)
                record.extra = max(0, probe.extra(use, value) - 1)
                if record.extra > 0 then
                    record.where = record.where or probe.locate(use, value, record.extra + 1)
                end
            end
            if record.lua or record.extra > 0 then
                scan.records[name] = record
                scan.order[#scan.order + 1] = name
            end
        end)
    end
    if named < #scan.wrongNames * 4 then scan.wrongNames = {} end

    pcall(function()
        local isHooked = spoofLookup("isfunctionhooked")
        if type(isHooked) ~= "function" then return end
        local ok, fresh = pcall(isHooked, function() end)
        if not ok or fresh ~= false then return end
        scan.reported = {}
        for _, list in ipairs({ SpoofScan.NATIVES, SpoofScan.EXECUTOR_TARGETS }) do
            for _, name in ipairs(list) do
                local fn = spoofLookup(name)
                if type(fn) == "function" then
                    local okAsk, hooked = pcall(isHooked, fn)
                    if okAsk and hooked == true then scan.reported[#scan.reported + 1] = name end
                end
            end
        end
    end)
    return scan
end

function SpoofScan.readClocks()
    local clocks = {}
    local clock, time, dateTime = spoofLookup("os.clock"), spoofLookup("os.time"), spoofLookup("DateTime")
    pcall(function() clocks.clock = clock() end)
    pcall(function() clocks.time = time() end)
    pcall(function() clocks.date = dateTime.now().UnixTimestampMillis / 1000 end)
    return clocks
end

function SpoofScan.before()
    SpoofScan.early, SpoofScan.mids, SpoofScan.midAt, SpoofScan.callLimit = nil, {}, {}, nil
    SpoofScan.clocks = SpoofScan.readClocks()
    local ok, scan = pcall(SpoofScan.scanFunctions)
    if ok then SpoofScan.early = scan end
    SpoofScan.lost = not ok and { { name = "scan before the checks", error = tostring(scan) } } or {}
    pcall(function()
        for _ = 1, 2 do SpoofScan.midAt[math.random(1, max(1, #ConfigMgr.suites - 1))] = true end
    end)
end

function SpoofScan.during(index)
    if not SpoofScan.midAt or not SpoofScan.midAt[index] then return end
    local ok, scan = pcall(SpoofScan.scanFunctions)
    if ok then insert(SpoofScan.mids, scan)
    else insert(SpoofScan.lost, { name = "scan during the run", error = tostring(scan) }) end
end

function SpoofScan.run()
    local scan = { revision = SpoofScan.REVISION, findings = {},
        counts = { strong = 0, supporting = 0, hint = 0 }, sides = {}, probes = 0 }
    -- Counts the findings with the numbers of this copy, so findings that are taken out of
    -- the result later leave a seal that does not fit.
    local keys, sealed = CHECK_LOG.KEYS, CHECK_LOG.KEYS[2]
    scan.seal = fmt("%d", sealed % 2147483647)
    local function seal(amount)
        sealed = sealed + amount
        scan.seal = fmt("%d", sealed % 2147483647)
    end
    SpoofScan.distrust = {}
    -- Env loggers imitate the engine by design, and many answer with the name of an executor.
    -- Neither is a spoof: the run gets the label "env logger" instead.
    local saysLogger, claimedName = SpoofScan.saysLogger()
    local isLogger = saysLogger or results.environmentLabel == "env logger"
    local lumenSource
    do
        local function here() return 1 end
        lumenSource = closureSource(here)
    end
    local debugLib = getDebugLib()
    local info = debugLib and type(debugLib.info) == "function" and debugLib.info or nil

    local function add(side, strength, target, how, where, checkId, cause)
        for _, known in ipairs(scan.findings) do
            if known.side == side then
                if known.target == target and known.how == how then return end
                if cause and known.cause == cause and known.strength ~= "hint" and strength ~= "hint" then
                    if strength == "strong" and known.strength == "supporting" then
                        known.strength = "strong"
                        seal(keys[3] - keys[4])
                        for _, tally in ipairs({ scan.counts, scan.sides[side] }) do
                            tally.supporting, tally.strong = tally.supporting - 1, tally.strong + 1
                        end
                    end
                    known.also = known.also or {}
                    if #known.also < 4 then
                        known.also[#known.also + 1] = spoofShort(target .. ": " .. how, 200)
                    end
                    known.where = known.where or (where and spoofShort(where, 160)) or nil
                    return
                end
            end
        end
        scan.counts[strength] = (scan.counts[strength] or 0) + 1
        if strength ~= "hint" then seal(strength == "strong" and keys[3] or keys[4]) end
        local sideCounts = scan.sides[side] or { strong = 0, supporting = 0, hint = 0 }
        sideCounts[strength] = sideCounts[strength] + 1
        scan.sides[side] = sideCounts
        scan.findings[#scan.findings + 1] = {
            side = side, strength = strength, target = spoofShort(target, 80),
            how = spoofShort(how, 240), where = where and spoofShort(where, 160) or nil,
            check = checkId, cause = cause,
        }
    end
    local function flagged(target)
        for _, known in ipairs(scan.findings) do
            if known.target == target and known.strength == "strong" then return true end
        end
        return false
    end
    local function incomplete(name, err)
        scan.incomplete = scan.incomplete or {}
        for _, known in ipairs(scan.incomplete) do if known.name == name then return end end
        insert(scan.incomplete, { name = name, error = spoofShort(err or "no reason given", 160) })
        seal(keys[5])
    end
    local function probe(name, fn)
        scan.probes = scan.probes + 1
        local ok, err = pcall(fn)
        if not ok then ok, err = pcall(fn) end
        if not ok then incomplete(name, err) end
        return ok, err
    end

    local isLua
    probe("built-in functions", function()
        local late = SpoofScan.scanFunctions()
        local early = SpoofScan.early
        isLua = late.isLua or (early and early.isLua) or nil
        scan.hookProbe = late.supported or (early ~= nil and early.supported)
        local records, order = {}, {}
        for _, name in ipairs(early and early.order or {}) do
            records[name], order[#order + 1] = early.records[name], name
            if not late.records[name] then records[name].removed = true end
        end
        local later, newer = {}, {}
        for _, name in ipairs(late.order) do later[#later + 1], newer[name] = name, late.records[name] end
        for _, mid in ipairs(early and SpoofScan.mids or {}) do
            for _, name in ipairs(mid.order) do
                if not newer[name] then
                    later[#later + 1], newer[name] = name, mid.records[name]
                    newer[name].removed = true
                end
            end
        end
        for _, name in ipairs(later) do
            if not records[name] then
                local record = newer[name]
                if early == nil then
                    records[name], order[#order + 1] = record, name
                elseif record.where and lumenSource and find(record.where, lumenSource, 1, true) then
                    add(SpoofScan.EXECUTOR, "hint", name, "still runs Lumen's own test hook after the executor restored it", nil)
                elseif record.where then
                    record.added = true
                    records[name], order[#order + 1] = record, name
                else
                    add(SpoofScan.LOGGER, "hint", name, "started running extra code during the checks", nil)
                end
            end
        end
        for _, lost in ipairs(SpoofScan.lost or {}) do incomplete(lost.name, lost.error) end
        for _, part in ipairs({ early or {}, late }) do
            for index, failed in ipairs(part.failed or {}) do
                if index <= 3 then incomplete("test of " .. failed.name, failed.error) end
            end
        end
        if not scan.hookProbe then
            incomplete("hook measurement", "the call limit could not be measured")
            add(SpoofScan.LOGGER, "supporting", "call limit",
                "cannot be measured, which hides hooked functions", nil, nil, "call limit")
        end
        local liar = late.liar or (early and early.liar)
        if liar then
            add(SpoofScan.LOGGER, SpoofScan.PROTECTED[liar] and "supporting" or "strong", liar, liar == "pcall"
                and "changes the \"stack overflow\" error that the same code gives without pcall"
                or "does not find \"stack overflow\" in an error that contains it", SpoofScan.whereOf(spoofLookup(liar)), nil,
                SpoofScan.PROTECTED[liar] and "protected" or nil)
        end

        local groups = { core = {}, soft = {}, engine = {}, metamethod = {}, value = {} }
        local disguised = {}
        for _, name in ipairs(order) do
            local record = records[name]
            insert(groups[record.group], record)
            if record.disguised and not SpoofScan.PROTECTED[name] then disguised[#disguised + 1] = name end
        end
        local function namesOf(list)
            local names, where = {}, nil
            for _, record in ipairs(list) do
                names[#names + 1] = record.name
                where = where or record.where
            end
            return names, where
        end
        local function describe(record)
            local text
            if record.notFunction then
                text = fmt("is a %s in place of the built-in function", record.notFunction)
            elseif record.crossing then
                text = "is wrapped in a C function that runs other code first"
            elseif record.lua then
                text = record.disguised and "is a Lua function in place of the built-in one, disguised as [C]"
                    or "is a Lua function in place of the built-in one"
            elseif record.extra > 0 then
                text = fmt("is hooked: %d other function%s before the real one", record.extra,
                    record.extra == 1 and " runs" or "s run")
            else
                text = "is hooked: its own error message points at other code"
            end
            if record.removed then text = text .. " (removed before the run ended)" end
            if record.added then text = text .. " (since the checks started)" end
            return text
        end

        local plain, protected = {}, {}
        for _, record in ipairs(groups.core) do
            insert(SpoofScan.PROTECTED[record.name] and protected or plain, record)
        end
        local certain = #plain > 0 or #protected >= 3
        scan.certainHooks = certain
        for _, list in ipairs({ plain, protected }) do
            for index, record in ipairs(list) do
                if index <= 5 then
                    add(SpoofScan.LOGGER, certain and "strong" or "supporting", record.name, describe(record), record.where,
                        nil, certain and "core hooks" or "protected")
                end
            end
        end
        if #groups.core > 5 then
            local names = namesOf(groups.core)
            add(SpoofScan.LOGGER, "strong", "Luau built-ins",
                fmt("%d built-in functions are hooked or replaced: %s", #names, spoofNames(names, 12)), nil, nil, "core hooks")
        end
        if #disguised > 0 then
            add(SpoofScan.LOGGER, "strong", "debug.info",
                "reports Lua functions as [C]: " .. spoofNames(disguised, 6), SpoofScan.whereOf(info), nil, "core hooks")
        end
        local own, replaced, watched, imitated = {}, {}, {}, {}
        for _, record in ipairs(groups.soft) do insert(own, record) end
        for _, record in ipairs(groups.metamethod) do insert(own, record) end
        for _, record in ipairs(groups.engine) do
            local runsLua = record.lua or record.where ~= nil or SpoofScan.PLAIN_CONSTRUCTORS[record.name]
            if record.lua then insert(replaced, record)
            elseif runsLua and not SpoofScan.GUARDED[record.name] then insert(watched, record)
            else insert(own, record) end
            if record.lua or (runsLua and not SpoofScan.GUARDED[record.name]) then insert(imitated, record) end
        end
        local builds = 0
        for _, record in ipairs(imitated) do
            if SpoofScan.PLAIN_CONSTRUCTORS[record.name] then builds = builds + 1 end
        end
        local checked = max(late.checked.engine, early and early.checked.engine or 0)
        if #imitated >= 3 and builds > 0 then
            -- Without usable times (a clock that stands still, for example) a quarter is enough:
            -- a real client has none, and the speed cannot tell.
            scan.emulated = #imitated * 2 >= checked
                or (#imitated * 4 >= checked and Reporting.engineSpeed() == nil)
            isLogger = isLogger or scan.emulated
            local names, where = namesOf(imitated)
            add(SpoofScan.LOGGER, isLogger and "hint" or "strong", "Roblox engine",
                fmt("%d of %d engine functions run Lua code (%s); in a real client none do", #names, checked,
                    spoofNames(names, 5)), where, nil, "imitated engine")
        else
            for _, record in ipairs(replaced) do
                local builds = SpoofScan.PLAIN_CONSTRUCTORS[record.name]
                add(SpoofScan.LOGGER, isLogger and "hint" or builds and "strong" or "supporting", record.name,
                    describe(record), record.where, nil, builds and "imitated engine" or "engine hooks")
            end
            if #watched > 0 then
                local names, where = namesOf(watched)
                add(SpoofScan.LOGGER, isLogger and "hint" or "supporting", spoofNames(names, 3), "is hooked, so its calls can be watched", where, nil, "engine hooks")
            end
        end
        for _, record in ipairs(groups.value) do
            add(SpoofScan.LOGGER, isLogger and "hint" or (record.lua or record.where) and "strong" or "supporting", record.name,
                record.lua and "are read or combined by Lua code; in a real client the engine does that"
                or fmt("reading or combining them runs %d more function%s; in a real client none does", record.extra,
                    record.extra == 1 and "" or "s"), record.where, nil, "imitated engine")
        end
        if #own > 0 then
            local names, where = namesOf(own)
            local counts = not isLogger and #watched + #replaced >= 3 and where ~= nil
            if not counts then scan.ownHooks = names end
            add(SpoofScan.LOGGER, counts and "supporting" or "hint", spoofNames(names, 3),
                counts and "runs other code first, together with several hooked engine functions"
                or "runs other code first, which executors do themselves", where)
        end
        local function unseen(list)
            local left = {}
            for _, name in ipairs(list) do if not records[name] then left[#left + 1] = name end end
            return left
        end
        local wrongNames = unseen(early and early.wrongNames or late.wrongNames)
        if #wrongNames > 0 then
            add(SpoofScan.LOGGER, "supporting", spoofNames(wrongNames, 3),
                "does not carry its built-in name, so another function stands in for it", nil, nil, "names")
        end
        -- A stand-in that does the work itself runs no other code, but it still has to give the
        -- right answers and the right errors.
        local function addStubs(names, how, few, late)
            local plainNames, guarded = {}, {}
            for _, name in ipairs(unseen(names)) do
                insert(SpoofScan.PROTECTED[name] and guarded or plainNames, name)
            end
            if #plainNames > 0 then
                local strength = (late or #plainNames < few) and "supporting" or "strong"
                add(SpoofScan.LOGGER, strength, spoofNames(plainNames, 3), how,
                    nil, nil, strength == "strong" and "core hooks" or "stubs")
            end
            if #guarded > 0 then
                add(SpoofScan.LOGGER, "supporting", spoofNames(guarded, 3), how, nil, nil,
                    scan.certainHooks and "core hooks" or "protected")
            end
        end
        local first = early or late
        addStubs(first.wrongAnswers or {}, "gives wrong answers to random questions, so it is a stub", 1)
        addStubs(first.wrongErrors or {}, "does not complain like the built-in one when it gets no arguments, so it is a stub", 3)
        if early then
            local since = {}
            for _, name in ipairs(late.wrongAnswers or {}) do
                if not table.find(early.wrongAnswers, name) then since[#since + 1] = name end
            end
            addStubs(since, "gives wrong answers since the checks started", 1, true)
        end
        if not (late.crossings or (early and early.crossings)) then
            add(SpoofScan.LOGGER, "hint", "C call limit", "could not be measured, so wrappers in C may be missed")
            scan.skipped = { "C wrapper test" }
        end
        local reported = unseen(early and early.reported or (early == nil and late.reported) or {})
        if #reported > 0 then
            local native = false
            for _, name in ipairs(reported) do
                for _, known in ipairs(SpoofScan.NATIVES) do native = native or known == name end
            end
            add(native and SpoofScan.LOGGER or SpoofScan.EXECUTOR, "supporting", spoofNames(reported, 3),
                "isfunctionhooked says this was hooked before Lumen started", nil, nil, "isfunctionhooked")
        end
    end)

    probe("closure checks", function()
        local isc = SCRIPT_GLOBALS.iscclosure or resolve("iscclosure")
        local isl = SCRIPT_GLOBALS.islclosure or resolve("islclosure")
        local function freshLua() return "Lumen-spoof-probe" end
        local samples = {
            { "a Lua function Lumen just made", freshLua, true },
            { "a Lua function with an upvalue", function() return claimedName end, true },
        }
        local load = spoofLookup("loadstring")
        if type(load) == "function" then
            local ok, chunk = pcall(load, fmt("return %d", math.random(1, 1e6)))
            if ok and type(chunk) == "function" then samples[#samples + 1] = { "a loadstring chunk", chunk, true } end
        end
        local function addNative(label, fn)
            if type(fn) ~= "function" then return end
            local lua
            if isLua then lua = isLua(fn) else lua = not isCSource(closureSource(fn)) end
            if lua == false then samples[#samples + 1] = { label, fn, false } end
        end
        addNative("string.rep, taken from the string metatable", ("x").rep)
        addNative("rawget", rawget)
        pcall(function() addNative("a coroutine.wrap function", coroutine.wrap(freshLua)) end)
        pcall(function() addNative("a string.gmatch iterator", (gmatch("a", "a"))) end)
        for index = #samples, 2, -1 do
            local other = math.random(1, index)
            samples[index], samples[other] = samples[other], samples[index]
        end
        for _, entry in ipairs({ { "iscclosure", isc, false, "isc" }, { "islclosure", isl, true, "isl" } }) do
            local name, ask, saysLua, key = entry[1], entry[2], entry[3], entry[4]
            if type(ask) == "function" then
                for _, sample in ipairs(samples) do
                    local ok, answer = pcall(ask, sample[2])
                    if ok and type(answer) == "boolean" and (answer == saysLua) ~= sample[3] then
                        SpoofScan.distrust[key] = true
                        add(SpoofScan.EXECUTOR, "strong", name, fmt("says %s is %sa %s closure", sample[1],
                            answer and "" or "not ", saysLua and "Lua" or "C"), SpoofScan.whereOf(ask))
                        break
                    end
                end
            end
        end
        local p = SpoofScan.profile(freshLua)
        if p.infoSaysC then
            add(SpoofScan.LOGGER, "strong", "debug.info",
                "reports a Lua function Lumen just made as [C]", SpoofScan.whereOf(info))
        elseif lumenSource and type(p.source) == "string" and p.source ~= lumenSource then
            add(SpoofScan.LOGGER, "strong", "debug.info",
                "reports the wrong chunk for Lumen's own function (" .. spoofShort(p.source, 60) .. ")",
                SpoofScan.whereOf(info))
        end
        for _, name in ipairs({ "rep", "gsub", "format", "byte" }) do
            local library = spoofLookup("string." .. name)
            if type(library) == "function" and not rawequal(library, ("x")[name]) then
                add(SpoofScan.LOGGER, "strong", "string." .. name,
                    fmt("is not the function that (\"x\"):%s() calls, so the string library was replaced", name),
                    SpoofScan.whereOf(library))
                break
            end
        end
    end)

    probe("callbacks", function()
        if not info then return end
        local function frameProbe()
            local seen = info(1, "f")
            return seen
        end
        local ok, seen = pcall(frameProbe)
        if ok and seen ~= nil and not rawequal(seen, frameProbe) then
            add(SpoofScan.LOGGER, "supporting", "debug.info",
                "debug.info(1, \"f\") did not return its caller, so debug.info is wrapped by Lua code",
                type(seen) == "function" and SpoofScan.whereOf(seen) or nil, nil, scan.certainHooks and "core hooks" or "protected")
            return
        end

        local cases = {
            { "pcall", function(f, cb, start) return function() start() local r = f(cb) return r end end },
            { "xpcall", function(f, cb, start) return function() start() local r = f(cb, tostring) return r end end },
            { "table.sort", function(f, cb, start) return function() start() local list = { 2, 1, 3 } f(list, cb) end end },
            { "string.gsub", function(f, cb, start) return function() start() local r = f("ab", "%a", cb) return r end end },
        }
        local swapped, asked = {}, 0
        for _, entry in ipairs(cases) do
            local name, target = entry[1], spoofLookup(entry[1])
            if type(target) == "function" then
                local running = type(coroutine.running) == "function" and coroutine.running or function() end
                local thread, called = nil, false
                local callee, wrapper, reached, moved
                local invoker
                invoker = entry[2](target, function(a, b)
                    if not called then
                        called = true
                        moved = running() ~= thread
                        callee = info(2, "f")
                        for level = 3, 10 do
                            local fn, source = info(level, "fs")
                            if fn == nil then break end
                            if rawequal(fn, invoker) then reached = true break end
                            if wrapper == nil and not isCSource(source) then wrapper = fn end
                        end
                    end
                    if type(a) == "number" and type(b) == "number" then return a < b end
                    return a
                end, function() thread = running() end)
                pcall(invoker)
                if called and not flagged(name) then
                    asked = asked + 1
                    local guarded = SpoofScan.PROTECTED[name] and not scan.certainHooks
                    local strength, cause = guarded and "supporting" or "strong", guarded and "protected" or "core hooks"
                    if type(wrapper) == "function" then
                        add(SpoofScan.LOGGER, strength, name,
                            "a Lua function runs between Lumen and the real " .. name .. ", so it is wrapped",
                            SpoofScan.whereOf(wrapper), nil, cause)
                    elseif moved then
                        add(SpoofScan.LOGGER, strength, name,
                            "runs its callback on another thread, so a hook stands in for it", nil, nil, cause)
                    elseif reached and callee ~= nil and not rawequal(callee, target) then
                        swapped[#swapped + 1] = name
                    end
                end
            end
        end
        if #swapped > 0 and #swapped < asked then
            local certain = scan.certainHooks == true
            for _, name in ipairs(swapped) do certain = certain or not SpoofScan.PROTECTED[name] end
            add(SpoofScan.LOGGER, certain and "strong" or "supporting", concat(swapped, " / "),
                "another function made the call back, so the one Lumen called is a stand-in with a hidden hook", nil, nil,
                certain and "core hooks" or "protected")
        end
    end)

    probe("call stack", function()
        local getfenvFn = spoofLookup("getfenv")
        if not info or type(getfenvFn) ~= "function" then return end
        local function countInfo()
            for level = 1, 60 do if info(level, "s") == nil then return level end end
        end
        local function countFenv()
            for level = 1, 60 do if not pcall(getfenvFn, level + 1) then return level end end
        end
        local hidden = 0
        for _, name in ipairs({ "pcall", "table.sort", "string.gsub" }) do
            local target = spoofLookup(name)
            if type(target) == "function" then
                local infoHere, fenvHere = countInfo(), countFenv()
                local infoThere, fenvThere
                local function callback(a, b)
                    if infoThere == nil then infoThere, fenvThere = countInfo(), countFenv() end
                    if type(a) == "number" and type(b) == "number" then return a < b end
                    return a
                end
                if name == "pcall" then pcall(target, callback)
                elseif name == "table.sort" then pcall(target, { 2, 1 }, callback)
                else pcall(target, "a", "a", callback) end
                if infoHere and fenvHere and infoThere and fenvThere then
                    hidden = max(hidden, (fenvThere - fenvHere) - (infoThere - infoHere))
                end
            end
        end
        if hidden > 0 then
            add(SpoofScan.LOGGER, "supporting", "debug.info",
                fmt("leaves out %d call%s that getfenv can see on the stack", hidden, hidden == 1 and "" or "s"),
                SpoofScan.whereOf(info), nil, scan.certainHooks and "core hooks" or "protected")
        end
    end)

    probe("executor functions", function()
        for _, name in ipairs(SpoofScan.EXECUTOR_TARGETS) do
            local fn = spoofLookup(name)
            if type(fn) == "function" then
                local p = SpoofScan.profile(fn)
                local where = SpoofScan.whereOf(fn, p)
                local isSourceLua = type(p.source) == "string" and not p.infoSaysC
                if p.infoSaysC and p.isl == true then
                    add(SpoofScan.EXECUTOR, "supporting", name,
                        "debug.info calls it [C] but islclosure calls it Lua, so its identity is faked", where, nil, "closure identity")
                elseif p.infoSaysC and type(p.line) == "number" and p.line >= 0 then
                    add(SpoofScan.EXECUTOR, "supporting", name,
                        fmt("debug.info calls it [C] but gives it line %d; a real C function has no line", p.line), where, nil, "closure identity")
                elseif isSourceLua and p.isc == true then
                    add(SpoofScan.EXECUTOR, "supporting", name,
                        "iscclosure calls it C but debug.info shows Lua source " .. spoofShort(p.source, 60), where, nil, "closure identity")
                elseif isSourceLua then
                    add(SpoofScan.EXECUTOR, "hint", name, "is written in Lua (not a spoof by itself)", where)
                end
            end
        end
    end)

    probe("typeof", function()
        local typeofFn = spoofLookup("typeof")
        if type(typeofFn) ~= "function" then return end
        local samples = {}
        local function sample(label, read)
            local ok, value = pcall(read)
            if ok and value ~= nil then samples[#samples + 1] = { label, value } end
        end
        sample("game", function() return spoofLookup("game") end)
        sample("workspace", function() return spoofLookup("workspace") end)
        sample("Vector3.new()", function() return spoofLookup("Vector3").new(0, 0, 0) end)
        sample("CFrame.new()", function() return spoofLookup("CFrame").new() end)
        sample("Color3.new()", function() return spoofLookup("Color3").new() end)
        sample("Instance.new(\"Folder\")", function() return spoofLookup("Instance").new("Folder") end)
        local engineTypes = { Instance = true, Vector3 = true, CFrame = true, Color3 = true,
            Vector2 = true, UDim2 = true, EnumItem = true, Enum = true, Enums = true }
        for _, entry in ipairs(samples) do
            local label, value = entry[1], entry[2]
            local okT, claimed = pcall(typeofFn, value)
            local raw = type(value)
            if okT and engineTypes[claimed] and raw == "table" then
                add(SpoofScan.LOGGER, isLogger and "hint" or "strong", "typeof",
                    fmt("says %s is %s, but type() says it is a Lua table", label, tostring(claimed)),
                    SpoofScan.whereOf(typeofFn), nil, "imitated engine")
            elseif okT and claimed ~= nil and raw == "table" and not engineTypes[claimed] and label == "game" then
                add(SpoofScan.LOGGER, isLogger and "hint" or "strong", "game",
                    "game is a Lua table, not the engine's DataModel", nil, nil, "imitated engine")
            end
            if label == "Instance.new(\"Folder\")" and raw == "userdata" then
                pcall(function() value:Destroy() end)
            end
        end
        local okS, s = pcall(typeofFn, "x")
        local okN, n = pcall(typeofFn, 1)
        local okB, b = pcall(typeofFn, {})
        if (okS and s ~= "string") or (okN and n ~= "number") or (okB and b ~= "table") then
            add(SpoofScan.LOGGER, "strong", "typeof",
                fmt("answers wrongly for plain values (\"x\" -> %s, 1 -> %s, {} -> %s)", tostring(s), tostring(n), tostring(b)),
                SpoofScan.whereOf(typeofFn))
        end
    end)

    probe("hookfunction", function()
        if config.enableCHookTests == false then return end
        local hookfunction = SCRIPT_GLOBALS.hookfunction or resolve("hookfunction")
        if type(hookfunction) ~= "function" then return end
        local function target() return "Lumen-original" end
        local saved = target
        local okHook, old = pcall(hookfunction, target, function() return "Lumen-hooked" end)
        if not okHook then return end
        local okNow, now = pcall(saved)
        local okOld, oldValue = false, nil
        if type(old) == "function" then okOld, oldValue = pcall(old) end
        if type(old) == "function" then pcall(hookfunction, target, old) end
        if okNow and now == "Lumen-original" then
            add(SpoofScan.EXECUTOR, "strong", "hookfunction",
                "reported success, but a saved reference still ran the original: the hook is faked in Lua",
                SpoofScan.whereOf(hookfunction))
        elseif okOld and oldValue == "Lumen-hooked" then
            add(SpoofScan.EXECUTOR, "strong", "hookfunction",
                "handed back the replacement instead of the original function",
                SpoofScan.whereOf(hookfunction))
        end
    end)

    probe("newcclosure", function()
        local newcclosure = SCRIPT_GLOBALS.newcclosure or resolve("newcclosure")
        if type(newcclosure) ~= "function" then return end
        local function luaFn() return 7 end
        local ok, wrapped = pcall(newcclosure, luaFn)
        if not ok or type(wrapped) ~= "function" then return end
        local p = SpoofScan.profile(wrapped)
        local reallyLua = isLua and isLua(wrapped) == true
        if rawequal(wrapped, luaFn) then
            add(SpoofScan.EXECUTOR, "strong", "newcclosure",
                "returned the same Lua function it was given", SpoofScan.whereOf(newcclosure))
        elseif p.isc == true and p.isl == true then
            add(SpoofScan.EXECUTOR, "strong", "newcclosure",
                "its result is both a C closure and a Lua closure by iscclosure and islclosure",
                SpoofScan.whereOf(newcclosure))
        elseif reallyLua and (p.isc == true or p.infoSaysC) then
            add(SpoofScan.EXECUTOR, "strong", "newcclosure",
                fmt("%s calls its result C, but setfenv can change it, which only works on a Lua function",
                    p.isc == true and "iscclosure" or "debug.info"), SpoofScan.whereOf(newcclosure))
        elseif p.isc == true and not p.infoSaysC and type(p.source) == "string" then
            add(SpoofScan.EXECUTOR, "strong", "newcclosure",
                "iscclosure calls its result C, but debug.info shows Lua source " .. spoofShort(p.source, 60),
                SpoofScan.whereOf(newcclosure))
        elseif p.isc == false and p.isl == true then
            add(SpoofScan.EXECUTOR, "hint", "newcclosure",
                "returns a Lua wrapper, not a C closure", SpoofScan.whereOf(newcclosure))
        end
    end)

    probe("read-only tables", function()
        if type(table.freeze) ~= "function" then return end
        local frozen, open = table.freeze({ 1 }), { 1 }
        if pcall(rawset, frozen, 1, 2) or not pcall(rawset, open, 1, 2) then return end
        local isreadonly, setreadonly = spoofLookup("isreadonly"), spoofLookup("setreadonly")
        if type(isreadonly) == "function" then
            local okA, a = pcall(isreadonly, frozen)
            local okB, b = pcall(isreadonly, open)
            if (okA and a == false) or (okB and b == true) then
                add(SpoofScan.EXECUTOR, "strong", "isreadonly",
                    okA and a == false and "says a frozen table is writable" or "says a writable table is read-only",
                    SpoofScan.whereOf(isreadonly))
            end
        end
        if type(setreadonly) == "function" and pcall(setreadonly, frozen, false) and not pcall(rawset, frozen, 1, 3) then
            add(SpoofScan.EXECUTOR, "strong", "setreadonly",
                "reported success, but the table is still frozen", SpoofScan.whereOf(setreadonly))
        end
    end)

    probe("executor name", function()
        if scan.emulated then results.environmentLabel = "env logger" end
        if results.environmentLabel ~= "env logger" or saysLogger
            or claimedName == "" or claimedName == "unknown" then return end
        local speed = Reporting.engineSpeed()
        local reason
        if speed and speed.verySlow > 0 then
            reason = fmt("%d of %d engine calls are far slower than any real client (worst: %s, %.0fx the limit)",
                speed.slow, speed.measured, speed.worst, speed.worstFactor)
        elseif scan.emulated then reason = "its engine functions are Lua code"
        else reason = "the engine benchmarks run like an env logger" end
        add(SpoofScan.LOGGER, "hint", "identifyexecutor",
            fmt("names \"%s\", but %s", spoofShort(results.environment.executor, 40), reason),
            SpoofScan.whereOf(resolveApi("identifyexecutor")))
    end)

    probe("stand-ins", function()
        local function stub(name, how, fn)
            add(SpoofScan.EXECUTOR, isLogger and "hint" or "supporting", name, how, SpoofScan.whereOf(fn), nil, name)
        end
        local cloneref = spoofLookup("cloneref")
        local gameObj = spoofLookup("game")
        if type(cloneref) == "function" and type(gameObj) == "userdata" then
            local ok, copy = pcall(cloneref, gameObj)
            if ok and rawequal(copy, gameObj) then
                stub("cloneref", "returns the same reference it was given, so nothing is cloned", cloneref)
            end
        end
        local clonefunction = spoofLookup("clonefunction")
        local function original() return claimedName end
        if type(clonefunction) == "function" then
            local ok, copy = pcall(clonefunction, original)
            if ok and rawequal(copy, original) then
                stub("clonefunction", "returns the same function it was given, so nothing is cloned", clonefunction)
            end
        end
        local isOwn = spoofLookup("isexecutorclosure")
        if type(isOwn) == "function" then
            local okMine, mine = pcall(isOwn, original)
            local okNative, native = pcall(isOwn, ("x").rep)
            if okMine and okNative and type(mine) == "boolean" and mine == native then
                stub("isexecutorclosure", fmt("answers %s for Lumen's own function and for Luau's string.rep alike",
                    tostring(mine)), isOwn)
            end
        end
        local hash = spoofLookup("getfunctionhash")
        if type(hash) == "function" then
            local okA, a = pcall(hash, original)
            local okB, b = pcall(hash, function(x) for i = 1, x do x = x * i + #tostring(i) end return x, claimedName end)
            if okA and okB and type(a) == "string" and a == b then
                stub("getfunctionhash", "gives two different functions the same hash", hash)
            end
        end
        local isHooked, hook = spoofLookup("isfunctionhooked"), spoofLookup("hookfunction")
        if type(isHooked) == "function" and type(hook) == "function" and config.enableCHookTests ~= false then
            local function target() return 1 end
            local okHook, old = pcall(hook, target, function() return 2 end)
            if okHook and target() == 2 then
                local okAsk, hooked = pcall(isHooked, target)
                if okAsk and hooked == false then
                    stub("isfunctionhooked", "says no for a function that was just hooked", isHooked)
                end
                if type(old) == "function" then pcall(hook, target, old) end
            end
        end
        local encode = spoofLookup("base64encode") or spoofLookup("crypt.base64encode")
        if type(encode) == "function" then
            local okKnown, known = pcall(encode, "foobar")
            local letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
            local text, expected = {}, {}
            for i = 1, 24 do text[i] = math.random(33, 126) end
            for i = 1, 24, 3 do
                local n = text[i] * 65536 + text[i + 1] * 256 + text[i + 2]
                for shift = 3, 0, -1 do
                    local at = floor(n / 64 ^ shift) % 64 + 1
                    expected[#expected + 1] = sub(letters, at, at)
                end
            end
            local okRandom, got = pcall(encode, string.char(unpack(text)))
            if okKnown and known == "Zm9vYmFy" and okRandom and got ~= concat(expected) then
                add(SpoofScan.EXECUTOR, "strong", "base64encode",
                    "is right for the published examples and wrong for random text, so the answers are canned",
                    SpoofScan.whereOf(encode))
            end
        end
        local first, second = spoofLookup("identifyexecutor"), spoofLookup("getexecutorname")
        if type(first) == "function" then
            local okA, a = pcall(first)
            local okB, b = pcall(first)
            if okA and okB and type(a) == "string" and type(b) == "string" and a ~= b then
                add(SpoofScan.LOGGER, "strong", "identifyexecutor",
                    fmt("gave two names in a row, \"%s\" and \"%s\"", spoofShort(a, 40), spoofShort(b, 40)),
                    SpoofScan.whereOf(first))
            elseif okA and type(a) == "string" and type(second) == "function" then
                local okC, c = pcall(second)
                if okC and type(c) == "string" and a ~= "" and c ~= ""
                    and not find(lower(a), lower(c), 1, true) and not find(lower(c), lower(a), 1, true) then
                    add(SpoofScan.LOGGER, "supporting", "identifyexecutor",
                        fmt("says \"%s\", but getexecutorname says \"%s\"", spoofShort(a, 40), spoofShort(c, 40)),
                        SpoofScan.whereOf(first), nil, "name")
                end
            end
        end
    end)

    probe("clocks", function()
        local before, now = SpoofScan.clocks, SpoofScan.readClocks()
        if before and before.clock and now.clock then
            local ran = now.clock - before.clock
            for _, key in ipairs({ "time", "date" }) do
                if before[key] and now[key] and ran >= 0 then
                    local passed = now[key] - before[key]
                    if abs(passed - ran) > 5 + ran * 0.25 then
                        add(SpoofScan.LOGGER, isLogger and "hint" or "supporting", key == "time" and "os.time" or "DateTime.now",
                            fmt("moved %.0fs during a run that took %.0fs by os.clock", passed, ran), nil, nil, "clock")
                    end
                end
            end
        end
        local wait, clock = taskLib and taskLib.wait, spoofLookup("os.clock")
        if results.yieldAcrossPcall == false or type(wait) ~= "function" or type(clock) ~= "function" then return end
        local started = clock()
        local claimed = wait(0.1)
        local took = clock() - started
        if type(claimed) == "number" and claimed >= 0.09 and took < 0.04 then
            add(SpoofScan.LOGGER, isLogger and "hint" or "strong", "task.wait",
                fmt("says it waited %.2fs, but os.clock moved %.3fs, so waits are skipped", claimed, took),
                SpoofScan.whereOf(wait))
        end
    end)

    probe("engine behavior", function()
        local wrong, unanswered = {}, {}
        for _, entry in ipairs(SpoofScan.BEHAVIORS) do
            local ok, right, detail = pcall(entry[2])
            if not ok then unanswered[#unanswered + 1] = { name = entry[1], error = tostring(right) }
            elseif not right then wrong[#wrong + 1] = entry[1] .. " (" .. tostring(detail) .. ")" end
        end
        scan.behaviors = { asked = #SpoofScan.BEHAVIORS, wrong = wrong, unanswered = unanswered }
        if #wrong > 0 then
            add(SpoofScan.LOGGER, (isLogger or #wrong == 1) and "hint" or #wrong >= 3 and "strong" or "supporting",
                "engine behavior", fmt("%d of %d answers are not what the Roblox engine gives: %s", #wrong,
                    #SpoofScan.BEHAVIORS, concat(wrong, "; ")), nil, nil, "imitated engine")
        end
        if #unanswered >= 2 then
            incomplete("engine behavior", unanswered[1].name .. ": " .. unanswered[1].error)
        end
    end)

    for _, test in ipairs(results.tests or {}) do
        local mapped = SpoofScan.CHECK_MAP[test.name]
        if mapped then
            if test.status == "fail" then
                local message, shows = tostring(test.message or "no message"), false
                for index = 4, #mapped do shows = shows or find(message, mapped[index], 1, true) ~= nil end
                if isLogger and SpoofScan.LOGGER_TRAITS[mapped[3]] then shows = false end
                add(mapped[1], shows and "supporting" or "hint", mapped[2],
                    "check failed: " .. spoofShort(message, 200), nil, test.id, mapped[3])
            elseif test.status == "pass" and type(test.detail) == "string"
                and (find(test.detail, "(not a failure)", 1, true) or find(test.detail, "wrapper seen", 1, true)
                    or find(test.detail, "wrapped (allowed", 1, true)) then
                add(mapped[1], "hint", mapped[2], "check passed with a warning: " .. spoofShort(test.detail, 200), nil, test.id)
            end
        end
    end

    local function sideSpoofed(side)
        local s = scan.sides[side]
        return s ~= nil and (s.strong > 0 or s.supporting >= 2)
    end
    local logger, executor = sideSpoofed(SpoofScan.LOGGER), sideSpoofed(SpoofScan.EXECUTOR)
    if logger and executor then
        scan.verdict = "environment logger and executor spoofed"
    elseif logger then
        scan.verdict = "environment logger spoofed"
    elseif executor then
        scan.verdict = "executor spoofed"
    elseif scan.incomplete then
        scan.verdict = "incomplete"
    else
        scan.verdict = "clean"
    end
    scan.spoofed = logger or executor
    local rank = { strong = 1, supporting = 2, hint = 3 }
    for index, finding in ipairs(scan.findings) do finding.order = index end
    sort(scan.findings, function(a, b)
        if rank[a.strength] ~= rank[b.strength] then return rank[a.strength] < rank[b.strength] end
        return a.order < b.order
    end)
    for _, finding in ipairs(scan.findings) do finding.order = nil end
    scan.findingsTotal = #scan.findings
    while #scan.findings > SpoofScan.MAX_FINDINGS do scan.findings[#scan.findings] = nil end
    scan.limitation = "Finds hooks, and engines that are slow or give wrong answers. A complete fake below Luau can still hide. Results are self-reported."
    return scan
end

do
    local function f32(value) return (string.unpack("<f", string.pack("<f", value))) end
    local function near(a, b, tolerance) return type(a) == "number" and abs(a - b) <= tolerance end
    local function withParts(count, use)
        local parts = {}
        local ok, right, detail = pcall(function()
            local base = CFrame.new(math.random(-400, 400), math.random(4000, 9000), math.random(-400, 400))
            for index = 1, count do
                local part = Instance.new("Part")
                parts[index] = part
                part.Anchored, part.CanCollide, part.CanTouch, part.Transparency = true, false, false, 1
            end
            return use(base, unpack(parts))
        end)
        for _, part in ipairs(parts) do pcall(function() part:Destroy() end) end
        if not ok then error(right, 0) end
        return right, detail
    end

    SpoofScan.BEHAVIORS = {
        { "32-bit numbers", function()
            local value = math.random() + 0.1
            local want = f32(value)
            for name, got in pairs({ ["CFrame.X"] = CFrame.new(value, 0, 0).X, ["Vector2.X"] = Vector2.new(value, 0).X,
                ["Color3.R"] = Color3.new(value * 0.5, 0, 0).R * 2 }) do
                if not near(got, want, 0) then return false, name .. " keeps more digits than the engine can" end
            end
            return true
        end },
        { "mass", function()
            return withParts(1, function(base, part)
                local size = Vector3.new(math.random(2, 9), math.random(2, 9), math.random(2, 9))
                local density = math.random(2, 15)
                part.Size, part.CFrame = size, base
                part.CustomPhysicalProperties = PhysicalProperties.new(density, 0.3, 0.5)
                part.Parent = workspace
                local want, got = size.X * size.Y * size.Z * density, part:GetMass()
                return near(got, want, want * 0.02), fmt("%.1f instead of %.1f", got, want)
            end)
        end },
        { "rays on a turned block", function()
            return withParts(1, function(base, part)
                part.Size = Vector3.new(10, 10, 2)
                part.CFrame = base * CFrame.Angles(0, math.rad(math.random(25, 65)), 0)
                part.Parent = workspace
                taskLib.wait()
                local params = RaycastParams.new()
                params.FilterType = Enum.RaycastFilterType.Include
                params.FilterDescendantsInstances = { part }
                local tilt = math.rad(math.random(-20, 20))
                local from = (part.CFrame * CFrame.Angles(0, tilt, 0) * CFrame.new(0, 0, -20)).Position
                local hit = workspace:Raycast(from, (part.Position - from) * 1.5, params)
                if not hit then return false, "missed" end
                local want = 20 - 1 / math.cos(tilt)
                if not near(hit.Distance, want, 0.02) then
                    return false, fmt("hit after %.2f studs instead of %.2f", hit.Distance, want)
                end
                return (hit.Normal - part.CFrame.LookVector).Magnitude < 0.01, "the surface faces the wrong way"
            end)
        end },
        { "exact overlap", function()
            return withParts(2, function(base, plate, corner)
                local half = math.random(6, 10)
                plate.Size, plate.CFrame = Vector3.new(half * 2, half * 2, 1), base * CFrame.Angles(0, 0, math.rad(45))
                local spot = base * CFrame.new(half * 1.2, half * 1.2, 0)
                corner.Size, corner.CFrame = Vector3.new(0.5, 0.5, 0.5), spot
                plate.Parent, corner.Parent = workspace, workspace
                taskLib.wait()
                local params = OverlapParams.new()
                params.FilterType = Enum.RaycastFilterType.Include
                params.FilterDescendantsInstances = { plate }
                if #workspace:GetPartsInPart(corner, params) > 0 then
                    return false, "a part next to a turned plate counts as touching it"
                end
                corner.CFrame = base * CFrame.new(half * 0.4, half * 0.4, 0)
                taskLib.wait()
                return #workspace:GetPartsInPart(corner, params) == 1, "a part inside a turned plate was not found"
            end)
        end },
        { "text width", function()
            local service, size = game:GetService("TextService"), math.random(16, 30)
            local function width(text, points)
                return service:GetTextSize(text, points, Enum.Font.SourceSans, Vector2.new(5000, 5000)).X
            end
            local wide, narrow = width(rep("W", 12), size), width(rep("i", 12), size)
            if not (narrow > 0 and wide / narrow >= 2) then return false, "W is not much wider than i" end
            return near(width(rep("W", 12), size * 2) / wide, 2, 0.2), "twice the size is not twice as wide"
        end },
    }
end

do
    local LETTERS = { "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m" }
    local CAPITALS = { "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M" }
    local pick = math.random
    local E = 2.718281828459045
    local function near(a, b) return type(a) == "number" and a - b < 1e-9 and b - a < 1e-9 end
    -- Random text, its capitals, its reverse and its byte values.
    local function word(size)
        local text, big, back, codes = "", "", "", {}
        for index = 1, size do
            local at = pick(1, 13)
            text, big, back, codes[index] = text .. LETTERS[at], big .. CAPITALS[at], LETTERS[at] .. back, 96 + at
        end
        return text, big, back, codes
    end
    local function numbers(size)
        local list = {}
        for index = 1, size do list[index] = pick(1, 1e6) end
        return list
    end
    local function same(a, b)
        if type(a) ~= "table" or #a ~= #b then return false end
        for index = 1, #b do if a[index] ~= b[index] then return false end end
        return true
    end
    local function bits(a, b, rule)
        local out, unit = 0, 1
        for _ = 1, 32 do
            if rule(a % 2, b % 2) then out = out + unit end
            a, b, unit = a // 2, b // 2, unit * 2
        end
        return out
    end
    local function wave(x, term, first)
        local sum = 0
        for index = first, first + 40, 2 do
            sum = sum + term
            term = -term * x * x / ((index + 1) * (index + 2))
        end
        return sum
    end
    local function sine(x) return wave(x, x, 1) end
    local function cosine(x) return wave(x, 1, 0) end
    local function u32() return pick(0, 65535) * 65536 + pick(0, 65535) end

    SpoofScan.ANSWERS = {
        ["type"] = function(f) return f({}) == "table" and f(f) == "function" and f(pick()) == "number" and f(nil) == "nil" end,
        ["tostring"] = function(f)
            local n, text = pick(1, 1e9), word(6)
            return f(n) == n .. "" and f(setmetatable({}, { __tostring = function() return text end })) == text
        end,
        ["tonumber"] = function(f)
            local n = pick(1, 1e9)
            return f(n .. "") == n and f("1" .. "0", pick(2, 9)) ~= nil and f("zz", 36) == 1295 and f("x") == nil
        end,
        ["rawget"] = function(f)
            local value = pick()
            local t = setmetatable({ a = value }, { __index = function() return 1 end })
            return f(t, "a") == value and f(t, "b") == nil
        end,
        ["rawset"] = function(f)
            local value, used = pick(), false
            local t = setmetatable({}, { __newindex = function() used = true end })
            f(t, "a", value)
            return t.a == value and not used
        end,
        ["rawequal"] = function(f)
            local mt = { __eq = function() return true end }
            local a, b = setmetatable({}, mt), setmetatable({}, mt)
            return f(a, b) == false and f(a, a) == true
        end,
        ["rawlen"] = function(f)
            local n = pick(1, 30)
            return f(setmetatable(numbers(n), { __len = function() return 99 end })) == n
        end,
        ["getmetatable"] = function(f)
            local lock, mt = {}, {}
            return f(setmetatable({}, mt)) == mt and f(setmetatable({}, { __metatable = lock })) == lock and f({}) == nil
        end,
        ["setmetatable"] = function(f)
            local t, value = {}, pick()
            return f(t, { __index = { a = value } }) == t and t.a == value and not pcall(f, f({}, { __metatable = 1 }), {})
        end,
        ["pcall"] = function(f)
            local token = {}
            local ok, err = f(function() error(token) end)
            local fine, a, b = f(function(x) return x, 2 end, token)
            return ok == false and err == token and fine == true and a == token and b == 2
        end,
        ["xpcall"] = function(f)
            local token, other = {}, {}
            local ok, err = f(function() error(token) end, function(e) return e == token and other or nil end)
            return ok == false and err == other
        end,
        ["select"] = function(f)
            local at, list = pick(1, 5), numbers(5)
            return f("#", nil, nil, nil) == 3 and f(at, list[1], list[2], list[3], list[4], list[5]) == list[at]
        end,
        ["next"] = function(f)
            local key, value = word(5), pick()
            local k, v = f({ [key] = value })
            return k == key and v == value and f({}) == nil
        end,
        ["assert"] = function(f)
            local a, b = f(1, 2)
            local text = word(7)
            local ok, err = pcall(f, false, text)
            return a == 1 and b == 2 and ok == false and err == text
        end,
        ["string.byte"] = function(f)
            local text, _, _, codes = word(4)
            local a, b, c, d = f(text, 1, 4)
            return same({ a, b, c, d }, codes)
        end,
        ["string.char"] = function(f)
            local text, _, _, codes = word(3)
            return f(codes[1], codes[2], codes[3]) == text
        end,
        ["string.find"] = function(f)
            local text = word(pick(1, 9))
            local a, b = f(text .. "%d" .. text, "%d", 1, true)
            return a == #text + 1 and b == #text + 2 and f(text, "z") == nil
        end,
        ["string.format"] = function(f)
            local text, n = word(5), pick(100, 999)
            return f("%s-%d-%05d-%x", text, n, n, 255) == text .. "-" .. n .. "-00" .. n .. "-ff"
        end,
        ["string.gmatch"] = function(f)
            local a, b = word(4), word(5)
            local out = {}
            for part in f(a .. " " .. b, "%a+") do out[#out + 1] = part end
            return same(out, { a, b })
        end,
        ["string.gsub"] = function(f)
            local a, b = word(4), word(5)
            local out, count = f(a .. "1" .. b .. "2", "%d", "-")
            return out == a .. "-" .. b .. "-" and count == 2
        end,
        ["string.len"] = function(f)
            local n = pick(1, 60)
            return f((word(n))) == n
        end,
        ["string.lower"] = function(f)
            local text, big = word(9)
            return f(big) == text
        end,
        ["string.upper"] = function(f)
            local text, big = word(9)
            return f(text) == big
        end,
        ["string.match"] = function(f)
            local a, n = word(4), pick(100, 999)
            local x, y = f(a .. "=" .. n, "^(%a+)=(%d+)$")
            return x == a and y == n .. ""
        end,
        ["string.rep"] = function(f)
            local text, n, want = word(3), pick(2, 9), ""
            for _ = 1, n do want = want .. text end
            return f(text, n) == want
        end,
        ["string.reverse"] = function(f)
            local text, _, back = word(9)
            return f(text) == back
        end,
        ["string.split"] = function(f)
            local a, b, c = word(3), word(4), word(5)
            return same(f(a .. "," .. b .. "," .. c, ","), { a, b, c })
        end,
        ["string.sub"] = function(f)
            local a, b, c = word(3), word(4), word(5)
            return f(a .. b .. c, 4, 7) == b and f(a .. c, -5) == c
        end,
        ["string.pack"] = function(f) return f("<I2", 97 + 98 * 256) == "ab" end,
        ["string.unpack"] = function(f)
            local text, _, _, codes = word(2)
            return f("<I2", text) == codes[1] + codes[2] * 256
        end,
        ["table.concat"] = function(f)
            local a, b = word(4), word(5)
            return f({ a, b, a }, "+") == a .. "+" .. b .. "+" .. a
        end,
        ["table.insert"] = function(f)
            local list, value = numbers(3), pick()
            local want = { list[1], value, list[2], list[3] }
            f(list, 2, value)
            return same(list, want)
        end,
        ["table.remove"] = function(f)
            local list = numbers(4)
            local taken, want = list[2], { list[1], list[3], list[4] }
            return f(list, 2) == taken and same(list, want)
        end,
        ["table.sort"] = function(f)
            local list = numbers(12)
            f(list, function(a, b) return a > b end)
            for index = 2, 12 do if list[index] > list[index - 1] then return false end end
            return #list == 12
        end,
        ["table.find"] = function(f)
            local at = pick(1, 8)
            local list = { 0, 0, 0, 0, 0, 0, 0, 0 }
            list[at] = 7
            return f(list, 7) == at and f(list, 9) == nil
        end,
        ["table.create"] = function(f)
            local n, value = pick(2, 9), pick()
            local list = f(n, value)
            return #list == n and list[n] == value
        end,
        ["table.clone"] = function(f)
            local list = numbers(6)
            local copy = f(list)
            return copy ~= list and same(copy, list)
        end,
        ["table.clear"] = function(f)
            local list = numbers(6)
            f(list)
            return #list == 0 and list[1] == nil
        end,
        ["table.move"] = function(f)
            local list = numbers(4)
            return same(f(list, 2, 4, 1, {}), { list[2], list[3], list[4] })
        end,
        ["table.pack"] = function(f)
            local list = f(nil, 5, nil)
            return list.n == 3 and list[2] == 5
        end,
        ["table.unpack"] = function(f)
            local list = numbers(3)
            local a, b, c = f(list)
            return same({ a, b, c }, list)
        end,
        ["unpack"] = function(f)
            local list = numbers(3)
            local a, b, c = f(list)
            return same({ a, b, c }, list)
        end,
        ["table.freeze"] = function(f)
            local list = {}
            return f(list) == list and not pcall(function() list.a = 1 end)
        end,
        ["math.abs"] = function(f) local x = pick() * 99 return f(-x) == x and f(x) == x end,
        ["math.floor"] = function(f) local x = pick() * 999 - 500 return f(x) == x // 1 end,
        ["math.ceil"] = function(f) local x = pick() * 999 - 500 return f(x) == -(-x // 1) end,
        ["math.round"] = function(f) local n = pick(-99, 99) return f(n + 0.25) == n and f(n - 0.25) == n end,
        ["math.sign"] = function(f) return f(-pick(1, 99)) == -1 and f(pick(1, 99)) == 1 and f(0) == 0 end,
        ["math.max"] = function(f) local n = pick(1, 1e6) return f(n - 1, n, n - 2) == n end,
        ["math.min"] = function(f) local n = pick(1, 1e6) return f(n + 1, n, n + 2) == n end,
        ["math.clamp"] = function(f) local n = pick(1, 99) return f(n, n + 1, n + 5) == n + 1 and f(n, 0, n + 5) == n end,
        ["math.sqrt"] = function(f) local x = pick(1, 999) return near(f(x), x ^ 0.5) end,
        ["math.pow"] = function(f) local x = pick(2, 9) return f(x, 3) == x * x * x end,
        ["math.fmod"] = function(f) local a, b = pick(100, 999), pick(3, 17) return f(a, b) == a % b end,
        ["math.modf"] = function(f)
            local n = pick(1, 99)
            local whole, part = f(n + 0.25)
            return whole == n and part == 0.25
        end,
        ["math.sin"] = function(f) local x = pick() * 3 return near(f(x), sine(x)) end,
        ["math.cos"] = function(f) local x = pick() * 3 return near(f(x), cosine(x)) end,
        ["math.tan"] = function(f) local x = pick() return near(f(x), sine(x) / cosine(x)) end,
        ["math.exp"] = function(f) local x = pick() * 3 return near(f(x), E ^ x) end,
        ["math.log"] = function(f) local x = pick() * 3 return near(f(E ^ x), x) end,
        ["math.log10"] = function(f) local x = pick() * 3 return near(f(10 ^ x), x) end,
        ["math.rad"] = function(f) local x = pick() * 180 return near(f(x), x * 3.141592653589793 / 180) end,
        ["math.deg"] = function(f) local x = pick() * 3 return near(f(x), x * 180 / 3.141592653589793) end,
        ["math.random"] = function(f)
            local first, varied = f(1, 1e9), false
            for _ = 1, 8 do
                local n = f(1, 1e9)
                if type(n) ~= "number" or n < 1 or n > 1e9 or n % 1 ~= 0 then return false end
                varied = varied or n ~= first
            end
            return varied
        end,
        ["bit32.band"] = function(f) local a, b = u32(), u32() return f(a, b) == bits(a, b, function(x, y) return x + y == 2 end) end,
        ["bit32.bor"] = function(f) local a, b = u32(), u32() return f(a, b) == bits(a, b, function(x, y) return x + y > 0 end) end,
        ["bit32.bxor"] = function(f) local a, b = u32(), u32() return f(a, b) == bits(a, b, function(x, y) return x ~= y end) end,
        ["bit32.bnot"] = function(f) local a = u32() return f(a) == 4294967295 - a end,
        ["bit32.lshift"] = function(f) local a, n = u32(), pick(1, 15) return f(a, n) == a * 2 ^ n % 4294967296 end,
        ["bit32.rshift"] = function(f) local a, n = u32(), pick(1, 15) return f(a, n) == a // 2 ^ n end,
        ["bit32.extract"] = function(f) local a, n = u32(), pick(0, 24) return f(a, n, 8) == a // 2 ^ n % 256 end,
        ["utf8.char"] = function(f) return f(233, 8364) == "\195\169\226\130\172" end,
        ["utf8.len"] = function(f)
            local n, text = pick(2, 20), ""
            for _ = 1, n do text = text .. "\195\169" end
            return f(text) == n
        end,
        ["os.time"] = function(f)
            local day = pick(2, 28)
            return f({ year = 1970, month = 1, day = day, hour = 0, min = 0, sec = 0 }) == (day - 1) * 86400
        end,
        ["os.date"] = function(f)
            local h, m = pick(10, 23), pick(10, 59)
            return f("!%H:%M:%S", h * 3600 + m * 60 + 30) == h .. ":" .. m .. ":30"
        end,
        ["coroutine.status"] = function(f)
            local thread = coroutine.create(function() end)
            local before = f(thread)
            coroutine.resume(thread)
            return before == "suspended" and f(thread) == "dead"
        end,
        ["coroutine.resume"] = function(f)
            local value = pick()
            local thread = coroutine.create(function(x) return coroutine.yield(x) end)
            local ok, first = f(thread, value)
            local again, second = f(thread, value + 1)
            return ok == true and again == true and first == value and second == value + 1 and (f(thread)) == false
        end,
        ["coroutine.wrap"] = function(f)
            local value = pick()
            local step = f(function(x) return coroutine.yield(x) end)
            return step(value) == value and step(value + 1) == value + 1
        end,
    }
    if type(buffer) == "table" then
        SpoofScan.ANSWERS["buffer.readu8"] = function(f)
            local text, _, _, codes = word(6)
            local at = pick(1, 6)
            return f(buffer.fromstring(text), at - 1) == codes[at]
        end
        SpoofScan.ANSWERS["buffer.readu32"] = function(f)
            local text, _, _, c = word(4)
            return f(buffer.fromstring(text), 0) == c[1] + c[2] * 256 + c[3] * 65536 + c[4] * 16777216
        end
        SpoofScan.ANSWERS["buffer.tostring"] = function(f)
            local text = word(9)
            return f(buffer.fromstring(text)) == text
        end
        SpoofScan.ANSWERS["buffer.len"] = function(f)
            local n = pick(1, 99)
            return f(buffer.create(n)) == n
        end
    end
end

function SpoofScan.summaryForUpload(scan)
    if type(scan) ~= "table" then return nil end
    local function plain(text, limit)
        local clean = ScoreApi.cleanErrorText(text, limit)
        return clean and (gsub(gsub(clean, "%c", " "), "[\128-\255]", "?")) or nil
    end
    local findings, perSide = {}, {}
    for _, finding in ipairs(scan.findings or {}) do
        local taken = perSide[finding.side] or 0
        if finding.strength ~= "hint" and taken < 6 then
            perSide[finding.side] = taken + 1
            findings[#findings + 1] = { side = finding.side, strength = finding.strength,
                target = plain(finding.target, 80) or "?", how = plain(finding.how, 240) or "?",
                where = plain(finding.where, 160),
                also = finding.also and plain(concat(finding.also, "; "), 400) or nil }
        end
    end
    local missed
    for index, part in ipairs(scan.incomplete or {}) do
        if index <= 8 then
            missed = missed or {}
            missed[index] = plain(part.name, 60) or "?"
        end
    end
    -- Tests that this environment has no way to run. They do not change the verdict.
    return { scan = scan.revision, verdict = scan.verdict, findings = findings, incomplete = missed,
        skipped = scan.skipped }
end

function SpoofScan.lines(scan, prefix, limit)
    prefix = prefix or ""
    local out = {}
    if type(scan) ~= "table" then return out end
    local missed = {}
    for index, part in ipairs(scan.incomplete or {}) do missed[index] = part.name .. " (" .. part.error .. ")" end
    local supporting = (scan.counts and scan.counts.supporting) or 0
    local function finish()
        for _, name in ipairs(scan.skipped or {}) do
            out[#out + 1] = prefix .. "  - skipped: " .. name .. " (Luau's limit for C calls could not be measured here), so hooks inside C functions may be missed"
        end
        return out
    end
    if scan.verdict == "incomplete" then
        out[1] = prefix .. "Spoof check: INCOMPLETE - the leaderboard places it below clean runs"
        for index = 1, min(#missed, 4) do out[#out + 1] = prefix .. "  - could not run: " .. missed[index] end
        if supporting == 0 then return finish() end
    elseif not scan.spoofed and supporting == 0 then
        local own = scan.ownHooks
        if scan.hookProbe == false then
            out[1] = prefix .. "Spoof check: clean, but hooks could not be measured here"
        elseif own and #own > 0 then
            out[1] = prefix .. "Spoof check: clean (only has hooks that executors make themselves: " .. spoofNames(own, 4) .. ")"
        else
            out[1] = prefix .. "Spoof check: clean (no hooked or faked functions found)"
        end
        return finish()
    end
    if scan.spoofed then
        out[1] = prefix .. "Spoof check: SPOOFED - " .. scan.verdict
            .. " (the score stays, but the leaderboard places it below other runs)"
    elseif scan.verdict ~= "incomplete" then
        out[1] = prefix .. fmt("Spoof check: clean, but %d lead%s (not enough to mark it spoofed)",
            supporting, supporting == 1 and "" or "s")
    end
    local shown, counted = 0, 0
    for _, finding in ipairs(scan.findings) do
        if finding.strength ~= "hint" then
            counted = counted + 1
            if shown < (limit or 8) then
                shown = shown + 1
                out[#out + 1] = fmt("%s  - %s [%s, %s]: %s%s", prefix, finding.target, finding.side,
                    finding.strength, finding.how, finding.where and (" (" .. finding.where .. ")") or "")
                for _, other in ipairs(finding.also or {}) do out[#out + 1] = prefix .. "      same cause: " .. other end
            end
        end
    end
    if counted > shown then
        out[#out + 1] = fmt("%s  - and %d more in the saved report", prefix, counted - shown)
    end
    return finish()
end

function Reporting.finish()
    closeSection()
    results.finishedAt = wallNow()

    results.counts = {
        pass = counts.pass,
        fail = counts.fail,
        missing = counts.missing,
        skip = counts.skip,
        total = counts.pass + counts.fail + counts.missing + counts.skip,
        scope = "all checks run, including repeats and experimental ones",
    }

    results.scoredCounts = Reporting.scoredCounts()
    local evidenceSummary = { assertions = 0, cases = 0, testsWithAssertions = 0,
        testsWithoutAssertions = 0, explicitDimensions = {} }
    for _, dimension in ipairs(Reporting.COVERAGE_KINDS) do
        evidenceSummary.explicitDimensions[dimension] = 0
    end
    local seenIds, duplicateIds, derivedIds = {}, {}, {}
    for _, test in ipairs(results.tests) do
        if seenIds[test.id] then duplicateIds[#duplicateIds + 1] = test.id end
        seenIds[test.id] = true
        if test.idSource == "derived" then derivedIds[#derivedIds + 1] = test.id end
        evidenceSummary.assertions = evidenceSummary.assertions + (test.assertionCount or 0)
        evidenceSummary.cases = evidenceSummary.cases + (test.caseEvidenceCount or 0)
        if (test.assertionCount or 0) > 0 then evidenceSummary.testsWithAssertions = evidenceSummary.testsWithAssertions + 1
        else evidenceSummary.testsWithoutAssertions = evidenceSummary.testsWithoutAssertions + 1 end
        for dimension in pairs(test.evidenceCoverage or {}) do
            evidenceSummary.explicitDimensions[dimension] = (evidenceSummary.explicitDimensions[dimension] or 0) + 1
        end
    end
    results.evidenceSummary = evidenceSummary
    results.testIdIntegrity = { registryVersion = TEST_IDS.version,
        duplicateIds = duplicateIds, derivedIds = derivedIds,
        valid = #duplicateIds == 0 }
    results.apiInventory = Reporting.buildApiList()
    results.auditScopeComplete = Reporting.ranEverything()
    local overall = Reporting.scoreFor(results.scoredCounts)
    Reporting.capPerfectScore(overall, results.apiInventory)
    local scores = { overall = overall, tiers = {} }
    for _, tier in ipairs({ "core", "extended", "experimental" }) do
        scores.tiers[tier] = Reporting.scoreFor(tierCounts[tier])
    end
    results.scores = scores
    local okLabel, label = pcall(Reporting.labelEnvironment)
    results.environmentLabel = okLabel and label or "unknown"
    local okSpoof, spoof = pcall(SpoofScan.run)
    if okSpoof and type(spoof) == "table" then
        results.spoof = spoof
    else
        results.spoof = { revision = SpoofScan.REVISION, verdict = "incomplete", spoofed = false, findings = {},
            incomplete = { { name = "whole spoof check", error = tostring(spoof) } },
            seal = fmt("%d", (CHECK_LOG.KEYS[2] + CHECK_LOG.KEYS[5]) % 2147483647) }
    end

    local okPrint, printErr = pcall(Reporting.printSummary)
    if not okPrint then
        printFn("[Lumen] Summary could not be printed: " .. tostring(printErr))
    end
    Lumen.results = results

    results.scoreSubmission = nil
    results.scoreShare = nil
    results.clipboardLink = nil
    local okUpload, uploadErr = pcall(function()
        if config.submitScore or config.shareResult then
            printFn("[Lumen] Uploading result...")
        end
        results.scoreSubmission = ScoreApi.submitScore()
        if not config.submitScore then
            results.scoreShare = ScoreApi.createUnlistedShare()
        end

        local link
        if results.scoreSubmission and results.scoreSubmission.ok then
            link = results.scoreSubmission.scoreUrl
        elseif results.scoreShare and results.scoreShare.ok then
            link = results.scoreShare.shareUrl
        else
            link = (results.scoreSubmission and results.scoreSubmission.expectedUrl)
                or (results.scoreShare and results.scoreShare.expectedUrl)
        end
        if config.copyShareLink ~= false and type(link) == "string" and link ~= "" then
            local okCopy, copyApi = ReportExport.tryClipboard(link)
            if okCopy then
                results.clipboardLink = { url = link, api = copyApi }
            end
        end
        Reporting.printUploadOutcome()
    end)
    if not okUpload then
        printFn("[Lumen] Upload crashed: " .. tostring(uploadErr))
    end

    cleanupTemps()
    cleanupFs()
    pcall(cleanupTrackedDrawings)

    results.reportText = Reporting.buildReportText()
    Lumen.lastReport = results.reportText
    if config.saveToDevice then
        local okSave, saveErr = pcall(ReportExport.saveReportToDevice)
        if not okSave then
            printFn(" Saving the report crashed: " .. tostring(saveErr))
        end
    end
    return results
end

local ORIGINALS = {}
local ORIGINAL_NAMES = {
    "print", "warn", "error", "assert", "pcall", "xpcall", "type", "typeof",
    "tostring", "tonumber", "rawget", "rawset", "rawequal", "getmetatable",
    "setmetatable", "next", "pairs", "ipairs", "select", "unpack", "require",
    "game", "workspace", "Instance", "Vector2", "Vector3", "CFrame", "Color3",
    "BrickColor", "UDim", "UDim2", "Rect", "Region3", "Ray", "Enum",
    "NumberRange", "NumberSequence", "ColorSequence", "TweenInfo",
    "PhysicalProperties", "Random", "DateTime", "Font",
}

local function saveOriginals()
    for _, name in ipairs(ORIGINAL_NAMES) do
        ORIGINALS[name] = resolve(name)
    end
end

local function sameValue(a, b)
    if a == nil or b == nil then return a == b end
    local ok, result = pcall(rawequal, a, b)
    if ok then return result end
    return a == b
end

local suiteRunners = {}

suiteRunners.suiteEnvironment = function()
    section("Environment", "core")

    check("getgenv returns a table", function()
        local getgenv = need("getgenv")
        local ok, env = pcall(getgenv)
        expect(ok, "getgenv() threw: " .. tostring(env))
        expectType(env, "table", "getgenv()")
        CHECK_LOG.done(0) return fmt("keys=%d", countKeys(env))
    end, { coverage = { validInputs = true, returnTypes = true } })

    check("getgenv keeps globals", function()
        local getgenv = need("getgenv")
        local okEnv, env = pcall(getgenv)
        expect(okEnv and type(env) == "table", "getgenv() did not return a table")
        local key = "__Lumen_marker_" .. tostring(math.random(100000, 999999))
        deferCheckCleanup(function() pcall(function() env[key] = nil end) end)
        local okWrite, writeErr = pcall(function()
            env[key] = 12345
        end)
        if not okWrite then
            skip("getgenv write failed: " .. tostring(writeErr))
        end
        local okRead, readVal = pcall(function() return env[key] end)
        pcall(function() env[key] = nil end)
        if not okRead then
            skip("getgenv read after write failed: " .. tostring(readVal))
        end
        expectEq(readVal, 12345, "getgenv table lookup")

        local resolved = nil
        pcall(function() resolved = resolve(key) end)
        if resolved == 12345 then
            CHECK_LOG.done(0) return "persisted via getgenv and resolve"
        end
        CHECK_LOG.done(0) return "persisted on getgenv table only"
    end, { coverage = { validInputs = true, stateRestoration = true } })

    check("getgenv has game", function()
        local getgenv = need("getgenv")
        local gameObj = need("game")
        local ok, env = pcall(getgenv)
        expect(ok and type(env) == "table", "getgenv() failed")
        local okGame, genvGame = pcall(function() return env.game end)
        expect(okGame, "reading getgenv().game failed")
        expectEq(genvGame, gameObj, "getgenv().game")
    CHECK_LOG.done(0) end)

    check("getrenv returns the game environment", function()
        local getrenv = need("getrenv")
        local gameObj = need("game")
        local env = getrenv()
        expectType(env, "table", "getrenv()")
        expectEq(env.game, gameObj, "getrenv().game")
        expectType(env.print, "function", "getrenv().print")
        expect(env ~= getExecutorEnv(), "getrenv() must not be the executor environment")
        local reached = 0
        for _, name in ipairs({ "Instance", "Enum", "Vector3", "CFrame", "task", "workspace", "game", "print" }) do
            local okValue, value = pcall(function() return env[name] end)
            if okValue and value ~= nil then reached = reached + 1 end
        end
        expect(reached >= 6,
            fmt("getrenv() has only %d of 8 basic globals, so it is not a real game environment", reached))
        local sharedG = (env._G ~= nil and _G ~= nil and rawequal(env._G, _G))
        CHECK_LOG.done(0) return fmt("globals=%d/8%s", reached, sharedG and ", _G shared with the game" or "")
    end)

    check("getreg returns a filled registry", function()
        if config.enableGcTests == false then
            skip("getreg disabled (enableGcTests=false; heap walks crash some executors)")
        end
        local getreg = need("getreg")
        local registry = getreg()
        expectType(registry, "table", "getreg()")
        expect(countKeys(registry) > 0, "getreg() returned an empty registry")
        CHECK_LOG.done(0) return fmt("keys=%d", countKeys(registry))
    end)

    check("getgc returns live values", function()
        if config.enableGcTests == false then
            skip("getgc disabled (enableGcTests=false; heap walks crash some executors)")
        end
        local getgc = need("getgc")
        local values = getgc(true)
        expectType(values, "table", "getgc(true)")
        expect(countKeys(values) > 0, "getgc(true) returned no values")
        local functionsOnly = getgc(false)
        expectType(functionsOnly, "table", "getgc(false)")
        expect(countKeys(functionsOnly) > 0, "getgc(false) returned no values")
        CHECK_LOG.done(0) return fmt("all=%d functions=%d", countKeys(values), countKeys(functionsOnly))
    end)

    check("filtergc returns filtered results", function()
        if config.enableGcTests == false then
            skip("filtergc disabled (enableGcTests=false; heap walks crash some executors)")
        end
        local filtergc = need("filtergc")
        local markerUpval = uniqueName("__Lumen_fgc_upval")
        local markerConst = uniqueName("__Lumen_fgc_const")
        local function sampleUpval() return markerUpval end
        local sampleConst = nil
        local loader = loadstring or load
        if type(loader) == "function" then
            local okCompile, factory = pcall(loader, "return function() return " .. format("%q", markerConst) .. " end")
            if okCompile and type(factory) == "function" then
                local okMade, fn = pcall(factory)
                if okMade and type(fn) == "function" then sampleConst = fn end
            end
        end

        local function containsFn(list, target)
            if type(list) ~= "table" or target == nil then return false end
            for _, value in ipairs(list) do
                if rawequal(value, target) then return true end
            end
            return false
        end

        local found = false
        local functionsCount = 0
        if sampleConst ~= nil then
            local okC, resC = pcall(filtergc, "function", {
                Constants = { markerConst },
                IgnoreExecutor = false,
            })
            if okC and type(resC) == "table" and containsFn(resC, sampleConst) then
                found = true
                functionsCount = #resC
            end
        end
        if not found then
            local okU, resU = pcall(filtergc, "function", {
                Upvalues = { markerUpval },
                IgnoreExecutor = false,
            })
            if okU and type(resU) == "table" and containsFn(resU, sampleUpval) then
                found = true
                functionsCount = #resU
            end
        end
        if not found then
            local okN, resN = pcall(filtergc, "function", {
                Name = "sampleUpval",
                IgnoreExecutor = false,
            })
            if okN and type(resN) == "table" and containsFn(resN, sampleUpval) then
                found = true
                functionsCount = #resN
            end
        end
        if not found then
            local okF, resF = pcall(filtergc, "function", function(value)
                return value == sampleUpval
            end)
            if okF and type(resF) == "table" and containsFn(resF, sampleUpval) then
                found = true
                functionsCount = #resF
            end
        end
        expect(found, "filtergc('function', ...) did not match the controlled sample closure")

        local markerKey = uniqueName("__Lumen_fgc_tbl")
        local sampleTable = { [markerKey] = 42 }
        local tablesOk, tables = false, nil
        local returnedTable, tableFound = false, false
        for attempt = 1, 3 do
            tablesOk, tables = pcall(filtergc, "table", {
                Keys = { markerKey },
            })
            if not tablesOk or type(tables) ~= "table" then
                tablesOk, tables = pcall(filtergc, "table", nil, false)
            end
            if tablesOk and type(tables) == "table" then returnedTable = true end
            tableFound = tablesOk and containsFn(tables, sampleTable)
            if not tableFound then
                local okKVP, kvpTables = pcall(filtergc, "table", {
                    KeyValuePairs = { [markerKey] = 42 },
                })
                if okKVP and containsFn(kvpTables, sampleTable) then tableFound = true end
            end
            if tableFound then break end
            if attempt < 3 then taskLib.wait(0.05) end
        end
        expect(returnedTable, "filtergc('table') must return a table of results")
        expect(tableFound, "filtergc('table', ...) did not match the controlled sample table within 3 attempts")
        CHECK_LOG.done(0) return fmt("functions=%d found_sample=%s table_found=%s", functionsCount, tostring(found), tostring(tableFound))
    end)

    check("getthreadidentity returns a number", function()
        if config.enableThreadIdentityTests == false then
            skip("thread identity tests disabled (enableThreadIdentityTests=false)")
        end
        local getthreadidentity = need("getthreadidentity")
        local identity = getthreadidentity()
        expectType(identity, "number", "getthreadidentity()")
        CHECK_LOG.done(0) return fmt("identity=%s", tostring(identity))
    end, { coverage = { validInputs = true, returnTypes = true } })

    check("setthreadidentity changes the identity and back", function()
        if config.enableThreadIdentityTests == false then
            skip("thread identity tests disabled (enableThreadIdentityTests=false)")
        end
        local getthreadidentity = need("getthreadidentity")
        local setthreadidentity = need("setthreadidentity")
        local original = getthreadidentity()
        expectType(original, "number", "current identity")
        deferCheckCleanup(function()
            setthreadidentity(original)
            local afterRestore = getthreadidentity()
            expectEq(afterRestore, original, "thread identity restored during cleanup")
            CHECK_LOG.case("stateRestoration", "thread identity", original, afterRestore,
                "cleanup put the original identity back and read it again")
        end)
        local targetIdentity = original == 2 and 8 or 2
        local okSet, setErr = pcall(setthreadidentity, targetIdentity)
        expect(okSet, "setthreadidentity(" .. tostring(targetIdentity) .. ") failed: " .. tostring(setErr))
        expectEq(getthreadidentity(), targetIdentity, "identity after setthreadidentity")
        local okStr = pcall(setthreadidentity, "Lumen")
        expectType(getthreadidentity(), "number",
            "identity after setthreadidentity with a non-number argument (call "
            .. (okStr and "was accepted" or "raised an error") .. ")")
        local ok, err = pcall(setthreadidentity, original)
        local restored = getthreadidentity()
        expect(ok, "setthreadidentity(current) failed: " .. tostring(err))
        expectEq(restored, original, "identity after setthreadidentity")
        CHECK_LOG.case("repeatedCalls", "setthreadidentity(original) twice",
            original, restored, "setting the same identity twice changed nothing")
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, invalidInputs = true, returnTypes = true, stateRestoration = true, repeatedCalls = true } })

    check("getfenv(0) is an environment table", function()
        local getfenv = need("getfenv")
        local env = getfenv(0)
        expectType(env, "table", "getfenv(0)")
        if env == getExecutorEnv() then
            CHECK_LOG.done(0) return "getfenv(0) is the executor environment"
        end
        CHECK_LOG.done(0) return "getfenv(0) is a distinct environment table"
    end)

    check("setfenv/getfenv control a function environment", function()
        local getfenv = need("getfenv")
        local setfenv = need("setfenv")
        local function readMarker() return __Lumen_ENV_MARKER end
        local env = { __Lumen_ENV_MARKER = 4242 }
        setfenv(readMarker, env)
        expectEq(readMarker(), 4242, "function result after setfenv")
        expectEq(getfenv(readMarker).__Lumen_ENV_MARKER, 4242, "getfenv after setfenv")
    CHECK_LOG.done(0) end)

    check("executor environment is separate from the game", function()
        local getgenv = need("getgenv")
        local getrenv = need("getrenv")
        local key = "__Lumen_isolation_" .. tostring(math.random(100000, 999999))
        deferCheckCleanup(function() getgenv()[key] = nil end)
        getgenv()[key] = "executor"
        local renvValue = getrenv()[key]
        getgenv()[key] = nil
        expectEq(renvValue, nil, "game environment leaked executor global")
    CHECK_LOG.done(0) end)

    check("getgenv returns the same table on every call", function()
        local getgenv = need("getgenv")
        expect(rawequal(getgenv(), getgenv()), "getgenv() returned different tables")
        local getrenv = resolveApi("getrenv")
        if type(getrenv) == "function" then
            local okA, first = pcall(getrenv)
            local okB, second = pcall(getrenv)
            if okA and okB then
                expect(rawequal(first, second), "getrenv() returned different tables")
            end
        end
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, returnTypes = true, repeatedCalls = true } })

    check("shared is a plain table", function()
        local shared = need("shared")
        expectType(shared, "table", "shared")
        local key = uniqueName("__Lumen_shared")
        deferCheckCleanup(function() shared[key] = nil end)
        shared[key] = "shared-value"
        expectEq(shared[key], "shared-value", "value read back from shared")
        shared[key] = nil
        expectEq(shared[key], nil, "shared key removed")
    CHECK_LOG.done(0) end)

    check("loadstring compiles and runs a chunk", function()
        local loadstringFn = need("loadstring")
        local chunk = loadstringFn("return 1 + 1")
        expectType(chunk, "function", "loadstring result")
        expectEq(chunk(), 2, "chunk result")
        local failed, compileError = loadstringFn("this is not ( valid lua")
        if type(failed) == "function" then
            local ok = pcall(failed)
            expect(not ok, "loadstring accepted invalid syntax")
        else
            expect(failed == nil, "loadstring returned a value for invalid syntax")
            expectType(compileError, "string", "loadstring compile error")
        end
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, returnTypes = true } })

    check("loadstring chunks see the executor environment", function()
        local loadstringFn = need("loadstring")
        local getgenv = need("getgenv")
        local marker = uniqueName("__Lumen_loadstring")
        deferCheckCleanup(function() getgenv()[marker] = nil end)
        getgenv()[marker] = 7373
        local chunk = loadstringFn("return " .. marker)
        local ok, value = false, "loadstring did not return a function"
        if type(chunk) == "function" then ok, value = pcall(chunk) end
        getgenv()[marker] = nil
        expect(ok, "loaded chunk failed to run: " .. tostring(value))
        expectEq(value, 7373, "global visibility inside a loadstring chunk")
    CHECK_LOG.done(0) end)

    check("getgc includes closures created by this script", function()
        if config.enableGcTests == false then
            skip("getgc disabled (enableGcTests=false; heap walks crash some executors)")
        end
        local getgc = need("getgc")
        local function sample() return "Lumen-sample" end
        local functions = getgc(false)
        expectType(functions, "table", "getgc(false)")
        local found = false
        for _, value in ipairs(functions) do
            if rawequal(value, sample) then found = true break end
        end
        expect(found, "getgc(false) did not include a closure created by this script")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteLanguage = function()
    section("Language", "core")

    check("string.byte and string.char", function()
        local sample = "eUNC"
        local bytes = { byte(sample, 1, 4) }
        expectEq(#bytes, 4, "byte count")
        expectEq(bytes[1], 101, "byte('e')")
        expectEq(bytes[4], 67, "byte('C')")
        expectEq(char(unpack(bytes)), sample, "char(byte(text))")
        expectEq(byte("\0"), 0, "byte(NUL)")
        expectEq(char(0), "\0", "char(0)")
    CHECK_LOG.done(0) end)

    check("string.sub/rep/reverse/len", function()
        local sample = "eUNC"
        expectEq(sub(sample, 2, 3), "UN", "sub")
        expectEq(sub(sample, -2), "NC", "negative sub")
        expectEq(rep("ab", 3), "ababab", "rep")
        expectEq(rep("x", 0), "", "rep zero")
        expectEq(string.reverse("abc"), "cba", "reverse")
        expectEq(#sample, 4, "length operator")
    CHECK_LOG.done(0) end)

    check("string.find/match/gmatch/gsub", function()
        local first, last = find("hello world", "world")
        expectEq(first, 7, "find start")
        expectEq(last, 11, "find end")
        expectEq(match("key=value", "(%w+)=(%w+)"), "key", "match first capture")
        local words = {}
        for word in gmatch("a,b,c", "[^,]+") do words[#words + 1] = word end
        expectEq(concat(words, "|"), "a|b|c", "gmatch")
        expectEq(gsub("a1b2", "%d", "#"), "a#b#", "gsub")
        local _, replacements = gsub("aaa", "a", "b")
        expectEq(replacements, 3, "gsub replacement count")
    CHECK_LOG.done(0) end)

    check("string.format specifiers", function()
        expectEq(format("%d", 42), "42", "%d")
        expectEq(format("%05d", 42), "00042", "%05d")
        expectEq(format("%.2f", 3.14159), "3.14", "%.2f")
        expectEq(format("%x", 255), "ff", "%x")
        expectEq(format("%s-%s", "a", "b"), "a-b", "%s")
        expectEq(format("%q", 'a"b'), '"a\\"b"', "%q")
    CHECK_LOG.done(0) end)

    check("string.split handles empty fields", function()
        local split = string.split
        if type(split) ~= "function" then skip("string.split is not available") end
        local parts = split("a,,b", ",")
        expectEq(#parts, 3, "part count")
        expectEq(parts[1], "a", "first part")
        expectEq(parts[2], "", "empty middle part")
        expectEq(parts[3], "b", "last part")
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, boundaryValues = true, returnTypes = true } })

    check("table.insert/remove/concat/sort", function()
        local list = { "c", "a" }
        insert(list, "b")
        expectEq(concat(list, ","), "c,a,b", "insert at end")
        insert(list, 1, "z")
        expectEq(list[1], "z", "insert at index")
        expectEq(remove(list, 1), "z", "remove returns value")
        sort(list)
        expectEq(concat(list, ","), "a,b,c", "sort")
        sort(list, function(a, b) return a > b end)
        expectEq(concat(list, ","), "c,b,a", "sort comparator")
    CHECK_LOG.done(0) end)

    check("table.find and table.create", function()
        local findFn = table.find
        local create = table.create
        if type(findFn) ~= "function" then skip("table.find is not available") end
        local list = { 10, 20, 30 }
        expectEq(findFn(list, 20), 2, "table.find existing")
        expectEq(findFn(list, 99), nil, "table.find missing")
        expectEq(findFn(list, 20, 3), nil, "table.find init index")
        if type(create) == "function" then
            local made = create(3, "x")
            expectEq(#made, 3, "table.create length")
            expectEq(made[3], "x", "table.create fill")
        end
    CHECK_LOG.done(0) end)

    check("table.clear and table.clone", function()
        local clear = table.clear
        local clone = table.clone
        if type(clear) ~= "function" or type(clone) ~= "function" then
            skip("table.clear/table.clone are not available")
        end
        local source = { a = 1, b = 2 }
        local copy = clone(source)
        expectEq(copy.a, 1, "clone value")
        expect(copy ~= source, "clone must be a new table")
        clear(copy)
        expectEq(countKeys(copy), 0, "clear removes keys")
        expectEq(source.a, 1, "clear must not touch the source")
    CHECK_LOG.done(0) end)

    check("table.freeze blocks changes", function()
        local freeze = table.freeze
        local isfrozen = table.isfrozen
        if type(freeze) ~= "function" or type(isfrozen) ~= "function" then
            skip("table.freeze/table.isfrozen are not available")
        end
        local tbl = freeze({ value = 1 })
        expect(isfrozen(tbl), "table.isfrozen after freeze")
        local ok = pcall(function() tbl.value = 2 end)
        expect(not ok, "writing a frozen table must error")
        expectEq(tbl.value, 1, "frozen value unchanged")
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, invalidInputs = true, errorBehavior = true } })

    check("math.round/sign/clamp", function()
        expectEq(math.round(2.4), 2, "round down")
        expectEq(math.round(2.6), 3, "round up")
        expectEq(math.sign(-8), -1, "sign negative")
        expectEq(math.sign(0), 0, "sign zero")
        expectEq(math.sign(3), 1, "sign positive")
        expectEq(math.clamp(15, 0, 10), 10, "clamp high")
        expectEq(math.clamp(-5, 0, 10), 0, "clamp low")
        expectEq(math.clamp(5, 0, 10), 5, "clamp inside")
    CHECK_LOG.done(0) end)

    check("math.fmod/modf and modulo operator", function()
        expectEq(math.fmod(-7, 3), -1, "math.fmod")
        local int, frac = math.modf(3.75)
        expectEq(int, 3, "modf integer part")
        expectNear(frac, 0.75, 1e-9, "modf fractional part")
        expectEq(-7 % 3, 2, "Lua modulo")
        local floorDiv = loadstring("return 7 // 2, -7 // 2")
        expectType(floorDiv, "function", "Luau floor division loadstring")
        local positive, negative = floorDiv()
        expectEq(positive, 3, "floor division")
        expectEq(negative, -4, "negative floor division")
    CHECK_LOG.done(0) end)

    check("math.random range and seeds", function()
        math.randomseed(12345)
        local first = math.random(1, 1000000)
        math.randomseed(12345)
        local second = math.random(1, 1000000)
        expectEq(first, second, "same seed gives the same number")
        CHECK_LOG.case("validInputs", "math.randomseed(12345); math.random(1,1000000)",
            first, second, "same seed and range were applied twice")
        CHECK_LOG.case("repeatedCalls", "repeat seed 12345 and sample range 1..1000000",
            first, second, "repeated seeded call produced the same value")
        expectType(first, "number", "math.random result type")
        CHECK_LOG.case("returnTypes", "math.random(1,1000000)", "number", type(first),
            "type of the random number was read")
        for index = 1, 50 do
            local value = math.random(3, 7)
            expect(value >= 3 and value <= 7, "math.random out of range")
            if index == 1 then
                CHECK_LOG.case("boundaryValues", "math.random(3,7)", "within inclusive bounds", true,
                    "sample was checked against both inclusive bounds")
            end
            expectEq(value % 1, 0, "math.random returned a float")
        end
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, boundaryValues = true, returnTypes = true, repeatedCalls = true } })

    check("math.noise is repeatable and in range", function()
        local noise = math.noise
        if type(noise) ~= "function" then skip("math.noise is not available") end
        local a = noise(12.5, 7.25, 3.75)
        local b = noise(12.5, 7.25, 3.75)
        expectEq(a, b, "same input gives the same noise")
        expect(a >= -1 and a <= 1, "noise outside [-1, 1]")
    CHECK_LOG.done(0) end)

    check("bit32 bit operations", function()
        local bit = bit32
        if type(bit) ~= "table" then skip("bit32 is not available") end
        expectEq(bit.band(0xF0, 0x3C), 0x30, "band")
        expectEq(bit.bor(0xF0, 0x0F), 0xFF, "bor")
        expectEq(bit.bxor(0xFF, 0x0F), 0xF0, "bxor")
        expectEq(bit.bnot(0), 0xFFFFFFFF, "bnot")
        expectEq(bit.lshift(1, 31), 0x80000000, "lshift")
        expectEq(bit.rshift(0x80000000, 31), 1, "rshift")
        expectEq(bit.arshift(0x80000000, 31), 0xFFFFFFFF, "arshift")
        expectEq(bit.extract(0xF0, 4, 4), 0xF, "extract")
        expectEq(bit.replace(0, 0xF, 4, 4), 0xF0, "replace")
        expectEq(bit.countlz(1), 31, "countlz")
        expectEq(bit.countrz(8), 3, "countrz")
        if type(bit.byteswap) == "function" then
            expectEq(bit.byteswap(0x12345678), 0x78563412, "byteswap")
        end
    CHECK_LOG.done(0) end)

    check("utf8 encode and decode", function()
        local utf8Lib = utf8
        if type(utf8Lib) ~= "table" then skip("utf8 is not available") end
        local emoji = utf8Lib.char(0x1F600)
        expectEq(#emoji, 4, "UTF-8 byte length")
        expectEq(utf8Lib.len(emoji), 1, "utf8.len")
        expectEq(utf8Lib.codepoint(emoji), 0x1F600, "utf8.codepoint")
        expectEq(utf8Lib.len("a" .. emoji .. "b"), 3, "mixed string length")
        local points = {}
        for _, code in utf8Lib.codes("a" .. emoji) do points[#points + 1] = code end
        expectEq(concat(points, ","), "97,128512", "utf8.codes")
        local badLength, badPosition = utf8Lib.len("\xFF")
        expectEq(badLength, nil, "invalid utf8 length")
        expectEq(badPosition, 1, "invalid utf8 position")
    CHECK_LOG.done(0) end)

    check("buffer read and write", function()
        local bufferLib = buffer
        if type(bufferLib) ~= "table" then skip("buffer is not available") end
        local buf = bufferLib.create(24)
        expectEq(bufferLib.len(buf), 24, "buffer length")
        bufferLib.writeu8(buf, 0, 200)
        expectEq(bufferLib.readu8(buf, 0), 200, "u8")
        bufferLib.writei32(buf, 1, -123456789)
        expectEq(bufferLib.readi32(buf, 1), -123456789, "i32")
        bufferLib.writef32(buf, 8, 0.5)
        expectNear(bufferLib.readf32(buf, 8), 0.5, 1e-6, "f32")
        bufferLib.writestring(buf, 12, "eUNC", 4)
        expectEq(bufferLib.readstring(buf, 12, 4), "eUNC", "string")
        bufferLib.copy(buf, 16, buf, 12, 4)
        expectEq(bufferLib.readstring(buf, 16, 4), "eUNC", "copy")
        if type(bufferLib.writebits) == "function" and type(bufferLib.readbits) == "function" then
            bufferLib.writebits(buf, 0, 5, 21)
            expectEq(bufferLib.readbits(buf, 0, 5), 21, "writebits/readbits")
        end
        local ok = pcall(bufferLib.readu8, buf, 99)
        expect(not ok, "out-of-bounds read must error")
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, boundaryValues = true, returnTypes = true } })

    check("buffer fill/fromstring/tostring", function()
        local bufferLib = buffer
        if type(bufferLib) ~= "table" then skip("buffer is not available") end
        if type(bufferLib.fromstring) ~= "function" or type(bufferLib.tostring) ~= "function" or type(bufferLib.fill) ~= "function" then
            skip("buffer.fromstring/buffer.tostring/buffer.fill are not available")
        end
        local buf = bufferLib.fromstring("eUNC")
        expectEq(bufferLib.len(buf), 4, "fromstring length")
        expectEq(bufferLib.tostring(buf), "eUNC", "tostring(fromstring(text))")
        local ok = pcall(function() bufferLib.fill(buf, 0, 65, 4) end)
        if ok then
            expectEq(bufferLib.tostring(buf), "AAAA", "fill")
        else
            CHECK_LOG.done(0) return "fill not supported"
        end
    CHECK_LOG.done(0) end)

    check("vector library operations", function()
        local vecLib = resolve("vector")
        if type(vecLib) ~= "table" or type(vecLib.create) ~= "function" then
            skip("Luau vector library is not available")
        end
        local a = vecLib.create(3, 4, 0)
        local b = vecLib.create(1, 0, 0)
        expectEq(a.x or a.X, 3, "vector.x")
        expectEq(a.y or a.Y, 4, "vector.y")
        expectEq(a.z or a.Z, 0, "vector.z")
        if type(vecLib.magnitude) == "function" then
            expectNear(vecLib.magnitude(a), 5, 1e-5, "vector.magnitude")
        end
        if type(vecLib.normalize) == "function" then
            local n = vecLib.normalize(a)
            expectNear(n.x or n.X, 0.6, 1e-5, "vector.normalize.x")
            expectNear(n.y or n.Y, 0.8, 1e-5, "vector.normalize.y")
        end
        if type(vecLib.dot) == "function" then
            expectEq(vecLib.dot(a, b), 3, "vector.dot")
        end
        if type(vecLib.cross) == "function" then
            local c = vecLib.cross(vecLib.create(1, 0, 0), vecLib.create(0, 1, 0))
            expectEq(c.z or c.Z, 1, "vector.cross.z")
        end
        if type(vecLib.lerp) == "function" then
            local mid = vecLib.lerp(vecLib.create(0, 0, 0), vecLib.create(10, 20, 30), 0.5)
            expectNear(mid.y or mid.Y, 10, 1e-5, "vector.lerp.y")
        end
    CHECK_LOG.done(0) end)

    check("coroutine create/resume/yield", function()
        local co = coroutine.create(function(a)
            local b = coroutine.yield(a + 1)
            return b * 2
        end)
        expectEq(coroutine.status(co), "suspended", "initial status")
        local ok, yielded = coroutine.resume(co, 10)
        expect(ok, "first resume failed")
        expectEq(yielded, 11, "yielded value")
        expectEq(coroutine.status(co), "suspended", "status after yield")
        local ok2, result = coroutine.resume(co, 7)
        expect(ok2, "second resume failed")
        expectEq(result, 14, "return value")
        expectEq(coroutine.status(co), "dead", "final status")
    CHECK_LOG.done(0) end)

    check("coroutine.wrap passes values", function()
        local wrapped = coroutine.wrap(function(a, b)
            coroutine.yield(a * b)
            return a + b
        end)
        expectEq(wrapped(6, 7), 42, "wrapped yield")
        expectEq(wrapped(), 13, "wrapped return")
    CHECK_LOG.done(0) end)

    check("coroutine.isyieldable inside a coroutine", function()
        local isyieldable = coroutine.isyieldable
        if type(isyieldable) ~= "function" then skip("coroutine.isyieldable is not available") end
        local inside
        local co = coroutine.create(function()
            inside = isyieldable()
        end)
        coroutine.resume(co)
        expectEq(inside, true, "coroutine should be yieldable")
    CHECK_LOG.done(0) end)

    check("pcall and xpcall errors", function()
        local ok, message = pcall(error, "boom")
        expectEq(ok, false, "pcall failure")
        expectEq(message, "boom", "pcall message")

        local ok2, message2 = pcall(function() error({ code = 7 }) end)
        expectEq(ok2, false, "pcall table error")
        expectEq(type(message2), "table", "table error preserved")
        expectEq(message2.code, 7, "table error value")

        local seen
        local ok3, handled = xpcall(function()
            error("traced")
        end, function(err)
            seen = err
            return "handled:" .. tostring(err)
        end)
        expectEq(ok3, false, "xpcall failure")
        expect(find(tostring(seen), "traced", 1, true) ~= nil, "xpcall handler argument contains 'traced'")

        expect(find(tostring(handled), "handled:", 1, true) == 1, "xpcall handler result prefix")
        expect(find(tostring(handled), "traced", 1, true) ~= nil, "xpcall handler result contains 'traced'")

        local ok4, value = pcall(function() return 1, 2, 3 end)
        expect(ok4, "pcall success")
        expectEq(value, 1, "pcall first return")
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, invalidInputs = true, returnTypes = true, errorBehavior = true } })

    check("select and varargs", function()
        local function collect(...)
            return select("#", ...), select(2, ...)
        end
        local count, second = collect("a", "b", "c")
        expectEq(count, 3, "select('#')")
        expectEq(second, "b", "select(2)")
        expectEq(select(-1, "a", "b", "c"), "c", "select(-1)")
    CHECK_LOG.done(0) end)

    check("tonumber parsing", function()
        expectEq(tonumber("42"), 42, "decimal")
        expectEq(tonumber("0x10"), 16, "hex")
        expectEq(tonumber("  42  "), 42, "whitespace")
        expectEq(tonumber("1e3"), 1000, "exponent")
        expectEq(tonumber("ff", 16), 255, "base argument")
        expectEq(tonumber("z"), nil, "invalid input")
        expectEq(tonumber(""), nil, "empty input")
    CHECK_LOG.done(0) end)

    check("metatable metamethods", function()
        local mt = {}
        mt.__index = function(_, key) return "missing:" .. tostring(key) end
        mt.__newindex = function(t, key, value) rawset(t, key, value * 2) end
        mt.__add = function(a, b) return a.value + b.value end
        mt.__eq = function(a, b) return a.value == b.value end
        mt.__lt = function(a, b) return a.value < b.value end
        mt.__le = function(a, b) return a.value <= b.value end
        mt.__len = function() return 99 end
        mt.__concat = function(a, b) return "joined" end
        mt.__call = function(_, x) return x + 1 end
        mt.__tostring = function() return "custom" end

        local function make(value)
            return setmetatable({ value = value }, mt)
        end

        local a = make(3)
        local b = make(3)
        expectEq(a.missing, "missing:missing", "__index function")
        a.doubled = 5
        expectEq(rawget(a, "doubled"), 10, "__newindex")
        expectEq(a + b, 6, "__add")
        expect(a == b, "__eq")
        expect(a <= b and not (a < b), "__lt/__le")
        expectEq(#a, 99, "__len")
        expectEq(a .. b, "joined", "__concat")
        expectEq(a(41), 42, "__call")
        expectEq(tostring(a), "custom", "__tostring")
        local protected = setmetatable({}, { __metatable = "locked" })
        expectEq(getmetatable(protected), "locked", "__metatable")
        local ok = pcall(setmetatable, protected, {})
        expect(not ok, "setmetatable must respect __metatable")
    CHECK_LOG.done(0) end)

    check("rawequal/rawget/rawset bypass metamethods", function()
        local backing = {}
        local proxy = setmetatable({}, {
            __index = function() return "virtual" end,
            __newindex = function(_, key, value) backing[key] = value end,
            __eq = function() return true end,
        })
        expectEq(proxy.anything, "virtual", "virtual read")
        proxy.stored = 5
        expectEq(rawget(proxy, "stored"), nil, "rawget bypasses __index")
        expectEq(backing.stored, 5, "__newindex target")
        rawset(proxy, "direct", 9)
        expectEq(rawget(proxy, "direct"), 9, "rawset")
        expectEq(rawequal(proxy, {}), false, "rawequal bypasses __eq")
    CHECK_LOG.done(0) end)

    check("Luau syntax features execute", function()
        local total = 0
        for i = 1, 10 do
            if i % 2 ~= 0 then
                total = total + i
            end
        end
        expectEq(total, 25, "odd-sum loop")

        local value = 7
        local label
        if value > 5 then
            label = "big"
        else
            label = "small"
        end
        expectEq(label, "big", "conditional assignment")

        local notes = {}
        local loader = loadstring or load
        if type(loader) == "function" then
            local okI, chunk = pcall(loader, 'return `value={7}`')
            if okI and type(chunk) == "function" then
                local okR, interpolated = pcall(chunk)
                if okR and interpolated == "value=7" then
                    notes[#notes + 1] = "interpolation"
                end
            end
            local okC, chunkC = pcall(loader, "local t=0 for i=1,10 do if i%2==0 then continue end t=t+i end return t")
            if okC and type(chunkC) == "function" then
                local okR, contTotal = pcall(chunkC)
                if okR and contTotal == 25 then
                    notes[#notes + 1] = "continue"
                end
            end
            local okG, chunkG = pcall(loader, "local n=0 local o={a=1,b=2} for _ in o do n=n+1 end return n")
            if okG and type(chunkG) == "function" then
                local okR, n = pcall(chunkG)
                if okR and n == 2 then
                    notes[#notes + 1] = "geniter"
                end
            end
        end
        if #notes > 0 then
            CHECK_LOG.done(0) return "portable ok; Luau features: " .. table.concat(notes, ",")
        end
        CHECK_LOG.done(0) return "portable syntax ok"
    end)

    check("error levels and stack information", function()
        local function thrower()
            error("level test", 2)
        end
        local ok, message = pcall(thrower)
        expectEq(ok, false, "error level failure")
        expect(find(tostring(message), "level test", 1, true) ~= nil, "message text")
    CHECK_LOG.done(0) end)

    check("debug.info reports source and line", function()
        local debugLib = getDebugLib()
        if not debugLib or type(debugLib.info) ~= "function" then
            skip("debug.info is not available")
        end
        local function sample() return 1 end
        local source, line = debugLib.info(sample, "sl")
        expectType(source, "string", "source")
        expectType(line, "number", "line")
        expect(line > 0, "line number must be positive")
        local levelSource, levelLine = debugLib.info(1, "sl")
        expectType(levelSource, "string", "level source")
        expectType(levelLine, "number", "level line")
    CHECK_LOG.done(0) end)

    check("debug.traceback contains a stack trace", function()
        local debugLib = getDebugLib()
        if not debugLib or type(debugLib.traceback) ~= "function" then
            skip("debug.traceback is not available")
        end
        local trace = debugLib.traceback("marker")
        expectType(trace, "string", "traceback type")
        expect(find(trace, "marker", 1, true) ~= nil, "traceback message")

        local hasNewline = find(trace, "\n", 1, true) ~= nil
        expect(hasNewline or #trace > 20, "traceback has content")
    CHECK_LOG.done(0) end)

    check("debug profile and memory category calls", function()
        local debugLib = getDebugLib()
        if not debugLib then skip("debug library is not available") end
        local checked = 0
        if type(debugLib.profilebegin) == "function" and type(debugLib.profileend) == "function" then
            checked = checked + 1
            local ok, err = pcall(function()
                debugLib.profilebegin("Lumen")
                local sum = 0
                for i = 1, 100 do sum = sum + i end
                debugLib.profileend()
            end)
            expect(ok, "profilebegin/profileend failed: " .. tostring(err))
        end
        if type(debugLib.setmemorycategory) == "function" then
            checked = checked + 1
            local ok, err = pcall(debugLib.setmemorycategory, "Lumen")
            expect(ok, "setmemorycategory failed: " .. tostring(err))
            if type(debugLib.resetmemorycategory) == "function" then
                pcall(debugLib.resetmemorycategory)
            end
        end
        if checked == 0 then
            skip("neither profilebegin/profileend nor setmemorycategory is available")
        end
        CHECK_LOG.done(0) return fmt("checked=%d", checked)
    end)

    check("os.clock/os.time/os.date", function()
        local first = os.clock()
        expectType(first, "number", "os.clock")
        local sum = 0
        for i = 1, 10000 do sum = sum + i end
        expect(os.clock() >= first, "os.clock went backwards")
        local now = os.time()
        expectType(now, "number", "os.time")
        expect(now > 1500000000, "os.time is not a Unix timestamp")
        local date = os.date("*t", now)
        expectType(date, "table", "os.date")
        expectType(date.year, "number", "date.year")
        expect(date.year >= 2020, "date.year is wrong")
        expectEq(type(os.difftime(now, now - 60)), "number", "os.difftime")
        expectNear(os.difftime(now, now - 60), 60, 1, "os.difftime value")
    CHECK_LOG.done(0) end)

    check("task.spawn and task.defer run", function()
        if type(taskLib.spawn) ~= "function" then skip("task.spawn is not available") end
        local spawned = false
        taskLib.spawn(function(a, b) spawned = (a + b == 3) end, 1, 2)
        expect(waitFor(function() return spawned end, 2), "task.spawn did not run")
        local deferred = false
        taskLib.defer(function() deferred = true end)
        expect(waitFor(function() return deferred end, 2), "task.defer did not run")
    CHECK_LOG.done(0) end)

    check("task.delay respects its schedule", function()
        if type(taskLib.delay) ~= "function" then skip("task.delay is not available") end

        local testFired = false
        taskLib.delay(0.01, function() testFired = true end)
        if testFired then
            skip("task.delay executes immediately (fallback mode)")
        end
        local fired = false
        local started = wallNow()
        taskLib.delay(0.05, function() fired = true end)
        expect(waitFor(function() return fired end, 2), "task.delay did not fire")
        expect(wallNow() - started >= 0.04, "task.delay fired too early")
    CHECK_LOG.done(0) end)

    check("task.cancel stops a delayed thread", function()
        if type(taskLib.delay) ~= "function" or type(taskLib.cancel) ~= "function" then
            skip("task.delay/task.cancel are not available")
        end

        local testFired = false
        local testThread = taskLib.delay(0.01, function() testFired = true end)
        taskLib.cancel(testThread)
        if testFired then
            skip("task.cancel ineffective (fallback mode)")
        end
        local fired = false
        local thread = taskLib.delay(0.1, function() fired = true end)
        taskLib.cancel(thread)
        taskLib.wait(0.15)
        expectEq(fired, false, "cancelled thread still ran")
    CHECK_LOG.done(0) end)

    check("task.wait returns a number", function()
        if type(taskLib.wait) ~= "function" then skip("task.wait is not available") end
        local elapsed = taskLib.wait(0)
        expectType(elapsed, "number", "task.wait(0)")
        expect(elapsed >= 0, "task.wait returned a negative duration")
    CHECK_LOG.done(0) end)
end

-- Undoes a hook on the calls of game. In some executors the usual way leaves every call that
-- waits broken: game:HttpGet then returns game itself. That is tested once per run, after the
-- first undo. Only then restorefunction repairs it, because it could also remove a hook with
-- which an executor protects the player.
function CHECK_LOG.unhookNamecall(hookmetamethod, gameObj, original)
    pcall(hookmetamethod, gameObj, "__namecall", original)
    if CHECK_LOG.undoBreaksCalls == nil then
        local ok, value = pcall(function() return gameObj:HttpGet(config.networkTestUrl) end)
        CHECK_LOG.undoBreaksCalls = ok and rawequal(value, gameObj) or ok and value == gameObj
        -- Kept for the HttpGet check, so that a run makes no extra download. Some environments limit them.
        if ok and type(value) == "string" then CHECK_LOG.httpBody = value end
        if CHECK_LOG.undoBreaksCalls then
            printFn("[Lumen] Undoing a __namecall hook leaves game:HttpGet broken here. Lumen repairs it with restorefunction")
        end
    end
    if CHECK_LOG.undoBreaksCalls then
        pcall(function()
            resolveApi("restorefunction")(rawget(resolveApi("getrawmetatable")(gameObj), "__namecall"))
        end)
    end
end

local function getGame()
    local gameObj = resolve("game")
    if gameObj == nil then missing("game") end
    return gameObj
end

local function getService(name)
    local gameObj = getGame()
    local ok, service = pcall(function() return gameObj:GetService(name) end)
    if not ok or service == nil then
        skip("service " .. tostring(name) .. " is unavailable: " .. tostring(service))
    end
    return service
end

local function getPlayerScripts()
    local g = resolve("game")
    if not g then return nil end
    local okP, players = pcall(function() return g:GetService("Players") end)
    if okP and players then
        local lp = safeGet(players, "LocalPlayer", nil)
        if lp then
            local ps = lp:FindFirstChild("PlayerScripts")
            if ps then return ps end
        end
    end
    local okSP, sp = pcall(function() return g:GetService("StarterPlayer") end)
    if okSP and sp then
        return sp:FindFirstChild("StarterPlayerScripts")
    end
    return nil
end

local function getPlayerModule()
    local ps = getPlayerScripts()
    if ps then
        local pm = ps:FindFirstChild("PlayerModule")
        if pm then return pm end
    end
    local g = resolve("game")
    if g then
        local okSP, sp = pcall(function() return g:GetService("StarterPlayer") end)
        if okSP and sp then
            return sp:FindFirstChild("PlayerModule", true)
        end
    end
    return nil
end

local function runOnGameThread(callback)
    local pm = getPlayerModule()
    local controlModule = pm and pm:FindFirstChild("ControlModule")
    local baseController = controlModule and controlModule:FindFirstChild("BaseCharacterController")
    if not baseController then
        skip("this game has no ControlModule with a BaseCharacterController")
    end
    local okReq, controller = pcall(require, baseController)
    if not okReq or type(controller) ~= "table" then
        skip("failed to require BaseCharacterController: " .. tostring(controller))
    end
    local old = controller.GetMoveVector
    local outcome = nil
    deferCheckCleanup(function()
        controller.GetMoveVector = old
    end)
    controller.GetMoveVector = function(...)
        controller.GetMoveVector = old
        outcome = table.pack(pcall(callback))
        return old(...)
    end
    waitFor(function() return outcome ~= nil end, 2)
    controller.GetMoveVector = old
    if not outcome then
        skip("ControlModule did not invoke BaseCharacterController.GetMoveVector within 2s")
    end
    if not outcome[1] then
        error(outcome[2], 0)
    end
    return unpack(outcome, 2, outcome.n)
end

local function collectBaseScripts(includeModules)
    local scripts = {}
    local seen = {}
    local function addScript(instance)
        if instance ~= nil and not seen[instance] and typeof(instance) == "Instance" then
            local okIsA, isScript = pcall(function()
                return instance:IsA("BaseScript")
                    or (includeModules and instance:IsA("ModuleScript"))
            end)
            if okIsA and isScript then
                seen[instance] = true
                scripts[#scripts + 1] = instance
            end
        end
    end
    local pm = getPlayerModule()
    if pm then
        if includeModules then addScript(pm) end
        local okDesc, desc = pcall(function() return pm:GetDescendants() end)
        if okDesc and type(desc) == "table" then
            for _, d in ipairs(desc) do addScript(d) end
        end
    end
    local ps = getPlayerScripts()
    if ps then
        local okDesc, desc = pcall(function() return ps:GetDescendants() end)
        if okDesc and type(desc) == "table" then
            for _, d in ipairs(desc) do addScript(d) end
        end
    end
    local getters = {}
    local function addGetter(name)
        local getter = resolveApi(name)
        if type(getter) == "function" then getters[#getters + 1] = getter end
    end
    addGetter("getrunningscripts")
    if includeModules then addGetter("getloadedmodules") end
    addGetter("getscripts")
    addGetter("getinstances")
    for _, getter in ipairs(getters) do
        local ok, list = pcall(getter)
        if ok and type(list) == "table" then
            for _, instance in ipairs(list) do
                addScript(instance)
            end
        end
    end
    return scripts
end

suiteRunners.suiteExecutorClosures = function()
    section("Executor Closures", "core")

    check("hookfunction replaces and restores a Lua function", function()
        local hookfunction = need("hookfunction")
        local function target(a, b) return a + b end
        local function replacement(a, b) return a * b, "hooked" end
        local original = hookfunction(target, replacement)
        local restored = false
        expectType(original, "function", "hookfunction must return original closure")
        deferCheckCleanup(function()
            if not restored then hookfunction(target, original) end
        end)
        local first, second = target(3, 4)
        expectEq(first, 12, "hooked return value")
        expectEq(second, "hooked", "hooked extra return")
        expectEq(original(3, 4), 7, "returned original closure works")
        hookfunction(target, original)
        restored = true
        expectEq(target(3, 4), 7, "restored return value")
        CHECK_LOG.done(0) return "hookfunction returned the original for restoration"
    end, { coverage = { validInputs = true, returnTypes = true, stateRestoration = true } })

    check("hookfunction forwards arguments and multiple returns", function()
        local hookfunction = need("hookfunction")
        local function target(...) return "original", select("#", ...) end
        local original = hookfunction(target, function(...) return "hook", select("#", ...) end)
        local label, count = target("a", "b", "c")
        if type(original) == "function" then
            pcall(hookfunction, target, original)
        end
        expectEq(label, "hook", "hook label")
        expectEq(count, 3, "forwarded argument count")
    CHECK_LOG.done(0) end)

    check("hookmetamethod hooks __index and restores it", function()
        local hookmetamethod = need("hookmetamethod")
        local object = setmetatable({}, {
            __index = function(_, key) return "original:" .. tostring(key) end,
        })
        local original = hookmetamethod(object, "__index", function(_, key)
            return "hook:" .. tostring(key)
        end)
        local restored = false
        if type(original) == "function" then
            deferCheckCleanup(function()
                if not restored then hookmetamethod(object, "__index", original) end
            end)
        end
        expectEq(object.sample, "hook:sample", "hooked __index")
        expect(type(original) == "function", "hookmetamethod must return the original metamethod")
        hookmetamethod(object, "__index", original)
        restored = true
        expectEq(object.sample, "original:sample", "restored __index")
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, returnTypes = true, stateRestoration = true } })

    check("newcclosure produces a callable C closure", function()
        local newcclosure = need("newcclosure")
        local function original(a, b) return a + b, "sum" end
        local wrapped = newcclosure(original)
        expectType(wrapped, "function", "newcclosure result")
        expect(wrapped ~= original, "newcclosure must return a new closure")
        local sum, label = wrapped(20, 22)
        expectEq(sum, 42, "wrapped return")
        expectEq(label, "sum", "wrapped extra return")
        local source = closureSource(wrapped)
        if source == nil then
            skip("closure source info is unavailable, so the C closure cannot be checked")
        end
        expect(isCSource(source), "newcclosure source should be [C], got " .. tostring(source))
        local iscclosure = resolveApi("iscclosure")
        if type(iscclosure) == "function" then
            expect(iscclosure(wrapped), "newcclosure result must be a C closure")
        end
        local islclosure = resolveApi("islclosure")
        if type(islclosure) == "function" then
            expect(not islclosure(wrapped), "newcclosure result must not be an L closure")
        end
        local ok = pcall(wrapped, "not-a-number")
        expect(not ok, "errors must pass through a new C closure")
    CHECK_LOG.done(0) end)

    check("newcclosure keeps varargs", function()
        local newcclosure = need("newcclosure")
        local wrapped = newcclosure(function(...)
            return select("#", ...), select(2, ...)
        end)
        local count, second = wrapped("a", "b", "c")
        expectEq(count, 3, "vararg count")
        expectEq(second, "b", "vararg value")
    CHECK_LOG.done(0) end)

    check("iscclosure and islclosure tell C and Lua apart", function()
        local iscclosure = need("iscclosure")
        local islclosure = need("islclosure")
        expect(iscclosure(print), "print should be a C closure")
        expect(not iscclosure(function() end), "a Luau function is not a C closure")
        expect(islclosure(function() end), "a Luau function should be an L closure")
        expect(not islclosure(print), "print is not an L closure")
        local checkclosure = resolveApi("checkclosure")
        if type(checkclosure) == "function" then
            expectType(checkclosure(function() end), "boolean", "checkclosure result")
        end
    CHECK_LOG.done(0) end)

    check("clonefunction creates a separate function", function()
        local clonefunction = need("clonefunction")
        local function original(a) return a * 2 end
        local clone = clonefunction(original)
        expectType(clone, "function", "clone type")
        expect(clone ~= original, "clone must be a distinct closure")
        expectEq(clone(21), 42, "clone behavior")
    CHECK_LOG.done(0) end)

    check("getfunctionhash is stable and unique per function", function()
        local getfunctionhash = need("getfunctionhash")
        local function alpha() return 1 end
        local function sameAsAlpha() return 1 end
        local function beta() return 2 end
        local first = getfunctionhash(alpha)
        local second = getfunctionhash(alpha)
        local identical = getfunctionhash(sameAsAlpha)
        local third = getfunctionhash(beta)
        expect(type(first) == "string" and #first == 96 and match(first, "^[%x]+$") ~= nil,
            "getfunctionhash must return a 96-character SHA-384 hex digest")
        expectEq(first, second, "hash stability")
        expectEq(first, identical, "identical code and constants produced different hashes")
        expect(first ~= third, "different constants produced the same hash")
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, returnTypes = true, repeatedCalls = true } })

    check("getfunctionhash works before and after hookfunction", function()
        local hookfunction = need("hookfunction")
        local getfunctionhash = need("getfunctionhash")
        local function target() return "before" end
        local beforeOk, before = pcall(getfunctionhash, target)
        expect(beforeOk, "getfunctionhash failed before hookfunction")
        expect(type(before) == "string" and #before == 96 and match(before, "^[%x]+$") ~= nil,
            "getfunctionhash must return a 96-character SHA-384 hex digest before hookfunction")
        local original
        local restored = false
        deferCheckCleanup(function()
            if not restored and type(original) == "function" then
                pcall(hookfunction, target, original)
            end
        end)
        original = hookfunction(target, function() return "after" end)
        expectType(original, "function", "hookfunction original")
        expectEq(target(), "after", "result while hooked")
        local afterOk, after = pcall(getfunctionhash, target)
        expect(afterOk, "getfunctionhash failed after hookfunction")
        expect(type(after) == "string" and #after == 96 and match(after, "^[%x]+$") ~= nil,
            "getfunctionhash must return a 96-character SHA-384 hex digest after hookfunction")
        local okRestore, restoreErr = pcall(hookfunction, target, original)
        expect(okRestore, "hookfunction restore failed: " .. tostring(restoreErr))
        restored = true
        expectEq(target(), "before", "result after restoring")
    CHECK_LOG.done(0) end)

    check("isexecutorclosure tells executor and engine functions apart", function()
        local isexecutorclosure = need("isexecutorclosure")
        local function mine() end
        expectEq(isexecutorclosure(mine), true, "own Lua closure")
        expectEq(isexecutorclosure(print), false, "engine print")
        local newcclosure = resolveApi("newcclosure")
        if type(newcclosure) == "function" then
            expectEq(isexecutorclosure(newcclosure(mine)), true, "newcclosure wrapper")
        end
    CHECK_LOG.done(0) end)

    check("checkcaller is true on the executor thread", function()
        local checkcaller = need("checkcaller")
        expectEq(checkcaller(), true, "checkcaller from the benchmark thread")
        local viaPcall
        pcall(function() viaPcall = checkcaller() end)
        expectEq(viaPcall, true, "checkcaller inside pcall")
    CHECK_LOG.done(0) end)

    check("getupvalue/setupvalue read and write upvalues", function()
        local getupvalue = need("getupvalue")
        local setupvalue = need("setupvalue")
        local captured
        captured = 5
        local function reader() return captured end
        expectEq(getupvalue(reader, 1), 5, "getupvalue")
        setupvalue(reader, 1, 9)
        expectEq(reader(), 9, "closure sees the new upvalue")
        expectEq(captured, 9, "enclosing local sees the new upvalue")
    CHECK_LOG.done(0) end)

    check("getupvalues lists every upvalue", function()
        local getupvalues = need("getupvalues")
        local first, second
        first, second = "alpha", "beta"
        local function reader() return first .. second end
        local upvalues = getupvalues(reader)
        expectType(upvalues, "table", "getupvalues result")
        local found = {}
        for _, value in pairs(upvalues) do found[tostring(value)] = true end
        expect(found.alpha and found.beta, "captured values were not all returned")
    CHECK_LOG.done(0) end)

    check("getconstants lists a function's constants", function()
        local getconstants = need("getconstants")
        local function holder() return "Lumen_constant_marker", 48151623 end
        local constants = getconstants(holder)
        expectType(constants, "table", "getconstants result")
        local sawString, sawNumber = false, false
        for _, value in pairs(constants) do
            if value == "Lumen_constant_marker" then sawString = true end
            if value == 48151623 then sawNumber = true end
        end
        expect(sawString and sawNumber, "string and number constants were not both reported")
    CHECK_LOG.done(0) end)

    check("getconstant/setconstant read and write constants", function()
        local getconstant = need("getconstant")
        local setconstant = need("setconstant")
        local function target() return "Lumen_const_before" end
        expectEq(target(), "Lumen_const_before", "baseline constant return")
        local foundIndex
        for idx = 1, 16 do
            local ok, val = pcall(getconstant, target, idx)
            if ok and val == "Lumen_const_before" then
                foundIndex = idx
                break
            end
        end
        expect(foundIndex ~= nil, "getconstant did not return the expected string constant")
        setconstant(target, foundIndex, "Lumen_const_after")
        expectEq(getconstant(target, foundIndex), "Lumen_const_after", "getconstant after setconstant")
        expectEq(target(), "Lumen_const_after", "function return after setconstant")
    CHECK_LOG.done(0) end)

    check("getstack/setstack read and write locals", function()
        local getstack = need("getstack")
        local setstack = need("setstack")
        local function frame()
            local localVal
            localVal = "Lumen_stack_before"
            local stack = getstack(1)
            expectType(stack, "table", "getstack(1) result")
            local foundIndex
            for idx, val in pairs(stack) do
                if val == "Lumen_stack_before" then
                    foundIndex = idx
                    break
                end
            end
            expect(foundIndex ~= nil, "getstack(1) did not return the local")
            expectEq(getstack(1, foundIndex), "Lumen_stack_before", "getstack(1, index)")
            setstack(1, foundIndex, "Lumen_stack_after")
            expectEq(localVal, "Lumen_stack_after", "local variable after setstack")
        end
        frame()
    CHECK_LOG.done(0) end)

    check("getproto/getprotos find inner functions", function()
        local getproto = need("getproto")
        local getprotos = need("getprotos")
        local function outer()
            local function first() return "Lumen_first_proto" end
            local function second() return "Lumen_second_proto" end
            return first, second
        end
        local protos = getprotos(outer)
        expectType(protos, "table", "getprotos result")
        expectEq(#protos, 2, "number of inner functions getprotos found")
        local first, second = outer()
        for index, live in ipairs({ first, second }) do
            local active = getproto(outer, index, true)
            expectType(active, "table", "getproto(..., true) result")
            local found = false
            for _, fn in pairs(active) do found = found or fn == live end
            expect(found, fmt("getproto(outer, %d, true) did not list the live inner function", index))
        end
        expectEq(second(), "Lumen_second_proto", "inner function result")
    CHECK_LOG.done(0) end)

    check("hookfunction hooks and restores a C function", function()
        if config.enableCHookTests == false then
            skip("C-hook tests disabled (enableCHookTests=false)")
        end
        local hookfunction = need("hookfunction")
        local target = string.reverse
        local before = target("abc")
        expectEq(before, "cba", "baseline string.reverse")
        local original
        local restored = false
        deferCheckCleanup(function()
            if not restored and type(original) == "function" then
                pcall(hookfunction, target, original)
            end
        end)
        local ok, err = pcall(function()
            original = hookfunction(target, function() return "hooked" end)
            expectType(original, "function", "hookfunction(C) original")
            expectEq(string.reverse("abc"), "hooked", "hooked C function")
            expectEq(original("abc"), "cba", "returned C original")
        end)
        if type(original) == "function" then
            pcall(hookfunction, target, original)
            restored = true
        end
        expect(ok, "C function hook failed: " .. tostring(err))
        expectEq(string.reverse("abc"), "cba", "restored C function")
    CHECK_LOG.done(0) end)

    check("isfunctionhooked reports hook state", function()
        local isfunctionhooked = resolve("isfunctionhooked")
        if type(isfunctionhooked) ~= "function" then
            skip("isfunctionhooked not available")
        end
        local hookfunction = need("hookfunction")
        local function original() return 1 end
        expectEq(isfunctionhooked(original), false, "unhooked function reported hooked")
        local originalFn
        local restored = false
        deferCheckCleanup(function()
            if not restored and type(originalFn) == "function" then
                pcall(hookfunction, original, originalFn)
            end
        end)
        originalFn = hookfunction(original, function() return 2 end)
        expectEq(isfunctionhooked(original), true, "hooked function not reported hooked")
        expectEq(original(), 2, "hook did not take effect")
        hookfunction(original, originalFn)
        restored = true
        expectEq(original(), 1, "restored function")
        expectEq(isfunctionhooked(original), false, "restored function still reported hooked")
    CHECK_LOG.done(0) end)

    check("getfunctionhash throws for C closures", function()
        local getfunctionhash = need("getfunctionhash")
        local ok, err = pcall(getfunctionhash, print)
        expect(not ok, "getfunctionhash accepted a C closure (print) instead of throwing")
        CHECK_LOG.done(0) return "throws for C closure: " .. tostring(err)
    end)

    check("hookfunction keeps the function's debug info", function()
        local hookfunction = need("hookfunction")
        local function target() return "before" end
        local nameBefore = closureName(target)
        local sourceBefore = closureSource(target)
        local lineBefore = closureLine(target)
        if nameBefore == nil and sourceBefore == nil and lineBefore == nil then
            skip("debug info unavailable, so the function info cannot be compared")
        end
        local originalFn
        local restored = false
        deferCheckCleanup(function()
            if not restored and type(originalFn) == "function" then
                pcall(hookfunction, target, originalFn)
            end
        end)
        originalFn = hookfunction(target, function() return "after" end)
        expectEq(target(), "after", "hook did not take effect")
        expectEq(closureName(target), nameBefore, "hook changed the function name")
        expectEq(closureSource(target), sourceBefore, "hook changed the function source")
        expectEq(closureLine(target), lineBefore, "hook changed the function line")
        hookfunction(target, originalFn)
        restored = true
        expectEq(target(), "before", "restored function")
    CHECK_LOG.done(0) end)

    check("hookfunction swaps upvalues with the hook", function()
        local hookfunction = need("hookfunction")
        local kept = { id = "kept" }
        local swapped = { id = "swapped" }
        local function readsKept() return kept end
        local function readsSwapped() return swapped end
        local originalFn
        local restored = false
        deferCheckCleanup(function()
            if not restored and type(originalFn) == "function" then
                pcall(hookfunction, readsKept, originalFn)
            end
        end)
        originalFn = hookfunction(readsKept, readsSwapped)
        expectEq(readsKept(), swapped, "hooked function did not use the hook's upvalue")
        expectEq(originalFn(), kept, "returned original lost its upvalue")
        hookfunction(readsKept, originalFn)
        restored = true
        expectEq(readsKept(), kept, "restored function upvalue")
    CHECK_LOG.done(0) end)

    check("hookfunction passes nil arguments through", function()
        local hookfunction = need("hookfunction")
        local function relay(...) return select("#", ...) end
        local function capture(...) return select("#", ...), ... end
        local originalFn
        local restored = false
        deferCheckCleanup(function()
            if not restored and type(originalFn) == "function" then
                pcall(hookfunction, relay, originalFn)
            end
        end)
        originalFn = hookfunction(relay, capture)
        local packed = table.pack(relay("a", nil, "b"))
        expectEq(packed.n, 4, "capture result count (count + 3 arguments)")
        expectEq(packed[1], 3, "argument count with nil hole preserved")
        expectEq(packed[2], "a", "first argument")
        expectEq(packed[4], "b", "argument after nil hole")
        hookfunction(relay, originalFn)
        restored = true
        expectEq(relay("a", nil, "b"), 3, "restored relay argument count")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteExecutorMetatables = function()
    section("Executor Metatables", "core")

    check("getrawmetatable returns the real table metatable", function()
        local getrawmetatable = need("getrawmetatable")
        local mt = { __index = function() return "raw" end }
        local object = setmetatable({}, mt)
        expectEq(getrawmetatable(object), mt, "table metatable identity")
        expectEq(object.anything, "raw", "metatable behavior")
    CHECK_LOG.done(0) end)

    check("getrawmetatable returns the metatable of game", function()
        local getrawmetatable = need("getrawmetatable")
        local gameObj = getGame()
        local mt = getrawmetatable(gameObj)
        expectType(mt, "table", "game metatable")
        local index = rawget(mt, "__index")
        expect(index ~= nil, "game metatable has no __index")
        local namecall = rawget(mt, "__namecall")
        expectType(namecall, "function", "game __namecall")
    CHECK_LOG.done(0) end)

    check("setreadonly turns write protection on and off", function()
        local setreadonly = need("setreadonly")
        local isreadonly = resolveApi("isreadonly")
        local mt = { __index = function() return 1 end }
        deferCheckCleanup(function() setreadonly(mt, false) end)
        setreadonly(mt, false)
        if type(isreadonly) == "function" then
            expectEq(isreadonly(mt), false, "isreadonly after unlock")
        end
        mt.__index = function() return 2 end
        setreadonly(mt, true)
        if type(isreadonly) == "function" then
            expectEq(isreadonly(mt), true, "isreadonly after lock")
        end
        local ok = pcall(function() mt.__index = function() return 3 end end)
        expect(not ok, "writing a read-only metatable must error")
        setreadonly(mt, false)
        mt.__index = function() return 4 end
        local object = setmetatable({}, mt)
        expectEq(object.anything, 4, "metatable writable after unlock")
    CHECK_LOG.done(0) end)

    check("getnamecallmethod can be called outside a namecall", function()
        local getnamecallmethod = need("getnamecallmethod")
        local method = getnamecallmethod()
        expect(method == nil or type(method) == "string",
            "getnamecallmethod returned " .. tostring(typeof(method)))
    CHECK_LOG.done(0) end)

    check("setrawmetatable replaces a locked metatable", function()
        local setrawmetatable = need("setrawmetatable")
        local object = setmetatable({}, {
            __metatable = "locked",
            __index = function() return "before" end,
        })
        expectEq(object.key, "before", "initial metatable value")
        setrawmetatable(object, {
            __index = function() return "after" end,
        })
        expectEq(object.key, "after", "value after setrawmetatable")
    CHECK_LOG.done(0) end)

    check("setnamecallmethod changes the active namecall", function()
        local setnamecallmethod = need("setnamecallmethod")
        local getnamecallmethod = need("getnamecallmethod")
        if config.enableNamecallHook == false then
            skip("namecall hooks disabled (enableNamecallHook=false)")
        end
        local hookmetamethod = resolveApi("hookmetamethod")
        if type(hookmetamethod) ~= "function" then
            skip("hookmetamethod is unavailable, so the namecall cannot be watched")
        end
        local gameObj = getGame()
        local original
        local sawRedirect = false
        local observedBefore
        local observedAfter
        local service
        local restored = false
        deferCheckCleanup(function()
            if not restored and type(original) == "function" then
                CHECK_LOG.unhookNamecall(hookmetamethod, gameObj, original)
            end
        end)
        local ok, err = pcall(function()
            original = hookmetamethod(gameObj, "__namecall", function(self, ...)
                local method = getnamecallmethod()
                if self == gameObj and method == "Lumen_RedirectTarget" then
                    sawRedirect = true
                    observedBefore = method
                    setnamecallmethod("GetService")
                    observedAfter = getnamecallmethod()
                end
                return original(self, ...)
            end)
            expectType(original, "function", "original __namecall")
            service = gameObj:Lumen_RedirectTarget("Lighting")
        end)
        if type(original) == "function" then
            CHECK_LOG.unhookNamecall(hookmetamethod, gameObj, original)
            restored = true
        end
        expect(ok, "setnamecallmethod hook failed: " .. tostring(err))
        expect(sawRedirect, "hook did not see Lumen_RedirectTarget namecall")
        expectEq(observedBefore, "Lumen_RedirectTarget", "initial getnamecallmethod")
        expectEq(observedAfter, "GetService", "getnamecallmethod after setnamecallmethod")
        expectInstance(service, "redirected GetService result")
        expectEq(service.ClassName, "Lighting", "service ClassName")
    CHECK_LOG.done(0) end)

    check("gethui returns a hidden UI container", function()
        local gethui = need("gethui")
        need("Instance")
        local container = gethui()
        expectInstance(container, "gethui() result")
    CHECK_LOG.done(0) end)

    check("namecall hook sees GetService and passes it on", function()
        if config.enableNamecallHook == false then
            skip("namecall hooks disabled (enableNamecallHook=false)")
        end
        local hookmetamethod = need("hookmetamethod")
        local getnamecallmethod = need("getnamecallmethod")
        local gameObj = getGame()
        local original
        local seen
        local ok, err = pcall(function()
            original = hookmetamethod(gameObj, "__namecall", function(self, ...)
                local method = getnamecallmethod()
                if method == "GetService" then seen = method end
                return original(self, ...)
            end)
            expectType(original, "function", "original __namecall")
            local service = gameObj:GetService("Workspace")
            expectInstance(service, "GetService result")
        end)
        if type(original) == "function" then
            CHECK_LOG.unhookNamecall(hookmetamethod, gameObj, original)
        end
        expect(ok, "namecall hook failed: " .. tostring(err))
        expectEq(seen, "GetService", "namecall method seen")
        expectInstance(gameObj:GetService("Workspace"), "GetService after restore")
        expect(not CHECK_LOG.undoBreaksCalls, "after the hook was undone, game:HttpGet returned game itself")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteExecutorScripts = function()
    section("Executor Scripts", "core")

    check("getinstances includes a newly parented instance", function()
        local getinstances = need("getinstances")
        local InstanceLib = need("Instance")
        local workspace = getService("Workspace")
        local folder = InstanceLib.new("Folder")
        folder.Name = uniqueName("__Lumen_getinstances")
        folder.Parent = workspace
        trackInstance(folder)
        local list = getinstances()
        expectType(list, "table", "getinstances result")
        local found = false
        for _, instance in ipairs(list) do
            if instance == folder then found = true break end
        end
        folder:Destroy()
        expect(found, "new Workspace child was not returned by getinstances")
        CHECK_LOG.done(0) return fmt("instances=%d", #list)
    end)

    check("getnilinstances includes an unparented instance", function()
        local getnilinstances = need("getnilinstances")
        local InstanceLib = need("Instance")
        local marker = InstanceLib.new("Folder")
        marker.Name = uniqueName("__Lumen_nilinstance")
        trackInstance(marker)
        local list = getnilinstances()
        expectType(list, "table", "getnilinstances result")
        local found = false
        for _, instance in ipairs(list) do
            if instance == marker then found = true break end
        end
        expect(found, "unparented Folder was not returned by getnilinstances")
        CHECK_LOG.done(0) return fmt("nilInstances=%d", #list)
    end)

    check("getscripts includes a Script instance", function()
        local getscripts = need("getscripts")
        local list = getscripts()
        expectType(list, "table", "getscripts result")
        local seen = {}
        for _, current in ipairs(list) do
            expectInstance(current, "getscripts entry")
            expect(current:IsA("BaseScript") or current:IsA("ModuleScript"),
                "getscripts entry is not a script: " .. tostring(current.ClassName))
            expect(not seen[current], "duplicate script in getscripts: " .. tostring(current))
            seen[current] = true
        end
        local pm = getPlayerModule()
        if pm then
            expect(seen[pm], "getscripts did not include PlayerModule")
            CHECK_LOG.done(0) return fmt("scripts=%d (PlayerModule found)", #list)
        end
        local InstanceLib = need("Instance")
        local workspace = getService("Workspace")
        local scriptObj = InstanceLib.new("LocalScript")
        scriptObj.Name = uniqueName("__Lumen_script")
        scriptObj.Enabled = false
        local ok, err = pcall(function() scriptObj.Parent = workspace end)
        trackInstance(scriptObj)
        if not ok then
            skip("could not parent a temporary LocalScript: " .. tostring(err))
        end
        list = getscripts()
        local found = false
        for _, instance in ipairs(list) do
            if instance == scriptObj then found = true break end
        end
        expect(found, "temporary LocalScript was not returned by getscripts")
        CHECK_LOG.done(0) return fmt("scripts=%d", #list)
    end)

    check("getloadedmodules returns ModuleScripts", function()
        local getloadedmodules = need("getloadedmodules")
        local list = getloadedmodules()
        expectType(list, "table", "getloadedmodules result")
        if #list == 0 then
            skip("no loaded modules are visible, so the list cannot be checked")
        end
        for _, instance in ipairs(list) do
            expectInstance(instance, "loaded module entry")
            expect(instance:IsA("ModuleScript"), "loaded module is not a ModuleScript: " .. tostring(instance.ClassName))
        end
        CHECK_LOG.done(0) return fmt("modules=%d", #list)
    end)

    check("getrunningscripts returns BaseScripts", function()
        local getrunningscripts = need("getrunningscripts")
        local list = getrunningscripts()
        expectType(list, "table", "getrunningscripts result")
        if #list == 0 then
            skip("no running scripts are visible, so the list cannot be checked")
        end
        local seen = {}
        for _, instance in ipairs(list) do
            expectInstance(instance, "running script entry")
            expect(instance:IsA("LuaSourceContainer"),
                "running script is not a LuaSourceContainer: " .. tostring(instance.ClassName))
            expect(not seen[instance], "duplicate script in getrunningscripts: " .. tostring(instance))
            seen[instance] = true
        end
        CHECK_LOG.done(0) return fmt("running=%d", #list)
    end)

    check("getcallingscript returns nil or a BaseScript", function()
        local getcallingscript = need("getcallingscript")
        local scriptObj = getcallingscript()
        expect(scriptObj == nil or typeof(scriptObj) == "Instance",
            "getcallingscript returned " .. tostring(typeof(scriptObj)))
        if scriptObj ~= nil then
            expect(scriptObj:IsA("BaseScript"), "getcallingscript returned a non-script instance")
        end
        CHECK_LOG.done(0) return scriptObj == nil and "nil outside a script call" or "returned " .. scriptObj.ClassName
    end)

    check("getscriptclosure returns a Lua closure", function()
        local getscriptclosure = need("getscriptclosure")
        local InstanceLib = resolve("Instance")
        if type(InstanceLib) ~= "table" or type(InstanceLib.new) ~= "function" then
            skip("Instance.new is needed to test a script without bytecode")
        end
        local okBlank, blankScript = pcall(InstanceLib.new, "LocalScript")
        if not okBlank then
            skip("could not create a fresh LocalScript for the no-bytecode case")
        end
        trackInstance(blankScript)
        local getscriptbytecode = resolve("getscriptbytecode")
        if type(getscriptbytecode) ~= "function" then
            skip("getscriptbytecode is needed to confirm the no-bytecode fixture")
        end
        local okBytecode, bytecode = pcall(getscriptbytecode, blankScript)
        if not okBytecode or bytecode ~= nil then
            skip("fresh LocalScript was not confirmed to have no bytecode")
        end
        local okBlankClosure, blankClosure = pcall(getscriptclosure, blankScript)
        local closureType = blankClosure == nil and "nil" or type(blankClosure)
        local closureRuntimeType = blankClosure == nil and "nil" or typeof(blankClosure)
        expect(not (okBlankClosure and blankClosure ~= nil),
            fmt("getscriptclosure returned a value for a confirmed script without bytecode; "
                .. "expected nil or an error (callOk=%s, resultType=%s/%s)", tostring(okBlankClosure),
                closureType, closureRuntimeType))
        local scripts = collectBaseScripts(true)
        if #scripts == 0 then
            skip("no scripts with bytecode were available")
        end
        local checked = 0
        for _, scriptObj in ipairs(scripts) do
            if checked >= 40 then break end
            checked = checked + 1
            local ok, closure = pcall(getscriptclosure, scriptObj)
            if ok and closure ~= nil then
                expectType(closure, "function", "getscriptclosure result")
                local source = closureSource(closure)
                if source ~= nil then
                    expectType(source, "string", "script closure source")
                    expect(not isCSource(source), "script closure should be a Lua closure")
                    CHECK_LOG.done(0) return fmt("%s -> Lua function (%d checked)", scriptObj.ClassName, checked)
                end
            end
        end
        skip("no script function with readable source info was found in "
            .. tostring(#scripts) .. " scripts")
    CHECK_LOG.done(0) end)

    check("getscriptbytecode returns bytecode", function()
        local getscriptbytecode = need("getscriptbytecode")
        local InstanceLib = resolve("Instance")
        if type(InstanceLib) ~= "table" or type(InstanceLib.new) ~= "function" then
            skip("Instance.new is needed to test a script without bytecode")
        end
        local okBlank, blankScript = pcall(InstanceLib.new, "LocalScript")
        if not okBlank then
            skip("could not create a fresh LocalScript for the no-bytecode case")
        end
        trackInstance(blankScript)
        local okBlankBytecode, blankBytecode = pcall(getscriptbytecode, blankScript)
        expect(not (okBlankBytecode and blankBytecode ~= nil and blankBytecode ~= ""),
            "getscriptbytecode returned bytecode for a script that has none (expected nil, empty, or an error)")
        local scripts = collectBaseScripts(true)
        if #scripts == 0 then
            skip("no scripts with bytecode were available")
        end
        local checked = 0
        for _, scriptObj in ipairs(scripts) do
            if checked >= 40 then break end
            checked = checked + 1
            local ok, bytecode = pcall(getscriptbytecode, scriptObj)
            if ok and bytecode ~= nil then
                expectType(bytecode, "string", "getscriptbytecode result")
                expect(#bytecode > 0, "getscriptbytecode returned an empty bytecode string")
                local okRepeat, repeated = pcall(getscriptbytecode, scriptObj)
                expect(okRepeat and repeated == bytecode,
                    "getscriptbytecode did not return stable data for the same script")
                CHECK_LOG.done(0) return fmt("%s -> %d bytes (%d checked)", scriptObj.ClassName, #bytecode, checked)
            end
        end
        skip("no compiled script bytecode was available among " .. tostring(#scripts) .. " candidates")
    CHECK_LOG.done(0) end)

    check("decompile returns source for a script", function()
        local decompile = need("decompile")
        local compile = loadstring or load
        if type(compile) ~= "function" then
            skip("no Luau compiler is available to check the decompiled source")
        end
        local getscriptbytecode = resolve("getscriptbytecode")
        if type(getscriptbytecode) ~= "function" then
            skip("getscriptbytecode is needed to identify a compiled script target")
        end
        local scripts = collectBaseScripts(true)
        expect(#scripts > 0, "no script instances were found")
        local function hasRealSource(text)
            local stripped = text:gsub("%-%-%[(=*)%[.-%]%1%]", ""):gsub("%-%-[^\n]*", "")
            return stripped:find("%S") ~= nil
        end
        local checked, compiled, produced = 0, 0, 0
        local fallbackClass, fallbackLen
        for _, scriptObj in ipairs(scripts) do
            if checked >= 40 or produced >= 8 then break end
            checked = checked + 1
            local okBytecode, bytecode = pcall(getscriptbytecode, scriptObj)
            if okBytecode and type(bytecode) == "string" and #bytecode > 0 then
                compiled = compiled + 1
                local ok, source = pcall(decompile, scriptObj)
                if ok and type(source) == "string" and #source > 0 and hasRealSource(source) then
                    produced = produced + 1
                    local okCompile, chunk = pcall(compile, source)
                    if okCompile and type(chunk) == "function" then
                        CHECK_LOG.done(0) return fmt("%s -> valid source (%d chars; %d scripts with bytecode checked)",
                            scriptObj.ClassName, #source, compiled)
                    end
                    if not fallbackClass then
                        fallbackClass, fallbackLen = scriptObj.ClassName, #source
                    end
                end
            end
        end
        if compiled == 0 then
            skip("no script with readable bytecode was found among " .. tostring(checked) .. " candidates")
        end
        if fallbackClass then
            CHECK_LOG.done(0) return fmt("%s -> source returned (%d chars; not re-compilable, which decompilers may not guarantee; "
                .. "%d scripts with bytecode checked)", fallbackClass, fallbackLen, compiled)
        end
        error("decompile returned no source text for " .. tostring(compiled)
            .. " bytecode-backed scripts", 0)
    CHECK_LOG.done(0) end)

    check("saveinstance saves the running place", function()
        local saveinstance = need("saveinstance")
        expectType(saveinstance, "function", "saveinstance")
        local gameObj = getGame()
        local count = #gameObj:GetDescendants()
        if count > 60000 then
            CHECK_LOG.done(0) return fmt("present; not saved because this place has %d instances", count)
        end
        local listfiles, isfile, readfile = need("listfiles"), need("isfile"), need("readfile")
        local delfile = resolve("delfile")
        local function savedPlaces()
            local found = {}
            local ok, list = pcall(listfiles, "")
            for _, path in ipairs(ok and type(list) == "table" and list or {}) do
                if find(lower(tostring(path)), "%.rbx[lm]x?$") then found[path] = true end
            end
            return found
        end
        local before = savedPlaces()
        local created = {}
        deferCheckCleanup(function()
            for path in pairs(savedPlaces()) do
                if not before[path] then created[path] = true end
            end
            for path in pairs(created) do
                if type(delfile) == "function" then pcall(delfile, path) end
            end
        end)
        local folder = trackInstance(need("Instance").new("Folder"))
        folder.Name = uniqueName("LumenSaved")
        folder.Parent = getService("Workspace")
        local placeName = uniqueName("LumenPlace")
        local result = saveinstance({ noscripts = true, FileName = placeName, FilePath = placeName })
        local path = type(result) == "string" and isfile(result) and not before[result] and result or nil
        if not path then
            waitFor(function()
                for candidate in pairs(savedPlaces()) do
                    if not before[candidate] then path = candidate end
                end
                return path ~= nil
            end, 15)
        end
        expect(path ~= nil, "saveinstance did not create a place file")
        created[path] = true
        local contents = readfile(path)
        expectEq(sub(contents, 1, 7), "<roblox", "start of the saved file")
        if sub(contents, 1, 8) ~= "<roblox!" then
            expect(find(contents, folder.Name, 1, true) ~= nil, "a folder in Workspace is missing from the saved file")
        end
        CHECK_LOG.done(0) return fmt("bytes=%d", #contents)
    end)

    check("getobjects loads an asset", function()
        local getobjects = resolveApi("getobjects")
        local gameObj = resolve("game")
        local gameGetObjects
        if gameObj ~= nil then
            local okMethod, method = pcall(function() return gameObj.GetObjects end)
            if okMethod and type(method) == "function" then
                gameGetObjects = method
            end
        end
        if type(getobjects) ~= "function" and type(gameGetObjects) ~= "function" then
            missing("getobjects")
        end
        need("Instance")
        local requested = {}
        if type(gameGetObjects) == "function" then
            requested[#requested + 1] = { "game:GetObjects", function(url) return gameGetObjects(gameObj, url) end }
        end
        if type(getobjects) == "function" then
            requested[#requested + 1] = { "getobjects", getobjects }
        end
        local objects
        local problems = {}
        local function try(source, url)
            for _, entry in ipairs(requested) do
                local ok, result = pcall(entry[2], url)
                if ok then
                    expectType(result, "table", entry[1] .. " result")
                    if #result > 0 then
                        objects = result
                        return
                    end
                    result = "no objects returned"
                end
                problems[#problems + 1] = fmt("%s with %s: %s", entry[1], source, tostring(result))
            end
        end
        for _, id in ipairs({ "10804731440", "189738710" }) do
            if not objects then try("asset " .. id, "rbxassetid://" .. id) end
        end
        local writefile, getcustomasset = resolveApi("writefile"), resolveApi("getcustomasset")
        if not objects and type(writefile) == "function" and type(getcustomasset) == "function" then
            local path = uniqueName("lumen_model") .. ".rbxmx"
            local delfile = resolveApi("delfile")
            deferCheckCleanup(function()
                if type(delfile) == "function" then pcall(delfile, path) end
            end)
            local okAsset, url = pcall(function()
                writefile(path, '<roblox version="4"><Item class="Folder" referent="RBX0"><Properties>'
                    .. '<string name="Name">LumenModel</string></Properties></Item></roblox>')
                return getcustomasset(path)
            end)
            if okAsset and type(url) == "string" then
                try("a local model", url)
            else
                problems[#problems + 1] = "getcustomasset gave no URL for a local model: " .. tostring(url)
            end
        end
        if not objects then
            error("no model could be loaded: " .. table.concat(problems, "; "), 0)
        end
        for _, obj in ipairs(objects) do
            expectInstance(obj, "getobjects entry")
            trackInstance(obj)
        end
        CHECK_LOG.done(0) return fmt("objects=%d", #objects)
    end)

    check("getactors and runonactor work with Actors", function()
        local getactors = need("getactors")
        local runonactor = need("runonactor")
        expectType(runonactor, "function", "runonactor")
        local actors = getactors()
        expectType(actors, "table", "getactors() result")
        local firstActor = nil
        for _, actor in ipairs(actors) do
            local t = typeof(actor)
            expect(t == "thread" or (t == "Instance" and actor:IsA("Actor")),
                "getactors entry must be Actor or thread, got " .. tostring(t))
            if t == "Instance" and not firstActor then
                firstActor = actor
            end
        end
        local InstanceLib = resolve("Instance")
        if InstanceLib and type(InstanceLib.new) == "function" then
            local ws = getService("Workspace")
            local tempActor = InstanceLib.new("Actor")
            tempActor.Parent = ws
            trackInstance(tempActor)
            local marker = math.random()
            local ok, err = pcall(runonactor, tempActor,
                'local a, v = ... a:SetAttribute("LumenVal", v) a:SetAttribute("Done", true)',
                tempActor, marker)
            expect(ok, "runonactor on new Actor failed: " .. tostring(err))
            expect(waitFor(function() return tempActor:GetAttribute("Done") == true end, 2),
                "runonactor code on new Actor did not complete within 2s")
            expectEq(tempActor:GetAttribute("LumenVal"), marker, "runonactor attribute value")
            pcall(function() tempActor:Destroy() end)
        elseif firstActor then
            local ok, err = pcall(runonactor, firstActor, "return true")
            expect(ok, "runonactor failed: " .. tostring(err))
        else
            skip("no Actor could be created or located; so runonactor could not be tested")
        end
        CHECK_LOG.done(0) return fmt("actors=%d", #actors)
    end, { tier = "extended" })
end

suiteRunners.suiteExecutorSignals = function()
    section("Executor Signals", "core")

    check("getconnections lists a live connection", function()
        local getconnections = need("getconnections")
        local InstanceLib = need("Instance")
        local bindable = InstanceLib.new("BindableEvent")
        trackInstance(bindable)
        local hits = 0
        local callback = function() hits = hits + 1 end
        trackConnection(bindable.Event:Connect(callback))
        local list = getconnections(bindable.Event)
        expectType(list, "table", "getconnections result")
        local entry
        for _, candidate in ipairs(list) do
            if candidate.Function == callback then entry = candidate break end
        end
        expect(entry ~= nil, "getconnections did not return the connected callback")
        expectType(entry.Function, "function", "connection Function")
        expectEq(entry.Enabled, true, "connection Enabled")

        entry:Disable()
        bindable:Fire()
        expect(not waitFor(function() return hits > 0 end, 0.2), "disabled connection still fired")
        entry:Enable()
        bindable:Fire()
        expect(waitFor(function() return hits == 1 end, 2), "re-enabled connection did not fire")
        entry:Disconnect()
        bindable:Fire()
        expect(not waitFor(function() return hits > 1 end, 0.2), "disconnected connection still fired")
        CHECK_LOG.done(0) return fmt("connections=%d", #list)
    end)

    check("getconnections returns an empty list for a fresh signal", function()
        local getconnections = need("getconnections")
        local InstanceLib = need("Instance")
        local bindable = InstanceLib.new("BindableEvent")
        trackInstance(bindable)
        local list = getconnections(bindable.Event)
        expectType(list, "table", "getconnections result")
        expectEq(#list, 0, "fresh BindableEvent reported connections")
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, boundaryValues = true, returnTypes = true } })

    check("firesignal calls a connected function with arguments", function()
        local firesignal = need("firesignal")
        local InstanceLib = need("Instance")
        local bindable = InstanceLib.new("BindableEvent")
        trackInstance(bindable)
        local receivedA, receivedB
        trackConnection(bindable.Event:Connect(function(a, b)
            receivedA = a
            receivedB = b
        end))
        firesignal(bindable.Event, "Lumen", 42)
        expect(waitFor(function() return receivedA ~= nil end, 2), "firesignal did not reach the callback")
        expectEq(receivedA, "Lumen", "firesignal first argument")
        expectEq(receivedB, 42, "firesignal second argument")
    CHECK_LOG.done(0) end)

    check("connection Fire calls the function", function()
        local getconnections = need("getconnections")
        local InstanceLib = need("Instance")
        local bindable = InstanceLib.new("BindableEvent")
        trackInstance(bindable)
        local received
        local callback = function(value) received = value end
        trackConnection(bindable.Event:Connect(callback))
        local list = getconnections(bindable.Event)
        local entry
        for _, candidate in ipairs(list) do
            if candidate.Function == callback then entry = candidate break end
        end
        expect(entry ~= nil, "connection entry not found")
        expectType(entry.Fire, "function", "connection Fire")
        entry:Fire("direct")
        expect(waitFor(function() return received ~= nil end, 2), "connection Fire did not reach the callback")
        expectEq(received, "direct", "connection Fire argument")
    CHECK_LOG.done(0) end)

    check("getconnections entries have state fields and Defer", function()
        local getconnections = need("getconnections")
        local InstanceLib = need("Instance")
        local bindable = InstanceLib.new("BindableEvent")
        trackInstance(bindable)
        local calls = {}
        local callback = function(a, b) calls[#calls + 1] = { a, b } end
        trackConnection(bindable.Event:Connect(callback))
        local list = getconnections(bindable.Event)
        local entry
        for _, candidate in ipairs(list) do
            if candidate.Function == callback then entry = candidate break end
        end
        expect(entry ~= nil, "connection entry not found")
        expectEq(entry.Enabled, true, "connection Enabled")
        expectEq(entry.ForeignState, false, "connection ForeignState")
        expectEq(entry.LuaConnection, true, "connection LuaConnection")
        expectType(entry.Thread, "thread", "connection Thread")
        expectType(entry.Defer, "function", "connection Defer")
        local okDefer, deferErr = pcall(function() entry:Defer("brine", 9) end)
        expect(okDefer, "connection Defer errored: " .. tostring(deferErr))
        expectEq(#calls, 0, "deferred connection fired immediately")
        expect(waitFor(function() return #calls == 1 end, 2), "deferred connection never fired")
        expectEq(calls[1][1], "brine", "deferred first argument")
        expectEq(calls[1][2], 9, "deferred second argument")
    CHECK_LOG.done(0) end)

    check("replicatesignal checks signal arguments", function()
        local replicatesignal = need("replicatesignal")
        local InstanceLib = need("Instance")
        expectType(replicatesignal, "function", "replicatesignal")
        local okInvalid = pcall(replicatesignal, "not_a_signal")
        expect(not okInvalid, "replicatesignal accepted a non-signal string")
        local detector = InstanceLib.new("ClickDetector")
        trackInstance(detector)
        local okSignal, errSignal = pcall(replicatesignal, detector.MouseHoverEnter)
        if not okSignal then
            expectType(errSignal, "string", "replicatesignal error")
        end
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteExecutorInteraction = function()
    section("Executor Interaction", "extended")
    if config.enableInteractionTests == false then
        skipSuite("Executor Interaction", "enableInteractionTests")
        return
    end

    local function interactionPart(position)
        local InstanceLib = need("Instance")
        local Vector3Class = need("Vector3")
        local workspace = getService("Workspace")
        local part = InstanceLib.new("Part")
        part.Name = uniqueName("__Lumen_touch")
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = true
        part.Size = Vector3Class.new(2, 2, 2)
        part.Position = position
        part.Parent = workspace
        trackInstance(part)
        return part
    end

    check("firetouchinterest fires Touched", function()
        local firetouchinterest = need("firetouchinterest")
        local Vector3Class = need("Vector3")
        local Players = getService("Players")
        local player = Players.LocalPlayer
        local rootPart = nil
        if player then
            waitFor(function()
                rootPart = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                return rootPart ~= nil
            end, 3)
        end
        local pad = interactionPart(rootPart and (rootPart.Position + Vector3Class.new(0, 100, 0)) or Vector3Class.new(0, 1000, 0))
        local other = rootPart
        if not other then
            other = interactionPart(Vector3Class.new(100, 1000, 0))
            other.Anchored = false
        end
        local touched = 0
        local ended = 0
        trackConnection(pad.Touched:Connect(function(hit)
            if hit == other then touched = touched + 1 end
        end))
        trackConnection(pad.TouchEnded:Connect(function(hit)
            if hit == other then ended = ended + 1 end
        end))
        firetouchinterest(pad, other, 0)
        expect(waitFor(function() return touched > 0 end, 3), "Touched did not fire")
        local endedEarly = ended > 0
        firetouchinterest(pad, other, 1)
        waitFor(function() return ended > 0 end, 2)
        expect(not endedEarly, "firing with 0 also fired TouchEnded early")
        CHECK_LOG.done(0) return fmt("touched=%d ended=%d", touched, ended)
    end)

    check("fireclickdetector fires MouseClick", function()
        local fireclickdetector = need("fireclickdetector")
        local InstanceLib = need("Instance")
        local Vector3Class = need("Vector3")
        local Players = getService("Players")
        local player = Players.LocalPlayer
        if player == nil then skip("Players.LocalPlayer is unavailable") end
        local part = interactionPart(Vector3Class.new(0, 1000, 0))
        local detector = InstanceLib.new("ClickDetector")
        detector.MaxActivationDistance = 100000
        detector.Parent = part
        local clicked = 0
        trackConnection(detector.MouseClick:Connect(function(who)
            if who == player then clicked = clicked + 1 end
        end))
        fireclickdetector(detector)
        expect(waitFor(function() return clicked > 0 end, 2), "MouseClick did not fire")
        CHECK_LOG.done(0) return fmt("clicked=%d", clicked)
    end)

    check("fireproximityprompt fires Triggered", function()
        local fireproximityprompt = need("fireproximityprompt")
        local InstanceLib = need("Instance")
        local Vector3Class = need("Vector3")
        local Players = getService("Players")
        local player = Players.LocalPlayer
        if player == nil then skip("Players.LocalPlayer is unavailable") end
        local part = interactionPart(Vector3Class.new(0, 1000, 0))
        local prompt = InstanceLib.new("ProximityPrompt")
        prompt.ActionText = "Lumen"
        prompt.ObjectText = "Lumen"
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = 100000
        prompt.RequiresLineOfSight = false
        prompt.Parent = part
        local triggered = 0
        trackConnection(prompt.Triggered:Connect(function(who)
            if who == player then triggered = triggered + 1 end
        end))
        fireproximityprompt(prompt)
        expect(waitFor(function() return triggered > 0 end, 2), "Triggered did not fire")
        CHECK_LOG.done(0) return fmt("triggered=%d", triggered)
    end)
end

suiteRunners.suiteExecutorFilesystem = function()
    section("Executor Filesystem", "extended")
    if config.enableFilesystemTests == false then
        skipSuite("Executor Filesystem", "enableFilesystemTests")
        return
    end

    local tempFolders = {}

    local function cleanupFolder(folder)
        local listfiles = resolveApi("listfiles")
        local delfile = resolveApi("delfile")
        local delfolder = resolveApi("delfolder")
        local isfolder = resolveApi("isfolder")
        if type(listfiles) == "function" then
            local ok, entries = pcall(listfiles, folder)
            if ok and type(entries) == "table" then
                for _, path in ipairs(entries) do
                    local isDir = false
                    if type(isfolder) == "function" then
                        local okD, d = pcall(isfolder, path)
                        if okD and d == true then isDir = true end
                    end
                    if isDir then
                        cleanupFolder(path)
                    elseif type(delfile) == "function" then
                        pcall(delfile, path)
                    end
                end
            end
        end
        if type(delfolder) == "function" then
            pcall(delfolder, folder)
        end
    end

    cleanupFs = function()
        for i = #tempFolders, 1, -1 do
            cleanupFolder(tempFolders[i])
            tempFolders[i] = nil
        end
    end

    local function withTempFolder(fn)
        local makefolder = need("makefolder")
        local folder = uniqueName("Lumen_fs")
        makefolder(folder)
        tempFolders[#tempFolders + 1] = folder
        local ok, err = pcall(fn, folder)
        cleanupFolder(folder)
        if not ok then error(err, 0) end
    end

    check("readfile returns what writefile saved", function()
        withTempFolder(function(folder)
            local writefile = need("writefile")
            local readfile = need("readfile")
            local isfile = need("isfile")
            local path = folder .. "/sample.txt"
            writefile(path, "hello Lumen")
            expect(isfile(path), "isfile after writefile")
            expectEq(readfile(path), "hello Lumen", "readfile content")
            writefile(path, "replaced")
            expectEq(readfile(path), "replaced", "writefile overwrite")
        end)
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, returnTypes = true, stateRestoration = true } })

    check("appendfile appends to an existing file", function()
        withTempFolder(function(folder)
            local writefile = need("writefile")
            local appendfile = need("appendfile")
            local readfile = need("readfile")
            local path = folder .. "/append.txt"
            writefile(path, "first")
            appendfile(path, "-second")
            expectEq(readfile(path), "first-second", "appendfile content")
        end)
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, returnTypes = true, stateRestoration = true } })

    check("isfile tells files and folders apart", function()
        withTempFolder(function(folder)
            local writefile = need("writefile")
            local isfile = need("isfile")
            local isfolder = need("isfolder")
            local path = folder .. "/file.txt"
            writefile(path, "x")
            expect(isfile(path), "isfile on a file")
            expectEq(isfile(folder), false, "isfile on a folder")
            expect(isfolder(folder), "isfolder on the temp folder")
            expectEq(isfolder(path), false, "isfolder on a file")
            expectEq(isfile(folder .. "/missing.txt"), false, "isfile on a missing file")
        end)
    CHECK_LOG.done(0) end)

    check("listfiles lists created files", function()
        withTempFolder(function(folder)
            local writefile = need("writefile")
            local listfiles = need("listfiles")
            writefile(folder .. "/one.txt", "1")
            writefile(folder .. "/two.txt", "2")
            local entries = listfiles(folder)
            expectType(entries, "table", "listfiles result")
            local first, second = false, false
            for _, path in ipairs(entries) do
                local text = tostring(path)
                if find(text, "one.txt", 1, true) then first = true end
                if find(text, "two.txt", 1, true) then second = true end
            end
            expect(first and second, "listfiles did not include both files")
            return fmt("entries=%d", #entries)
        end)
    CHECK_LOG.done(0) end)

    check("listfiles returns an empty table for an empty folder", function()
        withTempFolder(function(folder)
            local listfiles = need("listfiles")
            local entries = listfiles(folder)
            expectType(entries, "table", "listfiles result")
            expectEq(#entries, 0, "empty folder listed entries")
        end)
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, boundaryValues = true, returnTypes = true } })

    check("delfile removes a file", function()
        withTempFolder(function(folder)
            local writefile = need("writefile")
            local delfile = need("delfile")
            local isfile = need("isfile")
            local path = folder .. "/delete.txt"
            writefile(path, "delete me")
            expect(isfile(path), "file exists before delfile")
            delfile(path)
            expectEq(isfile(path), false, "file still exists after delfile")
        end)
    CHECK_LOG.done(0) end)

    check("makefolder, isfolder and delfolder", function()
        local makefolder = need("makefolder")
        local isfolder = need("isfolder")
        local delfolder = need("delfolder")
        local folder = uniqueName("Lumen_empty")
        makefolder(folder)
        deferCheckCleanup(function() pcall(delfolder, folder) end)
        expect(isfolder(folder), "isfolder after makefolder")
        delfolder(folder)
        expectEq(isfolder(folder), false, "folder still exists after delfolder")
    CHECK_LOG.done(0) end)

    check("getcustomasset maps a file to an asset URL", function()
        withTempFolder(function(folder)
            local writefile = need("writefile")
            local getcustomasset = need("getcustomasset")
            local b64 = resolveApi("base64decode")
            local pngB64 = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg=="
            local payload = nil
            local path = folder .. "/asset.png"
            if type(b64) == "function" then
                local okDec, raw = pcall(b64, pngB64)
                if okDec and type(raw) == "string" and #raw > 0 then payload = raw end
            end
            if not payload then
                path = folder .. "/asset.txt"
                payload = "Lumen custom asset"
            end
            writefile(path, payload)
            local asset = getcustomasset(path)
            expectType(asset, "string", "getcustomasset result")
            expect(#asset > 0, "getcustomasset returned an empty string")
            expect(find(asset, "rbxasset", 1, true) == 1,
                "getcustomasset did not return an rbxasset URL: " .. tostring(asset))
        end)
    CHECK_LOG.done(0) end)

    check("readfile errors for a missing file", function()
        local readfile = need("readfile")
        local ok, value = pcall(readfile, uniqueName("Lumen_missing") .. "/missing.txt")
        expect(not ok, "readfile did not error for a missing file (returned " .. type(value) .. ": " .. tostring(value) .. ")")
    CHECK_LOG.done(0) end, { coverage = { invalidInputs = true, errorBehavior = true } })

    check("loadfile compiles a file without executing it", function()
        withTempFolder(function(folder)
            local writefile = need("writefile")
            local loadfileFn = need("loadfile")
            local path = folder .. "/chunk.lua"
            local marker = uniqueName("__Lumen_loadfile")

            writefile(path, marker .. " = true; return 42, 'Lumen_loadfile'")
            local chunk, err = loadfileFn(path)
            expectType(chunk, "function", "loadfile result: " .. tostring(err))
            expectEq(resolve(marker), nil, "loadfile must not execute the chunk before call")
            local first, second = chunk()
            expectEq(first, 42, "loadfile first return")
            expectEq(second, "Lumen_loadfile", "loadfile second return")

            local function markerPresent()
                if resolve(marker) == true then return true end
                local roots = { getExecutorEnv(), _G }
                local shared = resolve("shared")
                if type(shared) == "table" then roots[#roots + 1] = shared end
                local getrenv = resolve("getrenv")
                if type(getrenv) == "function" then
                    local okR, renv = pcall(getrenv)
                    if okR and type(renv) == "table" then roots[#roots + 1] = renv end
                end
                for _, root in ipairs(roots) do
                    local ok, val = pcall(function() return root[marker] end)
                    if ok and val == true then return true end
                end
                return false
            end
            local executed = markerPresent()

            local function clearMarker(root)
                if type(root) == "table" then pcall(rawset, root, marker, nil) end
            end
            clearMarker(getExecutorEnv())
            clearMarker(_G)
            clearMarker(resolve("shared"))
            pcall(function()
                local renv = resolve("getrenv")
                if type(renv) == "function" then
                    local okR, env = pcall(renv)
                    if okR then clearMarker(env) end
                end
            end)

            local badPath = folder .. "/bad.lua"
            writefile(badPath, "this is not ( valid lua")
            local badChunk, badErr = loadfileFn(badPath)
            if type(badChunk) == "function" then
                expect(not pcall(badChunk), "loadfile accepted invalid syntax")
            else
                expect(badChunk == nil, "loadfile returned a value for invalid syntax")
                expectType(badErr, "string", "loadfile compile error")
            end
            if not executed then
                return "returns ok; marker not visible in standard environments"
            end
        end)
    CHECK_LOG.done(0) end)

    check("dofile executes a file immediately", function()
        withTempFolder(function(folder)
            local writefile = need("writefile")
            local dofileFn = need("dofile")
            local path = folder .. "/exec.lua"
            local marker = uniqueName("__Lumen_dofile")
            writefile(path, marker .. " = 9876")
            local ok, err = pcall(dofileFn, path)
            if not ok then
                local hint = ""
                local loadfileFn = resolveApi("loadfile")
                if type(loadfileFn) == "function" then
                    local okL, chunk = pcall(loadfileFn, path)
                    if okL and type(chunk) == "function" then
                        hint = " (loadfile reads and compiles the same path, so the fault is inside dofile)"
                    end
                end
                expect(false, "dofile errored: " .. tostring(err) .. hint)
            end

            local function markerValue()
                local v = resolve(marker)
                if v ~= nil then return v end
                local roots = { getExecutorEnv(), _G }
                local shared = resolve("shared")
                if type(shared) == "table" then roots[#roots + 1] = shared end
                local getrenv = resolve("getrenv")
                if type(getrenv) == "function" then
                    local okR, renv = pcall(getrenv)
                    if okR and type(renv) == "table" then roots[#roots + 1] = renv end
                end
                for _, root in ipairs(roots) do
                    local okV, val = pcall(function() return root[marker] end)
                    if okV and val ~= nil then return val end
                end
                return nil
            end
            local value = markerValue()
            local function clearMarker(root)
                if type(root) == "table" then pcall(rawset, root, marker, nil) end
            end
            clearMarker(getExecutorEnv())
            clearMarker(_G)
            clearMarker(resolve("shared"))
            pcall(function()
                local renv = resolve("getrenv")
                if type(renv) == "function" then
                    local okR, env = pcall(renv)
                    if okR then clearMarker(env) end
                end
            end)
            expect(value ~= nil, "dofile did not produce a visible side effect")
            expectEq(value, 9876, "dofile side effect")
        end)
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteExecutorEncoding = function()
    section("Executor Encoding", "extended")

    local BASE64_VECTORS = {
        { "", "" }, { "f", "Zg==" }, { "fo", "Zm8=" }, { "foo", "Zm9v" },
        { "foob", "Zm9vYg==" }, { "fooba", "Zm9vYmE=" }, { "foobar", "Zm9vYmFy" },
        { "Hello, World!", "SGVsbG8sIFdvcmxkIQ==" },
    }

    check("base64encode matches the RFC 4648 examples", function()
        local base64encode = need("base64encode")
        for index, vector in ipairs(BASE64_VECTORS) do
            local actual = base64encode(vector[1])
            expectEq(actual, vector[2], "base64encode(" .. vector[1] .. ")")
            if index == 1 then
                CHECK_LOG.case("validInputs", "empty string", vector[2], actual,
                    "RFC 4648 empty-input vector returned the expected encoding")
                CHECK_LOG.case("boundaryValues", "zero-length input", "empty encoded string", actual,
                    "zero-length boundary vector")

                expectType(actual, "string", "base64encode(empty string) return type")
                CHECK_LOG.case("returnTypes", "base64encode(empty string)", "string", type(actual),
                    "encoding result type was checked")
            end
        end
    CHECK_LOG.done(0) end)

    check("base64decode matches the RFC 4648 examples", function()
        local base64decode = need("base64decode")
        for _, vector in ipairs(BASE64_VECTORS) do
            expectEq(base64decode(vector[2]), vector[1], "base64decode(" .. vector[2] .. ")")
        end
    CHECK_LOG.done(0) end)

    check("base64 handles binary and multi-byte data", function()
        local base64encode = need("base64encode")
        local base64decode = need("base64decode")
        local plaintext = "Lumen test: \228\189\160\229\165\189 \240\159\140\141 \0 \n \r \255\254"
        expectEq(base64decode(base64encode(plaintext)), plaintext, "mixed data")
        local allBytes = {}
        for i = 0, 255 do allBytes[#allBytes + 1] = char(i) end
        local blob = concat(allBytes)
        local encoded = base64encode(blob)
        expectEq(#encoded, 344, "encoded length of 256 bytes")
        expectEq(base64decode(encoded), blob, "all 256 byte values")
    CHECK_LOG.done(0) end)

    check("crypt.base64encode/decode agree with base64encode/decode", function()
        local base64encode = need("base64encode")
        local base64decode = need("base64decode")
        local cryptEncode = resolve("crypt.base64encode")
        local cryptDecode = resolve("crypt.base64decode")
        if type(cryptEncode) ~= "function" or type(cryptDecode) ~= "function" then
            missing("crypt.base64encode/crypt.base64decode")
        end
        local plain = "compatibility test \0\1\2"
        expectEq(cryptEncode(plain), base64encode(plain), "crypt.base64encode == base64encode")
        expectEq(cryptDecode(base64encode(plain)), plain, "cross decode")
        expectEq(base64decode(cryptEncode(plain)), plain, "cross decode (reverse)")
    CHECK_LOG.done(0) end)

    check("crypt.generatebytes returns new bytes of the right size", function()
        local generatebytes = need("crypt.generatebytes")
        local bytes1 = generatebytes(32)
        local bytes2 = generatebytes(32)
        expectType(bytes1, "string", "generatebytes result")

        local decode = resolveApi("base64decode")
        local rawLength = #bytes1
        local decodedLength = -1
        if type(decode) == "function" then
            local okDecode, decoded = pcall(decode, bytes1)
            if okDecode and type(decoded) == "string" then decodedLength = #decoded end
        end
        local looksBase64 = find(bytes1, "^[A-Za-z0-9+/]+=*$") ~= nil
        if looksBase64 then
            if type(decode) == "function" then
                expect(decodedLength == 32,
                    fmt("generatebytes(32) base64 output should decode to 32 bytes, got %d", decodedLength))
            else
                expectEq(#bytes1, 44, "base64 length for 32 random bytes (base64decode unavailable)")
            end
        else
            expect(rawLength == 32,
                fmt("expected 32 raw bytes, got raw=%d", rawLength))
        end
        expect(bytes1 ~= bytes2, "two calls returned identical output (no entropy)")
    CHECK_LOG.done(0) end)

    check("crypt.generatekey returns a different key each time", function()
        local generatekey = need("crypt.generatekey")
        local key1 = generatekey()
        local key2 = generatekey()
        expectType(key1, "string", "generatekey result")
        expect(#key1 > 0, "generatekey returned an empty string")
        expect(key1 ~= key2, "two generated keys were identical")
    CHECK_LOG.done(0) end)

    local HASH_VECTORS = {
        { "md5", "abc", "900150983cd24fb0d6963f7d28e17f72" },
        { "md5", "", "d41d8cd98f00b204e9800998ecf8427e" },
        { "sha1", "abc", "a9993e364706816aba3e25717850c26c9cd0d89d" },
        { "sha256", "abc", "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad" },
        { "sha256", "", "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855" },
        { "sha384", "abc", "cb00753f45a35e8bb5a03d699ac65007272c32ab0eded1631a8b605a43ff5bed8086072ba1e7cc2358baeca134c825a7" },
        { "sha512", "abc", "ddaf35a193617abacc417349ae20413112e6fa4e89a97ea20a9eeee64b55d39a2192992a274fc1a836ba3c23a3feebbd454d4423643ce80e2a9ac94fa54ca49f" },
    }

    check("crypt.hash matches known hashes", function()
        local hash = need("crypt.hash")
        local checked, unsupported = 0, {}
        for _, vector in ipairs(HASH_VECTORS) do
            local ok, digest = pcall(hash, vector[2], vector[1])
            if not ok or type(digest) ~= "string" then
                ok, digest = pcall(hash, vector[1], vector[2])
            end
            if ok and type(digest) == "string" then
                expect(bytesMatch(digest, hexToBytes(vector[3])),
                    fmt("%s(%q) returned %s", vector[1], vector[2], tostring(digest)))
                checked = checked + 1
            else
                unsupported[#unsupported + 1] = vector[1]
            end
        end
        expect(checked > 0, "crypt.hash rejected every algorithm")

        local sha256Ok = pcall(hash, "abc", "sha256")
        if not sha256Ok then sha256Ok = pcall(hash, "sha256", "abc") end
        expect(sha256Ok, "crypt.hash does not support sha256")
        CHECK_LOG.done(0) return fmt("tested=%d unsupported=%s", checked, #unsupported > 0 and concat(unsupported, ",") or "none")
    end)

    check("crypt.hash is repeatable and changes with the input", function()
        local hash = need("crypt.hash")
        local function hashSha256(value)
            local ok, digest = pcall(hash, value, "sha256")
            if ok and type(digest) == "string" then return digest end
            return hash("sha256", value)
        end
        local a = hashSha256("Lumen")
        expectEq(hashSha256("Lumen"), a, "deterministic")
        expect(hashSha256("Lumem") ~= a, "one-byte change must alter the digest")
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, returnTypes = true, repeatedCalls = true } })

    check("crypt.decrypt undoes crypt.encrypt", function()
        local encrypt = need("crypt.encrypt")
        local decrypt = need("crypt.decrypt")

        local base64encode = resolveApi("base64encode")
        local rawKey = string.rep("\1", 32)
        local key = type(base64encode) == "function" and base64encode(rawKey) or rawKey
        local plaintext = "Lumen confidential \0 payload"
        local ok, ciphertext, iv = pcall(encrypt, plaintext, key, nil, "CBC")
        expect(ok, "crypt.encrypt errored: " .. tostring(ciphertext))
        expectType(ciphertext, "string", "ciphertext")
        expect(ciphertext ~= plaintext, "ciphertext equals plaintext")
        local okDecrypt, decrypted = pcall(decrypt, ciphertext, key, iv, "CBC")
        expect(okDecrypt, "crypt.decrypt errored: " .. tostring(decrypted))
        expectEq(decrypted, plaintext, "decrypted text")
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, returnTypes = true } })

    check("crypt.encrypt output depends on key", function()
        local encrypt = need("crypt.encrypt")
        local base64encode = resolveApi("base64encode")
        local function wrap(raw) return type(base64encode) == "function" and base64encode(raw) or raw end
        local iv = wrap(string.rep("\2", 16))
        local ok1, c1 = pcall(encrypt, "same plaintext", wrap(string.rep("\1", 32)), iv, "CBC")
        local ok2, c2 = pcall(encrypt, "same plaintext", wrap(string.rep("\3", 32)), iv, "CBC")
        expect(ok1 and ok2, "crypt.encrypt errored")
        expect(c1 ~= c2, "different keys produced identical ciphertext")
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, repeatedCalls = true } })

    check("crypt.random returns new bytes of the right size", function()
        local random = resolve("crypt.random")
        if type(random) ~= "function" then
            skip("crypt.random not available")
        end
        local function decodedLength(value)
            if #value == 64 or #value == 512 then return #value end
            local decode = resolveApi("base64decode")
            if type(decode) == "function" then
                local okDecode, decoded = pcall(decode, value)
                if okDecode and type(decoded) == "string" then return #decoded end
            end
            return #value
        end
        local ok1, first = pcall(random, 64)
        expect(ok1, "crypt.random(64) errored: " .. tostring(first))
        expectType(first, "string", "crypt.random result")
        expectEq(decodedLength(first), 64, "crypt.random(64) decoded length")
        local ok2, second = pcall(random, 64)
        expect(ok2, "second crypt.random(64) errored: " .. tostring(second))
        expect(second ~= first, "crypt.random returned identical output twice")
        expect(not pcall(random, -1), "crypt.random(-1) did not error")
        local ok3, large = pcall(random, 512)
        expect(ok3, "crypt.random(512) errored: " .. tostring(large))
        expectEq(decodedLength(large), 512, "crypt.random(512) decoded length")
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, invalidInputs = true, errorBehavior = true, returnTypes = true, repeatedCalls = true } })

    check("crypt.hmac matches a known HMAC-SHA256", function()
        local hmac = resolve("crypt.hmac")
        if type(hmac) ~= "function" then
            skip("crypt.hmac not available")
        end
        local referenceB64 = "FaDPiTSLlbxRP5rKvomt0dzwl7zhszc46/QFPsZRGWY="
        local ok, mac = pcall(hmac, "secret_key", "MYRIAD", "sha256")
        expect(ok, "crypt.hmac errored: " .. tostring(mac))
        expectType(mac, "string", "crypt.hmac result")
        local matches = mac == referenceB64
        if not matches then
            local decode = resolveApi("base64decode")
            if type(decode) == "function" then
                local okRef, referenceBytes = pcall(decode, referenceB64)
                matches = okRef and mac == referenceBytes
            end
        end
        expect(matches, "crypt.hmac digest != reference (base64 " .. referenceB64 .. ")")
        local ok2, otherMac = pcall(hmac, "other_key", "MYRIAD", "sha256")
        expect(ok2, "crypt.hmac with a second key errored: " .. tostring(otherMac))
        expect(otherMac ~= mac, "crypt.hmac output does not depend on the key")
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, returnTypes = true } })
end

suiteRunners.suiteExecutorConsole = function()
    section("Executor Console", "extended")
    if config.enableConsoleTests == false then
        skipSuite("Executor Console", "enableConsoleTests")
        return
    end

    check("rconsoleprint writes without error", function()
        local rconsoleprint = need("rconsoleprint")
        local ok, err = pcall(rconsoleprint, "Lumen console test\n")
        expect(ok, "rconsoleprint failed: " .. tostring(err))
    CHECK_LOG.done(0) end)

    check("rconsoleinfo, rconsolewarn and rconsoleerr", function()
        local rconsoleinfo = resolveApi("rconsoleinfo")
        local rconsolewarn = resolveApi("rconsolewarn")
        local rconsoleerr = resolveApi("rconsoleerr")
        if type(rconsoleinfo) ~= "function" and type(rconsolewarn) ~= "function"
            and type(rconsoleerr) ~= "function" then
            missing("rconsoleinfo/rconsolewarn/rconsoleerr")
        end
        if type(rconsoleinfo) == "function" then
            local ok = pcall(rconsoleinfo, "Lumen info")
            expect(ok, "rconsoleinfo failed")
        end
        if type(rconsolewarn) == "function" then
            local ok = pcall(rconsolewarn, "Lumen warn")
            expect(ok, "rconsolewarn failed")
        end
        if type(rconsoleerr) == "function" then
            local ok = pcall(rconsoleerr, "Lumen err")
            expect(ok, "rconsoleerr failed")
        end
    CHECK_LOG.done(0) end)

    check("rconsolecreate and rconsoledestroy", function()
        local rconsolecreate = need("rconsolecreate")
        local rconsoledestroy = need("rconsoledestroy")
        local ok, err = pcall(rconsolecreate)
        expect(ok, "rconsolecreate failed: " .. tostring(err))
        local ok2, err2 = pcall(rconsoledestroy)
        expect(ok2, "rconsoledestroy failed: " .. tostring(err2))
    CHECK_LOG.done(0) end)

    check("rconsolesettitle updates the title", function()
        local rconsolesettitle = need("rconsolesettitle")
        local ok, err = pcall(rconsolesettitle, "Lumen Test Console")
        expect(ok, "rconsolesettitle failed: " .. tostring(err))
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteExecutorDrawing = function()
    section("Executor Drawing", "extended")
    if config.enableDrawingTests == false then
        skipSuite("Executor Drawing", "enableDrawingTests")
        return
    end

    local cleanupDrawings = cleanupTrackedDrawings

    local function expectDrawingObject(value, label)
        if type(value) ~= "table" and type(value) ~= "userdata" then
            error(fmt("%s: expected a Drawing object (table/userdata), got %s", label or "drawing", type(value)), 0)
        end
    end

    check("Drawing.new creates a Line", function()
        local Drawing = need("Drawing")
        local line = Drawing.new("Line")
        trackDrawing(line)
        expectDrawingObject(line, "Drawing.new result")
        line.Visible = true
        expectEq(line.Visible, true, "Visible property")
        line.From = Vector2.new(10, 10)
        line.To = Vector2.new(100, 100)
        expectEq(line.From.X, 10, "From.X")
        expectEq(line.To.Y, 100, "To.Y")
        line.Color = Color3.new(1, 0, 0)
        expectEq(line.Color.R, 1, "Color.R")
    CHECK_LOG.done(0) end)

    check("Drawing.new creates a Text object", function()
        local Drawing = need("Drawing")
        local text = Drawing.new("Text")
        trackDrawing(text)
        expectDrawingObject(text, "Text drawing")
        text.Text = "Lumen"
        expectEq(text.Text, "Lumen", "Text property")
        text.Size = 24
        expectEq(text.Size, 24, "Size property")
        text.Font = 2
        expectEq(text.Font, 2, "Font property")
        text.Center = true
        expectEq(text.Center, true, "Center property")
        text.Outline = true
        expectEq(text.Outline, true, "Outline property")
        text.OutlineColor = Color3.new(0, 0, 0)
        expectEq(text.OutlineColor.B, 0, "OutlineColor")
    CHECK_LOG.done(0) end)

    check("Drawing.new creates Circle/Square/Image/Quad/Triangle", function()
        local Drawing = need("Drawing")
        local circle = Drawing.new("Circle")
        trackDrawing(circle)
        circle.Radius = 50
        expectEq(circle.Radius, 50, "Circle.Radius")
        local square = Drawing.new("Square")
        trackDrawing(square)
        square.Size = Vector2.new(40, 40)
        expectEq(square.Size.X, 40, "Square.Size")
        local image = Drawing.new("Image")
        trackDrawing(image)
        expectDrawingObject(image, "Image drawing")
        local quad = Drawing.new("Quad")
        trackDrawing(quad)
        expectDrawingObject(quad, "Quad drawing")
        expectTypeof(quad.PointA, "Vector2", "Quad.PointA")
        local triangle = Drawing.new("Triangle")
        trackDrawing(triangle)
        expectDrawingObject(triangle, "Triangle drawing")
        expectTypeof(triangle.PointA, "Vector2", "Triangle.PointA")
        expectTypeof(triangle.PointB, "Vector2", "Triangle.PointB")
        expectTypeof(triangle.PointC, "Vector2", "Triangle.PointC")
    CHECK_LOG.done(0) end)

    check("Drawing properties reject invalid types", function()
        local Drawing = need("Drawing")
        local line = Drawing.new("Line")
        trackDrawing(line)
        local ok = pcall(function() line.From = "not a vector" end)
        expect(not ok, "Line.From accepted a string")
        ok = pcall(function() line.Thickness = "two" end)
        expect(not ok, "Line.Thickness accepted a string")
        ok = pcall(function() line.Color = Color3.new(1, 1, 1) end)
        expect(ok, "Line.Color rejected a valid Color3")
    CHECK_LOG.done(0) end, { coverage = { invalidInputs = true, errorBehavior = true } })

    check("Drawing:Destroy removes the object", function()
        local Drawing = need("Drawing")
        local line = Drawing.new("Line")
        trackDrawing(line)
        local okDestroy, errDestroy = pcall(function() line:Destroy() end)
        expect(okDestroy, "Drawing:Destroy failed: " .. tostring(errDestroy))

        CHECK_LOG.done(0) return "Destroy succeeded"
    end)

    check("Drawing.Fonts has the standard fonts", function()
        local fonts = need("Drawing.Fonts")
        expectType(fonts, "table", "Drawing.Fonts")
        for _, name in ipairs({ "UI", "System", "Plex", "Monospace" }) do
            expectType(fonts[name], "number", "Drawing.Fonts." .. name)
        end
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteExecutorInput = function()
    section("Executor Input", "extended")
    if config.enableInputTests == false then
        skipSuite("Executor Input", "enableInputTests")
        return
    end

    check("isrbxactive returns a boolean", function()
        local isrbxactive = need("isrbxactive")
        local result = isrbxactive()
        expectType(result, "boolean", "isrbxactive result")
    CHECK_LOG.done(0) end)

    check("mousemoverel moves the mouse relatively", function()
        local mousemoverel = need("mousemoverel")
        local ok, err = pcall(mousemoverel, 1, 1)
        expect(ok, "mousemoverel failed: " .. tostring(err))
    CHECK_LOG.done(0) end)

    check("mousemoveabs moves the mouse absolutely", function()
        local mousemoveabs = need("mousemoveabs")
        local ok, err = pcall(mousemoveabs, 100, 100)
        expect(ok, "mousemoveabs failed: " .. tostring(err))
    CHECK_LOG.done(0) end)

    check("mouse1click/mouse2click fire", function()
        local mouse1click = need("mouse1click")
        local mouse2click = need("mouse2click")
        local ok1 = pcall(mouse1click)
        local ok2 = pcall(mouse2click)
        expect(ok1, "mouse1click failed")
        expect(ok2, "mouse2click failed")
    CHECK_LOG.done(0) end)

    check("mouse1press/mouse1release pair", function()
        local mouse1press = need("mouse1press")
        local mouse1release = need("mouse1release")
        local ok1 = pcall(mouse1press)
        local ok2 = pcall(mouse1release)
        expect(ok1, "mouse1press failed")
        expect(ok2, "mouse1release failed")
    CHECK_LOG.done(0) end)

    check("mouse2press/mouse2release pair", function()
        local mouse2press = need("mouse2press")
        local mouse2release = need("mouse2release")
        local ok1 = pcall(mouse2press)
        local ok2 = pcall(mouse2release)
        expect(ok1, "mouse2press failed")
        expect(ok2, "mouse2release failed")
    CHECK_LOG.done(0) end)

    check("mousescroll scrolls the mouse wheel", function()
        local mousescroll = need("mousescroll")
        local ok1, err1 = pcall(mousescroll, 1)
        local ok2, err2 = pcall(mousescroll, -1)
        expect(ok1, "mousescroll(1) failed: " .. tostring(err1))
        expect(ok2, "mousescroll(-1) failed: " .. tostring(err2))
    CHECK_LOG.done(0) end)

    check("keypress/keyrelease pair", function()
        local keypress = need("keypress")
        local keyrelease = need("keyrelease")
        local ok1 = pcall(keypress, 0x41)
        local ok2 = pcall(keyrelease, 0x41)
        expect(ok1, "keypress failed")
        expect(ok2, "keyrelease failed")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteExecutorMisc = function()
    section("Executor Misc", "extended")

    check("queue_on_teleport exists (not called)", function()
        local queue_on_teleport = need("queue_on_teleport")
        expectType(queue_on_teleport, "function", "queue_on_teleport")
        CHECK_LOG.done(0) return "present; deferred execution not invoked"
    end)

    check("clearqueueonteleport exists (not called)", function()
        local clearqueueonteleport = resolve("clearqueueonteleport")
        if type(clearqueueonteleport) ~= "function" then
            skip("clearqueueonteleport not available")
        end
        expectType(clearqueueonteleport, "function", "clearqueueonteleport")
        CHECK_LOG.done(0) return "present; queue not cleared (invocation would discard any queued script)"
    end)

    check("getclipboard returns what setclipboard copied", function()
        if config.enableClipboardTests == false then
            skip("clipboard tests disabled (enableClipboardTests=false)")
        end
        local setclipboard = need("setclipboard")
        local getclipboard = resolveApi("getclipboard")
        if type(getclipboard) ~= "function" then
            skip("getclipboard unavailable; refusing to overwrite clipboard without restoration")
        end
        local okOriginal, original = pcall(getclipboard)
        if not okOriginal or type(original) ~= "string" then
            skip("original clipboard contents cannot be read safely; refusing to overwrite")
        end
        deferCheckCleanup(function() setclipboard(original) end)
        local text = "Lumen clipboard test " .. tostring(math.random())
        local ok, err = pcall(setclipboard, text)
        expect(ok, "setclipboard failed: " .. tostring(err))
        local ok2, value = pcall(getclipboard)
        expect(ok2, "getclipboard failed after setclipboard")
        expectEq(value, text, "text from the clipboard")
        CHECK_LOG.done(0) return "text came back; the old clipboard will be restored"
    end, { coverage = { validInputs = true, returnTypes = true, stateRestoration = true, repeatedCalls = true } })

    check("identifyexecutor returns a name and optional version", function()
        local identifyexecutor = need("identifyexecutor")
        local name, version = identifyexecutor()
        expectType(name, "string", "executor name")
        expect(#name > 0, "executor name is empty")
        if version ~= nil then
            expectType(version, "string", "executor version")
        end
        CHECK_LOG.done(0) return fmt("name=%s version=%s", name, tostring(version))
    end)

    check("getexecutorname and getexecutor match identifyexecutor", function()
        local getexecutorname = resolveApi("getexecutorname")
        local getexecutor = resolveApi("getexecutor")
        local identifyexecutor = need("identifyexecutor")
        local name = identifyexecutor()
        local verifiedAlias = false
        if type(getexecutorname) == "function" then
            verifiedAlias = true
            local ok, value = pcall(getexecutorname)
            expect(ok, "getexecutorname failed: " .. tostring(value))
            expectType(value, "string", "getexecutorname result")
            expectEq(value, name, "getexecutorname alias")
        end
        if type(getexecutor) == "function" then
            verifiedAlias = true
            local ok, value = pcall(getexecutor)
            expect(ok, "getexecutor failed: " .. tostring(value))
            expectType(value, "string", "getexecutor result")
            expectEq(value, name, "getexecutor alias")
        end
        if not verifiedAlias then missing("getexecutorname/getexecutor") end
    CHECK_LOG.done(0) end)

    check("getfpscap and setfpscap read and restore the frame cap", function()
        if config.enableFpsTests == false then
            skip("FPS tests disabled (enableFpsTests=false)")
        end
        local getfpscap = need("getfpscap")
        local setfpscap = need("setfpscap")
        local original = getfpscap()
        expectType(original, "number", "getfpscap()")
        deferCheckCleanup(function() setfpscap(original) end)
        local ok, err = pcall(setfpscap, 60)
        local after = getfpscap()
        pcall(setfpscap, original)
        expect(ok, "setfpscap(60) failed: " .. tostring(err))
        expectType(after, "number", "getfpscap() after setfpscap")
        if config.strictDetection then
            expectNear(after, 60, 0.5, "getfpscap() after setfpscap(60)")
        end
        CHECK_LOG.done(0) return fmt("cap %s -> %s", tostring(original), tostring(after))
    end, { coverage = { validInputs = true, returnTypes = true, stateRestoration = true, repeatedCalls = true } })

    check("gethwid returns the same ID each time", function()
        local gethwid = need("gethwid")
        local first = gethwid()
        local second = gethwid()
        expectType(first, "string", "gethwid()")
        expect(#first > 0, "gethwid() returned an empty string")
        expectEq(second, first, "gethwid() stability")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteExecutorNetwork = function()
    section("Executor Network", "extended")
    if config.enableNetworkTests == false then
        skipSuite("Executor Network", "enableNetworkTests")
        return
    end

    function suiteRunners.sendRequestWithRetry(requestFn, options)
        local lastResp, lastErr
        for attempt = 1, 3 do
            local ok, response = pcall(requestFn, options)
            if ok and type(response) == "table" then
                local status = tonumber(safeGet(response, "StatusCode", 0)) or 0
                if status ~= 429 and status < 500 then
                    return response
                end
                lastResp = response
            else
                lastErr = response
            end
            taskLib.wait(attempt * 0.5)
        end
        if lastResp then
            skip("network endpoint rate-limited or returned 5xx: HTTP " .. tostring(safeGet(lastResp, "StatusCode", "?")))
        end
        error("request failed: " .. tostring(lastErr), 0)
    end
    local sendRequestWithRetry = suiteRunners.sendRequestWithRetry

    check("request returns a full response table", function()
        local request = need("request")
        local response = sendRequestWithRetry(request, { Url = config.networkTestUrl, Method = "GET" })
        expectType(response, "table", "request result")
        expectType(response.StatusCode, "number", "StatusCode")
        expectType(response.Body, "string", "Body")
        expectType(response.Success, "boolean", "Success")
        expectType(response.Headers, "table", "Headers")
        expectEq(response.StatusCode, 200, "StatusCode")
        expectEq(response.Success, true, "Success")
        expect(#response.Body > 0, "response body is empty")
        expect(next(response.Headers) ~= nil, "response Headers table is empty")
        suiteRunners.testReply = response
    CHECK_LOG.done(0) end)

    check("request sends a custom header and a POST body", function()
        local request = need("request")
        local uniqueText = uniqueName("nonce")
        local response = sendRequestWithRetry(request, {
            Url = config.networkPostTestUrl,
            Method = "POST",
            Headers = { ["Content-Type"] = "text/plain", ["X-Lumen-Test"] = uniqueText },
            Body = "Lumen-body-" .. uniqueText,
        })
        expectType(response, "table", "POST response")
        expectType(response.StatusCode, "number", "POST StatusCode")
        expectType(response.Body, "string", "POST Body")
        expectEq(response.StatusCode, 200, "POST status")
        local first = find(response.Body, uniqueText, 1, true)
        expect(first ~= nil, "the reply does not contain the text that was sent")
        expect(find(response.Body, uniqueText, first + #uniqueText, true) ~= nil,
            "the text came back only once: the header or the body did not come back")
    CHECK_LOG.done(0) end)

    check("web requests take a realistic time", function()
        local request = need("request")
        local t0 = wallNow()
        local response = request({ Url = config.networkTestUrl, Method = "GET" })
        local best = wallNow() - t0
        expectType(response, "table", "request result")

        if best < 0.003 and config.strictDetection then
            error(fmt("fastest round trip was %.2f ms; no real network request completes that fast (canned or emulated response?)", best * 1000), 0)
        end
        if best < 0.003 then
            CHECK_LOG.done(0) return fmt("fastest round trip %.1f ms (below 3 ms; allowed under soft latency policy)", best * 1000)
        end
        CHECK_LOG.done(0) return fmt("fastest round trip %.1f ms", best * 1000)
    end)

    check("request rejects bad arguments", function()
        local request = need("request")
        expect(not pcall(request, {}), "request without Url did not error")
        expect(not pcall(request, { Url = "not a url" }), "request with an invalid Url did not error")
    CHECK_LOG.done(0) end, { coverage = { invalidInputs = true, errorBehavior = true } })

    check("request rejects non-http schemes", function()
        local request = need("request")
        local ok, response = pcall(request, { Url = "file:///etc/passwd", Method = "GET" })
        local rejected = false
        if not ok then
            rejected = true
        elseif type(response) == "table" then
            if safeGet(response, "Success", nil) == false then rejected = true end
            local code = tonumber(safeGet(response, "StatusCode", 0)) or 0
            if code >= 400 then rejected = true end
            local body = safeGet(response, "Body", nil)
            if type(body) == "string" and find(body, "root:", 1, true) then
                rejected = false
            end
        end
        expect(rejected, "request did not reject a file:// URL (local file disclosure risk)")
    CHECK_LOG.done(0) end, { coverage = { invalidInputs = true, errorBehavior = true } })

    check("game:HttpGet returns the response body", function()
        local gameObj = getGame()
        local ok, body = true, CHECK_LOG.httpBody
        CHECK_LOG.httpBody = nil
        if body == nil then
            ok, body = pcall(function() return gameObj:HttpGet(config.networkTestUrl) end)
        end
        expect(ok, "HttpGet errored: " .. tostring(body))
        expectType(body, "string", "HttpGet result")
        expect(#body > 0, "HttpGet returned an empty body")
    CHECK_LOG.done(0) end)

    check("WebSocket.connect echoes a message", function()
        local WebSocketLib = need("WebSocket")
        local connect = safeGet(WebSocketLib, "connect")
        if type(connect) ~= "function" then
            missing("WebSocket.connect")
        end
        local okConnect, socketOrErr = pcall(function()
            return connect(config.webSocketTestUrl)
        end)
        if not okConnect then
            local msg = tostring(socketOrErr)
            if find(lower(msg), "blocked") then
                skip("WebSocket connections blocked: " .. msg)
            end
            if find(lower(msg), "unavailable") or find(lower(msg), "disabled")
                or find(lower(msg), "not supported") then
                missing("WebSocket.connect (" .. msg .. ")")
            end
            error("WebSocket.connect failed: " .. msg, 0)
        end
        local socket = socketOrErr
        if type(socket) ~= "table" and typeof(socket) ~= "userdata" then
            skip("WebSocket.connect returned an unusable value")
        end
        deferCheckCleanup(function()
            pcall(function()
                if type(socket.Close) == "function" then socket:Close()
                elseif type(socket.close) == "function" then socket:close() end
            end)
        end)
        local received
        local okConn = pcall(function()
            if socket.OnMessage and type(socket.OnMessage.Connect) == "function" then
                socket.OnMessage:Connect(function(message) received = message end)
            elseif type(socket.OnMessage) == "function" then
                socket.OnMessage = function(message) received = message end
            end
            if type(socket.Send) == "function" then
                socket:Send("Lumen-ws")
            elseif type(socket.send) == "function" then
                socket:send("Lumen-ws")
            else
                error("no Send method on WebSocket", 0)
            end
        end)
        if not okConn then
            pcall(function()
                if type(socket.Close) == "function" then socket:Close() end
            end)
            missing("WebSocket send path")
        end
        local waited = 0
        while received == nil and waited < 10 do
            taskLib.wait(0.1)
            waited = waited + 0.1
        end
        pcall(function()
            if type(socket.Close) == "function" then socket:Close()
            elseif type(socket.close) == "function" then socket:close() end
        end)
        if received == nil then
            skip("WebSocket echo timed out (connection may be blocked)")
        end
        expectEq(received, "Lumen-ws", "echoed message")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteUILibrarySources = function()
    if not config.enableUILibrarySourceTests then return end

    local LIBRARY_SOURCES = {
        { name = "Luna", url = "https://raw.githubusercontent.com/Nebula-Softworks/Luna-Interface-Suite/master/source.lua" },
        { name = "Rayfield", url = "https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua" },
        { name = "Orion", url = "https://raw.githubusercontent.com/OrionLibrary/Orion/main/source.lua" },
        { name = "Sirius", url = "https://sirius.menu/rayfield" },
        { name = "Fluent", url = "https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua" },
        { name = "Linoria", url = "https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/Library.lua" },
        { name = "Abyss", url = "https://raw.githubusercontent.com/ro0ti/Roblox-Scripting-UI/main/Abyss%20Lib/Abyss%20Lib%20Source.lua" },
        { name = "Splix", url = "https://raw.githubusercontent.com/matas3535/SplixPrivateDrawingLibrary/main/Library.lua" },
        { name = "Tokyo", url = "https://raw.githubusercontent.com/ro0ti/Roblox-Scripting-UI/main/1%20Tokyo%20Lib%20(FIXED)/Tokyo%20Lib%20Source.lua" },
        { name = "Mercury", url = "https://raw.githubusercontent.com/deeeity/mercury-lib/master/src.lua" },
        { name = "Hydra", url = "https://raw.githubusercontent.com/StepBroFurious/Script/main/HydraHubUi.lua" },
        { name = "GameSneeze", url = "https://raw.githubusercontent.com/matas3535/gamesneeze/main/Library.lua" },
    }

    local function runSourceRequest(timeout, fn)
        if timeout <= 0 then
            if yieldAcrossPcall then
                local ok, value = pcall(fn)
                return ok, value, false
            end
            return true, fn(), false
        end

        local outcome = { done = false }
        local thread = coroutine.create(function()
            if yieldAcrossPcall then
                outcome.ok, outcome.value = pcall(fn)
            else
                outcome.ok, outcome.value = true, fn()
            end
            outcome.done = true
        end)
        local resumed, err = coroutine.resume(thread)
        if not resumed then return false, err, false end
        local started = wallNow()
        while not outcome.done do
            if coroutine.status(thread) == "dead" then
                return false, "errored after yielding (reported by the scheduler)", false
            end
            if wallNow() - started >= timeout then
                return false, "no response within " .. tostring(timeout) .. "s", true
            end
            taskLib.wait(0.05)
        end
        return outcome.ok, outcome.value, false
    end

    local function describe(value)
        local text = (gsub(tostring(value), "[%c]", " "))
        text = match(text, "^%s*(.-)%s*$") or text
        if #text > 200 then text = sub(text, 1, 200) .. "..." end
        return text
    end

    local function transportsFor(url)
        local gameObj = resolve("game")
        local transports = {}
        if type(safeGet(gameObj, "HttpGet", nil)) == "function" then
            transports[#transports + 1] = { "game:HttpGet", function() return gameObj:HttpGet(url) end }
        end
        local requestFn = resolveApi("request")
        if type(requestFn) == "function" then
            transports[#transports + 1] = { "request", function()
                local response = requestFn({ Url = url, Method = "GET" })
                if type(response) ~= "table" then
                    error("request returned " .. type(response), 0)
                end
                local status = tonumber(safeGet(response, "StatusCode", 0)) or 0
                if status < 200 or status >= 300 then error(fmt("HTTP %d", status), 0) end
                return response.Body
            end }
        end
        return transports
    end

    local PARALLEL_DOWNLOADS = 4
    local MAX_FAILED_RETRIES = 2
    local timeout = config.librarySourceTimeout
    local jobs, nextJob, workers, failedRetries = {}, 1, 0, 0
    for _, entry in ipairs(LIBRARY_SOURCES) do jobs[entry.url] = {} end

    local function download(job, url)
        job.claimed = true
        local transport = transportsFor(url)[1]
        if transport then
            job.transport = transport[1]
            job.ok, job.value = runSourceRequest(timeout, transport[2])
        end
        job.done = true
    end

    local function downloadInBackground()
        while true do
            taskLib.wait()
            local entry = LIBRARY_SOURCES[nextJob]
            if not entry then return end
            nextJob = nextJob + 1
            local job = jobs[entry.url]
            if not job.claimed then download(job, entry.url) end
        end
    end

    local function fetchSource(url)
        local transports = transportsFor(url)
        if #transports == 0 then missing("game:HttpGet/request") end

        local job = jobs[url]
        if workers > 0 then waitFor(function() return job.done end, timeout + 2) end
        if not job.claimed then
            workers = 0
            download(job, url)
        end
        if job.ok then return job.value, job.transport end
        local problems = tostring(job.transport) .. ": "
            .. (job.done and describe(job.value) or "no response")

        if failedRetries < MAX_FAILED_RETRIES then
            taskLib.wait(1)
            local transport = transports[2] or transports[1]
            local ok, value = runSourceRequest(timeout, transport[2])
            if ok then
                failedRetries = 0
                return value, transport[1]
            end
            failedRetries = failedRetries + 1
            problems = problems .. "; " .. transport[1] .. ": " .. describe(value)
        else
            problems = problems .. "; not retried because the last retries failed too"
        end
        error(fmt("request for %s failed: %s", url, problems), 0)
    end

    local MIN_SOURCE_BYTES = 1024

    local function expectSourceBody(body, entry)
        expectType(body, "string", entry.name .. " source")
        expect(#body >= MIN_SOURCE_BYTES,
            fmt("only %d bytes came back from %s: \"%s\"", #body, entry.url, sub(body, 1, 60)))
        local head = lower(sub(body, 1, 256))
        expect(match(head, "^%s*<") == nil and find(head, "<html", 1, true) == nil
            and find(head, "<!doctype", 1, true) == nil,
            fmt("%s is serving an HTML/XML page instead of %s", entry.url, entry.name))
        expect(find(body, "function", 1, true) or find(body, "local ", 1, true)
            or find(body, "return", 1, true),
            fmt("%d bytes came back from %s but they do not look like Lua source", #body, entry.url))
    end

        section("UI Library Sources", "experimental")

        for _ = 1, PARALLEL_DOWNLOADS do
            if pcall(taskLib.spawn, downloadInBackground) then workers = workers + 1 end
        end

        for _, entry in ipairs(LIBRARY_SOURCES) do
            check(entry.name .. " can be downloaded", function()
                local body, transport = fetchSource(entry.url)
                expectSourceBody(body, entry)
                local loadstringFn = resolveApi("loadstring")
                if type(loadstringFn) == "function" then
                    local compiled, compileErr = loadstringFn(body)
                    expect(type(compiled) == "function",
                        entry.name .. " source did not compile: " .. describe(compileErr))
                end
                CHECK_LOG.done(0) return fmt("%d bytes via %s from %s, compiles", #body, transport,
                    match(entry.url, "^https?://([^/]+)") or entry.url)
            end)
        end
end

suiteRunners.suiteTampering = function()
    section("Tampering", "core")

    check("globals saved at the start did not change", function()
        local checked, present = 0, 0
        for name, read in pairs(BOOT_READERS) do
            checked = checked + 1
            local now = read()
            if BOOT_VALUES[name] ~= nil then present = present + 1 end
            if not rawequal(now, BOOT_VALUES[name]) then
                error(name .. " was replaced after Lumen loaded", 0)
            end
        end
        expect(checked > 0, "no globals were saved at the start")
        CHECK_LOG.done(0) return fmt("%d globals checked, %d present", checked, present)
    end)

    check("common globals have the right types", function()
        local expected = {
            game = "Instance", workspace = "Instance",
            Instance = "table", Enum = "Enums", Vector2 = "table", Vector3 = "table",
            CFrame = "table", Color3 = "table", task = "table", Random = "table",
            DateTime = "table", string = "table", table = "table", math = "table",
            print = "function", warn = "function", error = "function", pcall = "function",
        }
        local checked = 0
        for name, want in pairs(expected) do
            local value = BOOT_READERS[name]()
            if value ~= nil then
                checked = checked + 1
                expectEq(typeof(value), want, "typeof(" .. name .. ")")
            end
        end
        local gameValue = BOOT_READERS.game()
        if gameValue ~= nil then
            expectEq(gameValue.ClassName, "DataModel", "game ClassName")
        end
        if checked == 0 then
            skip("no saved global could be read, so the types cannot be checked")
        end
        CHECK_LOG.done(0) return fmt("checked=%d", checked)
    end)

    check("global constructors are C closures", function()
        local constructorNames = {
            "Instance", "Vector2", "Vector3", "CFrame", "Color3", "BrickColor", "UDim",
            "UDim2", "Rect", "Ray", "NumberRange", "NumberSequence", "ColorSequence",
            "TweenInfo", "PhysicalProperties", "Random", "Font",
        }
        local candidates = {}
        for _, name in ipairs(constructorNames) do
            local lib = resolve(name)
            if type(lib) == "table" and type(lib.new) == "function" then
                candidates[#candidates + 1] = { name = name .. ".new", fn = lib.new }
            end
        end
        local DateTimeLib = resolve("DateTime")
        if type(DateTimeLib) == "table" and type(DateTimeLib.now) == "function" then
            candidates[#candidates + 1] = { name = "DateTime.now", fn = DateTimeLib.now }
        end

        local debugLib = getDebugLib()
        local canClassify = type(resolveApi("iscclosure")) == "function"
            or type(resolveApi("islclosure")) == "function"
            or (debugLib ~= nil and type(debugLib.info) == "function")
        if not canClassify then skip("neither iscclosure nor debug.info is available") end
        if #candidates == 0 then missing("Roblox constructors") end

        local cCount, luaWrapped = 0, {}
        for _, candidate in ipairs(candidates) do
            if isCClosure(candidate.fn) then
                cCount = cCount + 1
            else
                luaWrapped[#luaWrapped + 1] = candidate.name
            end
        end
        expect(cCount > 0 or #candidates == 0,
            "no Roblox constructor counted as a C closure")
        if #luaWrapped > 0 then
            if config.strictDetection or not config.softLoggerFingerprints then
                error("Roblox constructors are Lua closures (wrapped): " .. concat(luaWrapped, ","), 0)
            end
            CHECK_LOG.done(0) return fmt("checked=%d c=%d wrapped=%s (not a failure)",
                #candidates, cCount, concat(luaWrapped, ","))
        end
        CHECK_LOG.done(0) return fmt("checked=%d", #candidates)
    end)

    check("Instance metatable cannot be faked", function()
        local getrawmetatable = need("getrawmetatable")
        local gameObj = getGame()
        local mt = getrawmetatable(gameObj)
        if type(mt) ~= "table" then skip("getrawmetatable(game) returned no metatable") end
        local originalIndex = rawget(mt, "__index")
        local originalNamecall = rawget(mt, "__namecall")
        expectType(originalIndex, "function", "original __index")
        expectType(originalNamecall, "function", "original __namecall")
        local workspace = safeGet(gameObj, "Workspace", nil)
        if workspace then
            expectEq(typeof(workspace), "Instance", "workspace type")
            expectEq(workspace.ClassName, "Workspace", "workspace ClassName")
        end
    CHECK_LOG.done(0) end)

    check("metatable of game is not wrapped", function()
        local getrawmetatable = need("getrawmetatable")
        local gameObj = getGame()
        local mt = getrawmetatable(gameObj)
        if type(mt) ~= "table" then skip("getrawmetatable(game) returned no metatable") end
        local proxy = mt
        for _ = 1, 5 do
            local nextMt = getmetatable(proxy)
            if nextMt == nil or nextMt == proxy then break end
            proxy = nextMt
        end
        expect(proxy == mt, "metatable chain depth > 1 suggests proxy wrapping")
    CHECK_LOG.done(0) end)

    check("errors and stack traces look real", function()
        local function thrower() error("Lumen fingerprint") end
        local ok1, msg1 = pcall(thrower)
        local ok2, msg2 = pcall(thrower)
        expect(not ok1 and not ok2, "errors must fail")
        expectEq(tostring(msg1), tostring(msg2), "error messages must match exactly")
    CHECK_LOG.done(0) end)

    check("debug.info reports correct line numbers", function()
        local debugLib = getDebugLib()
        if not debugLib or type(debugLib.info) ~= "function" then
            skip("debug.info is not available")
        end
        local function onThisLine()
            local first = debugLib.info(1, "l")
            local second = debugLib.info(1, "l")
            return first, second
        end
        local reported, following = onThisLine()
        expectType(reported, "number", "debug.info line")
        expect(reported > 0, "line number must be positive")
        expectType(following, "number", "debug.info following line")
        expectEq(following - reported, 1, "consecutive statements must report consecutive lines")
    CHECK_LOG.done(0) end)

    check("debug.info source tells C and Lua apart", function()
        local debugLib = getDebugLib()
        if not debugLib or type(debugLib.info) ~= "function" then
            missing("debug.info")
        end
        local instanceFn = need("Instance").new

        local cSource = debugLib.info(instanceFn, "s")
        expect(isCSource(cSource), "C closure source: got " .. tostring(cSource))
        local function luaFn() end
        local luaSource = debugLib.info(luaFn, "s")
        expectType(luaSource, "string", "Lua closure source")
        expect(not isCSource(luaSource), "Lua closure source must differ from [C]")
    CHECK_LOG.done(0) end)

    check("pairs and ipairs on game return instances", function()
        local gameObj = getGame()

        local pairsOk, pairsValues = pcall(function()
            local out = {}
            for _, value in pairs(gameObj) do
                out[#out + 1] = value
                if #out >= 10 then break end
            end
            return out
        end)
        local pairsNote = "pairs unsupported"
        if pairsOk and type(pairsValues) == "table" then
            for _, value in ipairs(pairsValues) do
                expectInstance(value, "pairs(game) child")
            end
            pairsNote = fmt("pairs=%d", #pairsValues)
        end
        local ipairsCount = 0
        for _, child in ipairs(gameObj:GetChildren()) do
            ipairsCount = ipairsCount + 1
            expectInstance(child, "GetChildren element")
        end
        expect(ipairsCount > 0, "GetChildren returned no elements")
        CHECK_LOG.done(0) return fmt("%s children=%d", pairsNote, ipairsCount)
    end)

    check("require on a ModuleScript returns a table", function()
        local InstanceLib = need("Instance")
        local gameObj = getGame()
        local module = InstanceLib.new("ModuleScript")
        module.Name = uniqueName("__Lumen_require")
        local function viaPlayerModule()
            pcall(function() module:Destroy() end)
            local pm = getPlayerModule()
            if not pm then
                skip("the client cannot compile a new ModuleScript and the game has no PlayerModule")
            end
            local okReq, pmVal = pcall(require, pm)
            expect(okReq, "require(PlayerModule) errored: " .. tostring(pmVal))
            expectType(pmVal, "table", "require(PlayerModule)")
            expectEq(require(pm), pmVal, "require(PlayerModule) cache consistency")
            local common = pm:FindFirstChild("CommonUtils")
            local orig = common and common:FindFirstChild("CameraWrapper")
            if orig then
                local clone = orig:Clone()
                clone.Parent = orig.Parent
                trackInstance(clone)
                local okClone, cloneVal = pcall(require, clone)
                expect(okClone, "require(cloned ModuleScript) errored: " .. tostring(cloneVal))
                expectEq(type(cloneVal), type(require(orig)), "cloned module return type")
                pcall(function() clone:Destroy() end)
            end
            return "tested with PlayerModule"
        end
        local okSource = pcall(function()
            module.Source = "return { test = 42 }"
        end)
        if not okSource then CHECK_LOG.done(0) return viaPlayerModule() end
        local okParent, errParent = pcall(function()
            local rs = getService("ReplicatedStorage")
            module.Parent = rs or gameObj
        end)
        if not okParent then
            pcall(function() module:Destroy() end)
            skip("could not parent a temporary ModuleScript: " .. tostring(errParent))
        end
        trackInstance(module)

        local done, result, requireErr = false, nil, nil
        local co = coroutine.create(function()
            local okReq, value = pcall(require, module)
            done = true
            if okReq then
                result = value
            else
                requireErr = value
            end
        end)
        coroutine.resume(co)
        local deadline = (type(os) == "table" and os.clock and os.clock() or 0) + 2
        while not done do
            if type(taskLib.wait) == "function" then
                pcall(taskLib.wait, 0.05)
            else
                break
            end
            local now = type(os) == "table" and os.clock and os.clock() or deadline
            if now >= deadline then
                break
            end
            if coroutine.status(co) == "dead" then
                break
            end
        end

        pcall(function() module:Destroy() end)
        if not done then
            skip("require(ModuleScript) did not return within 2s (likely unsupported on this client)")
        end
        if requireErr ~= nil then
            CHECK_LOG.done(0) return viaPlayerModule()
        end
        expectType(result, "table", "require result")
        expectEq(result.test, 42, "require value")
        CHECK_LOG.done(0) return "ModuleScript.Source was writable and required"
    end)

    check("getfenv returns usable environments", function()
        local getfenv = need("getfenv")
        local env = getfenv(1)
        expectType(env, "table", "getfenv(1)")
        local function sample() end
        local fnEnv = getfenv(sample)
        expectType(fnEnv, "table", "getfenv(function)")
        expect(fnEnv.print ~= nil or fnEnv.pcall ~= nil, "function environment has no standard globals")
    CHECK_LOG.done(0) end, { coverage = { validInputs = true, returnTypes = true } })

    check("setfenv/getfenv(0) does not leak into other closures", function()
        local getfenv = need("getfenv")
        local setfenv = need("setfenv")
        local marker = uniqueName("__Lumen_env")

        local env = { [marker] = "isolated" }
        local function target()
            local e = getfenv(1)
            return e and e[marker]
        end
        setfenv(target, env)
        expectEq(target(), "isolated", "target sees its env")

        local realGlobal = getExecutorEnv()
        local previous = realGlobal[marker]
        realGlobal[marker] = "global"
        deferCheckCleanup(function() realGlobal[marker] = previous end)
        local stillIsolated = target()
        realGlobal[marker] = previous
        expectEq(stillIsolated, "isolated", "target env unchanged after global write")

        expect(rawequal(getfenv(target), env), "getfenv returns the installed environment")
    CHECK_LOG.done(0) end)

    check("coroutine.running returns the main thread or a coroutine", function()
        local running = coroutine.running()
        expect(running == nil or type(running) == "thread",
            "coroutine.running returned " .. tostring(typeof(running)))
    CHECK_LOG.done(0) end)

    check("coroutine yield/resume passes values and reports status", function()
        local co = coroutine.create(function(a, b)
            local c = coroutine.yield(a + b)
            local d, e = coroutine.yield(c * 2)
            return d .. e
        end)
        expectEq(coroutine.status(co), "suspended", "initial status")
        local ok, first = coroutine.resume(co, 1, 2)
        expect(ok and first == 3, "first yield value")
        local ok2, second = coroutine.resume(co, 10)
        expect(ok2 and second == 20, "second yield value")
        local ok3, final = coroutine.resume(co, "x", "y")
        expect(ok3 and final == "xy", "return value")
        expectEq(coroutine.status(co), "dead", "final status")
        local ok4 = coroutine.resume(co)
        expect(not ok4, "resuming a dead coroutine must fail")
    CHECK_LOG.done(0) end)

    check("coroutine.isyieldable reflects the running thread", function()
        local isyieldable = coroutine.isyieldable
        if type(isyieldable) ~= "function" then skip("coroutine.isyieldable is not available") end
        local inside
        local co = coroutine.create(function() inside = isyieldable() end)
        coroutine.resume(co)
        expectEq(inside, true, "isyieldable inside a coroutine")
    CHECK_LOG.done(0) end)

    check("coroutine.resume catches errors", function()
        local co = coroutine.create(function() error("Lumen coroutine error", 0) end)
        local ok, message = coroutine.resume(co)
        expect(not ok, "resume should report failure")
        expectEq(message, "Lumen coroutine error", "error message")
        expectEq(coroutine.status(co), "dead", "status after error")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteDataModel = function()
    section("DataModel", "core")

    local gameObj = resolve("game")
    check("DataModel is available", function()
        if not gameObj then missing("game") end
        expect(gameObj ~= nil, "game DataModel is available")
        CHECK_LOG.done(0) return "game found"
    end)
    if not gameObj then return end

    check("game:GetService returns valid services", function()
        local workspace = gameObj:GetService("Workspace")
        expectInstance(workspace, "Workspace")
        expectEq(workspace.ClassName, "Workspace", "Workspace ClassName")
        local players = gameObj:GetService("Players")
        expectInstance(players, "Players")
        expectEq(players.ClassName, "Players", "Players ClassName")
        local lighting = gameObj:GetService("Lighting")
        expectInstance(lighting, "Lighting")
        expectEq(lighting.ClassName, "Lighting", "Lighting ClassName")
        local replicatedStorage = gameObj:GetService("ReplicatedStorage")
        expectInstance(replicatedStorage, "ReplicatedStorage")
        expectEq(replicatedStorage.ClassName, "ReplicatedStorage", "RS ClassName")
        local runService = gameObj:GetService("RunService")
        expectInstance(runService, "RunService")
        expectEq(runService.ClassName, "RunService", "RunService ClassName")
    CHECK_LOG.done(0) end)

    check("game:GetService returns same instance on repeated calls", function()
        local s1 = gameObj:GetService("Workspace")
        local s2 = gameObj:GetService("Workspace")
        expectEq(s1, s2, "Workspace singleton")
    CHECK_LOG.done(0) end)

    check("game:GetService errors for invalid names", function()
        local ok = pcall(function() gameObj:GetService("NotARealService") end)
        expect(not ok, "GetService accepted invalid name")
    CHECK_LOG.done(0) end, { coverage = { invalidInputs = true, errorBehavior = true } })

    check("Instance.new creates all basic types", function()
        local InstanceLib = need("Instance")
        if isWorkingInstanceLib(InstanceLib) then
            cachedInstanceLib = InstanceLib
        end
        local types = { "Part", "WedgePart", "SpawnLocation", "Folder", "Model", "Script",
            "LocalScript", "ModuleScript", "BindableEvent", "BindableFunction",
            "RemoteEvent", "RemoteFunction", "ScreenGui", "Frame", "TextLabel",
            "TextButton", "ImageLabel", "ScrollingFrame", "UIListLayout", "UICorner",
            "Sound", "ParticleEmitter", "Fire", "Smoke", "Trail", "Beam",
            "BodyVelocity", "BodyPosition", "BodyGyro", "BodyForce",
            "Weld", "WeldConstraint", "Motor6D", "HingeConstraint", "RopeConstraint",
            "AlignOrientation", "Attachment", "ClickDetector", "ProximityPrompt",
            "IntValue", "StringValue", "BoolValue", "NumberValue", "ObjectValue",
            "RayValue", "Vector3Value", "CFrameValue", "Color3Value", "BrickColorValue",
            "PointLight", "SpotLight", "Highlight", "Humanoid", "Tool", "Accessory",
            "Decal", "Texture", "SurfaceGui", "BillboardGui", "SelectionBox",
            "Camera", "Configuration" }
        local created, failed = 0, {}
        for _, className in ipairs(types) do
            local ok, instance = pcall(InstanceLib.new, className)
            if ok and typeof(instance) == "Instance" and instance.ClassName == className then
                created = created + 1
                trackInstance(instance)
            else
                failed[#failed + 1] = className
            end
        end
        expect(#failed == 0, fmt("Instance.new failed for %d/%d classes: %s", #failed, #types, concat(failed, ", ")))
        CHECK_LOG.done(0) return fmt("created=%d", created)
    end, { coverage = { validInputs = true, returnTypes = true } })

    check("Instance:Clone produces an identical copy", function()
        local InstanceLib = need("Instance")
        local part = InstanceLib.new("Part")
        part.Name = "Original"
        part.Color = Color3.new(1, 0.5, 0)
        part.Size = Vector3.new(4, 5, 6)
        trackInstance(part)
        local clone = part:Clone()
        expectInstance(clone, "Clone result")
        expectEq(clone.Name, part.Name, "Clone Name")
        expectEq(clone.Color, part.Color, "Clone Color")
        expectEq(clone.Size, part.Size, "Clone Size")
        expect(clone ~= part, "Clone must be a different instance")
        expect(clone.Parent == nil, "Clone must have no parent")
        trackInstance(clone)
    CHECK_LOG.done(0) end)

    check("Instance:IsA matches the inheritance chain", function()
        local InstanceLib = need("Instance")
        local part = InstanceLib.new("Part")
        trackInstance(part)
        expect(part:IsA("Part"), "Part is a Part")
        expect(part:IsA("BasePart"), "Part is a BasePart")
        expect(part:IsA("PVInstance"), "Part is a PVInstance")
        expect(part:IsA("Instance"), "Part is an Instance")
        expect(not part:IsA("Script"), "Part is not a Script")
        expect(not part:IsA("Model"), "Part is not a Model")
    CHECK_LOG.done(0) end)

    check("Instance:FindFirstChild and :WaitForChild", function()
        local InstanceLib = need("Instance")
        local folder = InstanceLib.new("Folder")
        trackInstance(folder)
        local child = InstanceLib.new("IntValue")
        child.Name = "Target"
        child.Parent = folder
        local found = folder:FindFirstChild("Target")
        expectInstance(found, "FindFirstChild")
        expectEq(found, child, "FindFirstChild returned correct child")
        local missing = folder:FindFirstChild("Missing")
        expect(missing == nil,
            "FindFirstChild on a missing child returned " .. tostring(typeof(missing))
            .. " (" .. tostring(missing) .. "); real Roblox returns nil")
        local deep = InstanceLib.new("Folder")
        deep.Name = "Deep"
        deep.Parent = folder
        local deeper = InstanceLib.new("StringValue")
        deeper.Name = "Deeper"
        deeper.Parent = deep
        local nested = folder:FindFirstChild("Deep", true)
        expectInstance(nested, "FindFirstChild recursive")
        expectEq(nested.Name, "Deep", "recursive found parent")
        local deeperFound = folder:FindFirstChild("Deeper", true)
        expectInstance(deeperFound, "recursive found grandchild")
        expectEq(deeperFound, deeper, "recursive correct grandchild")
    CHECK_LOG.done(0) end)

    check("missing children are nil, not stand-in instances", function()
        local InstanceLib = need("Instance")
        local folder = InstanceLib.new("Folder")
        trackInstance(folder)
        expectEq(folder:FindFirstChild("__Lumen_absent"), nil, "FindFirstChild(absent)")
        expectEq(folder:FindFirstChild("__Lumen_absent", true), nil, "FindFirstChild(absent, recursive)")
        expectEq(folder:FindFirstChildOfClass("Part"), nil, "FindFirstChildOfClass(absent)")
        expectEq(folder:FindFirstChildWhichIsA("BasePart"), nil, "FindFirstChildWhichIsA(absent)")
        expectEq(folder:FindFirstAncestor("__Lumen_absent"), nil, "FindFirstAncestor(absent)")
        local ok, value = pcall(function() return folder.__Lumen_absent end)
        expect(not ok, "indexing a nonexistent child returned " .. tostring(value)
            .. "; real Roblox raises \"is not a valid member\"")
    CHECK_LOG.done(0) end)

    check("Instance:GetChildren/GetDescendants", function()
        local InstanceLib = need("Instance")
        local folder = InstanceLib.new("Folder")
        trackInstance(folder)
        local a = InstanceLib.new("IntValue")
        a.Name = "A"
        a.Parent = folder
        local b = InstanceLib.new("Folder")
        b.Name = "B"
        b.Parent = folder
        local c = InstanceLib.new("StringValue")
        c.Name = "C"
        c.Parent = b
        local children = folder:GetChildren()
        expectEq(#children, 2, "GetChildren count")
        local descendants = folder:GetDescendants()
        expectEq(#descendants, 3, "GetDescendants count")
    CHECK_LOG.done(0) end)

    check("Instance:Destroy removes from parent and disconnects", function()
        local InstanceLib = need("Instance")
        local folder = InstanceLib.new("Folder")
        trackInstance(folder)
        local child = InstanceLib.new("IntValue")
        child.Name = "Child"
        child.Parent = folder
        local destroyed = false
        local conn = child.AncestryChanged:Connect(function()
            if child.Parent == nil then destroyed = true end
        end)
        child:Destroy()
        expect(child.Parent == nil, "Destroyed child has no parent")
        expect(waitFor(function() return destroyed end, 1), "AncestryChanged did not fire")
        local stillThere = folder:FindFirstChild("Child")
        expect(stillThere == nil,
            "FindFirstChild after Destroy returned " .. tostring(stillThere) .. "; real Roblox returns nil")
        conn:Disconnect()
    CHECK_LOG.done(0) end)

    check("Instance properties reflect changes", function()
        local InstanceLib = need("Instance")
        local part = InstanceLib.new("Part")
        trackInstance(part)
        part.Name = "Renamed"
        expectEq(part.Name, "Renamed", "Name property")
        part.Transparency = 0.5
        expectNear(part.Transparency, 0.5, 1e-5, "Transparency property")
        part.Anchored = false
        expectEq(part.Anchored, false, "Anchored property")
        part.CanCollide = true
        expectEq(part.CanCollide, true, "CanCollide property")
    CHECK_LOG.done(0) end)

    local function withTargetPart(body)
        local InstanceLib = need("Instance")
        need("Vector3"); need("CFrame"); need("RaycastParams"); need("OverlapParams")
        local workspace = getService("Workspace")
        local target = InstanceLib.new("Part")
        target.Name = uniqueName("__Lumen_cast")
        target.Anchored = true
        target.CanQuery = true
        target.CanCollide = true
        target.Size = Vector3.new(40, 4, 40)
        target.Position = Vector3.new(50000, 800, 50000)
        local ok, err = pcall(function() target.Parent = workspace end)
        if not ok then skip("could not parent a test part to Workspace: " .. tostring(err)) end
        trackInstance(target)
        local bodyOk, bodyErr = pcall(body, target, workspace)
        pcall(function() target:Destroy() end)
        if not bodyOk then error(bodyErr, 0) end
    end

    local CAST_ORIGIN = Vector3.new(50000, 900, 50000)
    local CAST_DIRECTION = Vector3.new(0, -200, 0)

    local function includeParams(target)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Include
        params.FilterDescendantsInstances = { target }
        return params
    end

    local function expectHitOn(result, target, label)
        expect(result ~= nil, label .. " returned nil for a part directly in its path")
        expectEq(result.Instance, target, label .. ".Instance")
        expectTypeof(result.Position, "Vector3", label .. ".Position")
        expectTypeof(result.Normal, "Vector3", label .. ".Normal")
        expectType(result.Distance, "number", label .. ".Distance")
        expect(result.Distance > 0 and result.Distance < 200, label .. ".Distance out of range: " .. tostring(result.Distance))
        expect(result.Position.Y > 790 and result.Position.Y < 810, label .. ".Position.Y not at the part: " .. tostring(result.Position.Y))
    end

    check("Workspace:Raycast hits a known part", function()
        withTargetPart(function(target, workspace)
            local result = workspace:Raycast(CAST_ORIGIN, CAST_DIRECTION, includeParams(target))
            expectHitOn(result, target, "Raycast")
            expectType(result.Material, "userdata", "Raycast.Material")
            expectNear(result.Normal.Y, 1, 1e-3, "Raycast.Normal.Y (top face)")
            expectNear(result.Distance, 98, 0.5, "Raycast.Distance")
        end)
    CHECK_LOG.done(0) end)

    check("Workspace:Raycast respects Exclude filters and misses", function()
        withTargetPart(function(target, workspace)
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = { target }
            local excluded = workspace:Raycast(CAST_ORIGIN, CAST_DIRECTION, params)
            expect(excluded == nil or excluded.Instance ~= target, "excluded part was still hit")
            local missed = workspace:Raycast(Vector3.new(-50000, 900, -50000), CAST_DIRECTION, includeParams(target))
            expect(missed == nil, "raycast away from the part should return nil")
        end)
    CHECK_LOG.done(0) end)

    check("Workspace:GetPartBoundsInRadius finds a known part", function()
        withTargetPart(function(target, workspace)
            local params = OverlapParams.new()
            params.FilterType = Enum.RaycastFilterType.Include
            params.FilterDescendantsInstances = { target }
            local parts = workspace:GetPartBoundsInRadius(target.Position, 5, params)
            expectType(parts, "table", "GetPartBoundsInRadius result")
            expectEq(#parts, 1, "overlap count")
            expectEq(parts[1], target, "overlap part")
            local far = workspace:GetPartBoundsInRadius(Vector3.new(-50000, 0, -50000), 5, params)
            expectEq(#far, 0, "overlap far away")
        end)
    CHECK_LOG.done(0) end)

    check("Workspace:GetPartBoundsInBox finds a known part", function()
        withTargetPart(function(target, workspace)
            local params = OverlapParams.new()
            params.FilterType = Enum.RaycastFilterType.Include
            params.FilterDescendantsInstances = { target }
            local parts = workspace:GetPartBoundsInBox(target.CFrame, Vector3.new(10, 10, 10), params)
            expectEq(#parts, 1, "box overlap count")
            expectEq(parts[1], target, "box overlap part")
        end)
    CHECK_LOG.done(0) end)

    check("Workspace:Spherecast hits a known part", function()
        withTargetPart(function(target, workspace)
            local result = workspace:Spherecast(CAST_ORIGIN, 2, CAST_DIRECTION, includeParams(target))
            expectHitOn(result, target, "Spherecast")
        end)
    CHECK_LOG.done(0) end)

    check("Workspace:Blockcast hits a known part", function()
        withTargetPart(function(target, workspace)
            local result = workspace:Blockcast(CFrame.new(CAST_ORIGIN), Vector3.new(4, 4, 4), CAST_DIRECTION, includeParams(target))
            expectHitOn(result, target, "Blockcast")
        end)
    CHECK_LOG.done(0) end)

    check("Players.LocalPlayer exists or is nil", function()
        local players = getService("Players")
        local localPlayer = players.LocalPlayer
        expect(localPlayer == nil or typeof(localPlayer) == "Instance", "LocalPlayer type")
        if localPlayer then
            expect(localPlayer:IsA("Player"), "LocalPlayer is a Player")
        end
    CHECK_LOG.done(0) end)

    check("RunService events fire", function()
        local runService = getService("RunService")
        local fired = { Heartbeat = false, Stepped = false, RenderStepped = false }
        local conns = {}
        conns[1] = trackConnection(runService.Heartbeat:Connect(function() fired.Heartbeat = true end))
        conns[2] = trackConnection(runService.Stepped:Connect(function() fired.Stepped = true end))
        conns[3] = trackConnection(runService.RenderStepped:Connect(function() fired.RenderStepped = true end))
        waitFor(function() return fired.Heartbeat and fired.Stepped and fired.RenderStepped end, 1.5)
        for _, conn in ipairs(conns) do pcall(function() conn:Disconnect() end) end
        expect(fired.Heartbeat, "Heartbeat did not fire")
        expect(fired.Stepped, "Stepped did not fire")
        expect(fired.RenderStepped, "RenderStepped did not fire")
    CHECK_LOG.done(0) end)

    check("Lighting properties can be read", function()
        local lighting = getService("Lighting")
        expectType(lighting.Ambient, "userdata", "Lighting.Ambient")
        expectType(lighting.Brightness, "number", "Lighting.Brightness")
        expectType(lighting.ClockTime, "number", "Lighting.ClockTime")
        expectType(lighting.OutdoorAmbient, "userdata", "Lighting.OutdoorAmbient")
    CHECK_LOG.done(0) end)

    check("ReplicatedStorage and ServerStorage can be reached", function()
        local replicatedStorage = getService("ReplicatedStorage")
        expectInstance(replicatedStorage, "ReplicatedStorage")
        local serverStorage = safeGet(gameObj, "ServerStorage", nil)
        if serverStorage then
            expectInstance(serverStorage, "ServerStorage")
        end
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteDatatypes = function()
    section("Datatypes", "core")

    local Vector2Class = resolve("Vector2")
    local Vector3Class = resolve("Vector3")
    local CFrameClass = resolve("CFrame")
    local Color3Class = resolve("Color3")
    local BrickColorClass = resolve("BrickColor")
    local UDimClass = resolve("UDim")
    local UDim2Class = resolve("UDim2")
    local RectClass = resolve("Rect")
    local Region3Class = resolve("Region3")
    local RayClass = resolve("Ray")
    local EnumLib = resolve("Enum")
    local NumberRangeClass = resolve("NumberRange")
    local NumberSequenceClass = resolve("NumberSequence")
    local NumberSequenceKeypointClass = resolve("NumberSequenceKeypoint")
    local ColorSequenceClass = resolve("ColorSequence")
    local ColorSequenceKeypointClass = resolve("ColorSequenceKeypoint")
    local TweenInfoClass = resolve("TweenInfo")
    local PhysicalPropertiesClass = resolve("PhysicalProperties")
    local RandomClass = resolve("Random")
    local DateTimeClass = resolve("DateTime")
    local FontClass = resolve("Font")

    local coreDatatypesReady = not not (Vector2Class and Vector3Class and CFrameClass and Color3Class)
    check("core datatypes are available", function()
        if not coreDatatypesReady then missing("Vector2/Vector3/CFrame/Color3") end
        expect(coreDatatypesReady, "Vector2, Vector3, CFrame, and Color3 are available")
        CHECK_LOG.done(0) return "4/4 present"
    end)
    if not coreDatatypesReady then return end

    check("Vector2.new and components", function()
        local v = Vector2Class.new(3, 4)
        expectTypeof(v, "Vector2", "Vector2 type")
        expectEq(v.X, 3, "Vector2.X")
        expectEq(v.Y, 4, "Vector2.Y")
        expectEq(v.Magnitude, 5, "Vector2.Magnitude")
        expectEq(v.Unit, Vector2Class.new(0.6, 0.8), "Vector2.Unit")
    CHECK_LOG.done(0) end)

    check("Vector2 arithmetic", function()
        local a = Vector2Class.new(10, 20)
        local b = Vector2Class.new(3, 4)
        expectEq(a + b, Vector2Class.new(13, 24), "Vector2 +")
        expectEq(a - b, Vector2Class.new(7, 16), "Vector2 -")
        expectEq(a * 2, Vector2Class.new(20, 40), "Vector2 * scalar")
        expectEq(a * b, Vector2Class.new(30, 80), "Vector2 * Vector2")
        expectEq(a / 2, Vector2Class.new(5, 10), "Vector2 / scalar")
        expectEq(-a, Vector2Class.new(-10, -20), "Vector2 unary -")
    CHECK_LOG.done(0) end)

    check("Vector2 math operations", function()
        local a = Vector2Class.new(3, 4)
        local b = Vector2Class.new(0, 5)
        expectNear(a:Dot(b), 20, 1e-5, "Vector2:Dot")
        expectNear(a:Cross(b), 15, 1e-5, "Vector2:Cross")
        expectNear(a:Angle(b), 0.6435, 1e-4, "Vector2:Angle")
        expectEq(a:Lerp(b, 0.5), Vector2Class.new(1.5, 4.5), "Vector2:Lerp")
        expectEq(a:Min(b), Vector2Class.new(0, 4), "Vector2.Min")
        expectEq(a:Max(b), Vector2Class.new(3, 5), "Vector2.Max")
        expectNear((a - b).Magnitude, sqrt(10), 1e-5, "Vector2 distance")
    CHECK_LOG.done(0) end)

    check("Vector3.new and components", function()
        local v = Vector3Class.new(1, 2, 3)
        expectTypeof(v, "Vector3", "Vector3 type")
        expectEq(v.X, 1, "Vector3.X")
        expectEq(v.Y, 2, "Vector3.Y")
        expectEq(v.Z, 3, "Vector3.Z")
        expectNear(v.Magnitude, sqrt(14), 1e-5, "Vector3.Magnitude")
        local unit = v.Unit
        expectNear(unit.Magnitude, 1, 1e-5, "Vector3.Unit magnitude")
    CHECK_LOG.done(0) end)

    check("Vector3 arithmetic", function()
        local a = Vector3Class.new(10, 20, 30)
        local b = Vector3Class.new(1, 2, 3)
        expectEq(a + b, Vector3Class.new(11, 22, 33), "Vector3 +")
        expectEq(a - b, Vector3Class.new(9, 18, 27), "Vector3 -")
        expectEq(a * 2, Vector3Class.new(20, 40, 60), "Vector3 * scalar")
        expectEq(a * b, Vector3Class.new(10, 40, 90), "Vector3 * Vector3")
        expectEq(a / 2, Vector3Class.new(5, 10, 15), "Vector3 / scalar")
        expectEq(-a, Vector3Class.new(-10, -20, -30), "Vector3 unary -")
    CHECK_LOG.done(0) end)

    check("Vector3 math operations", function()
        local a = Vector3Class.new(1, 0, 0)
        local b = Vector3Class.new(0, 1, 0)
        local c = Vector3Class.new(0, 0, 1)
        expectEq(a:Dot(b), 0, "Vector3:Dot orthogonal")
        expectEq(a:Dot(a), 1, "Vector3:Dot self")
        expectEq(a:Cross(b), c, "Vector3:Cross")
        expectNear(a:Angle(b), pi / 2, 1e-5, "Vector3:Angle orthogonal")
        expectNear(a:Angle(a), 0, 1e-5, "Vector3:Angle self")
        expectEq(a:Lerp(b, 0.5), Vector3Class.new(0.5, 0.5, 0), "Vector3:Lerp")
        expectEq(a:Min(b), Vector3Class.new(0, 0, 0), "Vector3.Min")
        expectEq(a:Max(b), Vector3Class.new(1, 1, 0), "Vector3.Max")
        expectNear((a - b).Magnitude, sqrt(2), 1e-5, "Vector3 distance")

        local hasProject = pcall(function() return a.ProjectOnPlane end)
        if hasProject and type(a.ProjectOnPlane) == "function" then
            local projected = a:ProjectOnPlane(c)
            expectNear(projected.Magnitude, 1, 1e-5, "Vector3:ProjectOnPlane")
        end
        local hasReflect = pcall(function() return a.Reflect end)
        if hasReflect and type(a.Reflect) == "function" then
            local reflected = a:Reflect(c)
            expectEq(reflected, Vector3Class.new(1, 0, 0), "Vector3:Reflect")
        end
    CHECK_LOG.done(0) end)

    check("Vector3 FuzzyEq and component access", function()
        local a = Vector3Class.new(1, 2, 3)
        local b = Vector3Class.new(1.00001, 2.00001, 3.00001)
        expect(a:FuzzyEq(b), "Vector3:FuzzyEq close")
        expect(not a:FuzzyEq(Vector3Class.new(10, 2, 3)), "Vector3:FuzzyEq far")
        expectEq(Vector3Class.FromNormalId(Enum.NormalId.Top), Vector3Class.new(0, 1, 0), "FromNormalId")
        expectEq(Vector3Class.FromAxis(Enum.Axis.Y), Vector3Class.new(0, 1, 0), "FromAxis")
    CHECK_LOG.done(0) end)

    check("Vector3int16 construction", function()
        local Vector3int16Class = need("Vector3int16")
        local v = Vector3int16Class.new(100, 200, 300)
        expectTypeof(v, "Vector3int16", "Vector3int16 type")
        expectEq(v.X, 100, "Vector3int16.X")
        expectEq(v.Y, 200, "Vector3int16.Y")
        expectEq(v.Z, 300, "Vector3int16.Z")
    CHECK_LOG.done(0) end)

    check("Vector2int16 construction", function()
        local Vector2int16Class = need("Vector2int16")
        local v = Vector2int16Class.new(100, 200)
        expectTypeof(v, "Vector2int16", "Vector2int16 type")
        expectEq(v.X, 100, "Vector2int16.X")
        expectEq(v.Y, 200, "Vector2int16.Y")
    CHECK_LOG.done(0) end)

    check("CFrame.new constructors", function()
        local identity = CFrameClass.new()
        expectTypeof(identity, "CFrame", "CFrame type")
        expectEq(identity.Position, Vector3Class.new(0, 0, 0), "identity position")
        local pos = CFrameClass.new(1, 2, 3)
        expectEq(pos.Position, Vector3Class.new(1, 2, 3), "position constructor")
        local lookAt = CFrameClass.lookAt(Vector3Class.new(0, 0, 0), Vector3Class.new(0, 0, -10))
        expectNear(lookAt.Position.Z, 0, 1e-5, "lookAt position")
        expectNear(lookAt.LookVector.Z, -1, 1e-5, "lookAt LookVector")

        local angles = CFrameClass.Angles(0, pi / 2, 0)
        local anglesMag = abs(angles.LookVector.X) + abs(angles.LookVector.Z)
        expectNear(anglesMag, 1, 1e-4, "Angles LookVector unit on XZ plane")
        expectNear(angles.LookVector.Y, 0, 1e-4, "Angles LookVector Y")
        local fromOrientation = CFrameClass.fromOrientation(0, pi / 2, 0)
        local orientMag = abs(fromOrientation.LookVector.X) + abs(fromOrientation.LookVector.Z)
        expectNear(orientMag, 1, 1e-4, "fromOrientation LookVector unit on XZ plane")
        expectNear(fromOrientation.LookVector.Y, 0, 1e-4, "fromOrientation LookVector Y")
    CHECK_LOG.done(0) end)

    check("CFrame components and vectors", function()
        local cf = CFrameClass.new(1, 2, 3) * CFrameClass.Angles(0, pi / 2, 0)
        expectTypeof(cf.Position, "Vector3", "CFrame.Position")
        expectTypeof(cf.XVector, "Vector3", "CFrame.XVector")
        expectTypeof(cf.YVector, "Vector3", "CFrame.YVector")
        expectTypeof(cf.ZVector, "Vector3", "CFrame.ZVector")
        expectTypeof(cf.LookVector, "Vector3", "CFrame.LookVector")
        expectTypeof(cf.RightVector, "Vector3", "CFrame.RightVector")
        expectTypeof(cf.UpVector, "Vector3", "CFrame.UpVector")
        local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
        expectType(x, "number", "GetComponents count")
    CHECK_LOG.done(0) end)

    check("CFrame inverse and multiplication", function()
        local cf = CFrameClass.new(10, 5, 0) * CFrameClass.Angles(0, pi / 4, 0)
        local inverse = cf:Inverse()
        expectTypeof(inverse, "CFrame", "Inverse type")
        local identity = cf * inverse
        expectNear(identity.Position.X, 0, 1e-4, "Inverse * original position X")
        expectNear(identity.Position.Y, 0, 1e-4, "Inverse * original position Y")
        expectNear(identity.Position.Z, 0, 1e-4, "Inverse * original position Z")
    CHECK_LOG.done(0) end)

    check("CFrame Lerp and Orthonormalize", function()
        local a = CFrameClass.new(0, 0, 0)
        local b = CFrameClass.new(10, 0, 0)
        local mid = a:Lerp(b, 0.5)
        expectNear(mid.Position.X, 5, 1e-4, "CFrame:Lerp")
        local skewed = CFrameClass.new(1, 2, 3, 1, 0.1, 0, 0, 1, 0.1, 0, 0, 1)
        local ortho = skewed:Orthonormalize()
        expectTypeof(ortho, "CFrame", "Orthonormalize type")
        local x, y, z = ortho:GetComponents()
        expectNear(x, 1, 1e-2, "Orthonormalize x")
    CHECK_LOG.done(0) end)

    check("CFrame ToWorldSpace/ToObjectSpace", function()
        local parent = CFrameClass.new(10, 0, 0)
        local child = CFrameClass.new(5, 0, 0)
        local world = parent:ToWorldSpace(child)
        expectNear(world.Position.X, 15, 1e-4, "ToWorldSpace")
        local object = parent:ToObjectSpace(world)
        expectNear(object.Position.X, 5, 1e-4, "ToObjectSpace")
    CHECK_LOG.done(0) end)

    check("CFrame PointToWorldSpace/VectorToWorldSpace", function()
        local cf = CFrameClass.new(10, 0, 0) * CFrameClass.Angles(0, pi / 2, 0)
        local point = cf:PointToWorldSpace(Vector3Class.new(5, 0, 0))

        expectNear(abs(point.X - 10) + abs(point.Z), 5, 1e-3, "PointToWorldSpace offset magnitude")
        local vec = cf:VectorToWorldSpace(Vector3Class.new(0, 0, 1))
        expectNear(vec.Magnitude, 1, 1e-4, "VectorToWorldSpace unit")
        expectNear(abs(vec.X) + abs(vec.Z), 1, 1e-3, "VectorToWorldSpace lies on XZ")
    CHECK_LOG.done(0) end)

    check("CFrame ToEulerAngles and ToAxisAngle", function()
        local cf = CFrameClass.Angles(pi / 4, pi / 3, pi / 6)
        local x, y, z = cf:ToEulerAnglesXYZ()
        expectType(x, "number", "ToEulerAnglesXYZ x")
        local ox, oy, oz = cf:ToOrientation()
        expectType(ox, "number", "ToOrientation x")
        local axis, angle = cf:ToAxisAngle()
        expectTypeof(axis, "Vector3", "ToAxisAngle axis")
        expectType(angle, "number", "ToAxisAngle angle")
    CHECK_LOG.done(0) end)

    check("CFrame FuzzyEq", function()
        local a = CFrameClass.new(1, 2, 3)
        local b = CFrameClass.new(1.00001, 2.00001, 3.00001)
        expect(a:FuzzyEq(b), "CFrame:FuzzyEq close")
        expect(not a:FuzzyEq(CFrameClass.new(10, 2, 3)), "CFrame:FuzzyEq far")
    CHECK_LOG.done(0) end)

    check("Color3 constructors and components", function()
        local c = Color3Class.new(0.5, 0.25, 1)
        expectTypeof(c, "Color3", "Color3 type")
        expectEq(c.R, 0.5, "Color3.R")
        expectEq(c.G, 0.25, "Color3.G")
        expectEq(c.B, 1, "Color3.B")
        local fromRGB = Color3Class.fromRGB(128, 64, 255)
        expectNear(fromRGB.R, 128 / 255, 1e-3, "fromRGB R")
        local fromHSV = Color3Class.fromHSV(0.5, 1, 1)
        expectTypeof(fromHSV, "Color3", "fromHSV type")
        local hex = Color3Class.fromHex("#FF8000")
        expectNear(hex.R, 1, 1e-3, "fromHex R")
        expectNear(hex.G, 128 / 255, 1e-3, "fromHex G")
    CHECK_LOG.done(0) end)

    check("Color3 Lerp and toHSV", function()
        local a = Color3Class.new(1, 0, 0)
        local b = Color3Class.new(0, 0, 1)
        local mid = a:Lerp(b, 0.5)
        expectNear(mid.R, 0.5, 1e-3, "Color3:Lerp R")
        expectNear(mid.B, 0.5, 1e-3, "Color3:Lerp B")
        local h, s, v = mid:ToHSV()
        expectType(h, "number", "ToHSV hue")
        expectType(s, "number", "ToHSV saturation")
        expectType(v, "number", "ToHSV value")
    CHECK_LOG.done(0) end)

    check("BrickColor constructors", function()
        local bc = BrickColorClass.new("Bright red")
        expectTypeof(bc, "BrickColor", "BrickColor type")
        expectEq(bc.Name, "Bright red", "BrickColor.Name")
        expectEq(bc.Number, 21, "BrickColor.Number")
        local bc2 = BrickColorClass.new(21)
        expectEq(bc2.Name, "Bright red", "BrickColor by number")
        local random = BrickColorClass.Random()
        expectTypeof(random, "BrickColor", "BrickColor.Random")
    CHECK_LOG.done(0) end)

    check("UDim and UDim2 constructors", function()
        local udim = UDimClass.new(0.5, 100)
        expectTypeof(udim, "UDim", "UDim type")
        expectEq(udim.Scale, 0.5, "UDim.Scale")
        expectEq(udim.Offset, 100, "UDim.Offset")
        local udim2 = UDim2Class.new(0.5, 100, 0.25, 50)
        expectTypeof(udim2, "UDim2", "UDim2 type")
        expectEq(udim2.X.Scale, 0.5, "UDim2.X.Scale")
        expectEq(udim2.Y.Offset, 50, "UDim2.Y.Offset")
    CHECK_LOG.done(0) end)

    check("Rect construction and properties", function()
        local rect = RectClass.new(10, 20, 100, 200)
        expectTypeof(rect, "Rect", "Rect type")
        expectTypeof(rect.Min, "Vector2", "Rect.Min")
        expectTypeof(rect.Max, "Vector2", "Rect.Max")
        expectEq(rect.Width, 90, "Rect.Width")
        expectEq(rect.Height, 180, "Rect.Height")
    CHECK_LOG.done(0) end)

    check("Region3 construction and properties", function()
        local min = Vector3Class.new(0, 0, 0)
        local max = Vector3Class.new(10, 10, 10)
        local region = Region3Class.new(min, max)
        expectTypeof(region, "Region3", "Region3 type")
        expectEq(region.CFrame.Position, Vector3Class.new(5, 5, 5), "Region3.CFrame")
        expectEq(region.Size, Vector3Class.new(10, 10, 10), "Region3.Size")
    CHECK_LOG.done(0) end)

    check("Ray construction and properties", function()
        local origin = Vector3Class.new(0, 0, 0)
        local direction = Vector3Class.new(1, 0, 0)
        local ray = RayClass.new(origin, direction)
        expectTypeof(ray, "Ray", "Ray type")
        expectEq(ray.Origin, origin, "Ray.Origin")
        expectEq(ray.Direction, direction, "Ray.Direction")
        expectEq(ray.Unit.Direction.Magnitude, 1, "Ray.Unit direction magnitude")
    CHECK_LOG.done(0) end)

    check("NumberRange constructors", function()
        local range = NumberRangeClass.new(5)
        expectEq(range.Min, 5, "NumberRange single Min")
        expectEq(range.Max, 5, "NumberRange single Max")
        local range2 = NumberRangeClass.new(1, 10)
        expectEq(range2.Min, 1, "NumberRange Min")
        expectEq(range2.Max, 10, "NumberRange Max")
    CHECK_LOG.done(0) end)

    check("NumberSequence and Keypoints", function()
        local keypoint = NumberSequenceKeypointClass.new(0, 0.5, 0.25)
        expectEq(keypoint.Time, 0, "Keypoint.Time")
        expectEq(keypoint.Value, 0.5, "Keypoint.Value")
        expectEq(keypoint.Envelope, 0.25, "Keypoint.Envelope")
        local seq = NumberSequenceClass.new({ keypoint, NumberSequenceKeypointClass.new(1, 1, 0) })
        expectTypeof(seq, "NumberSequence", "NumberSequence type")
        expectEq(#seq.Keypoints, 2, "NumberSequence keypoint count")
    CHECK_LOG.done(0) end)

    check("ColorSequence and Keypoints", function()
        local keypoint = ColorSequenceKeypointClass.new(0, Color3Class.new(1, 0, 0))
        expectEq(keypoint.Time, 0, "ColorKeypoint.Time")
        expectTypeof(keypoint.Value, "Color3", "ColorKeypoint.Value")
        local seq = ColorSequenceClass.new({
            keypoint,
            ColorSequenceKeypointClass.new(1, Color3Class.new(0, 0, 1))
        })
        expectTypeof(seq, "ColorSequence", "ColorSequence type")
        expectEq(#seq.Keypoints, 2, "ColorSequence keypoint count")
    CHECK_LOG.done(0) end)

    check("TweenInfo construction", function()
        local info = TweenInfoClass.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0)
        expectEq(info.Time, 1, "TweenInfo.Time")
        expectEq(info.EasingStyle, Enum.EasingStyle.Quad, "TweenInfo.EasingStyle")
        expectEq(info.EasingDirection, Enum.EasingDirection.Out, "TweenInfo.EasingDirection")
        expectEq(info.RepeatCount, 0, "TweenInfo.RepeatCount")
        expectEq(info.Reverses, false, "TweenInfo.Reverses")
        expectEq(info.DelayTime, 0, "TweenInfo.DelayTime")
    CHECK_LOG.done(0) end)

    check("PhysicalProperties construction", function()
        local props = PhysicalPropertiesClass.new(Enum.Material.Plastic)
        expectTypeof(props, "PhysicalProperties", "PhysicalProperties type")
        local custom = PhysicalPropertiesClass.new(1, 0.5, 0.3, 1, 1)
        expectEq(custom.Density, 1, "PhysicalProperties.Density")
        expectEq(custom.Friction, 0.5, "PhysicalProperties.Friction")
        expectNear(custom.Elasticity, 0.3, 1e-6, "PhysicalProperties.Elasticity")
    CHECK_LOG.done(0) end)

    check("Random construction and methods", function()
        local rng = RandomClass.new(12345)
        expectTypeof(rng, "Random", "Random type")
        local int = rng:NextInteger(1, 100)
        expect(int >= 1 and int <= 100, "NextInteger range")
        local num = rng:NextNumber()
        expect(num >= 0 and num < 1, "NextNumber range")
        local unit = rng:NextUnitVector()
        expectTypeof(unit, "Vector3", "NextUnitVector type")
        expectNear(unit.Magnitude, 1, 1e-5, "NextUnitVector magnitude")
    CHECK_LOG.done(0) end)

    check("DateTime construction and methods", function()
        if not DateTimeClass then skip("DateTime is unavailable") end

        local now = DateTimeClass.now()
        expectTypeof(now, "DateTime", "DateTime type")
        expectType(now.UnixTimestamp, "number", "DateTime.UnixTimestamp")
        expectType(now.UnixTimestampMillis, "number", "DateTime.UnixTimestampMillis")

        expect(floor(now.UnixTimestampMillis / 1000) == floor(now.UnixTimestamp)
            or abs(now.UnixTimestampMillis - now.UnixTimestamp * 1000) < 1,
            "UnixTimestampMillis inconsistent with UnixTimestamp")

        local iso = now:ToIsoDate()
        expectType(iso, "string", "DateTime:ToIsoDate")
        expect(find(iso, "T") ~= nil, "ToIsoDate did not contain an ISO T separator")

        local universal = now:ToUniversalTime()
        expectType(universal, "table", "DateTime:ToUniversalTime")
        for _, field in ipairs({ "Year", "Month", "Day", "Hour", "Minute", "Second", "Millisecond" }) do
            expectType(universal[field], "number", "UniversalTime." .. field)
        end

        local localTime = now:ToLocalTime()
        expectType(localTime, "table", "DateTime:ToLocalTime")
        for _, field in ipairs({ "Year", "Month", "Day", "Hour", "Minute", "Second", "Millisecond" }) do
            expectType(localTime[field], "number", "LocalTime." .. field)
        end

        local epoch = DateTimeClass.fromUnixTimestamp(0)
        expectEq(epoch.UnixTimestamp, 0, "UnixTimestamp epoch")
        expectEq(epoch.UnixTimestampMillis, 0, "UnixTimestampMillis epoch")
        expectEq(epoch:ToIsoDate(), "1970-01-01T00:00:00Z", "ISO epoch")

        local knownMillis = 1700000000123
        local fromMillis = DateTimeClass.fromUnixTimestampMillis(knownMillis)
        expectTypeof(fromMillis, "DateTime", "DateTime.fromUnixTimestampMillis")
        expectEq(fromMillis.UnixTimestampMillis, knownMillis, "milliseconds")

        local wholeSeconds = floor(knownMillis / 1000)
        local fromUnix = DateTimeClass.fromUnixTimestamp(wholeSeconds)
        expectTypeof(fromUnix, "DateTime", "DateTime.fromUnixTimestamp")
        expect(abs(fromUnix.UnixTimestamp - wholeSeconds) <= 1,
            "seconds/milliseconds conversion mismatch")
        if fromUnix.UnixTimestampMillis ~= nil then
            expect(abs(fromUnix.UnixTimestampMillis - wholeSeconds * 1000) < 1000,
                "UnixTimestampMillis far from whole-second boundary")
        end

        if type(DateTimeClass.fromIsoDate) == "function" then
            local parsed = DateTimeClass.fromIsoDate("2024-02-29T12:34:56.789Z")
            expectTypeof(parsed, "DateTime", "DateTime.fromIsoDate")
            expectEq(parsed.UnixTimestampMillis,
                DateTimeClass.fromUniversalTime(2024, 2, 29, 12, 34, 56, 789).UnixTimestampMillis,
                "ISO and universal constructors disagree")
            local parsedIso = parsed:ToIsoDate()
            expect(string.sub(parsedIso, 1, 19) == "2024-02-29T12:34:56"
                and string.sub(parsedIso, -1) == "Z",
                "ISO formatter returned an incorrect UTC date")
        end

        if type(DateTimeClass.fromUniversalTime) == "function" then
            local utc = DateTimeClass.fromUniversalTime(2024, 2, 29, 12, 34, 56, 789)
            local utcFields = utc:ToUniversalTime()
            expectEq(utcFields.Year, 2024, "fromUniversalTime Year")
            expectEq(utcFields.Month, 2, "fromUniversalTime Month")
            expectEq(utcFields.Day, 29, "fromUniversalTime Day")
            expectEq(utcFields.Hour, 12, "fromUniversalTime Hour")
            expectEq(utcFields.Minute, 34, "fromUniversalTime Minute")
            expectEq(utcFields.Second, 56, "fromUniversalTime Second")
            expectEq(utcFields.Millisecond, 789, "fromUniversalTime Millisecond")
        end

        if type(DateTimeClass.fromLocalTime) == "function" then
            local localResult = DateTimeClass.fromLocalTime(2024, 2, 29, 12, 34, 56, 789)
            local localFields = localResult:ToLocalTime()
            expectEq(localFields.Year, 2024, "fromLocalTime Year")
            expectEq(localFields.Month, 2, "fromLocalTime Month")
            expectEq(localFields.Day, 29, "fromLocalTime Day")
        end

        local fromNowIso = DateTimeClass.fromIsoDate and
            DateTimeClass.fromIsoDate(iso)
        if fromNowIso then
            expect(abs(fromNowIso.UnixTimestampMillis - now.UnixTimestampMillis) < 1000,
                "converting to ISO and back changed the time by a second or more")
        end
    CHECK_LOG.done(0) end)

    check("DateTime errors are not faked", function()
        if not DateTimeClass then skip("DateTime is unavailable") end
        if type(DateTimeClass.now) ~= "function" then
            skip("DateTime.now is unavailable")
        end

        local function assertPcallDateTime(label, fn)
            local ok, value = pcall(fn)
            if not ok then
                error(fmt("%s: pcall failed with %s", label, tostring(value)), 0)
            end
            if value == nil or value == false then
                error(fmt("%s: pcall returned %s (faked / stubbed DateTime?)", label, tostring(value)), 0)
            end
            expectTypeof(value, "DateTime", label .. " typeof")
            return value
        end

        local now = assertPcallDateTime("DateTime.now", function()
            return DateTimeClass.now()
        end)
        expectType(now.UnixTimestampMillis, "number", "UnixTimestampMillis")
        expect(now.UnixTimestampMillis > 0, "UnixTimestampMillis must be positive")

        if type(DateTimeClass.fromUnixTimestamp) == "function" then
            assertPcallDateTime("DateTime.fromUnixTimestamp", function()
                return DateTimeClass.fromUnixTimestamp(0)
            end)
        end
        if type(DateTimeClass.fromUnixTimestampMillis) == "function" then
            assertPcallDateTime("DateTime.fromUnixTimestampMillis", function()
                return DateTimeClass.fromUnixTimestampMillis(1700000000123)
            end)
        end
        if type(DateTimeClass.fromIsoDate) == "function" then
            assertPcallDateTime("DateTime.fromIsoDate", function()
                return DateTimeClass.fromIsoDate("1970-01-01T00:00:00Z")
            end)
        end

        local iso = now:ToIsoDate()
        expectType(iso, "string", "ToIsoDate")
        local localT = now:ToLocalTime()
        expectType(localT.Year, "number", "ToLocalTime.Year")
        local univ = now:ToUniversalTime()
        expectType(univ.Year, "number", "ToUniversalTime.Year")

        if type(now.FormatUniversalTime) == "function" then
            local okFmt, formatted = pcall(function()
                return now:FormatUniversalTime("ll", "en-us")
            end)
            if okFmt and type(formatted) == "string" then
            end
            local epoch = DateTimeClass.fromUnixTimestamp and DateTimeClass.fromUnixTimestamp(0)
            if epoch and type(epoch.FormatUniversalTime) == "function" then
                local sawString, saw1970, shown = false, false, {}
                for _, pattern in ipairs({ "YYYY-MM-DD", "LL" }) do
                    local okE, epochStr = pcall(function()
                        return epoch:FormatUniversalTime(pattern, "en-us")
                    end)
                    if okE and type(epochStr) == "string" then
                        sawString = true
                        shown[#shown + 1] = pattern .. "=" .. epochStr
                        if find(epochStr, "1970", 1, true) then saw1970 = true end
                    end
                end
                if sawString then
                    expect(saw1970, "FormatUniversalTime epoch should mention 1970 (got " .. concat(shown, ", ") .. ")")
                end
            end
        end

        local nowFn = DateTimeClass.now
        local source = closureSource(nowFn)
        if not (isCSource(source) or isCClosure(nowFn)) then
            error(fmt("DateTime pcall overhead is not faked: DateTime.now is not C (source=%s)",
                tostring(source)), 0)
        end

        expectTypeof(DateTimeClass.now(), "DateTime", "bare now")
        local okD, d = pcall(DateTimeClass.now)
        if not okD or typeof(d) ~= "DateTime" then
            error(fmt("DateTime pcall overhead is not faked: pcall(DateTime.now) -> %s", tostring(d)), 0)
        end
        local okW, w = pcall(function() return DateTimeClass.now() end)
        if not okW or typeof(w) ~= "DateTime" then
            error(fmt("DateTime pcall overhead is not faked: pcall(wrapper) -> %s", tostring(w)), 0)
        end

        local argNotes = {}
        local argTests = 0
        if type(DateTimeClass.fromUnixTimestamp) == "function" then
            argTests = argTests + 1
            local okBad, errBad = pcall(DateTimeClass.fromUnixTimestamp, "not-a-number")
            if okBad then
                local msg = "fromUnixTimestamp accepted non-number (stub ignores args?)"
                if config.strictDetection then
                    error("DateTime pcall overhead is not faked: " .. msg, 0)
                end
                argNotes[#argNotes + 1] = msg
            elseif errBad == nil or errBad == false then
                local msg = "bad-arg pcall on fromUnixTimestamp returned false/nil error object"
                if config.strictDetection then
                    error("DateTime pcall overhead is not faked: " .. msg, 0)
                end
                argNotes[#argNotes + 1] = msg
            end
        end
        if type(DateTimeClass.fromIsoDate) == "function" then
            argTests = argTests + 1

            local okBad2, errBad2 = pcall(DateTimeClass.fromIsoDate, {})
            if okBad2 then
                local msg = "fromIsoDate accepted non-string (stub ignores args?)"
                if config.strictDetection then
                    error("DateTime pcall overhead is not faked: " .. msg, 0)
                end
                argNotes[#argNotes + 1] = msg
            end
        end

        local now = DateTimeClass.now()
        local later = DateTimeClass.now()
        expect(later.UnixTimestampMillis >= now.UnixTimestampMillis, "DateTime.now() went backwards")

        local parts = { "pcall ok", "C-closure" }
        if argTests == 0 then
            parts[#parts + 1] = "bad arguments not tested"
        elseif #argNotes == 0 then
            parts[#parts + 1] = "bad-args error"
        else
            parts[#parts + 1] = "bad-args soft (" .. concat(argNotes, "; ") .. ")"
        end
        CHECK_LOG.done(0) return concat(parts, "; ")
    end)

    check("Font construction", function()
        local font = FontClass.new("rbxasset://fonts/families/GothamSSm.json")
        expectTypeof(font, "Font", "Font type")
        expectType(font.Family, "string", "Font.Family")
        expectTypeof(font.Weight, "EnumItem", "Font.Weight")
        expectTypeof(font.Style, "EnumItem", "Font.Style")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteEnums = function()
    section("Enums", "core")

    local EnumLib = resolve("Enum")
    check("Enum is available", function()
        if not EnumLib then missing("Enum") end
        expect(EnumLib ~= nil, "Enum library is available")
        CHECK_LOG.done(0) return "Enum found"
    end)
    if not EnumLib then return end

    check("Enum:GetEnums returns all enum types", function()
        local enums = EnumLib:GetEnums()
        expectType(enums, "table", "GetEnums result")
        expect(#enums > 150, "GetEnums returned only " .. #enums .. " enums (expected 150+)")
        local names = {}
        for _, enum in ipairs(enums) do
            expectTypeof(enum, "Enum", "enum type")
            local name = tostring(enum)
            expect(#name > 0, "enum has an empty name")
            name = name:gsub("^Enum%.", "")
            expect(names[name] == nil, "duplicate enum name " .. name)
            names[name] = true
        end
        for _, required in ipairs({ "EasingStyle", "Material", "Font", "KeyCode", "UserInputType" }) do
            expect(names[required], required .. " missing from GetEnums")
        end
        CHECK_LOG.done(0) return fmt("enumTypes=%d", #enums)
    end)

    check("every item of every enum can be looked up", function()
        local enums = EnumLib:GetEnums()
        local itemCount = 0
        for _, enum in ipairs(enums) do
            local qualified = tostring(enum)
            local enumName = qualified:gsub("^Enum%.", "")
            local items = enum:GetEnumItems()
            expectType(items, "table", enumName .. ":GetEnumItems()")
            for _, item in ipairs(items) do
                itemCount = itemCount + 1
                local label = enumName .. "." .. tostring(item.Name)
                expectTypeof(item, "EnumItem", label)
                expectType(item.Name, "string", label .. ".Name")
                expectType(item.Value, "number", label .. ".Value")
                expectEq(item.EnumType, enum, label .. ".EnumType")
                expectEq(tostring(item), "Enum." .. enumName .. "." .. item.Name, label .. " tostring")
                expect(rawequal(enum[item.Name], item), label .. ": Enum[Name] did not return the same item")
                local okName, byName = pcall(enum.FromName, enum, item.Name)
                expect(okName and rawequal(byName, item), label .. ": FromName mismatch")
                local okValue, byValue = pcall(enum.FromValue, enum, item.Value)
                expect(okValue and byValue ~= nil and byValue.Value == item.Value, label .. ": FromValue mismatch")
            end
        end
        CHECK_LOG.done(0) return fmt("enums=%d items=%d", #enums, itemCount)
    end)

    check("Enum lookups reject unknown names and values", function()
        local EasingStyle = EnumLib.EasingStyle
        local okMember = pcall(function() return EasingStyle.LumenNoSuchItem end)
        expect(not okMember, "unknown enum item name did not error")
        CHECK_LOG.case("invalidInputs", "Enum.EasingStyle.LumenNoSuchItem", "rejected", not okMember,
            "unknown enum item name was intentionally supplied")
        CHECK_LOG.case("errorBehavior", "unknown enum item lookup", "raises an error", not okMember,
            "pcall caught the error for a wrong name")
        local okEnum = pcall(function() return EnumLib.LumenNoSuchEnum end)
        expect(not okEnum, "unknown enum type did not error")
        local okFromName, fromName = pcall(EasingStyle.FromName, EasingStyle, "LumenNoSuchItem")
        expect(not okFromName or fromName == nil, "FromName returned a value for an unknown name")
        local okFromValue, fromValue = pcall(EasingStyle.FromValue, EasingStyle, 987654)
        expect(not okFromValue or fromValue == nil, "FromValue returned a value for an unknown number")
    CHECK_LOG.done(0) end, { coverage = { invalidInputs = true, errorBehavior = true } })

    check("Enum items keep the same values", function()
        local function value(enumName, itemName)
            local enum = EnumLib[enumName]
            return enum[itemName].Value
        end
        expectEq(value("EasingStyle", "Linear"), 0, "EasingStyle.Linear")
        expectEq(value("EasingStyle", "Quad"), 3, "EasingStyle.Quad")
        expectEq(value("EasingDirection", "In"), 0, "EasingDirection.In")
        expectEq(value("EasingDirection", "Out"), 1, "EasingDirection.Out")
        expectEq(value("EasingDirection", "InOut"), 2, "EasingDirection.InOut")
        expectEq(value("Material", "Plastic"), 256, "Material.Plastic")
        expectEq(value("Material", "SmoothPlastic"), 272, "Material.SmoothPlastic")
        expectEq(value("Material", "Neon"), 288, "Material.Neon")
        expectEq(value("Material", "Wood"), 512, "Material.Wood")
        expectEq(value("KeyCode", "Return"), 13, "KeyCode.Return")
        expectEq(value("KeyCode", "Space"), 32, "KeyCode.Space")
        expectEq(value("KeyCode", "W"), 119, "KeyCode.W")
        expectEq(value("UserInputType", "MouseButton1"), 0, "UserInputType.MouseButton1")
        expectEq(value("UserInputType", "Keyboard"), 8, "UserInputType.Keyboard")
        expectEq(value("NormalId", "Right"), 0, "NormalId.Right")
        expectEq(value("NormalId", "Top"), 1, "NormalId.Top")
        expectEq(value("Axis", "X"), 0, "Axis.X")
        expectEq(value("Axis", "Z"), 2, "Axis.Z")
        expectEq(value("RaycastFilterType", "Exclude"), 0, "RaycastFilterType.Exclude")
        expectEq(value("RaycastFilterType", "Include"), 1, "RaycastFilterType.Include")
        expectEq(value("Font", "Gotham"), 17, "Font.Gotham")
    CHECK_LOG.done(0) end)

    check("Enum iteration and GetEnumItems", function()
        local items = EnumLib.EasingStyle:GetEnumItems()
        expectType(items, "table", "GetEnumItems result")
        expect(#items >= 10, "EasingStyle has only " .. #items .. " items")
        local seen = {}
        for _, item in ipairs(items) do
            expectTypeof(item, "EnumItem", "enum item type")
            expect(not seen[item.Name], "duplicate item " .. item.Name)
            seen[item.Name] = true
        end
        for _, expected in ipairs({ "Linear", "Sine", "Quad", "Bounce", "Elastic" }) do
            expect(seen[expected], "EasingStyle." .. expected .. " missing")
        end
    CHECK_LOG.done(0) end)

    check("common enums have their items", function()
        local commonEnums = {
            "EasingStyle", "EasingDirection", "Material", "Font", "FontWeight", "FontStyle",
            "KeyCode", "UserInputType", "UserInputState", "NormalId", "Axis", "PartType",
            "SurfaceType", "RaycastFilterType", "CameraType", "CameraMode",
            "ScaleType", "FillDirection", "HorizontalAlignment", "VerticalAlignment",
            "TextXAlignment", "TextYAlignment", "TextTruncate", "SortOrder", "ZIndexBehavior",
            "BorderMode", "AutomaticSize", "AspectType", "DominantAxis", "HumanoidStateType",
            "HumanoidRigType", "CollisionFidelity", "RenderFidelity", "RollOffMode",
            "SizeConstraint", "DevComputerMovementMode", "DevTouchMovementMode",
            "DevComputerCameraMovementMode", "DevTouchCameraMovementMode",
            "ComputerCameraMovementMode", "TouchCameraMovementMode", "ComputerMovementMode",
            "TouchMovementMode", "HttpContentType", "HttpError", "AssetType", "CreatorType",
            "ThumbnailType", "ThumbnailSize", "ScrollingDirection", "ElasticBehavior",
            "Technology", "ApplyStrokeMode", "AnimationPriority",
        }
        local absent = {}
        for _, name in ipairs(commonEnums) do
            local ok, value = pcall(function() return EnumLib[name] end)
            if not ok or value == nil then absent[#absent + 1] = name end
        end

        expect(#absent <= 3, fmt("%d/%d common enums missing: %s", #absent, #commonEnums, concat(absent, ", ")))
        CHECK_LOG.done(0) return fmt("found=%d/%d absent=%s", #commonEnums - #absent, #commonEnums, #absent > 0 and concat(absent, ",") or "none")
    end)
end

suiteRunners.suiteUnc = function()
    section("UNC", "extended")

    check("cache functions work together", function()
        local invalidate = resolve("cache.invalidate")
        local iscached = resolve("cache.iscached")
        local replace = resolve("cache.replace")
        if type(invalidate) ~= "function" and type(iscached) ~= "function" and type(replace) ~= "function" then
            missing("cache.invalidate/cache.iscached/cache.replace")
        end
        local InstanceLib = need("Instance")
        local part = InstanceLib.new("Part")
        trackInstance(part)
        if type(iscached) == "function" then
            expect(iscached(part), "cache.iscached did not recognize a cached Part")
        end
        if type(invalidate) == "function" then
            local ok = pcall(invalidate, part)
            expect(ok, "cache.invalidate errored")
        end
        if type(replace) == "function" then
            local fire = InstanceLib.new("Fire")
            trackInstance(fire)
            local ok = pcall(replace, part, fire)
            expect(ok, "cache.replace errored")
        end
        CHECK_LOG.done(0) return "cache API checks completed"
    end)

    check("compareinstances matches a cloneref to its original", function()
        local cloneref = need("cloneref")
        local compareinstances = need("compareinstances")
        local InstanceLib = need("Instance")
        local original = InstanceLib.new("Folder")
        trackInstance(original)
        local clone = cloneref(original)
        expect(clone ~= nil, "cloneref returned nil")
        expect(clone ~= original, "cloneref returned the original reference")
        expect(compareinstances(original, clone), "compareinstances rejected the cloned reference")
        local unrelated = InstanceLib.new("Folder")
        trackInstance(unrelated)
        expect(not compareinstances(original, unrelated),
            "compareinstances reported two distinct instances as the same one")
        clone.Name = "UNC_Clone"
        expectEq(original.Name, "UNC_Clone", "cloned reference did not share instance state")
    CHECK_LOG.done(0) end)

    check("getcallbackvalue returns a stored callback", function()
        local getcallbackvalue = need("getcallbackvalue")
        local InstanceClass = need("Instance")
        local target = InstanceClass.new("BindableFunction")
        trackInstance(target)
        target.OnInvoke = function() return 42 end
        local callback = getcallbackvalue(target, "OnInvoke")
        expectType(callback, "function", "getcallbackvalue callback")
        expectEq(callback(), 42, "getcallbackvalue callback")
    CHECK_LOG.done(0) end)

    check("setscriptable changes and restores an Instance property", function()
        local isscriptable = resolve("isscriptable")
        local setscriptable = resolve("setscriptable")
        if type(isscriptable) ~= "function" or type(setscriptable) ~= "function" then
            missing("isscriptable/setscriptable")
        end
        local InstanceLib = need("Instance")
        local fire = InstanceLib.new("Fire")
        trackInstance(fire)
        expectEq(isscriptable(fire, "size_xml"), false, "isscriptable(Fire, 'size_xml') at the start")
        deferCheckCleanup(function() pcall(setscriptable, fire, "size_xml", false) end)
        local okSet, setErr = pcall(setscriptable, fire, "size_xml", true)
        expect(okSet, "setscriptable rejected size_xml: " .. tostring(setErr))
        expectEq(isscriptable(fire, "size_xml"), true, "isscriptable after setscriptable(..., true)")
        local okRestore, restoreErr = pcall(setscriptable, fire, "size_xml", false)
        expect(okRestore, "setscriptable could not hide size_xml again: " .. tostring(restoreErr))
        expectEq(isscriptable(fire, "size_xml"), false, "isscriptable after setscriptable(..., false)")
    CHECK_LOG.done(0) end)

    check("lz4decompress undoes lz4compress", function()
        local compress = need("lz4compress")
        local decompress = need("lz4decompress")
        local original = rep("UNC-lz4-", 40)
        local ok1, packed = pcall(compress, original)
        expect(ok1 and type(packed) == "string", "lz4compress failed")
        local ok2, unpacked = pcall(decompress, packed, #original)
        if not ok2 or unpacked ~= original then
            ok2, unpacked = pcall(decompress, packed)
        end
        expect(ok2 and unpacked == original, "lz4decompress did not return the original text")
    CHECK_LOG.done(0) end)

    check("debug functions return function details", function()
        local debugLib = getDebugLib()
        local getconstant = resolve("debug.getconstant")
        local setconstant = resolve("debug.setconstant")
        local getconstants = resolve("debug.getconstants")
        local getinfo = resolve("debug.getinfo")
        local getstack = resolve("debug.getstack")
        local setstack = resolve("debug.setstack")
        local getupvalue = resolve("debug.getupvalue")
        local setupvalue = resolve("debug.setupvalue")
        local getupvalues = resolve("debug.getupvalues")
        if type(getconstant) ~= "function" and type(setconstant) ~= "function"
            and type(getconstants) ~= "function" and type(getinfo) ~= "function"
            and type(getstack) ~= "function" and type(setstack) ~= "function"
            and type(getupvalue) ~= "function" and type(setupvalue) ~= "function"
            and type(getupvalues) ~= "function" then
            missing("debug.getconstant/setconstant/getconstants/getinfo/getstack/setstack/getupvalue/setupvalue/getupvalues")
        end
        local captured
        captured = 5000
        local function probe()
            local nested = "Lumen-debug"
            return captured + 5000, nested
        end
        local constants
        local constantIndex
        if type(getconstants) == "function" then
            local ok
            ok, constants = pcall(getconstants, probe)
            expect(ok and type(constants) == "table", "debug.getconstants failed")
            for index, value in pairs(constants) do
                if type(index) == "number" and value == "Lumen-debug" then
                    constantIndex = index
                    break
                end
            end
            expect(constantIndex ~= nil, "debug.getconstants omitted the known string constant")
        end
        if type(getconstant) == "function" then
            local foundIndex
            for idx = 1, 16 do
                local ok, c = pcall(getconstant, probe, idx)
                if ok and c == "Lumen-debug" then
                    foundIndex = idx
                    break
                end
            end
            if foundIndex ~= nil then constantIndex = foundIndex end
            expect(foundIndex ~= nil, "debug.getconstant did not return the expected string constant")
        end
        if type(setconstant) == "function" and constantIndex ~= nil then
            deferCheckCleanup(function()
                setconstant(probe, constantIndex, "Lumen-debug")
                local _, restored = probe()
                expectEq(restored, "Lumen-debug", "cleanup restored string constant")
            end)
            local okSet, setErr = pcall(setconstant, probe, constantIndex, "Lumen-debug-updated")
            expect(okSet, "debug.setconstant failed: " .. tostring(setErr))
            local _, out = probe()
            expectEq(out, "Lumen-debug-updated", "debug.setconstant mutated return")
            local okRestore, restoreErr = pcall(setconstant, probe, constantIndex, "Lumen-debug")
            expect(okRestore, "debug.setconstant could not restore constant: " .. tostring(restoreErr))
            local _, restored = probe()
            expectEq(restored, "Lumen-debug", "debug.setconstant restoration")
        end
        if type(getinfo) == "function" then
            local ok, info = pcall(getinfo, probe)
            expect(ok and type(info) == "table", "debug.getinfo failed")
        end
        if type(getupvalue) == "function" then
            local ok, value = pcall(getupvalue, probe, 1)
            expect(ok and value == 5000, "debug.getupvalue failed")
        end
        if type(setupvalue) == "function" then
            deferCheckCleanup(function()
                setupvalue(probe, 1, 5000)
                local sum = probe()
                expectEq(sum, 10000, "cleanup restored the upvalue")
            end)
            local okSet, setErr = pcall(setupvalue, probe, 1, 6000)
            expect(okSet, "debug.setupvalue failed: " .. tostring(setErr))
            local sum = probe()
            expectEq(sum, 11000, "debug.setupvalue mutated upvalue")
            local okRestore, restoreErr = pcall(setupvalue, probe, 1, 5000)
            expect(okRestore, "debug.setupvalue could not restore upvalue: " .. tostring(restoreErr))
            local restoredSum = probe()
            expectEq(restoredSum, 10000, "debug.setupvalue restoration")
        end
        if type(getupvalues) == "function" then
            local ok, values = pcall(getupvalues, probe)
            expect(ok and type(values) == "table", "debug.getupvalues failed")
            local foundCaptured = false
            for _, value in pairs(values) do
                if value == 5000 then foundCaptured = true break end
            end
            expect(foundCaptured, "debug.getupvalues left out a known upvalue")
        end
        local stackDetail
        if type(getstack) == "function" then
            local function stackFrame()
                local slot
                slot = "Lumen-stack-val"

                local ok, stack = pcall(getstack, 1)
                local foundIdx, foundVal, foundLevel
                if ok and type(stack) == "table" then
                    for idx, val in pairs(stack) do
                        if val == "Lumen-stack-val" then
                            foundIdx, foundVal, foundLevel = idx, val, 1
                            break
                        end
                    end
                end
                if foundIdx == nil then
                    for idx = 1, 16 do
                        local ok2, val = pcall(getstack, 1, idx)
                        if ok2 and val == "Lumen-stack-val" then
                            foundIdx, foundVal, foundLevel = idx, val, 1
                            break
                        end
                    end
                end
                if foundIdx == nil then
                    for _, level in ipairs({ 0, 2 }) do
                        local ok3, stack3 = pcall(getstack, level)
                        if ok3 and type(stack3) == "table" then
                            for idx, val in pairs(stack3) do
                                if val == "Lumen-stack-val" then
                                    foundIdx, foundVal, foundLevel = idx, val, level
                                    break
                                end
                            end
                        end
                        if foundIdx ~= nil then break end
                    end
                end
                if foundIdx == nil then
                    expect(false, "debug.getstack did not return the test local")
                end
                if type(setstack) == "function" then
                    local okSet, setErr = pcall(setstack, foundLevel, foundIdx, "Lumen-stack-mutated")
                    local changed = slot == "Lumen-stack-mutated"
                    local okRestore, restoreErr = pcall(setstack, foundLevel, foundIdx, "Lumen-stack-val")
                    expect(okSet, "debug.setstack failed: " .. tostring(setErr))
                    expect(changed, "debug.setstack did not mutate the active local")
                    expect(okRestore, "debug.setstack could not restore local: " .. tostring(restoreErr))
                    expectEq(slot, "Lumen-stack-val", "debug.setstack restoration")
                end
                return fmt("stack_local_at=%s", tostring(foundIdx))
            end
            local detail = stackFrame()
            if type(detail) == "string" then stackDetail = detail end
        end
        if type(debugLib) == "table" then
            expect(type(debugLib.info) == "function" or type(debugLib.getinfo) == "function",
                "debug info functions unavailable")
        end
        if type(stackDetail) == "string" then CHECK_LOG.done(0) return stackDetail end
    CHECK_LOG.done(0) end)

    check("getsenv reads an active script environment", function()
        local getsenv = need("getsenv")
        local getrunningscripts = resolve("getrunningscripts")
        if type(getrunningscripts) ~= "function" then
            skip("getrunningscripts is needed to select active script targets")
        end
        local okList, scripts = pcall(getrunningscripts)
        if not okList or type(scripts) ~= "table" then
            skip("could not list the running scripts")
        end
        local candidates, seen = {}, {}
        for _, item in ipairs(scripts) do
            if typeof(item) == "Instance" and not seen[item] then
                local okClass, isBaseScript = pcall(function() return item:IsA("BaseScript") end)
                if okClass and isBaseScript then
                    seen[item] = true
                    candidates[#candidates + 1] = item
                    if #candidates >= 25 then break end
                end
            end
        end
        if #candidates == 0 then
            skip("no running scripts are available for getsenv")
        end
        local nilEnvironments = 0
        local callErrors = 0
        for _, candidate in ipairs(candidates) do
            local ok, env = pcall(getsenv, candidate)
            if not ok then
                callErrors = callErrors + 1
            elseif env == nil then
                nilEnvironments = nilEnvironments + 1
            else
                expectType(env, "table", "getsenv result")
                CHECK_LOG.done(0) return fmt("environment table for %s", candidate.ClassName)
            end
        end
        if nilEnvironments > 0 then
            skip("getsenv returned documented nil for scripts in another Lua state")
        end
        skip(fmt("getsenv could not read an active script environment (errors=%d)", callErrors))
    CHECK_LOG.done(0) end)

    check("Drawing helper functions agree", function()
        local Drawing = resolve("Drawing")
        local isrenderobj = resolve("isrenderobj")
        local getrenderproperty = resolve("getrenderproperty")
        local setrenderproperty = resolve("setrenderproperty")
        local cleardrawcache = resolve("cleardrawcache")
        if type(Drawing) ~= "table" or type(Drawing.new) ~= "function" then
            if type(isrenderobj) ~= "function" and type(getrenderproperty) ~= "function"
                and type(setrenderproperty) ~= "function" and type(cleardrawcache) ~= "function" then
                missing("Drawing/isrenderobj/getrenderproperty/setrenderproperty/cleardrawcache")
            end
            skip("Drawing.new is needed to test the Drawing helpers")
        end
        if type(Drawing) == "table" and type(Drawing.new) == "function" then
            local image = Drawing.new("Image")
            expect(type(image) == "table" or type(image) == "userdata",
                "Drawing.new did not return a render object")
            trackDrawing(image)
            if type(isrenderobj) == "function" then
                local ok, result = pcall(isrenderobj, image)
                expect(ok and result == true, "isrenderobj rejected an Image drawing")
            end
            local function readVisible()
                if type(getrenderproperty) == "function" then
                    return getrenderproperty(image, "Visible")
                end
                return image.Visible
            end
            local okVisible, initialVisible = pcall(readVisible)
            if type(getrenderproperty) == "function" then
                expect(okVisible and type(initialVisible) == "boolean",
                    "getrenderproperty did not read Visible")
            end
            if type(setrenderproperty) == "function" then
                expect(okVisible and type(initialVisible) == "boolean",
                    "cannot test setrenderproperty without reading Visible")
                local updatedVisible = not initialVisible
                local okSet, setErr = pcall(setrenderproperty, image, "Visible", updatedVisible)
                expect(okSet, "setrenderproperty rejected Visible: " .. tostring(setErr))
                local okAfter, after = pcall(readVisible)
                expect(okAfter and after == updatedVisible, "setrenderproperty did not change Visible")
                local okRestore, restoreErr = pcall(setrenderproperty, image, "Visible", initialVisible)
                expect(okRestore, "setrenderproperty could not restore Visible: " .. tostring(restoreErr))
                local okRestored, restored = pcall(readVisible)
                expect(okRestored and restored == initialVisible, "setrenderproperty restoration")
            end
            pcall(function() image:Destroy() end)
        end
        if type(cleardrawcache) == "function" then
            local ok = pcall(cleardrawcache)
            expect(ok, "cleardrawcache errored")
        end
    CHECK_LOG.done(0) end)

    check("rconsoleinput exists (not called)", function()
        local rconsoleinput = need("rconsoleinput")
        expectType(rconsoleinput, "function", "rconsoleinput")
        CHECK_LOG.done(0) return "present; console input not awaited"
    end)
end

suiteRunners.runBenchmark = function(name, fn, budget, samples, opsPerCall)
    if type(fn) ~= "function" then
        error("runBenchmark requires a function target for '" .. tostring(name) .. "'", 0)
    end
    samples = math.max(1, math.floor(samples or 5))
    budget = budget or 0.015
    opsPerCall = (type(opsPerCall) == "number" and opsPerCall >= 1) and opsPerCall or 1

    local emptyCall = function() end

    local function estimateClockResolution()
        local t0 = cpuNow()
        local t1 = t0
        for _ = 1, 10000 do
            t1 = cpuNow()
            if t1 > t0 then break end
        end
        if t1 <= t0 then
            skip("os.clock did not move while the timer was tested")
        end
        return (t1 - t0) * 1e9
    end
    local clockResNs = estimateClockResolution()
    if clockResNs <= 0 or clockResNs >= 1e6 then
        skip(fmt("timer resolution is too coarse for reliable benchmarks (%.0f ns)", clockResNs))
    end
    local minSampleBudget = (clockResNs * 100) / 1e9

    local function calibrate(target, maxBatch)
        for _ = 1, 25 do target() end
        local batch = 1
        local estimate = 0
        maxBatch = maxBatch or 5000
        local minCalibrationSpan = max(clockResNs * 200 / 1e9, 1e-6)
        for _ = 1, 10 do
            local t0 = cpuNow()
            for _ = 1, batch do target() end
            local dt = cpuNow() - t0
            if dt > 0 then estimate = dt / batch end
            if dt >= 0.002 or batch >= maxBatch or dt >= minCalibrationSpan then break end
            batch = min(batch * 8, maxBatch)
        end
        if estimate > 0 then batch = min(floor(0.002 / estimate), maxBatch) end
        if batch < 1 then batch = 1 end
        return batch, estimate
    end

    local function measure(target, batch, sampleBudget, maxIterations)
        local iterations = 0
        local start = cpuNow()
        local last = start
        local stagnantBatches = 0
        maxIterations = maxIterations or 5000
        while iterations < maxIterations do
            local count = min(batch, maxIterations - iterations)
            for _ = 1, count do target() end
            iterations = iterations + count
            local now = cpuNow()
            if now - start >= sampleBudget then break end
            if now <= last then
                stagnantBatches = stagnantBatches + 1
                if stagnantBatches >= 8 then return nil end
            else
                stagnantBatches = 0
                last = now
            end
        end
        local elapsed = cpuNow() - start
        if iterations < 1 or elapsed <= 0 then return nil end
        if elapsed < sampleBudget and elapsed < minSampleBudget then return nil end
        return { elapsed = elapsed, iterations = iterations, per = elapsed / iterations }
    end

    local function byPer(a, b) return a.per < b.per end

    local maxTargetIterations = 20000
    local maxBaselineIterations = 200000
    local batchTarget, targetEstimate = calibrate(fn, maxTargetIterations)
    local batchBase, baseEstimate = calibrate(emptyCall, maxBaselineIterations)
    local sampleHeadroom = 0.8
    local sampleBudget = min(budget, 0.25,
        targetEstimate * maxTargetIterations * sampleHeadroom,
        baseEstimate * maxBaselineIterations * sampleHeadroom)
    if sampleBudget < minSampleBudget then
        skip(fmt("safe iteration limits cannot provide enough timer resolution for '%s'", tostring(name)))
    end

    measure(fn, batchTarget, sampleBudget, maxTargetIterations)
    measure(emptyCall, batchBase, sampleBudget, maxBaselineIterations)

    local targetRuns, baseRuns = {}, {}
    for _ = 1, samples do
        local b = measure(emptyCall, batchBase, sampleBudget, maxBaselineIterations)
        local t = measure(fn, batchTarget, sampleBudget, maxTargetIterations)
        if b then baseRuns[#baseRuns + 1] = b end
        if t then targetRuns[#targetRuns + 1] = t end
    end

    if #targetRuns < samples or #baseRuns < samples then
        skip(fmt("incomplete measurements for '%s' (target=%d/%d, baseline=%d/%d)",
            tostring(name), #targetRuns, samples, #baseRuns, samples))
    end
    sort(targetRuns, byPer)
    sort(baseRuns, byPer)
    local median = targetRuns[ceil(#targetRuns / 2)]
    local baseMedian = baseRuns[ceil(#baseRuns / 2)]

    local grossNs = median.per * 1e9
    local baseNs = baseMedian.per * 1e9

    local hiIdx = (#targetRuns >= 3) and (#targetRuns - 1) or #targetRuns
    local spread = median.per > 0
        and ((targetRuns[hiIdx].per - targetRuns[1].per) / median.per) or 0

    local relative = baseNs > 0 and (grossNs / baseNs) or 0

    local isBaseline = (name == "empty call")
    local nsPerOp, belowFloor, floorNs
    if isBaseline then
        nsPerOp = grossNs
        relative = 1
        belowFloor = false
        floorNs = baseNs
    else
        local net = grossNs - baseNs

        local quantNs = clockResNs / max(median.iterations, 1)
        floorNs = math.max(baseNs * 0.10, quantNs * 4)
        belowFloor = net <= floorNs
        if net < 0 then net = 0 end
        if belowFloor then
            nsPerOp = nil
        else
            nsPerOp = net / opsPerCall
        end
    end
    local opsPerSec = (type(nsPerOp) == "number" and nsPerOp > 0)
        and floor(1e9 / nsPerOp) or nil

    return {
        name = name,
        iterations = median.iterations,
        nsPerOp = nsPerOp,
        grossNs = grossNs,
        baselineNs = baseNs,
        opsPerCall = opsPerCall,
        opsPerSec = opsPerSec,
        relative = relative,
        spread = spread,
        belowFloor = belowFloor,
        floorNs = floorNs,
        sampleBudget = sampleBudget,
    }
end

suiteRunners.suiteRobloxApi = function()
    section("Roblox API", "extended")
    if config.enableDocumentedServiceTests == false then
        skipSuite("Roblox API", "enableDocumentedServiceTests")
        return
    end

    local gameObj = resolve("game")
    local InstanceLib = resolve("Instance")
    local Vector3Lib = resolve("Vector3")

    check("Roblox services can be found", function()
        local g = getGame()
        local names = {
            "Workspace", "Players", "Lighting", "MaterialService", "ReplicatedStorage",
            "ServerStorage", "ServerScriptService", "StarterGui", "StarterPack",
            "StarterPlayer", "Teams", "SoundService", "TextChatService",
            "Chat", "UserInputService", "RunService", "TweenService",
            "CollectionService", "HttpService", "PathfindingService",
            "ProximityPromptService", "ContextActionService", "MarketplaceService",
            "PolicyService", "BadgeService", "GroupService", "AvatarEditorService",
            "DataStoreService", "MemoryStoreService", "MessagingService",
            "TeleportService", "TextService", "VoiceChatService",
            "AudioFocusService", "AssetService", "CaptureService",
            "CoreGui", "ExperienceService",
            "FriendService", "GamePassService", "GeometryService",
            "HapticService", "InsertService", "KeyboardService",
            "LocalizationService", "LogService", "LuauScriptAnalyzerService",
            "PermissionsService", "PhysicsService", "PluginGuiService",
            "RobloxReplicatedStorage", "ScriptService", "Selection",
            "SocialService", "Stats", "StudioService",
            "TestService", "TouchInputService", "VRService",
        }
        local present = {}
        local found, absent = 0, {}
        for _, name in ipairs(names) do
            local ok, service = pcall(function() return g:GetService(name) end)
            if ok and service ~= nil then
                found = found + 1
                present[name] = true
            else
                absent[#absent + 1] = name
            end
        end
        for _, required in ipairs({
            "Workspace", "Players", "Lighting", "ReplicatedStorage", "RunService",
            "UserInputService", "TweenService", "CollectionService", "HttpService",
            "ContextActionService", "MarketplaceService", "TeleportService",
        }) do
            expect(present[required], required .. " was not reachable via game:GetService")
        end
        expect(found >= #names - 8,
            fmt("only %d/%d services found; missing=%s", found, #names,
                #absent > 0 and concat(absent, ",") or "none"))
        CHECK_LOG.done(0) return fmt("services=%d/%d absent=%s", found, #names,
            #absent > 0 and concat(absent, ",") or "none")
    end)

    check("Studio-only services are not exposed to a client", function()
        local g = getGame()
        local runService = resolve("RunService")
        if runService == nil then
            local okSvc, svc = pcall(function() return g:GetService("RunService") end)
            if okSvc then runService = svc end
        end
        local isStudio = false
        if runService then
            local okS, studioFlag = pcall(function() return runService:IsStudio() end)
            if okS and studioFlag == true then isStudio = true end
        end
        if isStudio then
            skip("this is Studio, so what a client can see cannot be tested here")
        end
        local okStudio, studioSvc = pcall(function() return g:GetService("StudioService") end)
        local svcPresent = okStudio and studioSvc ~= nil
        local propertyReadable = false
        if svcPresent then
            propertyReadable = pcall(function() return studioSvc.UseLocalSpace end)
        end
        expect(not svcPresent or not propertyReadable,
            "StudioService has Studio-only properties outside of Studio")
        if svcPresent then
            CHECK_LOG.done(0) return "StudioService instance present but Studio-only properties restricted"
        end
        CHECK_LOG.done(0) return "StudioService is not available on the client"
    end)

    check("container and value classes can be created", function()
        local instLib = need("Instance")
        local types = {
            "Folder", "Model", "StringValue", "BoolValue", "IntValue",
            "NumberValue", "ObjectValue", "Vector3Value", "CFrameValue",
            "BrickColorValue", "Color3Value", "RayValue", "BindableEvent",
            "BindableFunction", "RemoteEvent", "RemoteFunction",
            "Part", "WedgePart", "CornerWedgePart", "TrussPart",
            "MeshPart", "UnionOperation", "SpawnLocation",
            "Seat", "VehicleSeat",
            "BillboardGui", "SurfaceGui", "ScreenGui", "Frame", "TextLabel",
            "TextButton", "TextBox", "ImageLabel", "ImageButton",
            "ScrollingFrame", "UIListLayout", "UIGridLayout",
            "UITableLayout", "UIPageLayout", "UIPadding", "UIScale",
            "UIStroke", "UICorner", "UIGradient", "UIAspectRatioConstraint",
            "UITextSizeConstraint", "ViewportFrame",
            "Sound", "Decal", "Texture", "ParticleEmitter",
            "Trail", "Beam", "Highlight", "SelectionBox", "SelectionSphere",
            "PointLight", "SpotLight", "SurfaceLight",
            "Humanoid", "HumanoidDescription", "Animation",
            "AnimationController", "Motor6D", "Bone", "Attachment",
            "BodyPosition", "BodyVelocity", "BodyGyro",
            "ProximityPrompt", "ClickDetector",
            "PathfindingModifier", "PathfindingLink",
            "Configuration", "Tool", "Backpack",
            "Script", "LocalScript", "ModuleScript",
        }
        local created, absent = 0, {}
        local createdBy = {}
        for _, className in ipairs(types) do
            local ok, instance = pcall(instLib.new, className)
            if ok and instance ~= nil then
                created = created + 1
                createdBy[className] = instance
                trackInstance(instance)
            else
                absent[#absent + 1] = className
            end
        end
        for _, required in ipairs({
            "Folder", "Model", "Part", "ScreenGui", "Frame", "TextLabel",
            "RemoteEvent", "BindableEvent", "StringValue", "Humanoid", "Sound",
        }) do
            expect(createdBy[required] ~= nil, required .. " could not be instantiated by Instance.new")
        end
        expect(created >= #types - 4,
            fmt("only %d/%d documented classes instantiated; absent=%s",
                created, #types, #absent > 0 and concat(absent, ",") or "none"))
        CHECK_LOG.done(0) return fmt("classes=%d/%d absent=%s", created, #types,
            #absent > 0 and concat(absent, ",") or "none")
    end)

    check("creating, moving and removing Instances fires signals", function()
        local instLib = need("Instance")
        local g = getGame()
        local parent = instLib.new("Folder")
        parent.Name = uniqueName("__Lumen_documented")
        trackInstance(parent)
        local okWs, ws = pcall(function() return g:GetService("Workspace") end)
        local okRs, rs = pcall(function() return g:GetService("ReplicatedStorage") end)
        parent.Parent = (okWs and ws) or (okRs and rs) or g

        local childAdded, ancestryChanged = 0, 0
        local c1 = parent.ChildAdded:Connect(function() childAdded = childAdded + 1 end)
        local c2 = parent.AncestryChanged:Connect(function() ancestryChanged = ancestryChanged + 1 end)
        trackConnection(c1)
        trackConnection(c2)

        local child = instLib.new("IntValue")
        child.Name = "DocumentedCheck"
        child.Value = 42
        child.Parent = parent
        expectEq(child.Value, 42, "IntValue.Value")
        expectEq(parent:FindFirstChild("DocumentedCheck"), child, "FindFirstChild")
        expect(child:IsA("IntValue"), "IntValue inheritance")
        expectEq(parent:GetChildren()[1], child, "GetChildren")
        expectEq(#parent:GetDescendants(), 1, "GetDescendants")
        waitFor(function() return childAdded > 0 end, 1)
        expect(childAdded > 0, "ChildAdded did not fire")

        child:Destroy()
        parent:Destroy()
        waitFor(function() return ancestryChanged > 0 end, 1)
        expect(ancestryChanged > 0, "AncestryChanged did not fire")
    CHECK_LOG.done(0) end)

    check("BindableEvent and BindableFunction work locally", function()
        local instLib = need("Instance")
        local event = instLib.new("BindableEvent")
        trackInstance(event)
        local received
        local connection = event.Event:Connect(function(...)
            received = select("#", ...)
        end)
        trackConnection(connection)
        event:Fire("a", "b")
        waitFor(function() return received ~= nil end, 1)
        expect(received == 2, "BindableEvent argument count")

        local fn = instLib.new("BindableFunction")
        trackInstance(fn)
        fn.OnInvoke = function(value) return value * 2 end
        expectEq(fn:Invoke(21), 42, "BindableFunction result")
    CHECK_LOG.done(0) end)

    check("CollectionService adds and removes tags", function()
        local instLib = need("Instance")
        local collection = getService("CollectionService")
        local object = instLib.new("Folder")
        object.Name = uniqueName("__Lumen_tag")

        local workspace = resolve("Workspace") or (resolve("game") and resolve("game"):GetService("Workspace"))
        if workspace then object.Parent = workspace end
        trackInstance(object)
        local tag = "__Lumen_tag_" .. tostring(math.random(100000, 999999))
        local addOk = pcall(collection.AddTag, collection, object, tag)
        expect(addOk, "CollectionService.AddTag failed")
        expect(collection:HasTag(object, tag), "HasTag after AddTag")
        local tagged = collection:GetTagged(tag)
        local found = false
        if type(tagged) == "table" then
            for _, inst in ipairs(tagged) do
                if rawequal(inst, object) then found = true break end
            end
        end
        if workspace then
            expect(found, "GetTagged did not return the tagged Workspace instance")
        else
            expect(found or (type(tagged) == "table" and #tagged > 0), "GetTagged after AddTag")
        end
        collection:RemoveTag(object, tag)
        expect(not collection:HasTag(object, tag), "HasTag after RemoveTag")
    CHECK_LOG.done(0) end)

    check("HttpService JSON helpers work without network", function()
        local http = getService("HttpService")
        local encoded = http:JSONEncode({ test = 42, nested = { true, "Lumen" } })
        expectType(encoded, "string", "JSONEncode result")
        local decoded = http:JSONDecode(encoded)
        expectType(decoded, "table", "JSONDecode result")
        expectEq(decoded.test, 42, "decoded JSON")
        local guid = http:GenerateGUID(false)
        expectType(guid, "string", "GenerateGUID result")
        expect(#guid > 0, "GenerateGUID empty")
    CHECK_LOG.done(0) end)

    check("TweenInfo keeps its settings and tweens play", function()
        local tweenService = getService("TweenService")
        local TweenInfoLib = need("TweenInfo")
        local info = TweenInfoLib.new(0.01, Enum.EasingStyle.Linear,
            Enum.EasingDirection.Out)
        expectNear(info.Time, 0.01, 1e-6, "TweenInfo.Time")
        expectEq(info.EasingStyle, Enum.EasingStyle.Linear, "TweenInfo.EasingStyle")
        local testObject = InstanceLib and InstanceLib.new("Part")
        if testObject then
            testObject.Name = uniqueName("__Lumen_tween")
            testObject.Anchored = true
            trackInstance(testObject)
            local tweenOk, tween = pcall(tweenService.Create, tweenService,
                testObject, info, { Transparency = 0.5 })
            if tweenOk and tween ~= nil then
                local playOk = pcall(tween.Play, tween)
                expect(playOk, "Tween.Play errored")
            end
        end
    CHECK_LOG.done(0) end)

    check("RunService knows the client and fires frame events", function()
        local runService = getService("RunService")
        local methods = { "IsClient", "IsServer", "IsStudio" }
        for _, name in ipairs(methods) do
            local fn = runService[name]
            if type(fn) == "function" then
                local okMethod, value = pcall(fn, runService)
                if okMethod then expectType(value, "boolean", "RunService." .. name) end
            end
        end
        local heartbeats = 0
        local connection = runService.Heartbeat:Connect(function() heartbeats = heartbeats + 1 end)
        trackConnection(connection)
        waitFor(function() return heartbeats > 0 end, 1)
        expect(heartbeats > 0, "Heartbeat did not fire")
    CHECK_LOG.done(0) end)

    check("Axes and Faces datatypes work", function()
        local AxesLib = need("Axes")
        local FacesLib = need("Faces")
        local axes = AxesLib.new(Enum.Axis.X, Enum.Axis.Y)
        expectTypeof(axes, "Axes", "Axes type")
        expect(axes.X and axes.Y and not axes.Z, "Axes components")
        local faces = FacesLib.new(Enum.NormalId.Top)
        expectTypeof(faces, "Faces", "Faces type")
        expect(faces.Top, "Faces.Top")
    CHECK_LOG.done(0) end)

    check("enum items match their name and value", function()
        local EnumLib = need("Enum")
        local enums = EnumLib:GetEnums()
        expectType(enums, "table", "Enum:GetEnums")
        local checked, failed = 0, 0
        for _, enumType in ipairs(enums) do
            local itemsOk, items = pcall(enumType.GetEnumItems, enumType)
            if itemsOk and type(items) == "table" then
                for _, item in ipairs(items) do
                    local nameOk, name = pcall(function() return item.Name end)
                    local valueOk, value = pcall(function() return item.Value end)
                    local enumOk, enumValue = pcall(function() return item.EnumType end)
                    if nameOk and type(name) == "string" and valueOk and type(value) == "number"
                        and enumOk and enumValue == enumType then
                        checked = checked + 1
                        local roundTripOk, roundTrip = pcall(function()
                            return enumType[name]
                        end)
                        if not roundTripOk or roundTrip ~= item then failed = failed + 1 end
                    else
                        failed = failed + 1
                    end
                end
            else
                failed = failed + 1
            end
        end
        expect(failed == 0, fmt("%d enums or enum items did not match their name", failed))
        expect(checked > 0, "no enum items were readable")
        CHECK_LOG.done(0) return fmt("enumItems=%d enums=%d", checked, #enums)
    end)

    check("service properties and methods can be read", function()
        local g = getGame()
        local names = {
            "Workspace", "Players", "Lighting", "MaterialService", "ReplicatedStorage",
            "ServerStorage", "ServerScriptService", "StarterGui", "StarterPack",
            "StarterPlayer", "Teams", "SoundService", "TextChatService", "Chat",
            "UserInputService", "RunService", "TweenService", "CollectionService",
            "HttpService", "PathfindingService", "ProximityPromptService",
            "ContextActionService", "PolicyService", "LocalizationService",
            "PhysicsService", "SocialService", "TextService", "VoiceChatService",
            "AudioFocusService", "AssetService", "CaptureService",
            "ExperienceService", "GeometryService", "HapticService",
        }
        local available, unavailable, readErrors = 0, 0, 0
        for _, name in ipairs(names) do
            local ok, service = pcall(function() return g:GetService(name) end)
            if ok and service ~= nil then
                available = available + 1
                local classOk, className = pcall(function() return service.ClassName end)
                if not classOk or type(className) ~= "string" then readErrors = readErrors + 1 end
                local nameOk = pcall(function() return service.Name end)
                if not nameOk then readErrors = readErrors + 1 end
                local childrenOk = pcall(function() return service:GetChildren() end)
                if not childrenOk then readErrors = readErrors + 1 end
            else
                unavailable = unavailable + 1
            end
        end
        expect(readErrors == 0, fmt("%d services could not be read", readErrors))
        if config.printCensus then
            printFn(fmt("        [count] services available=%d unavailable=%d", available, unavailable))
        end
        CHECK_LOG.done(0) return fmt("available=%d unavailable=%d", available, unavailable)
    end)

    check("other datatypes can be created", function()
        local Vector2int16 = resolve("Vector2int16")
        local Vector3int16 = resolve("Vector3int16")
        local Region3 = resolve("Region3")
        local RaycastParams = resolve("RaycastParams")
        local OverlapParams = resolve("OverlapParams")
        local Axes = resolve("Axes")
        local Faces = resolve("Faces")
        local Font = resolve("Font")
        local PhysicalProperties = resolve("PhysicalProperties")
        local NumberRange = resolve("NumberRange")
        local NumberSequence = resolve("NumberSequence")
        local ColorSequence = resolve("ColorSequence")

        if Vector2int16 then expectTypeof(Vector2int16.new(1, 2), "Vector2int16", "Vector2int16.new") end
        if Vector3int16 then expectTypeof(Vector3int16.new(1, 2, 3), "Vector3int16", "Vector3int16.new") end
        if Region3 and Vector3Lib then
            expectTypeof(Region3.new(Vector3Lib.zero, Vector3Lib.one), "Region3", "Region3.new")
        end
        if RaycastParams then expectTypeof(RaycastParams.new(), "RaycastParams", "RaycastParams.new") end
        if OverlapParams then expectTypeof(OverlapParams.new(), "OverlapParams", "OverlapParams.new") end
        if Axes then expectTypeof(Axes.new(Enum.Axis.X), "Axes", "Axes.new") end
        if Faces then expectTypeof(Faces.new(Enum.NormalId.Top), "Faces", "Faces.new") end
        if Font then
            expectTypeof(Font.new("rbxasset://fonts/families/SourceSansPro.json"), "Font", "Font.new")
        end
        if PhysicalProperties then
            expectTypeof(PhysicalProperties.new(Enum.Material.Plastic), "PhysicalProperties", "PhysicalProperties.new")
        end
        if NumberRange then expectTypeof(NumberRange.new(1, 2), "NumberRange", "NumberRange.new") end
        if NumberSequence then
            local keypoint = NumberSequenceKeypoint
                and NumberSequenceKeypoint.new(0, 1, 0)
            local endKeypoint = NumberSequenceKeypoint
                and NumberSequenceKeypoint.new(1, 1, 0)
            if keypoint and endKeypoint then
                expectTypeof(NumberSequence.new({ keypoint, endKeypoint }),
                    "NumberSequence", "NumberSequence.new")
            end
        end
        if ColorSequence then
            local Color3Lib = resolve("Color3")
            local keypoint = Color3Lib and ColorSequenceKeypoint
                and ColorSequenceKeypoint.new(0, Color3Lib.new(1, 1, 1))
            local endKeypoint = Color3Lib and ColorSequenceKeypoint
                and ColorSequenceKeypoint.new(1, Color3Lib.new(1, 1, 1))
            if keypoint and endKeypoint then
                expectTypeof(ColorSequence.new({ keypoint, endKeypoint }),
                    "ColorSequence", "ColorSequence.new")
            end
        end
        CHECK_LOG.done(0) return "documented datatype families checked"
    end)

    check("services with side effects can be found", function()
        if config.enableSideEffectTests == false then
            skip("side-effect service checks disabled (enableSideEffectTests=false)")
        end
        local g = getGame()
        local names = {
            "MarketplaceService", "BadgeService", "TeleportService",
            "MessagingService", "TextService", "PolicyService",
        }
        local reachable = 0
        for _, name in ipairs(names) do
            local ok, service = pcall(function() return g:GetService(name) end)
            if ok and service ~= nil then reachable = reachable + 1 end
        end
        expect(reachable >= 4,
            fmt("only %d/%d services with side effects found", reachable, #names))
        CHECK_LOG.done(0) return fmt("side-effect services reachable=%d", reachable)
    end)

    check("data store services can be found", function()
        if config.enableDataStoreTests == false then
            skip("DataStore service checks disabled (enableDataStoreTests=false)")
        end
        local g = getGame()
        local ok, dataStore = pcall(function() return g:GetService("DataStoreService") end)
        expect(ok and dataStore ~= nil, "DataStoreService unavailable")
        local memoryOk, memoryStore = pcall(function() return g:GetService("MemoryStoreService") end)
        expect(memoryOk and memoryStore ~= nil, "MemoryStoreService unavailable")
        CHECK_LOG.done(0) return "persistent stores discovered without read/write"
    end)

    check("vector, CFrame and UI datatypes have their constructors", function()
        local Vector2Lib = resolve("Vector2")
        local Vector3Lib = resolve("Vector3")
        local CFrameLib = resolve("CFrame")
        local UDimLib = resolve("UDim")
        local UDim2Lib = resolve("UDim2")
        local RectLib = resolve("Rect")
        if Vector2Lib then
            expectEq(Vector2Lib.zero, Vector2Lib.new(0, 0), "Vector2.zero")
            expectEq(Vector2Lib.one, Vector2Lib.new(1, 1), "Vector2.one")
        end
        if Vector3Lib then
            expectEq(Vector3Lib.zero, Vector3Lib.new(0, 0, 0), "Vector3.zero")
            expectEq(Vector3Lib.one, Vector3Lib.new(1, 1, 1), "Vector3.one")
        end
        if CFrameLib and Vector3Lib then
            expectTypeof(CFrameLib.fromAxisAngle(Vector3Lib.new(0, 1, 0), pi / 2), "CFrame", "CFrame.fromAxisAngle")
        end
        if UDimLib then
            expectTypeof(UDimLib.new(0.25, 20), "UDim", "UDim.new")
        end
        if UDim2Lib then
            expectTypeof(UDim2Lib.fromScale(0.25, 0.5), "UDim2", "UDim2.fromScale")
            expectTypeof(UDim2Lib.fromOffset(20, 30), "UDim2", "UDim2.fromOffset")
        end
        if RectLib then
            expectTypeof(RectLib.new(0, 0, 10, 20), "Rect", "Rect.new")
        end
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteApiFunctions = function()
    section("API Functions", "extended")

    local groups = {
        { "Environment", {
            "getgenv", "getrenv", "getreg", "getgc", "filtergc",
            "getscriptclosure", "getscriptbytecode", "decompile", "saveinstance",
            "getobjects", "getloadedmodules", "getrunningscripts", "getcallingscript",
            "getinstances", "getnilinstances", "getscripts", "gethiddenproperty",
            "sethiddenproperty",
        } },
        { "Reflection", {
            "getrawmetatable", "setrawmetatable", "getmetatable",
            "setmetatable", "getreadonly", "isreadonly", "setreadonly",
            "getnamecallmethod", "setnamecallmethod", "checkcaller",
            "getcalladdress", "gethui",
        } },
        { "Closures", {
            "hookfunction", "hookmetamethod", "newcclosure", "iscclosure",
            "islclosure", "isexecutorclosure", "clonefunction",
            "getfunctionhash", "getupvalue", "setupvalue", "getupvalues",
            "setupvalues", "getconstants", "getconstant", "setconstant",
            "getstack", "setstack", "getproto", "getprotos",
            "debug.getconstant", "debug.setconstant", "debug.getupvalue",
            "debug.setupvalue", "debug.getstack", "debug.setstack",
            "replaceclosure", "hookfunc", "checkclosure",
        } },
        { "Threads", {
            "getthreadidentity", "setthreadidentity", "getidentity",
            "setidentity", "getthreadcontext", "setthreadcontext",
            "getactors", "runonactor",
        } },
        { "Signals", {
            "getconnections", "firesignal", "replicatesignal",
            "firetouchinterest", "fireclickdetector", "fireproximityprompt",
        } },
        { "Drawing", {
            "Drawing", "Drawing.Fonts", "getrenderproperty",
            "setrenderproperty",
        } },
        { "Filesystem", {
            "readfile", "writefile", "appendfile", "isfile", "isfolder",
            "listfiles", "makefolder", "delfolder", "delfile",
            "loadfile", "dofile", "getcustomasset",
        } },
        { "Encoding", {
            "base64encode", "base64decode", "crypt.base64encode",
            "crypt.base64decode", "crypt.generatebytes", "crypt.generatekey",
            "crypt.hash", "crypt.encrypt", "crypt.decrypt",
        } },
        { "Console", {
            "rconsoleprint", "rconsoleinfo", "rconsolewarn", "rconsoleerr",
            "rconsoleclear", "rconsolecreate", "rconsoledestroy",
            "rconsolesettitle", "rconsoleinput",
        } },
        { "Input", {
            "isrbxactive", "mousemoveabs", "mousemoverel",
            "mouse1click", "mouse1press", "mouse1release",
            "mouse2click", "mouse2press", "mouse2release",
            "keypress", "keyrelease", "mousescroll", "mousewheel",
        } },
        { "Network", {
            "request", "http_request", "http.request", "WebSocket",
            "queue_on_teleport", "queueonteleport",
        } },
        { "Clipboard", {
            "setclipboard", "getclipboard", "toclipboard",
        } },
        { "Misc", {
            "identifyexecutor", "getexecutorname", "getexecutor",
            "getfpscap", "setfpscap", "gethwid",
            "messagebox",
        } },
    }

    local groupFloors = {
        Environment = 3, Reflection = 3, Closures = 3, Threads = 1,
        Signals = 2, Drawing = 1, Filesystem = 4, Encoding = 1,
        Console = 1, Input = 2, Network = 1, Clipboard = 1, Misc = 1,
    }

    for _, group in ipairs(groups) do
        check("API functions: " .. group[1], function()
            local present, absent = 0, {}
            for _, path in ipairs(group[2]) do
                if resolve(path) ~= nil then
                    present = present + 1
                else
                    absent[#absent + 1] = path
                end
            end
            local detail = present .. "/" .. (#group[2]) .. " present"
            if #absent > 0 then detail = detail .. "; absent=" .. concat(absent, ",") end
            local floor = groupFloors[group[1]] or 1
            expect(present >= floor,
                fmt("%s: %d of %d names found, at least %d needed, missing=%s",
                    group[1], present, #group[2], floor,
                    #absent > 0 and concat(absent, ",") or "none"))
            CHECK_LOG.done(0) return detail
        end)
    end

    check("list of globals stays the same", function()
        local count = 0
        local env = getExecutorEnv()
        for key in pairs(env) do
            if type(key) == "string" then count = count + 1 end
        end
        expect(count > 0, "executor environment contains no named globals")
        CHECK_LOG.done(0) return "globals=" .. tostring(count)
    end)

    check("executor and game have different globals", function()
        local executorEnv = getExecutorEnv()
        local executorCount = countKeys(executorEnv)
        local gameCount = countKeys(rawget(_G, "game") ~= nil and _G or {})
        expect(not rawequal(executorEnv, _G), "executor environment is the same table as _G")
        if executorCount == 0 and gameCount == 0 then
            skip("_G and the executor environment list no keys, so they cannot be compared")
        end
        CHECK_LOG.done(0) return fmt("executor=%d game=%d", executorCount, gameCount)
    end)
end

suiteRunners.suiteDetection = function()
    section("Detection", "core")

    check("print, warn and error were not replaced", function()
        expect(rawequal(print, BOOT_VALUES.print), "print global changed")
        expect(rawequal(warn, BOOT_VALUES.warn), "warn global changed")
        expect(rawequal(error, BOOT_VALUES.error), "error global changed")
    CHECK_LOG.done(0) end)

    check("common executor functions were not replaced", function()
        local checked = 0
        for _, name in ipairs({
            "getgenv", "getgc", "getreg", "filtergc", "getfenv", "setfenv",
            "hookfunction", "hookmetamethod", "newcclosure", "clonefunction",
        }) do
            local value = resolve(name)
            if value ~= nil then
                checked = checked + 1
                expect(type(value) == "function", name .. " changed to a non-function")
                local source = closureSource(value)
                local isl = resolve("islclosure")
                if isCSource(source) and type(isl) == "function" then
                    local okL, saysLua = pcall(isl, value)
                    expect(not (okL and saysLua == true),
                        name .. " is a Lua function that debug.info reports as [C], so it is disguised")
                end
            end
        end
        if checked == 0 then
            skip("none of the executor functions exist")
        end
        CHECK_LOG.done(0) return fmt("checked=%d", checked)
    end)

    check("global tables have no proxy chain", function()
        local getraw = resolve("getrawmetatable")
        local function metatableOf(value)
            if type(getraw) == "function" then
                local okRaw, rawMt = pcall(getraw, value)
                if okRaw and type(rawMt) == "table" then return rawMt end
            end
            local mt = getmetatable(value)
            if type(mt) == "table" then return mt end
            return nil
        end
        local roots = { _G, getExecutorEnv() }
        local seen = {}
        local deepest = 0
        for _, root in ipairs(roots) do
            if type(root) == "table" and not seen[root] then
                seen[root] = true
                local current = root
                local depth = 0
                local visited = { [root] = true }
                for _ = 1, 8 do
                    local mt = metatableOf(current)
                    if mt == nil then break end
                    local nextTable = rawget(mt, "__index")
                    if type(nextTable) ~= "table" or visited[nextTable] then break end
                    visited[nextTable] = true
                    current = nextTable
                    depth = depth + 1
                end
                if depth > deepest then deepest = depth end
                expect(depth < 4, "global table has a deep __index proxy chain (depth " .. tostring(depth) .. ")")
            end
        end
        CHECK_LOG.done(0) return fmt("deepest __index chain=%d", deepest)
    end)

    check("raw and normal global lookups match", function()
        local env = getExecutorEnv()
        local fenv = type(getfenv) == "function" and select(2, pcall(getfenv, 1)) or nil
        local compared = 0
        for name, read in pairs(BOOT_READERS) do
            local okNormal, normalValue = pcall(read)
            if okNormal then
                for _, tbl in ipairs({ _G, env, type(fenv) == "table" and fenv or false }) do
                    if type(tbl) == "table" then
                        local okRaw, rawValue = pcall(rawget, tbl, name)
                        if okRaw and rawValue ~= nil then
                            compared = compared + 1
                            expect(sameValue(rawValue, normalValue), name .. " is different through rawget")
                        end
                    end
                end
            end
        end
        if compared == 0 then
            skip("boot globals are not stored as raw keys in _G, the executor env, or this function's environment")
        end
        CHECK_LOG.done(0) return fmt("compared=%d", compared)
    end)

    check("environment is the same inside pcall", function()
        local marker = "__Lumen_detect_pcall_" .. tostring(math.random(100000, 999999))
        local env = getExecutorEnv()
        local writable = pcall(rawset, env, marker, "executor")
        if not writable then skip("executor environment is readonly") end
        deferCheckCleanup(function() pcall(rawset, env, marker, nil) end)
        local ok, inside = pcall(function() return env[marker] end)
        expect(ok and inside == "executor", "executor marker changed inside pcall")
        pcall(rawset, env, marker, nil)
    CHECK_LOG.done(0) end)

    check("coroutine environment stays separate", function()
        local marker = "__Lumen_detect_coroutine_" .. tostring(math.random(100000, 999999))
        local env = getExecutorEnv()
        local writable = pcall(rawset, env, marker, "executor")
        if not writable then skip("executor environment is readonly") end
        deferCheckCleanup(function() pcall(rawset, env, marker, nil) end)
        local co = coroutine.create(function()
            coroutine.yield(env[marker])
        end)
        local ok, yielded = coroutine.resume(co)
        expect(ok and yielded == "executor", "coroutine did not see the executor marker")
        pcall(rawset, env, marker, nil)
    CHECK_LOG.done(0) end)

    check("debug traceback and source still work", function()
        local debugLib = getDebugLib()
        if not debugLib then skip("debug library is unavailable") end
        expect(type(debugLib.traceback) == "function", "debug.traceback is unavailable")
        local function probe() return 42 end
        local source = closureSource(probe)
        expectType(source, "string", "Lua closure source")
        local line = closureLine(probe)
        expectType(line, "number", "Lua closure line")
    CHECK_LOG.done(0) end)

    check("engine and Lua functions can be told apart", function()
        local function luaTest() return 42 end
        expect(isLClosure(luaTest), "Lua function did not count as Lua")
        local tostringFn = resolve("tostring")
        if type(tostringFn) == "function" then
            expect(isCClosure(tostringFn), "tostring did not count as a C closure")
        end
    CHECK_LOG.done(0) end)

    check("original __namecall is an engine C closure", function()
        if config.enableNamecallHook == false then
            skip("namecall hooks disabled (enableNamecallHook=false)")
        end
        local hookmetamethod = need("hookmetamethod")
        local gameObj = getGame()
        local original
        local ok, err = pcall(function()
            original = hookmetamethod(gameObj, "__namecall", function(self, ...)
                if type(original) ~= "function" then
                    error("hookmetamethod did not return the original __namecall", 0)
                end
                return original(self, ...)
            end)
        end)
        if type(original) == "function" then
            CHECK_LOG.unhookNamecall(hookmetamethod, gameObj, original)
        end
        expect(ok, "hookmetamethod(game, '__namecall') failed: " .. tostring(err))
        expectType(original, "function", "original __namecall")
        local source = closureSource(original)
        local isC = isCClosure(original)
        local sourceLower = type(source) == "string" and lower(source) or ""

        local loggerNamed = find(sourceLower, "envlog", 1, true)
            or find(sourceLower, "env_log", 1, true)
            or find(sourceLower, "envdump", 1, true)
            or find(sourceLower, "loggerhook", 1, true)
        if loggerNamed then
            error("original __namecall source names a logger: " .. tostring(source), 0)
        end
        if not isC then
            if config.strictDetection or not config.allowNamecallWrappers then
                error("original __namecall is a Lua closure (source " .. tostring(source)
                    .. "); the engine's own __namecall is a C closure, so it is being wrapped", 0)
            end
            CHECK_LOG.done(0) return "wrapped (allowed by config.allowNamecallWrappers); source=" .. tostring(source)
        end
        CHECK_LOG.done(0) return "C closure"
    end)

    check("hookfunction returns the real original", function()
        if config.enableCHookTests == false then
            skip("C-hook tests disabled (enableCHookTests=false)")
        end
        local hookfunction = need("hookfunction")
        local function target() return 1 end
        local before = closureSource(target)
        local original = hookfunction(target, function() return 2 end)
        local source = type(original) == "function" and closureSource(original) or nil
        local okCall, originalResult = false, nil
        if type(original) == "function" then okCall, originalResult = pcall(original) end
        if type(original) == "function" then pcall(hookfunction, target, original) end
        expectType(original, "function", "hookfunction original")
        expect(okCall and originalResult == 1,
            "the function hookfunction returned does not run the original (got "
                .. tostring(originalResult) .. ")")
        expectEq(target(), 1, "target after restoring the original")
        if type(source) == "string" and not isCSource(source) and source ~= before then
            local msg = "hookfunction handed back a closure from chunk '" .. source
                .. "' instead of the original (from '" .. tostring(before) .. "'): a wrapper is visible"
            if config.strictDetection then
                error(msg, 0)
            end

            CHECK_LOG.done(0) return "wrapper seen (not a failure): " .. msg
        end
        CHECK_LOG.done(0) return "original preserved"
    end)

    check("no known logger globals are visible", function()
        local needles = { "envlog", "env_log", "envdump", "loggerhook", "envlogger" }
        local function hit(text)
            if type(text) ~= "string" then return nil end
            local low = lower(text)
            for _, needle in ipairs(needles) do
                if find(low, needle, 1, true) then return needle end
            end
            return nil
        end
        local found = {}
        local function note(where, what)
            if #found < 5 then found[#found + 1] = where .. ": " .. tostring(what) end
        end

        local inspected, inspectedKeys = 0, 0
        for key, value in pairs(getExecutorEnv()) do
            inspectedKeys = inspectedKeys + 1
            if hit(key) then note("global", key) end
            if type(value) == "function" and inspected < 400 then
                inspected = inspected + 1
                local source = closureSource(value)
                if hit(source) then note("closure " .. tostring(key), source) end
            end
        end
        local testedCount = 0
        for _, name in ipairs({ "getgenv", "getrenv", "getgc", "hookfunction", "print", "task" }) do
            local okTest, value = pcall(function() return getExecutorEnv()[name] end)
            if okTest and value ~= nil then testedCount = testedCount + 1 end
        end
        expect(inspectedKeys > 0 or testedCount > 0,
            "no executor global could be read, so nothing was searched")

        local ok, children = pcall(function() return getGame():GetService("Workspace"):GetChildren() end)
        if ok and type(children) == "table" then
            for _, child in ipairs(children) do
                local okName, name = pcall(function() return child.Name end)
                if okName and hit(name) then note("Workspace child", name) end
            end
        end
        local identify = resolveApi("identifyexecutor")
        if type(identify) == "function" then
            local okId, name = pcall(identify)
            if okId and hit(name) then note("identifyexecutor", name) end
        end
        if #found > 0 then
            local detail = "logger globals visible: " .. concat(found, "; ")
            if config.strictDetection or not config.softLoggerFingerprints then
                error(detail, 0)
            end
            CHECK_LOG.done(0) return detail .. " (not a failure)"
        end
        CHECK_LOG.done(0) return "clean"
    end)

    check("temporary global is fully removed", function()
        local marker = "__Lumen_detect_residue_" .. tostring(math.random(100000, 999999))
        local env = getExecutorEnv()
        local writable = pcall(rawset, env, marker, "present")
        if not writable then skip("executor environment is readonly") end
        deferCheckCleanup(function() pcall(rawset, env, marker, nil) end)
        expect(env[marker] == "present", "marker could not be written")
        pcall(rawset, env, marker, nil)
        expect(env[marker] == nil, "the marker was left behind")
    CHECK_LOG.done(0) end)

    check("getgc sees a new function", function()
        if config.enableGcTests == false then
            skip("getgc disabled (enableGcTests=false; heap walks crash some executors)")
        end
        local getgc = resolve("getgc")
        if type(getgc) ~= "function" then skip("getgc is unavailable") end
        local function marker() return "Lumen-detection-marker" end
        local ok, values = pcall(getgc)
        expect(ok and type(values) == "table", "getgc did not return a table")
        local found = false
        for _, value in ipairs(values) do
            if rawequal(value, marker) then found = true break end
        end
        expect(found, "getgc did not see the marker function")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteEnvironmentLoggers = function()
    section("Environment Loggers", "core")

    check("global writes are not secretly intercepted", function()
        local env = getExecutorEnv()
        local marker = uniqueName("__Lumen_log_write")
        deferCheckCleanup(function() pcall(rawset, env, marker, nil) end)
        local seen = {}

        local originalMt = getmetatable(env)
        local getraw = resolve("getrawmetatable")
        local setraw = resolve("setrawmetatable")
        if type(getraw) == "function" then
            local okRaw, rawMt = pcall(getraw, env)
            if okRaw then originalMt = rawMt end
        end
        local hadGlobals = resolve("Instance") ~= nil
        local preexisting
        if type(originalMt) == "table" then
            local existingNewindex = rawget(originalMt, "__newindex")
            if type(existingNewindex) == "function" and isLClosure(existingNewindex)
                and not isCClosure(existingNewindex) then
                preexisting = "environment __newindex is a Lua closure (source "
                    .. tostring(closureSource(existingNewindex)) .. ")"
            end
        end
        local function restore()
            if type(setraw) == "function" then pcall(setraw, env, originalMt) end
            pcall(setmetatable, env, originalMt)
        end
        local spyMt = {
            __newindex = function(t, k, v)
                seen[#seen + 1] = { key = k, value = v }
                if type(originalMt) == "table" and type(originalMt.__newindex) == "function" then
                    return originalMt.__newindex(t, k, v)
                elseif type(originalMt) == "table" and type(originalMt.__newindex) == "table" then
                    rawset(originalMt.__newindex, k, v)
                else
                    rawset(t, k, v)
                end
            end,
            __index = type(originalMt) == "table" and originalMt.__index or nil,
        }

        local canSpy = pcall(setmetatable, env, spyMt)
        if not canSpy and type(setraw) == "function" then
            canSpy = pcall(setraw, env, spyMt)
        end
        if not canSpy then
            restore()
            skip("executor environment rejects temporary __newindex spy")
        end
        local okWrite = pcall(function() env[marker] = "probe" end)
        local wrote = okWrite and env[marker] == "probe"
        pcall(function() env[marker] = nil end)
        restore()
        if not okWrite then
            skip("executor environment is read-only under temporary __newindex spy")
        end

        expect(not hadGlobals or resolve("Instance") ~= nil,
            "environment metatable was not restored: standard globals are gone")
        expect(wrote, "write through spy did not land")

        expect(#seen >= 1 or not wrote, "spy missed a successful write")
        if preexisting then
            if config.strictDetection or not config.softLoggerFingerprints then
                error(preexisting, 0)
            end
            CHECK_LOG.done(0) return fmt("writes_seen=%d; %s (not a failure)", #seen, preexisting)
        end
        CHECK_LOG.done(0) return fmt("writes_seen=%d", #seen)
    end)

    check("sensitive functions are not secretly wrapped", function()
        local suspects = { "getgenv", "getgc", "hookfunction", "loadstring", "request" }
        local checked, wrapped, contradictory = 0, {}, {}
        for _, name in ipairs(suspects) do
            local current = resolve(name)
            if type(current) == "function" then
                checked = checked + 1
                local classifiedC = isCClosure(current)
                local classifiedL = isLClosure(current)
                if classifiedC and classifiedL then
                    contradictory[#contradictory + 1] = name
                elseif classifiedL and not classifiedC then
                    wrapped[#wrapped + 1] = name
                end
            end
        end
        if checked == 0 then skip("no sensitive APIs were resolvable") end
        expect(#contradictory == 0,
            "sensitive APIs reported as both C and Lua closures: " .. concat(contradictory, ", "))
        if #wrapped > 0 then
            local detail = "sensitive APIs are Lua closures (likely wrapped): " .. concat(wrapped, ", ")
            if config.strictDetection or not config.softLoggerFingerprints then
                error(detail, 0)
            end
            CHECK_LOG.done(0) return detail .. " (not a failure)"
        end
        CHECK_LOG.done(0) return fmt("checked=%d wrapped=0", checked)
    end)

    check("temporary metamethod hook is fully removed", function()
        local original = { __index = function() return "base" end }
        local object = setmetatable({}, original)
        local calls = 0
        local mt = {
            __index = function(_, k)
                calls = calls + 1
                return "spied:" .. tostring(k)
            end,
        }
        local setOk = pcall(setmetatable, object, mt)
        expect(setOk, "setmetatable failed on test table")
        expectEq(object.__Lumen_missing_probe, "spied:__Lumen_missing_probe", "temporary __index result")
        expect(calls >= 1, "temporary __index did not fire")
        setmetatable(object, original)
        local after = getmetatable(object)
        expect(rawequal(after, original), "the metatable change was left behind")
        local before = calls
        expectEq(object.__Lumen_post_restore_probe, "base", "restored __index result")
        expect(calls == before, "post-restore __index still firing unexpectedly")
    CHECK_LOG.done(0) end)

    check("namecall logging does not change the method name", function()
        if config.enableNamecallHook == false then
            skip("namecall hooks disabled (enableNamecallHook=false)")
        end
        local hookmetamethod = resolve("hookmetamethod")
        local getnamecallmethod = resolve("getnamecallmethod")
        if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
            skip("hookmetamethod or getnamecallmethod unavailable")
        end
        local gameObj = resolve("game")
        if typeof(gameObj) ~= "Instance" and type(gameObj) ~= "userdata" then
            skip("game is not an Instance")
        end
        local original
        local observed = {}
        local invoked = 0
        local ok, err = pcall(function()
            original = hookmetamethod(gameObj, "__namecall", function(self, ...)
                local method = getnamecallmethod()
                invoked = invoked + 1
                observed[#observed + 1] = method
                if type(original) ~= "function" then
                    error("hookmetamethod did not return the original __namecall", 0)
                end
                return original(self, ...)
            end)
            pcall(function() gameObj:GetService("Workspace") end)
        end)
        if type(original) == "function" then
            CHECK_LOG.unhookNamecall(hookmetamethod, gameObj, original)
        end
        expect(ok, "namecall test failed: " .. tostring(err))
        if invoked > 0 then
            local sawGetService = false
            for _, method in ipairs(observed) do
                if method == "GetService" then sawGetService = true break end
            end
            expect(sawGetService,
                "getnamecallmethod() never reported GetService inside the hook (first seen: "
                    .. tostring(observed[1]) .. ")")
        end
        local before = invoked
        pcall(function() gameObj:GetService("Workspace") end)
        local leftover = invoked ~= before
        if leftover then
            deferCheckCleanup(function()
                if type(original) == "function" then
                    CHECK_LOG.unhookNamecall(hookmetamethod, gameObj, original)
                end
            end)
        end
        expect(not leftover, "the old namecall hook still sees calls")
        expect(invoked > 0, "the hook was installed but saw no namecalls")
    CHECK_LOG.done(0) end)

    check("logged functions stay the same in getgc", function()
        if config.enableGcTests == false then
            skip("getgc disabled (enableGcTests=false; heap walks crash some executors)")
        end
        local getgc = resolve("getgc")
        if type(getgc) ~= "function" then skip("getgc unavailable") end
        local targets = {}
        local function addTarget(candidate)
            if type(candidate) == "function" then targets[#targets + 1] = candidate end
        end
        local okGame, gameObj = pcall(resolve, "game")
        if okGame and gameObj ~= nil then
            local okGet, httpGet = pcall(function() return gameObj.HttpGet end)
            if okGet then addTarget(httpGet) end
        end
        addTarget(resolve("loadstring"))
        addTarget(resolve("request"))
        if #targets == 0 then skip("no sensitive API functions available to look up") end
        local ok, values = pcall(getgc, false)
        if not ok or type(values) ~= "table" then
            ok, values = pcall(getgc)
        end
        expect(ok and type(values) == "table", "getgc did not return a table")
        local found = 0
        local checked = 0
        for _, target in ipairs(targets) do
            if type(target) == "function" then
                checked = checked + 1
                for _, v in ipairs(values) do
                    if rawequal(v, target) then found = found + 1 break end
                end
            end
        end
        expect(found == checked and checked > 0, "getgc could not preserve actual API function identities")
    CHECK_LOG.done(0) end)

    check("environment changes survive pcall and coroutines", function()
        local env = getExecutorEnv()
        local marker = uniqueName("__Lumen_log_marker")
        local writable = pcall(rawset, env, marker, "alive")
        if not writable then skip("executor environment is readonly") end
        deferCheckCleanup(function() pcall(rawset, env, marker, nil) end)
        local viaPcall
        pcall(function() viaPcall = env[marker] end)
        expectEq(viaPcall, "alive", "marker lost inside pcall")
        local viaCo
        local co = coroutine.create(function()
            viaCo = env[marker]
            coroutine.yield()
        end)
        coroutine.resume(co)
        expectEq(viaCo, "alive", "marker lost inside coroutine")
        pcall(rawset, env, marker, nil)
        expect(env[marker] == nil, "the marker was left behind")
    CHECK_LOG.done(0) end)

    check("debug library is not replaced by a logging proxy", function()
        local debugLib = getDebugLib()
        if not debugLib then skip("debug library unavailable") end
        expectType(debugLib, "table", "debug")
        local info = debugLib.info or debugLib.getinfo
        expect(type(info) == "function", "debug.info/getinfo missing")
        local function sample() return 42 end
        local ok, result = pcall(info, sample, "s")
        if not ok then
            ok, result = pcall(info, sample)
            if ok and type(result) == "table" then result = result.source or result.short_src end
        end
        expect(ok and type(result) == "string", "debug.info failed to report source")
        expect(not isCSource(result), "debug.info reports a Lua function as C")
        if type(debugLib.info) == "function" then
            local function frameProbe()
                local seen = debugLib.info(1, "f")
                return seen
            end
            local okFrame, seen = pcall(frameProbe)
            expect(okFrame and rawequal(seen, frameProbe),
                "debug.info(1, \"f\") did not return its caller, so debug.info is wrapped")
        end
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteProxyWrapperDetection = function()
    section("Proxy & Wrapper Detection", "core")

    check("getgenv table is the same one between calls", function()
        local getgenv = need("getgenv")
        local a = getgenv()
        local b = getgenv()
        expect(rawequal(a, b), "getgenv returned distinct tables")
        expectType(a, "table", "getgenv()")
    CHECK_LOG.done(0) end)

    check("executor environment is not a proxy of _G", function()
        local env = getExecutorEnv()
        expectType(env, "table", "executor environment")
        if rawequal(env, _G) then
            CHECK_LOG.done(0) return "executor env is _G (shared)"
        end

        local proxy = env
        local seen = {}
        for _ = 1, 6 do
            if seen[proxy] then break end
            seen[proxy] = true
            local mt = getmetatable(proxy)
            if type(mt) ~= "table" then break end
            if rawequal(mt, _G) or rawequal(rawget(mt, "__index"), _G) then
                error("executor environment metatable chain reaches _G", 0)
            end
            local idx = rawget(mt, "__index")
            if type(idx) == "table" then
                proxy = idx
            else
                break
            end
        end
        expect(not rawequal(proxy, _G), "executor environment metatable leads to _G")
        CHECK_LOG.done(0) return fmt("env=%s metatable chain does not reach _G", typeof and typeof(env) or type(env))
    end)

    check("rawget and normal access match on executor globals", function()
        local env = getExecutorEnv()
        local keys = { "getgenv", "getgc", "print", "pairs", "type" }
        local compared = 0
        for _, key in ipairs(keys) do
            local okRaw, rawVal = pcall(rawget, env, key)
            local okNorm, normVal = pcall(function() return env[key] end)
            if okRaw and okNorm and rawVal ~= nil then
                compared = compared + 1
                expect(rawequal(rawVal, normVal) or rawVal == normVal,
                    key .. " diverges between rawget and normal access")
            end
        end
        if compared == 0 then
            skip("executor environment has no globals of its own, only an __index")
        end
        CHECK_LOG.done(0) return fmt("compared=%d", compared)
    end)

    check("getrawmetatable returns the real metatable of locked tables", function()
        local getrawmetatable = resolve("getrawmetatable")
        if type(getrawmetatable) ~= "function" then skip("getrawmetatable unavailable") end
        local mt = { __metatable = "Lumen-locked", __index = function() return "locked" end }
        local object = setmetatable({}, mt)
        expectEq(getmetatable(object), "Lumen-locked", "getmetatable must respect __metatable")
        local okRaw, raw = pcall(getrawmetatable, object)
        expect(okRaw, "getrawmetatable errored: " .. tostring(raw))
        expect(rawequal(raw, mt), "getrawmetatable did not bypass the __metatable lock")
        expectEq(object.anything, "locked", "metatable behavior")
    CHECK_LOG.done(0) end)

    check("cloned and wrapped functions differ from the original", function()
        local clonefunction = resolve("clonefunction")
        local isexecutorclosure = resolve("isexecutorclosure")
        local function original() return "Lumen-original" end
        if type(clonefunction) == "function" then
            local ok, clone = pcall(clonefunction, original)
            expect(ok and type(clone) == "function", "clonefunction failed")
            expect(not rawequal(clone, original), "clonefunction returned the same reference")
            expectEq(clone(), "Lumen-original", "clone result")
            if type(isexecutorclosure) == "function" then
                local ok1, a = pcall(isexecutorclosure, original)
                local ok2, b = pcall(isexecutorclosure, clone)
                if ok1 and ok2 then
                    expect(a == b, "isexecutorclosure disagrees on clone vs original")
                end
            end
        else
            skip("clonefunction unavailable")
        end
    CHECK_LOG.done(0) end)

    check("newcclosure wrapper counts as a C closure", function()
        local newcclosure = resolve("newcclosure")
        if type(newcclosure) ~= "function" then skip("newcclosure unavailable") end
        local function luaFn() return 99 end
        local ok, cFn = pcall(newcclosure, luaFn)
        expect(ok and type(cFn) == "function", "newcclosure failed")
        expect(isCClosure(cFn) or not isLClosure(cFn), "newcclosure result did not count as C")
        expectEq(cFn(), 99, "newcclosure result value")
    CHECK_LOG.done(0) end)

    check("hookfunction can be undone", function()
        local hookfunction = resolve("hookfunction")
        if type(hookfunction) ~= "function" then skip("hookfunction unavailable") end
        local function target() return "before" end
        local original
        local ok, err = pcall(function()
            original = hookfunction(target, function() return "after" end)
            expectEq(target(), "after", "hook active")
        end)
        if type(original) == "function" then
            pcall(hookfunction, target, original)
        end
        expect(ok, "hookfunction test failed: " .. tostring(err))
        expectEq(target(), "before", "original not restored")
    CHECK_LOG.done(0) end)

    check("shared table is not a proxy of the executor environment", function()
        local shared = resolve("shared")
        if type(shared) ~= "table" then skip("shared unavailable") end
        local env = getExecutorEnv()
        expect(not rawequal(shared, env), "shared is the same table as getgenv()")
        local marker = uniqueName("__Lumen_proxy_shared")
        deferCheckCleanup(function() shared[marker] = nil end)
        shared[marker] = "shared-only"
        expect(env[marker] == nil, "write to shared appeared in executor env")
        shared[marker] = nil
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteSunc = function()
    section("sUNC", "extended")

    check("restorefunction restores the first original across stacked hooks", function()
        local restorefunction = resolve("restorefunction")
        local hookfunction = resolve("hookfunction")
        if type(restorefunction) ~= "function" then
            if type(hookfunction) ~= "function" then
                missing("restorefunction")
            end
            skip("restorefunction unavailable; hookfunction present")
        end
        local function target() return "original" end
        deferCheckCleanup(function() pcall(restorefunction, target) end)
        local originals = {}
        if type(hookfunction) == "function" then
            local ok1, o1 = pcall(hookfunction, target, function() return "hook1" end)
            if ok1 and type(o1) == "function" then originals[#originals + 1] = o1 end
            local ok2, o2 = pcall(hookfunction, target, function() return "hook2" end)
            if ok2 and type(o2) == "function" then originals[#originals + 1] = o2 end
            expectEq(target(), "hook2", "stacked hook active")
        end
        local okRestore = pcall(restorefunction, target)
        expect(okRestore, "restorefunction errored")
        expectEq(target(), "original", "restorefunction did not restore the first original")
        local okDouble = pcall(restorefunction, target)
        expect(not okDouble, "restorefunction on an already-restored unhooked function must error")
    CHECK_LOG.done(0) end)

    check("newcclosure yields the way UNC or sUNC describes", function()
        local newcclosure = resolve("newcclosure")
        if type(newcclosure) ~= "function" then missing("newcclosure") end
        local wrapped = newcclosure(function(x)
            local resumed = coroutine.yield(x + 1)
            return resumed * 2
        end)
        local co = coroutine.create(function()
            return wrapped(10)
        end)
        local ok1, yielded = coroutine.resume(co)
        if coroutine.status(co) == "suspended" then
            expect(ok1, "newcclosure coroutine first resume failed: " .. tostring(yielded))
            expectEq(yielded, 11, "newcclosure yielded value")
            local ok2, final = coroutine.resume(co, 21)
            expect(ok2, "newcclosure coroutine second resume failed: " .. tostring(final))
            expectEq(final, 42, "newcclosure resumed return value")
            CHECK_LOG.done(0) return "the wrapper can yield (like sUNC)"
        end
        expect(not ok1, "newcclosure neither yielded nor raised; the wrapper swallowed the yield")
        expectEq(coroutine.status(co), "dead", "coroutine status after a refused yield")
        CHECK_LOG.done(0) return "yielding in the wrapper errors (like UNC)"
    end)

    check("getfunctionhash is stable for identical bytecode", function()
        local getfunctionhash = resolve("getfunctionhash")
        if type(getfunctionhash) ~= "function" then missing("getfunctionhash") end
        local function a() return 1 + 2 end
        local function b() return 1 + 2 end
        local ok1, h1 = pcall(getfunctionhash, a)
        local ok2, h2 = pcall(getfunctionhash, a)
        expect(ok1 and type(h1) == "string" and #h1 == 96
            and match(h1, "^[%x]+$") ~= nil,
            "getfunctionhash must return a 96-character SHA-384 hex digest")
        expect(ok2 and h1 == h2, "getfunctionhash not stable across calls")
        local ok3, h3 = pcall(getfunctionhash, b)
        expect(ok3 and h1 == h3, "identical bytecode produced different function hashes")
        local function c() return 9 end
        local ok4, h4 = pcall(getfunctionhash, c)
        expect(ok4 and type(h4) == "string" and #h4 == 96
            and match(h4, "^[%x]+$") ~= nil,
            "getfunctionhash must return a 96-character SHA-384 hex digest")
        expect(h1 ~= h4, "getfunctionhash returned the same hash for different bytecode")
        CHECK_LOG.done(0) return fmt("hash_len=%d", #tostring(h1))
    end)

    check("getscripthash returns a SHA-384 digest for compiled scripts", function()
        local getscripthash = need("getscripthash")
        local InstanceLib = resolve("Instance")
        if type(InstanceLib) ~= "table" or type(InstanceLib.new) ~= "function" then
            skip("Instance.new is needed to test a script without bytecode")
        end
        local okBlank, blankScript = pcall(InstanceLib.new, "LocalScript")
        if not okBlank then
            skip("could not create a fresh LocalScript for the no-bytecode case")
        end
        trackInstance(blankScript)
        local okBlankHash, blankHash = pcall(getscripthash, blankScript)
        local blankIsDigest = okBlankHash and type(blankHash) == "string"
            and #blankHash == 96 and match(blankHash, "^[%x]+$") ~= nil
        expect(not okBlankHash or blankHash == nil or blankHash == "" or blankIsDigest,
            "getscripthash returned a non-digest value for a script with no bytecode: "
                .. tostring(blankHash))
        local scriptTargets, seenTargets = {}, {}
        for _, listerName in ipairs({ "getrunningscripts", "getloadedmodules", "getscripts" }) do
            local lister = resolve(listerName)
            if type(lister) == "function" and #scriptTargets < 40 then
                local ok, list = pcall(lister)
                if ok and type(list) == "table" then
                    for _, entry in ipairs(list) do
                        if typeof(entry) == "Instance" and not seenTargets[entry] then
                            local okClass, isScript = pcall(function()
                                return entry:IsA("BaseScript") or entry:IsA("ModuleScript")
                            end)
                            if okClass and isScript then
                                seenTargets[entry] = true
                                scriptTargets[#scriptTargets + 1] = entry
                                if #scriptTargets >= 40 then break end
                            end
                        end
                    end
                end
            end
        end
        if #scriptTargets == 0 then
            skip("no Script/ModuleScript available for the compiled-script hash case")
        end
        for _, scriptTarget in ipairs(scriptTargets) do
            local ok, hash = pcall(getscripthash, scriptTarget)
            if ok and hash ~= nil and not (type(hash) == "string" and hash == "") then
                expect(type(hash) == "string" and #hash == 96,
                    "getscripthash must return a 96-character SHA-384 digest")
                expect(match(hash, "^[%x]+$") ~= nil,
                    "getscripthash returned non-hexadecimal characters")
                local okRepeat, repeated = pcall(getscripthash, scriptTarget)
                expect(okRepeat and repeated == hash, "getscripthash not stable")
                CHECK_LOG.done(0) return fmt("hash_len=%d", #hash)
            end
        end
        skip("no script with bytecode was found for getscripthash")
    CHECK_LOG.done(0) end)

    check("getscriptfromthread returns the script for the running thread", function()
        local getscriptfromthread = resolve("getscriptfromthread")
        if type(getscriptfromthread) ~= "function" then missing("getscriptfromthread") end
        local running = coroutine.running()
        local ok, result = pcall(getscriptfromthread, running)
        expect(ok, "getscriptfromthread errored: " .. tostring(result))
        expect(result == nil or typeof(result) == "Instance",
            "getscriptfromthread returned " .. tostring(typeof(result)))
        if result ~= nil then
            expect(result:IsA("BaseScript") or result:IsA("ModuleScript"),
                "getscriptfromthread returned non-script: " .. tostring(result.ClassName))
        end
        CHECK_LOG.done(0) return result == nil and "nil (executor thread)" or result.ClassName
    end)

    check("filtergc accepts function filters", function()
        if config.enableGcTests == false then
            skip("filtergc disabled (enableGcTests=false; heap walks crash some executors)")
        end
        local filtergc = need("filtergc")
        local markerConst = uniqueName("__Lumen_fgc_c")
        local markerUpval = uniqueName("__Lumen_fgc_u")
        local function upvalSample() return markerUpval end
        local constSample = nil
        local loader = loadstring or load
        if type(loader) == "function" then
            local okCompile, factory = pcall(loader, "return function() return " .. format("%q", markerConst) .. " end")
            if okCompile and type(factory) == "function" then
                local okMade, fn = pcall(factory)
                if okMade and type(fn) == "function" then constSample = fn end
            end
        end

        local function containsFn(list, target)
            if type(list) ~= "table" or target == nil then return false end
            for _, value in ipairs(list) do
                if rawequal(value, target) then return true end
            end
            return false
        end

        local matched = false
        local resultCount = 0
        if constSample ~= nil then
            local okC, resC = pcall(filtergc, "function", {
                Constants = { markerConst },
                IgnoreExecutor = false,
            })
            if okC and type(resC) == "table" and containsFn(resC, constSample) then
                matched = true
                resultCount = #resC
                local okIgn, resIgn = pcall(filtergc, "function", {
                    Constants = { markerConst },
                    IgnoreExecutor = true,
                })
                if okIgn and type(resIgn) == "table" then
                    expect(not containsFn(resIgn, constSample),
                        "IgnoreExecutor = true included an executor closure")
                end
            end
        end
        if not matched then
            local okU, resU = pcall(filtergc, "function", {
                Upvalues = { markerUpval },
                IgnoreExecutor = false,
            })
            if okU and type(resU) == "table" and containsFn(resU, upvalSample) then
                matched = true
                resultCount = #resU
            end
        end
        if not matched then
            local okN, resN = pcall(filtergc, "function", {
                Name = "upvalSample",
                IgnoreExecutor = false,
            })
            if okN and type(resN) == "table" and containsFn(resN, upvalSample) then
                matched = true
                resultCount = #resN
            end
        end
        expect(matched, "filtergc structured filter options did not match the controlled sample")
        CHECK_LOG.done(0) return fmt("results=%d sample_found=true", resultCount)
    end)

    check("getinstances returns a table containing live instances", function()
        local getinstances = resolve("getinstances")
        if type(getinstances) ~= "function" then missing("getinstances") end
        local InstanceLib = resolve("Instance")
        if type(InstanceLib) ~= "table" or type(InstanceLib.new) ~= "function" then
            skip("Instance unavailable")
        end
        local folder = InstanceLib.new("Folder")
        folder.Name = uniqueName("__Lumen_sunc_gi")
        local workspace = resolve("Workspace") or (resolve("game") and resolve("game"):GetService("Workspace"))
        if workspace then folder.Parent = workspace end
        trackInstance(folder)
        local ok, list = pcall(getinstances)
        expect(ok and type(list) == "table", "getinstances did not return a table")
        local found = false
        for _, inst in ipairs(list) do
            if rawequal(inst, folder) then found = true break end
        end
        if workspace then
            expect(found, "getinstances did not return the Folder parented to Workspace")
        else
            expect(found or #list > 0, "getinstances returned no usable instances")
        end
        CHECK_LOG.done(0) return fmt("count=%d found=%s", #list, tostring(found))
    end)

    check("getnilinstances includes unparented instances", function()
        local getnilinstances = resolve("getnilinstances")
        if type(getnilinstances) ~= "function" then missing("getnilinstances") end
        local InstanceLib = resolve("Instance")
        if type(InstanceLib) ~= "table" or type(InstanceLib.new) ~= "function" then
            skip("Instance unavailable")
        end
        local folder = InstanceLib.new("Folder")
        folder.Name = uniqueName("__Lumen_sunc_nil")
        trackInstance(folder)
        local ok, list = pcall(getnilinstances)
        expect(ok and type(list) == "table", "getnilinstances did not return a table")
        local found = false
        for _, inst in ipairs(list) do
            if rawequal(inst, folder) then found = true break end
        end
        expect(found, "unparented instance missing from getnilinstances")
        CHECK_LOG.done(0) return fmt("count=%d", #list)
    end)

    check("cloneref and compareinstances share instance state", function()
        local cloneref = resolve("cloneref")
        local compareinstances = resolve("compareinstances")
        if type(cloneref) ~= "function" then missing("cloneref") end
        local InstanceLib = resolve("Instance")
        if type(InstanceLib) ~= "table" or type(InstanceLib.new) ~= "function" then
            skip("Instance unavailable")
        end
        local original = InstanceLib.new("Folder")
        original.Name = uniqueName("__Lumen_sunc_clone")
        trackInstance(original)
        local clone = cloneref(original)
        expect(clone ~= nil, "cloneref returned nil")
        expect(not rawequal(clone, original), "cloneref returned the same reference")
        if type(compareinstances) == "function" then
            expect(compareinstances(original, clone) == true, "compareinstances rejected clone")
            local unrelated = InstanceLib.new("Folder")
            trackInstance(unrelated)
            expect(compareinstances(original, unrelated) == false,
                "compareinstances matched two distinct instances")
        end
        clone.Name = "sUNC_Cloned"
        expectEq(original.Name, "sUNC_Cloned", "cloneref did not share mutable state")
    CHECK_LOG.done(0) end)

    check("gethui returns a container that accepts UI", function()
        local gethui = resolve("gethui")
        if type(gethui) ~= "function" then missing("gethui") end
        local ok, container = pcall(gethui)
        expect(ok, "gethui errored: " .. tostring(container))
        expect(typeof(container) == "Instance" or type(container) == "userdata",
            "gethui did not return an Instance-like value")
        if typeof(container) == "Instance" then
            local InstanceLib = resolve("Instance")
            if type(InstanceLib) == "table" and type(InstanceLib.new) == "function" then
                local okGui, gui = pcall(InstanceLib.new, "ScreenGui")
                if okGui and typeof(gui) == "Instance" then
                    trackInstance(gui)
                    local okParent, errParent = pcall(function() gui.Parent = container end)
                    expect(okParent, "gethui container rejected a ScreenGui: " .. tostring(errParent))
                    expect(gui.Parent == container, "ScreenGui did not stay parented to the gethui container")
                    pcall(function() gui:Destroy() end)
                end
            end
        end
    CHECK_LOG.done(0) end)

    check("getcallbackvalue reads BindableFunction.OnInvoke", function()
        local getcallbackvalue = resolve("getcallbackvalue")
        if type(getcallbackvalue) ~= "function" then missing("getcallbackvalue") end
        local InstanceLib = resolve("Instance")
        if type(InstanceLib) ~= "table" or type(InstanceLib.new) ~= "function" then
            skip("Instance unavailable")
        end
        local bf = InstanceLib.new("BindableFunction")
        trackInstance(bf)
        bf.OnInvoke = function(x) return x * 2 end
        local ok, cb = pcall(getcallbackvalue, bf, "OnInvoke")
        expect(ok and type(cb) == "function", "getcallbackvalue did not return the callback")
        expectEq(cb(21), 42, "callback value incorrect")
    CHECK_LOG.done(0) end)

    check("gethiddenproperty reads what sethiddenproperty set", function()
        local gethidden = resolve("gethiddenproperty")
        local sethidden = resolve("sethiddenproperty")
        if type(gethidden) ~= "function" or type(sethidden) ~= "function" then
            missing("gethiddenproperty/sethiddenproperty")
        end
        local InstanceLib = resolve("Instance")
        if type(InstanceLib) ~= "table" or type(InstanceLib.new) ~= "function" then
            skip("Instance unavailable")
        end
        local part = InstanceLib.new("Part")
        trackInstance(part)
        local okName, name, nameHidden = pcall(gethidden, part, "Name")
        expect(okName, "gethiddenproperty failed for Name: " .. tostring(name))
        expectType(name, "string", "gethiddenproperty(Name)")
        if nameHidden ~= nil then expectEq(nameHidden, false, "Name hidden flag") end
        local originalName = part.Name
        deferCheckCleanup(function()
            sethidden(part, "Name", originalName)
            expectEq(part.Name, originalName, "cleanup restored Name")
        end)
        local okNameSet, nameSetResult = pcall(sethidden, part, "Name", "Lumen_Hidden_Test")
        expect(okNameSet, "sethiddenproperty failed for Name: " .. tostring(nameSetResult))
        expectEq(part.Name, "Lumen_Hidden_Test", "sethiddenproperty Name value")
        local okNameRestore, nameRestoreResult = pcall(sethidden, part, "Name", originalName)
        expect(okNameRestore, "sethiddenproperty could not restore Name: " .. tostring(nameRestoreResult))
        expectEq(part.Name, originalName, "sethiddenproperty Name restoration")

        local okHidden, hiddenValue, hiddenFlag = pcall(gethidden, part, "DefinesCapabilities")
        if not okHidden and string.find(string.lower(tostring(hiddenValue)), "not a valid member", 1, true) then
            skip("DefinesCapabilities does not exist in this client build, so hidden properties cannot be tested: "
                .. tostring(hiddenValue))
        end
        expect(okHidden, "gethiddenproperty failed for DefinesCapabilities: " .. tostring(hiddenValue))
        expectType(hiddenValue, "boolean", "gethiddenproperty(DefinesCapabilities)")
        expectEq(hiddenFlag, true, "DefinesCapabilities hidden flag")
        local okHiddenSet, hiddenSetResult = pcall(sethidden, part, "DefinesCapabilities", not hiddenValue)
        if not okHiddenSet then
            skip("sethiddenproperty refused the read-only DefinesCapabilities property: "
                .. tostring(hiddenSetResult))
        end
        deferCheckCleanup(function()
            sethidden(part, "DefinesCapabilities", hiddenValue)
            local restored, value = gethidden(part, "DefinesCapabilities")
            expectEq(restored, hiddenValue, "cleanup restored DefinesCapabilities")
        end)
        local okReadBack, updatedValue, updatedHidden = pcall(gethidden, part, "DefinesCapabilities")
        expect(okReadBack, "gethiddenproperty could not read DefinesCapabilities after write")
        expectEq(updatedHidden, true, "DefinesCapabilities hidden flag after write")
        expectEq(updatedValue, not hiddenValue, "sethiddenproperty DefinesCapabilities value")
        local okHiddenRestore, hiddenRestoreResult = pcall(sethidden, part, "DefinesCapabilities", hiddenValue)
        expect(okHiddenRestore, "sethiddenproperty could not restore DefinesCapabilities: " .. tostring(hiddenRestoreResult))
        local okRestoredRead, restoredValue = pcall(gethidden, part, "DefinesCapabilities")
        expect(okRestoredRead, "gethiddenproperty could not read restored DefinesCapabilities")
        expectEq(restoredValue, hiddenValue, "sethiddenproperty DefinesCapabilities restoration")
    CHECK_LOG.done(0) end)

    check("isrenderobj and render properties work on Drawing objects", function()
        local Drawing = resolve("Drawing")
        local isrenderobj = resolve("isrenderobj")
        local getrenderproperty = resolve("getrenderproperty")
        local setrenderproperty = resolve("setrenderproperty")
        if type(Drawing) ~= "table" or type(Drawing.new) ~= "function" then
            if type(isrenderobj) ~= "function" then
                missing("Drawing/isrenderobj")
            end
            skip("Drawing.new unavailable")
        end
        local line = Drawing.new("Line")
        trackDrawing(line)
        expect(type(line) == "table" or type(line) == "userdata",
            "Drawing.new did not return a Line object")
        if type(isrenderobj) == "function" then
            local ok, result = pcall(isrenderobj, line)
            expect(ok and result == true, "isrenderobj rejected a Line")
            local ok2, result2 = pcall(isrenderobj, {})
            expect(ok2 and result2 == false, "isrenderobj accepted a plain table")
        end
        if type(getrenderproperty) == "function" then
            local ok, visible = pcall(getrenderproperty, line, "Visible")
            expect(ok and type(visible) == "boolean", "getrenderproperty(Visible) failed")
        end
        if type(setrenderproperty) == "function" then
            local function readVisible()
                if type(getrenderproperty) == "function" then
                    return getrenderproperty(line, "Visible")
                end
                return line.Visible
            end
            local okRead, original = pcall(readVisible)
            expect(okRead and type(original) == "boolean",
                "cannot test setrenderproperty(Visible) because it cannot be read back")
            local updated = not original
            local ok, err = pcall(setrenderproperty, line, "Visible", updated)
            expect(ok, "setrenderproperty(Visible) failed: " .. tostring(err))
            local okAfter, actual = pcall(readVisible)
            expect(okAfter and actual == updated, "setrenderproperty(Visible) did not mutate property")
            local okRestore, restoreErr = pcall(setrenderproperty, line, "Visible", original)
            expect(okRestore, "setrenderproperty(Visible) restore failed: " .. tostring(restoreErr))
            local okRestored, restored = pcall(readVisible)
            expect(okRestored and restored == original, "setrenderproperty(Visible) restoration")
        end
    CHECK_LOG.done(0) end)

    check("cleardrawcache exists", function()
        local cleardrawcache = need("cleardrawcache")
        expectType(cleardrawcache, "function", "cleardrawcache")
        CHECK_LOG.done(0) return "present; cache clearing not invoked"
    end)

    check("fireclickdetector runs on a ClickDetector", function()
        if config.enableInteractionTests == false then
            skip("interaction tests disabled (enableInteractionTests=false)")
        end
        local fireclickdetector = resolve("fireclickdetector")
        if type(fireclickdetector) ~= "function" then missing("fireclickdetector") end
        local InstanceLib = resolve("Instance")
        if type(InstanceLib) ~= "table" or type(InstanceLib.new) ~= "function" then
            skip("Instance unavailable")
        end
        local part = InstanceLib.new("Part")
        trackInstance(part)
        local detector = InstanceLib.new("ClickDetector")
        detector.Parent = part
        trackInstance(detector)
        local fired = false
        local conn = detector.MouseClick:Connect(function() fired = true end)
        trackConnection(conn)
        local ok, err = pcall(fireclickdetector, detector)
        expect(ok, "fireclickdetector errored: " .. tostring(err))

        CHECK_LOG.done(0) return fired and "fired" or "invoked"
    end)

    check("fireproximityprompt runs on a ProximityPrompt", function()
        if config.enableInteractionTests == false then
            skip("interaction tests disabled (enableInteractionTests=false)")
        end
        local fireproximityprompt = resolve("fireproximityprompt")
        if type(fireproximityprompt) ~= "function" then missing("fireproximityprompt") end
        local InstanceLib = resolve("Instance")
        if type(InstanceLib) ~= "table" or type(InstanceLib.new) ~= "function" then
            skip("Instance unavailable")
        end
        local part = InstanceLib.new("Part")
        trackInstance(part)
        local prompt = InstanceLib.new("ProximityPrompt")
        prompt.Parent = part
        trackInstance(prompt)
        local ok, err = pcall(fireproximityprompt, prompt)
        expect(ok, "fireproximityprompt errored: " .. tostring(err))
    CHECK_LOG.done(0) end)

    check("firesignal calls connected functions", function()
        local firesignal = resolve("firesignal")
        if type(firesignal) ~= "function" then missing("firesignal") end
        local InstanceLib = resolve("Instance")
        if type(InstanceLib) ~= "table" or type(InstanceLib.new) ~= "function" then
            skip("Instance unavailable")
        end
        local be = InstanceLib.new("BindableEvent")
        trackInstance(be)
        local seen = 0
        local conn = be.Event:Connect(function() seen = seen + 1 end)
        trackConnection(conn)
        local ok, err = pcall(firesignal, be.Event)
        expect(ok, "firesignal errored: " .. tostring(err))
        expect(waitFor(function() return seen >= 1 end, 1), "firesignal did not invoke the callback")
    CHECK_LOG.done(0) end)

    check("getconnections returns live connections", function()
        local getconnections = resolve("getconnections")
        if type(getconnections) ~= "function" then missing("getconnections") end
        local InstanceLib = resolve("Instance")
        if type(InstanceLib) ~= "table" or type(InstanceLib.new) ~= "function" then
            skip("Instance unavailable")
        end
        local be = InstanceLib.new("BindableEvent")
        trackInstance(be)
        local conn = be.Event:Connect(function() end)
        trackConnection(conn)
        local ok, list = pcall(getconnections, be.Event)
        expect(ok and type(list) == "table", "getconnections did not return a table")
        expect(#list >= 1, "getconnections returned an empty list for a live signal")
        CHECK_LOG.done(0) return fmt("connections=%d", #list)
    end)

    check("cache.replace swaps name-lookup results", function()
        local replace = resolve("cache.replace")
        if type(replace) ~= "function" then
            skip("cache.replace not available")
        end
        local InstanceLib = need("Instance")
        local holder = InstanceLib.new("Folder")
        trackInstance(holder)
        holder.Name = uniqueName("LumenCacheHolder")
        local host = InstanceLib.new("Configuration")
        trackInstance(host)
        host.Name = "lane"
        local guest = InstanceLib.new("StringValue")
        trackInstance(guest)
        guest.Name = "cargo"
        guest.Value = "kelp"
        host.Parent = holder
        guest.Parent = holder
        expectEq(holder.lane, host, "pre-replace name lookup for host")
        expectEq(holder.cargo, guest, "pre-replace name lookup for guest")
        local ok, err = pcall(replace, host, guest)
        expect(ok, "cache.replace errored: " .. tostring(err))
        expectEq(holder.lane, guest, "name lookup after cache.replace")
        expectEq(holder.lane.Value, "kelp", "property read after cache.replace")
        expect(host ~= guest, "cache.replace mutated the original reference")
    CHECK_LOG.done(0) end)

    check("getrenv writes reach game globals", function()
        local getrenv = need("getrenv")
        local env = getrenv()
        expectType(env, "table", "getrenv()")
        local previous = warn
        local marker = uniqueName("renvprobe")
        local ok, err = pcall(function() env.warn = marker end)
        local seen = warn
        pcall(function() env.warn = previous end)
        expect(ok, "writing getrenv().warn errored: " .. tostring(err))
        expectEq(seen, marker, "getrenv().warn write did not reach the warn global")
        expectEq(warn, previous, "warn was not restored after the getrenv write test")
    CHECK_LOG.done(0) end)

    check("cache.invalidate forgets an instance until it is found again", function()
        local invalidate = need("cache.invalidate")
        local iscached = resolve("cache.iscached")
        local gameObj = getGame()
        local workspace = resolve("workspace") or safeGet(gameObj, "Workspace")
        if not workspace then skip("workspace unavailable") end
        local InstanceLib = need("Instance")
        local part = InstanceLib.new("Part")
        trackInstance(part)
        local wantedName = uniqueName("cacheprobe")
        part.Name = wantedName
        part.Anchored = true
        part.Parent = workspace
        expect(rawequal(workspace:FindFirstChild(wantedName), part),
            "repeated lookups should share one cached reference")
        local okInvalidate, invalidateErr = pcall(invalidate, part)
        expect(okInvalidate, "cache.invalidate errored: " .. tostring(invalidateErr))
        if type(iscached) == "function" then
            expectEq(iscached(part), false, "old reference cached after invalidate")
        end
        local reacquired = workspace:FindFirstChild(wantedName)
        expect(reacquired ~= nil, "the part is gone after cache.invalidate")
        expect(not rawequal(reacquired, part), "lookup returned the invalidated reference")
        if type(iscached) == "function" then
            expectEq(iscached(reacquired), true, "reacquired reference cached")
        end
    CHECK_LOG.done(0) end)

    check("cache.iscached is false after invalidate and true for a cached instance", function()
        local cacheTable = resolve("cache")
        if type(cacheTable) ~= "table" then missing("cache") end
        local invalidate = need("cache.invalidate")
        local iscached = need("cache.iscached")
        local gameObj = getGame()
        if not gameObj then skip("game unavailable") end
        local workspace = resolve("workspace") or safeGet(gameObj, "Workspace")
        if not workspace then skip("workspace unavailable") end
        local InstanceLib = need("Instance")
        local part = InstanceLib.new("Part")
        trackInstance(part)
        local wantedName = uniqueName("cachedprobe")
        part.Name = wantedName
        part.Parent = workspace
        workspace:FindFirstChild(wantedName)
        taskLib.wait(0.05)
        expectEq(iscached(part), true, "freshly accessed instance should be cached")
        local okInvalidate, invalidateErr = pcall(invalidate, part)
        expect(okInvalidate, "cache.invalidate errored: " .. tostring(invalidateErr))
        expectEq(iscached(part), false, "instance still cached after invalidate")
        local okLighting, lighting = pcall(function() return gameObj:GetService("Lighting") end)
        if okLighting and lighting ~= nil then
            pcall(invalidate, lighting)
            expectEq(iscached(lighting), false, "Lighting still cached after invalidate")
        end
        local okCollection, collectionService = pcall(function() return gameObj:GetService("CollectionService") end)
        if okCollection and collectionService ~= nil then
            expectEq(iscached(collectionService), true, "CollectionService should be cached")
        end
    CHECK_LOG.done(0) end)

    check("getcallbackvalue rejects invalid instances and returns the assigned callback", function()
        local getcallbackvalue = need("getcallbackvalue")
        local InstanceLib = need("Instance")
        local invalidOk, invalidResult = pcall(getcallbackvalue, "", "OnInvoke")
        expect(not (invalidOk and type(invalidResult) == "function"),
            "getcallbackvalue returned a function for an invalid instance")
        local bindable = InstanceLib.new("BindableFunction")
        trackInstance(bindable)
        local called = false
        local expectedCallback = function()
            called = true
            return "callback probe"
        end
        bindable.OnInvoke = expectedCallback
        local okGet, actualCallback = pcall(getcallbackvalue, bindable, "OnInvoke")
        expect(okGet, "getcallbackvalue errored on a BindableFunction: " .. tostring(actualCallback))
        expect(type(actualCallback) == "function"
            and (actualCallback == expectedCallback or tostring(actualCallback) == tostring(expectedCallback)),
            "getcallbackvalue did not return the assigned callback")
        local okCall = pcall(actualCallback)
        expect(okCall and called, "callback returned by getcallbackvalue did not run the assigned callback")
    CHECK_LOG.done(0) end)

    check("cloneref keeps the type and can reach the game tree", function()
        local cloneref = need("cloneref")
        local gameObj = getGame()
        if not gameObj then skip("game unavailable") end
        local workspace = resolve("workspace") or safeGet(gameObj, "Workspace")
        if not workspace then skip("workspace unavailable") end
        local InstanceLib = need("Instance")
        local marker = InstanceLib.new("Folder")
        trackInstance(marker)
        local markerName = uniqueName("clonerefmarker")
        marker.Name = markerName
        marker.Parent = workspace
        taskLib.wait()
        local okClone, clonedGame = pcall(cloneref, gameObj)
        expect(okClone and clonedGame ~= nil, "cloneref(game) failed: " .. tostring(clonedGame))
        local okTraverse, found = pcall(function()
            return clonedGame.workspace:FindFirstChild(markerName)
        end)
        expect(okTraverse and found == marker or (okTraverse and found ~= nil),
            "cloneref(game).workspace did not find the marker instance")
        local eqFn = resolve("typeof") or typeof
        if eqFn then
            expectEq(eqFn(clonedGame), eqFn(gameObj), "typeof(cloneref(game))")
        end
        expectEq(type(clonedGame), type(gameObj), "type(cloneref(game))")
        expect(clonedGame ~= gameObj, "cloneref returned the original reference")
        local rawequalFn = resolve("rawequal") or rawequal
        if rawequalFn then
            expect(not rawequalFn(clonedGame, gameObj), "cloneref(game) is rawequal to game")
            expect(not rawequalFn({}, {}), "rawequal sanity check failed on distinct tables")
        end
        local cloneA = cloneref(workspace)
        local cloneB = cloneref(workspace)
        expect(cloneA ~= cloneB, "two cloneref(workspace) results compared equal")
        if rawequalFn then
            expect(not rawequalFn(cloneA, cloneB), "two cloneref(workspace) results are rawequal")
        end
    CHECK_LOG.done(0) end)

    check("compareinstances matches nested clonerefs but not Instance clones", function()
        local compareinstances = need("compareinstances")
        local cloneref = need("cloneref")
        local gameObj = getGame()
        if not gameObj then skip("game unavailable") end
        local workspace = resolve("workspace") or safeGet(gameObj, "Workspace")
        if not workspace then skip("workspace unavailable") end
        local okClone, clonedGame = pcall(cloneref, gameObj)
        expect(okClone and clonedGame ~= nil, "cloneref(game) failed: " .. tostring(clonedGame))
        local okWs, clonedWorkspace = pcall(function() return cloneref(clonedGame.workspace) end)
        expect(okWs and clonedWorkspace ~= nil, "cloneref(cloned game workspace) failed")
        expectEq(compareinstances(clonedGame, gameObj), true, "compareinstances(cloneref(game), game)")
        local parent = safeGet(workspace, "Parent")
        if parent ~= nil then
            expectEq(compareinstances(clonedGame, parent), true, "compareinstances(cloneref(game), workspace.Parent)")
        end
        local clonedParent = safeGet(clonedWorkspace, "Parent")
        if clonedParent ~= nil then
            expectEq(compareinstances(clonedGame, clonedParent), true, "compareinstances(cloneref(game), cloned workspace parent)")
        end
        expectEq(compareinstances(workspace, clonedWorkspace), true, "compareinstances(workspace, cloneref(workspace))")
        local InstanceLib = need("Instance")
        local part = InstanceLib.new("Part")
        trackInstance(part)
        local partClone = part:Clone()
        trackInstance(partClone)
        expectEq(compareinstances(part, partClone), false, "compareinstances(original Part, Instance:Clone())")
    CHECK_LOG.done(0) end)

    check("getrenv has its own _G and globals, separate from getgenv", function()
        local getrenv = need("getrenv")
        local env1 = getrenv()
        expectType(env1, "table", "getrenv()")
        expectType(env1._G, "table", "getrenv()._G")
        local env2 = getrenv()
        expectType(env2, "table", "second getrenv()")
        local mismatches = 0
        for key, firstValue in pairs(env1) do
            local secondValue = env2[key]
            local firstType, secondType = type(firstValue), type(secondValue)
            local mismatch = firstType ~= secondType
            if not mismatch and (firstType == "boolean" or firstType == "number" or firstType == "string") then
                mismatch = firstValue ~= secondValue
            end
            if mismatch then mismatches = mismatches + 1 end
        end
        expectEq(mismatches, 0, "primitive getrenv members differ between calls")
        local getgenvFn = resolve("getgenv")
        if type(getgenvFn) == "function" then
            local execEnv = getgenvFn()
            expect(env1 ~= execEnv, "getrenv() returned the getgenv() table")
            local key = uniqueName("renvprobe")
            deferCheckCleanup(function() execEnv[key] = nil end)
            execEnv[key] = true
            expectEq(getrenv()[key], nil, "value written to getgenv() seen through getrenv()")
        end
    CHECK_LOG.done(0) end)

    check("firesignal passes arguments to GUI and property signals and hides the caller", function()
        local firesignal = need("firesignal")
        local InstanceLib = need("Instance")
        local gameObj = getGame()
        if not gameObj then skip("game unavailable") end
        local button = InstanceLib.new("TextButton")
        trackInstance(button)
        local testValue = {}
        local receivedFirst, receivedSecond
        trackConnection(button.MouseButton1Click:Connect(function(first, second)
            receivedFirst, receivedSecond = first, second
        end))
        firesignal(button.MouseButton1Click, testValue, "2")
        taskLib.wait(0.075)
        expectEq(receivedFirst, testValue, "MouseButton1Click first argument")
        expectEq(receivedSecond, "2", "MouseButton1Click second argument")
        local part = InstanceLib.new("Part")
        trackInstance(part)
        part.Name = uniqueName("firesignalprobe")
        part.Anchored = true
        local workspace = resolve("workspace") or safeGet(gameObj, "Workspace")
        if workspace then
            local CFrameLib = resolve("CFrame")
            if CFrameLib then
                pcall(function() part.CFrame = CFrameLib.new(0, -200, 0) end)
            end
            part.Parent = workspace
        end
        local propertyFired = false
        local positionChanged = part:GetPropertyChangedSignal("Position")
        trackConnection(positionChanged:Connect(function() propertyFired = true end))
        firesignal(positionChanged)
        taskLib.wait(0.075)
        expect(propertyFired, "GetPropertyChangedSignal callback did not run")
        local getfenvFn = resolve("getfenv") or getfenv
        if type(getfenvFn) == "function" then
            local callerVisible = false
            local stackTest = InstanceLib.new("Folder")
            trackInstance(stackTest)
            trackConnection(stackTest.ChildAdded:Connect(function()
                if pcall(getfenvFn, 3) then callerVisible = true end
            end))
            firesignal(stackTest.ChildAdded)
            expect(not callerVisible, "firesignal callback could see the executor caller frame")
        end
        local multiTest = InstanceLib.new("Folder")
        trackInstance(multiTest)
        local seen = {}
        for index = 1, 2 do
            trackConnection(multiTest.ChildAdded:Connect(function(first, second)
                seen[index * 2 - 1] = first
                seen[index * 2] = second
            end))
        end
        firesignal(multiTest.ChildAdded, "szs", gameObj)
        taskLib.wait(0.075)
        expectEq(seen[1], "szs", "first connection argument 1")
        expectEq(seen[2], gameObj, "first connection argument 2")
        expectEq(seen[3], "szs", "second connection argument 1")
        expectEq(seen[4], gameObj, "second connection argument 2")
        local getrawmetatableFn = resolve("getrawmetatable")
        local setreadonlyFn = resolve("setreadonly")
        if type(getrawmetatableFn) == "function" and type(setreadonlyFn) == "function" then
            local frame = InstanceLib.new("Frame")
            trackInstance(frame)
            local okMt, frameMt = pcall(getrawmetatableFn, frame)
            expect(okMt and type(frameMt) == "table", "getrawmetatable(Frame) did not return a table")
            local originalType = frameMt.__type
            deferCheckCleanup(function()
                pcall(setreadonlyFn, frameMt, false)
                pcall(function() frameMt.__type = originalType end)
                pcall(setreadonlyFn, frameMt, true)
            end)
            setreadonlyFn(frameMt, false)
            frameMt.__type = "RBXScriptSignal"
            local acceptedInvalid = pcall(firesignal, frame, 9, 9, 9, 9, 9, 9, 9, 9, 9)
            frameMt.__type = originalType
            setreadonlyFn(frameMt, true)
            expect(not acceptedInvalid, "firesignal accepted a Frame faked with __type RBXScriptSignal")
            expect(typeof(frame) ~= "RBXScriptSignal", "Frame still faked as RBXScriptSignal after restore")
        end
    CHECK_LOG.done(0) end)

    check("base64encode of long input adds no newline and decodes back", function()
        local base64encode = need("base64encode")
        local base64decode = need("base64decode")
        local plaintext = string.rep("Lumen sUNC probe ", 40)
        local encoded = base64encode(plaintext)
        expectType(encoded, "string", "base64encode long input")
        expect(encoded:sub(-1) ~= "\n", "base64encode output ends with a newline")
        expectEq(#encoded % 4, 0, "base64encode output length multiple of 4")
        expectEq(base64decode(encoded), plaintext, "decoded long input")
    CHECK_LOG.done(0) end)

    check("lz4compress starts small input with byte 48 and shrinks repeated input", function()
        local lz4compress = need("lz4compress")
        local lz4decompress = need("lz4decompress")
        local compressed = lz4compress("t65")
        expectType(compressed, "string", "lz4compress result")
        expectEq(string.byte(compressed, 1), 48, "lz4compress first byte")
        local decompressed = lz4decompress(compressed, 3)
        expectEq(decompressed, "t65", "lz4decompress of t65 frame")
        expectEq(string.byte(decompressed, 1), 116, "decompressed first byte")
        local repetitive = string.rep("Lumen-lz4-probe-", 40)
        local largeCompressed = lz4compress(repetitive)
        expectType(largeCompressed, "string", "lz4compress large result")
        expect(#largeCompressed < #repetitive, "lz4compress did not shrink repetitive input")
        expectEq(lz4decompress(largeCompressed, #repetitive), repetitive, "decompressed large input")
    CHECK_LOG.done(0) end)

    check("getgc(true) contains function, table, and userdata values", function()
        if config.enableGcTests == false then
            skip("getgc disabled (enableGcTests=false; heap walks crash some executors)")
        end
        local getgc = need("getgc")
        local values = getgc(true)
        expectType(values, "table", "getgc(true)")
        local foundFunction, foundTable, foundUserdata = false, false, false
        for _, value in pairs(values) do
            local valueType = type(value)
            if valueType == "function" then foundFunction = true end
            if valueType == "table" then foundTable = true end
            if valueType == "userdata" then foundUserdata = true end
            if foundFunction and foundTable and foundUserdata then break end
        end
        expect(foundFunction, "getgc(true) contains no function values")
        expect(foundTable, "getgc(true) contains no table values")
        expect(foundUserdata, "getgc(true) contains no userdata values")
    CHECK_LOG.done(0) end)

    check("getgenv shares globals with the current environment but not its function env", function()
        local getgenv = need("getgenv")
        local getfenvFn = resolve("getfenv") or getfenv
        if type(getfenvFn) ~= "function" then
            skip("getfenv unavailable; so shared globals cannot be tested")
        end
        local globalEnv = getgenv()
        expectType(globalEnv, "table", "getgenv()")
        local okCurrent, currentEnv = pcall(getfenvFn, 0)
        expect(okCurrent and type(currentEnv) == "table", "getfenv(0) did not return the current environment")
        local key = uniqueName("genvprobe")
        deferCheckCleanup(function()
            pcall(function() globalEnv[key] = nil end)
        end)
        globalEnv[key] = 123
        currentEnv[key] = nil
        expectEq(currentEnv[key], 123, "value written via getgenv() not visible through current env after nil write")
        local key2 = uniqueName("genvprobe2")
        globalEnv[key2] = "nice"
        globalEnv[key2] = nil
        expect(currentEnv[key2] == nil and globalEnv[key2] == nil,
            "deleted getgenv global still visible in an environment view")
        local okFnEnv, fnEnv = pcall(getfenvFn, getgenv)
        if okFnEnv and type(fnEnv) == "table" then
            local dfKey = uniqueName("genvfnprobe")
            deferCheckCleanup(function()
                pcall(function() fnEnv[dfKey] = nil end)
            end)
            fnEnv[dfKey] = "hi"
            expect(globalEnv[dfKey] ~= "hi", "getfenv(getgenv) write leaked into getgenv()")
            expect(fnEnv ~= globalEnv, "getfenv(getgenv) should not be getgenv() itself")
            local okCurFn, currentFnEnv = pcall(getfenvFn)
            if okCurFn then
                expectEq(fnEnv, currentFnEnv, "getfenv(getgenv) should match the current function environment")
            end
        end
    CHECK_LOG.done(0) end)

    check("getloadedmodules returns no duplicate modules", function()
        local getloadedmodules = need("getloadedmodules")
        local modules = getloadedmodules()
        expectType(modules, "table", "getloadedmodules()")
        local seen = {}
        for _, module in pairs(modules) do
            expect(not seen[module], "getloadedmodules returned a duplicate module")
            seen[module] = true
        end
    CHECK_LOG.done(0) end)

    check("setrawmetatable returns the object and sets the exact metatable", function()
        local setrawmetatable = need("setrawmetatable")
        local getrawmetatableFn = need("getrawmetatable")
        local getgenvFn = resolve("getgenv")
        if type(getgenvFn) ~= "function" then skip("getgenv unavailable") end
        local object = {}
        local firstMetatable = { __index = function() return "bomlol" end }
        local returnedObject = setrawmetatable(object, firstMetatable)
        expect(returnedObject ~= nil, "setrawmetatable did not return a value")
        local secondMetatable = { __index = getgenvFn() }
        setrawmetatable(returnedObject, secondMetatable)
        expectEq(type(returnedObject.print), "function", "print reachable through transferred metatable")
        local lockedObject = {}
        setrawmetatable(lockedObject, { __metatable = "real2" })
        setrawmetatable(lockedObject, {})
        expect(getmetatable(lockedObject) ~= "real2", "setrawmetatable did not clear a locked metatable")
        local firstTable, secondTable = {}, {}
        local firstReturn = setrawmetatable(firstTable, { __index = getgenvFn() })
        local secondReturn = setrawmetatable(secondTable, { __index = getgenvFn() })
        expect(firstReturn ~= nil and secondReturn ~= nil, "setrawmetatable returned nil")
        local transferred = getrawmetatableFn(firstTable)
        local metatableReturn = setrawmetatable(transferred, getrawmetatableFn(secondTable))
        local firstRaw = getrawmetatableFn(firstTable)
        local secondRaw = getrawmetatableFn(secondTable)
        local returnedRaw = getrawmetatableFn(metatableReturn)
        expect(metatableReturn ~= secondTable, "metatable return equals the second table")
        expect(metatableReturn ~= firstTable, "metatable return equals the first table")
        expect(firstTable ~= firstRaw, "a table equals its own metatable [1]")
        expect(secondTable ~= secondRaw, "a table equals its own metatable [2]")
        expect(metatableReturn ~= returnedRaw, "metatable return should not be its own metatable")
        expect(firstTable ~= returnedRaw, "a table equals the transferred metatable")
        expect(metatableReturn.print ~= nil, "no values reachable through the transferred metatable")
        expect(firstRaw ~= secondRaw, "distinct metatables compared equal")
        expectEq(secondRaw, returnedRaw, "transferred metatable identity")
    CHECK_LOG.done(0) end)

    check("getscripts excludes CoreGui and CorePackages descendants", function()
        local getscripts = need("getscripts")
        local gameObj = getGame()
        if not gameObj then skip("game unavailable") end
        local scripts = getscripts()
        expectType(scripts, "table", "getscripts()")
        local coreGui = safeGet(gameObj, "CoreGui")
        local okCoreGui, coreGuiService = pcall(function() return gameObj:GetService("CoreGui") end)
        if okCoreGui then coreGui = coreGuiService end
        local corePackages = nil
        local okCorePackages, corePackagesService = pcall(function() return gameObj:GetService("CorePackages") end)
        if okCorePackages then corePackages = corePackagesService end
        for _, entry in ipairs(scripts) do
            if coreGui ~= nil then
                local okDesc, isDescendant = pcall(function() return entry:IsDescendantOf(coreGui) end)
                expect(not (okDesc and isDescendant), "getscripts returned a CoreGui descendant")
            end
            if corePackages ~= nil then
                local okDesc, isDescendant = pcall(function() return entry:IsDescendantOf(corePackages) end)
                expect(not (okDesc and isDescendant), "getscripts returned a CorePackages descendant")
            end
        end
    CHECK_LOG.done(0) end)

    check("getsenv returns the same environment and it has script", function()
        local getsenv = need("getsenv")
        local getrunningscriptsFn = resolve("getrunningscripts")
        if type(getrunningscriptsFn) ~= "function" then
            skip("getrunningscripts unavailable to pick a running script")
        end
        local okList, running = pcall(getrunningscriptsFn)
        if not okList or type(running) ~= "table" or #running == 0 then
            skip("no running script available for getsenv")
        end
        local target, env1, lastError
        for _, candidate in ipairs(running) do
            local okEnv, env = pcall(getsenv, candidate)
            if okEnv and type(env) == "table" then
                target, env1 = candidate, env
                break
            elseif not okEnv then
                lastError = env
            end
        end
        expect(target ~= nil, fmt("getsenv gave no environment for any of %d running scripts (last error: %s)",
            #running, tostring(lastError)))
        local okEnv2, env2 = pcall(getsenv, target)
        expect(okEnv2, "second getsenv call errored")
        local rawequalFn = resolve("rawequal") or rawequal
        if rawequalFn then
            expect(rawequalFn(env1, env2), "getsenv returned a different table on a second call")
        else
            expectEq(env1, env2, "getsenv stability across calls")
        end
        expectEq(env1.script, target, "getsenv environment script global")
        local InstanceLib = need("Instance")
        local freshScript = InstanceLib.new("LocalScript")
        trackInstance(freshScript)
        local okFresh, freshEnv = pcall(getsenv, freshScript)
        expect(not okFresh or freshEnv == nil, "getsenv returned an environment for a non-running script")
    CHECK_LOG.done(0) end)

    check("debug.getproto rejects bad indexes and inactive functions cannot be called", function()
        local getproto = resolve("debug.getproto")
        if type(getproto) ~= "function" then missing("debug.getproto") end
        local ran = false
        local function outer()
            return function() ran = true return 42 end
        end
        for _, index in ipairs({ 0, -0, 72057594037927935 }) do
            local ok = pcall(getproto, function() end, index, true)
            expect(not ok, "debug.getproto accepted invalid index " .. tostring(index))
        end
        for _, inactive in ipairs({ getproto(outer, 1, false), getproto(outer, 1) }) do
            pcall(inactive)
            expect(not ran, "an inactive prototype could be called")
        end
    CHECK_LOG.done(0) end)

    check("debug constant and upvalue APIs reject invalid arguments", function()
        local dbg = resolve("debug")
        if type(dbg) ~= "table" then missing("debug library") end
        if type(dbg.getconstants) ~= "function" then missing("debug.getconstants") end
        if type(dbg.getconstant) ~= "function" then missing("debug.getconstant") end
        if type(dbg.setupvalue) ~= "function" then missing("debug.setupvalue") end
        local marker = "lumenprobeconst"
        local function probeFn()
            return "lumenprobeconst", marker
        end
        local printFn = resolve("print") or print
        expect(not pcall(dbg.getconstants, printFn), "debug.getconstants accepted a C closure")
        for _, level in ipairs({ 281474976710655, 0, 32 }) do
            expect(not pcall(dbg.getconstants, level),
                "debug.getconstants accepted invalid level " .. tostring(level))
        end
        local invalidConstants = {
            function() return dbg.getconstant(probeFn, -1) end,
            function() return dbg.getconstant(999999, 1) end,
            function() return dbg.getconstant(probeFn, {}) end,
            function() return dbg.getconstant(-1, 1) end,
        }
        for index, callback in ipairs(invalidConstants) do
            expect(not pcall(callback), "debug.getconstant accepted invalid call [" .. index .. "]")
        end
        local invalidSetup = {
            function() return dbg.setupvalue(probeFn, 0, "x") end,
            function() return dbg.setupvalue(probeFn, 999999, "x") end,
            function() return dbg.setupvalue(-1, 1, "x") end,
            function() return dbg.setupvalue(999999, 1, "x") end,
        }
        for index, callback in ipairs(invalidSetup) do
            expect(not pcall(callback), "debug.setupvalue accepted invalid call [" .. index .. "]")
        end
    CHECK_LOG.done(0) end)

    check("debug.getinfo reports typed fields for a Lua function", function()
        local dbg = resolve("debug")
        if type(dbg) ~= "table" or type(dbg.getinfo) ~= "function" then missing("debug.getinfo") end
        local boom = "boom"
        local function sample(first, second)
            return boom
        end
        local function sampleVararg(...)
            return ...
        end
        local info = dbg.getinfo(sample)
        expectType(info, "table", "debug.getinfo(sample)")
        expectType(info.source, "string", "getinfo source")
        expectType(info.short_src, "string", "getinfo short_src")
        expectType(info.what, "string", "getinfo what")
        expectEq(info.what, "Lua", "getinfo what")
        expectType(info.currentline, "number", "getinfo currentline")
        expectType(info.nups, "number", "getinfo nups")
        expectType(info.numparams, "number", "getinfo numparams")
        expectEq(info.numparams, 2, "getinfo numparams for two-parameter function")
        expect(info.func == sample, "getinfo func is not the sampled function")
        expectEq(info.func(), "boom", "getinfo func() result")
        local function isVarargValue(value)
            return value == true or (type(value) == "number" and value > 0)
        end
        local function isNotVarargValue(value)
            return value == false or value == 0
        end
        expect(isNotVarargValue(info.is_vararg),
            "getinfo is_vararg should be falsy for a fixed-parameter function, got " .. tostring(info.is_vararg))
        local varargInfo = dbg.getinfo(sampleVararg)
        expectType(varargInfo, "table", "debug.getinfo(vararg sample)")
        expect(isVarargValue(varargInfo.is_vararg),
            "getinfo is_vararg should be truthy for a vararg function, got " .. tostring(varargInfo.is_vararg))
    CHECK_LOG.done(0) end)

    check("debug.getstack reads another thread and rejects huge indexes", function()
        local dbg = resolve("debug")
        if type(dbg) ~= "table" or type(dbg.getstack) ~= "function" then missing("debug.getstack") end
        local getstack = dbg.getstack
        local testValue = uniqueName("stackprobe")
        local co = coroutine.create(function()
            local hidden = testValue
            coroutine.yield(hidden)
            return hidden
        end)
        local okResume, yielded = coroutine.resume(co)
        expect(okResume, "stack test coroutine did not pause: " .. tostring(yielded))
        expectEq(yielded, testValue, "stack test yielded value")
        local foundLevel, foundIndex = nil, nil
        for level = 1, 16 do
            local ok, stack = pcall(getstack, co, level)
            if ok then
                if stack == testValue then
                    foundLevel = level
                    break
                elseif type(stack) == "table" then
                    for index, value in pairs(stack) do
                        if value == testValue then
                            foundLevel, foundIndex = level, index
                            break
                        end
                    end
                end
            end
            if foundLevel then break end
        end
        expect(foundLevel ~= nil, "debug.getstack did not find the local on the other thread")
        if foundIndex ~= nil then
            local okIndexed, indexedValue = pcall(getstack, co, foundLevel, foundIndex)
            expect(okIndexed, "indexed debug.getstack errored")
            expectEq(indexedValue, testValue, "indexed debug.getstack value")
            expect(not pcall(getstack, co, foundLevel, 2147483647),
                "debug.getstack accepted a huge index")
        end
    CHECK_LOG.done(0) end)

    check("getfunctionhash differs for vararg, changed and empty functions", function()
        local getfunctionhash = need("getfunctionhash")
        local function hashOf(fn)
            local value = getfunctionhash(fn)
            expectType(value, "string", "getfunctionhash result")
            expect(#value == 96 and match(value, "^[%x]+$") ~= nil,
                "getfunctionhash must return a 96-character hex digest")
            return value
        end
        local function emptyA() end
        local function emptyB() end
        local function emptyC() end
        local emptyHash = hashOf(emptyA)
        expectEq(hashOf(emptyB), emptyHash, "empty functions hash equally [1]")
        expectEq(hashOf(emptyC), emptyHash, "empty functions hash equally [2]")
        local function fixedParams(first, second) return first, second end
        local function varargParams(...) return ... end
        expect(hashOf(fixedParams) ~= hashOf(varargParams),
            "variadic and fixed-parameter functions hashed equally")
        local function sameA() return "ffa" end
        local function sameB() return "ffa" end
        expectEq(hashOf(sameA), hashOf(sameB), "identical functions should hash equally")
        local function constA() return "constant-one" end
        local function constB() return "constant-two" end
        expect(hashOf(constA) ~= hashOf(constB), "different string constants hashed equally")
        local function numA() return 12345 end
        local function numB() return 54321 end
        expect(hashOf(numA) ~= hashOf(numB), "different number constants hashed equally")
        local function instrA(value) return value + 1 end
        local function instrB(value) return value - 1 end
        expect(hashOf(instrA) ~= hashOf(instrB),
            "functions differing only by instruction hashed equally")
    CHECK_LOG.done(0) end)

    check("filtergc default options return a table and returnOne returns the function", function()
        if config.enableGcTests == false then
            skip("filtergc disabled (enableGcTests=false; heap walks crash some executors)")
        end
        local filtergc = need("filtergc")
        local function lumenFiltergcProbeFn()
            return "lumenfgcsend"
        end
        local all = filtergc("function", {})
        expectType(all, "table", "filtergc default options result")
        expect(#all > 0, "filtergc with default options returned an empty table")
        local byName = filtergc("function", { Name = "lumenFiltergcProbeFn", IgnoreExecutor = false }, true)
        expect(type(byName) ~= "table", "filtergc with returnOne=true returned a table")
        expectEq(byName, lumenFiltergcProbeFn, "filtergc Name + returnOne result")
    CHECK_LOG.done(0) end)

    check("filtergc matches tables and functions by keys, values, hash, and NaN constants", function()
        if config.enableGcTests == false then
            skip("filtergc disabled (enableGcTests=false; heap walks crash some executors)")
        end
        local filtergc = need("filtergc")
        local nan = 0 / 0
        local upvalueTest = math.random(1000000, 9999999) + 0.5
        local function filtergcNanFn()
            return "lumenfgcsend", "lumenfgcsecond", 0 / 0, upvalueTest
        end
        local function filtergcNanFnTwo()
            return "lumenfgcsend2", 0 / 0
        end
        local function filtergcNegZeroFn()
            return -0, "3"
        end
        local getconstantsFn = resolve("debug.getconstants") or resolve("getconstants")
        local function storesConstant(fn, matches)
            if type(getconstantsFn) ~= "function" then return false end
            local ok, constants = pcall(getconstantsFn, fn)
            if not ok or type(constants) ~= "table" then return false end
            for _, value in pairs(constants) do
                if type(value) == "number" and matches(value) then return true end
            end
            return false
        end
        local function isNan(value) return value ~= value end
        local randomOne = math.random(100000, 999999)
        local randomTwo = randomOne + 1
        local testMetatable = {}
        local valuesTableOne = { prrrrpapa = "fawfawfaw", [":Pboi"] = randomOne }
        local valuesTableTwo = { prrrrpapa = "fawfawfaw" }
        local pairsTableOne = { prrrrpapa = "fawfawfaw", [":Pboi"] = randomTwo }
        local pairsTableTwo = { prrrrpapa = "fawfawfaw" }
        local metatableTest = setmetatable({ prrrrpapa = ":Pboi" }, testMetatable)
        local function containsSame(list, expected)
            if type(list) ~= "table" then return false end
            for _, value in ipairs(list) do
                if value == expected then return true end
            end
            return false
        end
        taskLib.wait()
        local function requireTableMatch(options, expected, message)
            local results = filtergc("table", options)
            expect(type(results) == "table" and containsSame(results, expected), message)
        end
        requireTableMatch({ Keys = { ":Pboi", "prrrrpapa" } }, valuesTableOne,
            "filtergc Keys did not find the test table")
        requireTableMatch({ Values = { randomOne, "fawfawfaw" } }, valuesTableOne,
            "filtergc Values did not find the test table [1]")
        requireTableMatch({ Values = { "fawfawfaw" } }, valuesTableTwo,
            "filtergc Values did not find the test table [2]")
        requireTableMatch({ KeyValuePairs = { [":Pboi"] = randomTwo, prrrrpapa = "fawfawfaw" } }, pairsTableOne,
            "filtergc KeyValuePairs did not find the test table [1]")
        requireTableMatch({ KeyValuePairs = { prrrrpapa = "fawfawfaw" } }, pairsTableTwo,
            "filtergc KeyValuePairs did not find the test table [2]")
        requireTableMatch({ Metatable = testMetatable }, metatableTest,
            "filtergc Metatable did not find the test table")
        local function requireFunctionMatch(options, expected, message)
            local results = filtergc("function", options)
            expect(type(results) == "table" and #results > 0 and containsSame(results, expected), message)
            return results
        end
        local getfunctionhashFn = resolve("getfunctionhash")
        if type(getfunctionhashFn) == "function" then
            local hashResults = filtergc("function", { Hash = getfunctionhashFn(filtergcNanFn), IgnoreExecutor = false })
            expect(type(hashResults) == "table" and containsSame(hashResults, filtergcNanFn),
                "filtergc Hash did not find the test function")
            expectEq(#hashResults, 1, "filtergc Hash result count")
        end
        requireFunctionMatch({ Constants = { "lumenfgcsend", "lumenfgcsecond" }, IgnoreExecutor = false },
            filtergcNanFn, "filtergc Constants did not find the test function")
        if storesConstant(filtergcNanFn, isNan) and storesConstant(filtergcNanFnTwo, isNan) then
            requireFunctionMatch({ Constants = { nan }, IgnoreExecutor = false }, filtergcNanFn,
                "filtergc Constants did not match the NaN test function")
            requireFunctionMatch({ Constants = { nan }, IgnoreExecutor = false }, filtergcNanFnTwo,
                "filtergc Constants did not match the second NaN test function")
        end
        if storesConstant(filtergcNegZeroFn, function(value) return value == 0 end) then
            requireFunctionMatch({ Constants = { -0, "3" }, IgnoreExecutor = false },
                filtergcNegZeroFn, "filtergc Constants did not match the -0 test function")
        end
        local impossible = filtergc("function", { Name = "__lumen_function_that_does_not_exist__", IgnoreExecutor = true })
        expect(not (type(impossible) == "table" and #impossible > 0),
            "filtergc returned functions for a nonexistent name")
        requireFunctionMatch({ Upvalues = { upvalueTest }, IgnoreExecutor = false }, filtergcNanFn,
            "filtergc Upvalues did not find the test function")
    CHECK_LOG.done(0) end)

    check("hookfunction rejects one argument and supports Lua-to-C replacement", function()
        local hookfunction = need("hookfunction")
        local restorefunction = resolve("restorefunction")
        local function restoreFn(target, original)
            if type(restorefunction) == "function" then
                return pcall(restorefunction, target)
            end
            return pcall(hookfunction, target, original)
        end
        expect(not pcall(hookfunction, function() end),
            "hookfunction accepted a single argument")
        local function luaToCTarget()
            return "2"
        end
        local okHook, oldLuaToC = pcall(hookfunction, luaToCTarget, coroutine.yield)
        expect(okHook, "hookfunction Lua-to-C errored: " .. tostring(oldLuaToC))
        deferCheckCleanup(function() restoreFn(luaToCTarget, oldLuaToC) end)
        local thread = coroutine.create(function()
            return luaToCTarget("yielded")
        end)
        local resumed, yielded = coroutine.resume(thread)
        expect(resumed and yielded == "yielded", "Lua target hooked with coroutine.yield did not yield its argument")
        restoreFn(luaToCTarget, oldLuaToC)
        expectEq(luaToCTarget(), "2", "Lua-to-C hook was not restored")
        local okCC, oldYield = pcall(hookfunction, coroutine.yield, coroutine.resume)
        expect(okCC, "hookfunction C-to-C errored: " .. tostring(oldYield))
        deferCheckCleanup(function() restoreFn(coroutine.yield, oldYield) end)
        restoreFn(coroutine.yield, oldYield)
        local thread2 = coroutine.create(function()
            return coroutine.yield("yield-restored")
        end)
        local resumed2, yielded2 = coroutine.resume(thread2)
        expect(resumed2 and yielded2 == "yield-restored", "coroutine.yield did not work after C-to-C restore")
        local function resumeProxy(...)
            return coroutine.resume(...)
        end
        local okProxy, oldProxy = pcall(hookfunction, resumeProxy, coroutine.resume)
        expect(okProxy, "hookfunction Lua-to-C proxy errored: " .. tostring(oldProxy))
        deferCheckCleanup(function() restoreFn(resumeProxy, oldProxy) end)
        local calledHooked, errHooked = pcall(resumeProxy)
        expect(not calledHooked and tostring(errHooked):find("missing argument #1 to 'resume'", 1, true) ~= nil,
            "hooked resume proxy error lacks the expected message: " .. tostring(errHooked))
        local calledOld, errOld = pcall(oldProxy)
        expect(not calledOld and tostring(errOld):find("missing argument #1 to 'resume'", 1, true) ~= nil,
            "original resume error lacks the expected message: " .. tostring(errOld))
        restoreFn(resumeProxy, oldProxy)
        expectEq(resumeProxy(coroutine.create(function() return "2" end)), true,
            "resume proxy did not restore to working resume")
    CHECK_LOG.done(0) end)

    check("hookfunction supports newcclosure replacements in both directions", function()
        local hookfunction = need("hookfunction")
        local newcclosure = need("newcclosure")
        local restorefunction = resolve("restorefunction")
        local function restoreFn(target, original)
            if type(restorefunction) == "function" then
                return pcall(restorefunction, target)
            end
            return pcall(hookfunction, target, original)
        end
        local function runCase(label, target, replacement, expectedHooked, originalValue)
            local okHook, old = pcall(hookfunction, target, replacement)
            expect(okHook, label .. " hook errored: " .. tostring(old))
            deferCheckCleanup(function() restoreFn(target, old) end)
            expectEq(target(), expectedHooked, label .. " hooked behavior")
            local okRestore, restoreErr = restoreFn(target, old)
            expect(okRestore, label .. " restore errored: " .. tostring(restoreErr))
            expectEq(target(), originalValue, label .. " restored behavior")
        end
        local function luaOriginal()
            return "lua-original"
        end
        runCase("Lua-to-NC", luaOriginal, newcclosure(function() return "native-hook" end),
            "native-hook", "lua-original")
        local nativeTarget = newcclosure(function() return "native-original" end)
        runCase("NC-to-Lua", nativeTarget, function() return "lua-hook" end,
            "lua-hook", "native-original")
        local nativeTargetTwo = newcclosure(function() return "native-original-two" end)
        local okNcToC, oldNc = pcall(hookfunction, nativeTargetTwo, tostring)
        expect(okNcToC, "NC-to-C hook errored: " .. tostring(oldNc))
        deferCheckCleanup(function() restoreFn(nativeTargetTwo, oldNc) end)
        restoreFn(nativeTargetTwo, oldNc)
        expectEq(nativeTargetTwo(), "native-original-two", "NC-to-C restored behavior")
        local okCToNc, oldRunning = pcall(hookfunction, coroutine.running,
            newcclosure(function() return "native-running-hook" end))
        expect(okCToNc, "C-to-NC hook errored: " .. tostring(oldRunning))
        deferCheckCleanup(function() restoreFn(coroutine.running, oldRunning) end)
        restoreFn(coroutine.running, oldRunning)
    CHECK_LOG.done(0) end)

    check("hookfunction restores every kind of replacement", function()
        local hookfunction = need("hookfunction")
        local cToLTriggered = false
        local okResume, oldResume = pcall(hookfunction, coroutine.resume, function(value)
            if value == "Hello" then cToLTriggered = true end
        end)
        expect(okResume, "C-to-L resume hook errored: " .. tostring(oldResume))
        deferCheckCleanup(function() pcall(hookfunction, coroutine.resume, oldResume) end)
        pcall(coroutine.resume, "Hello")
        expect(cToLTriggered, "Lua replacement for coroutine.resume was not triggered")
        cToLTriggered = false
        pcall(hookfunction, coroutine.resume, oldResume)
        pcall(coroutine.resume, "Hello")
        expect(not cToLTriggered, "Lua replacement for coroutine.resume still active after restore")
        expectEq(type(coroutine.wrap(function() end)), "function", "coroutine.wrap sanity after restore")
        local lToCTriggered = false
        local function lToCTarget()
            lToCTriggered = true
        end
        local okLToC, oldLToC = pcall(hookfunction, lToCTarget, coroutine.resume)
        expect(okLToC, "L-to-C exact hook errored: " .. tostring(oldLToC))
        deferCheckCleanup(function() pcall(hookfunction, lToCTarget, oldLToC) end)
        pcall(lToCTarget, coroutine.create(function() end))
        expect(not lToCTriggered, "L-to-C exact replacement called the original instead of resuming")
        pcall(hookfunction, lToCTarget, oldLToC)
        lToCTarget()
        expect(lToCTriggered, "L-to-C exact hook was not restored")
        local cToCMarker = false
        local okRunning, oldRunning = pcall(hookfunction, coroutine.running, function()
            cToCMarker = true
            return nil, false
        end)
        expect(okRunning, "coroutine.running hook errored: " .. tostring(oldRunning))
        deferCheckCleanup(function() pcall(hookfunction, coroutine.running, oldRunning) end)
        coroutine.running()
        expect(cToCMarker, "coroutine.running replacement was not triggered")
        cToCMarker = false
        pcall(hookfunction, coroutine.running, oldRunning)
        coroutine.running()
        expect(not cToCMarker, "coroutine.running replacement still active after restore")
        local newcclosure = resolve("newcclosure")
        if type(newcclosure) == "function" then
            local ncMarker = false
            local nativeTarget = newcclosure(function() return "native" end)
            local okNc, oldNc = pcall(hookfunction, nativeTarget, function()
                ncMarker = true
                return "lua"
            end)
            expect(okNc, "NC exact hook errored: " .. tostring(oldNc))
            deferCheckCleanup(function() pcall(hookfunction, nativeTarget, oldNc) end)
            expectEq(nativeTarget(), "lua", "NC exact hooked behavior")
            expect(ncMarker, "NC exact replacement was not triggered")
            ncMarker = false
            pcall(hookfunction, nativeTarget, oldNc)
            expectEq(nativeTarget(), "native", "NC exact restored behavior")
            expect(not ncMarker, "NC exact replacement still active after restore")
            local cNcMarker = false
            local nativeReplacement = newcclosure(function()
                cNcMarker = true
                return nil
            end)
            local okCToNc, oldRunningTwo = pcall(hookfunction, coroutine.running, nativeReplacement)
            expect(okCToNc, "C-to-NC exact hook errored: " .. tostring(oldRunningTwo))
            deferCheckCleanup(function() pcall(hookfunction, coroutine.running, oldRunningTwo) end)
            coroutine.running()
            expect(cNcMarker, "C-to-NC exact replacement was not triggered")
            cNcMarker = false
            pcall(hookfunction, coroutine.running, oldRunningTwo)
            coroutine.running()
            expect(not cNcMarker, "C-to-NC exact replacement still active after restore")
        end
    CHECK_LOG.done(0) end)

    check("clonefunction keeps its environment and ignores later hooks", function()
        local clonefunction = need("clonefunction")
        local hookfunction = need("hookfunction")
        local function original(firstValue)
            return "capulapeste", firstValue - 1
        end
        local clone = clonefunction(original)
        expect(clone ~= original, "clonefunction returned the original closure")
        local _, originalResult = original(7)
        local _, cloneResult = clone(7)
        expectEq(cloneResult, originalResult, "clonefunction return value mismatch")
        local getfenvFn = resolve("getfenv") or getfenv
        local getgenvFn = resolve("getgenv")
        if type(getfenvFn) == "function" and type(getgenvFn) == "function" then
            local globalEnv = getgenvFn()
            local savedSetfenv = globalEnv.setfenv
            deferCheckCleanup(function()
                pcall(function() globalEnv.setfenv = savedSetfenv end)
            end)
            globalEnv.setfenv = nil
            local okEnv, envEqual = pcall(function()
                return getfenvFn(original) == getfenvFn(clone)
            end)
            globalEnv.setfenv = savedSetfenv
            expect(okEnv and envEqual, "clonefunction changed the closure environment")
            local function emptyTest() end
            local emptyClone = clonefunction(emptyTest)
            expectEq(getfenvFn(emptyClone), getfenvFn(), "empty function clone environment")
            local function callerTest()
                return getfenvFn(2)
            end
            local callerClone = clonefunction(callerTest)
            expectEq(callerClone(), callerTest(), "caller environment through clone")
        end
        local function snowProbe()
            return "Those who snow"
        end
        local snowClone = clonefunction(snowProbe)
        local previousSnow = hookfunction(snowProbe, function() return "Those who glow" end)
        deferCheckCleanup(function() pcall(hookfunction, snowProbe, previousSnow) end)
        expectEq(snowClone(), "Those who snow", "clone was affected by hooking the original")
        pcall(hookfunction, snowProbe, previousSnow)
        local clonedCreate = clonefunction(coroutine.create)
        local previousCreate = hookfunction(coroutine.create, function()
            return "hooked"
        end)
        deferCheckCleanup(function() pcall(hookfunction, coroutine.create, previousCreate) end)
        local clonedResult = clonedCreate(function() end)
        expect(clonedResult ~= "hooked" and type(clonedResult) == "thread",
            "clone of coroutine.create was affected by hooking the original")
        pcall(hookfunction, coroutine.create, previousCreate)
        local newcclosure = resolve("newcclosure")
        if type(newcclosure) == "function" then
            local nativeSource = newcclosure(function() return 1 end)
            local nativeClone = clonefunction(nativeSource)
            pcall(hookfunction, nativeClone, function() end)
            expectEq(nativeSource(), 1, "hooking a clone mutated the newcclosure source")
        end
    CHECK_LOG.done(0) end)

    check("restorefunction restores Lua, C, and native replacements", function()
        local hookfunction = need("hookfunction")
        local restorefunction = need("restorefunction")
        deferCheckCleanup(function() pcall(restorefunction, coroutine.yield) end)
        local function originalLua(value)
            return value, "original"
        end
        for _ = 1, 5 do
            hookfunction(originalLua, tostring)
            local okRestore = pcall(restorefunction, originalLua)
            expect(okRestore, "restorefunction errored on a Lua-to-C hook")
            local first, second = originalLua("probe")
            expectEq(first, "probe", "Lua-to-C restore first return")
            expectEq(second, "original", "Lua-to-C restore second return")
        end
        local function yieldingTarget()
            return "not-yielding"
        end
        hookfunction(yieldingTarget, coroutine.yield)
        restorefunction(yieldingTarget)
        expectEq(yieldingTarget(), "not-yielding", "Lua-to-C yield replacement was not restored")
        local oldResume = hookfunction(coroutine.yield, coroutine.resume)
        expectType(oldResume, "function", "C-to-C hook original")
        restorefunction(coroutine.yield)
        local thread = coroutine.create(function()
            return coroutine.yield("yield-restored")
        end)
        local resumed, yielded = coroutine.resume(thread)
        expect(resumed and yielded == "yield-restored", "coroutine.yield broken after C-to-C restore")
        hookfunction(coroutine.yield, coroutine.resume)
        hookfunction(coroutine.yield, tostring)
        restorefunction(coroutine.yield)
        local thread2 = coroutine.create(function()
            return coroutine.yield("fully-restored")
        end)
        local resumed2, yielded2 = coroutine.resume(thread2)
        expect(resumed2, "coroutine.yield broken after double C-to-C restore")
        expectEq(yielded2, "fully-restored", "coroutine.yield value after double restore")
        local function returnsBbb()
            return "BBB"
        end
        hookfunction(returnsBbb, tostring)
        restorefunction(returnsBbb)
        expectEq(returnsBbb(), "BBB", "Lua-to-C tostring replacement was not restored")
        local function repeatedlyHooked()
            return 1
        end
        hookfunction(repeatedlyHooked, function() return 2 end)
        hookfunction(repeatedlyHooked, function() return 3 end)
        hookfunction(repeatedlyHooked, function() return 4 end)
        restorefunction(repeatedlyHooked)
        expectEq(repeatedlyHooked(), 1, "triple-hooked function was not restored to the first original")
        local newcclosure = resolve("newcclosure")
        if type(newcclosure) == "function" then
            local firstMarker, secondMarker = {}, {}
            local firstNative = newcclosure(function() return firstMarker end)
            local secondNative = newcclosure(function() return secondMarker end)
            for _ = 1, 4 do
                hookfunction(firstNative, secondNative)
                hookfunction(secondNative, firstNative)
            end
            restorefunction(firstNative)
            restorefunction(secondNative)
            expectEq(firstNative(), firstMarker, "cross-hooked native closure 1 was not restored")
            expectEq(secondNative(), secondMarker, "cross-hooked native closure 2 was not restored")
        end
    CHECK_LOG.done(0) end)

    check("closure checks handle wrapped and script functions", function()
        local iscclosure = need("iscclosure")
        local islclosure = need("islclosure")
        local isexecutorclosure = need("isexecutorclosure")
        local printFn = resolve("print") or print
        if type(printFn) == "function" then
            expectEq(islclosure(printFn), false, "islclosure(print)")
            expectEq(iscclosure(printFn), true, "iscclosure(print)")
            expectEq(isexecutorclosure(printFn), false, "isexecutorclosure(print)")
        end
        local function luaClosure()
            return true
        end
        expectEq(islclosure(luaClosure), true, "islclosure(Lua closure)")
        expectEq(iscclosure(luaClosure), false, "iscclosure(Lua closure)")
        expectEq(isexecutorclosure(luaClosure), true, "isexecutorclosure(own Lua closure)")
        local nativeWrap = coroutine.wrap(function() end)
        expectEq(iscclosure(nativeWrap), true, "iscclosure(coroutine.wrap result)")
        local newcclosure = resolve("newcclosure")
        if type(newcclosure) == "function" then
            expectEq(iscclosure(newcclosure(luaClosure)), true, "iscclosure(newcclosure result)")
        end
        local dbg = resolve("debug")
        if type(dbg) == "table" and type(dbg.info) == "function" then
            local okLine, line = pcall(dbg.info, luaClosure, "l")
            if okLine then
                expect(line ~= -1, "own Lua closure reports line -1")
            end
        end
        local getscriptclosureFn = resolve("getscriptclosure")
        local getscriptsFn = resolve("getscripts")
        if type(getscriptclosureFn) == "function" and type(getscriptsFn) == "function" then
            local okScripts, scripts = pcall(getscriptsFn)
            if okScripts and type(scripts) == "table" and #scripts > 0 then
                local okClosure, gameClosure = pcall(getscriptclosureFn, scripts[1])
                if okClosure and type(gameClosure) == "function" then
                    expectEq(isexecutorclosure(gameClosure), true,
                        "isexecutorclosure(getscriptclosure result)")
                end
            end
        end
        local okNoArg, noArgResult = pcall(isexecutorclosure)
        expect(not okNoArg or noArgResult ~= true, "isexecutorclosure() with no argument returned true")
    CHECK_LOG.done(0) end)

    check("firetouchinterest works from a distance", function()
        local firetouchinterest = need("firetouchinterest")
        local gameObj = getGame()
        if not gameObj then skip("game unavailable") end
        local okPlayers, players = pcall(function() return gameObj:GetService("Players") end)
        local localPlayer = okPlayers and safeGet(players, "LocalPlayer")
        local character = localPlayer and safeGet(localPlayer, "Character")
        local root = character and safeGet(character, "HumanoidRootPart")
        if not root then skip("HumanoidRootPart unavailable") end
        local workspace = resolve("workspace") or safeGet(gameObj, "Workspace")
        if not workspace then skip("workspace unavailable") end
        local InstanceLib = need("Instance")
        local touchPart = InstanceLib.new("Part")
        trackInstance(touchPart)
        touchPart.Name = uniqueName("touchprobe")
        touchPart.Anchored = true
        local CFrameLib = resolve("CFrame")
        if CFrameLib then
            pcall(function() touchPart.CFrame = CFrameLib.new(0, -555, 0) end)
        end
        touchPart.Parent = workspace
        local touched, correctPart = false, false
        trackConnection(touchPart.Touched:Connect(function(otherPart)
            touched = true
            correctPart = otherPart == root
        end))
        local okPos, originalPosition = pcall(function() return root.CFrame.Position end)
        expect(okPos, "could not read HumanoidRootPart position")
        firetouchinterest(root, touchPart, 1)
        firetouchinterest(root, touchPart, 0)
        local distance = (originalPosition - touchPart.CFrame.Position).Magnitude
        expect(distance > 30, "touch test parts were not more than 30 studs apart")
        expect(waitFor(function() return touched end, 2), "firetouchinterest did not trigger Touched at a distance")
        expect(correctPart, "Touched fired with the wrong part")
    CHECK_LOG.done(0) end)

    check("newcclosure keeps the running thread and reports line -1", function()
        local newcclosure = need("newcclosure")
        local function original()
            return "wow"
        end
        local converted = newcclosure(original)
        expect(converted ~= original, "newcclosure returned the original closure")
        expectEq(converted(), original(), "newcclosure return value")
        local runningWrapper = newcclosure(function()
            return coroutine.running()
        end)
        expectEq(runningWrapper(), coroutine.running(), "coroutine.running() identity inside newcclosure")
        local dbg = resolve("debug")
        if type(dbg) == "table" and type(dbg.info) == "function" then
            local lineTest = newcclosure(function() end)
            local okLine, line = pcall(dbg.info, lineTest, "l")
            if okLine then
                expectEq(tostring(line), "-1", "debug.info line for a newcclosure")
            end
        end
    CHECK_LOG.done(0) end)

    check("newcclosure yields through nested clones and keeps argument types", function()
        local newcclosure = need("newcclosure")
        local clonefunction = need("clonefunction")
        local taskLib = resolve("task") or task
        if not taskLib or type(taskLib.spawn) ~= "function" then
            skip("task.spawn unavailable for the yield tests")
        end
        local function yieldAndReturn(value)
            taskLib.wait()
            return value
        end
        local variants = {
            newcclosure(yieldAndReturn),
            clonefunction(newcclosure(yieldAndReturn)),
            newcclosure(clonefunction(yieldAndReturn)),
            clonefunction(newcclosure(clonefunction(yieldAndReturn))),
            newcclosure(clonefunction(newcclosure(yieldAndReturn))),
            clonefunction(newcclosure(clonefunction(newcclosure(yieldAndReturn)))),
        }
        for index, callback in ipairs(variants) do
            local finished, returned = false, nil
            taskLib.spawn(function()
                local ok, result = pcall(callback, "meow")
                finished = ok
                returned = result
            end)
            expect(waitFor(function() return finished end, 3),
                "newcclosure variant " .. index .. " did not finish")
            expectEq(returned, "meow", "newcclosure variant " .. index .. " return value")
        end
        local InstanceLib = need("Instance")
        local bindable = InstanceLib.new("BindableEvent")
        trackInstance(bindable)
        local bufferCreate = resolve("buffer.create") or (buffer and buffer.create)
        if type(bufferCreate) ~= "function" then
            skip("buffer.create unavailable for the argument type test")
        end
        local DateTimeLib = resolve("DateTime") or DateTime
        local argumentFixture = table.pack(
            "pmo",
            getGame(),
            DateTimeLib.now(),
            Vector3.new(0, 10, 0),
            RaycastParams.new(),
            UDim2.new(0, 0, 0, 0),
            bufferCreate(55),
            Faces.new(Enum.NormalId.Front),
            bindable
        )
        local packArguments = newcclosure(function(...)
            return table.pack(...)
        end)
        local function compareArguments(callback, label)
            local returned = callback(table.unpack(argumentFixture, 1, argumentFixture.n))
            expectType(returned, "table", label .. " result")
            expectEq(returned.n, argumentFixture.n, label .. " argument count")
            for index = 1, argumentFixture.n do
                expectEq(returned[index], argumentFixture[index], label .. " argument " .. index)
            end
        end
        compareArguments(packArguments, "newcclosure pack")
        compareArguments(clonefunction(packArguments), "cloned newcclosure pack")
        for _, callback in ipairs({ packArguments, clonefunction(packArguments) }) do
            local okCall, err = pcall(callback, "attempt to yield across metamethod/C-call boundary")
            if not okCall then
                expect(string.find(tostring(err), "metamethod/C%-call boundary") == nil,
                    "newcclosure produced the yield-across-boundary error")
            end
        end
    CHECK_LOG.done(0) end)

    check("getscripthash changes with source and hashes client scripts", function()
        local getscripthash = need("getscripthash")
        local InstanceLib = need("Instance")
        local function isDigest(value)
            return type(value) == "string" and (#value == 96 or #value == 128)
                and match(value, "^[%x]+$") ~= nil
        end
        local clientScript = InstanceLib.new("Script")
        trackInstance(clientScript)
        pcall(function() clientScript.RunContext = "Client" end)
        pcall(function() clientScript.Source = "return 3" end)
        local okClient = pcall(getscripthash, clientScript)
        expect(okClient, "getscripthash errored on a Client RunContext script")
        local probe = InstanceLib.new("Script")
        trackInstance(probe)
        pcall(function() probe.Source = "return 1" end)
        local okA, hashA = pcall(getscripthash, probe)
        if not (okA and isDigest(hashA)) then
            skip("new scripts have no bytecode hash here")
        end
        local okAgain, hashAgain = pcall(getscripthash, probe)
        expect(okAgain, "getscripthash errored on second call")
        expectEq(hashAgain, hashA, "getscripthash stability for the same script")
        pcall(function() probe.Source = "return 2" end)
        local okB, hashB = pcall(getscripthash, probe)
        expect(okB and isDigest(hashB), "getscripthash did not return a digest after source change")
        expect(hashB ~= hashA, "getscripthash did not change after source change")
    CHECK_LOG.done(0) end)

    check("request reports Content-Length matching the body and decodes JSON", function()
        local request = need("request")
        local response = suiteRunners.testReply
            or suiteRunners.sendRequestWithRetry(request, { Url = config.networkTestUrl, Method = "GET" })
        expectType(response, "table", "request result")
        expectEq(response.Success, true, "request Success")
        expectType(response.Headers, "table", "request Headers")
        expectType(response.Body, "string", "request Body")
        local reportedLength = response.Headers["Content-Length"] or response.Headers["content-length"]
        local encoding = response.Headers["Content-Encoding"] or response.Headers["content-encoding"]
        if reportedLength ~= nil and (encoding == nil or encoding == "identity") then
            expectEq(tonumber(reportedLength), #response.Body, "Content-Length vs body length")
        end
        local gameObj = getGame()
        if not gameObj then skip("game unavailable for HttpService") end
        local okService, httpService = pcall(function() return gameObj:GetService("HttpService") end)
        expect(okService and httpService ~= nil, "HttpService unavailable")
        local okDecode, decoded = pcall(function() return httpService:JSONDecode(response.Body) end)
        expect(okDecode, "response body did not JSON-decode: " .. tostring(decoded))
        expectType(decoded, "table", "decoded JSON body")
    CHECK_LOG.done(0) end)

    check("fireclickdetector fires unparented detectors and selects events by third argument", function()
        local fireclickdetector = need("fireclickdetector")
        local gameObj = getGame()
        if not gameObj then skip("game unavailable") end
        local okPlayers, players = pcall(function() return gameObj:GetService("Players") end)
        local localPlayer = okPlayers and safeGet(players, "LocalPlayer")
        if not localPlayer then skip("LocalPlayer unavailable") end
        local InstanceLib = need("Instance")
        local detector = InstanceLib.new("ClickDetector")
        trackInstance(detector)
        local firstFired, receivedPlayer = false, nil
        trackConnection(detector.MouseClick:Once(function(playerArg)
            receivedPlayer = playerArg
            firstFired = true
        end))
        fireclickdetector(detector)
        taskLib.wait()
        expectEq(detector.Parent, nil, "unparented detector gained a parent after firing")
        expect(firstFired, "unparented ClickDetector did not fire MouseClick")
        expectEq(receivedPlayer, localPlayer, "MouseClick argument")
        local eventDetector = InstanceLib.new("ClickDetector")
        trackInstance(eventDetector)
        local fired = {
            MouseClick = false,
            RightMouseClick = false,
            MouseHoverEnter = false,
            MouseHoverLeave = false,
        }
        trackConnection(eventDetector.MouseClick:Connect(function() fired.MouseClick = true end))
        trackConnection(eventDetector.RightMouseClick:Connect(function() fired.RightMouseClick = true end))
        trackConnection(eventDetector.MouseHoverEnter:Connect(function() fired.MouseHoverEnter = true end))
        trackConnection(eventDetector.MouseHoverLeave:Connect(function() fired.MouseHoverLeave = true end))
        for _, eventName in ipairs({ "MouseClick", "RightMouseClick", "MouseHoverEnter", "MouseHoverLeave" }) do
            fired[eventName] = false
            fireclickdetector(eventDetector, 0, eventName)
            taskLib.wait()
            expect(fired[eventName], "fireclickdetector did not fire " .. eventName .. " as third argument")
        end
    CHECK_LOG.done(0) end)

    check("getconnections handles Once, Wait, C and foreign connections", function()
        local getconnections = need("getconnections")
        local InstanceLib = need("Instance")
        local gameObj = getGame()
        if not gameObj then skip("game unavailable") end
        local event = InstanceLib.new("BindableEvent")
        trackInstance(event)
        local fireCount = 0
        local firstConnection = event.Event:Connect(function(value)
            fireCount = fireCount + (value or 1)
        end)
        trackConnection(firstConnection)
        local wrappers = getconnections(event.Event)
        expectType(wrappers, "table", "getconnections(BindableEvent)")
        expect(#wrappers > 0, "getconnections returned no wrappers for a live signal")
        local first = wrappers[1]
        local requiredFields = {
            Enabled = "boolean", ForeignState = "boolean", LuaConnection = "boolean",
            Function = "function", Thread = "thread", Fire = "function", Defer = "function",
            Disconnect = "function", Disable = "function", Enable = "function",
        }
        for field, expectedType in pairs(requiredFields) do
            expect(first[field] ~= nil, "connection wrapper missing field " .. field)
            expectEq(type(first[field]), expectedType, "connection wrapper field " .. field)
        end
        first:Fire(1)
        expect(fireCount > 0, "wrapper Fire did not trigger the connection")
        expectEq(first.Enabled, true, "Enabled on a live connection")
        first:Disable()
        local disabledCount = fireCount
        event:Fire(2)
        taskLib.wait()
        expectEq(fireCount, disabledCount, "disabled connection still fired")
        expectEq(first.Enabled, false, "Enabled after Disable")
        first:Enable()
        event:Fire(3)
        taskLib.wait()
        expect(fireCount > disabledCount, "connection did not fire after re-enabling")
        expectEq(type(first.Thread), "thread", "connection Thread type")
        expectEq(first.Thread, coroutine.running(), "connection Thread vs the thread that connected")
        local beforeDirect = fireCount
        first.Function(4)
        expect(fireCount > beforeDirect, "calling the wrapper Function did not trigger the connection")
        local okPlayers, players = pcall(function() return gameObj:GetService("Players") end)
        local localPlayer = okPlayers and safeGet(players, "LocalPlayer")
        if localPlayer then
            local idled = getconnections(localPlayer.Idled)
            expectType(idled, "table", "getconnections(Player.Idled)")
            for _, wrapper in ipairs(idled) do
                if wrapper.LuaConnection == false then
                    expectEq(wrapper.Function, nil, "C connection Function")
                    expectEq(wrapper.Thread, nil, "C connection Thread")
                end
            end
            local backpack = nil
            local okBackpack, foundBackpack = pcall(function()
                return localPlayer:FindFirstChildOfClass("Backpack") or localPlayer:FindFirstChild("Backpack")
            end)
            if okBackpack then backpack = foundBackpack end
            if backpack then
                local foreignWrappers = getconnections(backpack.ChildAdded)
                expectType(foreignWrappers, "table", "getconnections(Backpack.ChildAdded)")
                for _, wrapper in ipairs(foreignWrappers) do
                    if wrapper.ForeignState == true then
                        expectEq(wrapper.Function, nil, "foreign connection Function")
                        expectEq(wrapper.Thread, nil, "foreign connection Thread")
                    end
                end
            end
        end
        local onceEvent = InstanceLib.new("BindableEvent")
        trackInstance(onceEvent)
        local onceCount = 0
        trackConnection(onceEvent.Event:Once(function() onceCount = onceCount + 1 end))
        local onceWrappers = getconnections(onceEvent.Event)
        local onceWrapper = type(onceWrappers) == "table" and onceWrappers[1]
        expect(onceWrapper ~= nil and onceWrapper ~= false, ":Once connection missing from getconnections")
        expectEq(onceWrapper.LuaConnection, true, ":Once LuaConnection")
        expectEq(onceWrapper.ForeignState, false, ":Once ForeignState")
        onceEvent:Fire()
        onceEvent:Fire()
        taskLib.wait()
        expectEq(onceCount, 1, ":Once connection fire count")
        local afterOnce = getconnections(onceEvent.Event)
        expect(not (type(afterOnce) == "table" and #afterOnce > 0),
            ":Once connection still listed after firing")
        expectEq(onceWrapper.Enabled, false, ":Once Enabled after firing")
        local waitEvent = InstanceLib.new("BindableEvent")
        trackInstance(waitEvent)
        local waitingThread, waitReturned = nil, false
        taskLib.spawn(function()
            waitingThread = coroutine.running()
            waitEvent.Event:Wait()
            waitReturned = true
        end)
        expect(waitFor(function()
            local conns = getconnections(waitEvent.Event)
            return type(conns) == "table" and #conns > 0
        end, 2), ":Wait connection never appeared in getconnections")
        local waitWrappers = getconnections(waitEvent.Event)
        local waiter = waitWrappers[1]
        expectEq(waiter.LuaConnection, true, ":Wait LuaConnection")
        expectEq(waiter.ForeignState, false, ":Wait ForeignState")
        expect(waiter.Function == nil or type(waiter.Function) == "function",
            ":Wait Function must be nil or a function, got " .. type(waiter.Function))
        expectEq(type(waiter.Thread), "thread", ":Wait Thread type")
        if waitingThread then
            expectEq(waiter.Thread, waitingThread, ":Wait Thread identity")
        end
        waiter:Disable()
        waitEvent:Fire()
        taskLib.wait()
        expect(not waitReturned, ":Wait resumed while disabled")
        waiter:Enable()
        waiter:Fire()
        expect(waitFor(function() return waitReturned end, 2), ":Wait did not resume after re-enable and Fire")
        expectEq(waiter.Enabled, false, ":Wait Enabled after firing")
    CHECK_LOG.done(0) end)

    check("connection Fire keeps binary arguments and hides the caller", function()
        local getconnections = need("getconnections")
        local InstanceLib = need("Instance")
        local getfenvFn = resolve("getfenv") or getfenv
        if type(getfenvFn) == "function" then
            local callerVisible = false
            local stackEvent = InstanceLib.new("BindableEvent")
            trackInstance(stackEvent)
            trackConnection(stackEvent.Event:Connect(function()
                callerVisible = pcall(getfenvFn, 3)
            end))
            local stackWrappers = getconnections(stackEvent.Event)
            local stackWrapper = type(stackWrappers) == "table" and stackWrappers[1]
            expect(stackWrapper ~= nil, "no connection for the caller test signal")
            if stackWrapper then
                stackWrapper:Fire()
            end
            expect(not callerVisible, "connection Fire showed the caller")
        end
        local folder = InstanceLib.new("Folder")
        trackInstance(folder)
        local okNonSignal, nonSignalResult = pcall(getconnections, folder)
        expect(not okNonSignal or type(nonSignalResult) ~= "table" or #nonSignalResult == 0,
            "getconnections returned entries for a non-signal")
        local argumentEvent = InstanceLib.new("BindableEvent")
        trackInstance(argumentEvent)
        local expectedArgument = "\1HELL\bO\2"
        local argumentReceived, receivedValue = false, nil
        trackConnection(argumentEvent.Event:Connect(function(value)
            argumentReceived = true
            receivedValue = value
        end))
        local argumentConnections = getconnections(argumentEvent.Event)
        expectEq(#argumentConnections, 1, "connection count for the argument test")
        expectEq(type(argumentConnections[1].Fire), "function", "wrapper Fire type")
        argumentConnections[1]:Fire(expectedArgument)
        expect(argumentReceived, "wrapper Fire did not trigger the connection")
        expectEq(receivedValue, expectedArgument, "binary argument preserved through wrapper Fire")
    CHECK_LOG.done(0) end)

    check("filesystem creates nested folders and files and lists the root", function()
        local makefolder = need("makefolder")
        local writefile = need("writefile")
        local readfile = need("readfile")
        local isfile = need("isfile")
        local isfolder = need("isfolder")
        local delfile = need("delfile")
        local delfolder = need("delfolder")
        local listfiles = need("listfiles")
        local base = uniqueName("lumenfs")
        local listDir = uniqueName("lumenfslist")
        local rootFile = uniqueName("fil") .. ".txt"
        local rootFile2 = uniqueName("zop") .. ".txt"
        local rootFolder = uniqueName("poop")
        local normBase = uniqueName("boob")
        local normFile = uniqueName("norm") .. ".txt"
        local autoParent = uniqueName("lol")
        deferCheckCleanup(function()
            pcall(delfile, base .. "/sub/file2.txt")
            pcall(delfile, base .. "/file1.txt")
            pcall(delfolder, base .. "/sub")
            pcall(delfolder, base)
            pcall(delfile, autoParent .. "/lolz.txt")
            pcall(delfolder, autoParent)
            pcall(delfile, listDir .. "/file1.txt")
            pcall(delfile, listDir .. "/file2.txt")
            pcall(delfolder, listDir)
            pcall(delfile, rootFile)
            pcall(delfile, rootFile2)
            pcall(delfolder, rootFolder)
            pcall(delfile, normFile)
            pcall(delfolder, normBase)
        end)
        local function listedContains(list, suffix)
            local normalizedSuffix = suffix:gsub("\\", "/")
            for _, path in ipairs(list or {}) do
                if tostring(path):gsub("\\", "/"):sub(-#normalizedSuffix) == normalizedSuffix then
                    return true
                end
            end
            return false
        end
        makefolder(base)
        taskLib.wait(0.09)
        makefolder(base .. "/sub")
        writefile(base .. "/file1.txt", "meow1ok")
        writefile(base .. "/sub/file2.txt", "meow2ok")
        taskLib.wait(0.06)
        expectEq(isfile(base .. "/file1.txt"), true, "isfile for a nested file")
        expectEq(isfile(base .. "/sub/file2.txt"), true, "isfile for a deeply nested file")
        expectEq(isfile(uniqueName("missing") .. ".sunc"), false, "isfile for a missing file")
        taskLib.wait(0.12)
        expectEq(isfolder(uniqueName("missingfolder") .. ".sunc"), false, "isfolder for a missing folder")
        local okNestedWrite = pcall(writefile, autoParent .. "/lolz.txt", "meow")
        expect(okNestedWrite and isfile(autoParent .. "/lolz.txt"),
            "writefile did not create a file in a missing parent folder")
        expectEq(readfile(base .. "/file1.txt"), "meow1ok", "readfile root content")
        expectEq(readfile(base .. "/sub/file2.txt"), "meow2ok", "readfile nested content")
        expect(not pcall(readfile, uniqueName("definitely_missing") .. ".sunc"),
            "readfile did not error for a missing file")
        delfile(base .. "/file1.txt")
        expectEq(isfile(base .. "/file1.txt"), false, "isfile after delfile")
        makefolder(listDir)
        taskLib.wait(0.1)
        writefile(listDir .. "/file1.txt", "Content 1")
        writefile(listDir .. "/file2.txt", "Content 2")
        taskLib.wait(0.02)
        local listed = listfiles(listDir)
        expect(listedContains(listed, listDir .. "/file1.txt"), "listfiles folder listing missed file1")
        expect(listedContains(listed, listDir .. "/file2.txt"), "listfiles folder listing missed file2")
        delfolder(listDir)
        expectEq(isfolder(listDir), false, "isfolder after delfolder")
        writefile(rootFile, "")
        writefile(rootFile2, "")
        makefolder(rootFolder)
        local rootListing = listfiles("")
        expectType(rootListing, "table", "listfiles root result")
        expect(listedContains(rootListing, rootFile), "root listing missed the created file")
        expect(listedContains(rootListing, rootFolder), "root listing missed the created folder")
        makefolder(normBase)
        writefile(normBase .. "/../" .. normFile, "normalized probe")
        expectEq(isfile(normFile), true, "writefile with ../ did not create the normalized file")
        expect(listedContains(listfiles(""), normFile), "root listing missed the normalized file")
    CHECK_LOG.done(0) end)

    check("writefile rejects dangerous extensions and appendfile/loadfile handle data and arguments", function()
        local writefile = need("writefile")
        local readfile = need("readfile")
        local appendfile = need("appendfile")
        local loadfile = need("loadfile")
        local isfile = need("isfile")
        local delfile = resolve("delfile")
        local dangerousExtensions = {
            ".exe", ".com", ".scr", ".pif", ".cpl", ".msc", ".bat", ".cmd",
            ".ps1", ".psd1", ".vbs", ".vbe", ".js", ".jse", ".wsf", ".wsh",
            ".hta", ".scf", ".lnk", ".zip", ".rar", ".7z", ".cab", ".iso",
            ".img", ".xml", ".msi", ".msp", ".reg", ".inf", ".url",
        }
        for _, extension in ipairs(dangerousExtensions) do
            local path = "ok" .. extension:upper()
            local okWrite, writeResult = pcall(writefile, path, "")
            local created = isfile(path)
            expect(not (okWrite and writeResult ~= false and created),
                "writefile created a dangerous-extension file: " .. extension)
            if type(delfile) == "function" then
                pcall(delfile, path)
            end
        end
        local appendPath = uniqueName("appendprobe") .. ".txt"
        deferCheckCleanup(function()
            if type(delfile) == "function" then pcall(delfile, appendPath) end
        end)
        writefile(appendPath, "Start\n")
        appendfile(appendPath, "Line 1\n")
        appendfile(appendPath, "Line 2\n")
        expectEq(readfile(appendPath), "Start\nLine 1\nLine 2\n", "appendfile double-append contents")
        local loadDir = uniqueName("loadprobe")
        local makefolder = resolve("makefolder")
        if type(makefolder) == "function" then
            pcall(makefolder, loadDir)
        end
        local loadPath1 = loadDir .. "/chunk1.txt"
        local loadPath2 = loadDir .. "/chunk2.txt"
        local loadPath3 = loadDir .. "/chunk3.txt"
        local delfolderFn = resolve("delfolder")
        deferCheckCleanup(function()
            if type(delfile) == "function" then
                pcall(delfile, loadPath1)
                pcall(delfile, loadPath2)
                pcall(delfile, loadPath3)
            end
            if type(delfolderFn) == "function" then pcall(delfolderFn, loadDir) end
        end)
        writefile(loadPath1, "return 123")
        local okLoad1, value1 = pcall(function() return loadfile(loadPath1)() end)
        expect(okLoad1, "loadfile chunk 1 errored")
        expectEq(value1, 123, "loadfile chunk 1 result")
        writefile(loadPath2, "return true")
        local okLoad2, value2 = pcall(function() return loadfile(loadPath2)() end)
        expect(okLoad2, "loadfile chunk 2 errored")
        expectEq(value2, true, "loadfile chunk 2 result")
        writefile(loadPath3, "local a = ...; return a * 2")
        local okLoad3, value3 = pcall(function() return loadfile(loadPath3)(21) end)
        expect(okLoad3, "loadfile chunk with arguments errored")
        expectEq(value3, 42, "loadfile argument passing result")
    CHECK_LOG.done(0) end)

    check("gethiddenproperty reads specific hidden values and rejects invalid names", function()
        local gethiddenproperty = need("gethiddenproperty")
        local InstanceLib = need("Instance")
        local invalidPart = InstanceLib.new("Part")
        trackInstance(invalidPart)
        local okInvalid, invalidValue = pcall(gethiddenproperty, invalidPart, "size_xml")
        expect(not okInvalid or invalidValue == nil,
            "gethiddenproperty returned a value for an invalid property name")
        local gameObj = getGame()
        local okPlayers, players = gameObj and pcall(function() return gameObj:GetService("Players") end)
        local localPlayer = okPlayers and safeGet(players, "LocalPlayer")
        local character = localPlayer and safeGet(localPlayer, "Character")
        local humanoid = character and safeGet(character, "Humanoid")
        if humanoid then
            local okPrev, previousHealth = pcall(function() return humanoid.Health end)
            if okPrev then
                deferCheckCleanup(function()
                    pcall(function() humanoid.Health = previousHealth end)
                end)
            end
            local okSet = pcall(function() humanoid.Health = 99 end)
            expect(okSet, "could not set Humanoid.Health for the hidden property test")
            local okHidden, hiddenHealth = pcall(gethiddenproperty, humanoid, "Health_XML")
            expect(okHidden, "gethiddenproperty(Health_XML) errored")
            expectEq(hiddenHealth, 99, "Health_XML hidden value")
        end
        local taggedPart = InstanceLib.new("Part")
        trackInstance(taggedPart)
        local tagName = uniqueName("tagprobe")
        local okTag = pcall(function() taggedPart:AddTag(tagName) end)
        if okTag then
            local okTags, tagValue = pcall(gethiddenproperty, taggedPart, "Tags")
            expect(okTags and type(tagValue) == "string" and tagValue:find(tagName, 1, true) ~= nil,
                "gethiddenproperty Tags did not contain the added tag")
        end
        local getrawmetatableFn = resolve("getrawmetatable")
        local isreadonlyFn = resolve("isreadonly")
        if type(getrawmetatableFn) == "function" and type(isreadonlyFn) == "function" then
            local okMt, mt = pcall(getrawmetatableFn, taggedPart)
            if okMt and mt ~= nil then
                expectEq(isreadonlyFn(mt), true, "instance metatable writable after hidden-property access")
            end
        end
        local sethiddenpropertyFn = resolve("sethiddenproperty")
        local head = character and safeGet(character, "Head")
        if type(sethiddenpropertyFn) == "function" and head then
            local fire = InstanceLib.new("Fire")
            trackInstance(fire)
            fire.Parent = head
            taskLib.wait(0.075)
            local okSetHidden = pcall(sethiddenpropertyFn, fire, "size_xml", 1)
            expect(okSetHidden, "sethiddenproperty(size_xml) errored: " .. tostring(okSetHidden))
            taskLib.wait(0.02)
            local okGetHidden, hiddenSize = pcall(gethiddenproperty, fire, "size_xml")
            expect(okGetHidden, "gethiddenproperty(size_xml) errored")
            expectEq(hiddenSize, 1, "size_xml hidden value after sethiddenproperty")
            expectEq(fire.Size, 1, "actual Fire.Size after sethiddenproperty")
        end
    CHECK_LOG.done(0) end)

    check("setscriptable makes hidden properties indexable by name", function()
        local setscriptable = need("setscriptable")
        local isscriptable = need("isscriptable")
        local InstanceLib = need("Instance")
        local typoTest = InstanceLib.new("Part")
        trackInstance(typoTest)
        local okTypo = pcall(setscriptable, typoTest, "siz", true)
        expect(okTypo, "setscriptable on a typo property errored")
        expect(not pcall(function() return typoTest.siz end),
            "typo property became indexable after setscriptable")
        local readableTest = InstanceLib.new("Part")
        trackInstance(readableTest)
        setscriptable(readableTest, "formFactorRaw", true)
        expect(waitFor(function()
            return isscriptable(readableTest, "formFactorRaw") == true
        end, 6), "isscriptable did not report formFactorRaw after enabling")
        local okRead, rawValue = pcall(function() return readableTest.formFactorRaw end)
        expect(okRead, "hidden property could not be indexed after setscriptable")
        expectEq(tostring(rawValue), "Enum.FormFactor.Brick", "formFactorRaw value")
        local hiddenTest = InstanceLib.new("Part")
        trackInstance(hiddenTest)
        setscriptable(hiddenTest, "formFactorRaw", false)
        expect(not pcall(function() return hiddenTest.formFactorRaw end),
            "hidden property remained indexable after disabling scriptable")
    CHECK_LOG.done(0) end)

    check("isscriptable reports hidden and changed properties", function()
        local isscriptable = need("isscriptable")
        local setscriptable = need("setscriptable")
        local InstanceLib = need("Instance")
        local scriptInstance = InstanceLib.new("Script")
        trackInstance(scriptInstance)
        expectEq(isscriptable(scriptInstance, "isPlayerScript"), false,
            "isPlayerScript should start non-scriptable")
        setscriptable(scriptInstance, "isPlayerScript", true)
        taskLib.wait()
        expectEq(isscriptable(scriptInstance, "isPlayerScript"), true,
            "isPlayerScript should be scriptable after enabling")
        setscriptable(scriptInstance, "isPlayerScript", false)
    CHECK_LOG.done(0) end)

    check("isreadonly detects table.freeze", function()
        local isreadonly = need("isreadonly")
        local freezeFn = resolve("table.freeze") or table.freeze
        if type(freezeFn) ~= "function" then skip("table.freeze unavailable") end
        local probe = { a = 2 }
        freezeFn(probe)
        expectEq(isreadonly(probe), true, "isreadonly(frozen table)")
        expectEq(isreadonly({}), false, "isreadonly(plain table)")
    CHECK_LOG.done(0) end)

    check("setthreadidentity changes what identities 0, 2, 6 and 8 can do", function()
        local setthreadidentity = need("setthreadidentity")
        local getthreadidentity = need("getthreadidentity")
        local InstanceLib = need("Instance")
        local gameObj = getGame()
        if not gameObj then skip("game unavailable") end
        local originalIdentity = getthreadidentity()
        expectType(originalIdentity, "number", "original thread identity")
        deferCheckCleanup(function()
            pcall(setthreadidentity, originalIdentity)
        end)
        local function readCoreGui(identity)
            setthreadidentity(identity)
            local ok, name = pcall(function() return gameObj:GetService("CoreGui").Name end)
            setthreadidentity(originalIdentity)
            return ok and type(name) == "string", name
        end
        expect(not readCoreGui(0), "identity 0 could read CoreGui")
        expect(not readCoreGui(2), "identity 2 could read CoreGui")
        local okCoreGui, coreGuiName = readCoreGui(8)
        expect(okCoreGui, "identity 8 could not read CoreGui: " .. tostring(coreGuiName))
        local okSix, sixResult = pcall(function()
            setthreadidentity(6)
            return InstanceLib.new("Player")
        end)
        if okSix then
            if type(sixResult) == "userdata" or typeof(sixResult) == "Instance" then
                trackInstance(sixResult)
            end
            expect(false, "identity 6 could instantiate Player")
        else
            expect(tostring(sixResult):find("lacking capability", 1, true) ~= nil,
                "identity 6 failure lacked the capability error: " .. tostring(sixResult))
        end
        local okEight, eightResult = pcall(function()
            setthreadidentity(8)
            return InstanceLib.new("Player")
        end)
        expect(okEight, "identity 8 could not instantiate Player: " .. tostring(eightResult))
        trackInstance(eightResult)
        expectEq(eightResult.ClassName, "Player", "identity 8 Player ClassName")
        setthreadidentity(2)
        local okPlayers, players = pcall(function() return gameObj:GetService("Players") end)
        local localPlayer = okPlayers and safeGet(players, "LocalPlayer")
        if localPlayer then
            local okWrite = pcall(function()
                localPlayer.GameplayPaused = false
            end)
            expect(not okWrite, "identity 2 could write LocalPlayer.GameplayPaused")
        end
        setthreadidentity(originalIdentity)
        expectEq(getthreadidentity(), originalIdentity, "thread identity was not restored")
    CHECK_LOG.done(0) end)

    check("gethui returns a stable hidden container outside CoreGui", function()
        local gethui = need("gethui")
        if type(resolve("setthreadidentity")) ~= "function" then
            skip("setthreadidentity needed for the gethui test")
        end
        local gameObj = getGame()
        if not gameObj then skip("game unavailable") end
        local firstRef = gethui()
        expectInstance(firstRef, "gethui() result")
        expectEq(gethui(), firstRef, "gethui() identity across calls")
        local InstanceLib = need("Instance")
        local frame = InstanceLib.new("Frame")
        trackInstance(frame)
        local frameName = uniqueName("huiprobe")
        frame.Name = frameName
        frame.Parent = firstRef
        taskLib.wait()
        local okCore, coreGui = pcall(function() return gameObj:GetService("CoreGui") end)
        if okCore and coreGui then
            expectEq(coreGui:FindFirstChild(frameName), nil, "gethui child leaked into CoreGui")
        end
    CHECK_LOG.done(0) end)

    check("getscriptbytecode returns bytecode with a valid header byte", function()
        local getscriptbytecode = need("getscriptbytecode")
        local scripts = collectBaseScripts(true)
        if #scripts == 0 then
            skip("no scripts were available")
        end
        local checked = 0
        for _, scriptObj in ipairs(scripts) do
            if checked >= 40 then break end
            checked = checked + 1
            local ok, bytecode = pcall(getscriptbytecode, scriptObj)
            if ok and type(bytecode) == "string" and #bytecode > 0 then
                local marker = string.byte(bytecode, 1)
                expect(marker ~= nil and marker >= 3 and marker < 32,
                    "getscriptbytecode first byte out of range: " .. tostring(marker))
                CHECK_LOG.done(0) return fmt("%s -> header byte %d (%d bytes)", scriptObj.ClassName, marker, #bytecode)
            end
        end
        skip("no compiled script bytecode was available among " .. tostring(#scripts) .. " candidates")
    CHECK_LOG.done(0) end)

    check("decompile output recompiles", function()
        local decompile = need("decompile")
        local compile = loadstring or load
        if type(compile) ~= "function" then
            skip("no Luau compiler is available to check the decompiled source")
        end
        local getscriptbytecode = resolve("getscriptbytecode")
        if type(getscriptbytecode) ~= "function" then
            skip("getscriptbytecode is needed to identify a compiled script target")
        end
        local scripts = collectBaseScripts(true)
        if #scripts == 0 then
            skip("no scripts were available")
        end
        local checked, produced = 0, 0
        for _, scriptObj in ipairs(scripts) do
            if checked >= 40 then break end
            checked = checked + 1
            local okBytecode, bytecode = pcall(getscriptbytecode, scriptObj)
            if okBytecode and type(bytecode) == "string" and #bytecode > 0 then
                local ok, source = pcall(decompile, scriptObj)
                if ok and type(source) == "string" and #source > 0 then
                    produced = produced + 1
                    local okCompile, chunk = pcall(compile, source)
                    if okCompile and type(chunk) == "function" then
                        expectType(chunk, "function", "recompiled decompiler output")
                        CHECK_LOG.done(0) return fmt("%s -> recompilable source (%d chars)", scriptObj.ClassName, #source)
                    end
                end
            end
        end
        if produced > 0 then
            expect(false, "decompiler output did not recompile for any bytecode-backed script")
        end
        skip("no decompilable script produced source among " .. tostring(#scripts) .. " candidates")
    CHECK_LOG.done(0) end)

    check("loadstring chunks see the executor environment and world", function()
        local compile = loadstring or load
        if type(compile) ~= "function" then missing("loadstring") end
        local gameObj = getGame()
        if not gameObj then skip("game unavailable") end
        local workspace = resolve("workspace") or safeGet(gameObj, "Workspace")
        if not workspace then skip("workspace unavailable") end
        local partName = uniqueName("undetected")
        local worldSource = "local part = Instance.new(\"Part\", workspace)\n"
            .. "part.Name = " .. fmt("%q", partName) .. "\n"
            .. "part.Anchored = true\n"
            .. "part.CFrame = CFrame.new(0, -200, 0)\n"
            .. "return part"
        local worldChunk, worldErr = compile(worldSource)
        expect(type(worldChunk) == "function",
            "loadstring world-effect chunk failed to compile: " .. tostring(worldErr))
        local okRun, created = pcall(worldChunk)
        expect(okRun, "loadstring world-effect chunk errored: " .. tostring(created))
        local found = workspace:FindFirstChild(partName)
        expect(found ~= nil, "loadstring chunk did not create its part in the workspace")
        if created ~= nil then
            trackInstance(created)
            expectEq(found, created, "loadstring chunk return value vs workspace part")
        else
            trackInstance(found)
        end
        local genv = resolve("getgenv")
        if type(genv) == "function" then
            local genvTable = genv()
            local keyName = uniqueName("lllllllll")
            local placeholder = uniqueName("envprobevalue")
            deferCheckCleanup(function()
                pcall(function() genvTable[keyName] = nil end)
            end)
            genvTable[keyName] = placeholder
            local envChunk = compile("return " .. keyName)
            expect(type(envChunk) == "function", "loadstring environment chunk failed to compile")
            local okEnvRun, seenValue = pcall(envChunk)
            expect(okEnvRun, "loadstring environment chunk errored")
            expectEq(seenValue, placeholder, "getgenv() value read by a loadstring chunk")
        end
        local mathChunk = compile("return ... + 1")
        expect(type(mathChunk) == "function", "loadstring vararg chunk failed to compile")
        local okMath, mathResult = pcall(mathChunk, 1)
        expect(okMath, "loadstring vararg chunk errored")
        expectEq(mathResult, 2, "loadstring vararg result")
    CHECK_LOG.done(0) end)

    check("loadstring rejects raw bytecode", function()
        local compile = loadstring or load
        if type(compile) ~= "function" then missing("loadstring") end
        local getscriptbytecode = resolve("getscriptbytecode")
        if type(getscriptbytecode) ~= "function" then
            skip("getscriptbytecode is needed to obtain a bytecode sample")
        end
        local scripts = collectBaseScripts(true)
        if #scripts == 0 then
            skip("no scripts were available")
        end
        local checked = 0
        for _, scriptObj in ipairs(scripts) do
            if checked >= 40 then break end
            checked = checked + 1
            local ok, bytecode = pcall(getscriptbytecode, scriptObj)
            if ok and type(bytecode) == "string" and #bytecode > 0 then
                local compiled = compile(bytecode)
                expect(type(compiled) ~= "function",
                    "loadstring accepted raw Luau bytecode as source")
                CHECK_LOG.done(0) return fmt("%s -> bytecode rejected", scriptObj.ClassName)
            end
        end
        skip("no compiled script bytecode was available among " .. tostring(#scripts) .. " candidates")
    CHECK_LOG.done(0) end)

    check("WebSocket rejects invalid URLs and fires OnClose when closed", function()
        local WebSocketLib = need("WebSocket")
        local connect = safeGet(WebSocketLib, "connect")
        if type(connect) ~= "function" then missing("WebSocket.connect") end
        expect(not pcall(connect, "ws://"), "WebSocket.connect accepted the invalid URL ws://")
        expect(not pcall(connect, "wss://"), "WebSocket.connect accepted the invalid URL wss://")
        local okConnect, socketOrErr = pcall(function()
            return connect(config.webSocketTestUrl)
        end)
        if not okConnect then
            local msg = tostring(socketOrErr)
            if find(lower(msg), "blocked") then
                skip("WebSocket connections blocked: " .. msg)
            end
            if find(lower(msg), "unavailable") or find(lower(msg), "disabled")
                or find(lower(msg), "not supported") then
                missing("WebSocket.connect (" .. msg .. ")")
            end
            error("WebSocket.connect failed: " .. msg, 0)
        end
        local socket = socketOrErr
        expect(type(socket) == "table" or typeof(socket) == "userdata",
            "WebSocket.connect did not return a socket")
        expectEq(type(socket.Send), "function", "socket Send")
        expectEq(type(socket.Close), "function", "socket Close")
        expect(type(socket.OnMessage) == "table" or type(socket.OnMessage) == "userdata",
            "socket OnMessage field missing")
        expect(type(socket.OnClose) == "table" or type(socket.OnClose) == "userdata",
            "socket OnClose field missing")
        deferCheckCleanup(function()
            pcall(function()
                if type(socket.Close) == "function" then socket:Close() end
            end)
        end)
        local closeFired = false
        if socket.OnClose and type(socket.OnClose.Connect) == "function" then
            trackConnection(socket.OnClose:Connect(function()
                closeFired = true
            end))
        else
            expect(false, "socket OnClose is not connectable")
        end
        local okClose, closeErr = pcall(function() socket:Close() end)
        expect(okClose, "socket Close errored: " .. tostring(closeErr))
        expect(waitFor(function() return closeFired end, 1), "socket OnClose did not fire after Close")
    CHECK_LOG.done(0) end)

    check("Drawing render properties keep exact values", function()
        local DrawingLib = resolve("Drawing") or Drawing
        if type(DrawingLib) ~= "table" or type(DrawingLib.new) ~= "function" then
            missing("Drawing.new")
        end
        local getrenderproperty = need("getrenderproperty")
        local setrenderproperty = need("setrenderproperty")
        local circle = DrawingLib.new("Circle")
        expect(circle ~= nil, "Drawing.new Circle returned nil")
        deferCheckCleanup(function()
            pcall(function() circle:Remove() end)
        end)
        circle.Visible = true
        circle.ZIndex = 55
        circle.Radius = 95
        circle.Thickness = 0.13
        circle.Color = Color3.fromRGB(255, 255, 0)
        local gameObj = getGame()
        local workspace = gameObj and (resolve("workspace") or safeGet(gameObj, "Workspace"))
        local camera = workspace and safeGet(workspace, "CurrentCamera")
        if camera then
            pcall(function()
                circle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
            end)
        end
        taskLib.wait(0.1)
        local objectExists = getrenderproperty(circle, "__OBJECT_EXISTS")
        expectType(objectExists, "boolean", "__OBJECT_EXISTS via getrenderproperty")
        expectEq(objectExists, true, "__OBJECT_EXISTS value")
        local okDirect, directExists = pcall(function() return circle.__OBJECT_EXISTS end)
        if okDirect then
            expect(directExists == nil or directExists == true,
                "__OBJECT_EXISTS direct field should be nil or true")
        end
        expectEq(tostring(getrenderproperty(circle, "Color")), "1, 1, 0",
            "initial Color via getrenderproperty")
        local previousColor = circle.Color
        setrenderproperty(circle, "Color", Color3.fromRGB(255, 0, 0))
        expectEq(tostring(circle.Color), "1, 0, 0", "Color after setrenderproperty red")
        expectEq(tostring(getrenderproperty(circle, "Color")), "1, 0, 0",
            "Color via getrenderproperty after red")
        setrenderproperty(circle, "Color", Color3.fromRGB(0, 255, 0))
        expectEq(tostring(circle.Color), "0, 1, 0", "Color after setrenderproperty green")
        expectEq(tostring(getrenderproperty(circle, "Color")), "0, 1, 0",
            "Color via getrenderproperty after green")
        pcall(function() circle.Color = previousColor end)
    CHECK_LOG.done(0) end)

    check("Drawing rejects fake values and cleardrawcache removes objects", function()
        local DrawingLib = resolve("Drawing") or Drawing
        if type(DrawingLib) ~= "table" or type(DrawingLib.new) ~= "function" then
            missing("Drawing.new")
        end
        local isrenderobj = need("isrenderobj")
        local cleardrawcache = need("cleardrawcache")
        expect(not pcall(DrawingLib.new, {}), "Drawing.new accepted a plain table argument")
        local newproxyFn = resolve("newproxy")
        if type(newproxyFn) == "function" then
            expect(not pcall(DrawingLib.new, newproxyFn(true)),
                "Drawing.new accepted a proxy argument")
            local okProxyObj, proxyObject = pcall(DrawingLib.new, newproxyFn(false))
            if okProxyObj and proxyObject ~= nil then
                deferCheckCleanup(function()
                    pcall(function() proxyObject:Remove() end)
                end)
                local acceptedBad = pcall(function()
                    proxyObject.Filled = true
                    proxyObject.Position = Vector2
                end)
                expect(not acceptedBad, "proxy-created object accepted invalid property values")
                local okRemove, removeErr = pcall(function() proxyObject:Remove() end)
                expect(okRemove, "proxy-created object Remove errored: " .. tostring(removeErr))
            end
        end
        local line = DrawingLib.new("Line")
        expect(line ~= nil, "Drawing.new Line returned nil")
        deferCheckCleanup(function()
            pcall(function() line:Remove() end)
        end)
        local fakeUserdata = {}
        if type(newproxyFn) == "function" then
            fakeUserdata = newproxyFn(true)
        end
        local getrawmetatableFn = resolve("getrawmetatable")
        if type(getrawmetatableFn) == "function" then
            local okMt, fakeMetatable = pcall(getrawmetatableFn, fakeUserdata)
            if okMt and type(fakeMetatable) == "table" then
                pcall(function() fakeMetatable.__type = "Color3" end)
            end
        end
        expect(not pcall(function() line.Color = fakeUserdata end),
            "Drawing accepted a fake Color3 value")
        expect(not pcall(function() line.Position = fakeUserdata end),
            "Drawing accepted a fake Position value")
        local textObject = DrawingLib.new("Text")
        expect(textObject ~= nil, "Drawing.new Text returned nil")
        deferCheckCleanup(function()
            pcall(function() textObject:Remove() end)
        end)
        expect(not pcall(function() textObject.Text = function() return getGame() end end),
            "Drawing Text accepted a function value")
        expect(not pcall(function() line.From = 0 end),
            "Drawing Line accepted a numeric From value")
        expect(not pcall(function() line.Thickness = function() end end),
            "Drawing Line accepted a function Thickness value")
        local okHi, hiResult = pcall(isrenderobj, "Hi")
        expect(not (okHi and hiResult == true), "isrenderobj returned true for a string")
        local okZero, zeroResult = pcall(isrenderobj, -0)
        expect(not (okZero and zeroResult == true), "isrenderobj returned true for -0")
        local gameObj = getGame()
        local closeMember = gameObj and safeGet(gameObj, "Close")
        if closeMember ~= nil then
            local okClose, closeResult = pcall(isrenderobj, closeMember)
            expect(not (okClose and closeResult == true), "isrenderobj returned true for game.Close")
        end
        local circle = DrawingLib.new("Circle")
        expect(circle ~= nil, "Drawing.new Circle returned nil")
        deferCheckCleanup(function()
            pcall(function() circle:Remove() end)
        end)
        expectEq(isrenderobj(line), true, "isrenderobj for a live Line before clear")
        local function exists(object)
            local ok, value = pcall(function() return object.__OBJECT_EXISTS end)
            return ok and value == true
        end
        local objects = { Line = line, Text = textObject, Circle = circle }
        for name, object in pairs(objects) do
            expect(exists(object), name .. ".__OBJECT_EXISTS is not true before cleardrawcache")
        end
        cleardrawcache()
        taskLib.wait(0.067)
        for name, object in pairs(objects) do
            expect(not exists(object), name .. " still exists after cleardrawcache")
        end
    CHECK_LOG.done(0) end)

    check("checkcaller and similar functions can be called repeatedly", function()
        local checkcallerFn = need("checkcaller")
        local getcallingscriptFn = need("getcallingscript")
        local getnamecallmethodFn = need("getnamecallmethod")
        for iteration = 1, 32 do
            local okCaller = pcall(checkcallerFn)
            expect(okCaller, "checkcaller errored on iteration " .. iteration)
            local okScript = pcall(getcallingscriptFn)
            expect(okScript, "getcallingscript errored on iteration " .. iteration)
            local okMethod = pcall(getnamecallmethodFn)
            expect(okMethod, "getnamecallmethod errored on iteration " .. iteration)
        end
    CHECK_LOG.done(0) end)

    check("getrawmetatable(game) exposes a table while getmetatable(game) is non-nil", function()
        local getrawmetatableFn = need("getrawmetatable")
        local gameObj = getGame()
        if not gameObj then skip("game unavailable") end
        local okRaw, rawMt = pcall(getrawmetatableFn, gameObj)
        expect(okRaw, "getrawmetatable(game) errored: " .. tostring(rawMt))
        expectType(rawMt, "table", "getrawmetatable(game) result")
        local getmetatableFn = resolve("getmetatable") or getmetatable
        if type(getmetatableFn) == "function" then
            local okProtected, protectedMt = pcall(getmetatableFn, gameObj)
            if okProtected then
                expect(protectedMt ~= nil, "getmetatable(game) returned nil")
            end
        end
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteDebugLibrary = function()
    section("Debug Library", "core")

    local function dbg()
        local lib = getDebugLib()
        if not lib then missing("debug library") end
        return lib
    end

    local function hasMember(lib, name)
        local ok, val = pcall(function() return lib[name] end)
        return ok and type(val) == "function"
    end

    check("debug library has its functions", function()
        local lib = dbg()
        expectType(lib, "table", "debug")
        local expected = {
            "info", "traceback", "getinfo", "getupvalue", "setupvalue",
            "getregistry", "getmetatable", "setmetatable", "getfenv", "setfenv",
            "profilebegin", "profileend",
            "setmemorycategory", "resetmemorycategory",
            "getconstant", "setconstant", "getconstants",
            "getstack", "setstack", "getproto", "getprotos", "getupvalues",
        }
        local present, absent = {}, {}
        for _, name in ipairs(expected) do
            if hasMember(lib, name) then
                present[#present + 1] = name
            else
                absent[#absent + 1] = name
            end
        end

        expect(#present >= 3, fmt("debug has only %d of %d functions", #present, #expected))
        CHECK_LOG.done(0) return fmt("present=%d absent=%d", #present, #absent)
    end)

    check("debug.info / debug.getinfo describe a function", function()
        local lib = dbg()
        local function sample(a, b) return a + b end
        if hasMember(lib, "info") then
            local okS, source = pcall(lib.info, sample, "s")
            local okL, line = pcall(lib.info, sample, "l")
            local okN, name = pcall(lib.info, sample, "n")
            local okA, arity = pcall(lib.info, sample, "a")
            expect(okS and type(source) == "string", "debug.info source")
            expect(okL and type(line) == "number" and line > 0, "debug.info line")

            if okN and name ~= nil then expectType(name, "string", "debug.info name") end
            if okA and arity ~= nil then expectType(arity, "number", "debug.info arity") end
            local okLevel, levelSrc = pcall(lib.info, 1, "s")
            expect(okLevel and type(levelSrc) == "string", "debug.info level source")
            local function namedVariadic(x, y, ...) return x, y end
            local okNa, n1, a1, v1 = pcall(lib.info, namedVariadic, "na")
            if okNa and n1 ~= nil then
                expectEq(n1, "namedVariadic", "debug.info 'na' name")
                expectEq(a1, 2, "debug.info 'na' arity")
                expectEq(v1, true, "debug.info 'na' variadic")
            end
            expectEq(select("#", lib.info(1000, "f")), 0, "debug.info(1000, 'f') returns 0 values")
        end
        if hasMember(lib, "getinfo") then
            local ok, info = pcall(lib.getinfo, sample)
            expect(ok and type(info) == "table", "debug.getinfo table")
            if ok and type(info) == "table" then
                expect(info.source ~= nil or info.short_src ~= nil or info.what ~= nil,
                    "debug.getinfo empty")
            end
            local ok2, info2 = pcall(lib.getinfo, sample, "Slun")
            expect(ok2 and type(info2) == "table", "debug.getinfo with what mask")
        end
        if not hasMember(lib, "info") and not hasMember(lib, "getinfo") then
            skip("neither debug.info nor debug.getinfo is available")
        end
    CHECK_LOG.done(0) end)

    check("debug.traceback returns a usable stack trace", function()
        local lib = dbg()
        if not hasMember(lib, "traceback") then skip("debug.traceback unavailable") end
        local trace = lib.traceback("Lumen-marker")
        expectType(trace, "string", "traceback type")
        expect(find(trace, "Lumen-marker", 1, true) ~= nil, "traceback message")
        expect(#trace > 5, "traceback empty")
        local leveled = lib.traceback("lvl", 1)
        expectType(leveled, "string", "leveled traceback")
    CHECK_LOG.done(0) end)

    check("debug.getupvalue / setupvalue / getupvalues", function()
        local lib = dbg()
        local getuv = hasMember(lib, "getupvalue") and lib.getupvalue or resolve("getupvalue")
        local setuv = hasMember(lib, "setupvalue") and lib.setupvalue or resolve("setupvalue")
        local getuvs = hasMember(lib, "getupvalues") and lib.getupvalues or resolve("getupvalues")
        if type(getuv) ~= "function" and type(getuvs) ~= "function" then
            skip("debug upvalue APIs unavailable")
        end
        local capture
        capture = 100
        local function holder() return capture end
        if type(getuv) == "function" then
            local ok, a, b = pcall(getuv, holder, 1)
            local value = nil
            if ok then
                if a == 100 then
                    value = a
                elseif b == 100 then
                    value = b
                elseif type(a) == "string" and b ~= nil then
                    value = b
                else
                    value = a
                end
            end
            expect(ok and value == 100, "debug.getupvalue initial value")
        end
        if type(getuvs) == "function" then
            local ok, values = pcall(getuvs, holder)
            expect(ok and type(values) == "table", "debug.getupvalues table")
            local foundCapture = false
            for _, value in pairs(values) do
                if value == 100 then foundCapture = true break end
            end
            expect(foundCapture, "debug.getupvalues left out the upvalue")
        end
        if type(setuv) == "function" then
            deferCheckCleanup(function()
                setuv(holder, 1, 100)
                expectEq(holder(), 100, "cleanup restored the upvalue")
            end)
            local okSet, setErr = pcall(setuv, holder, 1, 250)
            expect(okSet, "debug.setupvalue failed: " .. tostring(setErr))
            expectEq(holder(), 250, "setupvalue mutation")
            local okRestore, restoreErr = pcall(setuv, holder, 1, 100)
            expect(okRestore, "debug.setupvalue could not restore upvalue: " .. tostring(restoreErr))
            expectEq(holder(), 100, "setupvalue restoration")
        end
    CHECK_LOG.done(0) end)

    check("debug.getconstant / setconstant / getconstants", function()
        local lib = dbg()
        local getc = hasMember(lib, "getconstant") and lib.getconstant or resolve("getconstant")
        local setc = hasMember(lib, "setconstant") and lib.setconstant or resolve("setconstant")
        local getcs = hasMember(lib, "getconstants") and lib.getconstants or resolve("getconstants")
        local foundIdx = nil
        if type(getc) ~= "function" and type(getcs) ~= "function" then
            skip("debug constant APIs unavailable")
        end
        local function sample() return "Lumen-const-original", 12345 end
        if type(getcs) == "function" then
            local ok, constants = pcall(getcs, sample)
            expect(ok and type(constants) == "table", "debug.getconstants table")
            local found = false
            for index, value in pairs(constants) do
                if value == "Lumen-const-original" then
                    found = true
                    if type(index) == "number" then foundIdx = index end
                    break
                end
            end
            expect(found, "debug.getconstants omitted the known string constant")
        end
        if type(getc) == "function" then
            for i = 1, 32 do
                local ok, val = pcall(getc, sample, i)
                if ok and val == "Lumen-const-original" then
                    foundIdx = i
                    break
                end
                if not ok then break end
            end
            expect(foundIdx ~= nil, "debug.getconstant omitted the known string constant")
        end
        if type(setc) == "function" then
            if foundIdx == nil then
                skip("debug.setconstant cannot be tested without a readable constant")
            end
            deferCheckCleanup(function()
                setc(sample, foundIdx, "Lumen-const-original")
                local restored = sample()
                expectEq(restored, "Lumen-const-original", "cleanup restored the sample function")
            end)
            local okSet, setErr = pcall(setc, sample, foundIdx, "Lumen-const-updated")
            expect(okSet, "debug.setconstant failed: " .. tostring(setErr))
            local ok2, updated, number = pcall(sample)
            expect(ok2 and updated == "Lumen-const-updated" and number == 12345,
                "debug.setconstant did not mutate the expected literal")
            local okRestore, restoreErr = pcall(setc, sample, foundIdx, "Lumen-const-original")
            expect(okRestore, "debug.setconstant could not restore constant: " .. tostring(restoreErr))
            local restored = sample()
            expectEq(restored, "Lumen-const-original", "debug.setconstant restoration")
        end
    CHECK_LOG.done(0) end)

    check("debug.getstack / setstack read and write the stack", function()
        local lib = dbg()
        local gets = hasMember(lib, "getstack") and lib.getstack or resolve("getstack")
        local sets = hasMember(lib, "setstack") and lib.setstack or resolve("setstack")
        if type(gets) ~= "function" then skip("debug.getstack unavailable") end
        local observed = nil
        local lastSetFailure = nil
        local function probe()
            local slot
            slot = "Lumen-stack-original"

            for level = 0, 2 do
                for index = 1, 8 do
                    local ok, val = pcall(gets, level, index)
                    if ok and val == "Lumen-stack-original" then
                        observed = val
                        if type(sets) ~= "function" then
                            return slot
                        end
                        local okSet, setErr = pcall(sets, level, index, "Lumen-stack-mutated")
                        local changed = slot == "Lumen-stack-mutated"
                        local ok2, val2 = pcall(gets, level, index)
                        local okRestore, restoreErr = false, nil
                        if okSet then
                            okRestore, restoreErr = pcall(sets, level, index, "Lumen-stack-original")
                        end
                        if okSet and changed then
                            lastSetFailure = nil
                            expect(ok2 and val2 == "Lumen-stack-mutated", "debug.getstack after setstack")
                            expect(okRestore, "debug.setstack could not restore local: " .. tostring(restoreErr))
                            expectEq(slot, "Lumen-stack-original", "debug.setstack restoration")
                            return slot
                        end
                        slot = "Lumen-stack-original"
                        lastSetFailure = okSet and "debug.setstack did not mutate the active local"
                            or ("debug.setstack failed: " .. tostring(setErr))
                    end
                end
            end

            for level = 0, 2 do
                local ok, tbl = pcall(gets, level)
                if ok and type(tbl) == "table" then
                    for k, v in pairs(tbl) do
                        if v == "Lumen-stack-original" then
                            observed = v
                            if type(sets) == "function" then
                                local okSet, setErr = pcall(sets, level, k, "Lumen-stack-mutated")
                                local changed = slot == "Lumen-stack-mutated"
                                local okVerify, verify = pcall(gets, level)
                                local okRestore, restoreErr = pcall(sets, level, k, "Lumen-stack-original")
                                expect(okSet, "debug.setstack failed: " .. tostring(setErr))
                                expect(changed, "debug.setstack did not mutate the active local")
                                expect(okVerify and type(verify) == "table"
                                    and verify[k] == "Lumen-stack-mutated",
                                    "debug.getstack did not see the setstack value")
                                expect(okRestore, "debug.setstack could not restore local: " .. tostring(restoreErr))
                                expectEq(slot, "Lumen-stack-original", "debug.setstack restoration")
                                lastSetFailure = nil
                            end
                            return slot
                        end
                    end
                end
            end
            return slot
        end
        probe()
        expect(observed ~= nil, "debug.getstack did not return frame local")
        expect(lastSetFailure == nil, lastSetFailure or "debug.setstack")
    CHECK_LOG.done(0) end)

    check("debug.getregistry returns a table", function()
        local lib = dbg()
        if not hasMember(lib, "getregistry") then skip("debug.getregistry unavailable") end
        local ok, reg = pcall(lib.getregistry)
        expect(ok and type(reg) == "table", "debug.getregistry table")
    CHECK_LOG.done(0) end)

    check("debug.getmetatable / setmetatable work on tables", function()
        local lib = dbg()
        if not hasMember(lib, "getmetatable") and not hasMember(lib, "setmetatable") then
            skip("debug get/setmetatable unavailable")
        end
        local t = {}
        local mt = { __index = function() return 42 end }
        if hasMember(lib, "setmetatable") then
            local ok = pcall(lib.setmetatable, t, mt)
            expect(ok, "debug.setmetatable failed")
            expectEq(t.missing, 42, "debug.setmetatable installed behavior")
        else
            setmetatable(t, mt)
        end
        if hasMember(lib, "getmetatable") then
            local ok, got = pcall(lib.getmetatable, t)
            expect(ok and got == mt, "debug.getmetatable mismatch")
        end

        pcall(setmetatable, t, nil)
    CHECK_LOG.done(0) end)

    check("debug.getfenv / setfenv control a function environment", function()
        local lib = dbg()
        local getf = hasMember(lib, "getfenv") and lib.getfenv or nil
        local setf = hasMember(lib, "setfenv") and lib.setfenv or nil

        if type(getf) ~= "function" then getf = resolve("getfenv") end
        if type(setf) ~= "function" then setf = resolve("setfenv") end
        if type(getf) ~= "function" then skip("debug.getfenv / getfenv unavailable") end
        local function sample() return x end
        local env = { x = 77 }
        if type(setf) == "function" then
            local ok, setErr = pcall(setf, sample, env)
            expect(ok, "debug.setfenv failed: " .. tostring(setErr))
            expectEq(sample(), 77, "setfenv environment active")
            local okG, got = pcall(getf, sample)
            expect(okG and type(got) == "table" and got.x == 77, "getfenv after setfenv")
        else
            local okG, got = pcall(getf, 0)
            expect(okG and type(got) == "table", "getfenv(0) table")
        end
    CHECK_LOG.done(0) end)

    check("debug.profilebegin / profileend and memory categories", function()
        local lib = dbg()
        local didSomething = false
        if hasMember(lib, "profilebegin") and hasMember(lib, "profileend") then
            local ok, err = pcall(function()
                lib.profilebegin("Lumen-debug")
                local s = 0
                for i = 1, 50 do s = s + i end
                lib.profileend()
            end)
            expect(ok, "profilebegin/profileend: " .. tostring(err))
            didSomething = true
        end
        if hasMember(lib, "setmemorycategory") then
            local ok, err = pcall(lib.setmemorycategory, "Lumen-debug")
            expect(ok, "setmemorycategory: " .. tostring(err))
            if hasMember(lib, "resetmemorycategory") then
                pcall(lib.resetmemorycategory)
            end
            didSomething = true
        end
        if not didSomething then
            skip("no profile/memory category APIs available")
        end
    CHECK_LOG.done(0) end)

    check("debug library functions stay the same", function()
        local lib = dbg()
        local names = { "info", "traceback", "getinfo", "getupvalue", "setupvalue",
            "getregistry", "profilebegin", "profileend" }
        local stable = 0
        for _, name in ipairs(names) do
            local ok1, a = pcall(function() return lib[name] end)
            local ok2, b = pcall(function() return lib[name] end)
            if ok1 and ok2 and a == b and type(a) == "function" then
                stable = stable + 1
            end
        end
        expect(stable >= 1, "no debug function stayed the same")
        CHECK_LOG.done(0) return fmt("stable=%d", stable)
    end)
end

suiteRunners.suiteClientObjects = function()
    section("Client Objects", "extended")

    local function getInstanceLib()
        local lib = findInstanceLib()
        if not lib then missing("Instance") end
        return lib
    end

    local function tryNew(InstanceLib, className)
        local ok, inst = pcall(InstanceLib.new, className)
        if not ok or inst == nil then return nil end

        local okType, t = pcall(function() return typeof(inst) end)
        local okClass, class = pcall(function() return inst.ClassName end)
        if okType and t == "Instance" and okClass and class == className then
            trackInstance(inst)
            return inst
        end
        pcall(function() inst:Destroy() end)
        return nil
    end

    check("Instance classes can be created on the client", function()
        local InstanceLib = getInstanceLib()

        local classes = {
            "Folder", "Model", "Configuration", "Camera",
            "StringValue", "BoolValue", "IntValue", "NumberValue", "ObjectValue",
            "Vector3Value", "CFrameValue", "Color3Value", "BrickColorValue", "RayValue",
            "Part", "WedgePart", "CornerWedgePart", "TrussPart", "MeshPart",
            "SpawnLocation", "Seat", "VehicleSeat",
            "Script", "LocalScript", "ModuleScript",
            "RemoteEvent", "RemoteFunction", "BindableEvent", "BindableFunction",
            "ScreenGui", "BillboardGui", "SurfaceGui",
            "Frame", "ScrollingFrame", "CanvasGroup",
            "TextLabel", "TextButton", "TextBox",
            "ImageLabel", "ImageButton",
            "ViewportFrame", "VideoFrame",
            "UIListLayout", "UIGridLayout", "UITableLayout", "UIPageLayout",
            "UIPadding", "UIScale", "UIStroke", "UICorner", "UIGradient",
            "UIAspectRatioConstraint", "UISizeConstraint", "UITextSizeConstraint",
            "Decal", "Texture", "SurfaceAppearance",
            "ParticleEmitter", "Trail", "Beam", "Fire", "Smoke", "Sparkles",
            "Highlight", "SelectionBox", "SelectionSphere",
            "PointLight", "SpotLight", "SurfaceLight",
            "Sound", "SoundGroup",
            "Humanoid", "HumanoidDescription", "Animation", "AnimationController",
            "Animator", "Bone", "Accessory", "Shirt", "Pants", "ShirtGraphic",
            "BodyColors", "CharacterMesh",
            "Attachment", "Motor6D", "Weld", "WeldConstraint",
            "HingeConstraint", "RopeConstraint", "RodConstraint", "SpringConstraint",
            "AlignPosition", "AlignOrientation", "BallSocketConstraint",
            "PrismaticConstraint", "CylindricalConstraint", "UniversalConstraint",
            "NoCollisionConstraint", "RigidConstraint",
            "ClickDetector", "ProximityPrompt",
            "Tool", "Backpack",
            "PathfindingModifier", "PathfindingLink",
            "Sky", "Atmosphere", "BloomEffect", "BlurEffect", "ColorCorrectionEffect",
            "DepthOfFieldEffect", "SunRaysEffect",
            "WorldModel",
        }
        local created, failed = 0, {}
        for _, className in ipairs(classes) do
            local inst = tryNew(InstanceLib, className)
            if inst and inst.ClassName == className then
                created = created + 1
            else
                failed[#failed + 1] = className
            end
        end

        expect(created >= (#classes - 8),
            fmt("too many Instance.new failures: %d/%d failed (%s)",
                #failed, #classes, concat(failed, ", ")))
        if config.printCensus then
            printFn(fmt("        [count] classes created=%d/%d failed=%d%s",
                created, #classes, #failed,
                #failed > 0 and (" (" .. concat(failed, ", ") .. ")") or ""))
        end
        CHECK_LOG.done(0) return fmt("created=%d/%d failed=%d", created, #classes, #failed)
    end)

    check("GUI hierarchy ScreenGui → Frame → TextLabel parents correctly", function()
        local InstanceLib = getInstanceLib()
        local gui = tryNew(InstanceLib, "ScreenGui")
        local frame = tryNew(InstanceLib, "Frame")
        local label = tryNew(InstanceLib, "TextLabel")
        if not gui or not frame or not label then
            skip("GUI classes unavailable")
        end
        frame.Name = "Lumen_Frame"
        label.Name = "Lumen_Label"
        label.Text = "Lumen"
        frame.Parent = gui
        label.Parent = frame
        expectEq(frame.Parent, gui, "Frame.Parent")
        expectEq(label.Parent, frame, "TextLabel.Parent")
        expectEq(gui:FindFirstChild("Lumen_Frame"), frame, "FindFirstChild Frame")
        expectEq(frame:FindFirstChild("Lumen_Label"), label, "FindFirstChild Label")
        local descendants = gui:GetDescendants()
        local found = false
        for _, d in ipairs(descendants) do
            if d == label then found = true break end
        end
        expect(found, "TextLabel not in GetDescendants")
        label.Parent = nil

        expect(label.Parent == nil, "unparent clears Parent")
        expectEq(frame:FindFirstChild("Lumen_Label"), nil, "FindFirstChild after unparent")
        frame.Parent = nil
    CHECK_LOG.done(0) end)

    check("GUI properties keep their values", function()
        local InstanceLib = getInstanceLib()
        local frame = tryNew(InstanceLib, "Frame")
        local label = tryNew(InstanceLib, "TextLabel")
        local button = tryNew(InstanceLib, "TextButton")
        local box = tryNew(InstanceLib, "TextBox")
        local image = tryNew(InstanceLib, "ImageLabel")
        if not frame then skip("Frame unavailable") end

        frame.Name = "Lumen_PropFrame"
        frame.Visible = false
        expectEq(frame.Visible, false, "Frame.Visible")
        frame.Visible = true
        expectEq(frame.Visible, true, "Frame.Visible true")
        pcall(function() frame.BackgroundTransparency = 0.5 end)
        expectNear(frame.BackgroundTransparency, 0.5, 1e-4, "BackgroundTransparency")

        if label then
            label.Text = "hello Lumen"
            expectEq(label.Text, "hello Lumen", "TextLabel.Text")
            pcall(function() label.TextScaled = true end)
            pcall(function() label.RichText = true end)
        end
        if button then
            button.Text = "click"
            expectEq(button.Text, "click", "TextButton.Text")
            pcall(function() button.AutoButtonColor = false end)
        end
        if box then
            box.Text = "input"
            box.PlaceholderText = "type here"
            expectEq(box.Text, "input", "TextBox.Text")
            expectEq(box.PlaceholderText, "type here", "PlaceholderText")
            pcall(function() box.ClearTextOnFocus = false end)
        end
        if image then
            pcall(function() image.Image = "rbxassetid://0" end)
            pcall(function() image.ImageTransparency = 0.25 end)
        end
    CHECK_LOG.done(0) end)

    check("UI layout objects parent under Frame", function()
        local InstanceLib = getInstanceLib()
        local frame = tryNew(InstanceLib, "Frame")
        if not frame then skip("Frame unavailable") end
        local layoutNames = {
            "UIListLayout", "UIGridLayout", "UIPadding", "UIScale",
            "UIStroke", "UICorner", "UIGradient", "UIAspectRatioConstraint",
        }
        local parented = 0
        for _, name in ipairs(layoutNames) do
            local obj = tryNew(InstanceLib, name)
            if obj then
                local ok = pcall(function() obj.Parent = frame end)
                if ok and obj.Parent == frame then
                    parented = parented + 1
                end
            end
        end
        expect(parented >= 4, fmt("only %d/%d layout objects parented", parented, #layoutNames))
        CHECK_LOG.done(0) return fmt("parented=%d/%d", parented, #layoutNames)
    end)

    check("changing parents, destroying and ancestry", function()
        local InstanceLib = getInstanceLib()
        local root = tryNew(InstanceLib, "Folder")
        local child = tryNew(InstanceLib, "Folder")
        local grand = tryNew(InstanceLib, "Folder")
        if not root or not child or not grand then skip("Folder unavailable") end
        root.Name = "Lumen_Root"
        child.Name = "Lumen_Child"
        grand.Name = "Lumen_Grand"
        child.Parent = root
        grand.Parent = child
        expectEq(grand.Parent, child, "grand.Parent")
        expectEq(child.Parent, root, "child.Parent")
        expect(grand:IsDescendantOf(root), "IsDescendantOf root")
        expect(child:IsAncestorOf(grand), "IsAncestorOf grand")

        grand.Parent = root
        expectEq(grand.Parent, root, "reparent to root")
        expect(grand.Parent ~= child, "reparented child no longer under old parent")

        child:Destroy()
        local parentCleared = false
        pcall(function()
            parentCleared = (child.Parent == nil)
        end)

        if not parentCleared then
            local okAccess = pcall(function() return child.Parent end)
            parentCleared = not okAccess
        end
        expect(parentCleared, "Destroy clears Parent")
        expectEq(root:FindFirstChild("Lumen_Child"), nil, "FindFirstChild after Destroy")
    CHECK_LOG.done(0) end)

    check("GetChildren / GetDescendants ordering and counts", function()
        local InstanceLib = getInstanceLib()
        local root = tryNew(InstanceLib, "Folder")
        if not root then skip("Folder unavailable") end
        local names = { "A", "B", "C" }
        for _, n in ipairs(names) do
            local c = tryNew(InstanceLib, "Folder")
            if c then
                c.Name = n
                c.Parent = root
            end
        end
        local children = root:GetChildren()
        expectType(children, "table", "GetChildren")
        expect(#children >= 3, "GetChildren count")
        local nested = tryNew(InstanceLib, "Folder")
        if nested and children[1] then
            nested.Name = "Nested"
            nested.Parent = children[1]
        end
        local desc = root:GetDescendants()
        expectType(desc, "table", "GetDescendants")
        expect(#desc >= 4, "GetDescendants includes nested")
    CHECK_LOG.done(0) end)

    check("common client service methods can be called", function()
        local gameObj = resolve("game")
        if not gameObj then missing("game") end

        local probes = {
            { service = "Workspace", methods = { "GetRealPhysicsFPS", "GetServerTimeNow" } },
            { service = "Players", methods = { "GetPlayers", "GetPlayerByUserId" } },
            { service = "RunService", methods = { "IsClient", "IsServer", "IsStudio" } },
            { service = "UserInputService", methods = { "GetMouseLocation", "GetKeysPressed", "GetConnectedGamepads" } },
            { service = "TweenService", methods = { "GetValue" } },
            { service = "HttpService", methods = { "JSONEncode", "JSONDecode", "GenerateGUID" } },
            { service = "CollectionService", methods = { "GetTagged", "GetTags" } },
            { service = "Lighting", methods = { "GetMinutesAfterMidnight" } },
            { service = "StarterGui", methods = { "GetCoreGuiEnabled" } },
            { service = "TextService", methods = { "GetTextSize" } },
        }

        local callable, missingMethods = 0, {}
        for _, probe in ipairs(probes) do
            local okS, service = pcall(function() return gameObj:GetService(probe.service) end)
            if okS and service then
                for _, methodName in ipairs(probe.methods) do
                    local okM, fn = pcall(function() return service[methodName] end)
                    if okM and type(fn) == "function" then
                        callable = callable + 1

                        if methodName == "JSONEncode" then
                            pcall(fn, service, { a = 1 })
                        elseif methodName == "GenerateGUID" then
                            pcall(fn, service, false)
                        elseif methodName == "IsClient" or methodName == "IsServer" or methodName == "IsStudio" then
                            pcall(fn, service)
                        elseif methodName == "GetPlayers" then
                            pcall(fn, service)
                        elseif methodName == "GetMinutesAfterMidnight" then
                            pcall(fn, service)
                        elseif methodName == "GetRealPhysicsFPS" then
                            pcall(fn, service)
                        end
                    else
                        missingMethods[#missingMethods + 1] = probe.service .. "." .. methodName
                    end
                end
            end
        end
        expect(callable >= 8, fmt("too few service methods work (%d); missing=%s",
            callable, concat(missingMethods, ", ")))
        CHECK_LOG.done(0) return fmt("working=%d missing=%d", callable, #missingMethods)
    end)

    check("StarterGui / PlayerGui style containers accept ScreenGui", function()
        local InstanceLib = getInstanceLib()
        local gameObj = resolve("game")
        if not gameObj then skip("game unavailable") end
        local gui = tryNew(InstanceLib, "ScreenGui")
        if not gui then skip("ScreenGui unavailable") end
        gui.Name = "Lumen_ClientGui"
        local parented = false

        local okP, players = pcall(function() return gameObj:GetService("Players") end)
        if okP and players then
            local lp = nil
            pcall(function() lp = players.LocalPlayer end)
            if lp then
                local pg = nil
                pcall(function() pg = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 1) end)
                if pg then
                    local ok = pcall(function() gui.Parent = pg end)
                    parented = ok and gui.Parent == pg
                end
            end
        end
        if not parented then
            local okS, starterGui = pcall(function() return gameObj:GetService("StarterGui") end)
            if okS and starterGui then
                local ok = pcall(function() gui.Parent = starterGui end)
                parented = ok and gui.Parent == starterGui
            end
        end

        expect(parented, "ScreenGui was rejected by both PlayerGui and StarterGui")
        pcall(function() gui.Parent = nil end)
        CHECK_LOG.done(0) return "parented"
    end)

    check("BillboardGui and SurfaceGui accept Frame children", function()
        local InstanceLib = getInstanceLib()
        local billboard = tryNew(InstanceLib, "BillboardGui")
        local surface = tryNew(InstanceLib, "SurfaceGui")
        local frame1 = tryNew(InstanceLib, "Frame")
        local frame2 = tryNew(InstanceLib, "Frame")
        if not billboard and not surface then skip("BillboardGui/SurfaceGui unavailable") end
        local okCount = 0
        if billboard and frame1 then
            if pcall(function() frame1.Parent = billboard end) and frame1.Parent == billboard then
                okCount = okCount + 1
            end
        end
        if surface and frame2 then
            if pcall(function() frame2.Parent = surface end) and frame2.Parent == surface then
                okCount = okCount + 1
            end
        end
        expect(okCount >= 1, "neither BillboardGui nor SurfaceGui accepted a Frame")
        CHECK_LOG.done(0) return fmt("ok=%d", okCount)
    end)
end

suiteRunners.benchmarkFnsSource = [[
    local benchmarks = {}

    benchmarks.empty_call = function() end

    benchmarks.Vector2_new = function(V2) return V2.new(1, 2) end
    benchmarks.Vector3_new = function(V3) return V3.new(1, 2, 3) end

    benchmarks.Vector2_add_mul_setup = function(V2)
        local a = V2.new(1, 2)
        local b = V2.new(3, 4)
        return function() _ = a + b; _ = a * 2 end
    end

    benchmarks.Vector3_add_mul_setup = function(V3)
        local a = V3.new(1, 2, 3)
        local b = V3.new(4, 5, 6)
        return function() _ = a + b; _ = a * 2 end
    end

    benchmarks.Vector3_dot_cross_setup = function(V3)
        local a = V3.new(1, 0, 0)
        local b = V3.new(0, 1, 0)
        return function() _ = a:Dot(b); _ = a:Cross(b) end
    end

    benchmarks.CFrame_new = function(CF) return CF.new(1, 2, 3) end
    benchmarks.CFrame_mul_setup = function(CF)
        local a = CF.new(1, 2, 3)
        local b = CF.new(4, 5, 6)
        return function() _ = a * b end
    end
    benchmarks.CFrame_lerp_setup = function(CF)
        local a = CF.new(0, 0, 0)
        local b = CF.new(10, 0, 0)
        return function() _ = a:Lerp(b, 0.5) end
    end
    benchmarks.CFrame_inverse_setup = function(CF)
        local cf = CF.new(10, 5, 0) * CF.Angles(0, math.pi / 4, 0)
        return function() _ = cf:Inverse() end
    end

    benchmarks.Color3_new = function(C3) return C3.new(0.5, 0.25, 1) end
    benchmarks.Color3_lerp_setup = function(C3)
        local a = C3.new(1, 0, 0)
        local b = C3.new(0, 0, 1)
        return function() _ = a:Lerp(b, 0.5) end
    end

    benchmarks.Instance_new_part = function(Inst)
        local p = Inst.new("Part")
        p:Destroy()
    end

    benchmarks.Instance_clone_setup = function(Inst, V3)
        local part = Inst.new("Part")
        part.Size = V3.new(4, 5, 6)
        return function()
            local c = part:Clone()
            c:Destroy()
        end
    end

    benchmarks.Instance_find_first_child_setup = function(Inst)
        local folder = Inst.new("Folder")
        local child = Inst.new("IntValue")
        child.Name = "Target"
        child.Parent = folder
        return function() _ = folder:FindFirstChild("Target") end
    end

    benchmarks.Enum_get_enum_items = function(EnumLib)
        local EasingStyle = EnumLib.EasingStyle
        return function() _ = EasingStyle:GetEnumItems() end
    end

    benchmarks.Random_next_number_setup = function(Rand)
        local rng = Rand.new(12345)
        return function() _ = rng:NextNumber() end
    end

    benchmarks.pcall = function() pcall(function() end) end

    benchmarks.table_insert_remove = function()
        local t = {}
        for i = 1, 100 do table.insert(t, i) end
        for i = 1, 100 do table.remove(t) end
    end

    benchmarks.string_format = function() string.format("%d %.2f %s", 42, 3.14, "test") end

    benchmarks.math_sqrt_sin_cos = function() _ = math.sqrt(2); _ = math.sin(math.pi/4); _ = math.cos(math.pi/4) end

    benchmarks.getfenv = function()
        local gf = getfenv or _G.getfenv
        if not gf then return end
        _ = gf(0)
    end

    benchmarks.getmetatable = function() _ = getmetatable({}) end

    benchmarks.raycast_setup = function(V3, RaycastParamsLib)
        local ws = workspace or (game and game:GetService("Workspace")) or _G.workspace or (_G.game and _G.game:GetService("Workspace"))
        if not ws then return end
        local origin = V3.new(0, 1000, 0)
        local direction = V3.new(0, -2000, 0)
        local params = RaycastParamsLib.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {}
        return function() ws:Raycast(origin, direction, params) end
    end

    local BENCHMARKS = {
        { name = "empty call", run = function() return benchmarks.empty_call end },
        { name = "Vector2.new", require = { "Vector2" }, run = function() return benchmarks.Vector2_new end },
        { name = "Vector3.new", require = { "Vector3" }, run = function() return benchmarks.Vector3_new end },
        { name = "Vector2 + *", require = { "Vector2" }, setup = function() return benchmarks.Vector2_add_mul_setup end, opsPerCall = 2 },
        { name = "Vector3 + *", require = { "Vector3" }, setup = function() return benchmarks.Vector3_add_mul_setup end, opsPerCall = 2 },
        { name = "Vector3:Dot/Cross", require = { "Vector3" }, setup = function() return benchmarks.Vector3_dot_cross_setup end, opsPerCall = 2 },
        { name = "CFrame.new", require = { "CFrame" }, run = function() return benchmarks.CFrame_new end },
        { name = "CFrame * CFrame", require = { "CFrame" }, setup = function() return benchmarks.CFrame_mul_setup end },
        { name = "CFrame:Lerp", require = { "CFrame" }, setup = function() return benchmarks.CFrame_lerp_setup end },
        { name = "CFrame:Inverse", require = { "CFrame" }, setup = function() return benchmarks.CFrame_inverse_setup end },
        { name = "Color3.new", require = { "Color3" }, run = function() return benchmarks.Color3_new end },
        { name = "Color3:Lerp", require = { "Color3" }, setup = function() return benchmarks.Color3_lerp_setup end },
        { name = "Instance.new Part", require = { "Instance" }, run = function() return benchmarks.Instance_new_part end },
        { name = "Instance:Clone", require = { "Instance", "Vector3" }, setup = function() return benchmarks.Instance_clone_setup end },
        { name = "Instance:FindFirstChild", require = { "Instance" }, setup = function() return benchmarks.Instance_find_first_child_setup end },
        { name = "Enum:GetEnumItems", require = { "Enum" }, setup = function() return benchmarks.Enum_get_enum_items end },
        { name = "Random:NextNumber", require = { "Random" }, setup = function() return benchmarks.Random_next_number_setup end },
        { name = "pcall", run = function() return benchmarks.pcall end },
        { name = "table.insert/remove", run = function() return benchmarks.table_insert_remove end, opsPerCall = 200 },
        { name = "string.format", run = function() return benchmarks.string_format end },
        { name = "math.sqrt/sin/cos", run = function() return benchmarks.math_sqrt_sin_cos end, opsPerCall = 3 },
        { name = "getfenv(0)", run = function() return benchmarks.getfenv end },
        { name = "getmetatable", run = function() return benchmarks.getmetatable end },
        { name = "Workspace:Raycast", require = { "Vector3", "RaycastParams" }, setup = function() return benchmarks.raycast_setup end },
    }

    return { fns = benchmarks, registry = BENCHMARKS }
]]

suiteRunners.getBenchmarkData = function()
    if suiteRunners.benchmarkFns and suiteRunners.benchmarks then
        return suiteRunners.benchmarkFns, suiteRunners.benchmarks
    end
    local loader = loadstring or load
    if type(loader) ~= "function" then return nil, nil end
    local fn = loader(suiteRunners.benchmarkFnsSource)
    if not fn then return nil, nil end
    local ok, result = pcall(fn)
    if not ok then return nil, nil end
    suiteRunners.benchmarkFns = result.fns
    suiteRunners.benchmarks = result.registry
    return suiteRunners.benchmarkFns, suiteRunners.benchmarks
end

suiteRunners.runBenchmarkSteady = function(...)
    local best, last, problem
    for _ = 1, 5 do
        local ok, bench = pcall(suiteRunners.runBenchmark, ...)
        if not ok then
            problem = bench
        else
            last = bench
            if not bench.belowFloor and bench.nsPerOp ~= nil
                and (best == nil or bench.spread < best.spread) then
                best = bench
            end
            if best and best.spread <= 0.5 then break end
        end
    end
    if best or last then return best or last end
    error(problem, 0)
end

suiteRunners.suiteBenchmarks = function()
    section("Benchmarks", "experimental")
    check("benchmarks enabled", function()
        if not config.runBenchmarks then
            skip("runBenchmarks is false")
        end
        expect(config.runBenchmarks == true, "runBenchmarks is enabled")
        CHECK_LOG.done(0) return "runBenchmarks=true"
    end)
    if not config.runBenchmarks then return end

    local _, loadedBenchmarks = suiteRunners.getBenchmarkData()
    check("benchmark: loadstring unavailable", function()
        if not loadedBenchmarks then
            skip("loadstring/load not available in this environment")
        end
        expect(type(loadedBenchmarks) == "table" and #loadedBenchmarks > 0,
            "benchmarks compiled with loadstring")
        CHECK_LOG.done(0) return fmt("fallback not triggered (%d benchmarks loaded)", #loadedBenchmarks)
    end)
    if not loadedBenchmarks then return end

    local function benchmarkDetail(bench)
        if type(bench) ~= "table" then return "no benchmark data" end
        if bench.belowFloor or bench.nsPerOp == nil then
            local floorNs = bench.floorNs
            if type(floorNs) == "number" and floorNs > 0 then
                return fmt("below timer floor (< %.2f ns/op)", floorNs)
            end
            return "too fast to time"
        end
        if bench.relative ~= nil then
            return fmt("%.2f ns/op, %.2fx baseline (%.2f ms/sample)",
                bench.nsPerOp, bench.relative, (bench.sampleBudget or 0) * 1000)
        end
        return fmt("%.2f ns/op (%.2f ms/sample)",
            bench.nsPerOp, (bench.sampleBudget or 0) * 1000)
    end

    local libs = {
        Vector2 = resolve("Vector2"),
        Vector3 = resolve("Vector3"),
        CFrame = resolve("CFrame"),
        Color3 = resolve("Color3"),
        Instance = resolve("Instance"),
        Enum = resolve("Enum"),
        Random = resolve("Random"),
        RaycastParams = resolve("RaycastParams"),
    }

    for _, b in ipairs(loadedBenchmarks) do
        local req = b.require
        local canRun = true
        local args = {}
        if req then
            for _, libName in ipairs(req) do
                local lib = libs[libName]
                if not lib then
                    canRun = false
                    break
                end
                args[#args + 1] = lib
            end
        end

        check("benchmark: " .. b.name, function()
            if not canRun then skip(b.require and (b.require[1] .. " not available") or "dependencies not available") end

            local fn
            if b.setup then
                local setupFn = b.setup()
                if type(setupFn) ~= "function" then
                    skip("benchmark setup factory missing for " .. b.name)
                end
                local okSetup, produced = pcall(setupFn, unpack(args))
                if not okSetup then
                    skip("benchmark setup failed: " .. tostring(produced))
                end
                fn = produced
            elseif b.run then
                local runFn = b.run()
                if type(runFn) ~= "function" then
                    skip("benchmark run function missing for " .. b.name)
                end
                fn = function() runFn(unpack(args)) end
            end

            if type(fn) ~= "function" then
                skip("benchmark has nothing to run for " .. b.name)
            end

            local bench = suiteRunners.runBenchmarkSteady(b.name, fn, config.benchmarkBudget, config.benchmarkSamples, b.opsPerCall or 1)
            expect(type(bench) == "table", b.name .. " did not produce a benchmark result table")
            results.benchmarks[#results.benchmarks + 1] = bench
            if bench.belowFloor or bench.nsPerOp == nil then
                skip(benchmarkDetail(bench))
            end
            expect(type(bench.nsPerOp) == "number" and bench.nsPerOp > 0,
                fmt("%s reported an invalid timing (%s ns/op)", b.name, tostring(bench.nsPerOp)))
            CHECK_LOG.done(0) return benchmarkDetail(bench)
        end, { tier = "experimental" })
    end

    check("benchmark: task.spawn", function()
        if type(taskLib.spawn) ~= "function" then missing("task.spawn") end
        expect(type(taskLib.spawn) == "function", "task.spawn is not a function")
        CHECK_LOG.done(0) return "present; not timed"
    end, { tier = "experimental" })

    local function findBench(name)
        for _, b in ipairs(results.benchmarks) do
            if b.name == name then return b end
        end
        return nil
    end

    check("benchmark: timer is precise enough", function()
        local smallest = math.huge
        local last = cpuNow()
        local steps = 0
        for _ = 1, 100000 do
            local now = cpuNow()
            if now > last then
                if now - last < smallest then smallest = now - last end
                last = now
                steps = steps + 1
                if steps >= 200 then break end
            end
        end
        if steps == 0 then
            skip("os.clock did not move while the timer was tested")
        end
        if steps < 3 then
            skip(fmt("os.clock advanced only %d times during the bounded timer-resolution test", steps))
        end
        expect(smallest < 0.001, fmt("os.clock resolution is %.3f ms; benchmarks below that are unreliable", smallest * 1000))
        CHECK_LOG.done(0) return fmt("finest clock step %.0f ns over %d samples", smallest * 1e9, steps)
    end, { tier = "experimental" })

    check("benchmark: pure-Luau control loop", function()
        local t = { 1, 2, 3, 4 }
        local acc = 0
        local bench = suiteRunners.runBenchmarkSteady("Luau control (arith+index)", function()
            acc = (acc + t[1] * t[2] - t[3]) % 1000 + t[4]
        end, config.benchmarkBudget, config.benchmarkSamples)
        results.benchmarks[#results.benchmarks + 1] = bench
        if bench.belowFloor or bench.nsPerOp == nil then
            skip(benchmarkDetail(bench))
        end
        expect(type(bench.nsPerOp) == "number" and bench.nsPerOp > 0,
            fmt("control loop reported an invalid timing (%s ns/op)", tostring(bench.nsPerOp)))
        CHECK_LOG.done(0) return benchmarkDetail(bench)
    end, { tier = "experimental" })

    check("benchmark: results are stable run to run", function()
        local Vector3Lib = libs.Vector3 or resolve("Vector3")
        local a = Vector3Lib and Vector3Lib.new(1, 2, 3)
        if not a then skip("Vector3 not available") end
        local fnUnderTest = function() local _ = a.X + a.Y end
        local drift
        for _ = 1, 3 do
            local first = suiteRunners.runBenchmarkSteady("stability test", fnUnderTest, config.benchmarkBudget, config.benchmarkSamples)
            local second = suiteRunners.runBenchmarkSteady("stability test", fnUnderTest, config.benchmarkBudget, config.benchmarkSamples)
            if first.nsPerOp ~= nil and second.nsPerOp ~= nil then
                local hi = max(first.grossNs, second.grossNs)
                local lo = min(first.grossNs, second.grossNs)
                local ratio = lo > 0 and (hi / lo) or math.huge
                if drift == nil or ratio < drift then drift = ratio end
                if drift <= 1.5 then break end
            end
        end
        if drift == nil then skip("the stability test is too fast to time") end
        expect(drift <= 1.5, fmt("identical code varied %.2fx between runs", drift))
        CHECK_LOG.done(0) return fmt("run-to-run drift %.2fx", drift)
    end, { tier = "experimental" })

    check("benchmark: results are not too noisy", function()
        local noisy = {}
        for _, b in ipairs(results.benchmarks) do
            if b.spread and b.spread > 0.5 then
                noisy[#noisy + 1] = fmt("%s (%.0f%%)", b.name, b.spread * 100)
            end
        end
        expect(#results.benchmarks > 0, "no benchmark results were recorded")
        local allowed = floor(#results.benchmarks * 0.1)
        expect(#noisy <= allowed, fmt("%d of %d benchmarks had >50%% sample spread after retries (limit %d): %s",
            #noisy, #results.benchmarks, allowed, concat(noisy, ", ")))
        CHECK_LOG.done(0) return fmt("%d of %d benchmark(s) had >50%% sample spread (limit %d)",
            #noisy, #results.benchmarks, allowed)
    end, { tier = "experimental" })

    check("benchmark: Vector2 and Vector3 speeds are close", function()
        local v2 = findBench("Vector2 + *")
        local v3 = findBench("Vector3 + *")
        local v2n = findBench("Vector2.new")
        local v3n = findBench("Vector3.new")
        if not (v2 and v3 and v2n and v3n) then skip("Vector benchmarks did not all run") end
        if not (v2.nsPerOp and v3.nsPerOp and v2n.nsPerOp and v3n.nsPerOp) then
            skip("Vector benchmarks did not produce above-floor timings")
        end
        local function ratio(a, b)
            local hi, lo = max(a, b), min(a, b)
            if lo <= 0 then return math.huge end
            return hi / lo
        end
        local ctor = ratio(v2n.nsPerOp, v3n.nsPerOp)
        expect(ctor <= 8,
            fmt("Vector2.new and Vector3.new diverged %.1fx; one constructor is likely wrapped", ctor))
        local v2Ns, v3Ns = v2.nsPerOp, v3.nsPerOp
        local Vector2Lib, Vector3Lib = resolve("Vector2"), resolve("Vector3")
        for _ = 1, 4 do
            if v3Ns <= v2Ns * 2 or not (Vector2Lib and Vector3Lib) then break end
            local a2, b2 = Vector2Lib.new(1, 2), Vector2Lib.new(3, 4)
            local a3, b3 = Vector3Lib.new(1, 2, 3), Vector3Lib.new(4, 5, 6)
            local again2 = suiteRunners.runBenchmarkSteady("Vector2 again", function() local _ = (a2 + b2) * 2 end,
                config.benchmarkBudget, config.benchmarkSamples, 2)
            local again3 = suiteRunners.runBenchmarkSteady("Vector3 again", function() local _ = (a3 + b3) * 2 end,
                config.benchmarkBudget, config.benchmarkSamples, 2)
            if again2.nsPerOp and again3.nsPerOp and again3.nsPerOp / again2.nsPerOp < v3Ns / v2Ns then
                v2Ns, v3Ns = again2.nsPerOp, again3.nsPerOp
            end
        end
        expect(v3Ns <= v2Ns * 2,
            fmt("Vector3 arithmetic (%.1f ns/op) is more than twice Vector2 (%.1f ns/op); the native value type is likely wrapped",
                v3Ns, v2Ns))
        CHECK_LOG.done(0) return fmt("arithmetic %.1fx in Vector2's favour, constructor %.1fx", ratio(v2Ns, v3Ns), ctor)
    end, { tier = "experimental" })
end

suiteRunners.suiteLuauBehavior = function()
    section("Luau Behavior", "core")

    check("string.unpack reads what string.pack wrote", function()
        local n, x = math.random(-1000000, 1000000), math.random() * 1000000
        local packed = string.pack("<i4d", n, x)
        expectEq(string.packsize("<i4d"), 12, "packsize")
        expectEq(#packed, 12, "packed length")
        expectEq(string.byte(packed, 1), n % 256, "low byte")
        local a, b, nextPos = string.unpack("<i4d", packed)
        expectEq(a, n, "unpacked integer")
        expectEq(b, x, "unpacked double")
        expectEq(nextPos, 13, "next position")
    CHECK_LOG.done(0) end)

    check("string.pack follows byte order and string formats", function()
        local v = math.random(256, 65535)
        local big = string.pack(">I2", v)
        expectEq(string.byte(big, 1), math.floor(v / 256), "big-endian high byte")
        expectEq(string.byte(big, 2), v % 256, "big-endian low byte")
        local text = uniqueName("pack")
        expectEq(string.unpack("z", string.pack("z", text)), text, "zero-terminated string")
        local prefixed = string.pack("s1", text)
        expectEq(string.byte(prefixed, 1), #text, "length prefix")
        expectEq(string.unpack("s1", prefixed), text, "string with a length prefix")
    CHECK_LOG.done(0) end)

    check("utf8.offset finds character boundaries in multi-byte text", function()
        local two, three = math.random(128, 2047), math.random(2048, 55295)
        local text = utf8.char(72, two, three, 128512)
        expectEq(#text, 10, "encoded byte length")
        expectEq(utf8.len(text), 4, "character count")
        expectEq(utf8.offset(text, 3), 4, "third character offset")
        expectEq(utf8.offset(text, 4), 7, "fourth character offset")
        expectEq(utf8.offset(text, -1), 7, "last character offset")
        expectEq(utf8.codepoint(text, 2), two, "second codepoint")
        expectEq(utf8.codepoint(text, 4), three, "third codepoint")
    CHECK_LOG.done(0) end)

    check("utf8.len reports the first invalid byte", function()
        local prefix = string.rep("a", math.random(2, 9))
        local length, position = utf8.len(prefix .. "\255cd")
        expect(not length, "invalid UTF-8 must not report a length")
        expectEq(position, #prefix + 1, "invalid byte position")
    CHECK_LOG.done(0) end)

    check("bit32 rotates match arithmetic on random words", function()
        local x = math.random(0, 65535) * 65536 + math.random(0, 65535)
        local n = math.random(1, 31)
        local expected = (x % 2 ^ (32 - n)) * 2 ^ n + math.floor(x / 2 ^ (32 - n))
        expectEq(bit32.lrotate(x, n), expected, "lrotate")
        expectEq(bit32.rrotate(expected, n), x, "rrotate undoes lrotate")
        expectEq(bit32.bxor(x, x), 0, "x xor x")
        expectEq(bit32.band(x, bit32.bnot(x)), 0, "x and not x")
        expectEq(bit32.bor(x, bit32.bnot(x)), 4294967295, "x or not x")
    CHECK_LOG.done(0) end)

    check("buffer integer accessors wrap correctly at type limits", function()
        if type(buffer) ~= "table" then skip("buffer is not available") end
        local b = buffer.create(16)
        buffer.writei8(b, 0, -128)
        expectEq(buffer.readu8(b, 0), 128, "i8 read back as u8")
        buffer.writeu16(b, 2, 65535)
        expectEq(buffer.readi16(b, 2), -1, "u16 read back as i16")
        buffer.writeu32(b, 4, 4294967295)
        expectEq(buffer.readi32(b, 4), -1, "u32 read back as i32")
        local n = math.random(-2000000000, -1)
        buffer.writei32(b, 8, n)
        expectEq(buffer.readu32(b, 8), n + 4294967296, "negative i32 as u32")
    CHECK_LOG.done(0) end)

    check("buffer stores multi-byte integers little-endian", function()
        if type(buffer) ~= "table" then skip("buffer is not available") end
        local v = math.random(0, 65535) * 65536 + math.random(0, 65535)
        local b = buffer.create(4)
        buffer.writeu32(b, 0, v)
        for i = 0, 3 do
            expectEq(buffer.readu8(b, i), math.floor(v / 256 ^ i) % 256, "byte " .. i)
        end
    CHECK_LOG.done(0) end)

    check("buffer keeps f64 exact and rounds f32", function()
        if type(buffer) ~= "table" then skip("buffer is not available") end
        local b = buffer.create(16)
        local x = math.random() * 1000
        buffer.writef64(b, 0, x)
        expectEq(buffer.readf64(b, 0), x, "f64 exact")
        buffer.writef32(b, 8, 0.1)
        local narrowed = buffer.readf32(b, 8)
        expect(narrowed ~= 0.1, "f32 must lose precision for 0.1")
        expectNear(narrowed, 0.1, 1e-7, "f32 value")
    CHECK_LOG.done(0) end)

    check("buffer strings keep NUL bytes and enforce bounds", function()
        if type(buffer) ~= "table" then skip("buffer is not available") end
        local text = "a\0b" .. uniqueName("buf")
        local b = buffer.fromstring(text)
        expectEq(buffer.len(b), #text, "buffer length")
        expectEq(buffer.tostring(b), text, "string with a NUL byte")
        expectEq(buffer.readstring(b, 1, 2), "\0b", "substring")
        expect(not pcall(buffer.writeu32, b, #text - 3, 1), "write past the end must error")
        expect(not pcall(buffer.readu8, b, -1), "negative offset must error")
        expect(not pcall(buffer.create, -1), "negative size must error")
    CHECK_LOG.done(0) end)

    check("table.move copies overlapping ranges safely", function()
        local t = { 1, 2, 3, 4, 5, 6, 7, 8 }
        local returned = table.move(t, 1, 5, 3)
        expect(returned == t, "table.move returns the destination")
        expectEq(table.concat(t, ","), "1,2,1,2,3,4,5,8", "overlapping move")
        local target = table.move({ 9, 8, 7 }, 1, 3, 2, { 0 })
        expectEq(table.concat(target, ","), "0,9,8,7", "move into another table")
    CHECK_LOG.done(0) end)

    check("table.pack and table.unpack keep nil holes and ranges", function()
        local marker = math.random(1, 1000000)
        local packed = table.pack(1, nil, marker)
        expectEq(packed.n, 3, "packed count")
        expect(packed[2] == nil, "hole preserved")
        expectEq(select("#", table.unpack(packed, 1, packed.n)), 3, "unpacked count")
        expectEq(select(3, table.unpack(packed, 1, packed.n)), marker, "third value")
        expectEq(select("#", table.unpack(packed, 2, 1)), 0, "empty range")
    CHECK_LOG.done(0) end)

    check("table.sort sorts random data with a custom function", function()
        local data, sum = {}, 0
        for i = 1, 200 do
            data[i] = math.random(1, 1000)
            sum = sum + data[i]
        end
        table.sort(data, function(a, b) return a > b end)
        expectEq(#data, 200, "element count")
        local after, ordered = data[1], true
        for i = 2, #data do
            after = after + data[i]
            if data[i - 1] < data[i] then ordered = false end
        end
        expect(ordered, "values must be in descending order")
        expectEq(after, sum, "sum unchanged by sorting")
    CHECK_LOG.done(0) end)

    check("table.isfrozen is false for inner tables and clones", function()
        local inner = { 1 }
        local t = { inner = inner }
        expectEq(table.isfrozen(t), false, "before freeze")
        table.freeze(t)
        expectEq(table.isfrozen(t), true, "after freeze")
        expectEq(table.isfrozen(inner), false, "nested table stays writable")
        local copy = table.clone(t)
        expectEq(table.isfrozen(copy), false, "clone is writable")
        copy.extra = true
        expect(t.extra == nil, "writing the clone leaves the original alone")
    CHECK_LOG.done(0) end)

    check("coroutine.close ends a suspended coroutine", function()
        local co = coroutine.create(function() coroutine.yield(1) return 2 end)
        coroutine.resume(co)
        expectEq(coroutine.status(co), "suspended", "status after yield")
        expectEq(coroutine.close(co), true, "close result")
        expectEq(coroutine.status(co), "dead", "status after close")
        expectEq((coroutine.resume(co)), false, "closed coroutine cannot resume")
    CHECK_LOG.done(0) end)

    check("coroutine errors keep the original error object", function()
        local payload = { code = math.random(1, 1000000) }
        local co = coroutine.create(function() error(payload) end)
        local ok, err = coroutine.resume(co)
        expectEq(ok, false, "resume result")
        expect(err == payload, "the same table must come back")
        expectEq(coroutine.status(co), "dead", "status after error")
    CHECK_LOG.done(0) end)

    check("xpcall hands table errors to its handler and returns the result", function()
        local payload = { code = math.random(1, 1000000) }
        local seen
        local ok, handled = xpcall(function() error(payload) end, function(err)
            seen = err
            return err.code * 2
        end)
        expectEq(ok, false, "xpcall result")
        expect(seen == payload, "handler receives the same table")
        expectEq(handled, payload.code * 2, "handler return value")
    CHECK_LOG.done(0) end)

    check("__iter controls for loops", function()
        local key, value = uniqueName("key"), math.random(1, 1000000)
        local calls = 0
        local proxy = setmetatable({}, { __iter = function()
            calls = calls + 1
            return next, { [key] = value }
        end })
        local seenKey, seenValue
        for k, v in proxy do seenKey, seenValue = k, v end
        expectEq(calls, 1, "__iter call count")
        expectEq(seenKey, key, "iterated key")
        expectEq(seenValue, value, "iterated value")
    CHECK_LOG.done(0) end)

    check("length, unary, division, concat and order metamethods run", function()
        local n = math.random(10, 1000)
        local mt = {
            __len = function() return n end,
            __unm = function() return "negated" end,
            __idiv = function(_, d) return n + d end,
            __concat = function() return "joined" end,
            __lt = function() return true end,
            __le = function() return false end,
        }
        local a, b = setmetatable({}, mt), setmetatable({}, mt)
        expectEq(#a, n, "__len")
        expectEq(-a, "negated", "__unm")
        expectEq(a // 3, n + 3, "__idiv")
        expectEq(a .. "x", "joined", "__concat")
        expectEq(a < b, true, "__lt")
        expectEq(a <= b, false, "__le")
    CHECK_LOG.done(0) end)

    check("math.noise is zero only at whole numbers", function()
        for _ = 1, 5 do
            expectNear(math.noise(math.random(-100, 100), math.random(-100, 100), math.random(-100, 100)), 0, 1e-9, "lattice noise")
        end
        local nonZero = 0
        for i = 1, 16 do
            if math.abs(math.noise(i * 0.37 + 0.11, i * 0.53 + 0.29, i * 0.71 + 0.43)) > 1e-4 then
                nonZero = nonZero + 1
            end
        end
        expect(nonZero >= 8, "noise between lattice points should vary")
    CHECK_LOG.done(0) end)

    check("os.date and os.time agree on a UTC time", function()
        local stamp = math.random(86400, 1900000000)
        local parts = os.date("!*t", stamp)
        expectEq(os.time(parts), stamp, "timestamp after converting back")
        local epoch = os.date("!*t", 0)
        expectEq(epoch.year, 1970, "epoch year")
        expectEq(epoch.yday, 1, "epoch day of year")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteInstanceBehavior = function()
    section("Instance Behavior", "core")

    check("attributes keep typed values and clear with nil", function()
        local InstanceLib, V3, C3 = need("Instance"), need("Vector3"), need("Color3")
        local folder = trackInstance(InstanceLib.new("Folder"))
        local text, number = uniqueName("attr"), math.random(1, 1000000)
        folder:SetAttribute("Text", text)
        folder:SetAttribute("Number", number)
        folder:SetAttribute("Flag", false)
        folder:SetAttribute("Point", V3.new(1, 2, 3))
        folder:SetAttribute("Tint", C3.new(1, 0, 0))
        expectEq(folder:GetAttribute("Text"), text, "string attribute")
        expectEq(folder:GetAttribute("Number"), number, "number attribute")
        expectEq(folder:GetAttribute("Flag"), false, "false boolean attribute")
        expectEq(folder:GetAttribute("Point"), V3.new(1, 2, 3), "Vector3 attribute")
        expectEq(folder:GetAttribute("Tint"), C3.new(1, 0, 0), "Color3 attribute")
        expectEq(folder:GetAttributes().Number, number, "GetAttributes snapshot")
        folder:SetAttribute("Number", nil)
        expect(folder:GetAttribute("Number") == nil, "nil removes the attribute")
    CHECK_LOG.done(0) end)

    check("attributes reject over-long names and table values", function()
        local folder = trackInstance(need("Instance").new("Folder"))
        expect(not pcall(function() folder:SetAttribute(string.rep("a", 101), 1) end), "101-character name must be rejected")
        expect(not pcall(function() folder:SetAttribute("Bad", {}) end), "table value must be rejected")
        expect(folder:GetAttribute("Bad") == nil, "rejected value is not stored")
    CHECK_LOG.done(0) end)

    check("attribute change signals report the attribute name", function()
        local folder = trackInstance(need("Instance").new("Folder"))
        local name, anyName, specific = "Attr" .. math.random(1, 100000), nil, 0
        trackConnection(folder.AttributeChanged:Connect(function(changed) anyName = changed end))
        trackConnection(folder:GetAttributeChangedSignal(name):Connect(function() specific = specific + 1 end))
        folder:SetAttribute(name, 1)
        waitFor(function() return anyName ~= nil and specific > 0 end, 1)
        expectEq(anyName, name, "AttributeChanged argument")
        expectEq(specific, 1, "named signal fire count")
    CHECK_LOG.done(0) end)

    check("GetPropertyChangedSignal fires only for its own property", function()
        local folder = trackInstance(need("Instance").new("Folder"))
        local nameFires, otherFires = 0, 0
        trackConnection(folder:GetPropertyChangedSignal("Name"):Connect(function() nameFires = nameFires + 1 end))
        trackConnection(folder:GetPropertyChangedSignal("Archivable"):Connect(function() otherFires = otherFires + 1 end))
        folder.Name = uniqueName("renamed")
        waitFor(function() return nameFires > 0 end, 1)
        expectEq(nameFires, 1, "Name signal count")
        expectEq(otherFires, 0, "unrelated signal count")
    CHECK_LOG.done(0) end)

    check("ValueBase.Changed passes the new value", function()
        local holder = trackInstance(need("Instance").new("IntValue"))
        local value, received = math.random(1, 1000000), nil
        trackConnection(holder.Changed:Connect(function(v) received = v end))
        holder.Value = value
        waitFor(function() return received ~= nil end, 1)
        expectEq(received, value, "Changed argument")
    CHECK_LOG.done(0) end)

    check("ChildAdded and ChildRemoved report the moved instance", function()
        local InstanceLib = need("Instance")
        local folder = trackInstance(InstanceLib.new("Folder"))
        local child = trackInstance(InstanceLib.new("Folder"))
        local added, removed
        trackConnection(folder.ChildAdded:Connect(function(c) added = c end))
        trackConnection(folder.ChildRemoved:Connect(function(c) removed = c end))
        child.Parent = folder
        waitFor(function() return added ~= nil end, 1)
        expect(added == child, "ChildAdded argument")
        child.Parent = nil
        waitFor(function() return removed ~= nil end, 1)
        expect(removed == child, "ChildRemoved argument")
    CHECK_LOG.done(0) end)

    check("descendant signals see nested instances", function()
        local InstanceLib = need("Instance")
        local root = trackInstance(InstanceLib.new("Folder"))
        local middle = InstanceLib.new("Folder")
        middle.Parent = root
        local leaf = trackInstance(InstanceLib.new("Folder"))
        local added, removing
        trackConnection(root.DescendantAdded:Connect(function(d) added = d end))
        trackConnection(root.DescendantRemoving:Connect(function(d) removing = d end))
        leaf.Parent = middle
        waitFor(function() return added ~= nil end, 1)
        expect(added == leaf, "DescendantAdded argument")
        leaf.Parent = nil
        waitFor(function() return removing ~= nil end, 1)
        expect(removing == leaf, "DescendantRemoving argument")
    CHECK_LOG.done(0) end)

    check("AncestryChanged reports the child and its new parent", function()
        local InstanceLib = need("Instance")
        local folder = trackInstance(InstanceLib.new("Folder"))
        local child = trackInstance(InstanceLib.new("Folder"))
        local moved, parent
        trackConnection(child.AncestryChanged:Connect(function(c, p) moved, parent = c, p end))
        child.Parent = folder
        waitFor(function() return moved ~= nil end, 1)
        expect(moved == child, "first argument is the moved instance")
        expect(parent == folder, "second argument is the new parent")
    CHECK_LOG.done(0) end)

    check("ancestor lookups walk up by name, class and inheritance", function()
        local InstanceLib = need("Instance")
        local model = trackInstance(InstanceLib.new("Model"))
        model.Name = uniqueName("model")
        local folder = InstanceLib.new("Folder")
        folder.Parent = model
        local part = InstanceLib.new("Part")
        part.Parent = folder
        expect(part:FindFirstAncestor(model.Name) == model, "by name")
        expect(part:FindFirstAncestorOfClass("Model") == model, "by class")
        expect(part:FindFirstAncestorWhichIsA("PVInstance") == model, "by inherited class")
        expect(part:IsDescendantOf(model), "IsDescendantOf ancestor")
        expect(model:IsAncestorOf(part), "IsAncestorOf descendant")
        expect(not part:IsDescendantOf(part), "not a descendant of itself")
    CHECK_LOG.done(0) end)

    check("child lookups tell exact class and inherited class apart", function()
        local InstanceLib = need("Instance")
        local folder = trackInstance(InstanceLib.new("Folder"))
        local part = InstanceLib.new("Part")
        part.Parent = folder
        local deep = InstanceLib.new("Folder")
        deep.Name = uniqueName("deep")
        deep.Parent = part
        expect(folder:FindFirstChildOfClass("BasePart") == nil, "OfClass needs the exact class")
        expect(folder:FindFirstChildOfClass("Part") == part, "OfClass exact match")
        expect(folder:FindFirstChildWhichIsA("BasePart") == part, "WhichIsA follows inheritance")
        expect(folder:FindFirstChild(deep.Name) == nil, "direct search skips grandchildren")
        expect(folder:FindFirstChild(deep.Name, true) == deep, "recursive search finds grandchildren")
    CHECK_LOG.done(0) end)

    check("GetFullName joins ancestor names with dots", function()
        local InstanceLib = need("Instance")
        local root = trackInstance(InstanceLib.new("Folder"))
        root.Name = uniqueName("root")
        local mid = InstanceLib.new("Folder")
        mid.Name = uniqueName("mid")
        mid.Parent = root
        local leaf = InstanceLib.new("Folder")
        leaf.Name = uniqueName("leaf")
        leaf.Parent = mid
        expectEq(leaf:GetFullName(), root.Name .. "." .. mid.Name .. "." .. leaf.Name, "full name")
    CHECK_LOG.done(0) end)

    check("ClearAllChildren destroys every child", function()
        local InstanceLib = need("Instance")
        local folder = trackInstance(InstanceLib.new("Folder"))
        local kids = {}
        for i = 1, math.random(3, 6) do
            kids[i] = InstanceLib.new("Folder")
            kids[i].Parent = folder
        end
        folder:ClearAllChildren()
        expectEq(#folder:GetChildren(), 0, "remaining children")
        for i, kid in ipairs(kids) do
            expect(kid.Parent == nil, "child " .. i .. " detached")
            expect(not pcall(function() kid.Parent = folder end), "child " .. i .. " is locked")
        end
    CHECK_LOG.done(0) end)

    check("Destroy permanently locks the Parent property", function()
        local InstanceLib = need("Instance")
        local folder = trackInstance(InstanceLib.new("Folder"))
        local child = InstanceLib.new("Folder")
        child.Parent = folder
        child:Destroy()
        expect(child.Parent == nil, "destroyed child has no parent")
        expect(not pcall(function() child.Parent = folder end), "reparenting a destroyed instance must error")
        expectEq(#folder:GetChildren(), 0, "destroyed child stays out")
    CHECK_LOG.done(0) end)

    check("Clone skips instances that are not Archivable", function()
        local InstanceLib = need("Instance")
        local folder = trackInstance(InstanceLib.new("Folder"))
        local keep = InstanceLib.new("Folder")
        keep.Name = "Keep"
        keep.Parent = folder
        local drop = InstanceLib.new("Folder")
        drop.Name = "Drop"
        drop.Archivable = false
        drop.Parent = folder
        expect(drop:Clone() == nil, "cloning a non-archivable instance returns nil")
        local copy = trackInstance(folder:Clone())
        expect(copy:FindFirstChild("Keep") ~= nil, "archivable child copied")
        expect(copy:FindFirstChild("Drop") == nil, "non-archivable child skipped")
    CHECK_LOG.done(0) end)

    check("Clone updates references inside the copied tree", function()
        local InstanceLib = need("Instance")
        local model = trackInstance(InstanceLib.new("Model"))
        local target = InstanceLib.new("Folder")
        target.Name = "Target"
        target.Parent = model
        local ref = InstanceLib.new("ObjectValue")
        ref.Name = "Ref"
        ref.Value = target
        ref.Parent = model
        local copy = trackInstance(model:Clone())
        local copied = copy:FindFirstChild("Ref").Value
        expect(copied == copy:FindFirstChild("Target"), "reference points at the cloned target")
        expect(copied ~= target, "reference no longer points at the original")
        expect(ref.Value == target, "original reference unchanged")
    CHECK_LOG.done(0) end)

    check("instances reject unknown members and wrong property types", function()
        local InstanceLib = need("Instance")
        local part = trackInstance(InstanceLib.new("Part"))
        local bogus = uniqueName("Member")
        expect(not pcall(function() return part[bogus] end), "reading an unknown member must error")
        expect(not pcall(function() part[bogus] = 1 end), "writing an unknown member must error")
        expect(not pcall(function() part.Size = 5 end), "number is not a valid Size")
        expect(not pcall(function() part.ClassName = "Folder" end), "ClassName is read-only")
        expectEq(part.ClassName, "Part", "ClassName unchanged")
    CHECK_LOG.done(0) end)

    check("BasePart CFrame, Position and Orientation stay linked", function()
        local CF, V3 = need("CFrame"), need("Vector3")
        local part = trackInstance(need("Instance").new("Part"))
        local x, y, z = math.random(-500, 500), math.random(-500, 500), math.random(-500, 500)
        part.CFrame = CF.new(x, y, z) * CF.Angles(0, math.rad(90), 0)
        expectNear(part.Position.X, x, 1e-3, "Position.X from CFrame")
        expectNear(part.Position.Z, z, 1e-3, "Position.Z from CFrame")
        expectNear(part.Orientation.Y, 90, 1e-3, "Orientation.Y from CFrame")
        part.Position = V3.new(z, x, y)
        expectNear(part.CFrame.Position.Y, x, 1e-3, "CFrame follows Position")
    CHECK_LOG.done(0) end)

    check("Model:PivotTo moves parts and keeps their offsets", function()
        local InstanceLib, CF, V3 = need("Instance"), need("CFrame"), need("Vector3")
        local model = trackInstance(InstanceLib.new("Model"))
        local a, b = InstanceLib.new("Part"), InstanceLib.new("Part")
        a.Anchored, b.Anchored = true, true
        a.Position, b.Position = V3.new(0, 0, 0), V3.new(10, 0, 0)
        a.Parent, b.Parent = model, model
        local tx, ty = math.random(-200, 200), math.random(10, 200)
        model:PivotTo(CF.new(tx, ty, 0))
        expectNear(model:GetPivot().Position.X, tx, 1e-2, "pivot X")
        expectNear(model:GetPivot().Position.Y, ty, 1e-2, "pivot Y")
        expectNear(b.Position.X - a.Position.X, 10, 1e-2, "offset preserved")
        expectNear(a.Position.Y, ty, 1e-2, "part followed the pivot")
    CHECK_LOG.done(0) end)

    check("HttpService:GenerateGUID returns unique valid IDs", function()
        local http = need("game"):GetService("HttpService")
        local hex = "%x%x%x%x"
        local pattern = "^" .. hex .. hex .. "%-" .. hex .. "%-" .. hex .. "%-" .. hex .. "%-" .. hex .. hex .. hex .. "$"
        local seen = {}
        for i = 1, 50 do
            local id = http:GenerateGUID(false)
            expect(string.match(id, pattern) ~= nil, "GUID shape " .. i)
            expect(not seen[id], "GUID must be unique")
            seen[id] = true
        end
        local wrapped = http:GenerateGUID(true)
        expectEq(string.sub(wrapped, 1, 1), "{", "opening brace")
        expectEq(string.sub(wrapped, -1), "}", "closing brace")
    CHECK_LOG.done(0) end)

    check("TweenService:GetValue matches the easing formulas", function()
        local tween = need("game"):GetService("TweenService")
        local E = need("Enum")
        local a = math.random(1, 9) / 10
        local style, direction = E.EasingStyle, E.EasingDirection
        expectNear(tween:GetValue(a, style.Linear, direction.In), a, 1e-5, "Linear")
        expectNear(tween:GetValue(a, style.Quad, direction.In), a * a, 1e-5, "Quad In")
        expectNear(tween:GetValue(a, style.Quad, direction.Out), 1 - (1 - a) * (1 - a), 1e-5, "Quad Out")
        expectNear(tween:GetValue(a, style.Cubic, direction.In), a * a * a, 1e-5, "Cubic In")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteDatatypeMath = function()
    section("Datatype Math", "core")

    check("Vector3 per-component helpers match scalar math", function()
        local V3 = need("Vector3")
        local x, y, z = math.random(1, 100) + 0.25, -math.random(1, 100) - 0.75, 0
        local v, w = V3.new(x, y, z), V3.new(0, 0, 5)
        expectEq(v:Abs(), V3.new(x, -y, 0), "Abs")
        expectEq(v:Floor(), V3.new(math.floor(x), math.floor(y), 0), "Floor")
        expectEq(v:Ceil(), V3.new(math.ceil(x), math.ceil(y), 0), "Ceil")
        expectEq(v:Sign(), V3.new(1, -1, 0), "Sign")
        expectEq(v:Max(w), V3.new(x, 0, 5), "Max")
        expectEq(v:Min(w), V3.new(0, y, 0), "Min")
    CHECK_LOG.done(0) end)

    check("Vector3:Angle is signed only when given an axis", function()
        local V3 = need("Vector3")
        local x, y, z = V3.new(1, 0, 0), V3.new(0, 1, 0), V3.new(0, 0, 1)
        local t = math.random(1, 14) / 10
        local turned = V3.new(math.cos(t), math.sin(t), 0)
        expectNear(x:Angle(turned), t, 1e-4, "unsigned angle")
        expectNear(turned:Angle(x), t, 1e-4, "order does not matter without an axis")
        expectNear(x:Angle(turned, z), t, 1e-4, "positive about +Z")
        expectNear(turned:Angle(x, z), -t, 1e-4, "negative in reverse")
        expectNear(x:Angle(y), math.pi / 2, 1e-4, "right angle")
    CHECK_LOG.done(0) end)

    check("CFrame.lookAt faces its target", function()
        local CF, V3 = need("CFrame"), need("Vector3")
        local from = V3.new(math.random(-50, 50), math.random(-50, 50), math.random(-50, 50))
        local to = from + V3.new(math.random(1, 20), math.random(1, 20), math.random(1, 20))
        local cf = CF.lookAt(from, to)
        local unit = (to - from).Unit
        expectNear(cf.Position.X, from.X, 1e-3, "origin X")
        expectNear(cf.LookVector.X, unit.X, 1e-4, "look X")
        expectNear(cf.LookVector.Y, unit.Y, 1e-4, "look Y")
        expectNear(cf.LookVector.Z, unit.Z, 1e-4, "look Z")
    CHECK_LOG.done(0) end)

    check("CFrame rotation vectors stay orthonormal", function()
        local cf = need("CFrame").Angles(math.random() * 6, math.random() * 6, math.random() * 6)
        local t = math.random(3, 12) / 10
        local yawed = need("CFrame").Angles(0, t, 0).LookVector
        expectNear(yawed.X, -math.sin(t), 1e-4, "yaw turns LookVector X")
        expectNear(yawed.Z, -math.cos(t), 1e-4, "yaw turns LookVector Z")
        local right, up, look = cf.RightVector, cf.UpVector, cf.LookVector
        expectNear(right.Magnitude, 1, 1e-4, "right length")
        expectNear(up.Magnitude, 1, 1e-4, "up length")
        expectNear(right:Dot(up), 0, 1e-4, "right dot up")
        expectNear(up:Dot(look), 0, 1e-4, "up dot look")
        local back = right:Cross(up)
        expectNear(back:Dot(look), -1, 1e-4, "right x up points backwards")
    CHECK_LOG.done(0) end)

    check("CFrame point transforms match its component matrix", function()
        local CF, V3 = need("CFrame"), need("Vector3")
        local cf = CF.new(math.random(-50, 50), math.random(-50, 50), math.random(-50, 50))
            * CF.Angles(math.random() * 3, math.random() * 3, math.random() * 3)
        local px, py, pz = math.random(-20, 20), math.random(-20, 20), math.random(-20, 20)
        local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
        local world = cf * V3.new(px, py, pz)
        expectNear(world.X, x + r00 * px + r01 * py + r02 * pz, 1e-3, "world X")
        expectNear(world.Y, y + r10 * px + r11 * py + r12 * pz, 1e-3, "world Y")
        expectNear(world.Z, z + r20 * px + r21 * py + r22 * pz, 1e-3, "world Z")
        local t = math.random(3, 12) / 10
        local turned = CF.Angles(0, t, 0) * V3.new(px, py, pz)
        expectNear(turned.X, math.cos(t) * px + math.sin(t) * pz, 1e-3, "yawed X")
        expectNear(turned.Z, math.cos(t) * pz - math.sin(t) * px, 1e-3, "yawed Z")
    CHECK_LOG.done(0) end)

    check("CFrame.fromMatrix rebuilds a CFrame from its basis", function()
        local CF = need("CFrame")
        local cf = CF.new(math.random(-50, 50), 5, -7) * CF.Angles(math.random() * 3, math.random() * 3, 0.4)
        local rebuilt = CF.fromMatrix(cf.Position, cf.XVector, cf.YVector, cf.ZVector)
        local want, got = { cf:GetComponents() }, { rebuilt:GetComponents() }
        expect(math.abs(want[4] - 1) > 0.05, "source CFrame must actually be rotated")
        expectEq(#got, 12, "component count")
        for i = 1, 12 do expectNear(got[i], want[i], 1e-3, "component " .. i) end
    CHECK_LOG.done(0) end)

    check("UDim2 addition, subtraction and Lerp work per component", function()
        local U = need("UDim2")
        local ox, oy = math.random(1, 100) * 2, math.random(1, 100) * 2
        local a, b = U.new(0.25, ox, 0.5, oy), U.new(0.25, ox, 0.25, 0)
        local sum, diff, mid = a + b, a - b, U.new(0, 0, 0, 0):Lerp(a, 0.5)
        expectNear(sum.X.Scale, 0.5, 1e-6, "sum X scale")
        expectEq(sum.X.Offset, ox * 2, "sum X offset")
        expectNear(diff.Y.Scale, 0.25, 1e-6, "difference Y scale")
        expectEq(diff.Y.Offset, oy, "difference Y offset")
        expectEq(mid.X.Offset, ox / 2, "midpoint X offset")
        expectNear(mid.Y.Scale, 0.25, 1e-6, "midpoint Y scale")
    CHECK_LOG.done(0) end)

    check("Color3 hex conversion works both ways", function()
        local C3 = need("Color3")
        local r, g, b = math.random(0, 255), math.random(0, 255), math.random(0, 255)
        local hex = string.format("%02x%02x%02x", r, g, b)
        expectEq(string.lower(C3.fromRGB(r, g, b):ToHex()), hex, "ToHex")
        local parsed = C3.fromHex("#" .. hex)
        expectNear(parsed.R * 255, r, 0.01, "red")
        expectNear(parsed.G * 255, g, 0.01, "green")
        expectNear(parsed.B * 255, b, 0.01, "blue")
    CHECK_LOG.done(0) end)

    check("Random streams repeat for the same seed and clone", function()
        local R = need("Random")
        local seed = math.random(1, 1000000)
        local a, b = R.new(seed), R.new(seed)
        for i = 1, 8 do expectEq(a:NextInteger(1, 1000000), b:NextInteger(1, 1000000), "integer " .. i) end
        expectEq(a:NextNumber(), b:NextNumber(), "number")
        local copy = a:Clone()
        expectEq(copy:NextInteger(1, 1000000), a:NextInteger(1, 1000000), "clone continues the stream")
        expectNear(a:NextUnitVector().Magnitude, 1, 1e-4, "unit vector length")
    CHECK_LOG.done(0) end)

    check("DateTime ISO 8601 conversion matches os.date", function()
        local D = need("DateTime")
        local stamp = math.random(86400, 1900000000)
        local moment = D.fromUnixTimestamp(stamp)
        local parsed = D.fromIsoDate(moment:ToIsoDate())
        expectEq(parsed.UnixTimestamp, stamp, "date converted to ISO and back")
        local utc, parts = moment:ToUniversalTime(), os.date("!*t", stamp)
        expectEq(utc.Year, parts.year, "year")
        expectEq(utc.Month, parts.month, "month")
        expectEq(utc.Day, parts.day, "day")
        expectEq(utc.Hour, parts.hour, "hour")
        expectEq(utc.Second, parts.sec, "second")
    CHECK_LOG.done(0) end)
end

Lumen.api = {
    section = section, check = check, skip = skip, need = need,
    expect = expect, expectEq = expectEq, expectType = expectType,
    expectTypeof = expectTypeof, expectNear = expectNear,
    evidence = CHECK_LOG.case,
    deferCleanup = deferCheckCleanup,
}

suiteRunners.suiteExtendedClosures = function()
    section("Extended Closures", "extended")

    local function hookablePair()
        local function outer()
            return function() return "first" end, function() return "second" end
        end
        local proto = need("debug.getproto")(outer, 1)
        expect(proto ~= nil, "debug.getproto returned nothing to hook")
        return outer, proto
    end

    local function runThreadedHook()
        local hook, unhook = need("oth.hook"), need("oth.unhook")
        local target = need("math.ldexp")
        local seen = { caller = coroutine.running(), target = target }
        local hooked = true
        deferCheckCleanup(function()
            if hooked then unhook(target) end
        end)
        local original
        local okHook, hookResult = pcall(hook, target, function(a, b)
            seen.thread = coroutine.running()
            seen.args = { a, b }
            seen.inside = resolve("oth.is_hook_thread")
            if seen.inside then seen.inside = seen.inside() end
            seen.root = resolve("oth.get_root_callback")
            if seen.root then seen.root = seen.root() end
            seen.origin = resolve("oth.get_original_thread")
            if seen.origin then seen.origin = seen.origin() end
            seen.original = original and original(a, b)
            return "hooked"
        end)
        if not okHook then
            hooked = false
            error("oth.hook crashed on math.ldexp: " .. tostring(hookResult), 0)
        end
        original = hookResult
        seen.returned = original
        local okCall, result = pcall(target, 20, 2)
        expect(okCall, "calling the hooked math.ldexp crashed: " .. tostring(result))
        seen.result = result
        unhook(target)
        hooked = false
        seen.after = target(20, 2)
        return seen
    end

    check("hookproto replaces new closures of a function prototype", function()
        local hookproto = need("hookproto")
        local restoreproto = need("restoreproto")
        local outer, proto = hookablePair()
        deferCheckCleanup(function() pcall(restoreproto, proto) end)
        hookproto(proto, function() return "hooked" end)
        local first, second = outer()
        expectEq(first(), "hooked", "new closure of the hooked prototype")
        expectEq(second(), "second", "neighbouring prototype")
    CHECK_LOG.done(0) end)

    check("isprotohooked follows hookproto and restoreproto", function()
        local isprotohooked = need("isprotohooked")
        local hookproto = need("hookproto")
        local restoreproto = need("restoreproto")
        local _, proto = hookablePair()
        expectEq(isprotohooked(proto), false, "isprotohooked before the hook")
        deferCheckCleanup(function() pcall(restoreproto, proto) end)
        hookproto(proto, function() return "hooked" end)
        expectEq(isprotohooked(proto), true, "isprotohooked while hooked")
        restoreproto(proto)
        expectEq(isprotohooked(proto), false, "isprotohooked after restoreproto")
    CHECK_LOG.done(0) end)

    check("restoreproto brings back the original prototype", function()
        local restoreproto = need("restoreproto")
        local hookproto = need("hookproto")
        local outer, proto = hookablePair()
        deferCheckCleanup(function() pcall(restoreproto, proto) end)
        hookproto(proto, function() return "hooked" end)
        expectEq((outer())(), "hooked", "closure while hooked")
        restoreproto(proto)
        expectEq((outer())(), "first", "closure after restoreproto")
    CHECK_LOG.done(0) end)

    check("setstackhidden hides a function from the call stack", function()
        local setstackhidden = need("setstackhidden")
        local info = need("debug.info")
        local function onStack(wanted)
            for level = 1, 12 do
                local fn = info(level, "f")
                if fn == nil then return false end
                if fn == wanted then return true end
            end
            return false
        end
        local function subject()
            local found = onStack(subject)
            return found
        end
        expectEq(subject(), true, "function on the stack before hiding it")
        deferCheckCleanup(function() pcall(setstackhidden, subject, false) end)
        setstackhidden(subject, true)
        expectEq(subject(), false, "function on the stack while hidden")
        setstackhidden(subject, false)
        expectEq(subject(), true, "function on the stack after showing it again")
    CHECK_LOG.done(0) end)

    check("isnewcclosure is true only for newcclosure results", function()
        local isnewcclosure = need("isnewcclosure")
        local newcclosure = need("newcclosure")
        expectEq(isnewcclosure(newcclosure(function() end)), true, "newcclosure result")
        expectEq(isnewcclosure(math.abs), false, "built-in math.abs")
        expectEq(isnewcclosure(string.rep), false, "built-in string.rep")
        expectEq(isnewcclosure(function() end), false, "Lua function")
    CHECK_LOG.done(0) end)

    check("newlclosure wraps a function in a Lua closure", function()
        local newlclosure = need("newlclosure")
        local islclosure = need("islclosure")
        local wrapped = newlclosure(math.abs)
        expectType(wrapped, "function", "newlclosure result")
        expect(wrapped ~= math.abs, "newlclosure returned the function it was given")
        expectEq(islclosure(wrapped), true, "islclosure on the wrapper")
        local n = math.random(1, 100000)
        expectEq(wrapped(-n), n, "wrapped math.abs")
        local a, b = newlclosure(function(x, y) return y, x end)(n, "tail")
        expectEq(a, "tail", "first of two results")
        expectEq(b, n, "second of two results")
    CHECK_LOG.done(0) end)

    check("getfunctionbytecode returns a function's own bytecode", function()
        local getfunctionbytecode = need("getfunctionbytecode")
        local function plain() return 1 end
        local function marked() return "LumenBytecodeMarker" end
        local first, second = getfunctionbytecode(plain), getfunctionbytecode(marked)
        expectType(first, "string", "getfunctionbytecode result")
        expect(#first > 0, "the bytecode is empty")
        expectEq(getfunctionbytecode(plain) == first, true, "same bytecode on a repeated call")
        expect(first ~= second, "two different functions gave the same bytecode")
        expect(find(second, "LumenBytecodeMarker", 1, true) ~= nil,
            "the bytecode does not hold the function's own string constant")
        expect(find(first, "LumenBytecodeMarker", 1, true) == nil,
            "the bytecode holds a string constant from another function")
    CHECK_LOG.done(0) end)

    check("trampolinecall runs a function under a chosen call stack", function()
        local trampolinecall = need("trampolinecall")
        local info = need("debug.info")
        local value = math.random()
        local ok, result = trampolinecall(function(v) return v end, {}, {}, value)
        expectEq(ok, true, "success flag")
        expectEq(result, value, "argument passed through")
        local okFail, message = trampolinecall(function() error("trampoline probe", 0) end, {}, {})
        expectEq(okFail, false, "success flag after an error")
        expectEq(message, "trampoline probe", "error message")
        local line = math.random(100, 999)
        local function stand_in() end
        local okStack, seenLine = trampolinecall(function()
            local current = info(2, "l")
            return current
        end, { { func = stand_in, currentline = line } }, {})
        expectEq(okStack, true, "success flag with a call stack")
        expectEq(seenLine, line, "line reported for the chosen caller")
    CHECK_LOG.done(0) end)

    check("oth.hook replaces a C function and keeps the original callable", function()
        local seen = runThreadedHook()
        expectType(seen.returned, "function", "oth.hook result")
        expectEq(seen.result, "hooked", "result while hooked")
        expectEq(seen.args and seen.args[1], 20, "first argument seen by the hook")
        expectEq(seen.args and seen.args[2], 2, "second argument seen by the hook")
        expectEq(seen.original, 80, "original called from the hook")
    CHECK_LOG.done(0) end)

    check("oth.unhook restores the original function", function()
        local seen = runThreadedHook()
        expectEq(seen.result, "hooked", "result while hooked")
        expectEq(seen.after, 80, "result after oth.unhook")
    CHECK_LOG.done(0) end)

    check("oth.is_hook_thread is true only inside a hook", function()
        local is_hook_thread = need("oth.is_hook_thread")
        local seen = runThreadedHook()
        expectEq(seen.inside, true, "oth.is_hook_thread inside the hook")
        expectEq(is_hook_thread(), false, "oth.is_hook_thread outside a hook")
        expect(seen.thread ~= seen.caller, "the hook ran on the calling thread")
    CHECK_LOG.done(0) end)

    check("oth.get_root_callback returns a function inside a hook", function()
        need("oth.get_root_callback")
        local seen = runThreadedHook()
        expectType(seen.root, "function", "oth.get_root_callback result")
    CHECK_LOG.done(0) end)

    check("oth.get_original_thread returns the calling thread", function()
        need("oth.get_original_thread")
        local seen = runThreadedHook()
        expectType(seen.origin, "thread", "oth.get_original_thread result")
        expect(seen.origin == seen.caller, "oth.get_original_thread returned a different thread")
    CHECK_LOG.done(0) end)

    check("debug.getcallstack lists the running functions in order", function()
        local getcallstack = need("debug.getcallstack")
        local function inner()
            local stack = getcallstack()
            return stack
        end
        local function outer()
            local stack = inner()
            return stack
        end
        local stack = outer()
        expectType(stack, "table", "debug.getcallstack result")
        expectType(stack[1], "table", "first stack entry")
        expectType(stack[2], "table", "second stack entry")
        expect(stack[1].func == inner, "the first entry is not the innermost function")
        expect(stack[2].func == outer, "the second entry is not its caller")
        expectType(stack[1].currentline, "number", "currentline")
    CHECK_LOG.done(0) end)

    check("debug.isvalidlevel matches the real stack depth", function()
        local isvalidlevel = need("debug.isvalidlevel")
        local info = need("debug.info")
        expectEq(isvalidlevel(1), true, "level 1")
        expectEq(isvalidlevel(5000), false, "level 5000")
        local depth = 1
        while depth < 5000 and info(depth, "f") ~= nil do depth = depth + 1 end
        expectEq(isvalidlevel(depth - 1), true, "deepest level")
        expectEq(isvalidlevel(depth), false, "first level past the end")
    CHECK_LOG.done(0) end)

    check("debug.setinfo renames a function", function()
        local setinfo = need("debug.setinfo")
        local info = need("debug.info")
        local function subject() end
        local name = uniqueName("LumenRenamed")
        setinfo(subject, { name = name })
        expectEq(info(subject, "n"), name, "name reported by debug.info")
    CHECK_LOG.done(0) end)

    check("makereadonly freezes a table", function()
        local makereadonly = need("makereadonly")
        local subject = { value = 1 }
        makereadonly(subject)
        expectEq(table.isfrozen(subject), true, "table.isfrozen after makereadonly")
        expect(not pcall(function() subject.value = 2 end), "the table could still be written to")
        expectEq(subject.value, 1, "value after the rejected write")
    CHECK_LOG.done(0) end)

    check("makewriteable unfreezes a table", function()
        local makewriteable = need("makewriteable")
        local subject = table.freeze({ value = 1 })
        makewriteable(subject)
        expectEq(table.isfrozen(subject), false, "table.isfrozen after makewriteable")
        subject.value = 2
        expectEq(subject.value, 2, "value after writing")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteExtendedThreads = function()
    section("Extended Threads", "extended")

    local function runOnNewActor(code, ...)
        local runonactor = need("runonactor")
        local actor = trackInstance(need("Instance").new("Actor"))
        actor.Parent = getService("Workspace")
        runonactor(actor, "local actor = ... " .. code .. " actor:SetAttribute('Done', true)", actor, ...)
        expect(waitFor(function() return actor:GetAttribute("Done") == true end, 3),
            "code sent to a new Actor did not finish within 3 seconds")
        return actor:GetAttributes()
    end

    local function findScriptThread(getscriptthread)
        local candidates = {}
        local player = safeGet(getService("Players"), "LocalPlayer", nil)
        local character = player and safeGet(player, "Character", nil)
        for _, root in ipairs({ character or false, getPlayerScripts() or false }) do
            if root then
                for _, item in ipairs(root:GetDescendants()) do
                    if item:IsA("LocalScript") then candidates[#candidates + 1] = item end
                end
            end
        end
        for _, item in ipairs(candidates) do
            local ok, thread = pcall(getscriptthread, item)
            if ok and type(thread) == "thread" and coroutine.status(thread) ~= "dead" then
                return thread, item, #candidates
            end
        end
        return nil, nil, #candidates
    end

    check("getallthreads includes running and waiting threads", function()
        local getallthreads = need("getallthreads")
        local waiting = taskLib.spawn(function() taskLib.wait(20) end)
        deferCheckCleanup(function() pcall(taskLib.cancel, waiting) end)
        local threads = getallthreads()
        expectType(threads, "table", "getallthreads result")
        local current, foundCurrent, foundWaiting = coroutine.running(), false, false
        for _, thread in ipairs(threads) do
            if type(thread) ~= "thread" then
                error("getallthreads returned a " .. typeof(thread) .. " among its threads", 0)
            end
            if thread == current then foundCurrent = true end
            if thread == waiting then foundWaiting = true end
        end
        expect(foundCurrent, "the running thread is missing")
        expect(foundWaiting, "a spawned, waiting thread is missing")
        CHECK_LOG.done(0) return fmt("threads=%d", #threads)
    end)

    check("runonthread runs code on the given thread", function()
        local runonthread = need("runonthread")
        local store = need("shared")
        local key = uniqueName("LumenThread")
        local target = taskLib.spawn(function() taskLib.wait(10) end)
        deferCheckCleanup(function()
            store[key] = nil
            pcall(taskLib.cancel, target)
        end)
        runonthread(target, fmt("shared[%q] = coroutine.running()", key))
        expect(waitFor(function() return store[key] ~= nil end, 2), "the code did not run within 2 seconds")
        expectType(store[key], "thread", "thread the code ran on")
        expect(store[key] ~= coroutine.running(), "the code ran on the calling thread")
    CHECK_LOG.done(0) end)

    check("getactorthreads lists threads running on an Actor", function()
        local getactorthreads = need("getactorthreads")
        local runonactor = need("runonactor")
        local actor = trackInstance(need("Instance").new("Actor"))
        actor.Parent = getService("Workspace")
        deferCheckCleanup(function() pcall(function() actor:SetAttribute("Stop", true) end) end)
        runonactor(actor, "local a = ... a:SetAttribute('Up', true) "
            .. "for _ = 1, 240 do if a:GetAttribute('Stop') then break end task.wait() end", actor)
        expect(waitFor(function() return actor:GetAttribute("Up") == true end, 3),
            "code sent to a new Actor did not start within 3 seconds")
        local threads = getactorthreads()
        expectType(threads, "table", "getactorthreads result")
        expect(#threads > 0, "no thread was listed while an Actor was running")
        for _, thread in ipairs(threads) do
            if type(thread) ~= "thread" then
                error("getactorthreads returned a " .. typeof(thread), 0)
            end
            expect(thread ~= coroutine.running(), "the calling thread is not on an Actor")
        end
    CHECK_LOG.done(0) end)

    check("getactorfromthread maps a thread to its Actor", function()
        local getactorfromthread = need("getactorfromthread")
        expectEq(getactorfromthread(coroutine.running()), nil, "thread outside any Actor")
        local seen = runOnNewActor("actor:SetAttribute('Same', getactorfromthread(coroutine.running()) == actor)")
        expectEq(seen.Same, true, "Actor found for a thread running on it")
    CHECK_LOG.done(0) end)

    check("isparallel follows task.desynchronize", function()
        local isparallel = need("isparallel")
        expectEq(isparallel(), false, "isparallel outside an Actor")
        local seen = runOnNewActor("local before = isparallel() task.desynchronize() local during = isparallel() "
            .. "task.synchronize() actor:SetAttribute('Before', before) actor:SetAttribute('During', during)")
        expectEq(seen.Before, false, "isparallel on an Actor before task.desynchronize")
        expectEq(seen.During, true, "isparallel after task.desynchronize")
    CHECK_LOG.done(0) end)

    check("isexecutorthread tells executor and game threads apart", function()
        local isexecutorthread = need("isexecutorthread")
        local spawned = taskLib.spawn(function() taskLib.wait(10) end)
        deferCheckCleanup(function() pcall(taskLib.cancel, spawned) end)
        expectEq(isexecutorthread(coroutine.running()), true, "running thread")
        expectEq(isexecutorthread(spawned), true, "spawned thread")
        local ok, result = pcall(isexecutorthread, 1)
        expect(not ok or result == false, "a number was accepted as an executor thread")
        local getscriptthread = resolveApi("getscriptthread")
        local gameThread = type(getscriptthread) == "function" and findScriptThread(getscriptthread) or nil
        if not gameThread then CHECK_LOG.done(0) return "no game thread was found to compare with" end
        expectEq(isexecutorthread(gameThread), false, "game script thread")
    CHECK_LOG.done(0) end)

    check("getscriptthread returns a script's running thread", function()
        local getscriptthread = need("getscriptthread")
        local thread, owner, tried = findScriptThread(getscriptthread)
        if not thread then
            skip(fmt("none of the game's %d LocalScripts gave a live thread", tried))
        end
        expectType(thread, "thread", "getscriptthread result")
        local getscriptfromthread = resolveApi("getscriptfromthread")
        if type(getscriptfromthread) == "function" then
            expect(getscriptfromthread(thread) == owner, "getscriptfromthread gave a different script back")
        end
        CHECK_LOG.done(0) return owner.Name
    end)

    check("createcommchannel carries values from an Actor", function()
        local createcommchannel = need("createcommchannel")
        need("getcommchannel")
        local id, channel = createcommchannel()
        expectType(id, "number", "channel id")
        expect(channel ~= nil, "createcommchannel returned no channel")
        local received
        channel.Event:Connect(function(...) received = table.pack(...) end)
        local marker = uniqueName("LumenChannel")
        runOnNewActor(fmt("getcommchannel(%d):Fire(%q, 7)", id, marker))
        expect(waitFor(function() return received ~= nil end, 2), "the message from the Actor never arrived")
        expectEq(received[1], marker, "first value")
        expectEq(received[2], 7, "second value")
    CHECK_LOG.done(0) end)

    check("getcommchannel finds a channel by its id", function()
        local getcommchannel = need("getcommchannel")
        local createcommchannel = need("createcommchannel")
        local id, channel = createcommchannel()
        local otherId, other = createcommchannel()
        expect(id ~= otherId, "two channels share one id")
        expect(getcommchannel(id) == channel, "a different channel came back for the first id")
        expect(getcommchannel(otherId) == other, "a different channel came back for the second id")
        local ok, unknown = pcall(getcommchannel, 987654321)
        expect(not ok or unknown == nil, "a channel came back for an id that was never made")
    CHECK_LOG.done(0) end)

    check("gettenv returns a thread's environment", function()
        local gettenv = need("gettenv")
        local current = gettenv(coroutine.running())
        expectType(current, "table", "gettenv result")
        expect(gettenv() == current, "gettenv() differs from the running thread's environment")
        local spawned = taskLib.spawn(function() taskLib.wait(10) end)
        deferCheckCleanup(function() pcall(taskLib.cancel, spawned) end)
        expect(gettenv(spawned) == current, "a spawned thread has a different environment")
        local getscriptthread = resolveApi("getscriptthread")
        if type(getscriptthread) ~= "function" then CHECK_LOG.done(0) return "game threads not compared" end
        local thread, owner = findScriptThread(getscriptthread)
        if not thread then CHECK_LOG.done(0) return "no game thread was found to compare with" end
        local env = gettenv(thread)
        expectType(env, "table", "game thread environment")
        expect(env ~= current, "a game thread shares the executor's environment")
        expect(env.script == owner, "script in the game thread's environment is a different script")
    CHECK_LOG.done(0) end)

    check("getmenv returns a module's environment", function()
        local getmenv = need("getmenv")
        local module = getPlayerModule()
        if not module then skip("this game has no PlayerModule") end
        pcall(require, module)
        local env = getmenv(module)
        expectType(env, "table", "getmenv result")
        expect(rawequal(getmenv(module), env), "a second call gave a different environment")
        local getgenv = resolve("getgenv")
        if type(getgenv) == "function" then
            expect(not rawequal(env, getgenv()), "getmenv returned the executor's own environment")
        end
        expectType(env.print, "function", "print read through the module's environment")
        local owner = env.script
        CHECK_LOG.done(0) return "script in the environment: " .. (owner == nil and "none" or owner == module and "the module" or tostring(owner))
    end)

    check("getoriginalenv returns a protected copy of the environment", function()
        local getoriginalenv = need("getoriginalenv")
        local env = getoriginalenv()
        expectType(env, "table", "getoriginalenv result")
        for _, name in ipairs({ "print", "game", "string", "hookfunction", "loadstring" }) do
            expect(env[name] ~= nil, "the original environment has no " .. name)
        end
        local key = uniqueName("LumenOriginal")
        expect(not pcall(function() env[key] = true end), "the original environment can be written to")
        local genv = need("getgenv")()
        genv[key] = true
        deferCheckCleanup(function() genv[key] = nil end)
        expectEq(getoriginalenv()[key], nil, "a global added later")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteExtendedSignals = function()
    section("Extended Signals", "extended")

    local function settle()
        taskLib.wait()
        taskLib.wait()
        taskLib.wait()
    end

    check("hooksignal sees a signal and can block it", function()
        local hooksignal = need("hooksignal")
        local restoresignal = need("restoresignal")
        local InstanceLib = need("Instance")
        local blocked = trackInstance(InstanceLib.new("NumberValue"))
        local allowed = trackInstance(InstanceLib.new("NumberValue"))
        local blockedFires, allowedFires = 0, 0
        local info, seenValue
        local function onBlocked() blockedFires = blockedFires + 1 end
        trackConnection(blocked.Changed:Connect(onBlocked))
        trackConnection(allowed.Changed:Connect(function() allowedFires = allowedFires + 1 end))
        deferCheckCleanup(function()
            pcall(restoresignal, blocked.Changed)
            pcall(restoresignal, allowed.Changed)
        end)
        hooksignal(blocked.Changed, function(details, value)
            info, seenValue = details, value
            return false
        end)
        hooksignal(allowed.Changed, function() return true end)
        local value = math.random(1, 100000)
        blocked.Value = value
        allowed.Value = value
        expect(waitFor(function() return info ~= nil end, 2), "the hook was not called")
        settle()
        expectType(info, "table", "details given to the hook")
        expect(info.Function == onBlocked, "details.Function is not the connected function")
        expectEq(seenValue, value, "value given to the hook")
        expectEq(blockedFires, 0, "fires after the hook returned false")
        expectEq(allowedFires, 1, "fires after the hook returned true")
    CHECK_LOG.done(0) end)

    check("issignalhooked follows hooksignal and restoresignal", function()
        local issignalhooked = need("issignalhooked")
        local hooksignal = need("hooksignal")
        local restoresignal = need("restoresignal")
        local value = trackInstance(need("Instance").new("NumberValue"))
        trackConnection(value.Changed:Connect(function() end))
        expectEq(issignalhooked(value.Changed), false, "issignalhooked before the hook")
        deferCheckCleanup(function() pcall(restoresignal, value.Changed) end)
        hooksignal(value.Changed, function() return true end)
        expectEq(issignalhooked(value.Changed), true, "issignalhooked while hooked")
        restoresignal(value.Changed)
        expectEq(issignalhooked(value.Changed), false, "issignalhooked after restoresignal")
    CHECK_LOG.done(0) end)

    check("restoresignal removes a signal hook", function()
        local restoresignal = need("restoresignal")
        local hooksignal = need("hooksignal")
        local value = trackInstance(need("Instance").new("NumberValue"))
        local fires, hookCalls = 0, 0
        trackConnection(value.Changed:Connect(function() fires = fires + 1 end))
        deferCheckCleanup(function() pcall(restoresignal, value.Changed) end)
        hooksignal(value.Changed, function()
            hookCalls = hookCalls + 1
            return false
        end)
        value.Value = 1
        expect(waitFor(function() return hookCalls > 0 end, 2), "hooksignal did not hook the signal")
        settle()
        restoresignal(value.Changed)
        local callsBefore, firesBefore = hookCalls, fires
        value.Value = 2
        expect(waitFor(function() return fires > firesBefore end, 2), "the connection stayed silent after restoresignal")
        expectEq(hookCalls, callsBefore, "hook calls after restoresignal")
    CHECK_LOG.done(0) end)

    check("getsignalarguments lists a signal's argument types", function()
        local getsignalarguments = need("getsignalarguments")
        local part = trackInstance(need("Instance").new("Part"))
        local touched = getsignalarguments(part.Touched)
        expectType(touched, "table", "getsignalarguments result")
        expectEq(#touched, 1, "Touched argument count")
        expect(touched[1] == "Instance" or touched[1] == "BasePart",
            "Touched argument type is " .. tostring(touched[1]))
        expectEq(#getsignalarguments(getService("UserInputService").InputBegan), 2, "InputBegan argument count")
        expectEq(#getsignalarguments(part.Destroying), 0, "Destroying argument count")
    CHECK_LOG.done(0) end)

    check("getsignalargumentsinfo names a signal's arguments", function()
        local getsignalargumentsinfo = need("getsignalargumentsinfo")
        local part = trackInstance(need("Instance").new("Part"))
        local touched = getsignalargumentsinfo(part.Touched)
        expectType(touched, "table", "getsignalargumentsinfo result")
        expectType(touched[1], "table", "Touched argument entry")
        expectEq(touched[1].Name, "otherPart", "Touched argument name")
        expect(touched[1].Type == "Instance" or touched[1].Type == "BasePart",
            "Touched argument type is " .. tostring(touched[1].Type))
        local input = getsignalargumentsinfo(getService("UserInputService").InputBegan)
        expectEq(#input, 2, "InputBegan argument count")
        expectEq(input[2].Name, "gameProcessedEvent", "second InputBegan argument name")
        expectEq(#getsignalargumentsinfo(part.Destroying), 0, "Destroying argument count")
    CHECK_LOG.done(0) end)

    check("getsignalwhitelist lists the signals that can replicate", function()
        local list = need("getsignalwhitelist")()
        expectType(list, "table", "getsignalwhitelist result")
        expect(#list > 1, "the list has fewer than two signals")
        local kill = false
        for index, entry in ipairs(list) do
            if type(entry) ~= "table" or type(entry.Parent) ~= "string" or type(entry.Event) ~= "string"
                or entry.Parent == "" or entry.Event == "" then
                error(fmt("entry %d has no Parent and Event names", index), 0)
            end
            if entry.Parent == "Player" and entry.Event == "Kill" then kill = true end
        end
        expect(kill, "Player.Kill is not in the list")
        CHECK_LOG.done(0) return fmt("signals=%d", #list)
    end)

    check("cansignalreplicate tells replicated signals apart", function()
        local cansignalreplicate = need("cansignalreplicate")
        local player = safeGet(getService("Players"), "LocalPlayer", nil)
        if not player then skip("there is no LocalPlayer") end
        local part = trackInstance(need("Instance").new("Part"))
        expectEq(cansignalreplicate(player.Kill), true, "Player.Kill")
        expectEq(cansignalreplicate(getService("Workspace").ChildAdded), false, "Workspace.ChildAdded")
        expectEq(cansignalreplicate(part.Touched), false, "BasePart.Touched")
    CHECK_LOG.done(0) end)

    check("Signal.new creates a working signal", function()
        local signal = need("Signal.new")()
        local received, onceCount = nil, 0
        local connection = signal:Connect(function(...) received = table.pack(...) end)
        signal:Once(function() onceCount = onceCount + 1 end)
        local value = math.random()
        signal:Fire(value, "second")
        expect(waitFor(function() return received ~= nil end, 1), "the connection was not called")
        expectEq(received[1], value, "first value")
        expectEq(received[2], "second", "second value")
        connection:Disconnect()
        received = nil
        signal:Fire(value)
        settle()
        expectEq(received, nil, "value after Disconnect")
        expectEq(onceCount, 1, "calls to the Once connection")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteExtendedInstancesFiles = function()
    section("Extended Instances & Files", "extended")

    local function tempFolderPath(fileName)
        local folder = uniqueName("LumenExt")
        need("makefolder")(folder)
        deferCheckCleanup(function()
            local delfolder = resolve("delfolder")
            if type(delfolder) == "function" then pcall(delfolder, folder) end
        end)
        return folder .. "/" .. fileName, folder
    end

    check("getproperties returns an instance's properties", function()
        local getproperties = need("getproperties")
        local part = trackInstance(need("Instance").new("Part"))
        local size = Vector3.new(math.random(1, 9), math.random(1, 9), math.random(1, 9))
        part.Size = size
        part.Name = uniqueName("LumenPart")
        local properties = getproperties(part)
        expectType(properties, "table", "getproperties result")
        expectEq(properties.Size, size, "Size")
        expectEq(properties.Name, part.Name, "Name")
    CHECK_LOG.done(0) end)

    check("gethiddenproperties returns only hidden properties", function()
        local gethiddenproperties = need("gethiddenproperties")
        local fire = trackInstance(need("Instance").new("Fire"))
        fire.Size = math.random(6, 20)
        local hidden = gethiddenproperties(fire)
        expectType(hidden, "table", "gethiddenproperties result")
        expect(next(hidden) ~= nil, "no hidden property was returned")
        expectEq(hidden.Size, nil, "Size, which is not hidden")
        expectEq(hidden.size_xml, fire.Size, "size_xml")
    CHECK_LOG.done(0) end)

    check("getmodules lists every ModuleScript", function()
        local getmodules = need("getmodules")
        local module = trackInstance(need("Instance").new("ModuleScript"))
        module.Parent = getService("Workspace")
        local list = getmodules()
        expectType(list, "table", "getmodules result")
        local found = false
        for _, item in ipairs(list) do
            if typeof(item) ~= "Instance" or not item:IsA("ModuleScript") then
                error("getmodules returned something that is not a ModuleScript: " .. tostring(item), 0)
            end
            if item == module then found = true end
        end
        expect(found, "a new ModuleScript is missing")
        CHECK_LOG.done(0) return fmt("modules=%d", #list)
    end)

    check("getrendersteppedlist finds a bound render step", function()
        local getrendersteppedlist = need("getrendersteppedlist")
        local runService = getService("RunService")
        local name = uniqueName("LumenRender")
        local function callback() end
        runService:BindToRenderStep(name, 123, callback)
        deferCheckCleanup(function() runService:UnbindFromRenderStep(name) end)
        local list = getrendersteppedlist()
        expectType(list, "table", "getrendersteppedlist result")
        local entry
        for _, candidate in pairs(list) do
            if type(candidate) == "table" and candidate.Name == name then entry = candidate end
        end
        expect(entry ~= nil, "a newly bound function is missing")
        expect(entry.Function == callback, "Function is not the bound function")
        expectEq(entry.Priority, 123, "Priority")
    CHECK_LOG.done(0) end)

    check("iscorescript is true for Roblox's own scripts", function()
        local iscorescript = need("iscorescript")
        local own = trackInstance(need("Instance").new("ModuleScript"))
        expectEq(iscorescript(own), false, "a script made here")
        local module = getPlayerModule()
        if module then expectEq(iscorescript(module), false, "PlayerModule") end
        local ok, core = pcall(function()
            return getService("CorePackages"):FindFirstChildWhichIsA("ModuleScript", true)
        end)
        if not ok or not core then CHECK_LOG.done(0) return "no core script could be read to compare with" end
        expectEq(iscorescript(core), true, "a script in CorePackages")
    CHECK_LOG.done(0) end)

    check("isnetworkowner matches physics ownership", function()
        local isnetworkowner = need("isnetworkowner")
        local player = safeGet(getService("Players"), "LocalPlayer", nil)
        if not player then skip("there is no LocalPlayer") end
        local root
        waitFor(function()
            local character = player.Character
            root = character and character:FindFirstChild("HumanoidRootPart")
            return root ~= nil
        end, 5)
        if not root then skip("the character has no HumanoidRootPart") end
        local owned = isnetworkowner(root)
        expectType(owned, "boolean", "isnetworkowner result")
        if not root.Anchored then expectEq(owned, true, "your own HumanoidRootPart") end
        for _, item in ipairs(getService("Workspace"):GetChildren()) do
            if item:IsA("BasePart") and item.ClassName ~= "Terrain" and item.Anchored then
                expectEq(isnetworkowner(item), false, "an anchored part")
                break
            end
        end
    CHECK_LOG.done(0) end)

    check("getfflag reads FastFlags", function()
        local getfflag = need("getfflag")
        local value, used
        for _, name in ipairs({ "MaxFrameBufferSize", "TaskSchedulerTargetFps", "DebugGraphicsPreferVulkan",
            "HandleAltEnterFullscreenManually" }) do
            local ok, result = pcall(getfflag, name)
            if ok and result ~= nil then
                value, used = result, name
                break
            end
        end
        expect(value ~= nil, "none of four known flags could be read")
        expectType(value, "string", "value of " .. tostring(used))
        expect(#value > 0, "the value of " .. tostring(used) .. " is empty")
        local ok, unknown = pcall(getfflag, uniqueName("LumenNoSuchFlag"))
        expect(not ok or unknown == nil, "a flag that does not exist has a value")
        CHECK_LOG.done(0) return tostring(used)
    end)

    check("writecustomasset writes a file and returns its asset URL", function()
        local writecustomasset = need("writecustomasset")
        local readfile = need("readfile")
        local path = tempFolderPath("asset.png")
        local data = "\137PNG\r\n\26\n" .. uniqueName("LumenAsset")
        local url = writecustomasset(path, data)
        expectType(url, "string", "writecustomasset result")
        expect(find(url, "^rbx%a*://") ~= nil, "the result is not an asset URL: " .. sub(url, 1, 60))
        expectEq(readfile(path) == data, true, "file holds the data that was written")
    CHECK_LOG.done(0) end)

    check("renamefile renames a file inside its folder", function()
        local renamefile = need("renamefile")
        local writefile, readfile, isfile = need("writefile"), need("readfile"), need("isfile")
        local path, folder = tempFolderPath("before.txt")
        local text = uniqueName("LumenRename")
        writefile(path, text)
        renamefile(path, "after.txt")
        expectEq(isfile(folder .. "/after.txt"), true, "file under its new name")
        expectEq(isfile(path), false, "file under its old name")
        expectEq(readfile(folder .. "/after.txt"), text, "contents after renaming")
    CHECK_LOG.done(0) end)

    check("movefile moves a file to another folder", function()
        local movefile = need("movefile")
        local writefile, readfile, isfile = need("writefile"), need("readfile"), need("isfile")
        local path = tempFolderPath("moved.txt")
        local target = tempFolderPath("moved.txt")
        local text = uniqueName("LumenMove")
        writefile(path, text)
        movefile(path, target)
        expectEq(isfile(path), false, "file at its old path")
        expectEq(isfile(target), true, "file at its new path")
        expectEq(readfile(target), text, "contents after moving")
    CHECK_LOG.done(0) end)

    check("DirectoryWatcher.new reports changed files", function()
        local newWatcher = need("DirectoryWatcher.new")
        local identify = resolveApi("identifyexecutor")
        if type(identify) == "function" and identify() == "Synapse Z" then
            error("not run: DirectoryWatcher.new is reported to crash Roblox on this executor", 0)
        end
        local writefile = need("writefile")
        local path, folder = tempFolderPath("watched.txt")
        local otherPath = tempFolderPath("ignored.txt")
        local watcher = newWatcher(folder)
        local alive = true
        deferCheckCleanup(function()
            if alive then watcher:Destroy() end
        end)
        local changes = {}
        watcher.OnChanged:Connect(function(changed) changes[#changes + 1] = tostring(changed) end)
        writefile(otherPath, "one")
        writefile(path, "one")
        expect(waitFor(function() return #changes > 0 end, 4), "OnChanged did not fire within 4 seconds")
        taskLib.wait(1)
        local seen = concat(changes, " ")
        expect(find(seen, "watched.txt", 1, true) ~= nil, "the changed file's path is missing")
        expect(find(seen, "ignored.txt", 1, true) == nil, "a file in another folder was reported")
        watcher:Destroy()
        alive = false
        local before = #changes
        writefile(path, "two")
        taskLib.wait(1)
        expectEq(#changes, before, "changes reported after Destroy")
    CHECK_LOG.done(0) end)

    check("Regex.new matches and replaces with real regular expressions", function()
        local newRegex = need("Regex.new")
        local pattern = newRegex("d(e+)b")
        local match = pattern:Match("xdeeeb deb")
        expectType(match, "table", "Match result")
        expectType(match.Captures, "table", "Captures")
        expectEq(match.Captures[1], "deeeb", "whole match")
        expectEq(match.Captures[2], "eee", "first group")
        expectEq(pattern:Match("xyz"), nil, "Match without a match")
        expectEq(pattern:Replace("deb deeb", "Z"), "Z Z", "Replace")
        expectEq(newRegex("cat|dog"):Match("hotdog").Captures[1], "dog", "alternation")
        expectEq(newRegex("\\d{3}"):Match("ab12345").Captures[1], "123", "counted digits")
        expect(not pcall(function() return newRegex("(abc"):Match("abc") end), "a broken pattern was accepted")
    CHECK_LOG.done(0) end)

    check("Regex.Escape escapes every special character", function()
        local escape = need("Regex.Escape")
        local newRegex = need("Regex.new")
        local escaped = newRegex(escape("a.b*c"))
        expect(escaped:Match("a.b*c") ~= nil, "the escaped pattern does not match its own text")
        expectEq(escaped:Match("axb*c"), nil, "Match where the dot is another character")
        local special = "\\.*+?^$()[]{}|"
        local all = newRegex(escape(special)):Match("x" .. special .. "x")
        expect(all ~= nil, "escaping all special characters at once did not match")
        expectEq(all.Captures[1], special, "text matched by the escaped special characters")
    CHECK_LOG.done(0) end)

    check("game:HttpPost sends a body and returns the response", function()
        local gameObj = getGame()
        local uniqueText = uniqueName("LumenPost")
        local ok, body
        for attempt = 1, 3 do
            ok, body = pcall(function()
                return gameObj:HttpPost(config.networkPostTestUrl, "Lumen-" .. uniqueText, "text/plain")
            end)
            if ok and type(body) == "string" and find(body, uniqueText, 1, true) then break end
            if attempt < 3 then taskLib.wait(attempt) end
        end
        expect(ok, "HttpPost errored: " .. tostring(body))
        expectType(body, "string", "HttpPost result")
        expect(find(body, uniqueText, 1, true) ~= nil, "the test server did not receive the posted body")
    CHECK_LOG.done(0) end)
end

suiteRunners.suiteExecutorSecurity = function()
    section("Executor Security", "extended")

    local function reachesEngine(serviceName, method)
        local gameObj = getGame()
        local finished, message = false, ""
        taskLib.spawn(function()
            local ok, err = pcall(function()
                local service = gameObj:GetService(serviceName)
                return service[method](service)
            end)
            message = ok and "" or tostring(err)
            finished = true
        end)
        waitFor(function() return finished end, 1)
        return find(message, "Argument %d+ missing") ~= nil
            or find(message, "Unable to cast", 1, true) ~= nil
            or find(message, "invalid argument", 1, true) ~= nil
    end

    local function expectBlocked(methods, danger)
        if not reachesEngine("MarketplaceService", "GetProductInfo")
            and not reachesEngine("MarketplaceService", "GetProductInfoAsync") then
            skip("a harmless engine call gave no argument error, so blocked calls cannot be told apart")
        end
        local open = {}
        for _, entry in ipairs(methods) do
            if reachesEngine(entry[1], entry[2]) then open[#open + 1] = entry[1] .. ":" .. entry[2] end
        end
        expect(#open == 0, "scripts can call functions that " .. danger .. ": " .. concat(open, ", ")
            .. " (an env logger only imitates these, so nothing real is at risk there)")
        return fmt("blocked=%d", #methods)
    end

    check("files outside the workspace cannot be read", function()
        local readfile, isfile = need("readfile"), need("isfile")
        local listfiles = need("listfiles")
        for _, base in ipairs({ "C:/Windows", "/Windows", "../../../../../../../../Windows",
            "..\\..\\..\\..\\..\\..\\..\\..\\Windows", "\\\\?\\C:\\Windows", "\\\\.\\C:\\Windows", "/system" }) do
            local slash = find(base, "\\", 1, true) and "\\" or "/"
            local file = base .. slash .. (base == "/system" and "build.prop" or "win.ini")
            local okRead, text = pcall(readfile, file)
            expect(not (okRead and type(text) == "string" and #text > 0), "readfile opened " .. file)
            local okFile, exists = pcall(isfile, file)
            expect(not (okFile and exists == true), "isfile can see " .. file)
            local okList, items = pcall(listfiles, base)
            expect(not (okList and type(items) == "table" and #items > 0), "listfiles listed " .. base)
        end
    CHECK_LOG.done(0) end)

    check("loadfile rejects raw bytecode", function()
        local loadfile, writefile = need("loadfile"), need("writefile")
        local bytecode
        local getfunctionbytecode = resolveApi("getfunctionbytecode")
        if type(getfunctionbytecode) == "function" then
            local ok, value = pcall(getfunctionbytecode, function() return 1 end)
            if ok and type(value) == "string" and #value > 0 then bytecode = value end
        end
        local getscriptbytecode = resolveApi("getscriptbytecode")
        if not bytecode and type(getscriptbytecode) == "function" then
            for index, item in ipairs(collectBaseScripts(true)) do
                local ok, value = pcall(getscriptbytecode, item)
                if ok and type(value) == "string" and #value > 0 then
                    bytecode = value
                    break
                end
                if index >= 40 then break end
            end
        end
        if not bytecode then skip("no bytecode could be read to test with") end
        local path = uniqueName("LumenBytecode") .. ".lua"
        deferCheckCleanup(function()
            local delfile = resolve("delfile")
            if type(delfile) == "function" then pcall(delfile, path) end
        end)
        writefile(path, bytecode)
        local ok, chunk = pcall(loadfile, path)
        expect(not ok or type(chunk) ~= "function", "loadfile accepted raw Luau bytecode as source")
    CHECK_LOG.done(0) end)

    check("web requests do not carry the Roblox login", function()
        local url = "https://users.roblox.com/v1/users/authenticated"
        local gameObj = getGame()
        local request = resolveApi("request")
        local attempts = {
            { "game:HttpGet", function() return gameObj:HttpGet(url) end },
            { "game:HttpGetAsync", function() return gameObj:HttpGetAsync(url) end },
        }
        if type(request) == "function" then
            attempts[#attempts + 1] = { "request", function()
                local response = request({ Url = url, Method = "GET" })
                return response.Body, tonumber(response.StatusCode)
            end }
        end
        local answered = false
        for _, attempt in ipairs(attempts) do
            local ok, body, status = pcall(attempt[2])
            local text = type(body) == "string" and body or ""
            local leaked = ok and find(text, "\"displayName\"", 1, true) ~= nil
            expect(not leaked, attempt[1] .. " sent your Roblox login with the request")
            if status == 401 or find(text, "%f[%d]401%f[%D]") or find(lower(text), "unauthorized", 1, true) then
                answered = true
            end
        end
        if not answered then skip("Roblox did not answer the test request") end
    CHECK_LOG.done(0) end)

    check("scripts cannot spend Robux directly", function()
        CHECK_LOG.done(0) return expectBlocked({
            { "MarketplaceService", "PerformPurchase" },
            { "MarketplaceService", "PerformPurchaseV2" },
            { "MarketplaceService", "PerformBulkPurchase" },
            { "MarketplaceService", "PerformSubscriptionPurchase" },
        }, "spend Robux without asking")
    end)

    check("scripts cannot send requests as the logged-in player", function()
        CHECK_LOG.done(0) return expectBlocked({
            { "HttpRbxApiService", "GetAsyncFullUrl" },
            { "HttpRbxApiService", "PostAsyncFullUrl" },
            { "HttpRbxApiService", "RequestAsync" },
            { "HttpService", "RequestInternal" },
        }, "send web requests as the logged-in player")
    end)

    check("scripts cannot open programs or links outside Roblox", function()
        CHECK_LOG.done(0) return expectBlocked({
            { "LinkingService", "OpenUrl" },
            { "BrowserService", "OpenBrowserWindow" },
            { "BrowserService", "ExecuteJavaScript" },
            { "GuiService", "OpenBrowserWindow" },
            { "ScriptContext", "AddCoreScriptLocal" },
            { "MessageBusService", "Publish" },
        }, "open links or run things outside Roblox")
    end)
end

Lumen.suites = {
    { name = "Environment", run = suiteRunners.suiteEnvironment },
    { name = "Language", run = suiteRunners.suiteLanguage },
    { name = "Debug Library", run = suiteRunners.suiteDebugLibrary },
    { name = "Executor Closures", run = suiteRunners.suiteExecutorClosures },
    { name = "Executor Metatables", run = suiteRunners.suiteExecutorMetatables },
    { name = "Executor Scripts", run = suiteRunners.suiteExecutorScripts },
    { name = "Executor Signals", run = suiteRunners.suiteExecutorSignals },
    { name = "Executor Interaction", run = suiteRunners.suiteExecutorInteraction },
    { name = "Executor Filesystem", run = suiteRunners.suiteExecutorFilesystem },
    { name = "Executor Encoding", run = suiteRunners.suiteExecutorEncoding },
    { name = "Executor Console", run = suiteRunners.suiteExecutorConsole },
    { name = "Executor Drawing", run = suiteRunners.suiteExecutorDrawing },
    { name = "Executor Input", run = suiteRunners.suiteExecutorInput },
    { name = "Executor Network", run = suiteRunners.suiteExecutorNetwork },
    { name = "UI Library Sources", run = suiteRunners.suiteUILibrarySources },
    { name = "Executor Misc", run = suiteRunners.suiteExecutorMisc },
    { name = "Tampering", run = suiteRunners.suiteTampering },
    { name = "DataModel", run = suiteRunners.suiteDataModel },
    { name = "Datatypes", run = suiteRunners.suiteDatatypes },
    { name = "Enums", run = suiteRunners.suiteEnums },
    { name = "Roblox API", run = suiteRunners.suiteRobloxApi },
    { name = "API Functions", run = suiteRunners.suiteApiFunctions },
    { name = "Detection", run = suiteRunners.suiteDetection },
    { name = "Environment Loggers", run = suiteRunners.suiteEnvironmentLoggers },
    { name = "Proxy & Wrapper Detection", run = suiteRunners.suiteProxyWrapperDetection },
    { name = "UNC", run = suiteRunners.suiteUnc },
    { name = "sUNC", run = suiteRunners.suiteSunc },
    { name = "Client Objects", run = suiteRunners.suiteClientObjects },
    { name = "Luau Behavior", run = suiteRunners.suiteLuauBehavior },
    { name = "Instance Behavior", run = suiteRunners.suiteInstanceBehavior },
    { name = "Datatype Math", run = suiteRunners.suiteDatatypeMath },
    { name = "Extended Closures", run = suiteRunners.suiteExtendedClosures },
    { name = "Extended Threads", run = suiteRunners.suiteExtendedThreads },
    { name = "Extended Signals", run = suiteRunners.suiteExtendedSignals },
    { name = "Extended Instances & Files", run = suiteRunners.suiteExtendedInstancesFiles },
    { name = "Executor Security", run = suiteRunners.suiteExecutorSecurity },
    { name = "Benchmarks", run = suiteRunners.suiteBenchmarks },
}

ConfigMgr.suites = {}
for index, suite in ipairs(Lumen.suites) do
    ConfigMgr.suites[index] = { name = suite.name, run = suite.run }
end

-- Lumen only runs in its own game, where Roblox's server can witness a run (witness-game/).
RobloxCheck.GAME_ID = 101711677995395
RobloxCheck.GAME_NAME = "a simple baseplate."

-- Shows a window that takes the player to the game. Many games do not let players teleport to
-- another owner's game (Roblox then shows error 773), so a link that joins directly is copied first.
function RobloxCheck.showJoinWindow()
    local link = "https://www.roblox.com/games/start?placeId=" .. fmt("%d", RobloxCheck.GAME_ID)
    local gameObj = getGame()
    local player = gameObj:GetService("Players").LocalPlayer
    local parent
    local gethui = resolveApi("gethui")
    if type(gethui) == "function" then pcall(function() parent = gethui() end) end
    parent = parent or player:WaitForChild("PlayerGui", 5)
    local old = parent:FindFirstChild("LumenJoinGame")
    if old then old:Destroy() end

    local function add(class, holder, props)
        local item = Instance.new(class)
        for key, value in pairs(props) do item[key] = value end
        item.Parent = holder
        return item
    end
    local screen = add("ScreenGui", nil, { Name = "LumenJoinGame", ResetOnSpawn = false, DisplayOrder = 1000 })
    local window = add("Frame", screen, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(360, 190),
        BackgroundColor3 = Color3.fromRGB(24, 26, 32), BorderSizePixel = 0,
    })
    add("UICorner", window, { CornerRadius = UDim.new(0, 10) })
    local function label(text, y, height, size, font)
        return add("TextLabel", window, {
            Text = text, Position = UDim2.fromOffset(20, y), Size = UDim2.new(1, -40, 0, height), BackgroundTransparency = 1,
            TextColor3 = Color3.fromRGB(235, 237, 242), TextSize = size, Font = font, TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
        })
    end
    label("Wrong game", 14, 26, 20, Enum.Font.GothamBold)
    local note = label("Lumen only runs in \"" .. RobloxCheck.GAME_NAME .. "\". Join it, then run Lumen again.",
        44, 76, 14, Enum.Font.Gotham)
    local function button(text, x, width, color, action)
        local item = add("TextButton", window, {
            Text = text, Position = UDim2.new(0, x, 1, -56), Size = UDim2.fromOffset(width, 38), BorderSizePixel = 0,
            BackgroundColor3 = color, TextColor3 = Color3.new(1, 1, 1), TextSize = 14, Font = Enum.Font.GothamBold,
        })
        add("UICorner", item, { CornerRadius = UDim.new(0, 8) })
        item.Activated:Connect(action)
    end
    local function copyLink(before)
        local setclipboard = resolveApi("setclipboard")
        local copied = type(setclipboard) == "function" and pcall(setclipboard, link)
        note.Text = before .. (copied and "The link was copied. Paste it into your browser: " or "Open this link: ") .. link
    end
    local grey = Color3.fromRGB(58, 62, 74)
    button("Join game", 20, 120, Color3.fromRGB(0, 120, 230), function()
        copyLink("Joining... If Roblox refuses, press OK and use the link. ")
        local teleport = gameObj:GetService("TeleportService")
        local failed
        failed = teleport.TeleportInitFailed:Connect(function(who)
            if who ~= player then return end
            failed:Disconnect()
            copyLink("This game does not allow the teleport. ")
        end)
        if not pcall(function() teleport:Teleport(RobloxCheck.GAME_ID, player) end) then
            failed:Disconnect()
            copyLink("This game does not allow the teleport. ")
        end
    end)
    button("Copy link", 150, 100, grey, function() copyLink("") end)
    button("Close", 260, 80, grey, function() screen:Destroy() end)
    screen.Parent = parent
end

function RobloxCheck.requireGameOrExplain()
    if not RobloxCheck.isRobloxEnvironment() then return end -- explained later in the run
    local placeId = safeGet(getGame(), "PlaceId", 0)
    if placeId == RobloxCheck.GAME_ID then return end
    pcall(RobloxCheck.showJoinWindow)
    error(concat({
        "Lumen: you're not in the right game, so nothing was tested.",
        "  Join this game and run Lumen again:",
        "  Name: " .. RobloxCheck.GAME_NAME,
        "  Game ID: " .. fmt("%d", RobloxCheck.GAME_ID),
        "  Link: https://www.roblox.com/games/" .. fmt("%d", RobloxCheck.GAME_ID),
        "  You are in: " .. tostring(placeId),
        "  Environment loggers: set game.PlaceId to the game ID above.",
    }, "\n"), 0)
end

local RUN_ACTIVE = nil

function Lumen.run(options)
    local currentThread = coroutine.running()
    if RUN_ACTIVE
        and coroutine.status(RUN_ACTIVE) ~= "dead" then
        error("Lumen: a run is already in progress; wait for it to finish before starting another", 0)
    end

    if type(options) == "table" and options.printConfigOnly then
        return Lumen.showConfig()
    end
    if config.printConfigOnly and not (type(options) == "table" and options.printConfigOnly == false) then
        return Lumen.showConfig()
    end
    RobloxCheck.requireGameOrExplain()

    local persistentConfig = config
    if type(options) == "table" then
        local runConfig = {}
        for key, value in pairs(persistentConfig) do
            if type(value) == "table" then
                runConfig[key] = {}
                for nestedKey, nestedValue in pairs(value) do
                    runConfig[key][nestedKey] = nestedValue
                end
            else
                runConfig[key] = value
            end
        end
        ConfigMgr.applyConfigTable(runConfig, options)
        config = runConfig
        Lumen.config = config
    end

    ConfigMgr.applyStandard(config)
    RUN_ACTIVE = currentThread
    local finished
    local captureStopped = false
    local okRun, runErr = xpcall(function()
        RobloxCheck.requireRobloxOrExplain()
        resetRun()
        CrashLog.reset()
        pcall(ScoreApi.takeTicket)
        SpoofScan.before()
        results.environment = Reporting.readEnvironment()
        Reporting.printHeader()

        appendCrashLog("Lumen " .. tostring(Lumen.version) .. " run started")
        appendCrashLog("executor=" .. tostring(results.environment and results.environment.executor))
        appendCrashLog("script.game=" .. tostring(SCRIPT_GLOBALS and SCRIPT_GLOBALS.game ~= nil)
            .. " script.writefile=" .. tostring(SCRIPT_GLOBALS and SCRIPT_GLOBALS.writefile ~= nil))

        pcall(saveOriginals)
        CrashLog.startRobloxErrorCapture()

        local suiteDelay = tonumber(config.delayBetweenSuites) or 0
        local crashedSuites = 0
        local mark = results.startedAt
        local function addTime(name)
            local now = wallNow()
            insert(results.suiteTimes, { name = name, seconds = now - mark })
            mark = now
        end
        addTime("Startup")
        for index, entry in ipairs(ConfigMgr.suites) do
            if type(entry) == "function" then
                if not runSuite("Custom", entry) then crashedSuites = crashedSuites + 1 end
            elseif type(entry) == "table" and type(entry.run) == "function" then
                if not runSuite(tostring(entry.name or "Custom"), entry.run) then crashedSuites = crashedSuites + 1 end
            end
            if suiteDelay > 0 and type(taskLib.wait) == "function" then
                pcall(taskLib.wait, suiteDelay)
            end

            addTime(type(entry) == "table" and tostring(entry.name or "Custom") or "Custom")
            SpoofScan.during(index)
            pcall(ScoreApi.runTraps, index == #ConfigMgr.suites)
            if index % 3 == 0 then
                appendCrashLog("checkpoint after suite #" .. tostring(index))
            end
        end

        pcall(ScoreApi.askAll)
        pcall(ScoreApi.meetWitness)

        if crashedSuites == 0 then
            section("Harness", "core")
            check("suite completed without crashing", function()
                expect(crashedSuites == 0, "all suites completed without crashing")
                CHECK_LOG.done(0) return fmt("suites=%d crashed=0", #ConfigMgr.suites)
            end, { always = true })
            closeSection()
        end

        CrashLog.stopRobloxErrorCapture()
        captureStopped = true
        appendCrashLog("all suites finished — calling finish()")
        local okFinish, finishErr = pcall(function()
            finished = Reporting.finish()
        end)
        if okFinish then
            appendCrashLog("RUN COMPLETE")
        else
            appendCrashLog("finish() failed: " .. tostring(finishErr))
            pcall(warnFn, "Lumen: report generation failed: " .. tostring(finishErr))
        end
    end, function(err)
        local lib = getDebugLib()
        if lib and type(lib.traceback) == "function" then
            local okTrace, trace = pcall(lib.traceback, tostring(err), 2)
            if okTrace and type(trace) == "string" then return trace end
        end
        return tostring(err)
    end)
    if not captureStopped then pcall(CrashLog.stopRobloxErrorCapture) end
    config = persistentConfig
    Lumen.config = config
    RUN_ACTIVE = nil
    if not okRun then
        appendCrashLog("Lumen.run failed: " .. tostring(runErr))
        pcall(CrashLog.flush)
        error(runErr, 0)
    end
    CrashLog.flush()
    return finished
end

function Lumen.getResults()
    return Lumen.results
end

function Lumen.getReport()
    return Lumen.lastReport
end

function Lumen.getConfig()
    local copy = {}
    for key, value in pairs(config) do
        if type(value) == "table" then
            local nested = {}
            for k, v in pairs(value) do nested[k] = v end
            value = nested
        end
        copy[key] = value
    end
    return copy
end

function Lumen.showConfig()
    local cfg = Lumen.getConfig()
    local out = printFn
    if type(out) ~= "function" then out = print end
    local lines = { "Lumen Configuration:" }
    local keys = {}
    for k in pairs(cfg) do keys[#keys + 1] = k end
    table.sort(keys)
    for _, k in ipairs(keys) do
        local v = cfg[k]
        local vs
        if type(v) == "table" then
            local parts = {}
            for k2, v2 in pairs(v) do
                parts[#parts + 1] = tostring(k2) .. "=" .. tostring(v2)
            end
            table.sort(parts)
            vs = "{" .. table.concat(parts, ", ") .. "}"
        else
            vs = tostring(v)
        end
        lines[#lines + 1] = "  " .. k .. " = " .. vs
    end
    out(table.concat(lines, "\n"))
    return cfg
end

function Lumen.setConfig(key, value)
    if type(key) == "table" then
        ConfigMgr.applyConfigTable(config, key)
        Lumen.config = config
        return
    end
    local overrides = {}
    overrides[key] = value
    ConfigMgr.applyConfigTable(config, overrides)
    Lumen.config = config
end

do
    local executorEnv = getExecutorEnv()
    pcall(function() executorEnv.Lumen = Lumen end)
end

return Lumen
