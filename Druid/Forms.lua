---@diagnostic disable: undefined-field
Forms = {}
Forms.__index = Forms

function Forms:New()
    local forms = {}

    setmetatable(forms, self)
    return forms
end

local function InBearForm()
    local _, _, active = GetShapeshiftFormInfo(1);
    return active
end

local function InCatForm()
    local _, _, active = GetShapeshiftFormInfo(3);
    return active
end

function Forms:BearRotation(maulCost, swipeCost)
    if(not InBearForm()) then
        CastSpellByName("Dire Bear Form")
    end

    local rage = UnitMana("player")
    if(rage < maulCost) then
        CastSpellByName("Enrage")
    end

    if(not SpellFunctions.SpellOnCooldown("Feral Charge")) then
        CastSpellByName("Feral Charge")
    end

    local _, targetGuid = UnitExists("target")
    local faerieFireActive = NoshuCore.UnitAuraService:UnitHasAura("Faerie Fire (Feral)", targetGuid)

    if(not SpellFunctions.SpellOnCooldown("Faerie Fire (Feral)") and not faerieFireActive) then
        CastSpellByName("Faerie Fire (Feral)()")
    end

    local bashThreshold = maulCost + 10
    if(rage < bashThreshold and not SpellFunctions.SpellOnCooldown("Bash")) then
        return
    end

    if(rage > (maulCost * 3) + swipeCost) then
        CastSpellByName("Swipe")
    end

    CastSpellByName("Maul")
end

function Forms:PounceRotation()
    if(not InCatForm()) then
        CastSpellByName("Cat Form")
    end

    local _, playerGuid = UnitExists("player")
    local _, targetGuid = UnitExists("target")

    local inProwl = NoshuCore.UnitAuraService:UnitHasAura("Prowl", playerGuid)

    if(not SpellFunctions.SpellOnCooldown("Prowl") and not inProwl) then
        CastSpellByName("Prowl")
    end

    if(inProwl) then
        CastSpellByName("Pounce")
        return
    end

    local comboPoints = GetComboPoints()
    local ripActive = NoshuCore.UnitAuraService:UnitHasAura("Rip", targetGuid, playerGuid)
    local rakeActive = NoshuCore.UnitAuraService:UnitHasAura("Rake", targetGuid, playerGuid)
    if((rakeActive and comboPoints < 2) or (ripActive and rakeActive)) then
        local faerieFireActive = NoshuCore.UnitAuraService:UnitHasAura("Faerie Fire (Feral)", targetGuid)

        if(not SpellFunctions.SpellOnCooldown("Faerie Fire (Feral)") and not faerieFireActive) then
            CastSpellByName("Faerie Fire (Feral)()")
        else
            CastSpellByName("Claw")
        end

        return
    end

    if(comboPoints >= 2 and not ripActive) then
        CastSpellByName("Rip")
        return
    end

    if(comboPoints < 2) then
        CastSpellByName("Rake")
        return
    end
end

function Forms:RavageRotation()
    if(not InCatForm()) then
        CastSpellByName("Cat Form")
    end

    local _, playerGuid = UnitExists("player")
    local _, targetGuid = UnitExists("target")

    local inProwl = NoshuCore.UnitAuraService:UnitHasAura("Prowl", playerGuid)

    if(not SpellFunctions.SpellOnCooldown("Prowl") and not inProwl) then
        CastSpellByName("Prowl")
    end

    if(inProwl) then
        CastSpellByName("Ravage")
        return
    end

    local energy = UnitMana("player")
    local faerieFireActive = NoshuCore.UnitAuraService:UnitHasAura("Faerie Fire (Feral)", targetGuid)

    if(energy < 40 and not SpellFunctions.SpellOnCooldown("Faerie Fire (Feral)") and not faerieFireActive) then
        CastSpellByName("Faerie Fire (Feral)()")
    end

    local comboPoints = GetComboPoints()
    if(comboPoints == 5) then
        CastSpellByName("Ferocious Bite")
    else
        CastSpellByName("Shred")
    end
end

function Forms:BashRotation()
    if(not InBearForm()) then
        CastSpellByName("Dire Bear Form")
    end

    local rage = UnitMana("player")
    if(rage < 10 and not SpellFunctions.SpellOnCooldown("Bash")) then
        CastSpellByName("Enrage")
    end

    CastSpellByName("Bash")
end

function Forms:RegenRotation()
    if(not InBearForm()) then
        CastSpellByName("Dire Bear Form")
    end

    CastSpellByName("Frenzied Regeneration")
    CastSpellByName("Enrage")
end

function Forms:DashRotation()
    if(not InCatForm()) then
        CastSpellByName("Cat Form")
    end

    CastSpellByName("Dash")
end