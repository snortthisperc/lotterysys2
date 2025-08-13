-- lottery_init.lua
Lottery = Lottery or {}
LOTTERY = LOTTERY or {}
LOTTERY.Client = LOTTERY.Client or {}

-- Client-side files
if CLIENT then
    -- Include shared files first
    include("lottery/shared/sh_config.lua")
    include("lottery/shared/sh_lottery_types.lua")
    
    -- Then include client files
    include("lottery/client/cl_ui.lua")  -- Include UI first
    include("lottery/client/cl_lottery.lua")
    include("lottery/client/cl_leaderboard.lua")
    include("lottery/client/cl_effects.lua")
    include("lottery/client/cl_calendar.lua")
    include("lottery/client/cl_3d_animation.lua")
end

-- Server-side files
if SERVER then
    -- Include shared files
    AddCSLuaFile("lottery/shared/sh_config.lua")
    AddCSLuaFile("lottery/shared/sh_lottery_types.lua")
    
    -- Add client files to download
    AddCSLuaFile("lottery/client/cl_ui.lua")
    AddCSLuaFile("lottery/client/cl_lottery.lua")
    AddCSLuaFile("lottery/client/cl_leaderboard.lua")
    AddCSLuaFile("lottery/client/cl_effects.lua")
    AddCSLuaFile("lottery/client/cl_calendar.lua")
    AddCSLuaFile("lottery/client/cl_3d_animation.lua")
    
    -- Include server files
    include("lottery/shared/sh_config.lua")
    include("lottery/shared/sh_lottery_types.lua")
    include("lottery/server/sv_database.lua")
    include("lottery/server/sv_effects.lua")
    include("lottery/server/sv_lottery.lua")
    include("lottery/server/sv_admin.lua")
end
