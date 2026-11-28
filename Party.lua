-- RocketRadar | Party.lua
-- Party defensives and bursts, as icons beside the Blizzard party frames: the icon lights while the
-- effect is up, and a dark veil shrinks while the spell recharges. Always on the LEFT of the frames (04/11/2026,
-- the user's rule of the party frame); in the package since 04/11 (the user confirmed the technique in a key, 02/11).
--
-- Which spells: one list per specialization (Data/Spells.lua, tools/radar_spells.py). A teammate whose
-- specialization is not known yet gets the list of the spec their role says (tank, healer); a damage
-- dealer waits for the inspection. Spells with no aura on the caster ("own") are shown only for the player.
--
-- The player's own icons use the game's exact recharge (C_Spell.GetSpellCooldownDuration into a Cooldown
-- frame: talents and charges included, numbers drawn by the game).
--
-- A teammate's icon (workspace skill wow-grupo-recargas): a hidden AuraContainer per (unit, auras). The
-- GAME does the matching; with the aura there, its one element is laid out WIDE pixels wide and the
-- container grows. IsMouseOver with the top and bottom pushed out of reach then answers "did it grow".
-- The answer is ALWAYS a secret for the addon (measured in keys, 02/11/2026: 400,000 reads, all secret),
-- so it never goes through an `if`. Everything is done by the engine:
--   * lit:    "any of the sensors lit" is folded with C_CurveUtil.EvaluateColorValueFromBoolean into a
--             secret number in [0, 1], which becomes the glow's alpha;
--   * edge:   the same fold picks "rose now" (lit and not lit before), storing a time code;
--   * veil:   a vertical StatusBar whose value is that stored code; its min/max move with the clock, so
--             its fill is the share of the recharge still to go.
-- Effects that sit on another member (Blessing of Protection, Pain Suppression...) are read on every
-- member: one sensor per (member, auras), shared by every icon that needs it.
-- The time code lives in [0, 1] in steps of 1/255: a slot covers 254 steps of `u` seconds from its
-- `epoch`. Two slots take turns every `cd` seconds, so a use is always stamped in a slot that can still
-- show its whole recharge.
-- (11/11/2026) CROWD CONTROL BY THE MARK ON THE ENEMY (Data/CrowdControl.lua, tools/radar_cc.py). A teammate's stun,
-- fear, incapacitate... leaves no aura on HIM, but leaves its mark on the enemy, and a sensor on an enemy plate (HARMFUL,
-- filtered by that mark's ids: allowed for harmful auras of enemies) lights in combat -- proven in a key the same night,
-- 45 of 45 screenshots against the combat log (skill wow-grupo-recargas). So each such ability of each member gets an
-- icon, read through PLATES sensors (one per enemy plate, per ability, shared by every member who has it): lit while any
-- enemy carries the mark, and the rising edge starts the recharge. The owner comes from the specialization (and, for a
-- talent, the inspection: ReadTalents below); two members with the same ability both light (the mark has no author we
-- can read). An enemy that comes into view already marked counts as a use: accepted (the user, 11/11: "queremos se
-- aproximar do 100% sabendo que nunca chegaremos lá"). The Radar is for Mythic+ (the user, 11/11): a party of five.
-- ⚠ Blizzard sizes the container with a secret on purpose and pre-allocates frames "to make it
-- harder to observe the transition between zero/non-zero auras": a patch may close this.
local ADDON, ns = ...
local L = ns.L

local Party = {}
ns.Party = Party

local SPELLS, SPECS, ROLE_SPEC = ns.PARTY_SPELLS, ns.PARTY_SPECS, ns.PARTY_ROLE_SPEC
local CC = ns.PARTY_CC or {}
-- Enemy plates watched per ability. 20 until the first key (11/11): the diary counted 108 plates numbered above 20 in one
-- key, so the game hands out every token up to 40. Only the plates that exist are READ (see ReadPlates), so the cost
-- follows the pull, not the 40.
local PLATES = 40
local activePlate = {}   -- [index] = true while nameplate<index> exists
local UNITS = { "player", "party1", "party2", "party3", "party4" }
local TRACKED = {}
for _, u in ipairs(UNITS) do TRACKED[u] = true end
local WIDE = 50000
local GROUP = "cd"
local GAP = 1
-- Size, side, icons per row, the player's own row and the spells come from the options window (Window.lua, the
-- Group section; user, 03/11/2026: "ter a tela de configuração dele"). Defaults: what the icons were before.
local function Cfg()
    local db = ns.db or {}
    return {
        on = db.party ~= false,
        self = db.partySelf ~= false,
        size = tonumber(db.partySize) or 30,
        perRow = tonumber(db.partyPerRow) or 6,
        -- (04/11) always on the LEFT (the user's rule of the party frame: "fixar os defensivos e burst ao lado esquerdo
        -- do frame"); the right is the casts' and the debuffs' (CastTarget.lua, Debuffs.lua)
        side = "LEFT",
        off = type(db.partyOff) == "table" and db.partyOff or {},
    }
end
local SIZE = 30   -- the size cells are built at; Resize brings them to the chosen one
-- Left of the party frames while the user compares with the other addon, which sits on the right.
local VEIL = 0.7
local TICK = 0.2
-- Like an action button (Blizzard_ActionBar/Mainline/ActionButtonTemplate.xml), without its frame: the icon under
-- the round-cornered mask, the swipe black at 0.64 inset 3/45 of the button, no edge, no bling, the game's numbers.
-- The mask art is 64 px with only the middle 40 opaque (measured on the atlas, 02/11/2026): stretched to the icon
-- it shows 40/64 of it (26 px icons came out 16 px, "pequenos, espaçados"). It is drawn 64/40 of the icon and
-- centred, so its rounded edge falls on the icon's edge; the icon's own bevel is cut by the texcoord instead.
local MASK = "UI-HUD-ActionBar-IconFrame-Mask"
local MASK_SCALE = 64 / 40
local SWIPE = 0.64
local EDGE = 0.9     -- the hairline edge, near-black
local INSET = 1
local MEASURE = 256   -- scale of the hidden frame where a bar's fill height is read as a share (see Draw)

local E = C_CurveUtil and C_CurveUtil.EvaluateColorValueFromBoolean
local T0 = math.floor(GetTime()) - 1
local function Now() return math.floor(GetTime() - T0) end

local host
local units = {}    -- [unit] = { unit, guid, class, spec, items = { t, ... } }
local zone = {}     -- [unit][signature] = sensor watching that member for those auras
local plates = {}   -- [signature of marks] = { sensor of nameplate1, ..., nameplateN }
local talentsByGUID = {}   -- [guid] = { [spellID] = true } read from the inspection (ReadTalents below)
local spare = { sensors = {}, cells = {} }
local ready, pending, queued, ticker
local meter, radial  -- radial: nil until the self-check ran, then true (clock swipe) or false (falling veil)
local stats = { reads = 0, secret = 0, errors = 0, items = 0, anchored = 0, exact = 0, exactFail = 0, cc = 0,
    plateSensors = 0, platesBeyond = 0, plateReads = 0, talentReads = 0, talentFail = 0 }

local function Fault(where, err)
    stats.errors = stats.errors + 1
    ns.Log.Error(where, err)
end

local function Ready()
    if ready ~= nil then return ready end
    if C_AddOns and C_AddOns.LoadAddOn then pcall(C_AddOns.LoadAddOn, "Blizzard_AuraContainer") end
    local ok, info = pcall(C_XMLUtil.GetTemplateInfo, "CustomAuraContainerTemplate")
    ready = (ok and info ~= nil and E ~= nil) and true or false
    ns.Log.Seen("party:template", ready)
    return ready
end

--------------------------------------------------------------------------------
-- Sensor
--------------------------------------------------------------------------------
local function Quiet(button)
    pcall(button.SetSize, button, 1, 1)
    pcall(button.SetAlpha, button, 0)
    pcall(button.EnableMouse, button, false)
end

local function NewSensor()
    local ok, c = pcall(CreateFrame, "AuraContainer", nil, host, "CustomAuraContainerTemplate")
    if not ok or not c then return Fault("party:create", c) end
    c:SetSize(1, 1)
    c:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -11, 0)  -- one pixel wide, left of the screen
    pcall(c.EnableMouse, c, false)
    local okG, err = pcall(c.AddAuraGroup, c, GROUP, "HELPFUL", {
        maxFrameCount = 1,
        candidateFilters = { includeSpellIDs = {} },
        initializeFrame = Quiet,
        layout = { elementWidth = WIDE, elementHeight = 1, elementSpacing = 0, lineSpacing = 0 },
    })
    if not okG then return Fault("party:group", err) end
    return c
end

local function Aim(c, unit, auras)
    local ids = {}
    for _, a in ipairs(auras or {}) do ids[a] = true end
    if not pcall(c.SetAuraGroupCandidateFilters, c, GROUP, { includeSpellIDs = ids }) then return false end
    pcall(c.SetUnit, c, unit or "player")
    pcall(c.SetEnabled, c, auras ~= nil)
    pcall(c.UpdateAllAuras, c)
    return true
end

-- A sensor of an enemy plate: the same geometry, on harmful auras (the marks of one ability)
local function NewPlateSensor()
    local ok, c = pcall(CreateFrame, "AuraContainer", nil, host, "CustomAuraContainerTemplate")
    if not ok or not c then return Fault("party:plate", c) end
    c:SetSize(1, 1)
    c:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -11, 0)
    pcall(c.EnableMouse, c, false)
    local okG, err = pcall(c.AddAuraGroup, c, GROUP, "HARMFUL", {
        maxFrameCount = 1,
        candidateFilters = { includeSpellIDs = {} },
        initializeFrame = Quiet,
        layout = { elementWidth = WIDE, elementHeight = 1, elementSpacing = 0, lineSpacing = 0 },
    })
    if not okG then return Fault("party:plategroup", err) end
    return c
end

local function TakeSensor(unit, auras)
    local c = table.remove(spare.sensors) or NewSensor()
    if c and Aim(c, unit, auras) then return c end
    if c then spare.sensors[#spare.sensors + 1] = c end
end

local function DropSensor(c)
    if not c then return end
    Aim(c, nil, nil)
    spare.sensors[#spare.sensors + 1] = c
end

--------------------------------------------------------------------------------
-- Cell: icon, glow, two veils (teammates), a Cooldown frame (the player)
--------------------------------------------------------------------------------
local function NewVeil(cell)
    local bar = CreateFrame("StatusBar", nil, cell)
    bar:SetAllPoints(cell.icon)
    bar:SetOrientation("VERTICAL")
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    bar:SetStatusBarColor(0, 0, 0, VEIL)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    bar:SetAlpha(0)
    return bar
end

-- A hidden bar one unit tall in a frame scaled by MEASURE: its fill texture's height IS the share filled,
-- read back as a (secret) number and handed to the radial texture, which accepts secrets.
local function NewMeasure()
    local bar = CreateFrame("StatusBar", nil, meter)
    bar:SetSize(1 / MEASURE, 1)
    bar:SetPoint("BOTTOMLEFT", meter, "BOTTOMLEFT", 0, 0)
    bar:SetOrientation("VERTICAL")
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    bar:SetStatusBarColor(0, 0, 0, 0)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    return bar
end

local function NewShade(cell)
    local shade = CreateFrame("Frame", nil, cell)
    shade:SetAllPoints()
    shade:SetFrameLevel(cell:GetFrameLevel() + 1)
    shade:SetAlpha(0)
    local dim = shade:CreateTexture(nil, "ARTWORK")
    dim:SetPoint("TOPLEFT", cell.icon, "TOPLEFT", INSET, -INSET)
    dim:SetPoint("BOTTOMRIGHT", cell.icon, "BOTTOMRIGHT", -INSET, INSET)
    dim:SetTexture("Interface\\Buttons\\WHITE8X8")
    dim:SetVertexColor(0, 0, 0, SWIPE)
    pcall(dim.SetRotation, dim, math.pi)
    pcall(dim.SetRadialProgressBarReverse, dim, true)
    pcall(dim.SetRadialProgressBarPercent, dim, 0)
    shade.dim = dim
    return shade
end

-- The look of every icon of the addon (party cooldowns, the cast mark's spell): the action button's rounded mask
-- and a hairline edge of one SCREEN pixel. The mask art is 64 px with the middle 40 opaque (lesson L-045), so it
-- is drawn 64/40 of the icon, centred; the size is set BEFORE the mask is attached.
function Party.Round(holder, icon, size)
    icon:SetTexCoord(0.06, 0.94, 0.06, 0.94)
    local mask = holder:CreateMaskTexture()
    mask:SetAtlas(MASK)
    mask:SetSize(size * MASK_SCALE, size * MASK_SCALE)
    mask:SetPoint("CENTER", icon, "CENTER", 0, 0)
    icon:AddMaskTexture(mask)
    -- A hairline edge (user, 02/11/2026: "uma leve, mínima bordinha"): one SCREEN pixel of near-black behind the
    -- icon, with the same rounded mask, so the icon stands out on a busy background at any UI scale.
    local okP, px = pcall(function() return PixelUtil.GetPixelToUIUnitFactor() / holder:GetEffectiveScale() end)
    px = (okP and type(px) == "number" and px > 0) and px or 1
    local edge = holder:CreateTexture(nil, "BACKGROUND")
    edge:SetColorTexture(0, 0, 0, EDGE)
    edge:SetPoint("TOPLEFT", icon, "TOPLEFT", -px, px)
    edge:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", px, -px)
    local edgeMask = holder:CreateMaskTexture()
    edgeMask:SetAtlas(MASK)
    edgeMask:SetSize((size + 2 * px) * MASK_SCALE, (size + 2 * px) * MASK_SCALE)
    edgeMask:SetPoint("CENTER", icon, "CENTER", 0, 0)
    edge:AddMaskTexture(edgeMask)
    holder.edge, holder.px, holder.mask, holder.edgeMask = edge, px, mask, edgeMask
end

local function NewCell()
    local cell = CreateFrame("Frame", nil, host)
    cell:SetSize(SIZE, SIZE)
    cell.icon = cell:CreateTexture(nil, "ARTWORK")
    cell.icon:SetAllPoints()
    cell.icon:SetTexCoord(0.06, 0.94, 0.06, 0.94)
    Party.Round(cell, cell.icon, SIZE)
    cell.veil = { NewVeil(cell), NewVeil(cell) }
    cell.shade = { NewShade(cell), NewShade(cell) }
    cell.meas = { NewMeasure(), NewMeasure() }
    cell.cd = CreateFrame("Cooldown", nil, cell, "CooldownFrameTemplate")
    cell.cd:SetPoint("TOPLEFT", cell.icon, "TOPLEFT", INSET, -INSET)
    cell.cd:SetPoint("BOTTOMRIGHT", cell.icon, "BOTTOMRIGHT", -INSET, INSET)
    cell.cd:SetSwipeColor(0, 0, 0, SWIPE)
    cell.cd:SetDrawEdge(false)
    cell.cd:SetDrawBling(false)
    cell.cd:SetHideCountdownNumbers(false)
    -- above the veils and the swipe (child frames draw over their parent's textures): lit while the effect is up
    local top = CreateFrame("Frame", nil, cell)
    top:SetAllPoints()
    top:SetFrameLevel(cell:GetFrameLevel() + 4)
    cell.glow = top:CreateTexture(nil, "OVERLAY")
    cell.glow:SetTexture("Interface\\Buttons\\CheckButtonHilight")
    cell.glow:SetBlendMode("ADD")
    cell.glow:SetAllPoints()
    cell.glow:SetAlpha(0)
    cell:SetScript("OnEnter", function(self)
        if not self.spell then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetSpellByID(self.spell)
        GameTooltip:Show()
    end)
    cell:SetScript("OnLeave", function() GameTooltip:Hide() end)
    cell:SetMouseClickEnabled(false)
    return cell
end

local function ClearCell(cell)
    cell:Hide()
    cell.glow:SetAlpha(0)
    for k = 1, 2 do
        cell.veil[k]:SetAlpha(0)
        cell.shade[k]:SetAlpha(0)
    end
    pcall(cell.cd.Clear, cell.cd)
end

--------------------------------------------------------------------------------
-- Secret folding: "any of these lit" without looking at any of them
--------------------------------------------------------------------------------
-- a when any boolean in `list` is true, b otherwise (all secrets in, a secret out).
local function Pick(list, a, b)
    local r = b
    for i = 1, #list do r = E(list[i], a, r) end
    return r
end

--------------------------------------------------------------------------------
-- Time slots (teammates)
--------------------------------------------------------------------------------
local function Reset(t, n)
    t.u = math.max(1, math.ceil(t.cd / 254))
    t.slot = { { c = 0, v = 0, epoch = n }, { c = 0, v = 0, epoch = n } }
    t.cur, t.prev = 1, nil
end

local function Draw(t)
    local cell = t.cell
    local now = GetTime() - T0
    local span = t.cd / (255 * t.u)
    for k = 1, 2 do
        local sl, bar = t.slot[k], cell.veil[k]
        -- fill = (c - m) / span = remaining / cd, with the use at epoch + (255c - 1) u
        local m = (now - sl.epoch - t.cd + t.u) / (255 * t.u)
        local ok, err = pcall(function()
            if radial then
                local meas = cell.meas[k]
                meas:SetMinMaxValues(m, m + span)
                meas:SetValue(sl.c)
                cell.shade[k].dim:SetRadialProgressBarPercent(meas:GetStatusBarTexture():GetHeight())
                cell.shade[k]:SetAlpha(sl.v)
                bar:SetAlpha(0)
            else
                bar:SetMinMaxValues(m, m + span)
                bar:SetValue(sl.c)
                bar:SetAlpha(sl.v)
            end
        end)
        if not ok then Fault("party:draw", err) end
    end
end

local function Roll(t, n)
    if n - t.slot[t.cur].epoch < t.cd then return end
    t.cur = 3 - t.cur
    local sl = t.slot[t.cur]
    sl.c, sl.v, sl.epoch = 0, 0, n
end

-- A crowd-control icon: only the plates that exist are read; "was lit before" is kept per plate, so a plate coming or
-- going does not cost the edge of the others. A plate that appears already marked counts as a use (accepted).
local function ReadPlates(t, n)
    local lits, prev, now = {}, {}, {}
    local before = t.prevBy or {}
    for i, s in ipairs(t.sensors) do
        if activePlate[i] then
            local ok, lit = pcall(s.IsMouseOver, s, 1e5, -1e5, 0, 0)
            if not ok then return Fault("party:read", lit) end
            stats.reads, stats.plateReads = stats.reads + 1, stats.plateReads + 1
            if issecretvalue(lit) then stats.secret = stats.secret + 1 end
            lits[#lits + 1] = lit
            now[i] = lit
            if before[i] ~= nil then prev[#prev + 1] = before[i] end
        end
    end
    t.prevBy = now
    local okG, errG = pcall(function() t.cell.glow:SetAlpha(Pick(lits, 1, 0)) end)
    if not okG then Fault("party:glow", errG) end
    if t.exact or t.dyn or #lits == 0 then return end
    Roll(t, n)
    local sl, other = t.slot[t.cur], t.slot[3 - t.cur]
    local stamp = math.min(254, math.max(1, math.floor((n - sl.epoch) / t.u) + 1)) / 255
    local okE, err = pcall(function()
        sl.c = Pick(lits, Pick(prev, sl.c, stamp), sl.c)
        sl.v = Pick(lits, Pick(prev, sl.v, 1), sl.v)
        other.v = Pick(lits, Pick(prev, other.v, 0), other.v)
    end)
    if not okE then Fault("party:edge", err) end
end

local function Read(t, n)
    if t.plateSig then return ReadPlates(t, n) end
    local lits = {}
    for i, s in ipairs(t.sensors) do
        local ok, lit = pcall(s.IsMouseOver, s, 1e5, -1e5, 0, 0)
        if not ok then return Fault("party:read", lit) end
        stats.reads = stats.reads + 1
        if issecretvalue(lit) then stats.secret = stats.secret + 1 end
        lits[i] = lit
    end
    local okG, errG = pcall(function() t.cell.glow:SetAlpha(Pick(lits, 1, 0)) end)
    if not okG then Fault("party:glow", errG) end
    if t.exact then return end
    Roll(t, n)
    local prev = t.prev
    t.prev = lits
    if prev == nil or #prev ~= #lits then return end  -- first look: an effect already up is not a use we saw
    local sl, other = t.slot[t.cur], t.slot[3 - t.cur]
    local stamp = math.min(254, math.max(1, math.floor((n - sl.epoch) / t.u) + 1)) / 255
    local okE, err = pcall(function()
        sl.c = Pick(lits, Pick(prev, sl.c, stamp), sl.c)
        sl.v = Pick(lits, Pick(prev, sl.v, 1), sl.v)
        other.v = Pick(lits, Pick(prev, other.v, 0), other.v)
    end)
    if not okE then Fault("party:edge", err) end
end

function Party.ReadAll()
    queued = false
    local n = Now()
    for _, u in ipairs(UNITS) do
        local rec = units[u]
        if rec then
            for _, t in ipairs(rec.items) do
                if #t.sensors > 0 then Read(t, n) end
                if not t.exact then Draw(t) end
            end
        end
    end
end

--------------------------------------------------------------------------------
-- The player's exact recharge
--------------------------------------------------------------------------------
local function Exact(t)
    local d
    if t.ch > 1 then
        local ok, got = pcall(C_Spell.GetSpellChargeDuration, t.id)
        if ok then d = got end
    end
    if not d then
        local ok, got = pcall(C_Spell.GetSpellCooldownDuration, t.id, true)
        if ok then d = got end
    end
    local ok = d and pcall(t.cell.cd.SetCooldownFromDurationObject, t.cell.cd, d, true)
    if ok then stats.exact = stats.exact + 1 else stats.exactFail = stats.exactFail + 1 end
end

function Party.ExactAll()
    local rec = units.player
    for _, t in ipairs(rec and rec.items or {}) do Exact(t) end
end

--------------------------------------------------------------------------------
-- Which spells, for whom
--------------------------------------------------------------------------------
-- The game keeps the specialization of the LAST inspected unit only: inspecting the next teammate (ours or
-- another addon's NotifyInspect) makes GetInspectSpecialization of the others return 0 again. What was learned
-- is kept per GUID, or the icons vanish and come back with every inspection (user, 02/11/2026).
local specByGUID = {}
local function SpecOf(unit, guid)
    if unit == "player" then
        local i = C_SpecializationInfo.GetSpecialization()
        return i and C_SpecializationInfo.GetSpecializationInfo(i) or nil, true
    end
    local ok, id = pcall(C_SpecializationInfo.GetInspectSpecialization, unit)
    if ok and not issecretvalue(id) and type(id) == "number" and id > 0 and guid then specByGUID[guid] = id end
    local known = guid and specByGUID[guid]
    if known then return known, true end
end

-- The spec to show: the real one, or the one the role says while the real one is not known.
local function ShownSpec(unit, class, guid)
    local spec, sure = SpecOf(unit, guid)
    if spec then return spec, sure end
    local ok, role = pcall(UnitGroupRolesAssigned, unit)
    if ok and type(role) == "string" and not issecretvalue(role) then
        local by = ROLE_SPEC[class]
        if by and by[role] then return by[role], false end
    end
end

local function Known(id)
    local ok, yes = pcall(C_SpellBook.IsSpellKnown, id)
    return ok and yes == true
end

-- (16/11) a member's level (the WoW Forever's spells are learned by level); nil when the game does not say
local function UnitLvl(unit)
    local ok, l = pcall(UnitLevel, unit)
    if ok and type(l) == "number" and not issecretvalue(l) and l > 0 then return l end
end

-- The icon to show: the talent that replaces the spell (Sentinel for the Protection Paladin's Avenging Wrath).
local function Face(id, sp, spec, isPlayer)
    if isPlayer then
        local ok, ov = pcall(C_Spell.GetOverrideSpell, id)
        if ok and type(ov) == "number" and not issecretvalue(ov) and ov ~= id then return ov end
    end
    if sp.show then
        if not sp.showSpecs then return sp.show end
        for _, s in ipairs(sp.showSpecs) do if s == spec then return sp.show end end
    end
    return id
end

local function Signature(auras)
    local a = {}
    for i, x in ipairs(auras) do a[i] = x end
    table.sort(a)
    return table.concat(a, ",")
end

--------------------------------------------------------------------------------
-- Anchors: the Blizzard party frames (raid-style or classic), found by their unit attribute
--------------------------------------------------------------------------------
-- (19/11, the user: the icons did not show with a UI that hides the game's party frames and draws its own) Any other
-- group frame on screen: a visible unit button (the game's secure unit template) whose "unit" attribute is the player
-- or a party member, next to the other members' frames. Only where it is and which unit it shows are read -- never
-- another addon's data, and nothing changes when there is none. Found again when the group or the screen changes.
local GROUP_UNITS = { player = true, party1 = true, party2 = true, party3 = true, party4 = true }
local others, othersSolo = {}, nil

local function UnitAttr(f)
    if f:IsForbidden() or not f.GetAttribute then return nil end
    local ok, u = pcall(f.GetAttribute, f, "unit")
    if ok and type(u) == "string" and not issecretvalue(u) then return u:lower() end
end

---Really seen: shown with its parents, not see-through, its middle on the screen. (19/11) A UI that draws its own
---group frames can leave the game's "visible" for the game but out of sight: the Radar anchored to those.
local function Seen(f)
    if not f then return false end
    -- (19/11, in the game: 31 errors "boolean test on a secret boolean value") the answer may come blocked
    local okV, vis = pcall(f.IsVisible, f)
    if not okV or issecretvalue(vis) or not vis then return false end
    local a = f.GetEffectiveAlpha and f:GetEffectiveAlpha()
    if type(a) == "number" and not issecretvalue(a) and a < 0.05 then return false end
    local x, y = f:GetCenter()
    if type(x) == "number" and type(y) == "number" and not issecretvalue(x) and not issecretvalue(y) then
        local s, us = f:GetEffectiveScale(), UIParent:GetEffectiveScale()
        local w, h = UIParent:GetWidth(), UIParent:GetHeight()
        if type(s) == "number" and type(us) == "number" and type(w) == "number" and type(h) == "number" and us > 0 then
            x, y = x * s / us, y * s / us
            if x < 0 or y < 0 or x > w or y > h then return false end
        end
    end
    return true
end
Party.Seen = Seen

---The game's own party frames that are really seen: { [unit] = frame }, or nil.
local function GameFrames()
    local out, any = {}, false
    for _, h in ipairs({ _G.CompactPartyFrame, _G.PartyFrame }) do
        if h and Seen(h) then
            for _, fr in ipairs({ h:GetChildren() }) do
                local u = UnitAttr(fr)
                if u and Seen(fr) and not out[u] then
                    out[u] = fr
                    any = true
                end
            end
        end
    end
    return any and out or nil
end

---Looks over every frame for the group's unit buttons; the ones sharing a parent with a teammate's are the group
---frames (the player's own unit frame, the portrait, is apart and left out).
function Party.FindOthers()
    others, othersSolo = {}, nil
    if type(EnumerateFrames) ~= "function" then return others end
    local game = GameFrames()
    local found, groupParents = {}, {}
    if not game then
        -- (19/11, in the game: 11 errors "calling IsObjectType on bad self (Attempt to access forbidden object from
        -- code tainted by an AddOn)" on another addon's aura frame that IsForbidden called fine) every question about
        -- a frame goes inside pcall: a frame the game refuses is left out, never an error
        local function Probe(fr)
            if fr:IsForbidden() or not (fr.IsObjectType and fr:IsObjectType("Button")) then return nil end
            local u = UnitAttr(fr)
            if u and GROUP_UNITS[u] and fr:GetWidth() >= 30 and fr:GetHeight() >= 14 and Seen(fr) then
                return u, fr:GetParent()
            end
        end
        local f = EnumerateFrames()
        while f do
            local ok, u, parent = pcall(Probe, f)
            if ok and u then
                found[#found + 1] = { f, u }
                if u ~= "player" and parent then groupParents[parent] = true end
            end
            f = EnumerateFrames(f)
        end
    end
    -- (19/11, in the game) the biggest of each unit wins: a UI can mark other buttons with "player" too (a buff
    -- reminder icon at the top of the screen took the paladin's cooldowns there); outside the group frames, only a
    -- unit frame's shape (wider than tall) counts as the player's
    local function area(fr) return fr:GetWidth() * fr:GetHeight() end
    for _, x in ipairs(found) do
        local fr, u = x[1], x[2]
        if groupParents[fr:GetParent()] then
            if not others[u] or area(fr) > area(others[u]) then others[u] = fr end
        elseif u == "player" and fr:GetWidth() > fr:GetHeight() then
            if not othersSolo or area(fr) > area(othersSolo) then othersSolo = fr end
        end
    end
    -- the diary (development): what the search found, and how the game's own frames stood, once per change
    local seen = {}
    for u in pairs(others) do seen[#seen + 1] = u end
    table.sort(seen)
    local function state(h)
        if not h then return "none" end
        local a = h.GetEffectiveAlpha and h:GetEffectiveAlpha()
        local x, y = h:GetCenter()
        return ("vis=%s a=%s at=%s,%s"):format(tostring(h:IsVisible()), type(a) == "number" and ("%.2f"):format(a) or "?",
            type(x) == "number" and math.floor(x) or "?", type(y) == "number" and math.floor(y) or "?")
    end
    local line = ("others game=%s buttons=%d group=%s solo=%s | compact %s | classic %s"):format(
        tostring(game ~= nil), #found, table.concat(seen, ","), tostring(othersSolo ~= nil),
        state(_G.CompactPartyFrame), state(_G.PartyFrame))
    if line ~= Party.lastOthers then
        Party.lastOthers = line
        ns.Log.Event(line)
    end
    return others
end

---The group frames: { [unit] = frame } (the game's when really seen, else any other on screen), and whether they are
---the game's.
function Party.GroupFrames()
    local game = GameFrames()
    if game then return game, true end
    local out = {}
    for u, fr in pairs(others) do
        if Seen(fr) and UnitAttr(fr) == u then out[u] = fr end
    end
    return out, false
end

-- (20/11, the user's print: "O POSICIONAMENTO DO RADAR AINDA TA MUITO BUGADO") another addon's unit button may draw
-- outside itself -- a round portrait left of the bar -- and the icons anchored to the button's edge sat on it. The
-- game's Frame:GetBoundsRect (the frame with all it draws; its own UI notes the art "always extends outside") gives
-- how far the drawing passes each edge. Only for frames that are not the game's (those already sit right).
local OVERHANG_MAX = 150

---How far another addon's frame draws past its left and right edges, in `rel`'s units: left, right (>= 0).
local function num(v) return type(v) == "number" and not issecretvalue(v) end

-- (20/11, in the game: no change) WoW Forever gives a frame whose bar shows blocked values a BLOCKED rect: the bounds
-- came back secret and the icons stayed on the portrait. The second way reads what the other addon wrote itself: the
-- shown children ANCHORED to the frame's left or right edge, with their size ("CENTER" of a 64 ring on the "LEFT" edge:
-- 32 past it). Plain numbers of the other addon's code, never a blocked value.
local H_OF = { LEFT = 0, TOPLEFT = 0, BOTTOMLEFT = 0, CENTER = 0.5, TOP = 0.5, BOTTOM = 0.5, RIGHT = 1, TOPRIGHT = 1,
               BOTTOMRIGHT = 1 }
local function ByAnchors(f)
    local left, right = 0, 0
    local ok, kids = pcall(function() return { f:GetChildren() } end)
    if not ok then return 0, 0 end
    for _, c in ipairs(kids) do
        local okC, shown, w = pcall(function() return c:IsShown(), c:GetWidth() end)
        if okC and shown == true and num(w) and w > 0 then
            for i = 1, (c:GetNumPoints() or 0) do
                local okP, point, relTo, relPoint, x = pcall(c.GetPoint, c, i)
                if okP and relTo == f and num(x) and H_OF[point] and type(relPoint) == "string" then
                    local edgeOfChild = x - H_OF[point] * w             -- its left edge from the anchor's x
                    if relPoint:find("LEFT") then
                        left = math.max(left, -edgeOfChild)
                    elseif relPoint:find("RIGHT") then
                        right = math.max(right, edgeOfChild + w)
                    end
                end
            end
        end
    end
    return left, right
end

---How far another addon's frame draws past its left and right edges, in `rel`'s units: left, right (>= 0).
function Party.Overhang(f, rel)
    if not (f and others) then return 0, 0 end
    local mine = f == othersSolo
    for _, fr in pairs(others) do if fr == f then mine = true end end
    if not mine then return 0, 0 end
    local left, right = ByAnchors(f)
    local how = "anchors"
    local ok, l, _, w = pcall(f.GetBoundsRect, f)
    local okE, fl, fr_ = pcall(function() return f:GetLeft(), f:GetRight() end)
    if ok and okE and num(l) and num(w) and num(fl) and num(fr_) then
        left, right = math.max(left, fl - l), math.max(right, (l + w) - fr_)
        how = "bounds"
    end
    if left > OVERHANG_MAX then left = 0 end
    if right > OVERHANG_MAX then right = 0 end
    -- the diary: how it was measured and how much (left/right)
    ns.Log.Seen("party:overhang", ("%s %d/%d"):format(how, math.floor(left + 0.5), math.floor(right + 0.5)))
    local s1, s2 = f:GetEffectiveScale(), rel and rel:GetEffectiveScale() or 1
    if type(s1) ~= "number" or type(s2) ~= "number" or s2 <= 0 then return left, right end
    return left * s1 / s2, right * s1 / s2
end

local function FrameFor(unit, groupOnly)
    -- CompactPartyFrame is made by the client's XML (Blizzard_CompactRaidFrames reads it as a global).
    local CompactPartyFrame = _G.CompactPartyFrame
    local frames, blizzard = Party.GroupFrames()
    if frames[unit] then return frames[unit] end
    if not groupOnly and unit == "player" then
        if Seen(PlayerFrame) and not (CompactPartyFrame and blizzard) then
            return PlayerFrame
        end
        if not blizzard and othersSolo and Seen(othersSolo) then return othersSolo end
    end
end

---(27/11) The player's OWN frame (the portrait one), apart from the group frames: the game's PlayerFrame when really
---seen, else the one another UI draws (FindOthers, by the unit attribute). Returns the frame and whether it is the game's.
function Party.SoloFrame()
    local pf = rawget(_G, "PlayerFrame")
    if pf and Seen(pf) then return pf, true end
    if not othersSolo then Party.FindOthers() end
    if othersSolo and Seen(othersSolo) then return othersSolo, false end
end

-- A cell at another size: the cell, and both rounded masks in the art's proportion (lesson L-045).
function Party.Resize(cell, size)
    if cell.size == size then return end
    cell.size = size
    cell:SetSize(size, size)
    if cell.mask then cell.mask:SetSize(size * MASK_SCALE, size * MASK_SCALE) end
    if cell.edgeMask then
        local px = cell.px or 1
        cell.edgeMask:SetSize((size + 2 * px) * MASK_SCALE, (size + 2 * px) * MASK_SCALE)
    end
end

local function Place(rec)
    local f = FrameFor(rec.unit)
    -- The block of icons is centred on the frame's middle line (user, 02/11/2026: "sempre tente centralizar os
    -- icones na linha central dos frames dos jogadores"): one row sits on the line, two rows straddle it.
    local cfg = Cfg()
    local size, perRow = cfg.size, cfg.perRow
    local rows = math.ceil(#rec.items / perRow)
    local top = (rows * size + (rows - 1) * GAP) / 2
    for i, t in ipairs(rec.items) do
        local cell = t.cell
        cell:ClearAllPoints()
        Party.Resize(cell, size)
        if f then
            local row, col = math.floor((i - 1) / perRow), (i - 1) % perRow
            local oL, oR = Party.Overhang(f, cell)
            local x = 3 + col * (size + GAP) + (cfg.side == "LEFT" and oL or oR)
            local y = top - row * (size + GAP) - size / 2   -- the cell's own middle, above (+) or below the line
            if cfg.side == "LEFT" then
                cell:SetPoint("RIGHT", f, "LEFT", -x, y)
            else
                cell:SetPoint("LEFT", f, "RIGHT", x, y)
            end
            cell:Show()
        else
            cell:Hide()
        end
    end
    if f then stats.anchored = stats.anchored + 1 end
end

--------------------------------------------------------------------------------
-- Build (out of combat only)
--------------------------------------------------------------------------------
local function Release(rec)
    for _, t in ipairs(rec.items) do
        DropSensor(t.own)
        ClearCell(t.cell)
        spare.cells[#spare.cells + 1] = t.cell
    end
    rec.items = {}
end

-- The key of a spell's box in the options (Window.lua's spell list): per specialization.
function Party.OffKey(spec, id) return spec .. ":" .. id end

-- Whether a member has an ability: the player by his spellbook; a teammate by the specialization and, for a talent, by
-- what the inspection read (nothing read yet: not shown, rather than an icon for a talent he may not have).
local function HasCC(rec, e, spec, isPlayer)
    if e.specs then
        local ok = false
        for _, s in ipairs(e.specs) do if s == spec then ok = true end end
        if not ok then return false end
    end
    if isPlayer then
        if Known(e.id) then return true end
        for _, a in ipairs(e.also or {}) do if Known(a) then return true end end
        return false
    end
    -- (16/11) the WoW Forever: a teammate below the level of the lowest rank does not have it yet
    if e.lvl then
        local lv = UnitLvl(rec.unit)
        if lv and lv < e.lvl then return false end
    end
    if not e.talent then return true end
    -- (13/11) a talent elsewhere, a spell of this specialization (Thunderstorm for the Elemental): no talent to find
    for _, s in ipairs(e.free or {}) do if s == spec then return true end end
    local known = rec.guid and talentsByGUID[rec.guid]
    if not known then return false end
    if known[e.id] then return true end
    for _, a in ipairs(e.also or {}) do if known[a] then return true end end
    return false
end

---(12/11) The recharge of a crowd control for a teammate: the table's, changed by the talents the inspection found
---(Data/CrowdControl.lua `mods`: the game's value for each rank; flat first, then percent, as the game does). Without
---the inspection, the table's. The player's own is the game's exact clock and does not come here.
---Returns the recharge in seconds and the charges (`charges`: a talent's extra charges, Death's Echo).
function Party.CCCooldown(e, known, spec)
    local flat, pct, extra = 0, 0, 0
    for _, m in ipairs(e.mods or {}) do
        local rank = known and known[m.t]
        local okSpec = not m.specs
        for _, s in ipairs(m.specs or {}) do if s == spec then okSpec = true end end
        if type(rank) == "number" and rank > 0 and okSpec then
            local list = m.flat or m.pct or m.charges
            local v = list[math.min(rank, #list)] or 0
            if m.flat then flat = flat + v elseif m.pct then pct = pct + v else extra = extra + v end
        end
    end
    return math.max(1, math.floor((e.cd + flat) * (1 + pct / 100) + 0.5)), (e.ch or 1) + extra
end

-- (16/11) THE WOW FOREVER: a spell has ranks, each its own id, learned at a level (Data/Forever/Spells.lua `ranks`,
-- `lvl`). The user, a low-level Druid: "tá aparecendo tranquilidade, pele de arvore, regeneração e etc, que nem tenho
-- ainda". The player: the highest rank the spellbook knows, none = no icon. A teammate: the highest rank their level
-- allows (their level is not known: the entry's own cast, as before). The entry without `ranks` (the retail) is its cast.
---Returns the rank to follow and its index in `entry.ranks`, or nil when the member does not have the spell yet.
function Party.Rank(entry, unit, isPlayer)
    local ranks = entry.ranks
    if not ranks then return entry[1] end
    if isPlayer then
        for i = #ranks, 1, -1 do if Known(ranks[i]) then return ranks[i], i end end
        return nil
    end
    local lv = UnitLvl(unit)
    if not lv then return entry[1], #ranks end
    for i = #ranks, 1, -1 do
        if (entry.lvl and entry.lvl[i] or 0) <= lv then return ranks[i], i end
    end
    return nil
end

---The spell's data for a rank: a lower rank may be cast too, so the sensor watches the auras of every rank up to it.
local function RankedSpell(entry, n, sp)
    if not (entry.ranks and n and n > 1) then return sp end
    local aur, seen = {}, {}
    for j = 1, n do
        for _, a in ipairs((SPELLS[entry.ranks[j]] or {}).auras or {}) do
            if not seen[a] then seen[a] = true aur[#aur + 1] = a end
        end
    end
    return setmetatable({ auras = aur }, { __index = sp })
end

local function Fill(rec, list, spec)
    local isPlayer = rec.unit == "player"
    local off = Cfg().off
    -- (05/11) "a ascendência tá aparecendo duas vezes": a talent turns the Enhancement Shaman's Doom Winds button into
    -- Ascendance (the game's GetOverrideSpell(384352) = 114051, read in the diary), and Ascendance is in the list too.
    -- One icon per spell shown: the first entry that shows it keeps it.
    local shown = {}
    for _, entry in ipairs(list) do
        local key, cd, ch = entry[1], entry[2], entry[3]
        local id, n = Party.Rank(entry, rec.unit, isPlayer)
        local sp = id and SPELLS[id]
        local wanted = sp and not (sp.own and not isPlayer) and not off[Party.OffKey(spec, key)]
        if wanted and isPlayer and sp.gate then wanted = Known(id) or (sp.show and Known(sp.show)) end
        if wanted then sp = RankedSpell(entry, n, sp) end
        local face = wanted and Face(id, sp, spec, isPlayer)
        if wanted and shown[face] then
            wanted = false
            if ns.Log.enabled then ns.Log.Event(("left %s same icon: id=%d shows %d, already there"):format(rec.unit, id, face)) end
        end
        if wanted then
            shown[face] = true
            local cell = table.remove(spare.cells) or NewCell()
            local t = { id = id, cd = cd, ch = ch, cell = cell, exact = isPlayer, sensors = {},
                sig = sp.zone and Signature(sp.auras) or nil, others = sp.others, auras = sp.auras }
            -- the caster's own aura (a zone spell reads the caster through the shared zone sensors)
            if not sp.own and not sp.zone and not sp.others then t.own = TakeSensor(rec.unit, sp.auras) end
            cell.spell = face
            cell.icon:SetTexture(C_Spell.GetSpellTexture(face))
            -- (05/11) "a ascendência tá aparecendo duas vezes": which spell of the list each icon is, and which one the
            -- game told us to show in its place (GetOverrideSpell), so a doubled icon names its source
            if isPlayer and ns.Log.enabled then ns.Log.Event(("left player spec=%s id=%d face=%d"):format(tostring(spec), id, face)) end
            Reset(t, Now())
            rec.items[#rec.items + 1] = t
        end
    end
    -- the crowd control of the member's class, by its mark on the enemy (after the defensives and bursts)
    for _, e in ipairs(CC[rec.class or ""] or {}) do
        if not shown[e.id] and not off[Party.OffKey(spec, e.id)] and HasCC(rec, e, spec, isPlayer) then
            shown[e.id] = true
            local cell = table.remove(spare.cells) or NewCell()
            local cd, ch, dyn = e.cd, e.ch, nil
            if not isPlayer then
                local known = rec.guid and talentsByGUID[rec.guid]
                cd, ch = Party.CCCooldown(e, known, spec)
                dyn = e.dyn
                for _, tid in ipairs(e.dynT or {}) do if known and known[tid] then dyn = true end end
            end
            -- dyn: other spells shorten it as they are cast, hidden in a teammate -> it lights, no recharge claimed
            local t = { id = e.id, cd = cd, ch = ch, cell = cell, exact = isPlayer, sensors = {},
                plateSig = Signature(e.marks), marks = e.marks, cc = true, dyn = dyn }
            cell.spell = e.id
            cell.icon:SetTexture(C_Spell.GetSpellTexture(e.id))
            Reset(t, Now())
            rec.items[#rec.items + 1] = t
        end
    end
end

-- One sensor per (member, auras) for the effects that land on someone else; every icon reads them all.
local function AimZones()
    local want = {}
    for _, u in ipairs(UNITS) do
        for _, t in ipairs(units[u] and units[u].items or {}) do
            if t.sig then want[t.sig] = t.auras end
        end
    end
    for _, u in ipairs(UNITS) do
        zone[u] = zone[u] or {}
        local here = UnitExists(u) and IsInGroup() and not IsInRaid()
        for sig, c in pairs(zone[u]) do
            if not want[sig] or not here then
                DropSensor(c)
                zone[u][sig] = nil
            end
        end
        if here then
            for sig, auras in pairs(want) do
                if not zone[u][sig] then zone[u][sig] = TakeSensor(u, auras) end
            end
        end
    end
    for _, u in ipairs(UNITS) do
        for _, t in ipairs(units[u] and units[u].items or {}) do
            local list = {}
            if t.plateSig then
                for i, c in ipairs(plates[t.plateSig] or {}) do list[i] = c end
            end
            if t.own then list[1] = t.own end
            if t.sig then
                for _, v in ipairs(UNITS) do
                    local s = zone[v] and zone[v][t.sig]
                    if s and not (t.others and v == u) then list[#list + 1] = s end
                end
            end
            if #list ~= #t.sensors then t.prev = nil end
            t.sensors = list
        end
    end
end

-- One sensor per (enemy plate, ability with a mark) wanted by any member; out of combat only (Build).
local function AimPlates()
    local want = {}
    local inGroup = IsInGroup() and not IsInRaid()
    for _, u in ipairs(UNITS) do
        for _, t in ipairs(units[u] and units[u].items or {}) do
            if t.plateSig and inGroup then want[t.plateSig] = t.marks end
        end
    end
    spare.plates = spare.plates or {}
    for sig, list in pairs(plates) do
        if not want[sig] then
            for _, c in ipairs(list) do
                pcall(c.SetEnabled, c, false)
                spare.plates[#spare.plates + 1] = c
            end
            plates[sig] = nil
        end
    end
    local n = 0
    for sig, marks in pairs(want) do
        if not plates[sig] then
            local list, ids = {}, {}
            for _, m in ipairs(marks) do ids[m] = true end
            for i = 1, PLATES do
                local c = table.remove(spare.plates) or NewPlateSensor()
                if not c then break end
                pcall(c.SetAuraGroupCandidateFilters, c, GROUP, { includeSpellIDs = ids })
                pcall(c.SetUnit, c, "nameplate" .. i)
                pcall(c.SetEnabled, c, true)
                pcall(c.UpdateAllAuras, c)
                list[i] = c
            end
            plates[sig] = list
        end
        n = n + #plates[sig]
    end
    stats.plateSensors = n
    for i = 1, PLATES do activePlate[i] = UnitExists("nameplate" .. i) or nil end
end

---An enemy plate came or went: its sensors read the new unit (allowed in combat: 1,300 times in a key, no error).
function Party.PlateChanged(unit)
    if type(unit) ~= "string" or issecretvalue(unit) then return end
    local i = tonumber(unit:match("^nameplate(%d+)$"))
    if not i then return end
    if i > PLATES then stats.platesBeyond = stats.platesBeyond + 1 return end
    activePlate[i] = UnitExists(unit) or nil
    for _, list in pairs(plates) do
        local c = list[i]
        if c then pcall(c.UpdateAllAuras, c) end
    end
end

-- Self-check of the clock swipe: a bar set to a KNOWN share must read back that share. If it does not (scale
-- clamped, layout not resolved, API missing), the icons keep the falling veil. The answer goes to the diary.
function Party.Probe()
    local probe = NewMeasure()
    local tex = probe:GetStatusBarTexture()
    if not (tex and tex.GetHeight and host.CreateTexture) then radial = false return end
    local test = host:CreateTexture()
    if not (test.SetRadialProgressBarPercent and test.SetRadialProgressBarReverse) then
        radial = false
        ns.Log.Seen("party:radial", "no-api")
        return
    end
    probe:SetValue(0.25)
    -- (04/11) every session of the diary read "off 0": the fill had no height yet at 0.5 s. Read again later (the
    -- layout may not be resolved), and write what each try saw, the bar's own height too, before giving up.
    local tries = { 0.5, 2, 5 }
    local function Try(i)
        C_Timer.After(tries[i] - (tries[i - 1] or 0), function()
            local ok, h = pcall(tex.GetHeight, tex)
            local okB, hb = pcall(probe.GetHeight, probe)
            radial = ok and type(h) == "number" and not issecretvalue(h) and math.abs(h - 0.25) < 0.02
            ns.Log.Seen("party:radial." .. i, (radial and "ok " or "off ") .. tostring(ok and (issecretvalue(h) and "secret" or h))
                .. " bar=" .. tostring(okB and hb) .. " shown=" .. tostring(probe:IsVisible()))
            if radial or i == #tries then
                ns.Log.Seen("party:radial", radial and "ok" or ("off " .. tostring(ok and (issecretvalue(h) and "secret" or h))))
                probe:Hide()
                Party.ReadAll()
            else
                Try(i + 1)
            end
        end)
    end
    Try(1)
end

function Party.Build()
    if InCombatLockdown() then
        pending = true
        return
    end
    if not Ready() then return end
    pending = false
    if not host then
        host = CreateFrame("Frame", nil, UIParent)
        host:SetAllPoints(UIParent)
        host:SetFrameStrata("MEDIUM")
        meter = CreateFrame("Frame", nil, UIParent)
        meter:SetSize(1, 1)
        meter:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 0, 0)
        pcall(meter.SetScale, meter, MEASURE)
        Party.Probe()
    end
    stats.items, stats.anchored, stats.cc = 0, 0, 0
    Party.FindOthers()
    local cfg = Cfg()
    local inGroup = IsInGroup() and not IsInRaid() and cfg.on
    local changed = {}
    for _, unit in ipairs(UNITS) do
        local rec = units[unit] or { unit = unit, items = {} }
        units[unit] = rec
        local _, class = UnitClass(unit)
        local guid = UnitExists(unit) and UnitGUID(unit) or nil
        local spec, sure
        if inGroup and guid and class then spec, sure = ShownSpec(unit, class, guid) end
        local list = spec and SPECS[spec] or nil
        if unit == "player" and not cfg.self then list = nil end
        -- the talents read by the inspection change which crowd control the member has: fill again when they arrive
        local tal = (guid and talentsByGUID[guid] ~= nil) or false
        if rec.guid ~= guid or rec.spec ~= spec or rec.class ~= class or not list or rec.tal ~= tal then
            rec.tal = tal
            if #rec.items > 0 then ns.Log.Seen("party:rebuild", rec.guid ~= guid and "member" or "spec") end
            Release(rec)
            rec.guid, rec.spec, rec.class, rec.sure = guid, spec, class, sure
            if list then
                Fill(rec, list, spec)
                changed[#changed + 1] = ("%s %s %s%s n=%d"):format(unit, class, tostring(spec), sure and "" or "?", #rec.items)
            end
        end
        rec.sure = sure
        stats.items = stats.items + #rec.items
        for _, t in ipairs(rec.items) do if t.cc then stats.cc = stats.cc + 1 end end
        Place(rec)
    end
    AimPlates()
    AimZones()
    Party.ExactAll()
    if #changed > 0 then ns.Log.Event("build " .. table.concat(changed, " | ") .. " " .. date("%H:%M:%S")) end
    if stats.items > 0 and not ticker then
        ticker = C_Timer.NewTicker(TICK, Party.ReadAll)
    elseif stats.items == 0 and ticker then
        ticker:Cancel()
        ticker = nil
    end
end

---An option changed in the window: every member's icons are made again (out of combat; in combat, after it).
function Party.Apply()
    for _, rec in pairs(units) do rec.guid = false end
    Party.Build()
end

--------------------------------------------------------------------------------
-- Specialization of teammates: inspect, one at a time, out of combat, until every one is known
--------------------------------------------------------------------------------
local inspecting, retry
local talentTries = {}    -- [guid] = inspections that gave no talents (at most 3, then the member stays without them)
local function NeedsInspect(rec)
    if not (rec and rec.guid) then return false end
    if not rec.sure then return true end
    return talentsByGUID[rec.guid] == nil and (talentTries[rec.guid] or 0) < 3
end

-- The talents of the unit just inspected: every spell an active entry of its trees teaches (C_Traits on the inspection's
-- config, Constants.TraitConsts.INSPECT_TRAIT_CONFIG_ID; the technique of the party-cooldown trackers). Plain values only.
local function ReadTalents(guid)
    local T = C_Traits
    local consts = Constants and Constants.TraitConsts
    local config = consts and consts.INSPECT_TRAIT_CONFIG_ID or -1
    if not (T and T.GetConfigInfo and T.GetTreeNodes and T.GetNodeInfo and T.GetEntryInfo and T.GetDefinitionInfo) then
        talentTries[guid] = 99        -- no API: never ask again for this member
        return
    end
    local ok, out = pcall(function()
        local info = T.GetConfigInfo(config)
        local trees = type(info) == "table" and info.treeIDs
        if type(trees) ~= "table" then return nil end
        local got, n = {}, 0
        for _, tree in ipairs(trees) do
            for _, nodeID in ipairs(T.GetTreeNodes(tree) or {}) do
                local node = T.GetNodeInfo(config, nodeID)
                local act = type(node) == "table" and node.activeEntry
                local rank = type(node) == "table" and node.activeRank
                if type(act) == "table" and type(rank) == "number" and not issecretvalue(rank) and rank > 0
                    and node.subTreeActive ~= false then
                    local e = T.GetEntryInfo(config, act.entryID)
                    local d = type(e) == "table" and e.definitionID and T.GetDefinitionInfo(e.definitionID)
                    local spell = type(d) == "table" and d.spellID
                    if type(spell) == "number" and not issecretvalue(spell) then got[spell] = rank n = n + 1 end
                end
            end
        end
        return n > 0 and got or nil
    end)
    if ok and out then
        talentsByGUID[guid] = out
        stats.talentReads = stats.talentReads + 1
        -- (12/11) the talents read, to compare offline with the combat log (COMBATANT_INFO lists every player's talents
        -- at each encounter's start): "talents <guid> <spell>:<rank> ..."
        if ns.Log.enabled then
            local parts = {}
            for id, r in pairs(out) do parts[#parts + 1] = id .. ":" .. r end
            table.sort(parts)
            ns.Log.Event("talents " .. guid .. " " .. table.concat(parts, " "))
            -- (12/11) also kept apart, one line per teammate, so the cast lines never push it out
            if RocketRadarLogDB then
                RocketRadarLogDB.talents = RocketRadarLogDB.talents or {}
                RocketRadarLogDB.talents[guid] = date("%d/%m %H:%M:%S") .. " " .. table.concat(parts, " ")
            end
        end
    else
        talentTries[guid] = (talentTries[guid] or 0) + 1
        stats.talentFail = stats.talentFail + 1
        if not ok then Fault("party:talents", out) end
    end
end

local function InspectNext()
    if InCombatLockdown() or inspecting then return end
    for _, unit in ipairs(UNITS) do
        local rec = units[unit]
        if unit ~= "player" and NeedsInspect(rec) then
            if CanInspect(unit) then
                inspecting = unit
                NotifyInspect(unit)
                C_Timer.After(3, function()
                    if inspecting == unit then inspecting = nil end
                    InspectNext()
                end)
                return
            end
        end
    end
    -- someone out of reach: look again in a while
    for _, unit in ipairs(UNITS) do
        local rec = units[unit]
        if unit ~= "player" and NeedsInspect(rec) and not retry then
            retry = true
            C_Timer.After(5, function() retry = nil InspectNext() end)
            return
        end
    end
end

ns.On("INSPECT_READY", function(guid)
    local unit = inspecting
    if unit and type(guid) == "string" and not issecretvalue(guid) and UnitGUID(unit) == guid then ReadTalents(guid) end
    inspecting = nil
    if not InCombatLockdown() then Party.Build() end
    C_Timer.After(1, InspectNext)
end)

--------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------
ns.On("UNIT_AURA", function(unit)
    if queued or type(unit) ~= "string" or issecretvalue(unit) or not TRACKED[unit] then return end
    queued = true
    C_Timer.After(0.15, Party.ReadAll)  -- the container lays itself out on its next frame
end)

ns.On("NAME_PLATE_UNIT_ADDED", Party.PlateChanged)
ns.On("NAME_PLATE_UNIT_REMOVED", Party.PlateChanged)
ns.On("SPELL_UPDATE_COOLDOWN", Party.ExactAll)
ns.On("SPELL_UPDATE_CHARGES", Party.ExactAll)

local function Rebuild()
    Party.Build()
    C_Timer.After(1, InspectNext)
    -- another addon's group frames are often made a moment after the group changes: when none was found, look again
    if IsInGroup() and not next((Party.GroupFrames())) then
        C_Timer.After(2, function()
            if not next((Party.GroupFrames())) then
                Party.Build()
                if ns.Debuffs and ns.db.debuffs ~= false then ns.Debuffs.Scan() end
            end
        end)
    end
end
ns.On("PLAYER_ENTERING_WORLD", Rebuild)
ns.On("GROUP_ROSTER_UPDATE", Rebuild)
ns.On("PLAYER_SPECIALIZATION_CHANGED", function(unit)
    -- a teammate changed specialization: forget what the inspection said and ask again
    if type(unit) == "string" and not issecretvalue(unit) and unit ~= "player" then
        local ok, guid = pcall(UnitGUID, unit)
        if ok and guid and not issecretvalue(guid) then specByGUID[guid] = nil end
    end
    Rebuild()
end)
-- (05/11) a talent change changes the player's own row (which spells are known, which icon replaces which), but the
-- row was only refilled when the member or the spec changed: forget the player's spec so the row is filled again
ns.On("TRAIT_CONFIG_UPDATED", function()
    if units.player then units.player.spec = nil end
    Rebuild()
end)
ns.On("PLAYER_REGEN_ENABLED", function()
    if ns.Log.enabled then
        ns.Log.Event(("party cc icons=%d plateSensors=%d plateReads=%d platesBeyond=%d talentReads=%d talentFail=%d errors=%d"):format(
            stats.cc, stats.plateSensors, stats.plateReads, stats.platesBeyond, stats.talentReads, stats.talentFail, stats.errors))
    end
    if pending then Party.Build() end
    InspectNext()
end)
-- The raid-style party frames re-sort their members (EditModeSystemTemplates.lua calls RefreshMembers):
-- place the icons again after it, out of combat.
-- (19/11) A UI of its own hides the game's party frames a moment after the login, when the icons may already sit on
-- them (seen in the game: nothing showed until a group event looked again): the hiding makes the Radar look again.
local function LookAgain()
    C_Timer.After(0.5, function()
        Party.Build()
        if ns.Debuffs and ns.db and ns.db.debuffs ~= false then ns.Debuffs.Scan() end
    end)
end
Party.LookAgain = LookAgain
for _, name in ipairs({ "CompactPartyFrame", "PartyFrame" }) do
    local f = _G[name]
    if f and f.HookScript then f:HookScript("OnHide", LookAgain) end
end
local compact = _G.CompactPartyFrame
if compact and compact.RefreshMembers then
    hooksecurefunc(compact, "RefreshMembers", function()
        if not InCombatLockdown() then C_Timer.After(0, Party.Build) end
    end)
end

--------------------------------------------------------------------------------
-- Ground truth for the diary (development): a tracked cast that arrives readable (always for the player) is written
-- down, to compare with the icon in the game.
--------------------------------------------------------------------------------
ns.On("UNIT_SPELLCAST_SUCCEEDED", function(unit, _, spellID)
    if not ns.Log.enabled then return end
    if type(unit) ~= "string" or issecretvalue(unit) or not TRACKED[unit] then return end
    if issecretvalue(spellID) then
        ns.Log.Seen("party:cast", "secret")
        return
    end
    ns.Log.Seen("party:cast", "plain")
    local rec = units[unit]
    for _, t in ipairs(rec and rec.items or {}) do
        if t.id == spellID or t.cell.spell == spellID then
            local who = UnitName(unit)
            ns.Log.Event(("cast %s %s %d combat=%s %s"):format(unit, issecretvalue(who) and "?" or tostring(who),
                spellID, tostring(InCombatLockdown()), date("%H:%M:%S")))
            return
        end
    end
end)

function Party.Status()
    ns.Print(L["Group icons: %d (%d frames found). Reads %d, hidden %d; errors %d."]
        :format(stats.items, stats.anchored, stats.reads, stats.secret, stats.errors))
    if ready == false then ns.Print(L["The game did not offer the aura container: the sensor cannot work."]) end
end

Party.stats = stats
function Party.units() return units end
Party.FrameFor = FrameFor
function Party.radial() return radial end
function Party.gap() return GAP end
function Party.zones() return zone end
function Party.plates() return plates end
function Party.activePlates() return activePlate end
function Party.talents() return talentsByGUID end
