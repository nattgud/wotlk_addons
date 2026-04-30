local function CreateDot(parent, size, r, g, b, a)
    local border = parent:CreateTexture(nil, "OVERLAY")
    border:SetSize(size + 2, size + 2) 
    border:SetTexture("Interface\\Buttons\\WHITE8X8")
    border:SetVertexColor(0,0,0,1)
    border:SetTexCoord(0.15,0.85,0.15,0.85) 

    local dot = parent:CreateTexture(nil, "OVERLAY")
    dot:SetSize(size, size)
    dot:SetTexture("Interface\\Buttons\\WHITE8X8")
    dot:SetVertexColor(r or 1, g or 1, b or 1, a or 1)
    dot:SetTexCoord(0.15,0.85,0.15,0.85)
    dot:SetPoint("CENTER", border, "CENTER")

    return {dot = dot, border = border}
end

local function PositionDots(dots, anchorFrame, positions, radius)
    for i, dotTable in ipairs(dots) do
        local dot = dotTable.dot
        local border = dotTable.border
        local angle = positions[i]

        if angle then
            dot:ClearAllPoints()
            border:ClearAllPoints()

            border:SetPoint(
                "CENTER",
                anchorFrame,
                "CENTER",
                radius * math.cos(angle),
                radius * math.sin(angle)
            )

            dot:SetPoint("CENTER", border, "CENTER")
        end
    end
end

local function CreateDotSet(parent, count, size)
    local dots = {}
    for i = 1, count do
        dots[i] = CreateDot(parent, size)
    end
    return dots
end
local function GetLFGRolesState()
    local state = {
        inQueue = false,
        roles = {
            tank   = { filled = false },
            healer = { filled = false },
            dps    = { filled = 0 }, -- 0–3
        }
    }

    local mode = GetLFGMode()
    if mode ~= "queued" and mode ~= "proposal" and mode ~= "lfgparty" then
        return state
    end

    local hasData, _, tankNeeded, healerNeeded, dpsNeeded = GetLFGQueueStats()
    if not hasData then
        return state
    end

    state.inQueue = true

    tankNeeded   = tankNeeded or 1
    healerNeeded = healerNeeded or 1
    dpsNeeded    = math.min(dpsNeeded or 3, 3)

    state.roles.tank.filled   = (tankNeeded == 0)
    state.roles.healer.filled = (healerNeeded == 0)
    state.roles.dps.filled    = 3 - dpsNeeded

    return state
end
local function ApplyRoleColors(dots, dotRoles, lfgState, colors)
    for i, dotTable in ipairs(dots) do
        local dot = dotTable.dot
        local border = dotTable.border
        local role = dotRoles[i]
        local roleColors = colors[role]

        if not lfgState.inQueue then
            dot:SetVertexColor(unpack(roleColors.inactive))
            dot:SetSize(4, 4)
            border:SetSize(6, 6)

        elseif role == "dps" then
            local dpsIndex = 0
            for j = 1, i do
                if dotRoles[j] == "dps" then
                    dpsIndex = dpsIndex + 1
                end
            end

            if dpsIndex <= lfgState.roles.dps.filled then
                dot:SetVertexColor(unpack(roleColors.filled))
                dot:SetSize(6, 6)
                border:SetSize(8, 8)
            else
                dot:SetVertexColor(unpack(roleColors.waiting))
                dot:SetSize(4, 4)
            border:SetSize(6, 6)
            end

        else
            if lfgState.roles[role].filled then
                dot:SetVertexColor(unpack(roleColors.filled))
                dot:SetSize(6, 6)
                border:SetSize(8, 8)
            else
                dot:SetVertexColor(unpack(roleColors.waiting))
                dot:SetSize(4, 4)
            border:SetSize(6, 6)
            end
        end
    end
end

local function CreateThrottledUpdater(interval, updateFunc)
    local elapsed = 0
    return function(self, delta)
        elapsed = elapsed + delta
        if elapsed >= interval then
            elapsed = 0
            updateFunc()
        end
    end
end


local DOT_POSITIONS = {
    -math.pi/2,
    -math.pi/2 + 2*math.pi/5,
    -math.pi/2 + 4*math.pi/5,
    -math.pi/2 + 6*math.pi/5,
    -math.pi/2 + 8*math.pi/5,
}

local COLORS = {
    tank = {
        filled   = {0.2, 0.6, 1.0},  
        waiting  = {0.4, 0.4, 0.6},
        inactive = {0.2, 0.2, 0.2},
    },
    healer = {
        filled   = {0.2, 1.0, 0.2},
        waiting  = {0.4, 0.6, 0.4},
        inactive = {0.2, 0.2, 0.2},
    },
    dps = {
        filled   = {1.0, 0.2, 0.2}, 
        waiting  = {0.6, 0.4, 0.4},
        inactive = {0.2, 0.2, 0.2},
    },
}
local DOT_ROLES = {
    "tank",    -- dot 1
    "healer",  -- dot 2
    "dps",     -- dot 3
    "dps",     -- dot 4
    "dps",     -- dot 5
}

local frame = CreateFrame("Frame", nil, MiniMapLFGFrameIcon)
frame:SetFrameStrata("HIGH")
frame:SetAllPoints(MiniMapLFGFrameIcon)

local dots = CreateDotSet(frame, 5, 4)
PositionDots(dots, MiniMapLFGFrameIcon, DOT_POSITIONS, 15)

local function Update()
    local state = GetLFGRolesState()
    ApplyRoleColors(dots, DOT_ROLES, state, COLORS)
end

frame:SetScript("OnUpdate", CreateThrottledUpdater(0.2, Update))
Update()