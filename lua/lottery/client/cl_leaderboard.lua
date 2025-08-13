LOTTERY.Leaderboard = LOTTERY.Leaderboard or {}

local PANEL = {}

function PANEL:Init()
    self:SetSize(700, 500)
    self:SetTitle("🏆 Lottery Leaderboards")
    self:Center()
    self:MakePopup()
    self:SetDeleteOnClose(true)
    
    self:CreateLeaderboardTabs()
end

function PANEL:CreateLeaderboardTabs()
    -- Tab container
    self.tabs = vgui.Create("DPropertySheet", self)
    self.tabs:SetPos(10, 30)
    self.tabs:SetSize(680, 440)
    
    -- Create different leaderboard tabs
    self:CreateTab("wins", "🏆 Most Wins")
    self:CreateTab("money", "💰 Biggest Winners")
    self:CreateTab("participation", "🎫 Most Active")
    
    -- Refresh button
    local refresh_btn = vgui.Create("DButton", self)
    refresh_btn:SetPos(580, 475)
    refresh_btn:SetSize(100, 25)
    refresh_btn:SetText("🔄 Refresh")
    refresh_btn.DoClick = function()
        self:RefreshAllTabs()
    end
end

function PANEL:CreateTab(board_type, title)
    local panel = vgui.Create("DPanel")
    panel.Paint = function() end
    
    local scroll = vgui.Create("DScrollPanel", panel)
    scroll:SetPos(5, 5)
    scroll:SetSize(650, 390)
    
    panel.scroll = scroll
    panel.board_type = board_type
    
    self.tabs:AddSheet(title, panel, "icon16/award_star_gold_1.png")
    
    -- Request data for this tab
    self:RequestLeaderboardData(board_type)
end

function PANEL:RequestLeaderboardData(board_type)
    net.Start("Lottery_RequestLeaderboard")
    net.WriteString(board_type)
    net.SendToServer()
end

function PANEL:RefreshAllTabs()
    for _, tab in pairs(self.tabs.Items) do
        if tab.Panel.board_type then
            self:RequestLeaderboardData(tab.Panel.board_type)
        end
    end
end

function PANEL:UpdateLeaderboard(board_type, data)
    -- Find the correct tab
    for _, tab in pairs(self.tabs.Items) do
        if tab.Panel.board_type == board_type then
            self:PopulateLeaderboard(tab.Panel.scroll, data, board_type)
            break
        end
    end
end

function PANEL:PopulateLeaderboard(scroll, data, board_type)
    scroll:Clear()
    
    if not data or #data == 0 then
        local no_data = vgui.Create("DLabel", scroll)
        no_data:SetPos(10, 10)
        no_data:SetSize(630, 50)
        no_data:SetText("No data available")
        no_data:SetFont("DermaLarge")
        no_data:SetContentAlignment(5)
        return
    end
    
    for i, entry in ipairs(data) do
        local panel = vgui.Create("DPanel", scroll)
        panel:SetPos(10, (i-1) * 40 + 10)
        panel:SetSize(630, 35)
        
        panel.Paint = function(s, w, h)
            local rank_color = Color(200, 200, 200)
            if i == 1 then rank_color = Color(255, 215, 0) -- Gold
            elseif i == 2 then rank_color = Color(192, 192, 192) -- Silver
            elseif i == 3 then rank_color = Color(205, 127, 50) -- Bronze
            end
            
            draw.RoundedBox(6, 0, 0, w, h, Color(255, 255, 255, 100))
            
            -- Rank
            draw.SimpleTextOutlined("#" .. i, "DermaDefaultBold", 20, h/2,
                rank_color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,
                1, Color(0, 0, 0))
            
            -- Player name
            draw.SimpleText(entry.name or "Unknown", "DermaDefaultBold", 50, h/2,
                LOTTERY.Config.COLORS.DARK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- Value based on board type
            local value_text = ""
            if board_type == "wins" then
                value_text = (entry.wins or 0) .. " wins"
            elseif board_type == "money" then
                value_text = "$" .. DarkRP.formatMoney(entry.total_winnings or 0)
            elseif board_type == "participation" then
                value_text = (entry.total_entries or 0) .. " entries"
            end
            
            draw.SimpleText(value_text, "DermaDefault", w-20, h/2,
                LOTTERY.Config.COLORS.SUCCESS, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
end

vgui.Register("LotteryLeaderboard", PANEL, "DFrame")

-- Leaderboard management
function LOTTERY.Leaderboard:Initialize()
    self.panel = nil
    print("[Lottery] Leaderboard system initialized!")
end

function LOTTERY.Leaderboard:Toggle()
    if Lottery and Lottery.UI then
        Lottery.UI.CurrentTab = "leaderboard"
        Lottery.UI:Toggle()
    else
        if self.panel and IsValid(self.panel) then
            self.panel:Close()
            self.panel = nil
        else
            self.panel = vgui.Create("LotteryLeaderboard")
        end
    end
end

-- Network receiver
net.Receive("Lottery_SendLeaderboard", function()
    local board_type = net.ReadString()
    local data = net.ReadTable()
    
    if LOTTERY.Leaderboard and LOTTERY.Leaderboard.panel and IsValid(LOTTERY.Leaderboard.panel) then
        LOTTERY.Leaderboard.panel:UpdateLeaderboard(board_type, data)
    end
end)

if Lottery and Lottery.UI then
    -- Connect leaderboard data to new UI
    net.Receive("Lottery_SendLeaderboard", function()
        local board_type = net.ReadString()
        local data = net.ReadTable()
        
        Lottery.Leaderboard = Lottery.Leaderboard or {}
        Lottery.Leaderboard[board_type] = data
        
        -- Update UI if it's open
        if Lottery.UI.IsVisible and Lottery.UI:IsVisible() and Lottery.UI.CurrentTab == "leaderboard" then
            Lottery.UI:RefreshContent()
        end
    end)
end