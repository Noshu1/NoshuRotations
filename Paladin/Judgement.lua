---@diagnostic disable: undefined-field
Judgement = {}
Judgement.__index = Judgement

local judgementSpell = "Judgement"
local exorcismSpell = "Exorcism"
local sealOfRighteousnessSpell = "Seal of Righteousness"

local noggenFoggerElixir = "Noggenfogger Elixir"

local sanctityAura = "Sanctity Aura"
local fireResistanceAura = "Fire Resistance Aura"
local shadowResistanceAura = "Shadow Resistance Aura"
local frostResistanceAura = "Frost Resistance Aura"

local lastAuraCastTime = 0
local auraCooldown = 1

local auraByClass = {
    ["MAGE"] = fireResistanceAura,
    ["WARLOCK"] = shadowResistanceAura,
    ["PRIEST"] = shadowResistanceAura,
    ["HUNTER"] = frostResistanceAura,
    ["SHAMAN"] = sanctityAura,
    ["WARRIOR"] = sanctityAura,
    ["ROGUE"] = sanctityAura,
    ["PALADIN"] = sanctityAura,
    ["DRUID"] = sanctityAura,
}

local auraByCreature = {
    ["Beast"] = frostResistanceAura,
    ["Demon"] = shadowResistanceAura
}

function Judgement:New()
    local judgement = {}

    setmetatable(judgement, self)
    return judgement
end

local function GetAura()
    local _, classType = UnitClass("target")
    if (not classType) then
        classType = "WARRIOR"
    end

    local aura = auraByClass[classType] or sanctityAura

    local creatureType = UnitCreatureType("target")
    local auraOverride = auraByCreature[creatureType]
    if(auraOverride) then
        aura = auraOverride
    end

    return aura
end

local function DynamicAura(playerGuid, targetGuid)
    local currentTime = GetTime()
    if ((currentTime - lastAuraCastTime) < auraCooldown) then
        return
    end

    local unit = NoshuCore.UnitService:GetUnitOrDefault(targetGuid)
    if (not unit) then
        return
    end

    local aura = GetAura()

    local hasAura = UnitFunctions.UnitHasAura(playerGuid, aura)
    if (hasAura) then
        return
    end

    lastAuraCastTime = currentTime
    if (aura) then
        CastSpellByName(aura)
    end
end

local function SealAndJudge(playerGuid, targetGuid, seal)
    local sealActive = UnitFunctions.UnitHasAura(playerGuid, seal)
    local judgementOnCooldown = SpellFunctions.SpellOnCooldown(judgementSpell)
    local judgementInRange = SpellFunctions.SpellIsInRange(targetGuid, judgementSpell)

    if (sealActive and not judgementOnCooldown and judgementInRange) then
        CastSpellByName(judgementSpell)
    elseif (not sealActive) then
        CastSpellByName(seal)
    end
end

local function Exorcism()
    local creatureType = UnitCreatureType("target")

    if(not SpellFunctions.SpellOnCooldown(exorcismSpell) and 
    string.AreEqualAnyIgnoreCase(creatureType, "Undead", "Demon")) then
        CastSpellByName(exorcismSpell)
    end
end

local function NoggenFogger()
    if(not UnitAffectingCombat("player")) then
        ItemFunctions.UseOrEquipItemFromBags(noggenFoggerElixir)
    end

    local timeSinceLastAutoAttack = UnitFunctions.GetTimeSinceLastAutoAttack()
    if(timeSinceLastAutoAttack < 0.1) then
        ItemFunctions.UseOrEquipItemFromBags(noggenFoggerElixir)
    end
end

function Judgement:JudgementRotation(seal)
    if(seal == nil) then
        seal = sealOfRighteousnessSpell
    end

    local _, playerGuid = UnitExists("player")
    local _, targetGuid = UnitExists("target")

    --Exorcism()
    SealAndJudge(playerGuid, targetGuid, seal)
    Rinse()
    DynamicAura(playerGuid, targetGuid)
    NoggenFogger()
end