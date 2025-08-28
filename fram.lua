-- Blox Fruits Auto-Farm FULL (Sea1 -> Sea3) - Levels 1 -> 2750
-- Framework + full QuestData (Sea1, Sea2, Sea3) for use with executors.
-- WARNING: This script automates gameplay actions. Use at your own risk.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Character = function() return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait() end

-- SETTINGS (editable)
getgenv().AutoFarmSettings = {
    Team = "Pirates",           -- "Pirates" or "Marines"
    UseTween = true,            -- tween to targets instead of instant CFrame
    TweenSpeed = 300,           -- studs/sec for tweening
    FarmHeight = 6,             -- offset above mob when teleporting
    FarmDistance = 4,           -- distance behind mob for facing
    AutoEquip = true,           -- try to equip tool / weapon (best-effort)
    AutoRetryQuest = true,      -- if quest start fails, retry
    AutoRespawnFix = true,      -- attempt to re-equip / rejoin if character missing
    LoopDelay = 0.35,           -- loop wait seconds
}

-- FULL Quest Database (common quest names & mobs)
-- Note: QuestNPC positions are optional (nil if unknown) - if nil the script will attempt to find NPC by name
local QuestData = {
    -- ==== Sea 1 ====
    {LevelReq=1,   QuestName="BanditQuest1",   QuestNumber=1, Mob="Bandit",               QuestNPC=nil},
    {LevelReq=10,  QuestName="JungleQuest",    QuestNumber=1, Mob="Monkey",               QuestNPC=nil},
    {LevelReq=20,  QuestName="JungleQuest",    QuestNumber=2, Mob="Gorilla",              QuestNPC=nil},
    {LevelReq=30,  QuestName="BuggyQuest1",    QuestNumber=1, Mob="Pirate",               QuestNPC=nil},
    {LevelReq=40,  QuestName="BuggyQuest1",    QuestNumber=2, Mob="Brute",                QuestNPC=nil},
    {LevelReq=55,  QuestName="BuggyQuest2",    QuestNumber=1, Mob="Bobby",                QuestNPC=nil},
    {LevelReq=60,  QuestName="DesertQuest",    QuestNumber=1, Mob="Desert Bandit",        QuestNPC=nil},
    {LevelReq=75,  QuestName="DesertQuest",    QuestNumber=2, Mob="Desert Officer",       QuestNPC=nil},
    {LevelReq=90,  QuestName="SnowQuest",      QuestNumber=1, Mob="Snow Bandit",          QuestNPC=nil},
    {LevelReq=105, QuestName="SnowQuest",      QuestNumber=2, Mob="Snowman",              QuestNPC=nil},
    {LevelReq=120, QuestName="MarineQuest2",   QuestNumber=1, Mob="Chief Petty Officer",  QuestNPC=nil},
    {LevelReq=150, QuestName="PrisonerQuest",  QuestNumber=1, Mob="Prisoner",             QuestNPC=nil},
    {LevelReq=175, QuestName="PrisonerQuest",  QuestNumber=2, Mob="Dangerous Prisoner",   QuestNPC=nil},
    {LevelReq=190, QuestName="ColosseumQuest", QuestNumber=1, Mob="Toga Warrior",         QuestNPC=nil},
    {LevelReq=210, QuestName="ColosseumQuest", QuestNumber=2, Mob="Gladiator",            QuestNPC=nil},
    {LevelReq=250, QuestName="MagmaQuest",     QuestNumber=1, Mob="Military Soldier",     QuestNPC=nil},
    {LevelReq=275, QuestName="MagmaQuest",     QuestNumber=2, Mob="Military Spy",         QuestNPC=nil},
    {LevelReq=300, QuestName="UnderwaterQuest",QuestNumber=1, Mob="Fishman Warrior",      QuestNPC=nil},
    {LevelReq=330, QuestName="UnderwaterQuest",QuestNumber=2, Mob="Fishman Commando",     QuestNPC=nil},
    {LevelReq=375, QuestName="SkyQuest",       QuestNumber=1, Mob="Sky Bandit",           QuestNPC=nil},
    {LevelReq=400, QuestName="SkyQuest",       QuestNumber=2, Mob="Dark Master",          QuestNPC=nil},
    {LevelReq=450, QuestName="FountainQuest",  QuestNumber=1, Mob="Galley Pirate",        QuestNPC=nil},
    {LevelReq=475, QuestName="FountainQuest",  QuestNumber=2, Mob="Galley Captain",       QuestNPC=nil},
    {LevelReq=525, QuestName="RoyalQuest",     QuestNumber=1, Mob="Royal Squad",          QuestNPC=nil},
    {LevelReq=550, QuestName="RoyalQuest",     QuestNumber=2, Mob="Royal Soldier",        QuestNPC=nil},
    {LevelReq=625, QuestName="ShipQuest",      QuestNumber=1, Mob="Galley Pirate",        QuestNPC=nil},
    {LevelReq=650, QuestName="ShipQuest",      QuestNumber=2, Mob="Galley Captain",       QuestNPC=nil},

    -- ==== Sea 2 ====
    {LevelReq=700, QuestName="RoseQuest1",       QuestNumber=1, Mob="Raider",               QuestNPC=nil},
    {LevelReq=725, QuestName="RoseQuest1",       QuestNumber=2, Mob="Mercenary",            QuestNPC=nil},
    {LevelReq=775, QuestName="FactoryQuest",     QuestNumber=1, Mob="Swan Pirate",          QuestNPC=nil},
    {LevelReq=800, QuestName="FactoryQuest",     QuestNumber=2, Mob="Factory Staff",        QuestNPC=nil},
    {LevelReq=850, QuestName="GreenZoneQuest",   QuestNumber=1, Mob="Marine Lieutenant",    QuestNPC=nil},
    {LevelReq=875, QuestName="GreenZoneQuest",   QuestNumber=2, Mob="Marine Captain",       QuestNPC=nil},
    {LevelReq=900, QuestName="GraveyardQuest",   QuestNumber=1, Mob="Zombie",               QuestNPC=nil},
    {LevelReq=925, QuestName="GraveyardQuest",   QuestNumber=2, Mob="Vampire",              QuestNPC=nil},
    {LevelReq=975, QuestName="SnowMountain2",    QuestNumber=1, Mob="Snow Trooper",         QuestNPC=nil},
    {LevelReq=1000,QuestName="SnowMountain2",    QuestNumber=2, Mob="Winter Warrior",       QuestNPC=nil},
    {LevelReq=1050,QuestName="HotColdQuest",     QuestNumber=1, Mob="Lab Subordinate",      QuestNPC=nil},
    {LevelReq=1100,QuestName="HotColdQuest",     QuestNumber=2, Mob="Horned Warrior",       QuestNPC=nil},
    {LevelReq=1150,QuestName="IceCavernQuest",   QuestNumber=1, Mob="Arctic Warrior",       QuestNPC=nil},
    {LevelReq=1175,QuestName="IceCavernQuest",   QuestNumber=2, Mob="Snow Lurker",          QuestNPC=nil},
    {LevelReq=1200,QuestName="ForgottenQuest",   QuestNumber=1, Mob="Sea Soldier",          QuestNPC=nil},
    {LevelReq=1250,QuestName="ForgottenQuest",   QuestNumber=2, Mob="Water Fighter",        QuestNPC=nil},
    {LevelReq=1300,QuestName="Graveyard2Quest",  QuestNumber=1, Mob="Reborn Skeleton",      QuestNPC=nil},
    {LevelReq=1350,QuestName="Graveyard2Quest",  QuestNumber=2, Mob="Revenant",             QuestNPC=nil},
    {LevelReq=1400,QuestName="FactoryBossQuest", QuestNumber=1, Mob="Factory Elite",        QuestNPC=nil},
    {LevelReq=1450,QuestName="FactoryBossQuest", QuestNumber=2, Mob="Factory Boss",         QuestNPC=nil},
    {LevelReq=1499,QuestName="PreThirdSeaQuest", QuestNumber=1, Mob="Elite Marauder",       QuestNPC=nil},

    -- ==== Sea 3 ====
    {LevelReq=1500, QuestName="PortTownQuest",        QuestNumber=1, Mob="Pirate Millionaire",     QuestNPC=nil},
    {LevelReq=1525, QuestName="PortTownQuest",        QuestNumber=2, Mob="Pistol Billionaire",     QuestNPC=nil},
    {LevelReq=1575, QuestName="HydraIslandQuest",     QuestNumber=1, Mob="Dragon Crew Warrior",    QuestNPC=nil},
    {LevelReq=1600, QuestName="HydraIslandQuest",     QuestNumber=2, Mob="Dragon Crew Archer",     QuestNPC=nil},
    {LevelReq=1650, QuestName="HydraBossQuest",       QuestNumber=1, Mob="Dragon Crew Captain",    QuestNPC=nil},
    {LevelReq=1700, QuestName="HydraBossQuest",       QuestNumber=2, Mob="Beautiful Pirate",       QuestNPC=nil},
    {LevelReq=1775, QuestName="GreatTreeQuest",       QuestNumber=1, Mob="Marine Commodore",       QuestNPC=nil},
    {LevelReq=1800, QuestName="GreatTreeQuest",       QuestNumber=2, Mob="Marine Rear Admiral",    QuestNPC=nil},
    {LevelReq=1850, QuestName="FloatingTurtleQuest",  QuestNumber=1, Mob="Forest Pirate",          QuestNPC=nil},
    {LevelReq=1900, QuestName="FloatingTurtleQuest",  QuestNumber=2, Mob="Mythological Pirate",    QuestNPC=nil},
    {LevelReq=1925, QuestName="Turtle2Quest",         QuestNumber=1, Mob="Jungle Pirate",          QuestNPC=nil},
    {LevelReq=1975, QuestName="Turtle2Quest",         QuestNumber=2, Mob="Musketeer Pirate",       QuestNPC=nil},
    {LevelReq=2000, QuestName="CakeIslandQuest",      QuestNumber=1, Mob="Cookie Crafter",         QuestNPC=nil},
    {LevelReq=2025, QuestName="CakeIslandQuest",      QuestNumber=2, Mob="Cake Guard",             QuestNPC=nil},
    {LevelReq=2050, QuestName="CakeBossQuest",        QuestNumber=1, Mob="Baking Staff",           QuestNPC=nil},
    {LevelReq=2100, QuestName="CakeBossQuest",        QuestNumber=2, Mob="Head Baker",             QuestNPC=nil},
    {LevelReq=2150, QuestName="CandyQuest",           QuestNumber=1, Mob="Candy Rebel",            QuestNPC=nil},
    {LevelReq=2200, QuestName="CandyQuest",           QuestNumber=2, Mob="Candy Pirate",           QuestNPC=nil},
    {LevelReq=2250, QuestName="SweetQuest",           QuestNumber=1, Mob="Sweet Thief",            QuestNPC=nil},
    {LevelReq=2300, QuestName="SweetQuest",           QuestNumber=2, Mob="Sweet Commander",        QuestNPC=nil},
    {LevelReq=2350, QuestName="HauntedQuest",         QuestNumber=1, Mob="Living Zombie",         QuestNPC=nil},
    {LevelReq=2400, QuestName="HauntedQuest",         QuestNumber=2, Mob="Possessed Mummy",      QuestNPC=nil},
    {LevelReq=2450, QuestName="HauntedBossQuest",     QuestNumber=1, Mob="Skeletal Pirate",       QuestNPC=nil},
    {LevelReq=2500, QuestName="HauntedBossQuest",     QuestNumber=2, Mob="Demonic Soul",          QuestNPC=nil},
    {LevelReq=2550, QuestName="SubmergedPrepQuest",   QuestNumber=1, Mob="Reef Scout",            QuestNPC=nil},
    {LevelReq=2575, QuestName="SubmergedPrepQuest",   QuestNumber=2, Mob="Coral Raider",          QuestNPC=nil},
    {LevelReq=2600, QuestName="SubmergedQuest1",      QuestNumber=1, Mob="Reef Bandit",           QuestNPC=nil},
    {LevelReq=2625, QuestName="SubmergedQuest1",      QuestNumber=2, Mob="Coral Pirate",          QuestNPC=nil},
    {LevelReq=2650, QuestName="SubmergedQuest2",      QuestNumber=1, Mob="Sea Chanter",           QuestNPC=nil},
    {LevelReq=2675, QuestName="SubmergedQuest2",      QuestNumber=2, Mob="Ocean Prophet",         QuestNPC=nil},
    {LevelReq=2700, QuestName="TikiQuest",            QuestNumber=1, Mob="Tiki Warrior",          QuestNPC=nil},
    {LevelReq=2725, QuestName="TikiQuest",            QuestNumber=2, Mob="Tiki Outlaw",           QuestNPC=nil},
    {LevelReq=2750, QuestName="TikiQuestFinal",       QuestNumber=1, Mob="Tiki Champion",         QuestNPC=nil},
}

-- UTILS / HELPERS
local function safeGetLevel()
    local ok, lvl = pcall(function() return LocalPlayer.Data.Level.Value end)
    if not ok then return 1 end
    return tonumber(lvl) or 1
end

local function GetBestQuestForLevel(level)
    local selected = nil
    for _, q in ipairs(QuestData) do
        if level >= q.LevelReq then
            selected = q
        end
    end
    return selected
end

local function findNPCByQuestName(qname)
    -- try to find NPC in workspace by QuestName or standard NPC folders
    for _,v in pairs(Workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            local nname = v.Name:lower()
            if string.find(nname, string.lower(qname)) or string.find(nname, string.lower(qname:gsub("Quest",""))) then
                return v
            end
        end
    end
    return nil
end

local function teleportToCFrame(cf)
    if not cf then return end
    local char = Character()
    if not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart
    if getgenv().AutoFarmSettings.UseTween then
        local dist = (hrp.Position - cf.Position).Magnitude
        local t = math.max(0.1, dist / getgenv().AutoFarmSettings.TweenSpeed)
        local tween = TweenService:Create(hrp, TweenInfo.new(t, Enum.EasingStyle.Linear), {CFrame = cf})
        tween:Play()
        tween.Completed:Wait()
    else
        hrp.CFrame = cf
    end
end

local function StartQuest(q)
    if not q then return false end
    local success, err = pcall(function()
        ReplicatedStorage.Remotes.CommF_:InvokeServer("StartQuest", q.QuestName, q.QuestNumber)
    end)
    return success
end

local function IsQuestActive()
    local gui = LocalPlayer:FindFirstChild("PlayerGui")
    if not gui then return false end
    local main = gui:FindFirstChild("Main")
    if not main then return false end
    local quest = main:FindFirstChild("Quest")
    return quest and quest.Visible
end

local function findEnemyByName(mname)
    for _, e in pairs(Workspace.Enemies:GetChildren()) do
        if string.lower(e.Name) == string.lower(mname) and e:FindFirstChild("HumanoidRootPart") and e:FindFirstChild("Humanoid") then
            if e.Humanoid.Health > 0 then
                return e
            end
        end
    end
    -- try descendants (some servers put enemies differently)
    for _, e in pairs(Workspace:GetDescendants()) do
        if e:IsA("Model") and e:FindFirstChild("HumanoidRootPart") and e:FindFirstChild("Humanoid") then
            if string.lower(e.Name) == string.lower(mname) and e.Humanoid.Health > 0 then
                return e
            end
        end
    end
    return nil
end

local function attackEnemyModel(enemy)
    if not enemy or not enemy:FindFirstChild("HumanoidRootPart") then return end
    local char = Character()
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local targetPos = enemy.HumanoidRootPart.CFrame * CFrame.new(0, getgenv().AutoFarmSettings.FarmHeight, getgenv().AutoFarmSettings.FarmDistance)
    teleportToCFrame(targetPos)
    -- try attack via remote (best-effort)
    pcall(function()
        -- many hubs call "Attack" or similar; using CommF_ Attack true as example
        ReplicatedStorage.Remotes.CommF_:InvokeServer("Attack", true)
    end)
    -- fallback: use VirtualUser click if available
    if pcall(function() return game:GetService("VirtualUser") end) then
        pcall(function()
            local vu = game:GetService("VirtualUser")
            vu:Button1Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
            vu:Button1Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
        end)
    end
end

-- Try to teleport to quest NPC to accept quest
local function ensureQuest(q)
    if not q then return end
    if IsQuestActive() then return true end

    -- Try using provided QuestNPC CFrame
    if q.QuestNPC then
        teleportToCFrame(q.QuestNPC + Vector3.new(0,3,0))
        task.wait(0.5)
        StartQuest(q)
        return IsQuestActive()
    end

    -- Otherwise attempt to find NPC by quest name / NPC folder names
    local npcModel = findNPCByQuestName(q.QuestName) or findNPCByQuestName(q.QuestName:gsub("Quest",""))
    if npcModel and npcModel:FindFirstChild("HumanoidRootPart") then
        teleportToCFrame(npcModel.HumanoidRootPart.CFrame + Vector3.new(0,3,0))
        task.wait(0.5)
        StartQuest(q)
        return IsQuestActive()
    end

    -- last resort: try to find NPC in workspace.NPCs by common names
    if Workspace:FindFirstChild("NPCs") then
        for _, n in pairs(Workspace.NPCs:GetChildren()) do
            if string.find(string.lower(n.Name), string.lower(q.QuestName:gsub("Quest",""))) then
                if n:FindFirstChild("HumanoidRootPart") then
                    teleportToCFrame(n.HumanoidRootPart.CFrame + Vector3.new(0,3,0))
                    task.wait(0.5)
                    StartQuest(q)
                    return IsQuestActive()
                end
            end
        end
    end

    return false
end

-- Main AutoFarm loop
local running = false
local function StartAutoFarm()
    if running then return end
    running = true
    spawn(function()
        while running do
            task.wait(getgenv().AutoFarmSettings.LoopDelay)
            pcall(function()
                local level = safeGetLevel()
                local q = GetBestQuestForLevel(level)
                if not q then
                    -- nothing to do
                    return
                end

                -- Ensure quest accepted
                if not IsQuestActive() then
                    local ok = ensureQuest(q)
                    if not ok and getgenv().AutoFarmSettings.AutoRetryQuest then
                        task.wait(1)
                        ensureQuest(q)
                    end
                end

                -- Find an enemy and attack
                local enemy = findEnemyByName(q.Mob)
                if enemy then
                    attackEnemyModel(enemy)
                else
                    -- try to move to quest area to spawn mobs
                    if q.QuestNPC and q.QuestNPC.Position then
                        teleportToCFrame(q.QuestNPC + Vector3.new(0,3,0))
                    else
                        -- fallback: try to teleport to NPC model if available
                        local npcModel = findNPCByQuestName(q.QuestName)
                        if npcModel and npcModel:FindFirstChild("HumanoidRootPart") then
                            teleportToCFrame(npcModel.HumanoidRootPart.CFrame + Vector3.new(0,3,0))
                        end
                    end
                end
            end)
        end
    end)
end

local function StopAutoFarm()
    running = false
end

-- Public API for button integration
getgenv().BF_AutoFarm = {
    Start = StartAutoFarm,
    Stop = StopAutoFarm,
    Settings = getgenv().AutoFarmSettings,
    QuestData = QuestData,
}

print("BF_AutoFarm loaded. Use BF_AutoFarm.Start() to begin farming.")


-- Auto-start if desired (commented; UI button should call BF_AutoFarm.Start())
-- BF_AutoFarm.Start()
