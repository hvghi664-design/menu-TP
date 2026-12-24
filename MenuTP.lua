-- LocalScript: đặt trong StarterPlayer > StarterPlayerScripts
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local saved = {}          -- vị trí đã lưu, ô 1-7
local selected = 1
local moveConn = nil

local gui = Instance.new("ScreenGui")
gui.Name = "MenuTP"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function make(class, props, parent)
	local obj = Instance.new(class)
	for k, v in pairs(props) do obj[k] = v end
	obj.Parent = parent
	return obj
end

local function button(text, x, y, w, color, parent)
	local b = make("TextButton", {
		Text = text, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 34),
		BackgroundColor3 = color, TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold, TextSize = 14, BorderSizePixel = 0,
	}, parent)
	make("UICorner", {CornerRadius = UDim.new(0, 6)}, b)
	return b
end

local GRAY = Color3.fromRGB(60, 60, 70)
local GREEN = Color3.fromRGB(40, 150, 80)
local BLUE = Color3.fromRGB(40, 110, 200)
local RED = Color3.fromRGB(180, 60, 60)

local main = make("Frame", {
	Position = UDim2.fromOffset(40, 80), Size = UDim2.fromOffset(220, 260),
	BackgroundColor3 = Color3.fromRGB(30, 30, 36), BorderSizePixel = 0, Active = true,
}, gui)
make("UICorner", {}, main)

local title = make("TextLabel", {
	Text = "  MENU TP (kéo ở đây)", Size = UDim2.new(1, 0, 0, 32),
	BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBold, TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left, Active = true,
}, main)

local toggle = button("-", 184, 2, 30, GRAY, main)
toggle.Size = UDim2.fromOffset(30, 28)

local body = make("Frame", {
	Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 1, -34),
	BackgroundTransparency = 1,
}, main)

-- 7 ô vị trí
local slots = {}
local status

local function refresh()
	for i, b in ipairs(slots) do
		b.BackgroundColor3 = (i == selected) and BLUE or GRAY
		b.Text = saved[i] and (i .. " ✓") or tostring(i)
	end
end

for i = 1, 7 do
	local col, row = (i - 1) % 4, math.floor((i - 1) / 4)
	slots[i] = button(tostring(i), 10 + col * 51, row * 40, 47, GRAY, body)
	slots[i].Activated:Connect(function()
		selected = i
		refresh()
		status.Text = "Đã chọn ô " .. i
	end)
end

make("TextLabel", {
	Text = "Tốc độ:", Position = UDim2.fromOffset(10, 84), Size = UDim2.fromOffset(70, 30),
	BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.Gotham, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
}, body)

local speedBox = make("TextBox", {
	Text = "50", PlaceholderText = "studs/giây", ClearTextOnFocus = false,
	Position = UDim2.fromOffset(80, 84), Size = UDim2.fromOffset(130, 30),
	BackgroundColor3 = GRAY, TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.Gotham, TextSize = 14, BorderSizePixel = 0,
}, body)

local saveBtn = button("LƯU VỊ TRÍ", 10, 122, 200, GREEN, body)
local tpBtn = button("TP", 10, 162, 97, BLUE, body)
local stopBtn = button("DỪNG", 113, 162, 97, RED, body)

status = make("TextLabel", {
	Text = "Chọn ô rồi bấm Lưu", Position = UDim2.fromOffset(10, 200), Size = UDim2.fromOffset(200, 22),
	BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(180, 180, 190),
	Font = Enum.Font.Gotham, TextSize = 12,
}, body)

local function getRoot()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and root and hum.Health > 0 then return root end
end

local function stopMove(msg)
	if moveConn then
		moveConn:Disconnect()
		moveConn = nil
		if msg then status.Text = msg end
	end
end

saveBtn.Activated:Connect(function()
	local root = getRoot()
	if not root then return end
	saved[selected] = root.CFrame
	refresh()
	status.Text = "Đã lưu vị trí " .. selected
end)

-- Di chuyển từ từ theo đường thẳng tới vị trí đã lưu
tpBtn.Activated:Connect(function()
	local root = getRoot()
	local target = saved[selected]
	if not root then return end
	if not target then
		status.Text = "Ô " .. selected .. " chưa lưu"
		return
	end

	stopMove()
	local pos = root.Position
	local slot = selected
	status.Text = "Đang đi tới ô " .. slot

	moveConn = RunService.Heartbeat:Connect(function(dt)
		if getRoot() ~= root then
			stopMove("Đã dừng")
			return
		end
		-- đọc tốc độ liên tục nên đổi được khi đang đi
		local speed = math.clamp(tonumber(speedBox.Text) or 50, 1, 1000)
		local offset = target.Position - pos
		local step = speed * dt

		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero

		if offset.Magnitude <= step then
			root.CFrame = target
			stopMove("Đã tới ô " .. slot)
		else
			pos += offset.Unit * step
			root.CFrame = CFrame.new(pos) * root.CFrame.Rotation
		end
	end)
end)

stopBtn.Activated:Connect(function() stopMove("Đã dừng") end)

toggle.Activated:Connect(function()
	body.Visible = not body.Visible
	toggle.Text = body.Visible and "-" or "+"
	main.Size = UDim2.fromOffset(220, body.Visible and 260 or 32)
end)

-- Kéo thả menu
local dragInput, dragStart, startPos

title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragInput, dragStart, startPos = input, input.Position, main.Position
	end
end)

UIS.InputChanged:Connect(function(input)
	if not dragInput then return end
	local isMouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1
		and input.UserInputType == Enum.UserInputType.MouseMovement
	if isMouse or input == dragInput then
		local d = input.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
			startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)

UIS.InputEnded:Connect(function(input)
	if dragInput and (input == dragInput or input.UserInputType == dragInput.UserInputType) then
		dragInput = nil
	end
end)

refresh()
