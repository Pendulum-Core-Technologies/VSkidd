local rs = game:GetService("ReplicatedStorage"):WaitForChild("_RetroStudio")
local remotes = rs.Remotes.ScriptEditor
local blocklist = require(rs.ScriptService.ProgrammingBlocksData).BlocksList

local function value(v)
	local kinds = { string = "String", number = "Number", boolean = "Bool" }
	return { ValueType = kinds[type(v)] or typeof(v), UseVariable = false, Variable = "", Value = v }
end

local function var(name)
	return { ValueType = "String", UseVariable = true, Variable = name, Value = "" }
end

-- KEEP THE 3 LINES BELOW FOR CONFIRMATION THAT WE FIRED THE SCRIPT
local Object = workspace:WaitForChild("Script") -- << Change this to the Script you wanna change (LocalScript, ModuleScript, etc.)
 print("we got the parent")
  warn("pls wait")

local Blocks = {
	-- These are the examples of how these blocks work.
	PlayerAdded1 = { -- This is the editable (and shown) block Name. Type is the block type. The block type MUST be valid. 2 blocks can't be named the same.
		Type = "PlayerAdded",
		Outputs = { Player = "plr" },
		ChildBlocks = { "Print1" }, -- The connected block(s) under it.
	},
	Print1 = {
		Type = "Print",
		Inputs = { Text = var("plr") }, -- var = variable if you havent noticed
		ChildBlocks = { "Wait1" },
	},
	Wait1 = {
		Type = "Wait",
		Inputs = { Time = value(0.5) },
		ChildBlocks = { "Print2" },
	},
	Print2 = {
		Type = "Print",
		Inputs = { Text = value("yo gurt") },
	},
}

local hasparent = {}

for name, block in Blocks do
	local info = assert(blocklist[block.Type], name .. " has a bad Type")
	block.Inputs = block.Inputs or {}
	block.Outputs = block.Outputs or {}
	block.ChildBlocks = block.ChildBlocks or {}
	block.ParentBlocks = {}
	for input, data in block.Inputs do
		assert(info.Inputs[input], name .. " has no input " .. input)
		local kind = info.Inputs[input].VariableType or "Any"
		if typeof(data.Value) == "Instance" then
			local path = data.Value:GetFullName()
			data.Value = data.Value == game and "game" or "game." .. path
		end
		if kind == "Object" then
			if data.UseVariable then
				data.Value = data.Variable
				data.Variable = ""
				data.UseVariable = false
			end
			data.ValueType = "Object"
		elseif data.UseVariable then
			data.ValueType = kind
			data.Value = nil
		elseif kind ~= "Any" then
			data.ValueType = kind
		end
	end
	for output in block.Outputs do
		assert(info.Outputs[output], name .. " has no output " .. output)
	end
end

for name, block in Blocks do
	for _, child in block.ChildBlocks do
		assert(Blocks[child], name .. " points to missing block " .. child)
		table.insert(Blocks[child].ParentBlocks, name)
		hasparent[child] = true
	end
end

local column = 0
local placed = {}

local function place(name, row)
	if placed[name] then
		return
	end
	placed[name] = true
	local block = Blocks[name]
	block.VisualPosition = Vector2.new(-0.875 + column * 2, -1.125 + row * 0.625)
	block.VisualBlock = Instance.new("Frame")
	block.VisualDetails = {
		BlockName = Instance.new("TextLabel"),
		ElseConnector = Instance.new("Frame"),
		PropertyPreview = Instance.new("TextLabel"),
		Connectors = Instance.new("Frame"),
	}
	for i, child in block.ChildBlocks do
		if i > 1 then
			column += 1
		end
		place(child, row + 1)
	end
end

for name in Blocks do
	if not hasparent[name] then
		place(name, 0)
		column += 1
	end
end

local done = {}

local function filter(text)
	if type(text) ~= "string" or text == "" or tonumber(text) or done[text] then
		return
	end
	done[text] = true
	local result = remotes.FilterString:InvokeServer(Object, text, "text")
	if result == false or (type(result) == "string" and result ~= text) then
		warn("filter changed", text, result)
	end
end

remotes.GetScriptEditor:InvokeServer(Object)
remotes.OpenScript:InvokeServer(Object)

for name, block in Blocks do
	filter(name)
	for _, input in block.Inputs do
		filter(input.Value)
		filter(input.Variable)
	end
	for _, output in block.Outputs do
		filter(output)
	end
end

print("saving")
print("saved", remotes.ScriptSaveRequested:InvokeServer({
	Editor = { CameraZoom = 0.45, CameraPosition = Vector2.new(0, 0) },
	Blocks = Blocks,
	Object = Object,
	Comments = {},
}))

remotes.CloseScript:InvokeServer(Object)
