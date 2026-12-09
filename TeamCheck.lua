local cloneref = cloneref or function(...) return ... end
getgenv().cloneref = cloneref

local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local Players = cloneref(game:GetService("Players"))
local LocalPlayer = Players.LocalPlayer

local GameNames = {
    [79783567666809] = "DesertStorm",
    [109020905733214] = "StrafeFPS",
    [112757576021097] = "DefuseDivision",
    [138485390344924] = "TacticalShooterA",
    [87204735676240] = "Kontra",
    [75959630651788] = "PORTALS",
    [74508332293360] = "Rifle Duels",
    [84449017742177] = "Chameleon",
    [115872975504419] = "SquadGame",
    [142823291] = "MurderMystery2",
    [17625359962] = "Rivals",
    [6035872082] = "Rivals",
    [13197060622] = "Strike Force",
    [72920620366355] = "Operation One",
    [122947932880352] = "Miami Crime RP",
    [107950040366711] = "Voxel Gun",
    [106029229464386] = "Rob Rush"
}

local currentGame = GameNames[game.PlaceId] or "Unknown"

local TeamManager = {
    Members = {},
}

if currentGame == "DesertStorm" then
    local SquadRemotes = ReplicatedStorage:WaitForChild("SquadRemotes")
    SquadRemotes.SquadUpdate.OnClientEvent:Connect(function(data)
        if data and data.members then
            TeamManager.Members = data.members
        end
    end)
end

local GameState = nil
if currentGame == "StrafeFPS" then
    local classes = ReplicatedStorage:FindFirstChild("Classes")
    local userInterface = classes and classes:FindFirstChild("UserInterface")
    local reactApp = userInterface and userInterface:FindFirstChild("ReactApp")
    local gameStateModule = reactApp and reactApp:FindFirstChild("GameState")
    if gameStateModule then
        GameState = require(gameStateModule)
    end
end

local MM2Cache = {
    Data = nil,
    LastUpdate = 0
}

local function getMM2Data()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local extras = remotes and remotes:FindFirstChild("Extras")
    local remote = extras and extras:FindFirstChild("GetPlayerData")
    if not remote then return nil end
    local ok, data = pcall(function()
        return remote:InvokeServer()
    end)
    if ok and type(data) == "table" then
        return data
    end
    return nil
end

if currentGame == "MurderMystery2" then
    task.spawn(function()
        while true do
            local data = getMM2Data()
            if data then
                MM2Cache.Data = data
                MM2Cache.LastUpdate = os.clock()
            end
            task.wait(10)
        end
    end)
end

local function getMM2Role(plr)
    local data = MM2Cache.Data or getMM2Data()
    if not data then return nil end
    local info = data[plr.Name]
    if type(info) == "table" then
        return info.Role
    end
    return nil
end

local function isTeammate(p)
    if not p or p == LocalPlayer then return false end
    if LocalPlayer.Team and p.Team and LocalPlayer.Team == p.Team then return true end
    local a = LocalPlayer:GetAttribute("Team")
    local b = p:GetAttribute("Team")
    if a and b and a == b then return true end
    return false
end

local IsTeam = function(plr)
    if game.PlaceId == 107950040366711 then
        return isTeammate(plr)
    end

    if currentGame == "StrafeFPS" then
        local c = plr.Character
        if not c then
            return false
        end

        local success, result = pcall(function()
            local a = c:GetAttribute("BotUniqueId")
            if a and GameState and GameState.isTeammate then
                return GameState.isTeammate(a)
            end

            if plr then
                return GameState and GameState.isTeammate and GameState.isTeammate(plr.UserId) or false
            end

            return false
        end)

        if success and result then
            return true
        end
        return false
    end

    if currentGame == "DefuseDivision" then
        local myStates = LocalPlayer:FindFirstChild("PlayerStates")
        local plrStates = plr:FindFirstChild("PlayerStates")
        if myStates and plrStates and myStates:FindFirstChild("Team") and plrStates:FindFirstChild("Team") then
            return myStates.Team.Value == plrStates.Team.Value
        end
        return false
    end

    if currentGame == "TacticalShooterA" or currentGame == "Kontra" then
        return LocalPlayer:GetAttribute("Team") == plr:GetAttribute("Team")
    end

    if currentGame == "OperationOne" then
        return (LocalPlayer:GetAttribute("Team") or (LocalPlayer.Character and LocalPlayer.Character:GetAttribute("Team")) or (LocalPlayer.Team and LocalPlayer.Team.Name)) == (plr:GetAttribute("Team") or (plr.Character and plr.Character:GetAttribute("Team")) or (plr.Team and plr.Team.Name))
    end

    if currentGame == "PORTALS" then
        return LocalPlayer:GetAttribute("MatchTeam") == plr:GetAttribute("MatchTeam")
    end

    if currentGame == "Rifle Duels" then
        return (LocalPlayer:GetAttribute("_Team") == plr:GetAttribute("_Team")) and (LocalPlayer:GetAttribute("_InMatch") == plr:GetAttribute("_InMatch"))
    end

    if currentGame == "Chameleon" then
        return LocalPlayer:FindFirstChild("RoundValues"):FindFirstChild("Role").Value == plr:FindFirstChild("RoundValues"):FindFirstChild("Role").Value
    end

    if currentGame == "SquadGame" then
        return table.find(TeamManager.Members, plr.UserId) ~= nil
    end

    if currentGame == "Rivals" then
        if not plr then return false end
        local myTeam = LocalPlayer:GetAttribute("TeamID")
        local theirTeam = plr:GetAttribute("TeamID")
        if myTeam == nil and theirTeam == nil then return false end
        return myTeam == theirTeam
    end

    if currentGame == "MurderMystery2" then
        local myRole = getMM2Role(LocalPlayer)
        local theirRole = getMM2Role(plr)

        if not myRole or not theirRole then
            return false
        end

        if myRole == "Murderer" then
            return false
        end

        return theirRole ~= "Murderer"
    end

    if currentGame == "Strike Force" then
        if not plr then return false end
        local myTeam = LocalPlayer:FindFirstChild("Status"):GetAttribute("Team")
        local theirTeam = plr:FindFirstChild("Status"):GetAttribute("Team")
        if myTeam == nil and theirTeam == nil then return false end
        return myTeam == theirTeam
    end

    if currentGame == "Miami Crime RP" then
        return LocalPlayer:GetAttribute("Faction") == plr:GetAttribute("Faction")
    end  

    if currentGame == "Rob Rush" then
        if plr:GetAttribute("RRParty") and LocalPlayer:GetAttribute("RRParty") then
            return LocalPlayer:GetAttribute("RRParty") == plr:GetAttribute("RRParty")
        else
            return false
        end
    end  

    return plr.Team == LocalPlayer.Team
end

return IsTeam
