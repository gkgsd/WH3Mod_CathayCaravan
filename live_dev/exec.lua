-- Caravan Operations production-source hot loader.
-- Run with F9 or prop joe Console Commands command: e

local source_path = [[C:\Users\jinbi\Documents\Vibe\caravan_operations_mvp\src\script\campaign\mod\jbg_caravan_operations.lua]]
local log_path = "exec/jbg_caravan_ops_runtime.log"

local function append(message)
	local file = io.open(log_path, "a")
	if file then
		file:write(os.date("%Y-%m-%d %H:%M:%S") .. " " .. tostring(message) .. "\n")
		file:close()
	end
end

local chunk, load_error = loadfile(source_path)
if not chunk then
	append("LOAD ERROR: " .. tostring(load_error))
	if _G.dout_err then _G.dout_err("JBG LOAD ERROR: " .. tostring(load_error)) end
	return
end

local environment = core:get_env()
setfenv(chunk, environment)
local ok, runtime_error = xpcall(function()
	chunk()
	local entry = environment.jbg_caravan_operations
	if type(entry) ~= "function" then
		error("jbg_caravan_operations entry function was not defined")
	end
	entry()
end, debug.traceback)
if ok then
	append("LOAD OK: production source executed")
	if _G.ddraw then _G.ddraw("JBG Caravan Operations v9 loaded. Gold wagon launcher factory fixed.") end
else
	append("RUNTIME ERROR: " .. tostring(runtime_error))
	if _G.dout_err then _G.dout_err("JBG RUNTIME ERROR: " .. tostring(runtime_error)) end
end
