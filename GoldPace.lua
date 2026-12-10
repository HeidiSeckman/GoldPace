local addonName, ns = ...
local startMoney = 0
local startTime = 0
local lastRepairCost = 0

local frame = CreateFrame("Frame", "GoldPaceFrame", UIParent, "BackdropTemplate")
frame:SetSize(235, 118)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, 140)
frame:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 16,
    insets = { left = 4, right = 4, top = 4, bottom = 4 }
})
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")

local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOPLEFT", 12, -10)
title:SetText("|cfff8b700GoldPace|r")

local netText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
netText:SetPoint("TOPLEFT", 12, -34)
netText:SetText("Session Net: 0g 00s")

local paceText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
paceText:SetPoint("TOPLEFT", 12, -52)
paceText:SetText("Pace: 0g / hr")

local repairText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
repairText:SetPoint("TOPLEFT", 12, -70)
repairText:SetText("Repair Buffer: Visit Vendor")

local resetBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
resetBtn:SetSize(80, 20)
resetBtn:SetPoint("BOTTOMLEFT", 12, 10)
resetBtn:SetText("Reset Session")

local lockBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
lockBtn:SetSize(65, 20)
lockBtn:SetPoint("BOTTOMRIGHT", -12, 10)
lockBtn:SetText("Lock")

local function FormatGold(copper)
    local sign = copper < 0 and "-" or "+"
    if copper == 0 then sign = "" end
    local absCopper = math.abs(copper)
    local gold = math.floor(absCopper / 10000)
    local silver = math.floor((absCopper % 10000) / 100)
    local color = copper < 0 and "|cffff4444" or "|cff00ff88"
    return string.format("%s%s%dg %02ds|r", color, sign, gold, silver)
end

local function UpdateHUD()
    local currentMoney = GetMoney()
    local netCopper = currentMoney - startMoney
    local elapsedHours = math.max((GetTime() - startTime) / 3600, 0.0028)
    local gphCopper = math.floor(netCopper / elapsedHours)

    netText:SetText("Session Net: " .. FormatGold(netCopper))
    paceText:SetText("Pace: " .. FormatGold(gphCopper) .. " / hr")

    if lastRepairCost > 0 then
        local wipesCovered = math.floor(currentMoney / lastRepairCost)
        repairText:SetText(string.format("Repair Buffer: |cff00aeff%d repairs|r", wipesCovered))
    end
end

local function ResetSession()
    startMoney = GetMoney()
    startTime = GetTime()
    UpdateHUD()
end

resetBtn:SetScript("OnClick", ResetSession)

lockBtn:SetScript("OnClick", function()
    GoldPaceDB.locked = not GoldPaceDB.locked
    lockBtn:SetText(GoldPaceDB.locked and "Unlock" or "Lock")
end)

frame:SetScript("OnDragStart", function(self)
    if not GoldPaceDB.locked then self:StartMoving() end
end)

frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relPoint, x, y = self:GetPoint()
    GoldPaceDB.point, GoldPaceDB.relPoint, GoldPaceDB.x, GoldPaceDB.y = point, relPoint, x, y
end)

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_MONEY")
frame:RegisterEvent("MERCHANT_SHOW")
frame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        GoldPaceDB = GoldPaceDB or { locked = false }
        if GoldPaceDB.point then
            self:ClearAllPoints()
            self:SetPoint(GoldPaceDB.point, UIParent, GoldPaceDB.relPoint, GoldPaceDB.x, GoldPaceDB.y)
        end
        lockBtn:SetText(GoldPaceDB.locked and "Unlock" or "Lock")
        ResetSession()
    elseif event == "MERCHANT_SHOW" then
        local repairAllCost, canRepair = GetRepairAllCost()
        if canRepair and repairAllCost > 0 then
            lastRepairCost = repairAllCost
        end
        UpdateHUD()
    elseif event == "PLAYER_MONEY" then
        UpdateHUD()
    end
end)

SLASH_GOLDPACE1 = "/gp"
SlashCmdList["GOLDPACE"] = function()
    if frame:IsShown() then frame:Hide() else frame:Show() end
end
