LOTTERY.Database = LOTTERY.Database or {}

-- Initialize database
function LOTTERY.Database:Initialize()
    if LOTTERY.Config.USE_MYSQL then
        self:InitializeMySQL()
    else
        self:InitializeSQLite()
    end
    
    self:CreateTables()
    print("[Lottery] Database initialized!")
end

function LOTTERY.Database:InitializeSQLite()
    self.db = sql
end

function LOTTERY.Database:InitializeMySQL()
    require("mysqloo")
    
    local config = LOTTERY.Config.MYSQL_CONFIG
    self.db = mysqloo.connect(config.hostname, config.username, config.password, config.database, config.port)
    
    self.db.onConnected = function()
        print("[Lottery] Connected to MySQL database!")
    end
    
    self.db.onConnectionFailed = function(db, err)
        print("[Lottery] MySQL connection failed: " .. err)
        print("[Lottery] Falling back to SQLite...")
        self:InitializeSQLite()
    end
    
    self.db:connect()
end

function LOTTERY.Database:CreateTables()
    local queries = {
        [[CREATE TABLE IF NOT EXISTS lottery_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            lottery_type VARCHAR(50),
            winner_steamid VARCHAR(50),
            winner_name VARCHAR(100),
            prize_amount INTEGER,
            participants INTEGER,
            total_entries INTEGER,
            timestamp INTEGER
        )]],
        
        [[CREATE TABLE IF NOT EXISTS lottery_stats (
            steamid VARCHAR(50) PRIMARY KEY,
            name VARCHAR(100),
            total_winnings INTEGER DEFAULT 0,
            total_spent INTEGER DEFAULT 0,
            times_won INTEGER DEFAULT 0,
            times_participated INTEGER DEFAULT 0,
            biggest_win INTEGER DEFAULT 0,
            last_updated INTEGER
        )]],
        
        [[CREATE TABLE IF NOT EXISTS lottery_entries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            lottery_id INTEGER,
            steamid VARCHAR(50),
            name VARCHAR(100),
            entries INTEGER DEFAULT 1,
            timestamp INTEGER
        )]]
    }
    
    for _, query in pairs(queries) do
        if LOTTERY.Config.USE_MYSQL and self.db ~= sql then
            local q = self.db:query(query)
            q:start()
        else
            sql.Query(query)
        end
    end
end

-- Save lottery result
function LOTTERY.Database:SaveLotteryResult(lottery_type, winner, prize, participants, total_entries)
    local steamid = winner:SteamID()
    local name = winner:Name()
    local timestamp = os.time()
    
    -- Save to history
    local historyQuery = string.format([[
        INSERT INTO lottery_history (lottery_type, winner_steamid, winner_name, prize_amount, participants, total_entries, timestamp)
        VALUES ('%s', '%s', '%s', %d, %d, %d, %d)
    ]], lottery_type, steamid, sql.SQLStr(name, true), prize, participants, total_entries, timestamp)
    
    -- Update winner stats
    local statsQuery = string.format([[
        INSERT OR REPLACE INTO lottery_stats 
        (steamid, name, total_winnings, total_spent, times_won, times_participated, biggest_win, last_updated)
        VALUES (
            '%s', '%s',
            COALESCE((SELECT total_winnings FROM lottery_stats WHERE steamid = '%s'), 0) + %d,
            COALESCE((SELECT total_spent FROM lottery_stats WHERE steamid = '%s'), 0),
            COALESCE((SELECT times_won FROM lottery_stats WHERE steamid = '%s'), 0) + 1,
            COALESCE((SELECT times_participated FROM lottery_stats WHERE steamid = '%s'), 0),
            MAX(COALESCE((SELECT biggest_win FROM lottery_stats WHERE steamid = '%s'), 0), %d),
            %d
        )
    ]], steamid, sql.SQLStr(name, true), steamid, prize, steamid, steamid, steamid, steamid, prize, timestamp)
    
    if LOTTERY.Config.USE_MYSQL and self.db ~= sql then
        local q1 = self.db:query(historyQuery)
        local q2 = self.db:query(statsQuery)
        q1:start()
        q2:start()
    else
        sql.Query(historyQuery)
        sql.Query(statsQuery)
    end
end

-- Get lottery history
function LOTTERY.Database:GetHistory(limit, callback)
    limit = limit or 50
    local query = string.format("SELECT * FROM lottery_history ORDER BY timestamp DESC LIMIT %d", limit)
    
    if LOTTERY.Config.USE_MYSQL and self.db ~= sql then
        local q = self.db:query(query)
        q.onSuccess = function(q, data)
            callback(data or {})
        end
        q:start()
    else
        local data = sql.Query(query) or {}
        callback(data)
    end
end

-- Get leaderboard
function LOTTERY.Database:GetLeaderboard(type, limit, callback)
    limit = limit or 10
    local orderBy = "total_winnings"
    
    if type == "wins" then orderBy = "times_won"
    elseif type == "participation" then orderBy = "times_participated"
    elseif type == "biggest" then orderBy = "biggest_win" end
    
    local query = string.format("SELECT * FROM lottery_stats ORDER BY %s DESC LIMIT %d", orderBy, limit)
    
    if LOTTERY.Config.USE_MYSQL and self.db ~= sql then
        local q = self.db:query(query)
        q.onSuccess = function(q, data)
            callback(data or {})
        end
        q:start()
    else
        local data = sql.Query(query) or {}
        callback(data)
    end
end

-- Update player participation
function LOTTERY.Database:UpdateParticipation(ply, cost)
    local steamid = ply:SteamID()
    local name = ply:Name()
    local timestamp = os.time()
    
    local query = string.format([[
        INSERT OR REPLACE INTO lottery_stats 
        (steamid, name, total_winnings, total_spent, times_won, times_participated, biggest_win, last_updated)
        VALUES (
            '%s', '%s',
            COALESCE((SELECT total_winnings FROM lottery_stats WHERE steamid = '%s'), 0),
            COALESCE((SELECT total_spent FROM lottery_stats WHERE steamid = '%s'), 0) + %d,
            COALESCE((SELECT times_won FROM lottery_stats WHERE steamid = '%s'), 0),
            COALESCE((SELECT times_participated FROM lottery_stats WHERE steamid = '%s'), 0) + 1,
            COALESCE((SELECT biggest_win FROM lottery_stats WHERE steamid = '%s'), 0),
            %d
        )
    ]], steamid, sql.SQLStr(name, true), steamid, steamid, cost, steamid, steamid, steamid, timestamp)
    
    if LOTTERY.Config.USE_MYSQL and self.db ~= sql then
        local q = self.db:query(query)
        q:start()
    else
        sql.Query(query)
    end
end

function LOTTERY.Database:GetPlayerRank(steamid, callback)
    local rankQuery = string.format([[
        SELECT COUNT(*) as rank FROM lottery_stats 
        WHERE total_winnings > (
            SELECT COALESCE(total_winnings, 0) FROM lottery_stats WHERE steamid = '%s'
        )
    ]], steamid)
    
    if LOTTERY.Config.USE_MYSQL and self.db ~= sql then
        local q = self.db:query(rankQuery)
        q.onSuccess = function(q, data)
            local rank = (data and data[1] and data[1].rank or 0) + 1
            callback(rank)
        end
        q:start()
    else
        local result = sql.QueryRow(rankQuery)
        local rank = (result and result.rank or 0) + 1
        callback(rank)
    end
end

function LOTTERY.Database:GetPlayerStats(steamid, callback)
    local query = string.format("SELECT * FROM lottery_stats WHERE steamid = '%s'", steamid)
    
    if LOTTERY.Config.USE_MYSQL and self.db ~= sql then
        local q = self.db:query(query)
        q.onSuccess = function(q, data)
            local stats = data and data[1] or {}
            
            -- Add player rank
            self:GetPlayerRank(steamid, function(rank)
                stats.rank = rank
                callback(stats)
            end)
        end
        q:start()
    else
        local data = sql.QueryRow(query)
        local stats = data or {}
        
        -- Add player rank
        self:GetPlayerRank(steamid, function(rank)
            stats.rank = rank
            callback(stats)
        end)
    end
end

-- Add function to get global stats
function LOTTERY.Database:GetGlobalStats(callback)
    local queries = {
        total_players = "SELECT COUNT(DISTINCT steamid) as count FROM lottery_stats",
        average_prize = "SELECT AVG(prize_amount) as avg FROM lottery_history",
        most_active_player = "SELECT name FROM lottery_stats ORDER BY times_participated DESC LIMIT 1"
    }
    
    local results = {}
    
    if LOTTERY.Config.USE_MYSQL and self.db ~= sql then
        -- MySQL implementation would be more complex
        callback({})
    else
        results.total_players = tonumber(sql.QueryValue(queries.total_players) or "0")
        results.average_prize = tonumber(sql.QueryValue(queries.average_prize) or "0")
        results.most_active_player = sql.QueryValue(queries.most_active_player) or "None"
        callback(results)
    end
end

-- Initialize on server start
hook.Add("Initialize", "LotteryDatabaseInit", function()
    LOTTERY.Database:Initialize()
end)
