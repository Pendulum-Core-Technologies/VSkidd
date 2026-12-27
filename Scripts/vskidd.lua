local vskidd = {}

function vskidd.build(targetScript, chains)
    local args = {
        {
            Editor = {
				-- camera pos
                CameraZoom = 0.3835434436798096,
                CameraPosition = Vector2.new(-0.821614146232605, 0.187323197722435)
            },
            Blocks = {},
            Object = targetScript,
            Comments = {}
        }
    }
    
    local blockCount = 0
    local function generateBlockName(typeName)
        blockCount = blockCount + 1
        local cleanName = typeName:gsub("%s+", "")
        return cleanName .. tostring(blockCount)
    end
    
    local function inferType(val)
        if type(val) == "number" then return "Number"
        elseif type(val) == "boolean" then return "Boolean"
        else return "String" end
    end

    local function processChain(chain, parentBlockName, startY)
        local currentY = startY or -1.125
        local lastBlockName = parentBlockName
        
        for _, blockData in ipairs(chain) do
            local blockType = blockData[1]
            local inputs = blockData.inputs or {}
            local out = blockData.out or {}
            local branches = blockData.branches or {}
            
            local blockName = generateBlockName(blockType)
            
            -- format inputs to match RetroStudio's expected structure (EXPLICITLY!)
            local formattedInputs = {}
            for inputName, inputValue in pairs(inputs) do
                local valueType = "String"
                local useVariable = false
                local variable = ""
                local value = ""
                
                if type(inputValue) == "string" then
                    if inputValue:sub(1, 1) == "$" then
                        useVariable = true
                        variable = inputValue:sub(2)
                    else
                        value = inputValue
                        valueType = inferType(tonumber(inputValue) or inputValue)
                        if tonumber(inputValue) then value = tonumber(inputValue) end
                    end
                elseif type(inputValue) == "number" then
                    valueType = "Number"
                    value = inputValue
                elseif type(inputValue) == "boolean" then
                    valueType = "Boolean"
                    value = inputValue
                else
                    value = tostring(inputValue) -- fallback for complex types
                end
                
                formattedInputs[inputName] = {
                    ValueType = valueType,
                    UseVariable = useVariable,
                    Variable = variable,
                    Value = value
                }
            end
            
            -- format outputs
            local formattedOutputs = {}
            for outName, outVar in pairs(out) do
                formattedOutputs[outName] = outVar
            end
            
            -- the block structure
            local childBlocks = {}
            args[1].Blocks[blockName] = {
                Outputs = formattedOutputs,
                Inputs = formattedInputs,
                Type = blockType,
                VisualPosition = Vector2.new(-0.875, currentY),
                ChildBlocks = childBlocks,
                VisualBlock = Instance.new("Frame", nil),
                ParentBlocks = parentBlockName and {parentBlockName} or {},
                VisualDetails = {
                    BlockName = Instance.new("TextLabel", nil),
                    ElseConnector = Instance.new("Frame", nil),
                    PropertyPreview = Instance.new("TextLabel", nil),
                    Connectors = Instance.new("Frame", nil)
                }
            }
            
            -- link to parent
            if lastBlockName and args[1].Blocks[lastBlockName] then
                table.insert(args[1].Blocks[lastBlockName].ChildBlocks, blockName)
            end
            
            -- process branches (example: If statements, loops)
            for branchIndex, branchChain in ipairs(branches) do
                processChain(branchChain, blockName, currentY + (0.625 * branchIndex))
            end
            
            lastBlockName = blockName
            currentY = currentY + 0.625
        end
        
        return lastBlockName, currentY
    end
    
    -- process all top chains
    for _, chain in ipairs(chains) do
        processChain(chain, nil, -1.125)
    end
    
    -- safely invoke the RetroStudio save remote
    local success, err = pcall(function()
        local remote = game:GetService("ReplicatedStorage"):WaitForChild("_RetroStudio"):WaitForChild("Remotes"):WaitForChild("ScriptEditor"):WaitForChild("ScriptSaveRequested")
        remote:InvokeServer(unpack(args))
    end)
    
    if not success then
        warn("Failed to save blocks: " .. tostring(err))
    end
    
    return args
end

return vskidd
