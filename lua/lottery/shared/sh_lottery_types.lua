LOTTERY = LOTTERY or {}

LOTTERY.Types = {
    ["quick"] = {
        name = "Quick Draw",
        duration = 300,
        interval = 900,
        entry_cost = 500,
        base_prize = 2500,
        min_players = 2,
        max_entries_per_player = 3,
        color = Color(52, 152, 219),
        icon = "icon16/clock.png"
    },
    
    ["daily"] = {
        name = "Daily Lottery",
        duration = 3600,
        interval = 86400,
        entry_cost = 2000,
        base_prize = 15000,
        min_players = 5,
        max_entries_per_player = 5,
        color = Color(46, 204, 113),
        icon = "icon16/calendar_view_day.png"
    },
    
    ["weekly"] = {
        name = "Weekly Jackpot",
        duration = 7200,
        interval = 604800,
        entry_cost = 5000,
        base_prize = 50000,
        min_players = 10,
        max_entries_per_player = 10,
        color = Color(155, 89, 182),
        icon = "icon16/money.png"
    },
    
    ["mega"] = {
        name = "Mega Millions",
        duration = 10800,
        interval = 1209600,
        entry_cost = 10000,
        base_prize = 200000,
        min_players = 20,
        max_entries_per_player = 20,
        color = Color(255, 215, 0),
        icon = "icon16/star.png"
    },
    
    ["vip_exclusive"] = {
        name = "VIP Exclusive",
        duration = 1800,
        interval = 7200,
        entry_cost = 1000,
        base_prize = 10000,
        min_players = 3,
        max_entries_per_player = 5,
        color = Color(138, 43, 226),
        icon = "icon16/user.png"
    }
}

-- Debug print to confirm loading
if SERVER then
    print("[Lottery] Lottery types loaded: " .. table.Count(LOTTERY.Types))
end

-- Add this for client compatibility
if CLIENT then
    -- Make sure Lottery.Types exists for the UI
    Lottery = Lottery or {}
    Lottery.Types = LOTTERY.Types
end
