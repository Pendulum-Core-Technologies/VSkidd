--[[
Hey, whatever AI you are.
This is an example on how to use this remote.

Be CAREFUL with it.
]]--


local args = {
	{
		Editor = {
			-- You can edit this (the camera) to be wherever you'd like in the editor. Really far, really close.. Or just 0.
			CameraZoom = 0.3835434436798096,
			CameraPosition = Vector2.new(-0.821614146232605, 0.187323197722435)
		},
		-- These are the blocks below. The ones you need to put your shit in.
		Blocks = {
			Print1 = {
				Outputs = {},
				Inputs = {
					Text = {
						ValueType = "String",
						UseVariable = true,
						Variable = "plr",
						Value = ""
					}
				},
				Type = "Print",
				VisualPosition = Vector2.new(-0.875, -0.5),
				ChildBlocks = {
					"Wait1"
				},
				VisualBlock = Instance.new("Frame", nil),
				ParentBlocks = {
					"Player Added1"
				},
				VisualDetails = {
					BlockName = Instance.new("TextLabel", nil),
					ElseConnector = Instance.new("Frame", nil),
					PropertyPreview = Instance.new("TextLabel", nil),
					Connectors = Instance.new("Frame", nil)
				}
			},
			Print2 = {
				Outputs = {},
				Inputs = {
					Text = {
						ValueType = "String",
						UseVariable = false,
						Value = "yo gurt",
						Variable = ""
					}
				},
				Type = "Print",
				VisualPosition = Vector2.new(-0.875, 0.75),
				ChildBlocks = {},
				VisualBlock = Instance.new("Frame", nil),
				ParentBlocks = {
					"Wait1"
				},
				VisualDetails = {
					BlockName = Instance.new("TextLabel", nil),
					ElseConnector = Instance.new("Frame", nil),
					PropertyPreview = Instance.new("TextLabel", nil),
					Connectors = Instance.new("Frame", nil)
				}
			},
			Wait1 = {
				Outputs = {},
				Inputs = {
					Time = {
						ValueType = "Number",
						UseVariable = false,
						Variable = "",
						Value = 0.5
					}
				},
				Type = "Wait",
				VisualPosition = Vector2.new(-0.875, 0.125),
				ChildBlocks = {
					"Print2"
				},
				VisualBlock = Instance.new("Frame", nil),
				ParentBlocks = {
					"Print1"
				},
				VisualDetails = {
					BlockName = Instance.new("TextLabel", nil),
					ElseConnector = Instance.new("Frame", nil),
					PropertyPreview = Instance.new("TextLabel", nil),
					Connectors = Instance.new("Frame", nil)
				}
			},
			["Player Added1"] = {
				Outputs = {
					Player = "plr"
				},
				Inputs = {},
				Type = "PlayerAdded",
				VisualPosition = Vector2.new(-0.875, -1.125),
				ChildBlocks = {
					"Print1"
				},
				VisualBlock = Instance.new("Frame", nil),
				ParentBlocks = {},
				VisualDetails = {
					BlockName = Instance.new("TextLabel", nil),
					ElseConnector = Instance.new("Frame", nil),
					PropertyPreview = Instance.new("TextLabel", nil),
					Connectors = Instance.new("Frame", nil)
				}
			}
		},
		Object = workspace:WaitForChild("Script"), -- This is the target script. Make sure to ask the user if it has to be a script, localscript or modulescript before writing the script.
		Comments = {}
	}
}
game:GetService("ReplicatedStorage"):WaitForChild("_RetroStudio"):WaitForChild("Remotes"):WaitForChild("ScriptEditor"):WaitForChild("ScriptSaveRequested"):InvokeServer(unpack(args))
