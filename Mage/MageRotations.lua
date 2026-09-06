---@diagnostic disable: undefined-field
MageRotations = {}
MageRotations.__index = MageRotations

local coneOfColdSpell = "Cone Of Cold"
local arcaneExplosionSpell = "Arcane Explosion"

function MageRotations:New()
    local mageRotations = {}

    setmetatable(mageRotations, self)
    return mageRotations
end

function MageRotations:ConeExplode()

    if(not SpellFunctions.SpellOnCooldown(coneOfColdSpell)) then
        CastSpellByName(coneOfColdSpell)
        return
    end

    CastSpellByName(arcaneExplosionSpell)
end
