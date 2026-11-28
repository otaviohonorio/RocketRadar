-- RocketRadar | PlayerDebuffs.lua
-- (27/11/2026) THE PLAYER'S OWN FRAME. The user, with a print of the Forever: "é para colocar informação no 'meu frame'
-- (...) trazer para cima dela, os debuffs e quaisquer skill/dot que possa ser removido, e também colocar como no frame
-- ao redor dele como no party frame quando tem algo para ser removido", and later "com opção de mostrar ou não mostrar
-- quando tá em grupo, por que no grupo de party o jogador acaba ficando com duas barras né, ai seria informação
-- duplicada". Approved on the preview (mockup/PREVIA Rocket Radar - penalidades no quadro do jogador.png): "pode fazer".
-- An exception the user asked for to the Radar's rule "nothing on the game's frame" (memory radar-regra-do-quadro):
-- here it is ABOVE and AROUND the PLAYER's frame, never the party's.
--
--   * ABOVE the frame, the same icons as the right side of the party frame (Debuffs.lua: the spell's icon, the ring in
--     the type's colour that empties with the time, the type's symbol and letters, the time, the stacks), in the same
--     three groups (what comes off, root/slow, boss/role), with the player frame's own "which debuffs".
--   * AROUND the frame, a glow in the colour of the type while something that comes off is on the player: the game's
--     own art of the frame's combat flash (FrameFlash, UI-HUD-UnitFrame-Player-PortraitOn-InCombat; white, tinted by
--     the engine) on the game's frame; on another UI's frame, the game's dispel border of the raid frames
--     (RaidFrame-DispelHighlight, CompactUnitFrameDispelOverlayTemplate).
--
-- HOW, WITHOUT READING ANY AURA: as Debuffs.lua, CustomAuraContainerTemplate. The icons are three aura GROUPS; the glow
-- is an aura SLOT (CustomAuraContainerSharedMixin:AddAuraSlot, 12.1.5.70961 and Forever 1.60.1.70938): one button the
-- engine shows while an aura passes the filter and hides when none does, colouring its texture by the first aura's
-- type (PreserveAsset + customDispelColorMap only calls SetVertexColor: AuraUtil.SetAuraBorderColor). NOT YET MEASURED in
-- the game that the slot shows over the frame (TESTES.md); if it does not, only the icons stay.
--
-- IN A GROUP: "auto" hides both while the party frame already shows the player with the Radar's right side (no
-- duplicate); "show" always; "hide" never in a group. The switch is our own holder frame (Show/Hide works in a fight);
-- the containers themselves are touched only while auras are not secret, as in Debuffs.lua.
local ADDON, ns = ...

local PD = {}
ns.PlayerDebuffs = PD

PD.GAP = 4                    -- between the frame's top and the icons
PD.GAME_X = 85                -- on the game's frame, the icons start over the bars (HealthBarsContainer TOPLEFT 85)
PD.GLOW_ART = "RaidFrame-DispelHighlight"
PD.FLASH_ART = "UI-HUD-UnitFrame-Player-PortraitOn-InCombat"
local GLOW = "RocketRadarGlow"

local rec                     -- { owner, game, holder, container, glow, buttons = {}, size }
local pending = false

local function D() return ns.Debuffs end

local function Size()
    local s = tonumber(ns.db.playerSize) or D().SIZE
    if s < 20 then s = 20 elseif s > 48 then s = 48 end
    return s
end

local function Choice() return ns.db.playerDispelMode or "mine" end

---Whether the party frame already shows the player with the Radar's right side (a record on a seen frame of unit "player").
function PD.PartyShowsPlayer()
    if ns.db.debuffs == false then return false end
    for owner, r in pairs(D().__records()) do
        if r.unit == "player" and ns.Party.Seen(owner) then return true end
    end
    return false
end

---Whether the holder is shown now: the options, the group and the party frame.
function PD.Wanted()
    if ns.db.playerDebuffs == false and ns.db.playerGlow == false then return false end
    if not (IsInGroup and IsInGroup()) then return true end
    local g = ns.db.playerInGroup or "auto"
    if g == "show" then return true end
    if g == "hide" then return false end
    return not PD.PartyShowsPlayer()
end

---Shows or hides our holder (a plain frame of ours: allowed in a fight).
function PD.Update()
    if not rec then return end
    local want = PD.Wanted()
    if want then rec.holder:Show() else rec.holder:Hide() end
    ns.Log.Seen("player:shown", tostring(want))
end

local function Place(r)
    local c = r.container
    c:ClearAllPoints()
    c:SetPoint("BOTTOMLEFT", r.owner, "TOPLEFT", r.game and PD.GAME_X or 0, PD.GAP)
end

-- The glow's button: sized and anchored once, at its birth (the engine denies a tainted touch while auras are secret).
local function InitGlow(r)
    return function(button)
        button:EnableMouse(false)
        if button.SetMouseMotionEnabled then button:SetMouseMotionEnabled(false) end
        local tex = button:CreateTexture(nil, "OVERLAY", nil, 7)
        local box = r.game and rawget(r.owner, "PlayerFrameContainer")   -- the XML's parentKey: a plain field
        local flash = type(box) == "table" and rawget(box, "FrameFlash") or nil
        button:ClearAllPoints()
        if flash then
            -- the frame's own combat flash: same art (the class-resource variant when the game uses it), same place
            local atlas = flash.GetAtlas and flash:GetAtlas() or PD.FLASH_ART
            tex:SetAtlas(atlas)
            button:SetSize(flash:GetWidth(), flash:GetHeight())   -- the flash is at its atlas' size (192x71)
            button:SetPoint("CENTER", flash, "CENTER", 0, 0)
        else
            tex:SetAtlas(PD.GLOW_ART)
            button:SetPoint("TOPLEFT", r.owner, "TOPLEFT", -2, 2)
            button:SetPoint("BOTTOMRIGHT", r.owner, "BOTTOMRIGHT", 2, -2)
        end
        tex:SetAllPoints(button)
        button.rrGlow = tex
        r.glowButton = button
        D().Try("glow.color", button.AddDispelTypeTexture, button, tex, {
            style = Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset, showWhenHarmful = true,
            showWhenHelpful = false, customDispelColorMap = D().ColorMap() })
    end
end

local function Apply(r)
    local Dx, G, c, choice = D(), D().GROUPS, r.container, Choice()
    local icons = ns.db.playerDebuffs ~= false
    Dx.Try("p.filter.mine", c.SetAuraGroupFilterString, c, G.MINE, Dx.MineFilter(choice))
    Dx.Try("p.cand.mine", c.SetAuraGroupCandidateFilters, c, G.MINE, Dx.MineCandidates())
    Dx.Try("p.on.mine", c.SetAuraGroupEnabled, c, G.MINE, icons)
    Dx.Try("p.on.move", c.SetAuraGroupEnabled, c, G.MOVE, icons and Dx.MoveOn(choice))
    Dx.Try("p.filter.boss", c.SetAuraGroupFilterString, c, G.BOSS, Dx.BossFilter(choice))
    Dx.Try("p.on.boss", c.SetAuraGroupEnabled, c, G.BOSS, icons and ns.db.bossDebuffs ~= false)
    for _, b in ipairs(r.buttons) do
        local ok, err = pcall(Dx.Register, b, b.rr.kind)
        if not ok then ns.Log.Error("player:register", err) end
    end
    Dx.Try("p.enabled", c.SetEnabled, c, icons)
    Dx.Try("p.update", c.UpdateAllAuras, c)
    local g = r.glow
    if g then
        local lit = ns.db.playerGlow ~= false
        Dx.Try("p.glow.filter", g.SetAuraSlotFilterString, g, GLOW, Dx.MineFilter(choice))
        Dx.Try("p.glow.cand", g.SetAuraSlotCandidateFilters, g, GLOW, Dx.MineCandidates())
        Dx.Try("p.glow.on", g.SetAuraSlotEnabled, g, GLOW, lit)
        Dx.Try("p.glow.enabled", g.SetEnabled, g, lit)
        Dx.Try("p.glow.update", g.UpdateAllAuras, g)
    end
    ns.Log.Seen("player:apply", ("icons=%s glow=%s mine=%s"):format(tostring(icons), tostring(ns.db.playerGlow ~= false),
        Dx.MineFilter(choice)))
end

local function Drop()
    if not rec then return end
    rec.holder:Hide()
    rec = nil
end

local function Build(owner, game)
    local Dx, G = D(), D().GROUPS
    local size = Size()
    local holder = CreateFrame("Frame", nil, owner)
    holder:SetAllPoints(owner)
    holder:SetFrameLevel(owner:GetFrameLevel() + 10)
    local ok, c = pcall(CreateFrame, "AuraContainer", nil, holder, "CustomAuraContainerTemplate")
    if not ok or not c then return ns.Log.Error("player:create", c) end
    pcall(c.EnableMouse, c, false)
    c:SetSize(1, size)
    local r = { owner = owner, game = game, holder = holder, container = c, buttons = {}, size = size }
    Place(r)
    Dx.Try("p.unit", c.SetUnit, c, "player")
    local choice = Choice()
    local okA, err = pcall(function()
        c:AddAuraGroup(G.MINE, Dx.MineFilter(choice), {
            maxFrameCount = G.MAX_MINE, candidateFilters = Dx.MineCandidates(),
            sortMethod = AuraContainerSortMethod.UnitFrameDebuff,
            initializeFrame = Dx.Initialize(r, nil, size), layout = Dx.Layout(1, true, size),
        })
        c:AddAuraGroup(G.MOVE, Dx.MOVE_FILTER, {
            maxFrameCount = G.MAX_MOVE, sortMethod = AuraContainerSortMethod.UnitFrameDebuff,
            initializeFrame = Dx.Initialize(r, "move", size), layout = Dx.Layout(2, false, size),
        })
        c:AddAuraGroup(G.BOSS, Dx.BossFilter(choice), {
            maxFrameCount = G.MAX_BOSS, candidateFilters = Dx.Candidates({ isBossOrRoleAura = true }),
            sortMethod = AuraContainerSortMethod.UnitFrameDebuff,
            initializeFrame = Dx.Initialize(r, "boss", size), layout = Dx.Layout(3, false, size),
        })
    end)
    if not okA then
        holder:Hide()
        return ns.Log.Error("player:group", err)
    end
    -- the glow: a container of its own with ONE slot (no group: its size and place stay ours)
    local okG, g = pcall(CreateFrame, "AuraContainer", nil, holder, "CustomAuraContainerTemplate")
    if okG and g then
        pcall(g.EnableMouse, g, false)
        g:SetAllPoints(owner)
        Dx.Try("p.glow.unit", g.SetUnit, g, "player")
        local okS, errS = pcall(g.AddAuraSlot, g, GLOW, Dx.MineFilter(choice), {
            candidateFilters = Dx.MineCandidates(), sortMethod = AuraContainerSortMethod.UnitFrameDebuff,
            initializeFrame = InitGlow(r),
        })
        if okS then r.glow = g else ns.Log.Error("player:slot", errS) end
    else
        ns.Log.Error("player:glow", g)
    end
    rec = r
    ns.Log.Seen("player:attach", game and "game" or "other")
    Apply(r)
    PD.Update()
end

---Finds the player's frame and builds on it (out of combat and with auras not secret); afterwards, only shows or hides.
function PD.Scan()
    if not (ns.db and ns.Debuffs) then return end
    local off = ns.db.playerDebuffs == false and ns.db.playerGlow == false
    if off then
        if rec then rec.holder:Hide() end
        return
    end
    if not (ns.Party and ns.Party.SoloFrame) then return end
    local owner, game = ns.Party.SoloFrame()
    if rec and rec.owner == owner and rec.size == Size() then return PD.Update() end
    if D().Secret() or InCombatLockdown() then
        pending = true
        if rec then PD.Update() end
        return ns.Log.Seen("player:attach", D().Secret() and "wait-secret" or "wait-combat")
    end
    if not owner then
        Drop()
        return ns.Log.Seen("player:attach", "no-frame")
    end
    if not D().Ready() then return ns.Log.Seen("player:attach", "no-template") end
    Drop()
    Build(owner, game)
end

---The options changed: applied now, or at the end of the fight.
function PD.Refresh()
    if not (ns.db and ns.Debuffs) then return end
    if D().Secret() or InCombatLockdown() then
        pending = true
        if rec then PD.Update() end
        return
    end
    pending = false
    if rec and rec.size ~= Size() then Drop() end
    if rec then Apply(rec) end
    PD.Scan()
end
table.insert(ns.lookListeners, PD.Refresh)

ns.On("PLAYER_LOGIN", function() PD.Scan() end)
-- the party frames come and go with the group, and the right side is built after them: decide again a moment later
ns.On("GROUP_ROSTER_UPDATE", function()
    PD.Update()
    if C_Timer and C_Timer.After then C_Timer.After(0.5, PD.Scan) else PD.Scan() end
end)
ns.On("PLAYER_REGEN_ENABLED", function() if pending then PD.Refresh() else PD.Update() end end)
ns.On("ZONE_CHANGED_NEW_AREA", function() if pending then PD.Refresh() end end)
ns.On("SPELLS_CHANGED", function() if ns.db and rec then PD.Refresh() end end)

function PD.__rec() return rec end
function PD.__drop() Drop() end
