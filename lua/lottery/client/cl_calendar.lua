LOTTERY.Calendar = LOTTERY.Calendar or {}

local PANEL = {}

function PANEL:Init()
    self:SetSize(800, 600)
    self:SetTitle("🗓️ Lottery Calendar")
    self:Center()
    self:MakePopup()
    self:SetDeleteOnClose(true)
    
    self.scheduled_lotteries = {}
    self.active_lotteries = {}
    
    self:CreateCalendarView()
    self:RequestCalendarData()
end

function PANEL:CreateCalendarView()
    -- Header
    local header = vgui.Create("DPanel", self)
    header:SetPos(10, 30)
    header:SetSize(780, 50)
    header.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, LOTTERY.Config.COLORS.PRIMARY)
        draw.SimpleTextOutlined("Lottery Schedule", "DermaLarge", w/2, h/2,
            Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,
            2, Color(0, 0, 0))
    end
    
    -- Scroll panel for calendar entries
    self.scroll = vgui.Create("DScrollPanel", self)
    self.scroll:SetPos(10, 90)
    self.scroll:SetSize(780, 480)
    
    -- Refresh button
    local refresh_btn = vgui.Create("DButton", self)
    refresh_btn:SetPos(680, 575)
    refresh_btn:SetSize(100, 25)
    refresh_btn:SetText("🔄 Refresh")
    refresh_btn:SetFont("DermaDefaultBold")
    refresh_btn.Paint = function(s, w, h)
        local color = s:IsHovered() and LOTTERY.Config.COLORS.SUCCESS or LOTTERY.Config.COLORS.PRIMARY
        draw.RoundedBox(6, 0, 0, w, h, color)
    end
    refresh_btn.DoClick = function()
        self:RequestCalendarData()
    end
end

function PANEL:UpdateCalendar()
    -- Clear existing entries
    self.scroll:Clear()
    
    local y_pos = 10
    
    -- Active lotteries section
    if table.Count(self.active_lotteries) > 0 then
        local active_header = self:CreateSectionHeader("🔴 Active Lotteries")
        active_header:SetParent(self.scroll)
        active_header:SetPos(10, y_pos)
        y_pos = y_pos + 40
        
        for lottery_type, lottery_data in pairs(self.active_lotteries) do
            local entry = self:CreateActiveEntry(lottery_type, lottery_data)
            entry:SetParent(self.scroll)
            entry:SetPos(10, y_pos)
            y_pos = y_pos + 80
        end
        
        y_pos = y_pos + 20
    end
    
    -- Scheduled lotteries section
    if table.Count(self.scheduled_lotteries) > 0 then
        local scheduled_header = self:CreateSectionHeader("⏰ Scheduled Lotteries")
        scheduled_header:SetParent(self.scroll)
        scheduled_header:SetPos(10, y_pos)
        y_pos = y_pos + 40
        
        -- Sort by start time
        local sorted_schedule = {}
        for lottery_type, start_time in pairs(self.scheduled_lotteries) do
            table.insert(sorted_schedule, {type = lottery_type, time = start_time})
        end
        
        table.sort(sorted_schedule, function(a, b) return a.time < b.time end)
        
        for _, schedule_data in pairs(sorted_schedule) do
            local entry = self:CreateScheduledEntry(schedule_data.type, schedule_data.time)
            entry:SetParent(self.scroll)
            entry:SetPos(10, y_pos)
            y_pos = y_pos + 60
        end
    end
    
    -- No lotteries message
    if table.Count(self.active_lotteries) == 0 and table.Count(self.scheduled_lotteries) == 0 then
        local no_data = vgui.Create("DLabel", self.scroll)
        no_data:SetPos(10, y_pos)
        no_data:SetSize(760, 50)
        no_data:SetText("No lotteries currently scheduled")
        no_data:SetFont("DermaLarge")
        no_data:SetContentAlignment(5)
    end
end

function PANEL:CreateSectionHeader(text)
    local header = vgui.Create("DPanel")
    header:SetSize(760, 30)
    header.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Color(70, 70, 70, 200))
        draw.SimpleTextOutlined(text, "DermaDefaultBold", 10, h/2,
            Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER,
            1, Color(0, 0, 0))
    end
    return header
end

function PANEL:CreateActiveEntry(lottery_type, lottery_data)
    local config = LOTTERY.Types[lottery_type] or {}
    local panel = vgui.Create("DPanel")
    panel:SetSize(760, 70)
    
    panel.Paint = function(s, w, h)
        -- Background
        draw.RoundedBox(8, 0, 0, w, h, Color(config.color.r or 100, config.color.g or 100, config.color.b or 100, 50))
        draw.RoundedBox(8, 2, 2, w-4, h-4, Color(255, 255, 255, 240))
        
        -- Icon
        draw.SimpleTextOutlined(config.icon or "🎰", "DermaLarge", 25, 25,
            config.color or Color(100, 100, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,
            2, Color(255, 255, 255))
        
        -- Lottery name
        draw.SimpleTextOutlined(config.name or lottery_type, "DermaDefaultBold", 60, 15,
            LOTTERY.Config.COLORS.DARK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER,
            1, Color(255, 255, 255))
        
        -- Time remaining
        local time_left = lottery_data.end_time - CurTime()
        local minutes = math.floor(time_left / 60)
        local seconds = math.floor(time_left % 60)
        local time_text = string.format("⏱️ %02d:%02d remaining", minutes, seconds)
        
        draw.SimpleText(time_text, "DermaDefault", 60, 35,
            LOTTERY.Config.COLORS.DANGER, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Participants and prize
        local participants = lottery_data.participants and #lottery_data.participants or 0
        local prize = lottery_data.prize_pool or config.base_prize or 0
        local info_text = string.format("👥 %d players | 💰 $%s", participants, DarkRP.formatMoney(prize))
        
        draw.SimpleText(info_text, "DermaDefault", 60, 50,
            Color(80, 80, 80), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Status indicator
        draw.RoundedBox(4, w-80, 10, 70, 20, LOTTERY.Config.COLORS.SUCCESS)
        draw.SimpleText("ACTIVE", "DermaDefaultBold", w-45, 20,
            Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    return panel
end

function PANEL:CreateScheduledEntry(lottery_type, start_time)
    local config = LOTTERY.Types[lottery_type] or {}
    local panel = vgui.Create("DPanel")
    panel:SetSize(760, 50)
    
    panel.Paint = function(s, w, h)
        -- Background
        draw.RoundedBox(8, 0, 0, w, h, Color(200, 200, 200, 100))
        draw.RoundedBox(8, 2, 2, w-4, h-4, Color(255, 255, 255, 200))
        
        -- Icon
        draw.SimpleTextOutlined(config.icon or "🎰", "DermaDefault", 20, 15,
            config.color or Color(100, 100, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,
            1, Color(255, 255, 255))
        
        -- Lottery name
        draw.SimpleTextOutlined(config.name or lottery_type, "DermaDefaultBold", 45, 15,
            LOTTERY.Config.COLORS.DARK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER,
            1, Color(255, 255, 255))
        
        -- Start time
        local time_until = start_time - CurTime()
        local time_text = ""
        
        if time_until > 86400 then -- More than 1 day
            local days = math.floor(time_until / 86400)
            local hours = math.floor((time_until % 86400) / 3600)
            time_text = string.format("Starts in %d days, %d hours", days, hours)
        elseif time_until > 3600 then -- More than 1 hour
            local hours = math.floor(time_until / 3600)
            local minutes = math.floor((time_until % 3600) / 60)
            time_text = string.format("Starts in %d hours, %d minutes", hours, minutes)
        else -- Less than 1 hour
            local minutes = math.floor(time_until / 60)
            time_text = string.format("Starts in %d minutes", minutes)
        end
        
        draw.SimpleText(time_text, "DermaDefault", 45, 30,
            LOTTERY.Config.COLORS.WARNING, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Prize info
        local prize_text = "Prize: $" .. DarkRP.formatMoney(config.base_prize or 0)
        draw.SimpleText(prize_text, "DermaDefault", w-20, 15,
            LOTTERY.Config.COLORS.SUCCESS, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        
        -- Entry cost
        local cost_text = "Entry: $" .. DarkRP.formatMoney(config.entry_cost or 0)
        draw.SimpleText(cost_text, "DermaDefault", w-20, 30,
            Color(80, 80, 80), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    
    return panel
end

function PANEL:RequestCalendarData()
    net.Start("Lottery_RequestCalendar")
    net.SendToServer()
end

function PANEL:UpdateData(scheduled, active)
    self.scheduled_lotteries = scheduled or {}
    self.active_lotteries = active or {}
    self:UpdateCalendar()
end

vgui.Register("LotteryCalendar", PANEL, "DFrame")

-- Calendar management
function LOTTERY.Calendar:Initialize()
    self.panel = nil
    print("[Lottery] Calendar system initialized!")
end

function LOTTERY.Calendar:Toggle()
    if Lottery and Lottery.UI then
        Lottery.UI.CurrentTab = "calendar"
        Lottery.UI:Toggle()
    else
        if self.panel and IsValid(self.panel) then
            self.panel:Close()
            self.panel = nil
        else
            self.panel = vgui.Create("LotteryCalendar")
        end
    end
end

function LOTTERY.Calendar:UpdateData(scheduled, active)
    if self.panel and IsValid(self.panel) then
        self.panel:UpdateData(scheduled, active)
    end
end

-- Network receiver
net.Receive("Lottery_SendCalendar", function()
    local scheduled = net.ReadTable()
    local active = net.ReadTable()
    
    if LOTTERY.Calendar then
        LOTTERY.Calendar:UpdateData(scheduled, active)
    end
end)

-- Auto-update calendar every 30 seconds if open
timer.Create("LotteryCalendarUpdate", 30, 0, function()
    if LOTTERY.Calendar and LOTTERY.Calendar.panel and IsValid(LOTTERY.Calendar.panel) then
        LOTTERY.Calendar.panel:RequestCalendarData()
    end
end)

if Lottery and Lottery.UI then
    -- Connect calendar data to new UI
    net.Receive("Lottery_SendCalendar", function()
        local scheduled = net.ReadTable()
        local active = net.ReadTable()
        
        Lottery.ScheduledLotteries = scheduled
        Lottery.ActiveLotteries = active
        
        -- Update UI if it's open
        if Lottery.UI.IsVisible and Lottery.UI:IsVisible() and Lottery.UI.CurrentTab == "calendar" then
            Lottery.UI:RefreshContent()
        end
    end)
end