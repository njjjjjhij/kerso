--[[ Kerso Guard | Basketball Duels
loadstring(game:HttpGet("https://raw.githubusercontent.com/njjjjjhij/kerso/main/guard.lua"))()
tap GUARD AUTO to arm, tap again to stop, drag to move it. ]]

local base = "https://raw.githubusercontent.com/njjjjjhij/kerso/main/"
local ok, err = pcall(function()
	loadstring(game:HttpGet(base .. "guard_a.lua", true) .. game:HttpGet(base .. "guard_b.lua", true))()
end)
if not ok then
	warn("[Kerso Guard] " .. tostring(err))
end
