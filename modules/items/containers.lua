local containers = {}

local function arrayToSet(tbl)
	local size = #tbl
	local set = table.create(0, size)

	for i = 1, size do
		set[tbl[i]] = true
	end

	return set
end

---Registers items with itemName as containers (i.e. backpacks, wallets).
---@param itemName string
---@param properties ItemContainerProperties
---@todo Rework containers for flexibility, improved data structure; then export this method.
local function setContainerProperties(itemName, properties)
	local blacklist, whitelist = properties.blacklist, properties.whitelist

	if blacklist then
		local tableType = table.type(blacklist)

		if tableType == 'array' then
			blacklist = arrayToSet(blacklist)
		elseif tableType ~= 'hash' then
			TypeError('blacklist', 'table', type(blacklist))
		end
	end

	if whitelist then
		local tableType = table.type(whitelist)

		if tableType == 'array' then
			whitelist = arrayToSet(whitelist)
		elseif tableType ~= 'hash' then
			TypeError('whitelist', 'table', type(whitelist))
		end
	end

	containers[itemName] = {
		size = { properties.slots, properties.maxWeight },
		blacklist = blacklist,
		whitelist = whitelist,
	}
end

exports('setContainerProperties', setContainerProperties)

setContainerProperties('paperbag', {
	slots = 5,
	maxWeight = 1000,
	blacklist = { 'testburger' }
})

setContainerProperties('pizzabox', {
	slots = 5,
	maxWeight = 1000,
	whitelist = { 'pizza' }
})

-- DPS: hand-carried bags. 'backpack' and 'backpack2' are NOT here any more: they are worn
-- backpacks now (see their `backpack = {...}` entry in data/items_legacy.lua). A bag named in
-- both places would be defined twice. Bags cannot go inside bags.
local dpsBags = { 'backpack', 'backpack2', 'briefcase', 'paramedicbag' }

setContainerProperties('briefcase', {
	slots = 8,
	maxWeight = 10000,
	blacklist = dpsBags
})

setContainerProperties('paramedicbag', {
	slots = 20,
	maxWeight = 30000,
	whitelist = { 'bandage', 'oxy', 'firstaid', 'ifaks', 'burncream', 'defib', 'medikit', 'morphine_15mg', 'morphine_30mg',
		'sedative', 'stretcher', 'suturekit', 'wheelchair', 'crutch', 'defibrillator', 'medkit', 'firstaidkit', 'painkillers',
		'ifak', 'suture', 'splint', 'medbag', 'bloodtest_kit', 'antibiotics' }
})

return containers
