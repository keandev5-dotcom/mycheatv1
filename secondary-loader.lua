-- SECONDARY LOADER — paste this in Solara (this is the file your users run)
-- OWNER SETUP: upload version.json + dist/universal.lua to your host first,
-- then fill MANIFEST_URL and MAIN_SCRIPT_URL below with the real links.
local LOADER_VERSION = "1.0.0"
local MANIFEST_URL = "https://raw.githubusercontent.com/keandev5-dotcom/mycheatv1/main/version.json"
local MAIN_SCRIPT_URL = "https://raw.githubusercontent.com/keandev5-dotcom/mycheatv1/main/universal.lua"
local ALLOW_OFFLINE = false

local function splitVersion(version)
	local parts = {}
	for part in string.gmatch(tostring(version), "[^.]+") do
		table.insert(parts, tonumber(part) or 0)
	end
	return parts
end

local function compareVersions(left, right)
	local a = splitVersion(left)
	local b = splitVersion(right)
	local count = math.max(#a, #b)
	for index = 1, count do
		local av = a[index] or 0
		local bv = b[index] or 0
		if av < bv then
			return -1
		elseif av > bv then
			return 1
		end
	end
	return 0
end

local function notify(title, message, copyUrl)
	print("[Loader] " .. title .. ": " .. message)
	if copyUrl and copyUrl ~= "" and setclipboard then
		pcall(setclipboard, copyUrl)
		print("[Loader] Download link copied to clipboard.")
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "RBXLoaderNotice"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 9999
	gui.ResetOnSpawn = false

	local candidates = {}
	local localPlayer = game:GetService("Players").LocalPlayer
	if localPlayer then
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
		if playerGui then
			table.insert(candidates, playerGui)
		end
	end
	local coreOk, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if coreOk and coreGui then
		table.insert(candidates, coreGui)
	end

	local parented = false
	for _, candidate in ipairs(candidates) do
		local ok = pcall(function()
			gui.Parent = candidate
		end)
		if ok and gui.Parent == candidate then
			parented = true
			break
		end
	end
	if not parented then
		return
	end

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(460, 190)
	frame.Position = UDim2.new(0.5, -230, 0.5, -95)
	frame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
	frame.BorderSizePixel = 0
	frame.Parent = gui

	local heading = Instance.new("TextLabel")
	heading.Size = UDim2.new(1, -20, 0, 40)
	heading.Position = UDim2.fromOffset(10, 8)
	heading.BackgroundTransparency = 1
	heading.Text = title
	heading.TextColor3 = Color3.fromRGB(255, 90, 90)
	heading.Font = Enum.Font.GothamBold
	heading.TextSize = 20
	heading.TextXAlignment = Enum.TextXAlignment.Left
	heading.Parent = frame

	local body = Instance.new("TextLabel")
	body.Size = UDim2.new(1, -20, 1, -100)
	body.Position = UDim2.fromOffset(10, 52)
	body.BackgroundTransparency = 1
	body.Text = message
	body.TextColor3 = Color3.new(1, 1, 1)
	body.Font = Enum.Font.Gotham
	body.TextSize = 16
	body.TextWrapped = true
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.Parent = frame

	local closeButton = Instance.new("TextButton")
	closeButton.Size = UDim2.fromOffset(140, 36)
	closeButton.Position = UDim2.new(1, -150, 1, -46)
	closeButton.BackgroundColor3 = Color3.fromRGB(176, 38, 255)
	closeButton.Text = "Close"
	closeButton.TextColor3 = Color3.new(1, 1, 1)
	closeButton.Font = Enum.Font.GothamBold
	closeButton.TextSize = 16
	closeButton.Parent = frame
	closeButton.MouseButton1Click:Connect(function()
		gui:Destroy()
	end)
end

if MANIFEST_URL == "" or string.find(MANIFEST_URL, "YOURNAME", 1, true) then
	notify("Loader", "Manifest URL is not configured yet. Owner: set MANIFEST_URL in loader.lua after uploading version.json.")
	return
end

local fetchOk, manifestText = pcall(function()
	return game:HttpGet(MANIFEST_URL)
end)
if not fetchOk or type(manifestText) ~= "string" or manifestText == "" then
	if ALLOW_OFFLINE then
		print("[Loader] Version check failed; ALLOW_OFFLINE is on, loading main script anyway.")
	else
		notify("Loader", "Version check failed. Check your internet, then execute the loader again.")
		return
	end
end

local manifest = nil
if fetchOk and type(manifestText) == "string" and manifestText ~= "" then
	local decodeOk, decoded = pcall(function()
		return game:GetService("HttpService"):JSONDecode(manifestText)
	end)
	if decodeOk and type(decoded) == "table" then
		manifest = decoded
	end
end

if manifest then
	if type(manifest.latestLoaderVersion) ~= "string" then
		notify("Loader", "Dashboard manifest is invalid: latestLoaderVersion missing.")
		return
	end
	if compareVersions(LOADER_VERSION, manifest.latestLoaderVersion) < 0 then
		local downloadUrl = manifest.downloadUrl or ""
		local message = "Outdated loader. You have v" .. LOADER_VERSION
			.. ". Latest is v" .. manifest.latestLoaderVersion .. "."
		if downloadUrl ~= "" then
			message = message .. "\nDownload latest: " .. downloadUrl
		end
		if manifest.changelog and manifest.changelog ~= "" then
			message = message .. "\n" .. manifest.changelog
		end
		notify("Download latest loader", message, downloadUrl)
		return
	end
end

local mainUrl = (manifest and manifest.mainScriptUrl) or MAIN_SCRIPT_URL
if not mainUrl or mainUrl == "" or string.find(mainUrl, "YOURNAME", 1, true) then
	notify("Loader", "Main script URL is not configured yet. Owner: set MAIN_SCRIPT_URL in loader.lua.")
	return
end

local codeOk, code = pcall(function()
	return game:HttpGet(mainUrl)
end)
if not codeOk or type(code) ~= "string" or code == "" then
	notify("Loader", "Failed to download the main script. Check the host link, then try again.")
	return
end

local chunk, loadError = loadstring(code)
if not chunk then
	notify("Loader", "Main script failed to load: " .. tostring(loadError))
	return
end

local latestText = manifest and manifest.latestLoaderVersion or LOADER_VERSION
print("[Loader] v" .. LOADER_VERSION .. " OK (latest v" .. latestText .. ") - loading main script.")
chunk()
