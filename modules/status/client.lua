-- DPS Inventory: the self status panel.
-- While the inventory is open this sends the player's own condition to the screen: vitals as
-- meters, injuries drawn on the body figure, and a short list of what is wrong.
--
-- Built in: health, armour and oxygen (natives); hunger, thirst and stress (player statebags, as
-- set by qbx_core); limb injuries, bleeding and the downed state from dps_core's injuries service,
-- if dps_core runs. dps_core asks whichever medical script is underneath, so this file never
-- names one.
-- Anything else comes from other resources through the `setStatusLines` export (see README.md).

if not lib then return end

local Status = {}
local enabled = GetConvarInt('inventory:statuspanel', 1) == 1
local refresh = math.max(250, GetConvarInt('inventory:statusrefresh', 1000))

local open = false
---@type { state: string, bleed: integer, parts: table<string, integer>, count: integer }?
local medical
---@type table<string, { label: string, severity?: number }[]>
local provided = {}

-- Every body part the injuries service can report, in the order they are listed on screen:
-- { its name, the part of the body figure it lights up, the fallback label }
local PARTS = {
	{ 'HEAD', 'HEAD', 'Head' },
	{ 'NECK', 'HEAD', 'Neck' },
	{ 'UPPER_BODY', 'UPPER_BODY', 'Chest' },
	{ 'SPINE', 'UPPER_BODY', 'Back' },
	{ 'LOWER_BODY', 'UPPER_BODY', 'Stomach' },
	{ 'LARM', 'LARM', 'Left arm' },
	{ 'LHAND', 'LARM', 'Left hand' },
	{ 'LFINGER', 'LARM', 'Left fingers' },
	{ 'RARM', 'RARM', 'Right arm' },
	{ 'RHAND', 'RARM', 'Right hand' },
	{ 'RFINGER', 'RARM', 'Right fingers' },
	{ 'LLEG', 'LLEG', 'Left leg' },
	{ 'LFOOT', 'LLEG', 'Left foot' },
	{ 'RLEG', 'RLEG', 'Right leg' },
	{ 'RFOOT', 'RLEG', 'Right foot' },
}

-- How bad a part is, 1 to 4
local HURT = { 'sore', 'painful', 'very painful', 'severe' }

local function clamp(value)
	return math.max(0, math.min(100, math.floor(value + 0.5)))
end

local function text(key, fallback)
	local value = locale(key)
	return (value and value ~= key) and value or fallback
end

---Asks dps_core what is wrong with this player. Leaves `medical` nil when dps_core is not
---running or has no medical script behind it: the panel then shows vitals only.
local function askMedical()
	medical = nil

	if GetResourceState('dps_core') ~= 'started' then return end

	local ok, data = pcall(function()
		return exports.dps_core:GetInjuries()
	end)

	if ok and type(data) == 'table' and type(data.parts) == 'table' then medical = data end
end

---Turns the hurt body parts into what the screen draws: one entry per part of the body figure
---(the worst injury there sets its colour), and one line of text per hurt body part.
---@return table<string, { severity: number, label: string }>, { label: string, severity: number }[]
local function readLimbs()
	local injuries, lines = {}, {}
	local parts = medical and medical.parts

	if not parts then return injuries, lines end

	for i = 1, #PARTS do
		local name, figure, fallback = PARTS[i][1], PARTS[i][2], PARTS[i][3]
		local severity = tonumber(parts[name])

		if severity and severity >= 1 then
			severity = math.min(4, math.floor(severity))

			local partLabel = text(('status_part_%s'):format(name:lower()), fallback)
			local hurtLabel = text(('status_hurt_%d'):format(severity), HURT[severity])
			local line = ('%s: %s'):format(partLabel, hurtLabel)
			local drawn = injuries[figure]

			if not drawn then
				injuries[figure] = { severity = severity, label = line }
			else
				drawn.label = ('%s, %s'):format(drawn.label, line)
				if severity > drawn.severity then drawn.severity = severity end
			end

			lines[#lines + 1] = { label = line, severity = severity }
		end
	end

	return injuries, lines
end

local function build()
	local ped = cache.ped
	local state = LocalPlayer.state
	local maxHealth = GetEntityMaxHealth(ped)
	local health = maxHealth > 100 and clamp((GetEntityHealth(ped) - 100) / (maxHealth - 100) * 100) or 0

	local vitals = {
		{ key = 'health', label = text('status_health', 'Health'), value = health },
		{ key = 'armour', label = text('status_armour', 'Armour'), value = clamp(GetPedArmour(ped)) },
	}

	-- only shown when the framework keeps them (qbx_core does, as replicated statebags)
	if type(state.hunger) == 'number' then
		vitals[#vitals + 1] = { key = 'hunger', label = text('status_hunger', 'Food'), value = clamp(state.hunger) }
	end

	if type(state.thirst) == 'number' then
		vitals[#vitals + 1] = { key = 'thirst', label = text('status_thirst', 'Water'), value = clamp(state.thirst) }
	end

	if type(state.stress) == 'number' then
		vitals[#vitals + 1] = { key = 'stress', label = text('status_stress', 'Stress'), value = clamp(state.stress), highIsBad = true }
	end

	if IsPedSwimmingUnderWater(ped) then
		vitals[#vitals + 1] = { key = 'oxygen', label = text('status_oxygen', 'Air'), value = clamp(GetPlayerUnderwaterTimeRemaining(cache.playerId) * 10) }
	end

	local injuries, limbLines = readLimbs()
	local lines = {}

	local condition = medical and medical.state

	if condition == 'dead' or (condition == nil and (state.dead or state.isDead)) then
		lines[#lines + 1] = { label = text('status_dead', 'Unconscious'), severity = 4 }
	elseif condition == 'laststand' then
		lines[#lines + 1] = { label = text('status_laststand', 'Critically hurt'), severity = 4 }
	end

	-- the injuries service reports bleeding as 0 (none) to 4 (heavy)
	local bleed = medical and tonumber(medical.bleed) or 0

	if bleed >= 3 then
		lines[#lines + 1] = { label = text('status_bleed_heavy', 'Bleeding heavily'), severity = 4 }
	elseif bleed == 2 then
		lines[#lines + 1] = { label = text('status_bleed_moderate', 'Bleeding'), severity = 3 }
	elseif bleed == 1 then
		lines[#lines + 1] = { label = text('status_bleed_light', 'Bleeding lightly'), severity = 2 }
	end

	for i = 1, #limbLines do lines[#lines + 1] = limbLines[i] end

	for _, list in pairs(provided) do
		for i = 1, #list do lines[#lines + 1] = list[i] end
	end

	return { vitals = vitals, injuries = injuries, lines = lines, healthPercent = health }
end

local function push()
	if open then SendNUIMessage({ action = 'updateStatus', data = build() }) end
end

function Status.open()
	if not enabled or open then return end

	open = true
	askMedical()

	-- other resources answer this with exports.ox_inventory:setStatusLines(...)
	TriggerEvent('ox_inventory:statusOpened')

	CreateThread(function()
		while open do
			push()
			Wait(refresh)
		end
	end)
end

function Status.close()
	open = false
end

-- dps_core fires this whenever this player's injuries, bleeding or downed state change, so the
-- panel updates at once while it is open.
AddEventHandler('dps_core:injuriesChanged', function(data)
	if type(data) ~= 'table' or type(data.parts) ~= 'table' then return end

	medical = data
	push()
end)

---Lines another resource adds to the status list. Each call replaces that resource's earlier lines;
---pass nil or an empty table to clear them.
---@param lines? { label: string, severity?: number }[] severity 0 (note) to 4 (critical)
exports('setStatusLines', function(lines)
	local resource = GetInvokingResource() or cache.resource
	local clean = {}

	if type(lines) == 'table' then
		for i = 1, math.min(#lines, 12) do
			local line = lines[i]

			if type(line) == 'table' and type(line.label) == 'string' then
				clean[#clean + 1] = { label = line.label:sub(1, 80), severity = math.max(0, math.min(4, math.floor(tonumber(line.severity) or 0))) }
			end
		end
	end

	provided[resource] = #clean > 0 and clean or nil
	push()
end)

AddEventHandler('onClientResourceStop', function(resource)
	if provided[resource] then
		provided[resource] = nil
		push()
	end
end)

return Status
