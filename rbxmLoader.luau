local HttpService = game:GetService("HttpService")

local function get(id)
	local success, result = pcall(function()
		return game:GetObjects("rbxassetid://" .. id)
	end)

	if success then
		return result
	end

	return nil
end

return 
	function(URL)
		local Value = nil

		if URL:match("^%d+$") then
			local Objects = get(URL)
			Value = Objects and Objects[1]
		else
			local uuid = HttpService:GenerateGUID(false):sub(1, 8) .. ".rbxm"

			writefile(uuid, game:HttpGet(URL))

			local Asset = getcustomasset(uuid)
			local Objects = game:GetObjects(Asset)

			Value = Objects and Objects[1]

			if Value then
				Value:SetAttribute("__rbxm", true)
			end
			task.delay(0.5,function() delfile(uuid) end)
		end

		return Value
	end,

	function(Thing:ModuleScript)
		if Thing:GetAttribute("__rbxm") then
			local uuid = HttpService:GenerateGUID(false):sub(1, 8)
			getfenv()[uuid] = Thing
			return loadstring("script = getfenv()['"..uuid.."']"..Thing.Source)()
		end
		return require(Thing)
	end
