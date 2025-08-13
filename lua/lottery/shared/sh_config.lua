LOTTERY = LOTTERY or {}

-- Enhanced Configuration
LOTTERY.Config = {
    -- Database settings
    USE_MYSQL = false, -- Set to true to use MySQL instead of SQLite
    MYSQL_CONFIG = {
        hostname = "localhost",
        username = "root",
        password = "",
        database = "darkrp_lottery",
        port = 3306
    },
    
    -- VIP Settings
    VIP_GROUPS = {
        ["vip"] = {
            cost_reduction = 0.5, -- 50% off entry cost
            bonus_entries = 1, -- Extra entry per lottery
            exclusive_access = false
        },
        ["premium"] = {
            cost_reduction = 0.3, -- 30% off entry cost
            bonus_entries = 2, -- 2 extra entries
            exclusive_access = false
        },
        ["admin"] = {
            cost_reduction = 1.0, -- Free entry
            bonus_entries = 0,
            exclusive_access = true -- Access to admin lotteries
        }
    },
    
    -- Sound settings
    SOUNDS = {
        NOTIFICATION = "lottery/notification.wav",
        DRAWING = "lottery/drawing.wav",
        WINNER = "lottery/winner.wav",
        COUNTDOWN = "lottery/countdown.wav"
    },
    
    -- UI Settings
    UI = {
        ENABLE_3D_BALLS = true,
        ANIMATION_SPEED = 1.0,
        PARTICLE_QUALITY = 1.0, -- 0.5 for low, 1.0 for normal, 2.0 for high
        SHOW_STATISTICS = true
    },
    
    -- Colors (expanded)
    COLORS = {
        PRIMARY = Color(52, 152, 219),
        SUCCESS = Color(46, 204, 113),
        WARNING = Color(241, 196, 15),
        DANGER = Color(231, 76, 60),
        DARK = Color(44, 62, 80),
        LIGHT = Color(236, 240, 241),
        GOLD = Color(255, 215, 0),
        SILVER = Color(192, 192, 192),
        BRONZE = Color(205, 127, 50),
        VIP = Color(138, 43, 226)
    }
}

-- Network strings (expanded)
if SERVER then
    local networkStrings = {
        "Lottery_UpdateStatus", "Lottery_ShowNotification", "Lottery_StartDrawing",
        "Lottery_Winner", "Lottery_JoinLottery", "Lottery_SpawnConfetti",
        "Lottery_RequestHistory", "Lottery_SendHistory", "Lottery_RequestLeaderboard",
        "Lottery_SendLeaderboard", "Lottery_RequestCalendar", "Lottery_SendCalendar",
        "Lottery_PlaySound", "Lottery_UpdateBalls", "Lottery_AdminPanel"
    }
    
    for _, str in pairs(networkStrings) do
        util.AddNetworkString(str)
    end
end

if CLIENT and Lottery then
    Lottery.Config = LOTTERY.Config
end