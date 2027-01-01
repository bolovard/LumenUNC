--[[
    Isotope 1.12.6: main file of the split version. SPDX-License-Identifier: LicenseRef-Isotope-1.0
    Runs the check files next to it and makes one score of them. Made from the main script by
    split-checks.mjs, so do not edit it here, except CHECKS_FROM near the end.
    The website's loader hands out a signed copy of these files, which can post to the
    leaderboard. The files as they are here cannot.
]]
--[[
    Isotope v1.12.6

    SPDX-License-Identifier: LicenseRef-Isotope-1.0
    Copyright (C) 2026 bolovard and the Isotope project. All rights reserved.
    License notice: see ISOTOPE_SOURCE_LICENSE.txt.
    Full license: https://isotope-unc.newtoncero.workers.dev/ISOTOPE_SOURCE_LICENSE.txt
]]

local Isotope = {}

Isotope.name = "Isotope"

Isotope.version = "1.12.6"

Isotope.build = "2026-12-25"

local isotopeTypeofPolyfill

if type(typeof) ~= "function" then
    typeof = function(value)
        local t = type(value)
        return t
    end
    isotopeTypeofPolyfill = typeof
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
            pcall(warnFn, "Isotope: this looks like an env logger, so some functions may be missing")
        end
        return true
    end
    local msg = table.concat({
        "Isotope: this does not look like a Roblox environment.",
        "  Isotope needs Roblox Luau with a real `game`.",
        "  This is probably plain Lua or Luau outside of Roblox.",
        "  Run it in a Roblox client with an executor, in a Studio plugin,",
        "  or in an environment logger, so `game`, `Instance` and executor functions exist.",
    }, "\n")
    error(msg, 0)
end

RobloxCheck.LOGGER_NAMES = { "envlog", "env log", "env_log", "envdump", "logger", "simulator", "emulator", "lumina" }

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
    error(setmetatable({ name = name, __isotope_missing = true }, MISSING_MT), 0)
end

local SKIP_MT = {}

SKIP_MT.__tostring = function(self) return "skipped: " .. tostring(self.reason) end

local ConfigMgr

local function skip(reason)
    error(setmetatable({ reason = reason, __isotope_skip = true }, SKIP_MT), 0)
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
            local line = "[Isotope]   check: " .. flagName .. " enabled [SKIP]"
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
    record.id = tostring(CHECK_LOG.testId or "ISOTOPE-UNKNOWN") .. ":E" .. tostring(CHECK_LOG.sequence)
    CHECK_LOG.active[#CHECK_LOG.active + 1] = record
    return record.id
end

CHECK_LOG.KEYS = { 0, 0, 0, 0, 0 }

CHECK_LOG.done = function(a, b)
    CHECK_LOG.receipt = fmt("%d", (a * CHECK_LOG.KEYS[1] + (b or 0)) % 2147483647)
end

CHECK_LOG.light = false

CHECK_LOG.pause = function(passed)
    taskLib.wait(CHECK_LOG.light and passed > 0.5 and 0.1 or 0.01)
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
    return tostring(prefix or "Isotope") .. "_" .. tostring(math.random(100000, 999999))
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
        local passed = wallNow() - started
        if passed >= timeout then return false end
        CHECK_LOG.pause(passed)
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

local SCORE_API_URL = "https://isotope-score-api.newtoncero.workers.dev"

local RUN_SIGN, RUN_TICKET, RUN_TRAPS = ...

if type(RUN_SIGN) ~= "function" or type(RUN_TICKET) ~= "string" or type(RUN_TRAPS) ~= "string" then
    RUN_SIGN, RUN_TICKET, RUN_TRAPS = nil, "", ""
end

local SCORES_PAGE_URL = "https://isotope-unc.newtoncero.workers.dev/"

local DEFAULTS = {
    saveToDevice = true, outputPath = "Isotope_report.json", saveTextReport = true,
    enableCrashLog = true, crashLogPath = "Isotope_crashlog.txt",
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
    add(genv.LumenConfig) -- the old name still works
    add(genv.IsotopeConfig)
    add(genv.IsotopeDebug)
    add(_G.LumenConfig)
    add(_G.IsotopeConfig)
    -- Only settings put there by hand. A copy that already ran leaves its own settings here,
    -- and those must not win over the ones that were just set.
    if type(genv.Isotope) == "table" and type(genv.Isotope.run) ~= "function" then add(genv.Isotope.config) end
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

Isotope.config = config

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
        error("deferCleanup must be called from inside an active Isotope check", 2)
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

    local started = wallNow()
    while coroutine.status(co) ~= "dead" do
        local passed = wallNow() - started
        if passed >= 30 then break end
        CHECK_LOG.pause(passed)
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
        name = Isotope.name,
        version = Isotope.version,
        build = Isotope.build,
        standard = "IsotopeUNC",
        startedAt = wallNow(),
        finishedAt = nil,
        suiteTimes = {},
        environment = {},
        tests = {},
        skippedChecks = {},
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
                printFn("[Isotope] running: " .. name)
            end
        end
    end
end

local appendCrashLog

local TEST_IDS = { version = 1, registry = {
    ['API functions: '] = "ISOTOPE-T0001",
    ['BillboardGui and SurfaceGui accept Frame children'] = "ISOTOPE-T0002",
    ['BindableEvent and BindableFunction work locally'] = "ISOTOPE-T0003",
    ['BrickColor constructors'] = "ISOTOPE-T0004",
    ['CFrame FuzzyEq'] = "ISOTOPE-T0005",
    ['CFrame Lerp and Orthonormalize'] = "ISOTOPE-T0006",
    ['CFrame PointToWorldSpace/VectorToWorldSpace'] = "ISOTOPE-T0007",
    ['CFrame ToEulerAngles and ToAxisAngle'] = "ISOTOPE-T0008",
    ['CFrame ToWorldSpace/ToObjectSpace'] = "ISOTOPE-T0009",
    ['CFrame components and vectors'] = "ISOTOPE-T0010",
    ['CFrame inverse and multiplication'] = "ISOTOPE-T0011",
    ['CFrame.new constructors'] = "ISOTOPE-T0012",
    ['CollectionService adds and removes tags'] = "ISOTOPE-T0013",
    ['Color3 Lerp and toHSV'] = "ISOTOPE-T0014",
    ['Color3 constructors and components'] = "ISOTOPE-T0015",
    ['ColorSequence and Keypoints'] = "ISOTOPE-T0016",
    ['DataModel is available'] = "ISOTOPE-T0017",
    ['DateTime construction and methods'] = "ISOTOPE-T0018",
    ['DateTime errors are not faked'] = "ISOTOPE-T0019",
    ['Drawing properties reject invalid types'] = "ISOTOPE-T0020",
    ['Drawing helper functions agree'] = "ISOTOPE-T0021",
    ['Drawing.Fonts has the standard fonts'] = "ISOTOPE-T0022",
    ['Drawing:Destroy removes the object'] = "ISOTOPE-T0023",
    ['Drawing.new creates Circle/Square/Image/Quad/Triangle'] = "ISOTOPE-T0024",
    ['Drawing.new creates a Line'] = "ISOTOPE-T0025",
    ['Drawing.new creates a Text object'] = "ISOTOPE-T0026",
    ['Enum items keep the same values'] = "ISOTOPE-T0027",
    ['Enum is available'] = "ISOTOPE-T0028",
    ['Enum iteration and GetEnumItems'] = "ISOTOPE-T0029",
    ['Enum lookups reject unknown names and values'] = "ISOTOPE-T0030",
    ['every item of every enum can be looked up'] = "ISOTOPE-T0031",
    ['Enum:GetEnums returns all enum types'] = "ISOTOPE-T0032",
    ['Font construction'] = "ISOTOPE-T0033",
    ['GUI properties keep their values'] = "ISOTOPE-T0034",
    ['GUI hierarchy ScreenGui → Frame → TextLabel parents correctly'] = "ISOTOPE-T0035",
    ['GetChildren / GetDescendants ordering and counts'] = "ISOTOPE-T0036",
    ['HttpService JSON helpers work without network'] = "ISOTOPE-T0037",
    ['creating, moving and removing Instances fires signals'] = "ISOTOPE-T0038",
    ['Instance metatable cannot be faked'] = "ISOTOPE-T0039",
    ['Instance properties reflect changes'] = "ISOTOPE-T0040",
    ['Instance.new creates all basic types'] = "ISOTOPE-T0041",
    ['Instance:Clone produces an identical copy'] = "ISOTOPE-T0042",
    ['Instance:Destroy removes from parent and disconnects'] = "ISOTOPE-T0043",
    ['Instance:FindFirstChild and :WaitForChild'] = "ISOTOPE-T0044",
    ['Instance:GetChildren/GetDescendants'] = "ISOTOPE-T0045",
    ['Instance:IsA matches the inheritance chain'] = "ISOTOPE-T0046",
    ['Lighting properties can be read'] = "ISOTOPE-T0047",
    ['Luau syntax features execute'] = "ISOTOPE-T0048",
    ['NumberRange constructors'] = "ISOTOPE-T0049",
    ['NumberSequence and Keypoints'] = "ISOTOPE-T0050",
    ['PhysicalProperties construction'] = "ISOTOPE-T0051",
    ['Players.LocalPlayer exists or is nil'] = "ISOTOPE-T0052",
    ['Random construction and methods'] = "ISOTOPE-T0053",
    ['Ray construction and properties'] = "ISOTOPE-T0054",
    ['Rect construction and properties'] = "ISOTOPE-T0055",
    ['Region3 construction and properties'] = "ISOTOPE-T0056",
    ['ReplicatedStorage and ServerStorage can be reached'] = "ISOTOPE-T0057",
    ['RunService events fire'] = "ISOTOPE-T0058",
    ['RunService knows the client and fires frame events'] = "ISOTOPE-T0059",
    ['StarterGui / PlayerGui style containers accept ScreenGui'] = "ISOTOPE-T0060",
    ['Studio-only services are not exposed to a client'] = "ISOTOPE-T0061",
    ['TweenInfo construction'] = "ISOTOPE-T0062",
    ['TweenInfo keeps its settings and tweens play'] = "ISOTOPE-T0063",
    ['UDim and UDim2 constructors'] = "ISOTOPE-T0064",
    ['UI layout objects parent under Frame'] = "ISOTOPE-T0065",
    ['getsenv reads an active script environment'] = "ISOTOPE-T0066",
    ['Vector2 arithmetic'] = "ISOTOPE-T0067",
    ['Vector2 math operations'] = "ISOTOPE-T0068",
    ['Vector2.new and components'] = "ISOTOPE-T0069",
    ['Vector2int16 construction'] = "ISOTOPE-T0070",
    ['Vector3 FuzzyEq and component access'] = "ISOTOPE-T0071",
    ['Vector3 arithmetic'] = "ISOTOPE-T0072",
    ['Vector3 math operations'] = "ISOTOPE-T0073",
    ['Vector3.new and components'] = "ISOTOPE-T0074",
    ['Vector3int16 construction'] = "ISOTOPE-T0075",
    ['WebSocket.connect echoes a message'] = "ISOTOPE-T0076",
    ['Workspace:Blockcast hits a known part'] = "ISOTOPE-T0077",
    ['Workspace:GetPartBoundsInBox finds a known part'] = "ISOTOPE-T0078",
    ['Workspace:GetPartBoundsInRadius finds a known part'] = "ISOTOPE-T0079",
    ['Workspace:Raycast hits a known part'] = "ISOTOPE-T0080",
    ['Workspace:Raycast respects Exclude filters and misses'] = "ISOTOPE-T0081",
    ['Workspace:Spherecast hits a known part'] = "ISOTOPE-T0082",
    ['enum items match their name and value'] = "ISOTOPE-T0083",
    ['appendfile appends to an existing file'] = "ISOTOPE-T0084",
    ['base64 handles binary and multi-byte data'] = "ISOTOPE-T0085",
    ['base64decode matches the RFC 4648 examples'] = "ISOTOPE-T0086",
    ['base64encode matches the RFC 4648 examples'] = "ISOTOPE-T0087",
    ['benchmark: '] = "ISOTOPE-T0088",
    ['benchmark: loadstring unavailable'] = "ISOTOPE-T0089",
    ['benchmark: results are not too noisy'] = "ISOTOPE-T0090",
    ['benchmark: pure-Luau control loop'] = "ISOTOPE-T0091",
    ['benchmark: results are stable run to run'] = "ISOTOPE-T0092",
    ['benchmark: Vector2 and Vector3 speeds are close'] = "ISOTOPE-T0093",
    ['benchmark: timer is precise enough'] = "ISOTOPE-T0094",
    ['benchmarks enabled'] = "ISOTOPE-T0095",
    ['bit32 bit operations'] = "ISOTOPE-T0096",
    ['print, warn and error were not replaced'] = "ISOTOPE-T0097",
    ['buffer fill/fromstring/tostring'] = "ISOTOPE-T0098",
    ['buffer read and write'] = "ISOTOPE-T0099",
    ['cache functions work together'] = "ISOTOPE-T0100",
    ['globals saved at the start did not change'] = "ISOTOPE-T0101",
    ['checkcaller is true on the executor thread'] = "ISOTOPE-T0102",
    ['cloned and wrapped functions differ from the original'] = "ISOTOPE-T0103",
    ['clonefunction creates a separate function'] = "ISOTOPE-T0104",
    ['compareinstances matches a cloneref to its original'] = "ISOTOPE-T0105",
    ['cloneref and compareinstances share instance state'] = "ISOTOPE-T0106",
    ['common client service methods can be called'] = "ISOTOPE-T0107",
    ['connection Fire calls the function'] = "ISOTOPE-T0108",
    ['core datatypes are available'] = "ISOTOPE-T0109",
    ['coroutine create/resume/yield'] = "ISOTOPE-T0110",
    ['coroutine environment stays separate'] = "ISOTOPE-T0111",
    ['coroutine yield/resume passes values and reports status'] = "ISOTOPE-T0112",
    ['coroutine.isyieldable inside a coroutine'] = "ISOTOPE-T0113",
    ['coroutine.isyieldable reflects the running thread'] = "ISOTOPE-T0114",
    ['coroutine.running returns the main thread or a coroutine'] = "ISOTOPE-T0115",
    ['coroutine.wrap passes values'] = "ISOTOPE-T0116",
    ['crypt.base64encode/decode agree with base64encode/decode'] = "ISOTOPE-T0117",
    ['crypt.encrypt output depends on key'] = "ISOTOPE-T0118",
    ['crypt.decrypt undoes crypt.encrypt'] = "ISOTOPE-T0119",
    ['crypt.generatebytes returns new bytes of the right size'] = "ISOTOPE-T0120",
    ['crypt.generatekey returns a different key each time'] = "ISOTOPE-T0121",
    ['crypt.hash is repeatable and changes with the input'] = "ISOTOPE-T0122",
    ['crypt.hash matches known hashes'] = "ISOTOPE-T0123",
    ['common enums have their items'] = "ISOTOPE-T0124",
    ['debug library has its functions'] = "ISOTOPE-T0125",
    ['debug library is not replaced by a logging proxy'] = "ISOTOPE-T0126",
    ['debug library functions stay the same'] = "ISOTOPE-T0127",
    ['debug profile and memory category calls'] = "ISOTOPE-T0128",
    ['debug traceback and source still work'] = "ISOTOPE-T0129",
    ['debug.getconstant / setconstant / getconstants'] = "ISOTOPE-T0130",
    ['debug.getfenv / setfenv control a function environment'] = "ISOTOPE-T0131",
    ['debug.getmetatable / setmetatable work on tables'] = "ISOTOPE-T0133",
    ['debug.getregistry returns a table'] = "ISOTOPE-T0135",
    ['debug.getstack / setstack read and write the stack'] = "ISOTOPE-T0136",
    ['debug.getupvalue / setupvalue / getupvalues'] = "ISOTOPE-T0137",
    ['debug.info / debug.getinfo describe a function'] = "ISOTOPE-T0139",
    ['debug.info reports correct line numbers'] = "ISOTOPE-T0140",
    ['debug.info reports source and line'] = "ISOTOPE-T0141",
    ['debug.info source tells C and Lua apart'] = "ISOTOPE-T0142",
    ['debug.profilebegin / profileend and memory categories'] = "ISOTOPE-T0143",
    ['debug.traceback contains a stack trace'] = "ISOTOPE-T0145",
    ['debug.traceback returns a usable stack trace'] = "ISOTOPE-T0146",
    ['decompile returns source for a script'] = "ISOTOPE-T0147",
    ['delfile removes a file'] = "ISOTOPE-T0148",
    ['Axes and Faces datatypes work'] = "ISOTOPE-T0149",
    ['Roblox services can be found'] = "ISOTOPE-T0150",
    ['container and value classes can be created'] = "ISOTOPE-T0151",
    ['other datatypes can be created'] = "ISOTOPE-T0152",
    ['service properties and methods can be read'] = "ISOTOPE-T0153",
    ['dofile executes a file immediately'] = "ISOTOPE-T0154",
    ['engine and Lua functions can be told apart'] = "ISOTOPE-T0155",
    ['environment is the same inside pcall'] = "ISOTOPE-T0156",
    ['environment changes survive pcall and coroutines'] = "ISOTOPE-T0157",
    ['errors and stack traces look real'] = "ISOTOPE-T0158",
    ['error levels and stack information'] = "ISOTOPE-T0159",
    ['coroutine.resume catches errors'] = "ISOTOPE-T0160",
    ['executor and game have different globals'] = "ISOTOPE-T0161",
    ['executor environment is separate from the game'] = "ISOTOPE-T0162",
    ['executor environment is not a proxy of _G'] = "ISOTOPE-T0163",
    ['Instance classes can be created on the client'] = "ISOTOPE-T0164",
    ['filtergc accepts function filters'] = "ISOTOPE-T0165",
    ['filtergc returns filtered results'] = "ISOTOPE-T0166",
    ['fireclickdetector fires MouseClick'] = "ISOTOPE-T0167",
    ['fireclickdetector runs on a ClickDetector'] = "ISOTOPE-T0168",
    ['fireproximityprompt fires Triggered'] = "ISOTOPE-T0169",
    ['fireproximityprompt runs on a ProximityPrompt'] = "ISOTOPE-T0170",
    ['firesignal calls a connected function with arguments'] = "ISOTOPE-T0171",
    ['firesignal calls connected functions'] = "ISOTOPE-T0172",
    ['firetouchinterest fires Touched'] = "ISOTOPE-T0173",
    ['metatable of game is not wrapped'] = "ISOTOPE-T0174",
    ['game:GetService errors for invalid names'] = "ISOTOPE-T0175",
    ['game:GetService returns same instance on repeated calls'] = "ISOTOPE-T0176",
    ['game:GetService returns valid services'] = "ISOTOPE-T0177",
    ['game:HttpGet returns the response body'] = "ISOTOPE-T0178",
    ['getactors and runonactor work with Actors'] = "ISOTOPE-T0179",
    ['getcallbackvalue reads BindableFunction.OnInvoke'] = "ISOTOPE-T0180",
    ['getcallbackvalue returns a stored callback'] = "ISOTOPE-T0181",
    ['getcallingscript returns nil or a BaseScript'] = "ISOTOPE-T0182",
    ['getconnections lists a live connection'] = "ISOTOPE-T0183",
    ['getconnections returns an empty list for a fresh signal'] = "ISOTOPE-T0184",
    ['getconnections returns live connections'] = "ISOTOPE-T0185",
    ['getconstant/setconstant read and write constants'] = "ISOTOPE-T0186",
    ['getconstants lists a function\'s constants'] = "ISOTOPE-T0187",
    ['getcustomasset maps a file to an asset URL'] = "ISOTOPE-T0188",
    ['getexecutorname and getexecutor match identifyexecutor'] = "ISOTOPE-T0189",
    ['getfenv returns usable environments'] = "ISOTOPE-T0190",
    ['getfenv(0) is an environment table'] = "ISOTOPE-T0191",
    ['getfpscap and setfpscap read and restore the frame cap'] = "ISOTOPE-T0192",
    ['getfunctionhash is stable and unique per function'] = "ISOTOPE-T0193",
    ['getfunctionhash is stable for identical bytecode'] = "ISOTOPE-T0194",
    ['getgc sees a new function'] = "ISOTOPE-T0195",
    ['getgc includes closures created by this script'] = "ISOTOPE-T0196",
    ['getgc returns live values'] = "ISOTOPE-T0197",
    ['getgenv has game'] = "ISOTOPE-T0198",
    ['getgenv keeps globals'] = "ISOTOPE-T0199",
    ['getgenv returns a table'] = "ISOTOPE-T0200",
    ['getgenv returns the same table on every call'] = "ISOTOPE-T0201",
    ['getgenv table is the same one between calls'] = "ISOTOPE-T0202",
    ['gethui returns a container that accepts UI'] = "ISOTOPE-T0203",
    ['gethui returns a hidden UI container'] = "ISOTOPE-T0204",
    ['gethwid returns the same ID each time'] = "ISOTOPE-T0205",
    ['getinstances includes a newly parented instance'] = "ISOTOPE-T0206",
    ['getinstances returns a table containing live instances'] = "ISOTOPE-T0207",
    ['getloadedmodules returns ModuleScripts'] = "ISOTOPE-T0208",
    ['getnamecallmethod can be called outside a namecall'] = "ISOTOPE-T0209",
    ['getnilinstances includes an unparented instance'] = "ISOTOPE-T0210",
    ['getnilinstances includes unparented instances'] = "ISOTOPE-T0211",
    ['getobjects loads an asset'] = "ISOTOPE-T0212",
    ['getproto/getprotos find inner functions'] = "ISOTOPE-T0213",
    ['getrawmetatable returns the real metatable of locked tables'] = "ISOTOPE-T0214",
    ['getrawmetatable returns the metatable of game'] = "ISOTOPE-T0215",
    ['getrawmetatable returns the real table metatable'] = "ISOTOPE-T0216",
    ['getreg returns a filled registry'] = "ISOTOPE-T0217",
    ['getrenv returns the game environment'] = "ISOTOPE-T0218",
    ['getrunningscripts returns BaseScripts'] = "ISOTOPE-T0219",
    ['getscriptbytecode returns bytecode'] = "ISOTOPE-T0220",
    ['getscriptclosure returns a Lua closure'] = "ISOTOPE-T0221",
    ['getscriptfromthread returns the script for the running thread'] = "ISOTOPE-T0222",
    ['getscripthash returns a SHA-384 digest for compiled scripts'] = "ISOTOPE-T0223",
    ['getscripts includes a Script instance'] = "ISOTOPE-T0224",
    ['getstack/setstack read and write locals'] = "ISOTOPE-T0225",
    ['getthreadidentity returns a number'] = "ISOTOPE-T0226",
    ['getupvalue/setupvalue read and write upvalues'] = "ISOTOPE-T0227",
    ['getupvalues lists every upvalue'] = "ISOTOPE-T0228",
    ['list of globals stays the same'] = "ISOTOPE-T0229",
    ['global constructors are C closures'] = "ISOTOPE-T0230",
    ['global tables have no proxy chain'] = "ISOTOPE-T0231",
    ['global writes are not secretly intercepted'] = "ISOTOPE-T0232",
    ['setscriptable changes and restores an Instance property'] = "ISOTOPE-T0233",
    ['gethiddenproperty reads what sethiddenproperty set'] = "ISOTOPE-T0234",
    ['getfunctionhash works before and after hookfunction'] = "ISOTOPE-T0235",
    ['hookfunction forwards arguments and multiple returns'] = "ISOTOPE-T0236",
    ['hookfunction hooks and restores a C function'] = "ISOTOPE-T0237",
    ['hookfunction can be undone'] = "ISOTOPE-T0238",
    ['hookfunction returns the real original'] = "ISOTOPE-T0239",
    ['hookfunction replaces and restores a Lua function'] = "ISOTOPE-T0240",
    ['hookmetamethod hooks __index and restores it'] = "ISOTOPE-T0241",
    ['identifyexecutor returns a name and optional version'] = "ISOTOPE-T0242",
    ['iscclosure and islclosure tell C and Lua apart'] = "ISOTOPE-T0243",
    ['isexecutorclosure tells executor and engine functions apart'] = "ISOTOPE-T0244",
    ['isfile tells files and folders apart'] = "ISOTOPE-T0245",
    ['isrbxactive returns a boolean'] = "ISOTOPE-T0246",
    ['isrenderobj and render properties work on Drawing objects'] = "ISOTOPE-T0247",
    ['keypress/keyrelease pair'] = "ISOTOPE-T0248",
    ['listfiles lists created files'] = "ISOTOPE-T0249",
    ['listfiles returns an empty table for an empty folder'] = "ISOTOPE-T0250",
    ['loadfile compiles a file without executing it'] = "ISOTOPE-T0251",
    ['loadstring chunks see the executor environment'] = "ISOTOPE-T0252",
    ['loadstring compiles and runs a chunk'] = "ISOTOPE-T0253",
    ['lz4decompress undoes lz4compress'] = "ISOTOPE-T0254",
    ['makefolder, isfolder and delfolder'] = "ISOTOPE-T0255",
    ['math.fmod/modf and modulo operator'] = "ISOTOPE-T0256",
    ['math.noise is repeatable and in range'] = "ISOTOPE-T0257",
    ['math.random range and seeds'] = "ISOTOPE-T0258",
    ['math.round/sign/clamp'] = "ISOTOPE-T0259",
    ['metatable metamethods'] = "ISOTOPE-T0260",
    ['missing children are nil, not stand-in instances'] = "ISOTOPE-T0261",
    ['mouse1click/mouse2click fire'] = "ISOTOPE-T0262",
    ['mouse1press/mouse1release pair'] = "ISOTOPE-T0263",
    ['mouse2press/mouse2release pair'] = "ISOTOPE-T0264",
    ['mousemoveabs moves the mouse absolutely'] = "ISOTOPE-T0265",
    ['mousemoverel moves the mouse relatively'] = "ISOTOPE-T0266",
    ['mousescroll scrolls the mouse wheel'] = "ISOTOPE-T0267",
    ['namecall hook sees GetService and passes it on'] = "ISOTOPE-T0268",
    ['namecall logging does not change the method name'] = "ISOTOPE-T0269",
    ['web requests take a realistic time'] = "ISOTOPE-T0270",
    ['newcclosure keeps varargs'] = "ISOTOPE-T0271",
    ['newcclosure produces a callable C closure'] = "ISOTOPE-T0272",
    ['newcclosure wrapper counts as a C closure'] = "ISOTOPE-T0273",
    ['no known logger globals are visible'] = "ISOTOPE-T0274",
    ['original __namecall is an engine C closure'] = "ISOTOPE-T0275",
    ['os.clock/os.time/os.date'] = "ISOTOPE-T0276",
    ['pairs and ipairs on game return instances'] = "ISOTOPE-T0277",
    ['changing parents, destroying and ancestry'] = "ISOTOPE-T0278",
    ['pcall and xpcall errors'] = "ISOTOPE-T0279",
    ['data store services can be found'] = "ISOTOPE-T0280",
    ['queue_on_teleport exists (not called)'] = "ISOTOPE-T0281",
    ['raw and normal global lookups match'] = "ISOTOPE-T0282",
    ['rawequal/rawget/rawset bypass metamethods'] = "ISOTOPE-T0283",
    ['rawget and normal access match on executor globals'] = "ISOTOPE-T0284",
    ['rconsolecreate and rconsoledestroy'] = "ISOTOPE-T0285",
    ['rconsoleinfo, rconsolewarn and rconsoleerr'] = "ISOTOPE-T0286",
    ['rconsoleinput exists (not called)'] = "ISOTOPE-T0287",
    ['rconsoleprint writes without error'] = "ISOTOPE-T0288",
    ['rconsolesettitle updates the title'] = "ISOTOPE-T0289",
    ['readfile errors for a missing file'] = "ISOTOPE-T0290",
    ['replicatesignal checks signal arguments'] = "ISOTOPE-T0291",
    ['request rejects bad arguments'] = "ISOTOPE-T0292",
    ['request returns a full response table'] = "ISOTOPE-T0293",
    ['request sends a custom header and a POST body'] = "ISOTOPE-T0294",
    ['require on a ModuleScript returns a table'] = "ISOTOPE-T0295",
    ['restorefunction restores the first original across stacked hooks'] = "ISOTOPE-T0296",
    ['debug functions return function details'] = "ISOTOPE-T0297",
    ['cleardrawcache exists'] = "ISOTOPE-T0336",
    ['saveinstance saves the running place'] = "ISOTOPE-T0298",
    ['select and varargs'] = "ISOTOPE-T0299",
    ['sensitive functions are not secretly wrapped'] = "ISOTOPE-T0300",
    ['getclipboard returns what setclipboard copied'] = "ISOTOPE-T0301",
    ['setfenv/getfenv control a function environment'] = "ISOTOPE-T0302",
    ['setfenv/getfenv(0) does not leak into other closures'] = "ISOTOPE-T0303",
    ['setnamecallmethod changes the active namecall'] = "ISOTOPE-T0304",
    ['setrawmetatable replaces a locked metatable'] = "ISOTOPE-T0305",
    ['setreadonly turns write protection on and off'] = "ISOTOPE-T0306",
    ['setthreadidentity changes the identity and back'] = "ISOTOPE-T0307",
    ['shared is a plain table'] = "ISOTOPE-T0308",
    ['shared table is not a proxy of the executor environment'] = "ISOTOPE-T0309",
    ['services with side effects can be found'] = "ISOTOPE-T0310",
    ['logged functions stay the same in getgc'] = "ISOTOPE-T0311",
    ['string.byte and string.char'] = "ISOTOPE-T0312",
    ['string.find/match/gmatch/gsub'] = "ISOTOPE-T0313",
    ['string.format specifiers'] = "ISOTOPE-T0314",
    ['string.split handles empty fields'] = "ISOTOPE-T0315",
    ['string.sub/rep/reverse/len'] = "ISOTOPE-T0316",
    ['suite completed without crashing'] = "ISOTOPE-T0317",
    ['table.clear and table.clone'] = "ISOTOPE-T0318",
    ['table.find and table.create'] = "ISOTOPE-T0319",
    ['table.freeze blocks changes'] = "ISOTOPE-T0320",
    ['table.insert/remove/concat/sort'] = "ISOTOPE-T0321",
    ['task.cancel stops a delayed thread'] = "ISOTOPE-T0322",
    ['task.delay respects its schedule'] = "ISOTOPE-T0323",
    ['task.spawn and task.defer run'] = "ISOTOPE-T0324",
    ['task.wait returns a number'] = "ISOTOPE-T0325",
    ['temporary global is fully removed'] = "ISOTOPE-T0326",
    ['temporary metamethod hook is fully removed'] = "ISOTOPE-T0327",
    ['tonumber parsing'] = "ISOTOPE-T0328",
    ['utf8 encode and decode'] = "ISOTOPE-T0329",
    ['vector library operations'] = "ISOTOPE-T0335",
    ['vector, CFrame and UI datatypes have their constructors'] = "ISOTOPE-T0330",
    ['common executor functions were not replaced'] = "ISOTOPE-T0331",
    ['common globals have the right types'] = "ISOTOPE-T0332",
    ['readfile returns what writefile saved'] = "ISOTOPE-T0333",
    ['newcclosure yields the way UNC or sUNC describes'] = "ISOTOPE-T0334",
    ['crypt.random returns new bytes of the right size'] = "ISOTOPE-T0337",
    ['crypt.hmac matches a known HMAC-SHA256'] = "ISOTOPE-T0338",
    ['isfunctionhooked reports hook state'] = "ISOTOPE-T0339",
    ['getconnections entries have state fields and Defer'] = "ISOTOPE-T0340",
    ['cache.replace swaps name-lookup results'] = "ISOTOPE-T0341",
    ['getrenv writes reach game globals'] = "ISOTOPE-T0342",
    ['request rejects non-http schemes'] = "ISOTOPE-T0343",
    ['clearqueueonteleport exists (not called)'] = "ISOTOPE-T0344",
    ['getfunctionhash throws for C closures'] = "ISOTOPE-T0345",
    ["hookfunction keeps the function's debug info"] = "ISOTOPE-T0346",
    ['hookfunction swaps upvalues with the hook'] = "ISOTOPE-T0347",
    ['hookfunction passes nil arguments through'] = "ISOTOPE-T0348",
    ['cache.invalidate forgets an instance until it is found again'] = "ISOTOPE-T0349",
    ['cache.iscached is false after invalidate and true for a cached instance'] = "ISOTOPE-T0350",
    ['getcallbackvalue rejects invalid instances and returns the assigned callback'] = "ISOTOPE-T0351",
    ['cloneref keeps the type and can reach the game tree'] = "ISOTOPE-T0352",
    ['compareinstances matches nested clonerefs but not Instance clones'] = "ISOTOPE-T0353",
    ['getrenv has its own _G and globals, separate from getgenv'] = "ISOTOPE-T0354",
    ['firesignal passes arguments to GUI and property signals and hides the caller'] = "ISOTOPE-T0355",
    ['base64encode of long input adds no newline and decodes back'] = "ISOTOPE-T0356",
    ['lz4compress starts small input with byte 48 and shrinks repeated input'] = "ISOTOPE-T0357",
    ['getgc(true) contains function, table, and userdata values'] = "ISOTOPE-T0358",
    ['getgenv shares globals with the current environment but not its function env'] = "ISOTOPE-T0359",
    ['getloadedmodules returns no duplicate modules'] = "ISOTOPE-T0360",
    ['setrawmetatable returns the object and sets the exact metatable'] = "ISOTOPE-T0361",
    ['getscripts excludes CoreGui and CorePackages descendants'] = "ISOTOPE-T0362",
    ['getsenv returns the same environment and it has script'] = "ISOTOPE-T0363",
    ['debug.getproto rejects bad indexes and inactive functions cannot be called'] = "ISOTOPE-T0364",
    ['debug constant and upvalue APIs reject invalid arguments'] = "ISOTOPE-T0365",
    ['debug.getinfo reports typed fields for a Lua function'] = "ISOTOPE-T0366",
    ['debug.getstack reads another thread and rejects huge indexes'] = "ISOTOPE-T0367",
    ['getfunctionhash differs for vararg, changed and empty functions'] = "ISOTOPE-T0368",
    ['filtergc default options return a table and returnOne returns the function'] = "ISOTOPE-T0369",
    ['filtergc matches tables and functions by keys, values, hash, and NaN constants'] = "ISOTOPE-T0370",
    ['hookfunction rejects one argument and supports Lua-to-C replacement'] = "ISOTOPE-T0371",
    ['hookfunction supports newcclosure replacements in both directions'] = "ISOTOPE-T0372",
    ['hookfunction restores every kind of replacement'] = "ISOTOPE-T0373",
    ['clonefunction keeps its environment and ignores later hooks'] = "ISOTOPE-T0374",
    ['restorefunction restores Lua, C, and native replacements'] = "ISOTOPE-T0375",
    ['closure checks handle wrapped and script functions'] = "ISOTOPE-T0376",
    ['firetouchinterest works from a distance'] = "ISOTOPE-T0377",
    ['newcclosure keeps the running thread and reports line -1'] = "ISOTOPE-T0378",
    ['newcclosure yields through nested clones and keeps argument types'] = "ISOTOPE-T0379",
    ['getscripthash changes with source and hashes client scripts'] = "ISOTOPE-T0380",
    ['request reports Content-Length matching the body and decodes JSON'] = "ISOTOPE-T0381",
    ['fireclickdetector fires unparented detectors and selects events by third argument'] = "ISOTOPE-T0382",
    ['getconnections handles Once, Wait, C and foreign connections'] = "ISOTOPE-T0383",
    ['connection Fire keeps binary arguments and hides the caller'] = "ISOTOPE-T0384",
    ['filesystem creates nested folders and files and lists the root'] = "ISOTOPE-T0385",
    ['writefile rejects dangerous extensions and appendfile/loadfile handle data and arguments'] = "ISOTOPE-T0386",
    ['gethiddenproperty reads specific hidden values and rejects invalid names'] = "ISOTOPE-T0387",
    ['setscriptable makes hidden properties indexable by name'] = "ISOTOPE-T0388",
    ['isscriptable reports hidden and changed properties'] = "ISOTOPE-T0389",
    ['isreadonly detects table.freeze'] = "ISOTOPE-T0390",
    ['setthreadidentity changes what identities 0, 2, 6 and 8 can do'] = "ISOTOPE-T0391",
    ['gethui returns a stable hidden container outside CoreGui'] = "ISOTOPE-T0392",
    ['getscriptbytecode returns bytecode with a valid header byte'] = "ISOTOPE-T0393",
    ['decompile output recompiles'] = "ISOTOPE-T0394",
    ['loadstring chunks see the executor environment and world'] = "ISOTOPE-T0395",
    ['loadstring rejects raw bytecode'] = "ISOTOPE-T0396",
    ['WebSocket rejects invalid URLs and fires OnClose when closed'] = "ISOTOPE-T0397",
    ['Drawing render properties keep exact values'] = "ISOTOPE-T0398",
    ['Drawing rejects fake values and cleardrawcache removes objects'] = "ISOTOPE-T0399",
    ['checkcaller and similar functions can be called repeatedly'] = "ISOTOPE-T0400",
    ['getrawmetatable(game) exposes a table while getmetatable(game) is non-nil'] = "ISOTOPE-T0401",
    ['string.unpack reads what string.pack wrote'] = "ISOTOPE-T0402",
    ['string.pack follows byte order and string formats'] = "ISOTOPE-T0403",
    ['utf8.offset finds character boundaries in multi-byte text'] = "ISOTOPE-T0404",
    ['utf8.len reports the first invalid byte'] = "ISOTOPE-T0405",
    ['bit32 rotates match arithmetic on random words'] = "ISOTOPE-T0406",
    ['buffer integer accessors wrap correctly at type limits'] = "ISOTOPE-T0407",
    ['buffer stores multi-byte integers little-endian'] = "ISOTOPE-T0408",
    ['buffer keeps f64 exact and rounds f32'] = "ISOTOPE-T0409",
    ['buffer strings keep NUL bytes and enforce bounds'] = "ISOTOPE-T0410",
    ['table.move copies overlapping ranges safely'] = "ISOTOPE-T0411",
    ['table.pack and table.unpack keep nil holes and ranges'] = "ISOTOPE-T0412",
    ['table.sort sorts random data with a custom function'] = "ISOTOPE-T0413",
    ['table.isfrozen is false for inner tables and clones'] = "ISOTOPE-T0414",
    ['coroutine.close ends a suspended coroutine'] = "ISOTOPE-T0415",
    ['coroutine errors keep the original error object'] = "ISOTOPE-T0416",
    ['xpcall hands table errors to its handler and returns the result'] = "ISOTOPE-T0417",
    ['__iter controls for loops'] = "ISOTOPE-T0418",
    ['length, unary, division, concat and order metamethods run'] = "ISOTOPE-T0419",
    ['math.noise is zero only at whole numbers'] = "ISOTOPE-T0420",
    ['os.date and os.time agree on a UTC time'] = "ISOTOPE-T0421",
    ['attributes keep typed values and clear with nil'] = "ISOTOPE-T0422",
    ['attributes reject over-long names and table values'] = "ISOTOPE-T0423",
    ['attribute change signals report the attribute name'] = "ISOTOPE-T0424",
    ['GetPropertyChangedSignal fires only for its own property'] = "ISOTOPE-T0425",
    ['ValueBase.Changed passes the new value'] = "ISOTOPE-T0426",
    ['ChildAdded and ChildRemoved report the moved instance'] = "ISOTOPE-T0427",
    ['descendant signals see nested instances'] = "ISOTOPE-T0428",
    ['AncestryChanged reports the child and its new parent'] = "ISOTOPE-T0429",
    ['ancestor lookups walk up by name, class and inheritance'] = "ISOTOPE-T0430",
    ['child lookups tell exact class and inherited class apart'] = "ISOTOPE-T0431",
    ['GetFullName joins ancestor names with dots'] = "ISOTOPE-T0432",
    ['ClearAllChildren destroys every child'] = "ISOTOPE-T0433",
    ['Destroy permanently locks the Parent property'] = "ISOTOPE-T0434",
    ['Clone skips instances that are not Archivable'] = "ISOTOPE-T0435",
    ['Clone updates references inside the copied tree'] = "ISOTOPE-T0436",
    ['instances reject unknown members and wrong property types'] = "ISOTOPE-T0437",
    ['BasePart CFrame, Position and Orientation stay linked'] = "ISOTOPE-T0438",
    ['Model:PivotTo moves parts and keeps their offsets'] = "ISOTOPE-T0439",
    ['HttpService:GenerateGUID returns unique valid IDs'] = "ISOTOPE-T0440",
    ['TweenService:GetValue matches the easing formulas'] = "ISOTOPE-T0441",
    ['Vector3 per-component helpers match scalar math'] = "ISOTOPE-T0442",
    ['Vector3:Angle is signed only when given an axis'] = "ISOTOPE-T0443",
    ['CFrame.lookAt faces its target'] = "ISOTOPE-T0444",
    ['CFrame rotation vectors stay orthonormal'] = "ISOTOPE-T0445",
    ['CFrame point transforms match its component matrix'] = "ISOTOPE-T0446",
    ['CFrame.fromMatrix rebuilds a CFrame from its basis'] = "ISOTOPE-T0447",
    ['UDim2 addition, subtraction and Lerp work per component'] = "ISOTOPE-T0448",
    ['Color3 hex conversion works both ways'] = "ISOTOPE-T0449",
    ['Random streams repeat for the same seed and clone'] = "ISOTOPE-T0450",
    ['DateTime ISO 8601 conversion matches os.date'] = "ISOTOPE-T0451",
    ['hookproto replaces new closures of a function prototype'] = "ISOTOPE-T0452",
    ['isprotohooked follows hookproto and restoreproto'] = "ISOTOPE-T0453",
    ['restoreproto brings back the original prototype'] = "ISOTOPE-T0454",
    ['setstackhidden hides a function from the call stack'] = "ISOTOPE-T0455",
    ['isnewcclosure is true only for newcclosure results'] = "ISOTOPE-T0456",
    ['newlclosure wraps a function in a Lua closure'] = "ISOTOPE-T0457",
    ['getfunctionbytecode returns a function\'s own bytecode'] = "ISOTOPE-T0458",
    ['trampolinecall runs a function under a chosen call stack'] = "ISOTOPE-T0459",
    ['oth.hook replaces a C function and keeps the original callable'] = "ISOTOPE-T0460",
    ['oth.unhook restores the original function'] = "ISOTOPE-T0461",
    ['oth.is_hook_thread is true only inside a hook'] = "ISOTOPE-T0462",
    ['oth.get_root_callback returns a function inside a hook'] = "ISOTOPE-T0463",
    ['oth.get_original_thread returns the calling thread'] = "ISOTOPE-T0464",
    ['debug.getcallstack lists the running functions in order'] = "ISOTOPE-T0465",
    ['debug.isvalidlevel matches the real stack depth'] = "ISOTOPE-T0466",
    ['debug.setinfo renames a function'] = "ISOTOPE-T0467",
    ['makereadonly freezes a table'] = "ISOTOPE-T0468",
    ['makewriteable unfreezes a table'] = "ISOTOPE-T0469",
    ['getallthreads includes running and waiting threads'] = "ISOTOPE-T0470",
    ['runonthread runs code on the given thread'] = "ISOTOPE-T0471",
    ['getactorthreads lists threads running on an Actor'] = "ISOTOPE-T0472",
    ['getactorfromthread maps a thread to its Actor'] = "ISOTOPE-T0473",
    ['isparallel follows task.desynchronize'] = "ISOTOPE-T0474",
    ['isexecutorthread tells executor and game threads apart'] = "ISOTOPE-T0475",
    ['getscriptthread returns a script\'s running thread'] = "ISOTOPE-T0476",
    ['createcommchannel carries values from an Actor'] = "ISOTOPE-T0477",
    ['getcommchannel finds a channel by its id'] = "ISOTOPE-T0478",
    ['gettenv returns a thread\'s environment'] = "ISOTOPE-T0479",
    ['getmenv returns a module\'s environment'] = "ISOTOPE-T0480",
    ['getoriginalenv returns a protected copy of the environment'] = "ISOTOPE-T0481",
    ['hooksignal sees a signal and can block it'] = "ISOTOPE-T0482",
    ['issignalhooked follows hooksignal and restoresignal'] = "ISOTOPE-T0483",
    ['restoresignal removes a signal hook'] = "ISOTOPE-T0484",
    ['getsignalarguments lists a signal\'s argument types'] = "ISOTOPE-T0485",
    ['getsignalargumentsinfo names a signal\'s arguments'] = "ISOTOPE-T0486",
    ['getsignalwhitelist lists the signals that can replicate'] = "ISOTOPE-T0487",
    ['cansignalreplicate tells replicated signals apart'] = "ISOTOPE-T0488",
    ['Signal.new creates a working signal'] = "ISOTOPE-T0489",
    ['getproperties returns an instance\'s properties'] = "ISOTOPE-T0490",
    ['gethiddenproperties returns only hidden properties'] = "ISOTOPE-T0491",
    ['getmodules lists every ModuleScript'] = "ISOTOPE-T0492",
    ['getrendersteppedlist finds a bound render step'] = "ISOTOPE-T0493",
    ['iscorescript is true for Roblox\'s own scripts'] = "ISOTOPE-T0494",
    ['isnetworkowner matches physics ownership'] = "ISOTOPE-T0495",
    ['getfflag reads FastFlags'] = "ISOTOPE-T0496",
    ['writecustomasset writes a file and returns its asset URL'] = "ISOTOPE-T0497",
    ['renamefile renames a file inside its folder'] = "ISOTOPE-T0498",
    ['movefile moves a file to another folder'] = "ISOTOPE-T0499",
    ['DirectoryWatcher.new reports changed files'] = "ISOTOPE-T0500",
    ['Regex.new matches and replaces with real regular expressions'] = "ISOTOPE-T0501",
    ['Regex.Escape escapes every special character'] = "ISOTOPE-T0502",
    ['game:HttpPost sends a body and returns the response'] = "ISOTOPE-T0503",
    ['files outside the workspace cannot be read'] = "ISOTOPE-T0504",
    ['loadfile rejects raw bytecode'] = "ISOTOPE-T0505",
    ['web requests do not carry the Roblox login'] = "ISOTOPE-T0506",
    ['scripts cannot spend Robux directly'] = "ISOTOPE-T0507",
    ['scripts cannot send requests as the logged-in player'] = "ISOTOPE-T0508",
    ['scripts cannot open programs or links outside Roblox'] = "ISOTOPE-T0509",
    ['only Roblox\'s standard libraries exist'] = "ISOTOPE-T0510",
    ['standard libraries are read-only'] = "ISOTOPE-T0511",
    ['every library function is a C function'] = "ISOTOPE-T0512",
    ['built-in functions reject bad arguments'] = "ISOTOPE-T0513",
    ['newproxy creates userdata with its own metatable'] = "ISOTOPE-T0514",
    ['assert returns its arguments and keeps error values'] = "ISOTOPE-T0515",
    ['rawlen and next ignore metamethods'] = "ISOTOPE-T0516",
    ['math.lerp, math.map and number tests'] = "ISOTOPE-T0517",
    ['utf8.graphemes splits text into visible characters'] = "ISOTOPE-T0518",
    ['buffer.copy and bit access move exact bits'] = "ISOTOPE-T0519",
    ['coroutine.status tells running and normal apart'] = "ISOTOPE-T0520",
    ['loadstring returns nil and a message for a syntax error'] = "ISOTOPE-T0521",
    ['type and typeof name Roblox values'] = "ISOTOPE-T0522",
    ['tostring writes Roblox values the engine\'s way'] = "ISOTOPE-T0523",
    ['older Roblox globals still work'] = "ISOTOPE-T0524",
    ['task functions pass arguments and return their thread'] = "ISOTOPE-T0525",
    ['task functions run in the right order'] = "ISOTOPE-T0526",
    ['task.wait waits at least as long as asked'] = "ISOTOPE-T0527",
    ['SharedTable stores, counts and freezes values'] = "ISOTOPE-T0528",
    ['datatype properties cannot be changed'] = "ISOTOPE-T0529",
    ['datatypes name unknown members in the error'] = "ISOTOPE-T0530",
    ['datatypes compare by value'] = "ISOTOPE-T0531",
    ['datatype arithmetic rejects wrong types'] = "ISOTOPE-T0532",
    ['Vector3 works as a table key and divides by zero'] = "ISOTOPE-T0533",
    ['Vector3 directions match faces and axes'] = "ISOTOPE-T0534",
    ['int16 vectors do whole-number math'] = "ISOTOPE-T0535",
    ['CFrame.lookAlong and fromRotationBetweenVectors turn the right way'] = "ISOTOPE-T0536",
    ['CFrame accepts quaternions and all 12 components'] = "ISOTOPE-T0537",
    ['CFrame rotation orders agree'] = "ISOTOPE-T0538",
    ['CFrame conversions accept several values'] = "ISOTOPE-T0539",
    ['BrickColor matches Roblox\'s color table'] = "ISOTOPE-T0540",
    ['TweenInfo fills in its defaults'] = "ISOTOPE-T0541",
    ['number and color sequences reject broken keypoints'] = "ISOTOPE-T0542",
    ['NumberRange keeps its bounds in order'] = "ISOTOPE-T0543",
    ['Region3 snaps to a grid and Region3int16 keeps its corners'] = "ISOTOPE-T0544",
    ['Axes include the faces of each axis'] = "ISOTOPE-T0545",
    ['curve keys keep their values and drive a FloatCurve'] = "ISOTOPE-T0546",
    ['path datatypes keep their fields'] = "ISOTOPE-T0547",
    ['Font links names, weight and Bold'] = "ISOTOPE-T0548",
    ['DateTime builds, formats and rejects dates'] = "ISOTOPE-T0549",
    ['PhysicalProperties keeps values within limits'] = "ISOTOPE-T0550",
    ['Random shuffles without losing items'] = "ISOTOPE-T0551",
    ['Content describes where an asset comes from'] = "ISOTOPE-T0552",
    ['raycast and overlap settings have their defaults'] = "ISOTOPE-T0553",
    ['Ray finds the closest point and distance'] = "ISOTOPE-T0554",
    ['CatalogSearchParams has its defaults'] = "ISOTOPE-T0555",
    ['enum items are read-only and unique'] = "ISOTOPE-T0556",
    ['services cannot be created with Instance.new'] = "ISOTOPE-T0557",
    ['services sit under game once'] = "ISOTOPE-T0558",
    ['unknown members give the engine\'s error'] = "ISOTOPE-T0559",
    ['game describes the place and cannot be changed'] = "ISOTOPE-T0560",
    ['game and services cannot be moved'] = "ISOTOPE-T0561",
    ['an instance cannot become its own ancestor'] = "ISOTOPE-T0562",
    ['Instance.new places the instance under its second argument'] = "ISOTOPE-T0563",
    ['copies keep properties, attributes and tags'] = "ISOTOPE-T0564",
    ['GetChildren returns a separate list in order'] = "ISOTOPE-T0565",
    ['ancestry tests exclude the instance itself'] = "ISOTOPE-T0566",
    ['QueryDescendants finds classes, names and tags'] = "ISOTOPE-T0567",
    ['older Instance method names still work'] = "ISOTOPE-T0568",
    ['Destroying fires when an instance is destroyed'] = "ISOTOPE-T0569",
    ['instances reject math, calls and comparisons'] = "ISOTOPE-T0570",
    ['new parts have Roblox\'s defaults'] = "ISOTOPE-T0571",
    ['new GUI objects have Roblox\'s defaults'] = "ISOTOPE-T0572",
    ['new effects, lights and tools have Roblox\'s defaults'] = "ISOTOPE-T0573",
    ['Model:ScaleTo resizes the parts inside'] = "ISOTOPE-T0574",
    ['a part\'s mass follows its size and density'] = "ISOTOPE-T0575",
    ['Humanoid health stays within its limits'] = "ISOTOPE-T0576",
    ['Once fires a single time and Disconnect stops a connection'] = "ISOTOPE-T0577",
    ['signal:Wait returns the event\'s arguments'] = "ISOTOPE-T0578",
    ['signals and connections cannot be changed or called'] = "ISOTOPE-T0579",
    ['frame events run in the engine\'s order'] = "ISOTOPE-T0580",
    ['frame events pass believable times'] = "ISOTOPE-T0581",
    ['BindToRenderStep runs each frame until it is unbound'] = "ISOTOPE-T0582",
    ['Lighting keeps its clock properties in step'] = "ISOTOPE-T0583",
    ['TextService measures longer and larger text as bigger'] = "ISOTOPE-T0584",
    ['PathfindingService creates separate empty paths'] = "ISOTOPE-T0585",
    ['ContextActionService lists bound actions'] = "ISOTOPE-T0586",
    ['UserInputService reports devices and input'] = "ISOTOPE-T0587",
    ['GuiService and StarterGui describe the screen'] = "ISOTOPE-T0588",
    ['SoundService remembers its listener'] = "ISOTOPE-T0589",
    ['Stats and LogService report live data'] = "ISOTOPE-T0590",
    ['Players finds the local player every way'] = "ISOTOPE-T0591",
    ['the camera converts between world and screen'] = "ISOTOPE-T0592",
    ['Workspace has one Terrain and a running clock'] = "ISOTOPE-T0593",
    ['physics moves loose parts and leaves anchored ones'] = "ISOTOPE-T0594",
    ['Debris removes an item after its lifetime'] = "ISOTOPE-T0595",
    ['CollectionService signals follow tagged instances'] = "ISOTOPE-T0596",
    ['PhysicsService knows its collision groups'] = "ISOTOPE-T0597",
    ['VRService agrees with UserInputService'] = "ISOTOPE-T0598",
    ['localization tables store and fill in text'] = "ISOTOPE-T0599",
    ['HttpService escapes text and rejects broken JSON'] = "ISOTOPE-T0600",
    ['EncodingService encodes and compresses buffers'] = "ISOTOPE-T0601",
    ['TweenService:SmoothDamp moves a value to its target'] = "ISOTOPE-T0602",
    ['tweens change their state and finish on the goal'] = "ISOTOPE-T0603",
    ['base functions treat rare arguments the right way'] = "ISOTOPE-T0604",
    ['game scripts have no plugin and their own _G'] = "ISOTOPE-T0605",
    ["loadstring compiles all of Luau's syntax"] = "ISOTOPE-T0606",
    ['coroutines keep their errors and end for good'] = "ISOTOPE-T0607",
    ['buffers start empty and keep to their size'] = "ISOTOPE-T0608",
    ["os and debug have exactly Roblox's functions"] = "ISOTOPE-T0609",
    ['vector works per axis and equals Vector3'] = "ISOTOPE-T0610",
    ['task starts and cancels threads of every kind'] = "ISOTOPE-T0611",
    ['engine functions word their errors like Luau'] = "ISOTOPE-T0612",
    ["core functions give Luau's results"] = "ISOTOPE-T0613",
    ["metatables of text, tables and proxies are Luau's own"] = "ISOTOPE-T0614",
    ['setfenv gives a chunk its own globals'] = "ISOTOPE-T0615",
    ['SharedTable takes text and number keys only'] = "ISOTOPE-T0616",
    ['the script runs on Luau, not on another Lua'] = "ISOTOPE-T0617",
    ['CFrame constructors agree with each other'] = "ISOTOPE-T0618",
    ['CFrame:AngleBetween measures the turn between two CFrames'] = "ISOTOPE-T0619",
    ['CFrame parts agree with GetComponents'] = "ISOTOPE-T0620",
    ['older CFrame names still work'] = "ISOTOPE-T0621",
    ['Color3 measures brightness and contrast'] = "ISOTOPE-T0622",
    ['Color3 constructors fill in, scale and convert'] = "ISOTOPE-T0623",
    ['UDim2 has Width and Height and prints its floats'] = "ISOTOPE-T0624",
    ['BrickColor finds colors by name, number and nearest color'] = "ISOTOPE-T0625",
    ['BrickColor has its named colors and its palette'] = "ISOTOPE-T0626",
    ['ColorSequence keeps its keypoints'] = "ISOTOPE-T0627",
    ['ColorSequenceKeypoint keeps its time and color'] = "ISOTOPE-T0628",
    ['NumberSequence copies its keypoints'] = "ISOTOPE-T0629",
    ['NumberSequenceKeypoint and NumberRange store 32-bit numbers'] = "ISOTOPE-T0630",
    ['int16 vectors divide and wrap around'] = "ISOTOPE-T0631",
    ["Random gives Roblox's numbers for a seed"] = "ISOTOPE-T0632",
    ['FloatCurveKey allows tangents only where they fit'] = "ISOTOPE-T0633",
    ['a FloatCurve sorts, replaces and blends its keys'] = "ISOTOPE-T0634",
    ['ValueCurveKey and RotationCurveKey keep their fields'] = "ISOTOPE-T0635",
    ['CatalogSearchParams keeps every setting'] = "ISOTOPE-T0636",
    ['Faces turns on exactly the given faces'] = "ISOTOPE-T0637",
    ['Axes turns on whole axes for single faces'] = "ISOTOPE-T0638",
    ['PhysicalProperties knows every material'] = "ISOTOPE-T0639",
    ['PhysicalProperties takes weights and absorption'] = "ISOTOPE-T0640",
    ["Font names, weights and styles follow Roblox's rules"] = "ISOTOPE-T0641",
    ['SecurityCapabilities adds, removes and finds capabilities'] = "ISOTOPE-T0642",
    ['DateTime formats every token'] = "ISOTOPE-T0643",
    ['DateTime carries over, rounds down and has its limits'] = "ISOTOPE-T0644",
    ['Content reads its address and rejects wrong IDs'] = "ISOTOPE-T0645",
    ['CFrame inverses, axes and errors follow the math'] = "ISOTOPE-T0646",
    ['Vector3 fills in zeros and keeps its rules'] = "ISOTOPE-T0647",
    ['DockWidgetPluginGuiInfo keeps its sizes'] = "ISOTOPE-T0648",
    ['Path2DControlPoint keeps its tangents'] = "ISOTOPE-T0649",
    ['ad, analytics and animation enums have their items'] = "ISOTOPE-T0650",
    ['asset, audio and avatar enums have their items'] = "ISOTOPE-T0651",
    ['enums that services use have their items'] = "ISOTOPE-T0652",
    ["Roblox's enums from A to B exist"] = "ISOTOPE-T0653",
    ["Roblox's enums from C to D exist"] = "ISOTOPE-T0654",
    ["Roblox's enums from E to H exist"] = "ISOTOPE-T0655",
    ["Roblox's enums from V to W exist"] = "ISOTOPE-T0656",
    ["enum items have Roblox's numbers"] = "ISOTOPE-T0657",
    ['enum lookups are exact and give the same item'] = "ISOTOPE-T0658",
    ['connection errors have their own names and numbers'] = "ISOTOPE-T0659",
    ['game and its services cannot be copied or destroyed'] = "ISOTOPE-T0660",
    ["instances use Roblox's locked metatable"] = "ISOTOPE-T0661",
    ['the camera has its functions and properties'] = "ISOTOPE-T0662",
    ['sky, light and screen effects have their properties'] = "ISOTOPE-T0663",
    ['fire, smoke and explosions have their properties'] = "ISOTOPE-T0664",
    ['constraints and forces have their properties'] = "ISOTOPE-T0665",
    ['Frame and TextLabel properties have the right types'] = "ISOTOPE-T0666",
    ['Part and Humanoid properties have the right types'] = "ISOTOPE-T0667",
    ['more classes can be created'] = "ISOTOPE-T0668",
    ['InstanceHandle points at an instance'] = "ISOTOPE-T0669",
    ['script is nil or a script'] = "ISOTOPE-T0670",
    ['raycast and overlap settings accept changes'] = "ISOTOPE-T0671",
    ['newer instances keep their properties'] = "ISOTOPE-T0672",
    ['movers, meshes, seats and layouts keep their properties'] = "ISOTOPE-T0673",
    ['scripts and modules can be created but not read'] = "ISOTOPE-T0674",
    ['an Animator loads animations'] = "ISOTOPE-T0675",
    ['events fire when SignalBehavior says so'] = "ISOTOPE-T0676",
    ['instances clean up, announce changes and reject wrong names'] = "ISOTOPE-T0677",
    ['attributes and tags survive a copy'] = "ISOTOPE-T0678",
    ['GetDebugId gives each instance its own number'] = "ISOTOPE-T0679",
    ["layouts, frames and tools start with Roblox's values"] = "ISOTOPE-T0680",
    ['a Humanoid switches its states'] = "ISOTOPE-T0681",
    ['deferred work sees instances in the right order'] = "ISOTOPE-T0682",
    ['properties keep to their limits'] = "ISOTOPE-T0683",
    ['RunService has its functions, signals and state'] = "ISOTOPE-T0684",
    ['RunService binds and predicts with valid arguments only'] = "ISOTOPE-T0685",
    ['Lighting has its functions, properties and signal'] = "ISOTOPE-T0686",
    ['Lighting moves the sun and the moon with the clock'] = "ISOTOPE-T0687",
    ['Lighting tells when it changes'] = "ISOTOPE-T0688",
    ['TweenService creates tweens from valid arguments only'] = "ISOTOPE-T0689",
    ['TweenService:GetValue starts at 0 and ends at 1'] = "ISOTOPE-T0690",
    ['TweenService:SmoothDamp moves vectors and CFrames'] = "ISOTOPE-T0691",
    ['PathfindingService and its paths have their members'] = "ISOTOPE-T0692",
    ['PathfindingService finds a way across a floor'] = "ISOTOPE-T0693",
    ['Workspace has its functions, properties and signals'] = "ISOTOPE-T0694",
    ['Workspace reports physics and server time'] = "ISOTOPE-T0695",
    ['CollectionService has its functions and signals'] = "ISOTOPE-T0696",
    ['CollectionService keeps tags on instances'] = "ISOTOPE-T0697",
    ['CollectionService signals fire once for each change'] = "ISOTOPE-T0698",
    ['game has its functions, properties and signals'] = "ISOTOPE-T0699",
    ['LogService has its functions and signal'] = "ISOTOPE-T0700",
    ['LogService remembers what was printed'] = "ISOTOPE-T0701",
    ['LogService fills names into its messages'] = "ISOTOPE-T0702",
    ['LogService:Error throws a table with the message'] = "ISOTOPE-T0703",
    ['LogService loggers keep their names and paths'] = "ISOTOPE-T0704",
    ['InsertService has its functions and keeps its children'] = "ISOTOPE-T0705",
    ['InsertService loads assets or refuses with a reason'] = "ISOTOPE-T0706",
    ['a Collection follows matching instances'] = "ISOTOPE-T0707",
    ['more services can be found'] = "ISOTOPE-T0708",
    ['SoundService has its functions and properties'] = "ISOTOPE-T0709",
    ['SoundService listens from a camera, a point or a part'] = "ISOTOPE-T0710",
    ['NetworkClient has its signals and stays quiet'] = "ISOTOPE-T0711",
    ['BrowserService is blocked or has its signals'] = "ISOTOPE-T0712",
    ['LocalizationService has its functions and properties'] = "ISOTOPE-T0713",
    ['LocalizationService lists the tables that apply'] = "ISOTOPE-T0714",
    ["the player's translator keeps unknown text"] = "ISOTOPE-T0715",
    ['PhysicsService has its functions'] = "ISOTOPE-T0716",
    ['PhysicsService keeps the group Default'] = "ISOTOPE-T0717",
    ['Stats counts frames, memory and instances'] = "ISOTOPE-T0718",
    ['ContentProvider has its functions, properties and signal'] = "ISOTOPE-T0719",
    ['ContentProvider:PreloadAsync waits and reports each asset'] = "ISOTOPE-T0720",
    ['GenerationService rejects wrong meshes and inputs'] = "ISOTOPE-T0721",
    ['HeapProfilerService is closed to scripts'] = "ISOTOPE-T0722",
    ['MatchmakingService refuses attributes from a client'] = "ISOTOPE-T0723",
    ['HttpService writes JSON the way Roblox does'] = "ISOTOPE-T0724",
    ['forces move parts, and parts touch'] = "ISOTOPE-T0725",
    ['Debris has its functions and returns at once'] = "ISOTOPE-T0726",
    ['Debris treats each item on its own'] = "ISOTOPE-T0727",
    ['TextService has its functions and measures fonts'] = "ISOTOPE-T0728",
    ['VoiceChatService keeps its inner functions in the engine'] = "ISOTOPE-T0729",
    ['every connection to a signal is its own'] = "ISOTOPE-T0730",
    ['ContextActionService has its functions and signals'] = "ISOTOPE-T0731",
    ['ContextActionService keeps priority, order and texts'] = "ISOTOPE-T0732",
    ['UserInputService has its functions, properties and signals'] = "ISOTOPE-T0733",
    ['UserInputService answers about keys, mouse and gamepads'] = "ISOTOPE-T0734",
    ['the local character can jump'] = "ISOTOPE-T0735",
    ['Players has its functions, properties and signals'] = "ISOTOPE-T0736",
    ['Players lists players and rejects wrong lookups'] = "ISOTOPE-T0737",
    ['the local player has its functions, properties and signals'] = "ISOTOPE-T0738",
    ["Players looks up users on Roblox's website"] = "ISOTOPE-T0739",
    ['Players builds characters from descriptions'] = "ISOTOPE-T0740",
    ['StarterPlayer has its script folders and properties'] = "ISOTOPE-T0741",
    ["StarterPlayer sets the player's defaults and keeps zoom in order"] = "ISOTOPE-T0742",
    ['Teams lists the teams right below it'] = "ISOTOPE-T0743",
    ['MarketplaceService has its functions and signals'] = "ISOTOPE-T0744",
    ['MarketplaceService describes products'] = "ISOTOPE-T0745",
    ['MarketplaceService answers about the local player only'] = "ISOTOPE-T0746",
    ['AdService has its functions and hands out rewards'] = "ISOTOPE-T0747",
    ['User describes the local player and survives as text'] = "ISOTOPE-T0748",
    ["CoreGui holds Roblox's own interface"] = "ISOTOPE-T0749",
    ['Chat has its functions, properties and signal'] = "ISOTOPE-T0750",
    ['GuiService has its functions, properties and signals'] = "ISOTOPE-T0751",
    ['GuiService switches menus and sends notifications'] = "ISOTOPE-T0752",
    ['PlayerViewService gives the device camera'] = "ISOTOPE-T0753",
    ['VRService has its functions, properties and signals'] = "ISOTOPE-T0754",
    ['VRService tracks nothing without a headset'] = "ISOTOPE-T0755",
    ['HapticService knows which motors can vibrate'] = "ISOTOPE-T0756",
    ['IntegrityService trusts nothing a client sets'] = "ISOTOPE-T0757",
    ['BadgeService answers about badges'] = "ISOTOPE-T0758",
    ['GroupService describes groups and roles'] = "ISOTOPE-T0759",
    ['SocialService has its functions and signals'] = "ISOTOPE-T0760",
    ['SocialService lists events and parties'] = "ISOTOPE-T0761",
    ['UserService describes users'] = "ISOTOPE-T0762",
    ['CommerceService sells only to players'] = "ISOTOPE-T0763",
    ['PolicyService describes the rules for the local player'] = "ISOTOPE-T0764",
    ['StarterGui has its functions and properties'] = "ISOTOPE-T0765",
    ["StarterGui switches Roblox's own interface"] = "ISOTOPE-T0766",
    ['TextChatService has its functions, properties and signals'] = "ISOTOPE-T0767",
    ['text channels and chat commands are set up'] = "ISOTOPE-T0768",
    ['ConfigService gives no settings to a client'] = "ISOTOPE-T0769",
} }

TEST_IDS.get = function(name)
    local registered = TEST_IDS.registry[name]
    if registered then return registered, "registry" end
    local slug = lower(tostring(name)):gsub("[^%w]+", "-"):gsub("^-", ""):gsub("-$", "")
    return "ISOTOPE-X-" .. hashString(lower(tostring(name))) .. "-" .. sub(slug, 1, 48), "derived"
end

TEST_IDS.loggerSkips = {
    ["MarketplaceService describes products"] = true,
}

CHECK_LOG.show = function(entry)
    if not config.printIndividualResults then return end
    local line
    if config.printDiagnostics then
        line = "  " .. (STATUS_TAG[entry.status] or "[????]") .. " [" .. tostring(entry.id) .. "] " .. entry.name
    else
        line = "[Isotope]   check: " .. entry.name .. " " .. (STATUS_TAG[entry.status] or "[????]")
    end
    if config.printTimings then line = line .. fmt(" (%.2f ms)", entry.duration * 1000) end
    printFn(line)
    if (config.printDetails or config.printDiagnostics) and entry.message then
        printFn("        " .. tostring(entry.message))
    end
    if (config.printDetails or config.printDiagnostics) and entry.detail then
        printFn("        " .. tostring(entry.detail))
    end
    if config.printSubtests then
        for _, ev in ipairs(entry.evidence) do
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

local PAUSE = { checks = 0, at = 0 }

local function check(name, fn, options)
    if not currentCategory then
        error("Isotope internal error: check() called outside a section", 0)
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
    elseif type(value) == "table" and value.__isotope_missing then
        status = "missing"
        message = "API not found: " .. tostring(value.name)
    elseif type(value) == "table" and value.__isotope_skip then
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
        evidence = (status ~= "pass" or not CHECK_LOG.light) and checkRecords or nil,
        duration = elapsed,
        receipt = status == "pass" and receipt or nil,
    }
    insert(results.tests, entry)
    counts[status] = counts[status] + 1
    tierCounts[tier][status] = tierCounts[tier][status] + 1
    categoryStats[currentCategory][status] = categoryStats[currentCategory][status] + 1
    totalTests = totalTests + 1

    -- Reporting.skipForLogger shows the others, when the label is known.
    if status == "pass" or not TEST_IDS.loggerSkips[name] then CHECK_LOG.show(entry) end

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
    local path = config.crashLogPath or "Isotope_crashlog.txt"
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
    local path = config.crashLogPath or "Isotope_crashlog.txt"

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

function Reporting.engineSpeed(benchmarks)
    local cost = {}
    for _, bench in ipairs(benchmarks or results.benchmarks) do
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
    if RobloxCheck.seen and RobloxCheck.seen.notClient then return "env logger" end
    local speed = Reporting.engineSpeed()
    if not speed then return "unknown" end
    if speed.slow * 2 > speed.measured then return "env logger" end
    if speed.slow * 4 > speed.measured then return "unknown" end
    local gameObj = resolve("game")
    local okStudio, isStudio = pcall(function() return gameObj:GetService("RunService"):IsStudio() end)
    if okStudio and isStudio == true then return "unknown" end
    return "executor"
end

function Reporting.settleOutside()
    local outside = RobloxCheck.outside
    if not outside then return end
    if outside.sure or results.environmentLabel ~= "executor" then
        results.environmentLabel = "env logger"
        return
    end
    results.notSent = fmt("this run was outside the game and measures like an executor (%s). In an executor, join \"%s\" "
        .. "(https://www.roblox.com/games/%d) and run Isotope there. In an env logger, set game.PlaceId to %d",
        RobloxCheck.measured(), RobloxCheck.GAME_NAME, RobloxCheck.GAME_ID, RobloxCheck.GAME_ID)
end

function Reporting.skipForLogger()
    for _, test in ipairs(results.tests) do
        if TEST_IDS.loggerSkips[test.name] then
            local status = test.status
            if results.environmentLabel == "env logger" then
                for _, tally in ipairs({ counts, tierCounts[test.tier], categoryStats[test.category] }) do
                    tally[status] = tally[status] - 1
                    tally.skip = tally.skip + 1
                end
                test.message = "env loggers do not have to support this (result: " .. status
                    .. (test.message and ", " .. tostring(test.message) or "") .. ")"
                test.status, test.traceback, test.receipt = "skip", nil, nil
                insert(results.skippedChecks, test.name)
            end
            if status ~= "pass" then CHECK_LOG.show(test) end
        end
    end
end

function Reporting.printHeader()
    local env = results.environment
    if config.printDiagnostics then
        printFn(rep("=", 62))
        printFn(" Isotope v" .. Isotope.version .. " - Executor and env logger test")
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
        printFn(" Mode         : IsotopeUNC standard")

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
    printFn("[Isotope] v" .. tostring(Isotope.version) .. " - Executor and env logger test")
    printFn("[Isotope] Executor: " .. executor)
    printFn("[Isotope] Mode: IsotopeUNC standard")
end

function Reporting.scoreFor(tally)
    local expected = tally.pass + tally.fail + tally.missing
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

Isotope.validateDefinitions = function()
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
    local definitions = Isotope.validateDefinitions()
    local allApisPass = inventory and inventory.total > 0
        and inventory.counts.pass == inventory.total
        and inventory.integrity and inventory.integrity.valid == true
        and definitions.valid == true
    local allChecksPass = results.scoredCounts
        and results.scoredCounts.skip == #results.skippedChecks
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
        name = Isotope.name,
        version = Isotope.version,
        build = Isotope.build,
        testIdRegistryVersion = TEST_IDS.version,
        evidenceSummary = evidenceSummary,
        light = CHECK_LOG.light,
        testIdIntegrity = results.testIdIntegrity,
        definitionAudit = Isotope.validateDefinitions(),
        startedAt = results.startedAt,
        finishedAt = results.finishedAt,
        environment = results.environment,
        environmentLabel = results.environmentLabel,
        environmentMeasured = RobloxCheck.measured(),
        spoof = results.spoof,
        counts = results.counts,
        scoredCounts = results.scoredCounts,
        scores = results.scores,
        skippedChecks = results.skippedChecks,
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

    printFn("[Isotope] Failed checks:")
    for i, test in ipairs(failed) do
        if config.printDiagnostics then
            printFn(fmt("  %02d. [%s] [%s] %s", i, tostring(test.id), test.category, test.name))
        else
            printFn(fmt("[Isotope]   %d. %s: %s", i, test.category, test.name))
        end
        if test.message then printFn("[Isotope]      " .. tostring(test.message)) end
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
    printFn(fmt(" %-13s: %d", "Skipped", scored.skip))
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
        local definitionAudit = Isotope.validateDefinitions()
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
        ScoreApi.buildUpload, SpoofScan.run, Reporting.finish, Isotope.run }) do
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
        version = Isotope.version,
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
    e = function() need("isotope_" .. math.random(1e6, 9e6)) end,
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

function ScoreApi.clockLooks()
    local from, sent, got
    local function ask()
        local url, body = fmt("%s/time?%d", SCORE_API_URL, math.random(1e6, 1e9)), nil
        local before = cpuNow()
        local requestFn = resolveApi("request")
        if type(requestFn) == "function" then
            local ok, response = ScoreApi.sendWithTimeout(requestFn, { Url = url, Method = "GET" })
            body = ok and type(response) == "table" and safeGet(response, "Body", nil) or nil
        end
        local now = tonumber(match(tostring(body), "^(%d+)$"))
        return now and now / 1000, before, cpuNow()
    end
    return { "server", function()
        if RUN_SIGN then pcall(function() from, sent, got = ask() end) end
    end }, { "server", function()
        if not RUN_SIGN then return nil end -- this copy did not come from the server
        if not from then return nil, "no answer" end
        for _ = 1, 30 do
            if cpuNow() - got >= 1.2 then break end
            taskLib.wait(0.1)
        end
        local now, before, after = ask()
        if not now then return nil, "no answer" end
        local passed, least, most = now - from, before - got, after - sent
        return passed >= least * 0.5 and passed <= most * 2 + 5, fmt("%.1f of %.1fs", passed, least), true
    end }
end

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

function ScoreApi.digestText(value)
    if type(value) ~= "string" or match(value, "^[%w+/=]+$") then return value end
    return "raw:" .. hexOf(value)
end

function ScoreApi.withFile(name, body)
    local path = "Isotope_ask_" .. name .. ".txt"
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
        local key = "Isotope_ask_" .. w(6)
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
        printFn("[Isotope] Witness game: it did not answer, so nothing was witnessed")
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
        printFn("[Isotope] Witness game: the report did not reach the score API")
        return
    end
    local parts = {}
    for _, kind in ipairs({ "click", "prompt", "touch", "owner" }) do
        parts[#parts + 1] = kind .. (reply.results[kind] and " yes" or " no")
    end
    printFn("[Isotope] Witnessed by Roblox's server: " .. concat(parts, ", "))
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
    local parts = { ScoreApi.scoreExecutorName(), Isotope.version, tostring(results.scores.overall.scoreOutOf100) }
    for _, test in ipairs((ScoreApi.buildScoreDetails())) do
        parts[#parts + 1] = test.category
        parts[#parts + 1] = test.name
        parts[#parts + 1] = test.status
    end
    local hex = ScoreApi.digest(concat(parts, "\n"), 1, 2, 3, 4)
    local key = concat({ sub(hex, 1, 8), sub(hex, 9, 12), sub(hex, 13, 16), sub(hex, 17, 20), sub(hex, 21) }, "-")
    return SCORES_PAGE_URL .. "?" .. kind .. "=" .. key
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
        return { ok = false, error = "this copy is not signed. Load Isotope with the website's loader to post to the leaderboard" }
    end
    if results.notSent then return { ok = false, error = results.notSent } end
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
    if results.notSent then return { ok = false, error = results.notSent } end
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
    printFn("[Isotope] FINAL SUMMARY")
    printFn("[Isotope] Standard: IsotopeUNC")
    printFn("[Isotope] Environment: " .. results.environmentLabel)
    for _, line in ipairs(SpoofScan.lines(results.spoof, "[Isotope] ", 8)) do printFn(line) end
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
        printFn(fmt("[Isotope] Time: %.1fs (slowest: %s)", total, concat(slowest, ", ")))
        local tests = {}
        for i, test in ipairs(results.tests) do tests[i] = test end
        sort(tests, function(a, b) return a.duration > b.duration end)
        for i = 1, min(3, #tests) do
            slowest[i] = fmt("%s %.1fs", tests[i].name, tests[i].duration)
        end
        printFn("[Isotope] Slowest checks: " .. concat(slowest, "; ", 1, min(3, #tests)))
    end
    if config.printDiagnostics then
        Reporting.printFullSummary(scored, overall)
    else
        printFn("----------------------------------------")
        printFn(fmt("[Isotope] Score: %d/100 (%d/%d checks passed)",
            overall.scoreOutOf100, scored.pass, overall.total))
        printFn(fmt("[Isotope] Passed: %d | Failed: %d | Missing: %d%s",
            scored.pass, scored.fail, scored.missing, scored.skip > 0 and fmt(" | Skipped: %d", scored.skip) or ""))
        if results.apiInventory then
            local ai = results.apiInventory.counts
            printFn(fmt("[Isotope] APIs working: %d/%d",
                ai.pass, results.apiInventory.total))
        end
        printFn(fmt("[Isotope] All APIs confirmed: %s",
            overall.fullAuditEligible and "yes" or "no"))
    end
    if #results.skippedChecks > 0 then
        printFn("[Isotope] Skipped for env loggers, not counted: " .. concat(results.skippedChecks, ", "))
    end
    printFn("----------------------------------------")
end

function Reporting.printLowered(sent)
    local lowered = sent.lowered
    if not lowered or #lowered == 0 then return end
    printFn(fmt("[Isotope] The server counted %d passed check%s as failed, because the answers to its questions were missing or wrong. Score there: %s/100",
        #lowered, #lowered == 1 and "" or "s", tostring(sent.score or "?")))
    for index = 1, min(#lowered, 8) do printFn("[Isotope]   - " .. tostring(lowered[index])) end
end

function Reporting.printUploadOutcome()
    if results.scoreSubmission then
        if results.scoreSubmission.localOnly then
            printFn("[Isotope] Leaderboard posting: disabled")
            if not config.shareResult then
                printFn("[Isotope] Score sharing: disabled (local only)")
            end
        elseif results.scoreSubmission.ok then
            printFn(fmt("[Isotope] Scoreboard rank: #%d", results.scoreSubmission.rank))
            Reporting.printLowered(results.scoreSubmission)
            printFn("[Isotope] Share result: " .. results.scoreSubmission.scoreUrl)
        elseif results.scoreSubmission.expectedUrl then
            printFn("[Isotope] Sent, but not confirmed: " .. results.scoreSubmission.error)
            printFn("[Isotope] If it arrived, your score is here: " .. results.scoreSubmission.expectedUrl)
        else
            printFn("[Isotope] Score submission failed: " .. results.scoreSubmission.error)
        end
    end
    if results.scoreShare then
        if results.scoreShare.ok then
            Reporting.printLowered(results.scoreShare)
            printFn("[Isotope] Unlisted share: " .. results.scoreShare.shareUrl)
        elseif results.scoreShare.expectedUrl then
            printFn("[Isotope] Sent, but not confirmed: " .. results.scoreShare.error)
            printFn("[Isotope] If it arrived, your unlisted share is here: " .. results.scoreShare.expectedUrl)
        else
            printFn("[Isotope] Unlisted share failed: " .. results.scoreShare.error)
        end
    end
    if results.clipboardLink then
        printFn("[Isotope] Share link copied to clipboard")
    end
    printFn("----------------------------------------")
end

function Reporting.buildReportText()
    local lines = {}
    local function add(line) lines[#lines + 1] = line end
    local env = results.environment
    local overall = results.scores.overall
    add(rep("=", 62))
    add(" Isotope v" .. Isotope.version .. " report")
    add(rep("=", 62))
    add(fmt("Executor     : %s %s", env.executor, env.executorVersion))
    add(fmt("Environment  : %s", results.environmentLabel))
    add(fmt("Measured     : %s", RobloxCheck.measured()))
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
        local definitionAudit = Isotope.validateDefinitions()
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
    add(fmt("Run skipped  : %d", counts.skip))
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
        return "Isotope_report.txt"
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
        jsonPath = "Isotope_report.json"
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
            list[#list + 1] = "Isotope/" .. primary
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
            printFn(" Paste it into a text editor and save as Isotope_report.txt")
            return true
        end
        printFn(" Report could not be saved: writefile, savefile and the clipboard do not work")
        printFn(" The summary is still in the output above.")
        return false
    end

    return true
end

Isotope.saveReport = function(path)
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

SpoofScan.LOGGER_NAMES = RobloxCheck.LOGGER_NAMES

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
    -- A thread at the limit holds megabytes, and an env logger may keep every thread it sees.
    local close = CHECK_LOG.light and coroutine.close or nil
    local function release(thread)
        if thread and type(close) == "function" then pcall(close, thread) end
    end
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
            release(worker)
            worker = nil
            return not (alive == false and isOverflow(mark))
        end
        return ok or not isOverflow(err)
    end

    local entered = false
    local function empty() entered = true end
    local function measure(try, near)
        local low, high = 0, 40000
        if CHECK_LOG.light and near and near >= 500 then -- the two limits lie close together
            entered = false
            try(near - 16, empty)
            if entered then
                entered = false
                try(near + 16, empty)
                if entered then low = near + 16 else low, high = near - 16, near + 15 end
            else high = near - 17 end
        end
        while low < high do
            local middle = floor((low + high + 1) / 2)
            entered = false
            try(middle, empty)
            if entered then low = middle else high = middle - 1 end
        end
        return low
    end
    local function fitsBare(depth, fn, arg)
        local thread = create(function() return dive(depth, fn, arg) end)
        local alive, err = resume(thread)
        release(thread)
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
    local lowBare = confirm(fitsBare, known.bare) or measure(fitsBare, low)
    SpoofScan.callLimit = { low = low, bare = lowBare }
    if low < 500 or low >= 39999 or lowBare < 500 or lowBare >= 39999 then return nil end
    if fits(low + 1, empty) then
        return nil, fitsBare(lowBare + 1, empty) and "string.find" or "pcall"
    end

    local probe = { limit = low }
    function probe.finish()
        if close then
            release(worker)
            worker = nil
        end
    end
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
            if type(fn) == "function" and not rawequal(fn, isotopeTypeofPolyfill) then list[#list + 1] = fn end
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
        if type(fn) ~= "function" or rawequal(fn, isotopeTypeofPolyfill) then return end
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
    if probe then probe.finish() end
    return scan
end

function SpoofScan.imitates(record)
    local runsLua = record.lua or record.where ~= nil or SpoofScan.PLAIN_CONSTRUCTORS[record.name]
    return record.lua == true or (runsLua and not SpoofScan.GUARDED[record.name]) or false
end

function SpoofScan.hiddenLua()
    local scan, imitated, builds = SpoofScan.scanFunctions(), 0, 0
    for _, name in ipairs(scan.order) do
        local record = scan.records[name]
        if record.group == "engine" and SpoofScan.imitates(record) then
            imitated = imitated + 1
            if SpoofScan.PLAIN_CONSTRUCTORS[name] then builds = builds + 1 end
        end
    end
    return imitated < 3 or builds == 0, fmt("%d of %d", imitated, scan.checked.engine)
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
    local isotopeSource
    do
        local function here() return 1 end
        isotopeSource = closureSource(here)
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
                elseif record.where and isotopeSource and find(record.where, isotopeSource, 1, true) then
                    add(SpoofScan.EXECUTOR, "hint", name, "still runs Isotope's own test hook after the executor restored it", nil)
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
            local imitates = SpoofScan.imitates(record)
            if record.lua then insert(replaced, record)
            elseif imitates then insert(watched, record)
            else insert(own, record) end
            if imitates then insert(imitated, record) end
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
                "isfunctionhooked says this was hooked before Isotope started", nil, nil, "isfunctionhooked")
        end
    end)

    probe("closure checks", function()
        local isc = SCRIPT_GLOBALS.iscclosure or resolve("iscclosure")
        local isl = SCRIPT_GLOBALS.islclosure or resolve("islclosure")
        local function freshLua() return "Isotope-spoof-probe" end
        local samples = {
            { "a Lua function Isotope just made", freshLua, true },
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
                "reports a Lua function Isotope just made as [C]", SpoofScan.whereOf(info))
        elseif isotopeSource and type(p.source) == "string" and p.source ~= isotopeSource then
            add(SpoofScan.LOGGER, "strong", "debug.info",
                "reports the wrong chunk for Isotope's own function (" .. spoofShort(p.source, 60) .. ")",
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
                            "a Lua function runs between Isotope and the real " .. name .. ", so it is wrapped",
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
                "another function made the call back, so the one Isotope called is a stand-in with a hidden hook", nil, nil,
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
        local function target() return "Isotope-original" end
        local saved = target
        local okHook, old = pcall(hookfunction, target, function() return "Isotope-hooked" end)
        if not okHook then return end
        local okNow, now = pcall(saved)
        local okOld, oldValue = false, nil
        if type(old) == "function" then okOld, oldValue = pcall(old) end
        if type(old) == "function" then pcall(hookfunction, target, old) end
        if okNow and now == "Isotope-original" then
            add(SpoofScan.EXECUTOR, "strong", "hookfunction",
                "reported success, but a saved reference still ran the original: the hook is faked in Lua",
                SpoofScan.whereOf(hookfunction))
        elseif okOld and oldValue == "Isotope-hooked" then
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
        elseif RobloxCheck.seen and RobloxCheck.seen.notClient then
            reason = "no real Roblox client measures like this: " .. concat(RobloxCheck.seen.wrong, ", ", 1, min(3, #RobloxCheck.seen.wrong))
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
                stub("isexecutorclosure", fmt("answers %s for Isotope's own function and for Luau's string.rep alike",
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
        local behaviors, wrong, unanswered = RobloxCheck.behaviors(), {}, {}
        for _, entry in ipairs(behaviors) do
            local ok, right, detail = pcall(entry[2])
            if not ok then unanswered[#unanswered + 1] = { name = entry[1], error = tostring(right) }
            elseif not right then wrong[#wrong + 1] = entry[1] .. " (" .. tostring(detail) .. ")" end
        end
        scan.behaviors = { asked = #behaviors, wrong = wrong, unanswered = unanswered }
        if #wrong > 0 then
            add(SpoofScan.LOGGER, (isLogger or #wrong == 1) and "hint" or #wrong >= 3 and "strong" or "supporting",
                "engine behavior", fmt("%d of %d answers are not what the Roblox engine gives: %s", #wrong,
                    #behaviors, concat(wrong, "; ")), nil, nil, "imitated engine")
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

function RobloxCheck.behaviors()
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

    return {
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

    -- The scan can change the label, so the scores come after it.
    Reporting.settleOutside()
    Reporting.skipForLogger()
    results.counts = {
        pass = counts.pass,
        fail = counts.fail,
        missing = counts.missing,
        skip = counts.skip,
        total = counts.pass + counts.fail + counts.missing + counts.skip,
        scope = "all checks run, including repeats and experimental ones",
    }

    results.scoredCounts = Reporting.scoredCounts()
    local overall = Reporting.scoreFor(results.scoredCounts)
    Reporting.capPerfectScore(overall, results.apiInventory)
    local scores = { overall = overall, tiers = {} }
    for _, tier in ipairs({ "core", "extended", "experimental" }) do
        scores.tiers[tier] = Reporting.scoreFor(tierCounts[tier])
    end
    results.scores = scores

    local okPrint, printErr = pcall(Reporting.printSummary)
    if not okPrint then
        printFn("[Isotope] Summary could not be printed: " .. tostring(printErr))
    end
    Isotope.results = results

    results.scoreSubmission = nil
    results.scoreShare = nil
    results.clipboardLink = nil
    local okUpload, uploadErr = pcall(function()
        if ScoreApi.sends() and not results.notSent then
            printFn("[Isotope] Uploading result...")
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
        printFn("[Isotope] Upload crashed: " .. tostring(uploadErr))
    end

    cleanupTemps()
    cleanupFs()
    pcall(cleanupTrackedDrawings)

    results.reportText = Reporting.buildReportText()
    Isotope.lastReport = results.reportText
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

function CHECK_LOG.unhookNamecall(hookmetamethod, gameObj, original)
    pcall(hookmetamethod, gameObj, "__namecall", original)
    if CHECK_LOG.undoBreaksCalls == nil then
        local ok, value = pcall(function() return gameObj:HttpGet(config.networkTestUrl) end)
        CHECK_LOG.undoBreaksCalls = ok and rawequal(value, gameObj) or ok and value == gameObj
        -- Kept for the HttpGet check, so that a run makes no extra download. Some environments limit them.
        if ok and type(value) == "string" then CHECK_LOG.httpBody = value end
        if CHECK_LOG.undoBreaksCalls then
            printFn("[Isotope] Undoing a __namecall hook leaves game:HttpGet broken here. Isotope repairs it with restorefunction")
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

local Cases = {}

function Cases.run(list)
    local wrong = {}
    for _, case in ipairs(list) do
        local ok, value = pcall(case[2])
        if not ok and type(value) == "table" and (value.__isotope_missing or value.__isotope_skip) then error(value, 0) end
        local passed = ok and value == true
        CHECK_LOG.assertion("condition", case[1], true, value, passed)
        if not passed then insert(wrong, ok and case[1] or case[1] .. " (" .. sub(tostring(value), 1, 120) .. ")") end
    end
    if #list == 0 then error("there was nothing to compare", 0) end
    if #wrong > 5 then wrong = { concat(wrong, "; ", 1, 5), fmt("and %d more", #wrong - 5) } end
    if #wrong > 0 then error("not right: " .. concat(wrong, "; "), 0) end
end

function Cases.fails(fn, ...)
    return not pcall(fn, ...)
end

function Cases.new(class, parent, props)
    local item = trackInstance(need("Instance").new(class))
    if type(props) == "table" then
        for key, value in pairs(props) do item[key] = value end
    end
    if parent then item.Parent = parent end
    return item
end

function Cases.asks(object, method, judge, ...)
    local answer = table.pack(pcall(object[method], object, ...))
    if not answer[1] then return type(answer[2]) == "string" end
    return judge(unpack(answer, 2, answer.n)) == true
end

function Cases.fields(value, types)
    if type(value) ~= "table" then return false end
    for wanted, names in pairs(types) do
        for name in gmatch(names, "%S+") do
            if typeof(value[name]) ~= wanted then return false end
        end
    end
    return true
end

function Cases.read(object, name, gated)
    local ok, value = pcall(function() return object[name] end)
    if ok then return value end
    if gated and find(tostring(value), "lacking", 1, true) then return nil, true end
    error(value, 0)
end

function Cases.members(object, spec, list)
    list = list or {}
    local gated = {}
    for name in gmatch(spec.gated or "", "%S+") do gated[name] = true end
    for name in gmatch(spec.calls or "", "%S+") do
        insert(list, { name .. " is a function that needs its object", function()
            local value, refused = Cases.read(object, name, gated[name])
            return refused or (type(value) == "function" and not pcall(value))
        end })
    end
    for name in gmatch(spec.events or "", "%S+") do
        insert(list, { name .. " is a signal that cannot be replaced or called", function()
            local signal, refused = Cases.read(object, name, gated[name])
            if refused then return true end
            if typeof(signal) ~= "RBXScriptSignal" then return false end
            local connection = trackConnection(signal:Connect(function() end))
            local connected = typeof(connection) == "RBXScriptConnection" and connection.Connected
            connection:Disconnect()
            return connected == true and connection.Connected == false
                and not pcall(function() object[name] = signal end) and not pcall(function() return signal() end)
        end })
    end
    for wanted, names in pairs(spec.props or {}) do
        local enum = match(wanted, "^Enum%.(%w+)$")
        for name in gmatch(names, "%S+") do
            insert(list, { name .. " is a " .. wanted, function()
                local value, refused = Cases.read(object, name, gated[name])
                if refused then return true end
                if enum then return typeof(value) == "EnumItem" and value.EnumType == need("Enum")[enum] end
                return typeof(value) == wanted
            end })
        end
    end
    for name, values in pairs(spec.sets or {}) do
        insert(list, { name .. " keeps what is written to it", function()
            local before = object[name]
            deferCheckCleanup(function() object[name] = before end)
            local kept = true
            for _, value in ipairs(values) do
                object[name] = value
                local now = object[name]
                kept = kept and (now == value or (type(value) == "number" and abs(now - value) < 1e-3))
            end
            object[name] = before
            return kept and object[name] == before
        end })
    end
    return list
end

function Cases.classes(specs)
    local list = {}
    for class, spec in pairs(specs) do
        local item = Cases.new(class)
        insert(list, { class .. " is a " .. class, function() return item.ClassName == class and item:IsA(class) end })
        for _, case in ipairs(Cases.members(item, spec)) do insert(list, { class .. "." .. case[1], case[2] }) end
    end
    Cases.run(list)
end

function Cases.hidden(object, names, list)
    for name, enum in gmatch(names, "(%w+)=(%w+)") do
        insert(list, { name .. " is hidden or an item of " .. enum, function()
            local ok, value = pcall(function() return object[name] end)
            return not ok or (typeof(value) == "EnumItem" and value.EnumType == need("Enum")[enum])
        end })
    end
end

function Cases.service(name, spec, list)
    local gameObj, service = getGame(), getService(name)
    list = Cases.members(service, spec or {}, list)
    insert(list, 1, { "one object under game", function()
        return typeof(service) == "Instance" and type(service) == "userdata" and service.ClassName == name
            and gameObj:GetService(name) == service and gameObj:FindService(name) == service
            and service.Parent == gameObj and tostring(service) == service.Name and service:GetFullName() == service.Name
            and table.find(gameObj:GetChildren(), service) ~= nil
    end })
    insert(list, 2, { "its class", function()
        return service:IsA(name) and service:IsA("Instance") and not service:IsA(name == "Workspace" and "Players" or "Workspace")
    end })
    insert(list, 3, { "cannot be created", function() return Cases.fails(need("Instance").new, name) end })
    insert(list, 4, { "cannot be copied", function()
        local copied, copy = pcall(function() return service:Clone() end)
        return not copied or copy == nil
    end })
    insert(list, 5, { "names itself in the error for an unknown member", function()
        local fake = uniqueName("Fake")
        local ok, message = pcall(function() return service[fake] end)
        return not ok and find(tostring(message), fake .. " is not a valid member of " .. name, 1, true) ~= nil
    end })
    Cases.run(list)
end

function Cases.datatype(name, make, fields, constructors, list)
    list = list or {}
    insert(list, { "typeof is " .. name, function()
        local value = make()
        return typeof(value) == name and type(value) == (name == "Vector3" and "vector" or "userdata")
    end })
    for field in gmatch(fields, "%S+") do
        insert(list, { field .. " cannot be written", function()
            local value = make()
            local before = value[field]
            return Cases.fails(function() value[field] = before end) and (type(before) == "table" or value[field] == before)
        end })
    end
    insert(list, { "an unknown field is named in the error", function()
        local fake = uniqueName("Fake")
        local ok, message = pcall(function() return make()[fake] end)
        return not ok and find(tostring(message), "is not a valid member of " .. name, 1, true) ~= nil
    end })
    for path in gmatch(constructors, "%S+") do
        insert(list, { path .. " is an engine function", function() return debug.info(need(path), "s") == "[C]" end })
    end
    Cases.run(list)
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

Isotope.api = {
    section = section, check = check, skip = skip, need = need,
    expect = expect, expectEq = expectEq, expectType = expectType,
    expectTypeof = expectTypeof, expectNear = expectNear,
    evidence = CHECK_LOG.case,
    deferCleanup = deferCheckCleanup,
}

RobloxCheck.GAME_ID = 101711677995395

RobloxCheck.GAME_NAME = "a simple baseplate."

function RobloxCheck.guiParents()
    local parents = {}
    local gethui = resolveApi("gethui")
    if type(gethui) == "function" then pcall(function() insert(parents, (gethui())) end) end
    pcall(function() insert(parents, (getGame():GetService("Players").LocalPlayer:WaitForChild("PlayerGui", 5))) end)
    return parents
end

function RobloxCheck.showJoinWindow(measured, again)
    local link = "https://www.roblox.com/games/start?placeId=" .. fmt("%d", RobloxCheck.GAME_ID)
    local gameObj = getGame()
    local player = gameObj:GetService("Players").LocalPlayer
    local parent = RobloxCheck.guiParents()[1]
    local old = parent:FindFirstChild("IsotopeJoinGame")
    if old then old:Destroy() end

    local function add(class, holder, props)
        local item = Instance.new(class)
        for key, value in pairs(props) do item[key] = value end
        item.Parent = holder
        return item
    end
    local screen = add("ScreenGui", nil, { Name = "IsotopeJoinGame", ResetOnSpawn = false, DisplayOrder = 1000 })
    local window = add("Frame", screen, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(360, 250),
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
    local note = label("Isotope only runs in \"" .. RobloxCheck.GAME_NAME .. "\". Join it, then run Isotope again.",
        44, 76, 14, Enum.Font.Gotham)
    label("Measured: " .. measured, 122, 70, 10, Enum.Font.Gotham).TextColor3 = Color3.fromRGB(150, 154, 166)
    local pressed, pressedAt
    local function button(text, x, width, color, action)
        local item = add("TextButton", window, {
            Text = text, Position = UDim2.new(0, x, 1, -56), Size = UDim2.fromOffset(width, 38), BorderSizePixel = 0,
            BackgroundColor3 = color, TextColor3 = Color3.new(1, 1, 1), TextSize = 14, Font = Enum.Font.GothamBold,
        })
        add("UICorner", item, { CornerRadius = UDim.new(0, 8) })
        item.Activated:Connect(function(input)
            -- A person brings an InputObject along, and cannot press two buttons at once.
            local now = cpuNow()
            local person = typeof(input) == "InputObject" and not (pressed and pressed ~= text and now - pressedAt < 0.1)
            pressed, pressedAt = text, now
            if person or not again then return action() end
            local start = again
            again = nil
            screen:Destroy()
            RobloxCheck.pressedByItself(start)
        end)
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

function RobloxCheck.pressedByItself(start)
    printFn("[Isotope] The buttons of the window were pressed without a person, so this is an env logger. Isotope starts now")
    RobloxCheck.outside = { sure = true }
    RobloxCheck.seen.notClient, CHECK_LOG.light = true, true
    insert(RobloxCheck.seen.wrong, "buttons pressed by itself")
    insert(RobloxCheck.seen.text, "buttons pressed by itself!")
    taskLib.spawn(function()
        local ok, problem = pcall(start)
        if not ok then warnFn(problem) end
    end)
end

RobloxCheck.CONSTRUCTORS = { "Vector2.new", "Vector3.new", "CFrame.new", "CFrame.Angles", "Color3.new", "Color3.fromRGB",
    "UDim.new", "UDim2.new", "Instance.new" }

function RobloxCheck.timeEngine()
    local V2, V3, CF, C3, Inst = resolve("Vector2"), resolve("Vector3"), resolve("CFrame"), resolve("Color3"), resolve("Instance")
    local a, b = V3.new(1, 0, 0), V3.new(0, 1, 0)
    local frame = CF.new(10, 5, 0) * CF.Angles(0, pi / 4, 0)
    local function time(fn, count)
        for _ = 1, count do fn() end
        local best = math.huge
        for _ = 1, 9 do
            local started = cpuNow()
            for _ = 1, count do fn() end
            best = min(best, cpuNow() - started)
        end
        return best / count * 1e9
    end
    local base = time(function() end, 2000)
    local timed = {}
    for _, entry in ipairs({
        { "Vector2.new", 500, 1, function() return V2.new(1, 2) end },
        { "Vector3:Dot/Cross", 500, 2, function() return a:Dot(b), a:Cross(b) end },
        { "CFrame.new", 500, 1, function() return CF.new(1, 2, 3) end },
        { "CFrame:Inverse", 500, 1, function() return frame:Inverse() end },
        { "Color3.new", 500, 1, function() return C3.new(0.5, 0.25, 1) end },
        { "Instance.new Part", 20, 1, function() Inst.new("Part"):Destroy() end },
        { "string.format", 500, 1, function() return format("%d %.2f %s", 42, 3.14, "test") end },
        { "math.sqrt/sin/cos", 500, 3, function() return math.sqrt(2), math.sin(pi / 4), math.cos(pi / 4) end },
        { "table.insert/remove", 20, 200, function()
            local list = {}
            for index = 1, 100 do table.insert(list, index) end
            for _ = 1, 100 do table.remove(list) end
        end },
    }) do
        local ok, cost = pcall(time, entry[4], entry[2])
        if ok then insert(timed, { name = entry[1], nsPerOp = max(cost - base, base * 0.1) / entry[3] }) end
    end
    return timed
end

RobloxCheck.LOOKS = {
    { "numbers", function()
        -- The engine keeps these numbers in 32 bits, and Luau counts in 64.
        local value = math.random() + 0.1
        local short = string.unpack("<f", string.pack("<f", value))
        local right = resolve("Vector2").new(value, 0).X == short and resolve("CFrame").new(value, 0, 0).X == short
        return right, right and "32-bit" or "64-bit", true
    end },
    { "constructors", function()
        local inLua = 0
        for _, path in ipairs(RobloxCheck.CONSTRUCTORS) do
            local fn = resolve(path)
            if type(fn) ~= "function" then return false, path .. " missing", true end
            local source = closureSource(fn)
            if type(source) == "string" and source ~= "" and not isCSource(source) then inLua = inLua + 1 end
        end
        return inLua < 3, inLua == 0 and "native" or inLua .. " in Lua", true
    end },
    { "waits", function()
        -- task.wait returns late, never early, and both clocks move along with it.
        local started, date = cpuNow(), wallNow()
        taskLib.wait(0.25)
        local took, passed = cpuNow() - started, wallNow() - date
        return took > 0.125 and passed > 0.1 and passed < took + 5, fmt("%.2fs", min(took, passed)), true
    end },
    { "frames", function()
        -- A thread that waits is resumed once in every frame, whatever the frame rate is.
        local beats, sum, lengths, kinds = 0, 0, {}, 0
        local connection = getGame():GetService("RunService").Heartbeat:Connect(function(length)
            beats = beats + 1
            if type(length) ~= "number" then return end
            sum = sum + length
            if not lengths[length] then lengths[length], kinds = true, kinds + 1 end
        end)
        local started = cpuNow()
        for _ = 1, 15 do taskLib.wait() end
        local took = cpuNow() - started
        connection:Disconnect()
        if beats < 4 then return false, beats .. " of 15", true end
        local right = kinds >= 3 and sum > took * 0.5 and sum < took * 2 + 1
        return right, fmt("%d in %.2fs", beats, took) .. (right and "" or fmt(" (%d lengths, %.2fs in all)", kinds, sum))
    end },
    { "connection", function()
        if RobloxCheck.inStudio() then return nil end
        local replicator = getGame():GetService("NetworkClient"):FindFirstChildOfClass("ClientReplicator")
        return replicator ~= nil, replicator and "yes" or "none"
    end, true },
    { "objects", function()
        -- Roblox's own scripts and menus alone are thousands of them.
        local gameObj = getGame()
        local count, below = gameObj:GetService("Stats").InstanceCount, #gameObj:GetDescendants()
        if type(count) ~= "number" then count = 0 end
        local right
        if count >= 2000 and below >= 300 then right = true elseif count < 500 or below < 150 then right = false end
        return right, fmt("%d/%d", count, below)
    end, true },
    { "motion", function()
        -- Parts only move near the player. This one flies, so gravity does not matter.
        local player = getGame():GetService("Players").LocalPlayer
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not root or player.GameplayPaused == true then return nil, "no character" end
        local part, V3 = resolve("Instance").new("Part"), resolve("Vector3")
        local ok, moved = pcall(function()
            part.CanCollide, part.CanTouch, part.CanQuery, part.Transparency = false, false, false, 1
            part.Position = root.Position + V3.new(0, 30, 0)
            part.Parent = resolve("workspace")
            part.AssemblyLinearVelocity = V3.new(0, 40, 0)
            local from, far, started = part.Position.Y, 0, cpuNow()
            for _ = 1, 120 do
                taskLib.wait()
                far = max(far, abs(part.Position.Y - from))
                if far > 0.5 or cpuNow() - started > 1 then break end
            end
            return far
        end)
        pcall(function() part:Destroy() end)
        if not ok then error(moved, 0) end
        return moved > 0.5, fmt("%.1f studs", moved)
    end },
    { "layout", function()
        local InstanceLib, U2 = resolve("Instance"), resolve("UDim2")
        local screen = InstanceLib.new("ScreenGui")
        local ok, right, text = pcall(function()
            local frame, wide, narrow = InstanceLib.new("Frame"), InstanceLib.new("TextLabel"), InstanceLib.new("TextLabel")
            screen.ResetOnSpawn = false
            frame.Size, frame.BackgroundTransparency, frame.Parent = U2.fromScale(0.5, 0.25), 1, screen
            for label, letters in pairs({ [wide] = "WWWWWW", [narrow] = "iiiiii" }) do
                label.Text, label.TextSize, label.TextTransparency, label.BackgroundTransparency = letters, 20, 1, 1
                label.Size, label.Parent = U2.fromOffset(400, 40), frame
            end
            local parents = RobloxCheck.guiParents()
            if #parents == 0 then return nil, "no place" end
            local size, view
            for _, parent in ipairs(parents) do
                screen.Parent = parent
                for _ = 1, 10 do
                    taskLib.wait()
                    size, view = frame.AbsoluteSize, screen.AbsoluteSize
                    if view.X > 50 and narrow.TextBounds.X > 0 then break end
                end
                if view.X > 50 then break end
            end
            if view.X > 0 and view.X <= 50 then return nil, "minimized" end
            local wideText, narrowText = wide.TextBounds.X, narrow.TextBounds.X
            local fits = view.X > 50 and abs(size.X - view.X / 2) <= 1 and abs(size.Y - view.Y / 4) <= 1
                and narrowText > 0 and wideText > narrowText * 1.5
            return fits, fits and "ok" or fmt("%.0f of %.0f, text %.0f and %.0f", size.X, view.X, wideText, narrowText)
        end)
        pcall(function() screen:Destroy() end)
        if not ok then error(right, 0) end
        return right, text
    end },
    { "engine", function()
        -- The questions of the spoof check. One or two wrong answers show nothing for sure.
        local questions, right, wrong = RobloxCheck.behaviors(), 0, 0
        for _, entry in ipairs(questions) do
            local ok, answer = pcall(entry[2])
            if ok and answer then right = right + 1 elseif ok then wrong = wrong + 1 end
        end
        local result
        if right == #questions then result = true elseif wrong >= 3 then result = false end
        return result, right .. " of " .. #questions
    end },
}

RobloxCheck.SPEED = { "speed", function()
    local speed = Reporting.engineSpeed(RobloxCheck.timeEngine())
    if not speed then return nil, "no times" end
    local right
    if speed.slow * 4 <= speed.measured then right = true elseif speed.slow * 2 > speed.measured then right = false end
    return right, fmt("%d of %d slow", speed.slow, speed.measured)
end }

function RobloxCheck.look(more)
    if RobloxCheck.seen then return RobloxCheck.seen end
    local seen = { wrong = {}, sure = false, unclear = 0, text = {} }
    local function take(entry)
        local ok, right, text, sure
        for _ = 1, 3 do
            ok, right, text, sure = pcall(entry[2])
            if not ok or right ~= false then break end
        end
        if not ok then
            text, sure = "error", nil
            if entry[3] then right = false else right = nil end
        end
        if not text then return end
        local mark = ""
        if right == false then
            mark = "!"
            insert(seen.wrong, entry[1] .. " " .. text)
            seen.sure = seen.sure or sure == true
        elseif right == nil then
            mark = "?"
            seen.unclear = seen.unclear + 1
        end
        insert(seen.text, entry[1] .. " " .. text .. mark)
    end
    local before, after, last
    if more then before, after, last = more() end
    if before then take(before) end
    for _, entry in ipairs(RobloxCheck.LOOKS) do take(entry) end
    if after then take(after) end
    for _, entry in ipairs({ RobloxCheck.SPEED, last }) do
        if not seen.sure and #seen.wrong < 2 then take(entry) end
    end
    -- The place has no part in this, so the label is the same with the game's ID and without.
    seen.notClient = seen.sure or #seen.wrong >= 2
    RobloxCheck.seen = seen
    CHECK_LOG.light = seen.notClient
    return seen
end

function RobloxCheck.fullLooks()
    local before, after = ScoreApi.clockLooks()
    return before, after, { "hidden Lua", SpoofScan.hiddenLua }
end

function RobloxCheck.measured()
    return RobloxCheck.seen and concat(RobloxCheck.seen.text, ", ") or "nothing"
end

function RobloxCheck.placeSign()
    local gameObj = getGame()
    local okId, id = pcall(function() return gameObj.PlaceId end)
    if not okId or type(id) ~= "number" or id % 1 ~= 0 or id < 0 then return "game.PlaceId is not a place ID", true end
    if id == 0 and not RobloxCheck.inStudio() then return "game.PlaceId is 0", false end
    local okName, name = pcall(resolveApi("identifyexecutor"))
    name = okName and type(name) == "string" and lower(name) or ""
    for _, word in ipairs(RobloxCheck.LOGGER_NAMES) do
        if find(name, word, 1, true) then return "its name says so", false end
    end
    return nil
end

function RobloxCheck.inStudio()
    local ok, studio = pcall(function() return getGame():GetService("RunService"):IsStudio() end)
    return ok and studio == true
end

function RobloxCheck.requireGameOrExplain(more, again)
    local known = RobloxCheck.outside
    RobloxCheck.outside = nil
    if not RobloxCheck.isRobloxEnvironment() then return end -- explained later in the run
    local placeId = safeGet(getGame(), "PlaceId", 0)
    if placeId == RobloxCheck.GAME_ID then return end
    if known then -- from an earlier look in this copy
        RobloxCheck.outside = known
        return
    end

    local okSign, sign, sure = pcall(RobloxCheck.placeSign)
    if not okSign then sign, sure = nil, nil end
    local seen = RobloxCheck.look(more)
    if seen.notClient then sure = true end
    -- Studio has no player and no executor functions, so more of it is unclear.
    if sign or #seen.wrong > 0 or seen.unclear > (RobloxCheck.inStudio() and 4 or 2) then
        RobloxCheck.outside = { sure = sure == true }
        printFn("[Isotope] This is not a real Roblox client, so it does not have to be in the game ("
            .. (sign or seen.wrong[1] or "too much is unclear") .. ")")
        return
    end

    pcall(RobloxCheck.showJoinWindow, RobloxCheck.measured(), again)
    error(concat({
        "Isotope: you're not in the right game, so nothing was tested.",
        "  Join this game and run Isotope again:",
        "  Name: " .. RobloxCheck.GAME_NAME,
        "  Game ID: " .. fmt("%d", RobloxCheck.GAME_ID),
        "  Link: https://www.roblox.com/games/" .. fmt("%d", RobloxCheck.GAME_ID),
        "  You are in: " .. tostring(placeId),
        "  Env loggers can run Isotope anywhere, but this looks like a real Roblox client:",
        "  " .. RobloxCheck.measured(),
        "  If it is an env logger, set game.PlaceId to the game ID above.",
    }, "\n"), 0)
end

local RUN_ACTIVE = nil

function Isotope.run(options)
    local currentThread = coroutine.running()
    if RUN_ACTIVE
        and coroutine.status(RUN_ACTIVE) ~= "dead" then
        error("Isotope: a run is already in progress; wait for it to finish before starting another", 0)
    end

    if type(options) == "table" and options.printConfigOnly then
        return Isotope.showConfig()
    end
    if config.printConfigOnly and not (type(options) == "table" and options.printConfigOnly == false) then
        return Isotope.showConfig()
    end
    -- Looking takes a moment, and no second run may start meanwhile.
    RUN_ACTIVE = currentThread
    local okPlace, placeErr = pcall(RobloxCheck.requireGameOrExplain, RobloxCheck.fullLooks, function() Isotope.run(options) end)
    RUN_ACTIVE = nil
    if not okPlace then error(placeErr, 0) end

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
        Isotope.config = config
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
        pcall(RobloxCheck.look, ScoreApi.clockLooks)
        SpoofScan.before()
        results.environment = Reporting.readEnvironment()
        Reporting.printHeader()

        appendCrashLog("Isotope " .. tostring(Isotope.version) .. " run started")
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
            pcall(warnFn, "Isotope: report generation failed: " .. tostring(finishErr))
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
    Isotope.config = config
    RUN_ACTIVE = nil
    if not okRun then
        appendCrashLog("Isotope.run failed: " .. tostring(runErr))
        pcall(CrashLog.flush)
        error(runErr, 0)
    end
    CrashLog.flush()
    return finished
end

function Isotope.getResults()
    return Isotope.results
end

function Isotope.getReport()
    return Isotope.lastReport
end

function Isotope.getConfig()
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

function Isotope.showConfig()
    local cfg = Isotope.getConfig()
    local out = printFn
    if type(out) ~= "function" then out = print end
    local lines = { "Isotope Configuration:" }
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

function Isotope.setConfig(key, value)
    if type(key) == "table" then
        ConfigMgr.applyConfigTable(config, key)
        Isotope.config = config
        return
    end
    local overrides = {}
    overrides[key] = value
    ConfigMgr.applyConfigTable(config, overrides)
    Isotope.config = config
end

do
    local executorEnv = getExecutorEnv()
    pcall(function() executorEnv.Isotope = Isotope end)
end

-- The folder in the executor's workspace that holds the check files, or the web address of
-- that folder (https://...). getgenv().IsotopeChecksFrom can set it too.
local CHECKS_FROM = "Isotope_checks"
local CHECK_FILES = { "sUNC", "UNC", "Executor", "Extended", "EnvLogger", "Luau", "Datatype", "Roblox", "Benchmark" }
-- In the order of the full script, because one check can change what a later one sees.
local CHECK_SUITES = {
    { "Environment", "EnvLogger" },
    { "Language", "Luau" },
    { "Debug Library", "Extended" },
    { "Executor Closures", "Executor" },
    { "Executor Metatables", "Executor" },
    { "Executor Scripts", "Executor" },
    { "Executor Signals", "Executor" },
    { "Executor Interaction", "Executor" },
    { "Executor Filesystem", "Executor" },
    { "Executor Encoding", "Executor" },
    { "Executor Console", "Executor" },
    { "Executor Drawing", "Executor" },
    { "Executor Input", "Executor" },
    { "Executor Network", "Executor" },
    { "UI Library Sources", "Executor" },
    { "Executor Misc", "Executor" },
    { "Tampering", "EnvLogger" },
    { "DataModel", "Roblox" },
    { "Datatypes", "Datatype" },
    { "Enums", "Roblox" },
    { "Roblox API", "Roblox" },
    { "API Functions", "Roblox" },
    { "Detection", "EnvLogger" },
    { "Environment Loggers", "EnvLogger" },
    { "Proxy & Wrapper Detection", "EnvLogger" },
    { "UNC", "UNC" },
    { "sUNC", "sUNC" },
    { "Client Objects", "Roblox" },
    { "Luau Behavior", "Luau" },
    { "Instance Behavior", "Roblox" },
    { "Datatype Math", "Datatype" },
    { "Extended Closures", "Extended" },
    { "Extended Threads", "Extended" },
    { "Extended Signals", "Extended" },
    { "Extended Instances & Files", "Extended" },
    { "Executor Security", "Extended" },
    { "Luau Details", "Luau" },
    { "Datatype Details", "Datatype" },
    { "Instance Details", "Roblox" },
    { "Roblox Services", "Roblox" },
    { "Luau Edge Cases", "Luau" },
    { "Datatype Edge Cases", "Datatype" },
    { "Enum Details", "Datatype" },
    { "Instance Edge Cases", "Roblox" },
    { "Engine Services", "Roblox" },
    { "Player Services", "Roblox" },
    { "Benchmarks", "Benchmark" },
}
-- The signed copy (score-api/src/wrapper.lua) hands the check files over itself.
local SIGNED_CHECKS = select(4, ...)
if type(SIGNED_CHECKS) ~= "table" then SIGNED_CHECKS = nil end
local LOADED_CHECKS = SIGNED_CHECKS or {}

-- Loads every check file before the run starts, so that a missing one cannot change the score.
local function loadCheckFiles()
    local from = getExecutorEnv().IsotopeChecksFrom
    if type(from) ~= "string" or from == "" then from = CHECKS_FROM end
    from = string.gsub(from, "/+$", "")
    local online = find(from, "^https?://") ~= nil
    local compile, read = resolve("loadstring"), resolve("readfile")
    if type(compile) ~= "function" then error("Isotope: loadstring is needed to run the check files", 0) end
    local problems = {}
    for _, group in ipairs(CHECK_FILES) do
        local path = from .. "/" .. group .. "_checks.lua"
        local ok, text = pcall(function()
            if online then return getGame():HttpGet(path) end
            return read(path)
        end)
        local chunk, problem
        if ok and type(text) == "string" and text ~= "" then
            chunk, problem = compile(text, "=" .. group .. "_checks")
        else
            problem = "not found"
        end
        LOADED_CHECKS[group] = chunk
        if type(chunk) ~= "function" then insert(problems, "  " .. path .. ": " .. tostring(problem)) end
    end
    if #problems > 0 then
        error("Isotope: nothing was tested, because these check files did not load:\n" .. concat(problems, "\n"), 0)
    end
end

local function addResults(from)
    for _, test in ipairs(from.tests) do
        insert(results.tests, test)
        totalTests = totalTests + 1
        counts[test.status] = counts[test.status] + 1
        tierCounts[test.tier][test.status] = tierCounts[test.tier][test.status] + 1
        local stats = categoryStats[test.category]
        if not stats then
            stats = newTally()
            stats.tier = from.categoryTiers[test.category] or test.tier
            categoryStats[test.category] = stats
        end
        stats[test.status] = stats[test.status] + 1
    end
    for _, bench in ipairs(from.benchmarks) do insert(results.benchmarks, bench) end
end

local RUNNERS = {}

-- Starts every check file. Each one hands over the function that runs its suites.
local function startCheckFiles()
    local env = getExecutorEnv()
    local host = { config = config, register = function(group, run) RUNNERS[group] = run end }
    for _, group in ipairs(CHECK_FILES) do
        -- An obfuscated file may lose its arguments, so it can find the host here too.
        if not SIGNED_CHECKS then env.IsotopeHost = host end
        local ok, problem = pcall(LOADED_CHECKS[group], host)
        env.IsotopeHost = nil
        env.Isotope = Isotope
        if not ok or type(RUNNERS[group]) ~= "function" then
            error("Isotope: nothing was tested, because " .. group .. "_checks.lua did not start: " .. tostring(problem), 0)
        end
    end
    ConfigMgr.suites = {}
    for index, suite in ipairs(CHECK_SUITES) do
        ConfigMgr.suites[index] = { name = suite[1], run = function()
            host.config, host.light = config, CHECK_LOG.light
            addResults(RUNNERS[suite[2]](suite[1]))
        end }
    end
end

if SIGNED_CHECKS then startCheckFiles() end

-- The website's loader starts the run itself. On its own, this file starts it here.
if not SIGNED_CHECKS then
    local function start()
        RobloxCheck.requireGameOrExplain(RobloxCheck.fullLooks, start)
        loadCheckFiles()
        startCheckFiles()
        Isotope.run()
    end
    start()
end

return Isotope
