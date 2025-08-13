-- cl_ui.lua - Modern Lottery System UI with Zone Creator-inspired theme
-- Initialize the global Lottery table first
Lottery = Lottery or {}
Lottery.UI = Lottery.UI or {}
LOTTERY = LOTTERY or {}
LOTTERY.UI = LOTTERY.UI or {}

-- Color scheme based on Zone Creator theme
local Colors = {
    Background = Color(18, 25, 38, 255),       -- Dark blue background
    CardBg = Color(25, 35, 50, 255),           -- Slightly lighter card background
    Sidebar = Color(15, 22, 35, 255),          -- Darker sidebar
    Primary = Color(59, 130, 246, 255),        -- Blue accent
    Success = Color(34, 197, 94, 255),         -- Green for enabled/success
    Danger = Color(239, 68, 68, 255),          -- Red for disabled/danger
    Warning = Color(245, 158, 11, 255),        -- Orange for warnings
    TextPrimary = Color(255, 255, 255, 255),   -- White text
    TextSecondary = Color(156, 163, 175, 255), -- Gray text
    Border = Color(45, 55, 72, 255),           -- Border color
    Highlight = Color(59, 130, 246, 100)       -- Highlight effect
}

local Icons = {
    Dashboard = "icon16/chart_bar.png",
    Lotteries = "icon16/money.png",
    History = "icon16/book.png",
    Leaderboard = "icon16/star.png",
    Calendar = "icon16/calendar.png",
    Settings = "icon16/cog.png",
    Success = "icon16/tick.png",
    Error = "icon16/cross.png",
    Warning = "icon16/error.png",
    Info = "icon16/information.png",
    New = "icon16/add.png",
    Edit = "icon16/pencil.png",
    Delete = "icon16/delete.png",
    Refresh = "icon16/arrow_refresh.png"
}

-- Animation system
local Animations = {}
local function CreateAnimation(target, property, endValue, duration, easing)
    -- Check if target is valid
    if not target then return nil end
    if type(target) == "Panel" and not IsValid(target) then return nil end
    
    local anim = {
        target = target,
        property = property,
        startValue = target[property] or 0,
        endValue = endValue,
        duration = duration or 0.3,
        startTime = CurTime(),
        easing = easing or "OutQuart"
    }
    table.insert(Animations, anim)
    return anim
end

local function UpdateAnimations()
    for i = #Animations, 1, -1 do
        local anim = Animations[i]
        
        -- Check if target is valid (not NULL)
        if not anim.target or (type(anim.target) == "Panel" and not IsValid(anim.target)) then
            table.remove(Animations, i)
            continue
        end
        
        local progress = math.Clamp((CurTime() - anim.startTime) / anim.duration, 0, 1)
        
        -- Easing functions
        if anim.easing == "OutQuart" then
            progress = 1 - math.pow(1 - progress, 4)
        elseif anim.easing == "InOutQuart" then
            progress = progress < 0.5 and 8 * progress^4 or 1 - 8 * (progress - 1)^4
        elseif anim.easing == "Bounce" then
            if progress < 1/2.75 then
                progress = 7.5625 * progress^2
            elseif progress < 2/2.75 then
                progress = 7.5625 * (progress - 1.5/2.75)^2 + 0.75
            else
                progress = 7.5625 * (progress - 2.625/2.75)^2 + 0.9375
            end
        end
        
        local currentValue = Lerp(progress, anim.startValue, anim.endValue)
        anim.target[anim.property] = currentValue
        
        if progress >= 1 then
            table.remove(Animations, i)
        end
    end
end

-- Modern UI Framework
local LotteryUI = {}
LotteryUI.Frame = nil
LotteryUI.IsOpen = false
LotteryUI.CurrentTab = "dashboard"
LotteryUI.SoundEnabled = true
LotteryUI.CurrentPage = 1
LotteryUI.ItemsPerPage = 6
LotteryUI.TotalPages = 1
LotteryUI.FilterMap = "all"
LotteryUI.FilterState = "all"
LotteryUI.SearchQuery = ""
LotteryUI.SortBy = "newest"

-- Assign to global Lottery.UI for compatibility
Lottery.UI = LotteryUI

-- Utility functions
local function DrawRoundedBox(radius, x, y, w, h, color)
    draw.RoundedBox(radius, x, y, w, h, color)
end

local function DrawOutlinedRoundedBox(radius, x, y, w, h, color, thickness)
    surface.SetDrawColor(color)
    for i = 0, thickness - 1 do
        surface.DrawOutlinedRect(x + i, y + i, w - i * 2, h - i * 2, 1)
    end
end

local function DrawGradient(x, y, w, h, color1, color2, vertical)
    local steps = 32
    for i = 0, steps - 1 do
        local frac = i / (steps - 1)
        local r = Lerp(frac, color1.r, color2.r)
        local g = Lerp(frac, color1.g, color2.g)
        local b = Lerp(frac, color1.b, color2.b)
        local a = Lerp(frac, color1.a, color2.a)
        
        surface.SetDrawColor(r, g, b, a)
        if vertical then
            surface.DrawRect(x, y + (h / steps) * i, w, math.ceil(h / steps) + 1)
        else
            surface.DrawRect(x + (w / steps) * i, y, math.ceil(w / steps) + 1, h)
        end
    end
end

-- Modern Button Component
local function CreateModernButton(parent, text, x, y, w, h, callback, style)
    style = style or {}
    local btn = vgui.Create("DButton", parent)
    btn:SetPos(x, y)
    btn:SetSize(w, h)
    btn:SetText("")
    
    btn.HoverAlpha = 0
    btn.PressAlpha = 0
    btn.TextColor = style.textColor or Colors.TextPrimary
    btn.BackgroundColor = style.backgroundColor or Colors.Primary
    btn.BorderRadius = style.borderRadius or 4
    
    btn.Paint = function(self, w, h)
        -- Background
        DrawRoundedBox(self.BorderRadius, 0, 0, w, h, self.BackgroundColor)
        
        -- Hover effect
        if self.HoverAlpha > 0 then
            DrawRoundedBox(self.BorderRadius, 0, 0, w, h, Color(255, 255, 255, self.HoverAlpha * 30))
        end
        
        -- Press effect
        if self.PressAlpha > 0 then
            DrawRoundedBox(self.BorderRadius, 0, 0, w, h, Color(0, 0, 0, self.PressAlpha * 30))
        end
        
        -- Text
        draw.SimpleText(text, "LotteryFont_Medium", w/2, h/2, self.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    btn.OnCursorEntered = function(self)
        CreateAnimation(self, "HoverAlpha", 1, 0.2)
        if LotteryUI.SoundEnabled then
            surface.PlaySound("ui/buttonrollover.wav")
        end
    end
    
    btn.OnCursorExited = function(self)
        CreateAnimation(self, "HoverAlpha", 0, 0.2)
    end
    
    btn.DoClick = function(self)
        CreateAnimation(self, "PressAlpha", 1, 0.1)
        timer.Simple(0.1, function()
            if IsValid(self) then
                CreateAnimation(self, "PressAlpha", 0, 0.2)
            end
        end)
        
        if LotteryUI.SoundEnabled then
            surface.PlaySound("ui/buttonclick.wav")
        end
        
        if callback then callback() end
    end
    
    return btn
end

-- Modern Input Field Component
local function CreateModernTextEntry(parent, placeholder, x, y, w, h, numeric)
    local entry = vgui.Create("DTextEntry", parent)
    entry:SetPos(x, y)
    entry:SetSize(w, h)
    entry:SetText("")
    entry:SetPlaceholderText(placeholder)
    entry:SetFont("LotteryFont_Medium")
    
    entry.FocusAlpha = 0
    entry.BorderColor = Colors.Border
    
    if numeric then
        entry:SetNumeric(true)
    end
    
    entry.Paint = function(self, w, h)
        -- Background
        DrawRoundedBox(4, 0, 0, w, h, Colors.CardBg)
        
        -- Border
        if self:HasFocus() then
            DrawOutlinedRoundedBox(4, 0, 0, w, h, Colors.Primary, 2)
        else
            DrawOutlinedRoundedBox(4, 0, 0, w, h, self.BorderColor, 1)
        end
        
        -- Text
        self:DrawTextEntryText(Colors.TextPrimary, Colors.Primary, Colors.TextPrimary)
    end
    
    entry.OnGetFocus = function(self)
        self.BorderColor = Colors.Primary
    end
    
    entry.OnLoseFocus = function(self)
        self.BorderColor = Colors.Border
    end
    
    return entry
end

-- Sidebar Button Component
local function CreateSidebarButton(parent, text, icon, tabId, y)
    local btn = vgui.Create("DButton", parent)
    btn:SetPos(10, y)
    btn:SetSize(180, 40)
    btn:SetText("")
    
    btn.HoverAlpha = 0
    btn.IsActive = LotteryUI.CurrentTab == tabId
    
    btn.Paint = function(self, w, h)
        -- Active indicator
        if self.IsActive then
            DrawRoundedBox(4, 0, 0, w, h, Colors.Primary)
            surface.SetDrawColor(Colors.Primary)
            surface.DrawRect(0, 0, 4, h)
        elseif self.HoverAlpha > 0 then
            DrawRoundedBox(4, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.HoverAlpha * 50))
        end
        
        -- Icon (use Material)
        if icon then
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(Material(icon))
            surface.DrawTexturedRect(20, h/2 - 8, 16, 16)
        end
        
        -- Text
        draw.SimpleText(text, "LotteryFont_Medium", 45, h/2, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    btn.OnCursorEntered = function(self)
        if not self.IsActive then
            CreateAnimation(self, "HoverAlpha", 1, 0.2)
        end
        if LotteryUI.SoundEnabled then
            surface.PlaySound("ui/buttonrollover.wav")
        end
    end
    
    btn.OnCursorExited = function(self)
        if not self.IsActive then
            CreateAnimation(self, "HoverAlpha", 0, 0.2)
        end
    end
    
    btn.DoClick = function(self)
        if LotteryUI.SoundEnabled then
            surface.PlaySound("ui/buttonclick.wav")
        end
        
        -- Update active tab
        LotteryUI.CurrentTab = tabId
        LotteryUI:RefreshContent()
    end
    
    return btn
end

-- Dropdown Component
local function CreateModernDropdown(parent, x, y, w, h, options, defaultValue, onChange)
    local dropdown = vgui.Create("DComboBox", parent)
    dropdown:SetPos(x, y)
    dropdown:SetSize(w, h)
    dropdown:SetValue(defaultValue or "Select...")
    dropdown:SetFont("LotteryFont_Medium")
    dropdown:SetTextColor(Colors.TextPrimary)
    
    for k, v in pairs(options) do
        dropdown:AddChoice(v, k)
    end
    
    dropdown.Paint = function(self, w, h)
        DrawRoundedBox(4, 0, 0, w, h, Colors.CardBg)
        DrawOutlinedRoundedBox(4, 0, 0, w, h, Colors.Border, 1)
    end
    
    if onChange then
        dropdown.OnSelect = function(self, index, text, data)
            onChange(data, text)
        end
    end
    
    return dropdown
end

-- Utility functions
function Lottery.FormatTime(seconds)
    if not seconds then return "00:00" end
    
    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local secs = math.floor(seconds % 60)
    
    if hours > 0 then
        return string.format("%02d:%02d:%02d", hours, minutes, secs)
    else
        return string.format("%02d:%02d", minutes, secs)
    end
end

function draw.OutlinedRoundedBox(bordersize, x, y, w, h, color, thickness)
    thickness = thickness or 1
    draw.RoundedBox(bordersize, x, y, w, h, color)
    draw.RoundedBox(bordersize, x + thickness, y + thickness, w - thickness * 2, h - thickness * 2, Colors.CardBg)
end

-- Refresh lottery cards
function LotteryUI:RefreshLotteries()
    if not IsValid(self.LotteryContainer) then return end
    
    self.LotteryContainer:Clear()
    
    -- Get lottery data (filtered and sorted)
    local lotteries = self:GetFilteredLotteries()
    
    -- Calculate pagination
    local totalItems = #lotteries
    self.TotalPages = math.max(1, math.ceil(totalItems / self.ItemsPerPage))
    self.CurrentPage = math.Clamp(self.CurrentPage, 1, self.TotalPages)
    
    -- Display current page
    local startIndex = (self.CurrentPage - 1) * self.ItemsPerPage + 1
    local endIndex = math.min(startIndex + self.ItemsPerPage - 1, totalItems)
    
    -- Create cards
    for i = startIndex, endIndex do
        local lottery = lotteries[i]
        if lottery then
            local col = (i - startIndex) % 3
            local row = math.floor((i - startIndex) / 3)
            local x = col * 320 + 10
            local y = row * 220 + 10
            
            CreateLotteryCard(self.LotteryContainer, lottery, x, y)
        end
    end
    
    -- Show message if no lotteries found
    if #lotteries == 0 then
        local noLotteriesLabel = vgui.Create("DLabel", self.LotteryContainer)
        noLotteriesLabel:SetPos(0, 0)
        noLotteriesLabel:SetSize(self.LotteryContainer:GetWide(), 100)
        noLotteriesLabel:SetText("No lotteries found")
        noLotteriesLabel:SetFont("LotteryFont_Large")
        noLotteriesLabel:SetTextColor(Colors.TextSecondary)
        noLotteriesLabel:SetContentAlignment(5) -- Center
    end
end

-- Card Component
local function CreateLotteryCard(parent, data, x, y)
    local card = vgui.Create("DPanel", parent)
    card:SetPos(x, y)
    card:SetSize(300, 200)
    
    card.HoverAlpha = 0
    card.Data = data
    
    card.Paint = function(self, w, h)
        -- Card background
        draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
        
        -- Hover effect
        if self.HoverAlpha > 0 then
            draw.OutlinedRoundedBox(6, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.HoverAlpha * 100), 2)
        else
            draw.OutlinedRoundedBox(6, 0, 0, w, h, Colors.Border, 1)
        end
        
        -- Title
        draw.SimpleText(data.name or "Lottery", "LotteryFont_Medium", 15, 15, Colors.TextPrimary)
        
        -- Status indicator
        local statusColor = data.enabled and Colors.Success or Colors.Danger
        local statusText = data.enabled and "Enabled" or "Disabled"
        
        draw.RoundedBox(4, w - 85, 15, 70, 25, statusColor)
        draw.SimpleText(statusText, "LotteryFont_Small", w - 50, 27, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        -- Creation date
        draw.SimpleText("Created: " .. (data.created or "Unknown"), "LotteryFont_Small", 15, 45, Colors.TextSecondary)
        
        -- Prize pool
        local prizeText = DarkRP and DarkRP.formatMoney(data.prize or 0) or "$" .. (data.prize or 0)
        draw.SimpleText("Prize: " .. prizeText, "LotteryFont_Medium", 15, 75, Colors.Primary)
        
        -- Entry cost
        local costText = DarkRP and DarkRP.formatMoney(data.entry_cost or 0) or "$" .. (data.entry_cost or 0)
        draw.SimpleText("Entry: " .. costText, "LotteryFont_Small", 15, 100, Colors.TextSecondary)
        
        -- Participants
        draw.SimpleText("Players: " .. (data.participants or 0), "LotteryFont_Small", 15, 125, Colors.TextSecondary)
        
        -- Time remaining
        if data.time_left then
            local timeColor = data.time_left < 300 and Colors.Warning or Colors.TextSecondary
            draw.SimpleText("Time: " .. Lottery.FormatTime(data.time_left), "LotteryFont_Small", 15, 150, timeColor)
        end
        
        -- Warning message
        if data.warning then
            draw.RoundedBox(4, 10, h - 40, w - 20, 30, Colors.Danger)
            draw.SimpleText(data.warning, "LotteryFont_Small", w/2, h - 25, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        -- VIP indicator
        if data.vip_only then
            draw.RoundedBox(4, w - 50, 50, 40, 20, Color(138, 43, 226))
            draw.SimpleText("VIP", "LotteryFont_Small", w - 30, 60, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    
    card.OnCursorEntered = function(self)
        CreateAnimation(self, "HoverAlpha", 1, 0.2)
    end
    
    card.OnCursorExited = function(self)
        CreateAnimation(self, "HoverAlpha", 0, 0.2)
    end
    
    -- Action buttons
    local joinBtn = CreateModernButton(card, "Join", 15, 155, 80, 30, function()
        LotteryUI:JoinLottery(data.id)
    end, {
        backgroundColor = Colors.Primary
    })
    
    local infoBtn = CreateModernButton(card, "Info", 105, 155, 80, 30, function()
        LotteryUI:ShowLotteryInfo(data.id)
    end, {
        backgroundColor = Colors.CardBg,
        textColor = Colors.Primary
    })
    
    local toggleBtn = CreateModernButton(card, data.enabled and "Disable" or "Enable", 195, 155, 90, 30, function()
        LotteryUI:ToggleLottery(data.id, not data.enabled)
    end, {
        backgroundColor = data.enabled and Colors.Danger or Colors.Success
    })
    
    -- Only show toggle button for admins
    if not LOTTERY.Admin or not LOTTERY.Admin:IsAdmin(LocalPlayer()) then
        toggleBtn:SetVisible(false)
    end
    
    return card
end

function LotteryUI:SetupNetworkHandlers()
    -- Handle lottery status updates
    net.Receive("Lottery_UpdateStatus", function()
        local active_lotteries = net.ReadTable()
        local scheduled_lotteries = net.ReadTable()
        local global_stats = net.ReadTable()
        
        -- Update lottery data
        if LOTTERY and LOTTERY.State then
            LOTTERY.State.active_lotteries = active_lotteries
            LOTTERY.State.scheduled_lotteries = scheduled_lotteries
            LOTTERY.State.global_stats = global_stats
        end
        
        -- Update UI if it's open
        if self.IsOpen and IsValid(self.Frame) then
            self:RefreshContent()
        end
    end)
    
    -- Handle notifications
    net.Receive("Lottery_ShowNotification", function()
        local type = net.ReadString()
        local data = net.ReadTable()
        
        if self.ShowNotifications then
            self:ShowNotification(type, data)
        end
    end)
    
    -- Handle player stats
    net.Receive("lottery_player_stats", function()
        local stats = net.ReadTable()
        Lottery.PlayerStats = stats
        
        -- Update UI if it's open
        if self.IsOpen and IsValid(self.Frame) and self.CurrentTab == "dashboard" then
            self:RefreshContent()
        end
    end)
    
    -- Handle history data
    net.Receive("Lottery_SendHistory", function()
        local history = net.ReadTable()
        Lottery.History = history
        
        -- Update UI if it's open
        if self.IsOpen and IsValid(self.Frame) and self.CurrentTab == "history" then
            self:RefreshHistoryContent()
        end
    end)
    
    -- Handle leaderboard data
    net.Receive("Lottery_SendLeaderboard", function()
        local board_type = net.ReadString()
        local data = net.ReadTable()
        
        Lottery.Leaderboard = Lottery.Leaderboard or {}
        Lottery.Leaderboard[board_type] = data
        
        -- Update UI if it's open
        if self.IsOpen and IsValid(self.Frame) and self.CurrentTab == "leaderboard" then
            self:RefreshLeaderboardContent()
        end
    end)
    
    -- Handle calendar data
    net.Receive("Lottery_SendCalendar", function()
        local scheduled = net.ReadTable()
        local active = net.ReadTable()
        
        Lottery.ScheduledLotteries = scheduled
        Lottery.ActiveLotteries = active
        
        -- Update UI if it's open
        if self.IsOpen and IsValid(self.Frame) and self.CurrentTab == "calendar" then
            self:RefreshContent()
        end
    end)
end

-- Initialize on game load
hook.Add("Initialize", "LotteryUIInit", function()
    timer.Simple(1, function()
        LotteryUI:Initialize()
    end)
end)

function LotteryUI:Initialize()
    -- Load settings
    self:LoadSettings()
    
    -- Set up network handlers
    self:SetupNetworkHandlers()
    
    print("[Lottery] Modern UI System Initialized!")
end

-- Main UI Creation
function LotteryUI:Create()
    if IsValid(self.Frame) then
        self.Frame:Remove()
    end
    
    -- Main frame
    self.Frame = vgui.Create("DFrame")
    self.Frame:SetSize(1200, 800)
    self.Frame:Center()
    self.Frame:SetTitle("")
    self.Frame:SetDraggable(true)
    self.Frame:ShowCloseButton(false)
    self.Frame:MakePopup()
    
    self.Frame.BackgroundAlpha = 0
    CreateAnimation(self.Frame, "BackgroundAlpha", 255, 0.5)
    
    self.Frame.Paint = function(self, w, h)
        -- Main background
        draw.RoundedBox(0, 0, 0, w, h, Colors.Background)
        
        -- Header area
        draw.RoundedBox(0, 200, 0, w - 200, 60, Colors.CardBg)
        
        -- Title
        draw.SimpleText("Lottery System", "LotteryFont_Large", 220, 30, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Close button
    local closeBtn = CreateModernButton(self.Frame, "✕", self.Frame:GetWide() - 50, 15, 30, 30, function()
        self:Close()
    end, {
        backgroundColor = Colors.Danger,
        borderRadius = 15
    })
    
    -- Create sidebar
    self:CreateSidebar()
    
    -- Create content area
    self.ContentPanel = vgui.Create("DPanel", self.Frame)
    self.ContentPanel:SetPos(200, 60)
    self.ContentPanel:SetSize(self.Frame:GetWide() - 200, self.Frame:GetTall() - 60)
    self.ContentPanel.Paint = function(self, w, h)
        -- Content background
        draw.RoundedBox(0, 0, 0, w, h, Colors.Background)
    end
    
    self:RefreshContent()
    self.IsOpen = true
end

-- Create sidebar
function LotteryUI:CreateSidebar()
    local sidebar = vgui.Create("DPanel", self.Frame)
    sidebar:SetPos(0, 0)
    sidebar:SetSize(200, self.Frame:GetTall())
    sidebar.Paint = function(self, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Colors.Sidebar)
    end
    
    -- Logo area
    local logoPanel = vgui.Create("DPanel", sidebar)
    logoPanel:SetPos(0, 0)
    logoPanel:SetSize(200, 60)
    logoPanel.Paint = function(self, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Colors.CardBg)
        
        -- Use a material icon instead of emoji
        surface.SetDrawColor(Colors.Primary)
        surface.SetMaterial(Material("icon16/money_add.png"))
        surface.DrawTexturedRect(30, h/2 - 8, 16, 16)
        
        draw.SimpleText("LOTTERY", "LotteryFont_Medium", 100, h/2, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Navigation buttons
    local navItems = {
        {text = "Dashboard", icon = Icons.Dashboard, id = "dashboard"},
        {text = "Active Lotteries", icon = Icons.Lotteries, id = "lotteries"},
        {text = "History", icon = Icons.History, id = "history"},
        {text = "Leaderboard", icon = Icons.Leaderboard, id = "leaderboard"},
        {text = "Calendar", icon = Icons.Calendar, id = "calendar"},
        {text = "Settings", icon = Icons.Settings, id = "settings"}
    }
    
    for i, item in ipairs(navItems) do
        local btn = CreateSidebarButton(sidebar, item.text, item.icon, item.id, 70 + (i-1) * 50)
        btn.IsActive = (self.CurrentTab == item.id)
    end
    
    -- Version info at bottom
    local versionPanel = vgui.Create("DPanel", sidebar)
    versionPanel:SetPos(10, sidebar:GetTall() - 30)
    versionPanel:SetSize(180, 20)
    versionPanel.Paint = function(self, w, h)
        draw.SimpleText("Lottery System v1.0", "LotteryFont_Small", w/2, h/2, Colors.TextSecondary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function LotteryUI:GetActiveLotteries()
    local activeLotteries = {}
    
    -- Convert from LOTTERY.State.active_lotteries format to our UI format
    if LOTTERY and LOTTERY.State and LOTTERY.State.active_lotteries then
        for lottery_type, lottery_data in pairs(LOTTERY.State.active_lotteries) do
            local config = LOTTERY.Types[lottery_type] or {}
            
            local lotteryInfo = {
                id = lottery_type,
                name = config.name or lottery_type,
                enabled = lottery_data.enabled ~= false, -- Default to true if not specified
                created = os.date("%Y-%m-%d %H:%M", lottery_data.start_time or os.time()),
                prize = lottery_data.prize_pool or config.base_prize or 0,
                entry_cost = config.entry_cost or 0,
                time_left = lottery_data.end_time and (lottery_data.end_time - CurTime()) or 0,
                map = game.GetMap(),
                participants = #(lottery_data.participants or {})
            }
            
            -- Add warning if lottery is ending soon
            if lotteryInfo.time_left and lotteryInfo.time_left < 300 then
                lotteryInfo.warning = "Ending soon"
            end
            
            table.insert(activeLotteries, lotteryInfo)
        end
    end
    
    return activeLotteries
end

function LotteryUI:GetScheduledLotteries()
    local scheduledLotteries = {}
    
    if LOTTERY and LOTTERY.State and LOTTERY.State.scheduled_lotteries then
        for lottery_type, start_time in pairs(LOTTERY.State.scheduled_lotteries) do
            local config = LOTTERY.Types[lottery_type] or {}
            
            local lotteryInfo = {
                id = lottery_type,
                name = config.name or lottery_type,
                start_time = start_time,
                time_until = start_time - CurTime(),
                prize = config.base_prize or 0,
                entry_cost = config.entry_cost or 0,
                map = game.GetMap()
            }
            
            table.insert(scheduledLotteries, lotteryInfo)
        end
    end
    
    return scheduledLotteries
end


-- Content Management
function LotteryUI:RefreshContent()
    if not IsValid(self.ContentPanel) then return end
    
    self.ContentPanel:Clear()
    
    if self.CurrentTab == "dashboard" then
        self:CreateDashboardTab()
    elseif self.CurrentTab == "lotteries" then
        self:CreateLotteriesTab()
    elseif self.CurrentTab == "history" then
        self:CreateHistoryTab()
    elseif self.CurrentTab == "leaderboard" then
        self:CreateLeaderboardTab()
    elseif self.CurrentTab == "calendar" then
        self:CreateCalendarTab()
    elseif self.CurrentTab == "settings" then
        self:CreateSettingsTab()
    end
end

function LotteryUI:GetGlobalStats()
    local stats = {
        active_lotteries = 0,
        total_prize_pool = 0,
        tickets_sold = 0,
        winners_today = 0
    }
    
    -- Count active lotteries
    if LOTTERY and LOTTERY.State and LOTTERY.State.active_lotteries then
        stats.active_lotteries = table.Count(LOTTERY.State.active_lotteries)
        
        -- Calculate total prize pool
        for _, lottery in pairs(LOTTERY.State.active_lotteries) do
            stats.total_prize_pool = stats.total_prize_pool + (lottery.prize_pool or 0)
            
            -- Count tickets sold
            if lottery.entries then
                for _, entries in pairs(lottery.entries) do
                    stats.tickets_sold = stats.tickets_sold + entries
                end
            end
        end
    end
    
    -- Get winners today from global stats
    if LOTTERY and LOTTERY.State and LOTTERY.State.global_stats then
        stats.winners_today = LOTTERY.State.global_stats.winners_today or 0
    end
    
    return stats
end

-- Get player stats
function LotteryUI:GetPlayerStats()
    local stats = {
        total_wins = 0,
        total_winnings = 0,
        win_rate = 0,
        rank = 0
    }
    
    if LOTTERY and LOTTERY.PlayerStats then
        stats.total_wins = LOTTERY.PlayerStats.times_won or 0
        stats.total_winnings = LOTTERY.PlayerStats.total_winnings or 0
        
        -- Calculate win rate
        local total_entries = LOTTERY.PlayerStats.times_participated or 0
        if total_entries > 0 then
            stats.win_rate = math.Round((stats.total_wins / total_entries) * 100, 1)
        end
        
        stats.rank = LOTTERY.PlayerStats.rank or 0
    end
    
    return stats
end

-- Get lottery history
function LotteryUI:GetLotteryHistory()
    local history = {}
    
    if LOTTERY and LOTTERY.History then
        history = LOTTERY.History
    end
    
    return history
end

-- Get leaderboard data
function LotteryUI:GetLeaderboardData(type)
    local leaderboard = {}
    
    if LOTTERY and LOTTERY.Leaderboard and LOTTERY.Leaderboard[type] then
        leaderboard = LOTTERY.Leaderboard[type]
    end
    
    return leaderboard
end

-- Dashboard Tab
-- Dashboard Tab
function LotteryUI:CreateDashboardTab()
    local panel = self.ContentPanel
    
    -- Header
    local headerPanel = vgui.Create("DPanel", panel)
    headerPanel:SetPos(20, 20)
    headerPanel:SetSize(panel:GetWide() - 40, 60)
    headerPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Dashboard", "LotteryFont_Large", 20, h/2, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Overview of the lottery system", "LotteryFont_Medium", 200, h/2, Colors.TextSecondary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Get actual stats
    local stats = self:GetGlobalStats()
    
    -- Stats cards
    local statCards = {
        {title = "Active Lotteries", value = tostring(stats.active_lotteries), icon = Icons.Lotteries, color = Colors.Primary},
        {title = "Total Prize Pool", value = DarkRP and DarkRP.formatMoney(stats.total_prize_pool) or "$" .. stats.total_prize_pool, icon = Icons.Success, color = Colors.Success},
        {title = "Tickets Sold", value = tostring(stats.tickets_sold), icon = Icons.Info, color = Colors.Warning},
        {title = "Winners Today", value = tostring(stats.winners_today), icon = Icons.Leaderboard, color = Colors.Danger}
    }

    for i, stat in ipairs(statCards) do
        local x = 20 + ((i-1) % 2) * (panel:GetWide()/2 - 30)
        local y = 100 + math.floor((i-1) / 2) * 100
        
        local card = vgui.Create("DPanel", panel)
        card:SetPos(x, y)
        card:SetSize(panel:GetWide()/2 - 40, 80)
        card.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
            
            -- Icon (use Material instead of direct icon reference)
            if stat.icon then
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(Material(stat.icon))
                surface.DrawTexturedRect(20, h/2 - 8, 16, 16)
            end
            
            -- Title
            draw.SimpleText(stat.title, "LotteryFont_Medium", 50, 20, Colors.TextSecondary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- Value
            draw.SimpleText(stat.value, "LotteryFont_Large", 50, 50, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    
    -- Recent activity - get actual data
    local activityPanel = vgui.Create("DPanel", panel)
    activityPanel:SetPos(20, 300)
    activityPanel:SetSize(panel:GetWide() - 40, 200)
    activityPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Recent Activity", "LotteryFont_Medium", 20, 20, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    local activityList = vgui.Create("DListView", activityPanel)
    activityList:SetPos(20, 40)
    activityList:SetSize(activityPanel:GetWide() - 40, 140)
    activityList:SetMultiSelect(false)
    activityList:AddColumn("Time")
    activityList:AddColumn("Player")
    activityList:AddColumn("Action")
    activityList:AddColumn("Lottery")
    
    -- Get recent activity from history
    local history = self:GetLotteryHistory()
    if history and #history > 0 then
        for i = 1, math.min(5, #history) do
            local entry = history[i]
            local time = os.date("%H:%M", entry.timestamp or os.time())
            activityList:AddLine(
                time,
                entry.winner_name or "Unknown",
                "Won " .. (DarkRP and DarkRP.formatMoney(entry.prize_amount or 0) or "$" .. (entry.prize_amount or 0)),
                entry.lottery_type or "Unknown"
            )
        end
    else
        -- Add placeholder if no history
        activityList:AddLine("--", "No recent activity", "", "")
    end
    
    -- Next draws - get actual scheduled lotteries
    local drawsPanel = vgui.Create("DPanel", panel)
    drawsPanel:SetPos(20, 520)
    drawsPanel:SetSize(panel:GetWide() - 40, 200)
    drawsPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Upcoming Draws", "LotteryFont_Medium", 20, 20, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    local drawsList = vgui.Create("DListView", drawsPanel)
    drawsList:SetPos(20, 40)
    drawsList:SetSize(drawsPanel:GetWide() - 40, 140)
    drawsList:SetMultiSelect(false)
    drawsList:AddColumn("Lottery")
    drawsList:AddColumn("Time Remaining")
    drawsList:AddColumn("Prize Pool")
    drawsList:AddColumn("Entries")
    
    -- Get scheduled lotteries
    local scheduled = self:GetScheduledLotteries()
    if scheduled and #scheduled > 0 then
        -- Sort by time until start
        table.sort(scheduled, function(a, b)
            return (a.time_until or 0) < (b.time_until or 0)
        end)
        
        for i = 1, math.min(5, #scheduled) do
            local lottery = scheduled[i]
            local timeRemaining = Lottery.FormatTime(lottery.time_until or 0)
            local prize = DarkRP and DarkRP.formatMoney(lottery.prize or 0) or "$" .. (lottery.prize or 0)
            
            drawsList:AddLine(
                lottery.name or "Unknown",
                timeRemaining,
                prize,
                "0" -- No entries yet for scheduled lotteries
            )
        end
    else
        -- Add placeholder if no scheduled lotteries
        drawsList:AddLine("No upcoming draws", "--", "--", "--")
    end
    
    -- Refresh button
    local refreshBtn = vgui.Create("DButton", panel)
    refreshBtn:SetPos(panel:GetWide() - 120, 20)
    refreshBtn:SetSize(100, 30)
    refreshBtn:SetText("Refresh")
    refreshBtn.DoClick = function()
        -- Request fresh data
        LOTTERY.Client:RequestData()
        LOTTERY.Client:RequestHistory()
        
        -- Show refresh notification
        notification.AddLegacy("Refreshing lottery data...", NOTIFY_GENERIC, 2)
        
        -- Update UI after a short delay
        timer.Simple(0.5, function()
            self:RefreshContent()
        end)
    end
end

-- Lotteries Tab
function LotteryUI:CreateLotteriesTab()
    local panel = self.ContentPanel
    
    -- Header with search
    local headerPanel = vgui.Create("DPanel", panel)
    headerPanel:SetPos(20, 20)
    headerPanel:SetSize(panel:GetWide() - 40, 60)
    headerPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Manage Lotteries", "LotteryFont_Medium", 20, h/2, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Manage your lotteries, join them or view details", "LotteryFont_Small", 200, h/2, Colors.TextSecondary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Search bar
    local searchEntry = CreateModernTextEntry(headerPanel, "Search lotteries...", headerPanel:GetWide() - 220, 15, 200, 30)
    searchEntry.OnChange = function(self)
        LotteryUI.SearchQuery = self:GetValue()
        LotteryUI:RefreshLotteries()
    end
    
    -- Filter controls
    local filterPanel = vgui.Create("DPanel", panel)
    filterPanel:SetPos(20, 90)
    filterPanel:SetSize(panel:GetWide() - 40, 50)
    filterPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
    end
    
    -- Map filter
    local mapOptions = {
        all = "All Maps",
        gm_construct = "gm_construct",
        rp_downtown = "rp_downtown"
    }
    
    local mapDropdown = CreateModernDropdown(filterPanel, 20, 10, 150, 30, mapOptions, "All Maps", function(value)
        LotteryUI.FilterMap = value
        LotteryUI:RefreshLotteries()
    end)
    
    -- State filter
    local stateOptions = {
        all = "All States",
        enabled = "Enabled",
        disabled = "Disabled"
    }
    
    local stateDropdown = CreateModernDropdown(filterPanel, 190, 10, 150, 30, stateOptions, "All States", function(value)
        LotteryUI.FilterState = value
        LotteryUI:RefreshLotteries()
    end)
    
    -- Sort options
    local sortOptions = {
        newest = "Newest",
        oldest = "Oldest",
        prize_high = "Prize: High to Low",
        prize_low = "Prize: Low to High"
    }
    
    local sortDropdown = CreateModernDropdown(filterPanel, 360, 10, 200, 30, sortOptions, "Newest", function(value)
        LotteryUI.SortBy = value
        LotteryUI:RefreshLotteries()
    end)
    
    -- New lottery button
    local newBtn = CreateModernButton(filterPanel, "New", filterPanel:GetWide() - 100, 10, 80, 30, function()
        LotteryUI:CreateNewLottery()
    end, {
        backgroundColor = Colors.Success
    })
    
    -- Lottery grid
    self.LotteryContainer = vgui.Create("DPanel", panel)
    self.LotteryContainer:SetPos(20, 150)
    self.LotteryContainer:SetSize(panel:GetWide() - 40, panel:GetTall() - 200)
    self.LotteryContainer.Paint = function() end
    
    -- Pagination controls
    local paginationPanel = vgui.Create("DPanel", panel)
    paginationPanel:SetPos(20, panel:GetTall() - 40)
    paginationPanel:SetSize(panel:GetWide() - 40, 30)
    paginationPanel.Paint = function(self, w, h)
        draw.SimpleText("Page " .. LotteryUI.CurrentPage .. "/" .. LotteryUI.TotalPages, "LotteryFont_Medium", w/2, h/2, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Previous page button
    local prevBtn = CreateModernButton(paginationPanel, "◀", 10, 0, 30, 30, function()
        if LotteryUI.CurrentPage > 1 then
            LotteryUI.CurrentPage = LotteryUI.CurrentPage - 1
            LotteryUI:RefreshLotteries()
        end
    end, {
        backgroundColor = LotteryUI.CurrentPage > 1 and Colors.Primary or Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, 100)
    })
    
    -- Next page button
    local nextBtn = CreateModernButton(paginationPanel, "▶", paginationPanel:GetWide() - 40, 0, 30, 30, function()
        if LotteryUI.CurrentPage < LotteryUI.TotalPages then
            LotteryUI.CurrentPage = LotteryUI.CurrentPage + 1
            LotteryUI:RefreshLotteries()
        end
    end, {
        backgroundColor = LotteryUI.CurrentPage < LotteryUI.TotalPages and Colors.Primary or Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, 100)
    })
    
    -- Request lottery data if needed
    if not LOTTERY.State or not LOTTERY.State.active_lotteries or table.Count(LOTTERY.State.active_lotteries) == 0 then
        -- Check if network string exists before sending
        if util.NetworkStringToID("Lottery_RequestStatus") > 0 then
            LOTTERY.Client:RequestData()
        else
            -- Create sample data for testing
            if LOTTERY.Client and LOTTERY.Client.CreateSampleData then
                LOTTERY.Client:CreateSampleData()
            end
        end
    end
    
    -- Populate with lottery data
    self:RefreshLotteries()
end

-- Get filtered and sorted lotteries
function LotteryUI:GetFilteredLotteries()
    local allLotteries = {}
    
    -- Convert from LOTTERY.State.active_lotteries format to our UI format
    if LOTTERY and LOTTERY.State and LOTTERY.State.active_lotteries then
        for lottery_type, lottery_data in pairs(LOTTERY.State.active_lotteries) do
            local config = LOTTERY.Types[lottery_type] or {}
            
            local lotteryInfo = {
                id = lottery_type,
                name = config.name or lottery_type,
                enabled = lottery_data.enabled ~= false, -- Default to true if not specified
                created = os.date("%Y-%m-%d %H:%M", lottery_data.start_time or os.time()),
                prize = lottery_data.prize_pool or config.base_prize or 0,
                entry_cost = config.entry_cost or 0,
                time_left = lottery_data.end_time and (lottery_data.end_time - CurTime()) or 0,
                map = game.GetMap(),
                participants = lottery_data.participant_count or 0, -- Use the simplified count
                vip_only = config.vip_only or false
            }
            
            -- Add warning if lottery is ending soon
            if lotteryInfo.time_left and lotteryInfo.time_left < 300 then
                lotteryInfo.warning = "Ending soon"
            end
            
            table.insert(allLotteries, lotteryInfo)
        end
    end
    
    -- Apply filters
    local filtered = {}
    for _, lottery in ipairs(allLotteries) do
        local matchesMap = self.FilterMap == "all" or lottery.map == self.FilterMap
        local matchesState = self.FilterState == "all" or 
                           (self.FilterState == "enabled" and lottery.enabled) or 
                           (self.FilterState == "disabled" and not lottery.enabled)
        local matchesSearch = self.SearchQuery == "" or 
                            string.find(string.lower(lottery.name or ""), string.lower(self.SearchQuery or ""))
        
        if matchesMap and matchesState and matchesSearch then
            table.insert(filtered, lottery)
        end
    end
    
    return filtered
end

-- History Tab
function LotteryUI:CreateHistoryTab()
    local panel = self.ContentPanel
    
    -- Header
    local headerPanel = vgui.Create("DPanel", panel)
    headerPanel:SetPos(20, 20)
    headerPanel:SetSize(panel:GetWide() - 40, 60)
    headerPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Lottery History", "LotteryFont_Medium", 20, h/2, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("View past lottery results and your ticket history", "LotteryFont_Small", 200, h/2, Colors.TextSecondary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Tab buttons
    local tabButtons = vgui.Create("DPanel", panel)
    tabButtons:SetPos(20, 90)
    tabButtons:SetSize(panel:GetWide() - 40, 40)
    tabButtons.Paint = function() end
    
    local tabs = {
        {name = "All Results", id = "results"},
        {name = "My Tickets", id = "tickets"},
        {name = "My Winnings", id = "winnings"}
    }
    
    self.HistoryTab = "results"
    
    for i, tab in ipairs(tabs) do
        local btn = CreateModernButton(tabButtons, tab.name, (i-1) * 150 + 10, 0, 140, 40, function()
            self.HistoryTab = tab.id
            self:RefreshHistoryContent()
        end, {
            backgroundColor = self.HistoryTab == tab.id and Colors.Primary or Colors.CardBg
        })
    end
    
    -- History content container
    self.HistoryContainer = vgui.Create("DPanel", panel)
    self.HistoryContainer:SetPos(20, 140)
    self.HistoryContainer:SetSize(panel:GetWide() - 40, panel:GetTall() - 160)
    self.HistoryContainer.Paint = function() end
    
    -- Request history data if needed
    if not LOTTERY.History or table.Count(LOTTERY.History) == 0 then
        LOTTERY.Client:RequestHistory()
    end
    
    self:RefreshHistoryContent()
end

-- Refresh history content based on selected tab
function LotteryUI:RefreshHistoryContent()
    if not IsValid(self.HistoryContainer) then return end
    
    self.HistoryContainer:Clear()
    
    if self.HistoryTab == "results" then
        -- All results list
        local resultsList = vgui.Create("DListView", self.HistoryContainer)
        resultsList:SetPos(0, 0)
        resultsList:SetSize(self.HistoryContainer:GetWide(), self.HistoryContainer:GetTall())
        resultsList:SetMultiSelect(false)
        resultsList:AddColumn("Date")
        resultsList:AddColumn("Lottery")
        resultsList:AddColumn("Winner")
        resultsList:AddColumn("Prize")
        resultsList:AddColumn("Participants")
        
        -- Get actual history data
        local history = self:GetLotteryHistory()
        if history and #history > 0 then
            for _, entry in ipairs(history) do
                local date = os.date("%Y-%m-%d %H:%M", entry.timestamp or os.time())
                local prize = DarkRP and DarkRP.formatMoney(entry.prize_amount or 0) or "$" .. (entry.prize_amount or 0)
                
                resultsList:AddLine(
                    date,
                    entry.lottery_type or "Unknown",
                    entry.winner_name or "Unknown",
                    prize,
                    entry.participants or "0"
                )
            end
        else
            resultsList:AddLine("No history available", "", "", "", "")
        end
    
    elseif self.HistoryTab == "tickets" then
        -- My tickets list
        local ticketsList = vgui.Create("DListView", self.HistoryContainer)
        ticketsList:SetPos(0, 0)
        ticketsList:SetSize(self.HistoryContainer:GetWide(), self.HistoryContainer:GetTall())
        ticketsList:SetMultiSelect(false)
        ticketsList:AddColumn("Date")
        ticketsList:AddColumn("Lottery")
        ticketsList:AddColumn("Numbers")
        ticketsList:AddColumn("Status")
        ticketsList:AddColumn("Prize")
        
        -- Get player tickets
        local tickets = Lottery.PlayerTickets or {}
        if #tickets > 0 then
            for _, ticket in ipairs(tickets) do
                local date = os.date("%Y-%m-%d %H:%M", ticket.timestamp or os.time())
                local numbers = ticket.numbers and table.concat(ticket.numbers, ", ") or "-"
                local status = ticket.won and "Won" or "Lost"
                local prize = ticket.prize and (DarkRP and DarkRP.formatMoney(ticket.prize) or "$" .. ticket.prize) or "-"
                
                ticketsList:AddLine(
                    date,
                    ticket.lottery_type or "Unknown",
                    numbers,
                    status,
                    prize
                )
            end
        else
            ticketsList:AddLine("No tickets found", "", "", "", "")
        end
    
    elseif self.HistoryTab == "winnings" then
        -- My winnings list
        local winningsList = vgui.Create("DListView", self.HistoryContainer)
        winningsList:SetPos(0, 0)
        winningsList:SetSize(self.HistoryContainer:GetWide(), self.HistoryContainer:GetTall())
        winningsList:SetMultiSelect(false)
        winningsList:AddColumn("Date")
        winningsList:AddColumn("Lottery")
        winningsList:AddColumn("Numbers")
        winningsList:AddColumn("Prize")
        
        -- Get player winnings
        local tickets = Lottery.PlayerTickets or {}
        local winnings = {}
        
        -- Filter only winning tickets
        for _, ticket in ipairs(tickets) do
            if ticket.won and ticket.prize and ticket.prize > 0 then
                table.insert(winnings, ticket)
            end
        end
        
        if #winnings > 0 then
            for _, winning in ipairs(winnings) do
                local date = os.date("%Y-%m-%d %H:%M", winning.timestamp or os.time())
                local numbers = winning.numbers and table.concat(winning.numbers, ", ") or "-"
                local prize = DarkRP and DarkRP.formatMoney(winning.prize or 0) or "$" .. (winning.prize or 0)
                
                winningsList:AddLine(
                    date,
                    winning.lottery_type or "Unknown",
                    numbers,
                    prize
                )
            end
        else
            winningsList:AddLine("No winnings found", "", "", "")
        end
    end
    
    -- Add refresh button
    local refreshBtn = vgui.Create("DButton", self.HistoryContainer)
    refreshBtn:SetPos(self.HistoryContainer:GetWide() - 120, -40)
    refreshBtn:SetSize(100, 30)
    refreshBtn:SetText("Refresh")
    refreshBtn.DoClick = function()
        LOTTERY.Client:RequestHistory()
        
        notification.AddLegacy("Refreshing history data...", NOTIFY_GENERIC, 2)
        
        timer.Simple(0.5, function()
            self:RefreshHistoryContent()
        end)
    end
end

-- Refresh history content based on selected tab
function LotteryUI:RefreshHistoryContent()
    if not IsValid(self.HistoryContainer) then return end
    
    self.HistoryContainer:Clear()
    
    if self.HistoryTab == "results" then
        -- All results list
        local resultsList = vgui.Create("DListView", self.HistoryContainer)
        resultsList:SetPos(0, 0)
        resultsList:SetSize(self.HistoryContainer:GetWide(), self.HistoryContainer:GetTall())
        resultsList:SetMultiSelect(false)
        resultsList:AddColumn("Date")
        resultsList:AddColumn("Lottery")
        resultsList:AddColumn("Winner")
        resultsList:AddColumn("Prize")
        resultsList:AddColumn("Winning Numbers")
        
        -- Sample data
        resultsList:AddLine("2023-08-10 10:00", "Quick Draw", "Player1", "$2,500", "3, 7, 12, 24, 36, 42")
        resultsList:AddLine("2023-08-09 15:00", "Daily Lottery", "Player2", "$15,000", "5, 11, 18, 27, 33, 45")
        resultsList:AddLine("2023-08-08 10:00", "Quick Draw", "Player3", "$2,500", "2, 9, 14, 25, 38, 41")
        resultsList:AddLine("2023-08-07 15:00", "Daily Lottery", "Player4", "$15,000", "6, 13, 19, 22, 37, 44")
        resultsList:AddLine("2023-08-06 10:00", "Quick Draw", "Player5", "$2,500", "1, 8, 15, 26, 39, 47")
        resultsList:AddLine("2023-08-05 12:00", "Weekly Jackpot", "Player6", "$50,000", "4, 10, 16, 28, 35, 49")
    
    elseif self.HistoryTab == "tickets" then
        -- My tickets list
        local ticketsList = vgui.Create("DListView", self.HistoryContainer)
        ticketsList:SetPos(0, 0)
        ticketsList:SetSize(self.HistoryContainer:GetWide(), self.HistoryContainer:GetTall())
        ticketsList:SetMultiSelect(false)
        ticketsList:AddColumn("Date")
        ticketsList:AddColumn("Lottery")
        ticketsList:AddColumn("Numbers")
        ticketsList:AddColumn("Status")
        ticketsList:AddColumn("Prize")
        
        -- Sample data
        ticketsList:AddLine("2023-08-10 09:30", "Quick Draw", "3, 7, 12, 24, 36, 42", "Lost", "-")
        ticketsList:AddLine("2023-08-09 14:30", "Daily Lottery", "5, 11, 18, 27, 33, 45", "Won", "$100")
        ticketsList:AddLine("2023-08-08 09:30", "Quick Draw", "2, 9, 14, 25, 38, 41", "Lost", "-")
        ticketsList:AddLine("2023-08-07 14:30", "Daily Lottery", "6, 13, 19, 22, 37, 44", "Lost", "-")
        ticketsList:AddLine("2023-08-06 09:30", "Quick Draw", "1, 8, 15, 26, 39, 47", "Won", "$50")
    
    elseif self.HistoryTab == "winnings" then
        -- My winnings list
        local winningsList = vgui.Create("DListView", self.HistoryContainer)
        winningsList:SetPos(0, 0)
        winningsList:SetSize(self.HistoryContainer:GetWide(), self.HistoryContainer:GetTall())
        winningsList:SetMultiSelect(false)
        winningsList:AddColumn("Date")
        winningsList:AddColumn("Lottery")
        winningsList:AddColumn("Numbers")
        winningsList:AddColumn("Prize")
        
        -- Sample data
        winningsList:AddLine("2023-08-09 15:00", "Daily Lottery", "5, 11, 18, 27, 33, 45", "$100")
        winningsList:AddLine("2023-08-06 10:00", "Quick Draw", "1, 8, 15, 26, 39, 47", "$50")
    end
end

-- Leaderboard Tab
function LotteryUI:CreateLeaderboardTab()
    local panel = self.ContentPanel
    
    -- Header
    local headerPanel = vgui.Create("DPanel", panel)
    headerPanel:SetPos(20, 20)
    headerPanel:SetSize(panel:GetWide() - 40, 60)
    headerPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Leaderboard", "LotteryFont_Medium", 20, h/2, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Top lottery winners and statistics", "LotteryFont_Small", 200, h/2, Colors.TextSecondary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Tab buttons
    local tabButtons = vgui.Create("DPanel", panel)
    tabButtons:SetPos(20, 90)
    tabButtons:SetSize(panel:GetWide() - 40, 40)
    tabButtons.Paint = function() end
    
    local tabs = {
        {name = "Most Wins", id = "wins"},
        {name = "Biggest Winners", id = "money"},
        {name = "Most Active", id = "tickets"}
    }
    
    self.LeaderboardTab = "wins"
    
    for i, tab in ipairs(tabs) do
        local btn = CreateModernButton(tabButtons, tab.name, (i-1) * 150 + 10, 0, 140, 40, function()
            self.LeaderboardTab = tab.id
            
            -- Request leaderboard data
            LOTTERY.Client:RequestLeaderboard(tab.id)
            
            -- Refresh after a short delay
            timer.Simple(0.5, function()
                self:RefreshLeaderboardContent()
            end)
        end, {
            backgroundColor = self.LeaderboardTab == tab.id and Colors.Primary or Colors.CardBg
        })
    end
    
    -- Leaderboard content container
    self.LeaderboardContainer = vgui.Create("DPanel", panel)
    self.LeaderboardContainer:SetPos(20, 140)
    self.LeaderboardContainer:SetSize(panel:GetWide() - 40, panel:GetTall() - 160)
    self.LeaderboardContainer.Paint = function() end
    
    -- Request leaderboard data if needed
    if not LOTTERY.Leaderboard or not LOTTERY.Leaderboard[self.LeaderboardTab] then
        LOTTERY.Client:RequestLeaderboard(self.LeaderboardTab)
    end
    
    self:RefreshLeaderboardContent()
end

-- Refresh leaderboard content based on selected tab
function LotteryUI:RefreshLeaderboardContent()
    if not IsValid(self.LeaderboardContainer) then return end
    
    self.LeaderboardContainer:Clear()
    
    -- Create leaderboard panel
    local leaderboard = vgui.Create("DPanel", self.LeaderboardContainer)
    leaderboard:SetPos(0, 0)
    leaderboard:SetSize(self.LeaderboardContainer:GetWide(), self.LeaderboardContainer:GetTall())
    leaderboard.Paint = function() end
    
    -- Get leaderboard data
    local leaderboardData = self:GetLeaderboardData(self.LeaderboardTab)
    local topWinners = {}
    
    if leaderboardData and #leaderboardData > 0 then
        -- Get top 3
        for i = 1, math.min(3, #leaderboardData) do
            local entry = leaderboardData[i]
            local value = ""
            
            if self.LeaderboardTab == "wins" then
                value = (entry.times_won or 0) .. " wins"
            elseif self.LeaderboardTab == "money" then
                value = DarkRP and DarkRP.formatMoney(entry.total_winnings or 0) or "$" .. (entry.total_winnings or 0)
            elseif self.LeaderboardTab == "tickets" then
                value = (entry.times_participated or 0) .. " tickets"
            end
            
            table.insert(topWinners, {
                name = entry.name or "Unknown",
                value = value,
                avatar = entry.avatar or ""
            })
        end
    end
    
    -- Fill with placeholders if needed
    while #topWinners < 3 do
        table.insert(topWinners, {
            name = "No data",
            value = "-",
            avatar = ""
        })
    end
    
    -- Display top 3 winners
    local positions = {
        {x = leaderboard:GetWide()/2 - 80, y = 20, size = 160, medal = "1", color = Color(255, 215, 0)},
        {x = leaderboard:GetWide()/2 - 240, y = 60, size = 120, medal = "2", color = Color(192, 192, 192)},
        {x = leaderboard:GetWide()/2 + 120, y = 60, size = 120, medal = "3", color = Color(205, 127, 50)}
    }
    
    for i = 1, 3 do
        local pos = positions[i]
        local winner = topWinners[i]
        
        if winner then
            local panel = vgui.Create("DPanel", leaderboard)
            panel:SetPos(pos.x, pos.y)
            panel:SetSize(pos.size, pos.size + 60)
            panel.Paint = function(self, w, h)
                -- Avatar background
                draw.RoundedBox(pos.size/2, 0, 0, pos.size, pos.size, pos.color)
                draw.RoundedBox(pos.size/2 - 2, 2, 2, pos.size - 4, pos.size - 4, Colors.CardBg)
                
                -- Medal
                draw.SimpleText(pos.medal, "LotteryFont_Large", w/2, 20, pos.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                
                -- Name and value
                draw.SimpleText(winner.name, "LotteryFont_Medium", w/2, pos.size + 20, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(winner.value, "LotteryFont_Medium", w/2, pos.size + 40, pos.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            
            -- Avatar (would normally use player avatars)
            local avatar = vgui.Create("DPanel", panel)
            avatar:SetPos(pos.size/2 - 30, pos.size/2 - 30)
            avatar:SetSize(60, 60)
            avatar.Paint = function(self, w, h)
                draw.RoundedBox(30, 0, 0, w, h, pos.color)
                draw.SimpleText(string.sub(winner.name, 1, 1), "LotteryFont_Large", w/2, h/2, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end
    
    -- Rest of the leaderboard
    local listPanel = vgui.Create("DPanel", leaderboard)
    listPanel:SetPos(50, 240)
    listPanel:SetSize(leaderboard:GetWide() - 100, leaderboard:GetTall() - 250)
    listPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
    end
    
    local list = vgui.Create("DListView", listPanel)
    list:SetPos(10, 10)
    list:SetSize(listPanel:GetWide() - 20, listPanel:GetTall() - 20)
    list:SetMultiSelect(false)
    list:AddColumn("Rank")
    list:AddColumn("Player")
    
    if self.LeaderboardTab == "wins" then
        list:AddColumn("Wins")
        list:AddColumn("Win Rate")
        
        -- Add actual data
        if leaderboardData and #leaderboardData > 0 then
            for i = 4, math.min(20, #leaderboardData) do
                local entry = leaderboardData[i]
                local winRate = "0%"
                
                if entry.times_participated and entry.times_participated > 0 then
                    winRate = math.Round((entry.times_won or 0) / entry.times_participated * 100, 1) .. "%"
                end
                
                list:AddLine(i, entry.name or "Unknown", entry.times_won or 0, winRate)
            end
        end
    elseif self.LeaderboardTab == "money" then
        list:AddColumn("Total Winnings")
        list:AddColumn("Biggest Win")
        
        -- Add actual data
        if leaderboardData and #leaderboardData > 0 then
            for i = 4, math.min(20, #leaderboardData) do
                local entry = leaderboardData[i]
                local totalWinnings = DarkRP and DarkRP.formatMoney(entry.total_winnings or 0) or "$" .. (entry.total_winnings or 0)
                local biggestWin = DarkRP and DarkRP.formatMoney(entry.biggest_win or 0) or "$" .. (entry.biggest_win or 0)
                
                list:AddLine(i, entry.name or "Unknown", totalWinnings, biggestWin)
            end
        end
    elseif self.LeaderboardTab == "tickets" then
        list:AddColumn("Tickets Purchased")
        list:AddColumn("Money Spent")
        
        -- Add actual data
        if leaderboardData and #leaderboardData > 0 then
            for i = 4, math.min(20, #leaderboardData) do
                local entry = leaderboardData[i]
                local tickets = entry.times_participated or 0
                local spent = DarkRP and DarkRP.formatMoney(entry.total_spent or 0) or "$" .. (entry.total_spent or 0)
                
                list:AddLine(i, entry.name or "Unknown", tickets, spent)
            end
        end
    end
    
    -- Add refresh button
    local refreshBtn = vgui.Create("DButton", leaderboard)
    refreshBtn:SetPos(leaderboard:GetWide() - 120, -40)
    refreshBtn:SetSize(100, 30)
    refreshBtn:SetText("Refresh")
    refreshBtn.DoClick = function()
        LOTTERY.Client:RequestLeaderboard(self.LeaderboardTab)
        
        notification.AddLegacy("Refreshing leaderboard data...", NOTIFY_GENERIC, 2)
        
        timer.Simple(0.5, function()
            self:RefreshLeaderboardContent()
        end)
    end
end

-- Calendar Tab
function LotteryUI:CreateCalendarTab()
    local panel = self.ContentPanel
    
    -- Header
    local headerPanel = vgui.Create("DPanel", panel)
    headerPanel:SetPos(20, 20)
    headerPanel:SetSize(panel:GetWide() - 40, 60)
    headerPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Lottery Calendar", "LotteryFont_Medium", 20, h/2, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Upcoming lottery draws and schedule", "LotteryFont_Small", 200, h/2, Colors.TextSecondary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Request calendar data if needed
    if not Lottery.ScheduledLotteries then
        LOTTERY.Client:RequestCalendar()
    end
    
    -- Upcoming draws list
    local upcomingPanel = vgui.Create("DPanel", panel)
    upcomingPanel:SetPos(20, 90)
    upcomingPanel:SetSize(panel:GetWide() - 40, 200)
    upcomingPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Upcoming Draws", "LotteryFont_Medium", 20, 20, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    local upcomingList = vgui.Create("DListView", upcomingPanel)
    upcomingList:SetPos(20, 50)
    upcomingList:SetSize(upcomingPanel:GetWide() - 40, upcomingPanel:GetTall() - 70)
    upcomingList:SetMultiSelect(false)
    upcomingList:AddColumn("Date")
    upcomingList:AddColumn("Time")
    upcomingList:AddColumn("Lottery")
    upcomingList:AddColumn("Prize Pool")
    
    -- Get scheduled lotteries
    local scheduled = self:GetScheduledLotteries()
    if scheduled and #scheduled > 0 then
        -- Sort by time until start
        table.sort(scheduled, function(a, b)
            return (a.time_until or 0) < (b.time_until or 0)
        end)
        
        for _, lottery in ipairs(scheduled) do
            local date = os.date("%b %d", lottery.start_time or os.time())
            local time = os.date("%H:%M", lottery.start_time or os.time())
            local prize = DarkRP and DarkRP.formatMoney(lottery.prize or 0) or "$" .. (lottery.prize or 0)
            
            upcomingList:AddLine(
                date,
                time,
                lottery.name or "Unknown",
                prize
            )
        end
    else
        upcomingList:AddLine("--", "--", "No upcoming draws", "--")
    end
    
    -- Weekly schedule
    local schedulePanel = vgui.Create("DPanel", panel)
    schedulePanel:SetPos(20, 300)
    schedulePanel:SetSize(panel:GetWide() - 40, panel:GetTall() - 320)
    schedulePanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Weekly Schedule", "LotteryFont_Medium", 20, 20, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Create weekly schedule grid
    local days = {"Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"}
    local dayWidth = (schedulePanel:GetWide() - 40) / 7
    
    -- Day headers
    for i, day in ipairs(days) do
        local dayLabel = vgui.Create("DLabel", schedulePanel)
        dayLabel:SetPos(20 + (i-1) * dayWidth, 50)
        dayLabel:SetSize(dayWidth, 30)
        dayLabel:SetText(day)
        dayLabel:SetFont("LotteryFont_Medium")
        dayLabel:SetTextColor(Colors.TextPrimary)
        dayLabel:SetContentAlignment(5) -- Center
    end
    
    -- Create schedule grid
    local scheduleGrid = vgui.Create("DPanel", schedulePanel)
    scheduleGrid:SetPos(20, 90)
    scheduleGrid:SetSize(schedulePanel:GetWide() - 40, schedulePanel:GetTall() - 110)
    scheduleGrid.Paint = function() end
    
    -- Get lottery types for schedule
    local lotteryTypes = {}
    if LOTTERY and LOTTERY.Types then
        for type_id, config in pairs(LOTTERY.Types) do
            table.insert(lotteryTypes, {
                id = type_id,
                name = config.name,
                interval = config.interval,
                color = config.color
            })
        end
    end
    
    -- Create schedule entries
    local currentTime = os.time()
    local daySeconds = 86400 -- Seconds in a day
    
    -- Create a map of lottery schedules by day
    local scheduleByDay = {}
    for i = 1, 7 do
        scheduleByDay[i] = {}
    end
    
    -- Populate schedule based on lottery intervals
    for _, lottery in ipairs(lotteryTypes) do
        if lottery.interval then
            -- Calculate which days this lottery runs on
            local interval = lottery.interval
            
            if interval <= daySeconds then
                -- Daily or more frequent
                for day = 1, 7 do
                    table.insert(scheduleByDay[day], lottery)
                end
            elseif interval <= daySeconds * 7 then
                -- Weekly
                local dayOfWeek = tonumber(os.date("%w", currentTime)) + 1
                table.insert(scheduleByDay[dayOfWeek], lottery)
            elseif interval <= daySeconds * 14 then
                -- Bi-weekly
                local dayOfWeek = tonumber(os.date("%w", currentTime)) + 1
                table.insert(scheduleByDay[dayOfWeek], lottery)
                
                -- Also add to the same day next week
                local nextWeek = dayOfWeek + 7
                if nextWeek > 7 then nextWeek = nextWeek - 7 end
                table.insert(scheduleByDay[nextWeek], lottery)
            end
        end
    end
    
    -- Draw schedule entries
    for day = 1, 7 do
        local entries = scheduleByDay[day]
        local x = (day - 1) * dayWidth
        
        for i, lottery in ipairs(entries) do
            local y = (i - 1) * 40
            
            local entryPanel = vgui.Create("DPanel", scheduleGrid)
            entryPanel:SetPos(x, y)
            entryPanel:SetSize(dayWidth - 10, 35)
            entryPanel.Paint = function(self, w, h)
                local color = lottery.color or Colors.Primary
                draw.RoundedBox(4, 0, 0, w, h, Color(color.r, color.g, color.b, 50))
                draw.RoundedBox(4, 1, 1, w-2, h-2, Colors.CardBg)
                draw.SimpleText(lottery.name, "LotteryFont_Small", w/2, h/2, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            
            -- Show lottery details on hover
            entryPanel.OnCursorEntered = function(self)
                self.Paint = function(self, w, h)
                    local color = lottery.color or Colors.Primary
                    draw.RoundedBox(4, 0, 0, w, h, color)
                    draw.SimpleText(lottery.name, "LotteryFont_Small", w/2, h/2, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
            
            entryPanel.OnCursorExited = function(self)
                self.Paint = function(self, w, h)
                    local color = lottery.color or Colors.Primary
                    draw.RoundedBox(4, 0, 0, w, h, Color(color.r, color.g, color.b, 50))
                    draw.RoundedBox(4, 1, 1, w-2, h-2, Colors.CardBg)
                    draw.SimpleText(lottery.name, "LotteryFont_Small", w/2, h/2, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
            
            -- Click to view details
            entryPanel.OnMousePressed = function()
                local menu = DermaMenu()
                menu:AddOption("View Details", function()
                    self:ShowLotteryInfo(lottery.id)
                end)
                
                if LOTTERY.Admin and LOTTERY.Admin:IsAdmin(LocalPlayer()) then
                    menu:AddOption("Start Now", function()
                        net.Start("lottery_admin_action")
                        net.WriteString("start_lottery")
                        net.WriteTable({type = lottery.id})
                        net.SendToServer()
                    end)
                end
                
                menu:Open()
            end
        end
    end
    
    -- Add refresh button
    local refreshBtn = vgui.Create("DButton", panel)
    refreshBtn:SetPos(panel:GetWide() - 120, 20)
    refreshBtn:SetSize(100, 30)
    refreshBtn:SetText("Refresh")
    refreshBtn.DoClick = function()
        LOTTERY.Client:RequestCalendar()
        
        notification.AddLegacy("Refreshing calendar data...", NOTIFY_GENERIC, 2)
        
        timer.Simple(0.5, function()
            self:RefreshContent()
        end)
    end
end

-- Settings Tab
function LotteryUI:CreateSettingsTab()
    local panel = self.ContentPanel
    
    -- Header
    local headerPanel = vgui.Create("DPanel", panel)
    headerPanel:SetPos(20, 20)
    headerPanel:SetSize(panel:GetWide() - 40, 60)
    headerPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Settings", "LotteryFont_Medium", 20, h/2, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Configure lottery system preferences", "LotteryFont_Small", 200, h/2, Colors.TextSecondary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Settings container
    local settingsContainer = vgui.Create("DScrollPanel", panel)
    settingsContainer:SetPos(20, 90)
    settingsContainer:SetSize(panel:GetWide() - 40, panel:GetTall() - 110)
    
    -- Settings categories
    local categories = {
        {
            name = "Interface Settings",
            settings = {
                {type = "checkbox", name = "Enable Sound Effects", var = "SoundEnabled", default = true},
                {type = "checkbox", name = "Show Notifications", var = "ShowNotifications", default = true}
            }
        },
        {
            name = "Notification Settings",
            settings = {
                {type = "checkbox", name = "Draw Notifications", var = "DrawNotifications", default = true},
                {type = "checkbox", name = "Draw Winners", var = "DrawWinnerNotifications", default = true},
                {type = "checkbox", name = "New Lotteries", var = "NewLotteryNotifications", default = true},
                {type = "checkbox", name = "Ticket Purchase Confirmations", var = "TicketConfirmations", default = true}
            }
        }
    }
    
    -- Add admin settings if player is admin
    if LOTTERY.Admin and LOTTERY.Admin:IsAdmin(LocalPlayer()) then
        table.insert(categories, {
            name = "Admin Settings",
            settings = {
                {type = "checkbox", name = "Auto-Start Lotteries", var = "AutoStartLotteries", default = true},
                {type = "checkbox", name = "Log Admin Actions", var = "LogAdminActions", default = true},
                {type = "slider", name = "Default Prize Multiplier", var = "PrizeMultiplier", min = 0.5, max = 2, default = 1}
            }
        })
    end
    
    local yOffset = 10
    
    for _, category in ipairs(categories) do
        -- Category header
        local categoryPanel = vgui.Create("DPanel", settingsContainer)
        categoryPanel:SetPos(10, yOffset)
        categoryPanel:SetSize(settingsContainer:GetWide() - 20, 40)
        categoryPanel.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
            draw.SimpleText(category.name, "LotteryFont_Medium", 15, h/2, Colors.Primary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        yOffset = yOffset + 50
        
        -- Settings
        for _, setting in ipairs(category.settings) do
            local settingHeight = 40
            
            local settingPanel = vgui.Create("DPanel", settingsContainer)
            settingPanel:SetPos(10, yOffset)
            settingPanel:SetSize(settingsContainer:GetWide() - 20, settingHeight)
            settingPanel.Paint = function(self, w, h)
                draw.RoundedBox(6, 0, 0, w, h, Colors.Background)
                draw.SimpleText(setting.name, "LotteryFont_Small", 15, h/2, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            
            -- Create appropriate control based on setting type
            if setting.type == "checkbox" then
                local checkbox = vgui.Create("DCheckBox", settingPanel)
                checkbox:SetPos(settingPanel:GetWide() - 40, 12)
                checkbox:SetValue(LotteryUI[setting.var] or setting.default)
                checkbox.OnChange = function(self, val)
                    LotteryUI[setting.var] = val
                    
                    -- Save to cookie
                    cookie.Set("lottery_" .. setting.var, val and "1" or "0")
                end
            
            elseif setting.type == "slider" then
                local slider = vgui.Create("DNumSlider", settingPanel)
                slider:SetPos(settingPanel:GetWide() / 2, 0)
                slider:SetSize(settingPanel:GetWide() / 2 - 20, settingHeight)
                slider:SetMin(setting.min)
                slider:SetMax(setting.max)
                slider:SetValue(LotteryUI[setting.var] or setting.default)
                slider:SetDecimals(1)
                slider.OnValueChanged = function(self, val)
                    LotteryUI[setting.var] = val
                    
                    -- Save to cookie
                    cookie.Set("lottery_" .. setting.var, tostring(val))
                end
            
            elseif setting.type == "dropdown" then
                local dropdown = vgui.Create("DComboBox", settingPanel)
                dropdown:SetPos(settingPanel:GetWide() - 200, 5)
                dropdown:SetSize(180, 30)
                dropdown:SetValue(setting.options[LotteryUI[setting.var]] or setting.options[setting.default])
                
                for value, text in pairs(setting.options) do
                    dropdown:AddChoice(text, value)
                end
                
                dropdown.OnSelect = function(self, index, text, data)
                    LotteryUI[setting.var] = data
                    
                    -- Save to cookie
                    cookie.Set("lottery_" .. setting.var, data)
                end
            end
            
            yOffset = yOffset + settingHeight + 10
        end
        
        yOffset = yOffset + 20
    end
    
    -- Save button
    local saveBtn = CreateModernButton(settingsContainer, "Save Settings", settingsContainer:GetWide() - 150, yOffset, 140, 40, function()
        self:SaveSettings()
    end, {
        backgroundColor = Colors.Success
    })
    
    yOffset = yOffset + 60
    
    -- Reset button
    local resetBtn = CreateModernButton(settingsContainer, "Reset to Defaults", settingsContainer:GetWide() - 150, yOffset, 140, 40, function()
        self:ResetSettings()
    end, {
        backgroundColor = Colors.Danger
    })
end

-- Action functions
function LotteryUI:JoinLottery(lotteryId)
    if net then
        net.Start("Lottery_JoinLottery")
        net.WriteString(lotteryId)
        net.SendToServer()
        
        notification.AddLegacy("Joining lottery: " .. lotteryId, NOTIFY_GENERIC, 3)
    end
end

function LotteryUI:ShowLotteryInfo(lotteryId)
    -- Find lottery data
    local lotteryData = nil
    
    if LOTTERY and LOTTERY.State and LOTTERY.State.active_lotteries then
        lotteryData = LOTTERY.State.active_lotteries[lotteryId]
    end
    
    if not lotteryData then
        notification.AddLegacy("Lottery information not available", NOTIFY_ERROR, 3)
        return
    end
    
    -- Create info panel
    local infoFrame = vgui.Create("DFrame")
    infoFrame:SetSize(500, 400)
    infoFrame:Center()
    infoFrame:SetTitle("Lottery Information")
    infoFrame:MakePopup()
    
    local config = LOTTERY.Types[lotteryId] or {}
    
    -- Create scrollable content
    local scroll = vgui.Create("DScrollPanel", infoFrame)
    scroll:Dock(FILL)
    scroll:DockMargin(10, 10, 10, 10)
    
    local infoList = vgui.Create("DListLayout", scroll)
    infoList:Dock(FILL)
    
    -- Add lottery details
    local addInfoRow = function(title, value)
        local panel = vgui.Create("DPanel", infoList)
        panel:SetTall(30)
        panel:Dock(TOP)
        panel:DockMargin(0, 0, 0, 5)
        panel.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Colors.CardBg)
            draw.SimpleText(title, "LotteryFont_Small", 10, h/2, Colors.TextSecondary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(value, "LotteryFont_Small", w - 10, h/2, Colors.TextPrimary, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    
    addInfoRow("Name", config.name or lotteryId)
    addInfoRow("Type", lotteryId)
    addInfoRow("Status", lotteryData.enabled ~= false and "Enabled" or "Disabled")
    addInfoRow("Prize Pool", DarkRP and DarkRP.formatMoney(lotteryData.prize_pool or 0) or "$" .. (lotteryData.prize_pool or 0))
    addInfoRow("Entry Cost", DarkRP and DarkRP.formatMoney(config.entry_cost or 0) or "$" .. (config.entry_cost or 0))
    addInfoRow("Participants", #(lotteryData.participants or {}))
    addInfoRow("Max Entries Per Player", config.max_entries_per_player or 0)
    addInfoRow("Minimum Players", config.min_players or 0)
    
    local timeLeft = lotteryData.end_time and (lotteryData.end_time - CurTime()) or 0
    addInfoRow("Time Remaining", Lottery.FormatTime(timeLeft))
    
    -- Participants list
    local participantsLabel = vgui.Create("DLabel", infoList)
    participantsLabel:SetText("Participants:")
    participantsLabel:SetFont("LotteryFont_Medium")
    participantsLabel:SetTextColor(Colors.TextPrimary)
    participantsLabel:Dock(TOP)
    participantsLabel:DockMargin(0, 10, 0, 5)
    participantsLabel:SetTall(25)
    
    local participantsList = vgui.Create("DListView", infoList)
    participantsList:Dock(TOP)
    participantsList:SetTall(150)
    participantsList:AddColumn("Player")
    participantsList:AddColumn("Entries")
    
    -- Add participants
    if lotteryData.participants then
        for _, participant in pairs(lotteryData.participants) do
            if IsValid(participant) then
                local entries = lotteryData.entries and lotteryData.entries[participant:SteamID()] or 1
                participantsList:AddLine(participant:Name(), entries)
            end
        end
    end
end

function LotteryUI:ToggleLottery(lotteryId, enabled)
    if net then
        net.Start("lottery_toggle")
        net.WriteString(lotteryId)
        net.WriteBool(enabled)
        net.SendToServer()
        
        local status = enabled and "enabled" or "disabled"
        notification.AddLegacy("Lottery " .. lotteryId .. " " .. status, NOTIFY_GENERIC, 3)
        
        -- Refresh the UI
        timer.Simple(0.5, function()
            self:RefreshLotteries()
        end)
    end
end

function LotteryUI:CreateNewLottery()
    -- Create new lottery dialog with Zone Creator theme
    local frame = vgui.Create("DFrame")
    frame:SetSize(600, 500)
    frame:Center()
    frame:SetTitle("")
    frame:MakePopup()
    frame:SetDraggable(true)
    frame:ShowCloseButton(false)
    
    -- Frame styling
    frame.Paint = function(self, w, h)
        -- Background
        draw.RoundedBox(6, 0, 0, w, h, Colors.Background)
        
        -- Header
        draw.RoundedBox(6, 0, 0, w, 50, Colors.CardBg)
        draw.SimpleText("Create New Lottery", "LotteryFont_Large", 20, 25, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Border
        surface.SetDrawColor(Colors.Border)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end
    
    -- Close button
    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetSize(30, 30)
    closeBtn:SetPos(frame:GetWide() - 40, 10)
    closeBtn:SetText("")
    closeBtn.Paint = function(self, w, h)
        draw.RoundedBox(15, 0, 0, w, h, Colors.Danger)
        draw.SimpleText("✕", "LotteryFont_Medium", w/2, h/2, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function()
        frame:Close()
    end
    
    -- Main content area
    local content = vgui.Create("DPanel", frame)
    content:SetPos(20, 60)
    content:SetSize(frame:GetWide() - 40, frame:GetTall() - 80)
    content.Paint = function() end
    
    -- Left side - form inputs
    local formPanel = vgui.Create("DPanel", content)
    formPanel:SetPos(0, 0)
    formPanel:SetSize(content:GetWide() / 2 - 10, content:GetTall())
    formPanel.Paint = function() end
    
    -- Right side - preview
    local previewPanel = vgui.Create("DPanel", content)
    previewPanel:SetPos(content:GetWide() / 2 + 10, 0)
    previewPanel:SetSize(content:GetWide() / 2 - 10, content:GetTall())
    previewPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Preview", "LotteryFont_Medium", w/2, 20, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Form fields
    local fields = {
        {
            id = "type",
            label = "Lottery ID",
            placeholder = "Enter unique ID (e.g. 'special_event')",
            tooltip = "A unique identifier for this lottery type",
            type = "text"
        },
        {
            id = "name",
            label = "Display Name",
            placeholder = "Enter display name (e.g. 'Special Event')",
            tooltip = "The name shown to players",
            type = "text"
        },
        {
            id = "duration",
            label = "Active Duration",
            placeholder = "How long players can enter (in seconds)",
            tooltip = "How long the lottery will be open for entries",
            type = "number",
            default = 3600,
            min = 60,
            timeDisplay = true
        },
        {
            id = "interval",
            label = "Repeat Interval",
            placeholder = "Time between lottery starts (in seconds)",
            tooltip = "How often this lottery will run",
            type = "number",
            default = 86400,
            min = 300,
            timeDisplay = true
        },
        {
            id = "cost",
            label = "Entry Cost",
            placeholder = "Cost per ticket",
            tooltip = "How much each ticket costs",
            type = "number",
            default = 1000,
            min = 1,
            moneyDisplay = true
        },
        {
            id = "prize",
            label = "Base Prize",
            placeholder = "Starting prize pool",
            tooltip = "The minimum prize pool",
            type = "number",
            default = 10000,
            min = 100,
            moneyDisplay = true
        },
        {
            id = "min_players",
            label = "Minimum Players",
            placeholder = "Minimum players required",
            tooltip = "Lottery won't start without this many players",
            type = "number",
            default = 2,
            min = 1
        },
        {
            id = "max_entries",
            label = "Max Entries Per Player",
            placeholder = "Maximum tickets per player",
            tooltip = "How many tickets each player can buy",
            type = "number",
            default = 5,
            min = 1
        },
        {
            id = "vip_only",
            label = "VIP Only",
            tooltip = "Only VIP players can join this lottery",
            type = "checkbox",
            default = false
        }
    }
    
    -- Create form fields
    local fieldValues = {}
    local yOffset = 0
    local fieldHeight = 60
    
    for i, field in ipairs(fields) do
        -- Field container
        local fieldPanel = vgui.Create("DPanel", formPanel)
        fieldPanel:SetPos(0, yOffset)
        fieldPanel:SetSize(formPanel:GetWide(), fieldHeight)
        fieldPanel.Paint = function(self, w, h)
            -- Label
            draw.SimpleText(field.label, "LotteryFont_Medium", 0, 15, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        -- Initialize default value
        fieldValues[field.id] = field.default
        
        -- Create appropriate input control
        if field.type == "text" or field.type == "number" then
            local input = vgui.Create("DTextEntry", fieldPanel)
            input:SetPos(0, 30)
            input:SetSize(formPanel:GetWide(), 25)
            input:SetPlaceholderText(field.placeholder)
            
            if field.type == "number" then
                input:SetNumeric(true)
                if field.default then
                    input:SetValue(field.default)
                end
            end
            
            input.OnChange = function(self)
                local value = self:GetValue()
                if field.type == "number" then
                    value = tonumber(value) or 0
                    if field.min and value < field.min then
                        value = field.min
                        self:SetValue(value)
                    end
                end
                
                fieldValues[field.id] = value
                UpdatePreview()
            end
            
            -- Add tooltip
            if field.tooltip then
                input:SetTooltip(field.tooltip)
            end
        elseif field.type == "checkbox" then
            local checkbox = vgui.Create("DCheckBoxLabel", fieldPanel)
            checkbox:SetPos(0, 30)
            checkbox:SetText("")
            checkbox:SetValue(field.default or false)
            
            checkbox.OnChange = function(self, val)
                fieldValues[field.id] = val
                UpdatePreview()
            end
            
            -- Add tooltip
            if field.tooltip then
                checkbox:SetTooltip(field.tooltip)
            end
        end
        
        yOffset = yOffset + fieldHeight
    end
    
    -- Preview card
    local previewCard = vgui.Create("DPanel", previewPanel)
    previewCard:SetPos(20, 50)
    previewCard:SetSize(previewPanel:GetWide() - 40, 200)
    
    -- Update preview function
    function UpdatePreview()
        previewCard.Paint = function(self, w, h)
            -- Card background
            draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
            
            -- Border
            surface.SetDrawColor(Colors.Border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            
            -- Title
            local name = fieldValues["name"] or "New Lottery"
            draw.SimpleText(name, "LotteryFont_Medium", 15, 15, Colors.TextPrimary)
            
            -- Status indicator
            local statusColor = Colors.Success
            local statusText = "Enabled"
            
            draw.RoundedBox(4, w - 85, 15, 70, 25, statusColor)
            draw.SimpleText(statusText, "LotteryFont_Small", w - 50, 27, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            
            -- Details
            local cost = fieldValues["cost"] or 1000
            local prize = fieldValues["prize"] or 10000
            local duration = fieldValues["duration"] or 3600
            local interval = fieldValues["interval"] or 86400
            
            local costText = DarkRP and DarkRP.formatMoney(cost) or "$" .. cost
            local prizeText = DarkRP and DarkRP.formatMoney(prize) or "$" .. prize
            
            -- Format time values
            local function FormatTime(seconds)
                if seconds >= 86400 then
                    return math.floor(seconds / 86400) .. " days"
                elseif seconds >= 3600 then
                    return math.floor(seconds / 3600) .. " hours"
                elseif seconds >= 60 then
                    return math.floor(seconds / 60) .. " minutes"
                else
                    return seconds .. " seconds"
                end
            end
            
            draw.SimpleText("Entry: " .. costText, "LotteryFont_Small", 15, 50, Colors.TextSecondary)
            draw.SimpleText("Prize: " .. prizeText, "LotteryFont_Medium", 15, 75, Colors.Primary)
            draw.SimpleText("Duration: " .. FormatTime(duration), "LotteryFont_Small", 15, 100, Colors.TextSecondary)
            draw.SimpleText("Repeats every: " .. FormatTime(interval), "LotteryFont_Small", 15, 125, Colors.TextSecondary)
            
            -- VIP indicator
            if fieldValues["vip_only"] then
                draw.RoundedBox(4, 10, h - 40, w - 20, 30, Color(138, 43, 226))
                draw.SimpleText("VIP Only", "LotteryFont_Small", w/2, h - 25, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end
    
    -- Initialize preview
    UpdatePreview()
    
    -- Color picker for lottery
    local colorLabel = vgui.Create("DLabel", previewPanel)
    colorLabel:SetPos(20, 270)
    colorLabel:SetText("Lottery Color:")
    colorLabel:SetFont("LotteryFont_Medium")
    colorLabel:SetTextColor(Colors.TextPrimary)
    
    local colorMixer = vgui.Create("DColorMixer", previewPanel)
    colorMixer:SetPos(20, 300)
    colorMixer:SetSize(previewPanel:GetWide() - 40, 100)
    colorMixer:SetPalette(true)
    colorMixer:SetAlphaBar(false)
    colorMixer:SetWangs(true)
    colorMixer:SetColor(Color(52, 152, 219))
    
    -- Create button
    local createBtn = vgui.Create("DButton", frame)
    createBtn:SetPos(frame:GetWide() - 120, frame:GetTall() - 50)
    createBtn:SetSize(100, 40)
    createBtn:SetText("Create")
    createBtn.Paint = function(self, w, h)
        local bgColor = self:IsHovered() and Color(46, 204, 113) or Color(39, 174, 96)
        draw.RoundedBox(6, 0, 0, w, h, bgColor)
        draw.SimpleText("CREATE", "LotteryFont_Medium", w/2, h/2, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    createBtn.DoClick = function()
        -- Validate inputs
        local lotteryType = fieldValues["type"]
        local name = fieldValues["name"]
        local duration = tonumber(fieldValues["duration"])
        local interval = tonumber(fieldValues["interval"])
        local cost = tonumber(fieldValues["cost"])
        local prize = tonumber(fieldValues["prize"])
        local min_players = tonumber(fieldValues["min_players"])
        local max_entries = tonumber(fieldValues["max_entries"])
        local vip_only = fieldValues["vip_only"]
        local color = colorMixer:GetColor()
        
        -- Validation
        if not lotteryType or lotteryType == "" then
            notification.AddLegacy("Please enter a lottery ID", NOTIFY_ERROR, 3)
            return
        end
        
        if not name or name == "" then
            notification.AddLegacy("Please enter a display name", NOTIFY_ERROR, 3)
            return
        end
        
        if not duration or duration < 60 then
            notification.AddLegacy("Duration must be at least 60 seconds", NOTIFY_ERROR, 3)
            return
        end
        
        if not interval or interval < duration then
            notification.AddLegacy("Interval must be greater than duration", NOTIFY_ERROR, 3)
            return
        end
        
        if not cost or cost < 1 then
            notification.AddLegacy("Entry cost must be at least 1", NOTIFY_ERROR, 3)
            return
        end
        
        if not prize or prize < cost then
            notification.AddLegacy("Base prize must be at least equal to entry cost", NOTIFY_ERROR, 3)
            return
        end
        
        -- Send to server
        net.Start("lottery_create")
        net.WriteString(lotteryType)
        net.WriteString(name)
        net.WriteUInt(duration, 32)
        net.WriteUInt(interval, 32)
        net.WriteUInt(cost, 32)
        net.WriteUInt(prize, 32)
        net.WriteUInt(min_players, 16)
        net.WriteUInt(max_entries, 16)
        net.WriteBool(vip_only)
        net.WriteColor(color)
        net.SendToServer()
        
        frame:Close()
        notification.AddLegacy("Creating new lottery: " .. name, NOTIFY_GENERIC, 3)
    end
    
    -- Cancel button
    local cancelBtn = vgui.Create("DButton", frame)
    cancelBtn:SetPos(frame:GetWide() - 230, frame:GetTall() - 50)
    cancelBtn:SetSize(100, 40)
    cancelBtn:SetText("Cancel")
    cancelBtn.Paint = function(self, w, h)
        local bgColor = self:IsHovered() and Color(231, 76, 60) or Color(192, 57, 43)
        draw.RoundedBox(6, 0, 0, w, h, bgColor)
        draw.SimpleText("CANCEL", "LotteryFont_Medium", w/2, h/2, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    cancelBtn.DoClick = function()
        frame:Close()
    end
    
    -- Help text
    local helpText = vgui.Create("DLabel", frame)
    helpText:SetPos(20, frame:GetTall() - 50)
    helpText:SetSize(300, 40)
    helpText:SetText("Fill out the form to create a new lottery type")
    helpText:SetFont("LotteryFont_Small")
    helpText:SetTextColor(Colors.TextSecondary)
end


function LotteryUI:SaveSettings()
    -- Save all settings to cookies
    for var, value in pairs(self) do
        if type(value) == "boolean" or type(value) == "number" or type(value) == "string" then
            cookie.Set("lottery_" .. var, tostring(value))
        end
    end
    
    notification.AddLegacy("Settings saved", NOTIFY_GENERIC, 3)
end

-- Reset settings
function LotteryUI:ResetSettings()
    -- Reset to defaults
    self.SoundEnabled = true
    self.ShowNotifications = true
    self.DrawNotifications = true
    self.DrawWinnerNotifications = true
    self.NewLotteryNotifications = true
    self.TicketConfirmations = true
    self.AutoStartLotteries = true
    self.LogAdminActions = true
    self.PrizeMultiplier = 1
    
    -- Clear cookies
    for var, _ in pairs(self) do
        if type(self[var]) == "boolean" or type(self[var]) == "number" or type(self[var]) == "string" then
            cookie.Delete("lottery_" .. var)
        end
    end
    
    notification.AddLegacy("Settings reset to defaults", NOTIFY_GENERIC, 3)
    
    -- Refresh the UI
    self:RefreshContent()
end

-- Load settings from cookies
function LotteryUI:LoadSettings()
    local vars = {
        "SoundEnabled", "ShowNotifications", "DrawNotifications", 
        "DrawWinnerNotifications", "NewLotteryNotifications", "TicketConfirmations",
        "AutoStartLotteries", "LogAdminActions", "PrizeMultiplier"
    }
    
    for _, var in ipairs(vars) do
        local value = cookie.GetString("lottery_" .. var)
        
        if value then
            if value == "true" or value == "1" then
                self[var] = true
            elseif value == "false" or value == "0" then
                self[var] = false
            elseif tonumber(value) then
                self[var] = tonumber(value)
            else
                self[var] = value
            end
        end
    end
end

function LotteryUI:ResetSettings()
    -- This would reset settings to defaults
    LotteryUI.SoundEnabled = true
    LotteryUI.ShowAnimations = true
    LotteryUI.ShowNotifications = true
    LotteryUI.UIScale = 1
    LotteryUI.DrawNotifications = true
    LotteryUI.NewLotteryNotifications = true
    LotteryUI.TicketConfirmations = true
    LotteryUI.Theme = "dark"
    LotteryUI.CardStyle = "modern"
    LotteryUI.AnimationSpeed = 1
    
    notification.AddLegacy("Settings reset to defaults", NOTIFY_GENERIC, 3)
    
    -- Refresh the UI
    self:RefreshContent()
end

function LotteryUI:Close()
    if IsValid(self.Frame) then
        CreateAnimation(self.Frame, "BackgroundAlpha", 0, 0.3)
        timer.Simple(0.3, function()
            if IsValid(self.Frame) then
                self.Frame:Remove()
            end
        end)
    end
    self.IsOpen = false
end

-- Compatibility functions for cl_lottery.lua
function LotteryUI:Open()
    self:Create()
end

function LotteryUI:Toggle()
    if self.IsOpen and IsValid(self.Frame) then
        self:Close()
    else
        self:Create()
    end
end

function LotteryUI:IsVisible()
    return self.IsOpen and IsValid(self.Frame)
end

function LotteryUI:ShowNotification(type, data)
    if not self.ShowNotifications then return end
    
    local message = ""
    local notifyType = NOTIFY_GENERIC
    
    if type == "upcoming" then
        message = data.name .. " lottery starting in " .. Lottery.FormatTime(data.time_left)
    elseif type == "started" then
        message = data.name .. " lottery has started!"
        notifyType = NOTIFY_HINT
    elseif type == "joined" then
        message = "You joined the " .. data.name .. " lottery"
        notifyType = NOTIFY_HINT
    elseif type == "winner" then
        message = "Congratulations! You won " .. DarkRP.formatMoney(data.prize) .. " in the " .. data.name .. " lottery!"
        notifyType = NOTIFY_HINT
    elseif type == "error" then
        message = data.message or "An error occurred"
        notifyType = NOTIFY_ERROR
    end
    
    notification.AddLegacy(message, notifyType, 5)
    
    if self.SoundEnabled then
        surface.PlaySound("ui/buttonclick.wav")
    end
end

-- Fonts
surface.CreateFont("LotteryFont_Small", {
    font = "Roboto",
    size = 16,
    weight = 400,
    antialias = true
})

surface.CreateFont("LotteryFont_Medium", {
    font = "Roboto",
    size = 20,
    weight = 500,
    antialias = true
})

surface.CreateFont("LotteryFont_Large", {
    font = "Roboto",
    size = 28,
    weight = 700,
    antialias = true
})

surface.CreateFont("LotteryFont_Icons", {
    font = "Roboto",
    size = 24,
    weight = 400,
    antialias = true
})

-- Animation and update hook
hook.Add("Think", "LotteryUI_UpdateAnimations", function()
    UpdateAnimations()
end)

-- Initialize global variables
Lottery.CurrentJackpot = Lottery.CurrentJackpot or 0
Lottery.NextDraw = Lottery.NextDraw or 0
Lottery.PlayerTickets = Lottery.PlayerTickets or {}
Lottery.History = Lottery.History or {}
Lottery.Leaderboard = Lottery.Leaderboard or {}

-- Console command to open UI
concommand.Add("lottery_open", function()
    LotteryUI:Open()
end)

-- Chat command hook
hook.Add("OnPlayerChat", "LotteryUI_ChatCommands", function(ply, text, teamChat, isDead)
    if ply == LocalPlayer() then
        local lower = string.lower(text)
        if lower == "!lottery" or lower == "/lottery" then
            LotteryUI:Toggle()
            return true
        end
    end
end)

-- Network message handlers
if net then
    net.Receive("Lottery_ShowNotification", function()
        local type = net.ReadString()
        local data = net.ReadTable()
        
        if LotteryUI and LotteryUI.ShowNotification then
            LotteryUI:ShowNotification(type, data)
        end
    end)
    
    net.Receive("Lottery_UpdateStatus", function()
        local active_lotteries = net.ReadTable()
        local scheduled_lotteries = net.ReadTable()
        local global_stats = net.ReadTable()
        
        -- Update lottery data
        Lottery.ActiveLotteries = active_lotteries
        Lottery.ScheduledLotteries = scheduled_lotteries
        Lottery.GlobalStats = global_stats
        
        -- Refresh UI if it's open
        if LotteryUI and LotteryUI.IsOpen and LotteryUI.RefreshContent then
            LotteryUI:RefreshContent()
        end
    end)
    
    net.Receive("Lottery_JoinLottery", function()
        -- This is just a placeholder for the network message
        -- The actual implementation would be in your server code
    end)
end

print("[LOTTERY] Modern UI System Loaded Successfully!")
