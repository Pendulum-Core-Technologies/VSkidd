local studio = game:GetService("ReplicatedStorage"):WaitForChild("_RetroStudio")
local editor = studio.Remotes.ScriptEditor
local blocklist = require(studio.ScriptService.ProgrammingBlocksData).BlocksList

local function makeinput(value)
	if type(value) == "string" and string.sub(value, 1, 1) == "$" then
		return { ValueType = "String", UseVariable = true, Variable = string.sub(value, 2), Value = "" }
	end
	local kinds = { string = "String", number = "Number", boolean = "Boolean" }
	return { ValueType = kinds[type(value)] or typeof(value), UseVariable = false, Variable = "", Value = value }
end

local function makeblock(step)
	local kind = step[1]
	local info = assert(blocklist[kind], "no such block: " .. tostring(kind))
	local block = { Type = kind, Inputs = {}, Outputs = {}, ChildBlocks = {}, ParentBlocks = {} }

	for name, value in step.inputs or {} do
		assert(info.Inputs[name], kind .. " has no input " .. name)
		block.Inputs[name] = makeinput(value)
	end
	for name in info.Inputs do
		if not block.Inputs[name] then
			warn(kind .. " is missing " .. name)
		end
	end
	for name, variable in step.out or {} do
		assert(info.Outputs[name], kind .. " has no output " .. name)
		block.Outputs[name] = variable
	end

	return block, info.VisualName or kind
end

local function makeblocks(chains)
	local blocks = {}
	local counts = {}
	local column = 0

	local function addchain(chain, parent, row, x)
		for _, step in chain do
			local block, title = makeblock(step)
			counts[title] = (counts[title] or 0) + 1
			local id = title .. counts[title]

			block.VisualPosition = Vector2.new(x, -1.125 + row * 0.625)
			blocks[id] = block
			if parent then
				table.insert(blocks[parent].ChildBlocks, id)
				table.insert(block.ParentBlocks, parent)
			end

			for _, branch in step.branches or {} do
				column += 1
				addchain(branch, id, row + 1, -0.875 + column * 2)
			end

			parent = id
			row += 1
		end
	end

	for i, chain in chains do
		if i > 1 then
			column += 1
		end
		addchain(chain, nil, 0, -0.875 + column * 2)
	end

	return blocks
end

local function filtertext(target, blocks)
	local done = {}
	local function filter(text)
		if type(text) ~= "string" or text == "" or tonumber(text) or done[text] then
			return
		end
		done[text] = true
		local result = editor.FilterString:InvokeServer(target, text, "text")
		if result == false or (type(result) == "string" and result ~= text) then
			warn("filter changed", text, result)
		end
	end

	for id, block in blocks do
		filter(id)
		for _, input in block.Inputs do
			filter(input.Value)
			filter(input.Variable)
		end
		for _, variable in block.Outputs do
			filter(variable)
		end
	end
end

local function build(target, chains)
	local blocks = makeblocks(chains)
	assert(next(blocks), "nothing to put")

	editor.GetScriptEditor:InvokeServer(target)
	editor.OpenScript:InvokeServer(target)
	filtertext(target, blocks)
	local result = editor.ScriptSaveRequested:InvokeServer({
		Editor = { CameraZoom = 0.4, CameraPosition = Vector2.new(0, 0) },
		Blocks = blocks,
		Object = target,
		Comments = {},
	})
	editor.CloseScript:InvokeServer(target)
	print("saved", result)
end

build(workspace:WaitForChild("Script"), {
	{

	},
})
