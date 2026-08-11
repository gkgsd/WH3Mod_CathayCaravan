-- Caravan Operations launcher probe. Run with F10 while the Ivory Road panel is open.

local log_path = "exec/jbg_caravan_launcher_probe.log"
local file = io.open(log_path, "w")

local function write_line(text)
	if file then file:write(tostring(text) .. "\n") end
end

local function valid_uic(component)
	return component and is_uicomponent(component)
end

local function describe(label, component)
	if not valid_uic(component) then
		write_line(label .. " = <missing>")
		return
	end
	local x, y = component:Position()
	local w, h = component:Dimensions()
	write_line(string.format("%s id=%s pos=%d,%d size=%d,%d visible=%s state=%s children=%d images=%d", label, component:Id(), x, y, w, h, tostring(component:Visible()), tostring(component:CurrentState()), component:ChildCount(), component:NumImages()))
	for index = 0, component:NumImages() - 1 do
		local ok, image_path = pcall(function() return component:GetImagePath(index) end)
		write_line(string.format("  image[%d]=%s", index, ok and tostring(image_path) or "<error>"))
	end
end

local function describe_tree(label, component, depth)
	describe(label, component)
	if not valid_uic(component) or depth >= 4 then return end
	for index = 0, component:ChildCount() - 1 do
		describe_tree(label .. "/" .. index, UIComponent(component:Find(index)), depth + 1)
	end
end

local root = core:get_ui_root()
local caravan_root = find_uicomponent(root, "cathay_caravans")
if not valid_uic(caravan_root) then caravan_root = find_uicomponent(root, "cp1_cth_bhashiva_caravans") end

write_line("JBG CARAVAN LAUNCHER PROBE v9")
if valid_uic(caravan_root) then
	describe("caravan_root", caravan_root)
	local caravans_panel = find_uicomponent(caravan_root, "caravans_panel")
	describe("caravans_panel", caravans_panel)
	if valid_uic(caravans_panel) then
		for index = 0, caravans_panel:ChildCount() - 1 do
			describe("caravans_panel child " .. index, UIComponent(caravans_panel:Find(index)))
		end
		describe_tree("active_parent", find_uicomponent(caravans_panel, "active_parent"), 0)
	end
	describe("malformed root", find_uicomponent(caravan_root, "jbg_caravan_operations_icon"))
	describe("factory", find_uicomponent(caravan_root, "jbg_caravan_operations_factory_v9"))
	describe("copied launcher", find_uicomponent(caravan_root, "jbg_caravan_operations_icon_button"))
else
	write_line("ERROR: caravan root not found")
end

if file then file:close() end
if _G.ddraw then _G.ddraw("JBG launcher probe written to " .. log_path) end
