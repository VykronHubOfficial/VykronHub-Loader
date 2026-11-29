-- INTERFACE SHELL — independent generic interface demo; no game automation.

local Settings = (function()
-- Generic local preferences. File access is optional; there are no network calls.
local Settings = {}

function Settings.new(namespace, userId)
    local self = {values = {}, persistent = false}
    local folder = namespace or "StarterBase"
    local path = folder .. "/preferences-" .. tostring(userId or "local") .. ".json"
    local HttpService = game:GetService("HttpService")
    if type(readfile) == "function" then
        local ok, decoded = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
        if ok and type(decoded) == "table" then self.values = decoded end
    end
    function self:Get(key, fallback)
        local value = self.values[key]
        if value == nil then return fallback end
        return value
    end
    function self:Set(key, value)
        self.values[key] = value
        if type(writefile) ~= "function" then return false, "Local files unavailable" end
        local ok, problem = pcall(function()
            if type(makefolder) == "function" then pcall(makefolder, folder) end
            writefile(path, HttpService:JSONEncode(self.values))
        end)
        self.persistent = ok
        return ok, problem
    end
    return self
end

return Settings

end)()

local UI = (function()
-- Generic Roblox interface library. No game-specific modules or actions.
local UI = {}
UI.__index = UI
local Tab = {}
Tab.__index = Tab

local Input = game:GetService("UserInputService")
local Players = game:GetService("Players")
local C = {
    bg = Color3.fromRGB(0, 14, 23), panel = Color3.fromRGB(8, 26, 34),
    field = Color3.fromRGB(9, 43, 57), line = Color3.fromRGB(0, 111, 131),
    text = Color3.fromRGB(236, 246, 250), muted = Color3.fromRGB(135, 162, 172),
    accent = Color3.fromRGB(0, 217, 255), green = Color3.fromRGB(21, 197, 113), red = Color3.fromRGB(215, 58, 58),
    warning = Color3.fromRGB(244, 192, 92),
}
local function make(class, properties, parent)
    local object = Instance.new(class)
    for key, value in pairs(properties) do object[key] = value end
    object.Parent = parent
    return object
end
local function round(object, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 5)}, object)
end
local function outline(object, color)
    make("UIStroke", {Color = color or C.line, Thickness = 1, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, object)
end
local function label(parent, text, size, color)
    return make("TextLabel", {BackgroundTransparency = 1, Text = text, TextColor3 = color or C.text,
        TextSize = size or 14, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true, Size = UDim2.new(1, 0, 0, 24)}, parent)
end
local function button(parent, text)
    local object = make("TextButton", {Text = text, Font = Enum.Font.GothamMedium, TextSize = 13,
        TextColor3 = C.text, BackgroundColor3 = C.field, BorderSizePixel = 0, AutoButtonColor = true}, parent)
    round(object, 7); outline(object)
    return object
end

function UI:Connect(signal, callback)
    local connection = signal:Connect(callback)
    self.connections[#self.connections + 1] = connection
    return connection
end
function UI:Text(node, value, property)
    property = property or "Text"
    self.bindings[#self.bindings + 1] = {node = node, value = value, property = property}
    node[property] = type(value) == "function" and tostring(value()) or tostring(value)
end
function UI:RefreshText()
    for _, binding in ipairs(self.bindings) do
        if binding.node.Parent then
            binding.node[binding.property] = type(binding.value) == "function" and tostring(binding.value()) or tostring(binding.value)
        end
    end
end
function UI:Safe(callback, ...)
    if type(callback) ~= "function" then return end
    local ok, problem = pcall(callback, ...)
    if not ok then self:SetStatus(tostring(problem):sub(1, 180), "warning") end
end
function UI:SetStatus(text, tone)
    self.status.Text = tostring(text)
    self.status.TextColor3 = tone == "warning" and C.warning or tone == "success" and C.green or C.muted
end
function UI:SelectTab(id)
    local chosen = self.tabs[id]
    if not chosen then return end
    self.selected = id
    self.pageTitle.Text = chosen.button.Label.Text
    self.pageIcon.Text = chosen.button.Icon.Text
    for key, tab in pairs(self.tabs) do
        tab.page.Visible = key == id
        tab.button.BackgroundColor3 = key == id and Color3.fromRGB(0, 124, 150) or C.panel
        tab.button.Label.TextColor3 = key == id and C.text or C.muted
        local stroke = tab.button:FindFirstChildOfClass("UIStroke"); if stroke then stroke.Transparency = key == id and 0 or 0.85 end
    end
end
function UI:Minimize(value)
    if value == nil then value = self.main.Visible end
    self.main.Visible = not value
    self.restore.Visible = value
    if value then self.modal.Visible = false end
end
function UI:Destroy()
    if self.destroyed then return end
    self.destroyed = true
    for _, connection in ipairs(self.connections) do connection:Disconnect() end
    self.gui:Destroy()
end
function UI:Layout()
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(900, 650)
    local width = math.max(240, math.min(self.width, viewport.X - 24))
    local height = math.max(260, math.min(self.height, viewport.Y - 36))
    self.main.Size = UDim2.fromOffset(width, height)
    self.nav.Position = UDim2.new(0, 12, 1, -68)
    self.nav.Size = UDim2.new(1, -24, 0, 58)
    self.content.Position = UDim2.fromOffset(12, 108)
    self.content.Size = UDim2.new(1, -24, 1, -230)
    local cell = math.max(62, (width - 28) / math.max(1, #self.order))
    for index, tab in ipairs(self.order) do
        tab.button.Position = UDim2.fromOffset((index - 1) * cell + 2, 3)
        tab.button.Size = UDim2.fromOffset(cell - 4, 50)
    end
    self.nav.CanvasSize = UDim2.fromOffset(cell * #self.order, 0)
    if self.badge then self.badge.Visible = width >= 390 end
    if self.headerTitle then
        self.headerTitle.Size = UDim2.new(1, width < 390 and -70 or -170, 0, 24)
        self.headerSubtitle.Size = UDim2.new(1, width < 390 and -70 or -170, 0, 16)
    end
    local x = self.main.Position.X.Scale * viewport.X + self.main.Position.X.Offset
    local y = self.main.Position.Y.Scale * viewport.Y + self.main.Position.Y.Offset
    self.main.Position = UDim2.fromOffset(math.clamp(x, 0, math.max(0, viewport.X - width)), math.clamp(y, 0, math.max(0, viewport.Y - height)))
end
function UI:Choose(title, options, current, callback)
    for _, object in ipairs(self.choices:GetChildren()) do if object:IsA("TextButton") then object:Destroy() end end
    self.modalTitle.Text = title
    for index, option in ipairs(options) do
        local control = button(self.choices, "")
        local icon = label(control, "◆", 16, C.accent); icon.Position = UDim2.fromOffset(10, 6); icon.Size = UDim2.fromOffset(26, 30)
        local text = label(control, tostring(option.label), 13); text.Position = UDim2.fromOffset(46, 6); text.Size = UDim2.new(1, -86, 0, 30)
        local radio = make("Frame", {Position = UDim2.new(1, -30, 0.5, -8), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1}, control)
        round(radio, 16); outline(radio, option.id == current and C.accent or C.muted)
        if option.id == current then local fill = make("Frame", {Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = C.accent, BorderSizePixel = 0}, radio); round(fill, 8) end
        control.Size = UDim2.new(1, -8, 0, 44); control.LayoutOrder = index
        -- Once removes the short-lived callback when the option is used or destroyed.
        control.Activated:Once(function()
            self.modal.Visible = false
            self:Safe(callback, option.id)
        end)
    end
    self.modal.Visible = true
end
function UI.new(options)
    options = options or {}
    local function dimension(value, fallback)
        value = tonumber(value)
        return value and value == value and value > 0 and value < 10000 and value or fallback
    end
    local self = setmetatable({connections = {}, bindings = {}, tabs = {}, order = {}, width = dimension(options.Width, 500),
        height = dimension(options.Height, 820), destroyed = false}, UI)
    local player = Players.LocalPlayer
    assert(player, "Run the interface on a client")
    local parent
    if type(gethui) == "function" then local ok, result = pcall(gethui); if ok then parent = result end end
    if not parent then parent = player:WaitForChild("PlayerGui") end
    self.gui = make("ScreenGui", {Name = "InterfaceShellGUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 50}, parent)
    self.main = make("Frame", {Name = "Window", BackgroundColor3 = C.bg, BorderSizePixel = 0,
        Position = UDim2.new(0.5, -self.width / 2, 0.5, -self.height / 2)}, self.gui)
    round(self.main, 6); outline(self.main, C.accent)
    local header = make("Frame", {Name = "Header", BackgroundTransparency = 1, Size = UDim2.new(1, -88, 0, 62), Active = true}, self.main)
    local logo = make("Frame", {Name = "Logo", Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = C.panel, BorderSizePixel = 0}, header)
    round(logo, 3); outline(logo, C.accent)
    local mark = label(logo, options.Logo or "H", 26, C.accent); mark.Font = Enum.Font.GothamBold; mark.Size = UDim2.fromScale(1, 1); mark.TextXAlignment = Enum.TextXAlignment.Center
    local title = label(header, options.Title or "MINHA HUB", 18)
    title.Font = Enum.Font.GothamBold; title.Position = UDim2.fromOffset(60, 9); title.Size = UDim2.new(1, -170, 0, 24); title.TextWrapped = false
    local subtitle = label(header, options.Subtitle or "S E U   P R O J E T O", 9, C.muted)
    subtitle.Position = UDim2.fromOffset(61, 32); subtitle.Size = UDim2.new(1, -170, 0, 16)
    self.headerTitle, self.headerSubtitle = title, subtitle
    self.badge = make("Frame", {Name = "DemoBadge", Position = UDim2.new(1, -194, 0, 10), Size = UDim2.fromOffset(108, 36), BackgroundColor3 = C.panel, BorderSizePixel = 0}, self.main)
    round(self.badge, 3); outline(self.badge)
    local badgeTitle = label(self.badge, "DEMO", 9, C.muted); badgeTitle.Position = UDim2.fromOffset(9, 1); badgeTitle.Size = UDim2.new(1, -18, 0, 16)
    local dot = make("Frame", {Position = UDim2.fromOffset(10, 23), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = C.green, BorderSizePixel = 0}, self.badge); round(dot, 7)
    local badgeValue = label(self.badge, "Local", 10, C.green); badgeValue.Position = UDim2.fromOffset(23, 17); badgeValue.Size = UDim2.new(1, -30, 0, 16)
    self.pageIcon = label(self.main, "◇", 24, C.text); self.pageIcon.Position = UDim2.fromOffset(16, 68); self.pageIcon.Size = UDim2.fromOffset(30, 28)
    self.pageTitle = label(self.main, "ABA 1", 16); self.pageTitle.Font = Enum.Font.GothamBold; self.pageTitle.Position = UDim2.fromOffset(53, 68); self.pageTitle.Size = UDim2.new(1, -70, 0, 28)
    local minimize = button(self.main, "−"); minimize.Position = UDim2.new(1, -88, 0, 14); minimize.Size = UDim2.fromOffset(32, 30)
    local close = button(self.main, "×"); close.Position = UDim2.new(1, -48, 0, 14); close.Size = UDim2.fromOffset(32, 30)
    self:Connect(minimize.Activated, function() self:Minimize(true) end)
    self:Connect(close.Activated, function() self:Destroy() end)
    self.restore = button(self.gui, "H")
    self.restore.Name = "Restore"; self.restore.Size = UDim2.fromOffset(46, 40)
    self.restore.Position = UDim2.new(0, 14, 0.5, -20); self.restore.Visible = false
    self:Connect(self.restore.Activated, function() self:Minimize(false) end)
    self.nav = make("ScrollingFrame", {Name = "Tabs", BackgroundColor3 = C.panel, BorderSizePixel = 0,
        CanvasSize = UDim2.new(), ScrollBarThickness = 2, ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarImageColor3 = C.accent}, self.main); round(self.nav, 4); outline(self.nav, C.accent)
    self.content = make("Frame", {Name = "Content", BackgroundTransparency = 1}, self.main)
    local statusPanel = make("Frame", {Name = "Activity", Position = UDim2.new(0, 12, 1, -114), Size = UDim2.new(1, -24, 0, 36), BackgroundColor3 = C.panel, BorderSizePixel = 0}, self.main)
    round(statusPanel, 4); outline(statusPanel)
    self.status = label(statusPanel, "Pronto", 11, C.muted)
    self.status.Position = UDim2.fromOffset(10, 4); self.status.Size = UDim2.new(1, -20, 0, 28)
    local resize = button(self.main, "◢"); resize.Position = UDim2.new(1, -29, 1, -29); resize.Size = UDim2.fromOffset(18, 18); resize.Position = UDim2.new(1, -19, 1, -19); resize.ZIndex = 8
    local dragging, resizing, pointer, startPosition, startSize, startInput
    local function begin(input, isResize)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
        dragging, resizing = not isResize, isResize
        pointer, startInput, startPosition = input, input.Position, self.main.Position
        startSize = self.main.AbsoluteSize
    end
    self:Connect(header.InputBegan, function(input) begin(input, false) end)
    self:Connect(resize.InputBegan, function(input) begin(input, true) end)
    self:Connect(Input.InputEnded, function(input)
        if input == pointer or input.UserInputType == Enum.UserInputType.MouseButton1 then
            local changed = dragging or resizing
            dragging, resizing = false, false
            if changed then
                self:Layout()
                self:Safe(options.OnGeometry, {width = self.main.Size.X.Offset, height = self.main.Size.Y.Offset,
                    x = self.main.Position.X.Offset, y = self.main.Position.Y.Offset})
            end
        end
    end)
    self:Connect(Input.InputChanged, function(input)
        if not dragging and not resizing then return end
        if input ~= pointer and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local delta = input.Position - startInput
        if resizing then
            self.width, self.height = math.max(280, startSize.X + delta.X), math.max(320, startSize.Y + delta.Y)
            self:Layout()
        else
            self.main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end)
    self:Connect(Input.InputBegan, function(input, processed)
        if not processed and not Input:GetFocusedTextBox() and input.KeyCode == Enum.KeyCode.RightControl then self:Minimize() end
    end)
    self.modal = make("Frame", {Name = "Picker", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.bg,
        BackgroundTransparency = 0.08, Visible = false, ZIndex = 10}, self.main); round(self.modal, 12)
    self.modalTitle = label(self.modal, "Choose", 16); self.modalTitle.Position = UDim2.fromOffset(18, 16)
    self.modalTitle.Size = UDim2.new(1, -74, 0, 30); self.modalTitle.ZIndex = 11
    local back = button(self.modal, "‹"); back.Position = UDim2.new(1, -48, 0, 16); back.Size = UDim2.fromOffset(30, 30); back.ZIndex = 11
    self:Connect(back.Activated, function() self.modal.Visible = false end)
    self.choices = make("ScrollingFrame", {Name = "Options", Position = UDim2.fromOffset(18, 62), Size = UDim2.new(1, -36, 1, -82),
        BackgroundTransparency = 1, BorderSizePixel = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollBarThickness = 3, ZIndex = 11}, self.modal)
    make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, self.choices)
    local camera = workspace.CurrentCamera
    if camera then self:Connect(camera:GetPropertyChangedSignal("ViewportSize"), function() self:Layout() end) end
    self:Layout()
    -- Place compact windows on screen, rather than retaining the desktop-sized offset.
    self.main.Position = UDim2.new(0.5, -self.main.Size.X.Offset / 2, 0.5, -self.main.Size.Y.Offset / 2)
    if type(options.Position) == "table" and type(options.Position.x) == "number" and type(options.Position.y) == "number"
        and options.Position.x == options.Position.x and options.Position.y == options.Position.y then
        self.main.Position = UDim2.fromOffset(options.Position.x, options.Position.y)
        self:Layout()
    end
    return self
end
function UI:AddTab(id, text, icon)
    assert(type(id) == "string" and not self.tabs[id], "Tab id must be unique")
    local tab = setmetatable({ui = self, count = 0}, Tab)
    tab.page = make("ScrollingFrame", {Name = id, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollBarThickness = 3, ScrollBarImageColor3 = C.line, Visible = false}, self.content)
    make("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, tab.page)
    make("UIPadding", {PaddingRight = UDim.new(0, 7), PaddingBottom = UDim.new(0, 8)}, tab.page)
    tab.button = button(self.nav, ""); tab.button.Name = id .. "Tab"
    local tabIcon = label(tab.button, icon or "◇", 20); tabIcon.Name = "Icon"; tabIcon.Position = UDim2.new(0.5, -14, 0, 1); tabIcon.Size = UDim2.fromOffset(28, 28); tabIcon.TextXAlignment = Enum.TextXAlignment.Center
    local tabLabel = label(tab.button, "", 10); tabLabel.Name = "Label"; tabLabel.Position = UDim2.new(0, 0, 0, 30); tabLabel.Size = UDim2.new(1, 0, 0, 17); tabLabel.TextXAlignment = Enum.TextXAlignment.Center
    self:Text(tabLabel, text)
    self.tabs[id] = tab; self.order[#self.order + 1] = tab
    self:Connect(tab.button.Activated, function() self:SelectTab(id) end)
    self:Layout(); if not self.selected then self:SelectTab(id) end
    return tab
end
function Tab:Row(height)
    self.count += 1
    local row = make("Frame", {Name = "Row" .. self.count, Size = UDim2.new(1, 0, 0, height or 48),
        BackgroundColor3 = C.panel, BorderSizePixel = 0, LayoutOrder = self.count}, self.page)
    round(row, 3)
    if self.group then
        row.BackgroundTransparency = 1
        make("Frame", {Position = UDim2.new(0, 4, 1, -1), Size = UDim2.new(1, -8, 0, 1), BackgroundColor3 = C.line, BorderSizePixel = 0}, row)
    else outline(row) end
    return row
end
function Tab:Label(text, muted)
    local row = self:Row(0); row.AutomaticSize = Enum.AutomaticSize.Y
    make("UIPadding", {PaddingBottom = UDim.new(0, 8)}, row)
    local textLabel = label(row, "", muted and 12 or 14, muted and C.muted or C.text)
    textLabel.Position = UDim2.fromOffset(12, 8); textLabel.Size = UDim2.new(1, -24, 0, 0)
    textLabel.AutomaticSize = Enum.AutomaticSize.Y
    self.ui:Text(textLabel, text)
    return textLabel
end
function Tab:Button(text, callback)
    local row = self:Row(46)
    local control = button(row, ""); control.Position = UDim2.fromOffset(1, 1); control.Size = UDim2.new(1, -2, 1, -2)
    self.ui:Text(control, text); self.ui:Connect(control.Activated, function() self.ui:Safe(callback) end)
    return control
end
function Tab:Toggle(text, initial, callback, options)
    options = options or {}
    local row = self:Row(62)
    local glyph = label(row, options.Icon or "◆", 18, C.muted); glyph.Position = UDim2.fromOffset(8, 9); glyph.Size = UDim2.fromOffset(26, 28)
    local caption = label(row, "", 12); caption.Font = Enum.Font.GothamBold; caption.Position = UDim2.fromOffset(42, 6); caption.Size = UDim2.new(1, -110, 0, 20)
    self.ui:Text(caption, text)
    local desc = label(row, "", 11, C.muted); desc.Position = UDim2.fromOffset(42, 26); desc.Size = UDim2.new(1, -110, 0, 30)
    self.ui:Text(desc, options.Description or "Descrição de exemplo.")
    local control = button(row, ""); control.Position = UDim2.new(1, -52, 0, 18); control.Size = UDim2.fromOffset(38, 20)
    round(control, 20); control:FindFirstChildOfClass("UIStroke").Transparency = 1
    local knob = make("Frame", {Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, control); round(knob, 16)
    local value = initial == true
    local function paint() control.BackgroundColor3 = value and C.green or C.red; knob.Position = UDim2.fromOffset(value and 20 or 2, 2) end
    local handle = {uiOwner = self.ui}
    function handle:Set(nextValue, silent) value = nextValue == true; paint(); if not silent then self.uiOwner:Safe(callback, value) end end
    function handle:Get() return value end
    self.ui:Connect(control.Activated, function() handle:Set(not value) end); paint()
    return handle
end
function Tab:Section(text, collapsed)
    local outer = self:Row(0); outer.Name = "Section" .. self.count; outer.AutomaticSize = Enum.AutomaticSize.Y
    local header = button(outer, ""); header.Position = UDim2.fromOffset(7, 5); header.Size = UDim2.new(1, -14, 0, 34); header.BackgroundColor3 = Color3.fromRGB(8, 43, 54)
    local caption = label(header, "", 12); caption.Font = Enum.Font.GothamBold; caption.Position = UDim2.fromOffset(10, 0); caption.Size = UDim2.new(1, -44, 1, 0); self.ui:Text(caption, text)
    local arrow = label(header, "⌄", 20, C.accent); arrow.Position = UDim2.new(1, -27, 0, 0); arrow.Size = UDim2.fromOffset(20, 34)
    local body = make("Frame", {Name = "Body", Position = UDim2.fromOffset(6, 45), Size = UDim2.new(1, -12, 0, 0), BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y}, outer)
    make("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2)}, body)
    make("UIPadding", {PaddingBottom = UDim.new(0, 8)}, body)
    local hidden = collapsed == true
    local function paint()
        body.Visible = not hidden; arrow.Text = hidden and "›" or "⌄"
        outer.AutomaticSize = hidden and Enum.AutomaticSize.None or Enum.AutomaticSize.Y
        outer.Size = UDim2.new(1, 0, 0, hidden and 44 or 0)
    end
    self.ui:Connect(header.Activated, function() hidden = not hidden; paint() end); paint()
    return setmetatable({ui = self.ui, page = body, count = 0, group = true, outer = outer}, Tab)
end
function Tab:Input(text, initial, callback)
    local row = self:Row(82)
    local caption = label(row, "", 12, C.muted); caption.Position = UDim2.fromOffset(12, 7); caption.Size = UDim2.new(1, -24, 0, 24)
    self.ui:Text(caption, text)
    local field = make("TextBox", {Text = tostring(initial or ""), Position = UDim2.fromOffset(12, 36), Size = UDim2.new(1, -24, 0, 34),
        BackgroundColor3 = C.field, BorderSizePixel = 0, Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.text, ClearTextOnFocus = false}, row)
    round(field, 6); outline(field)
    self.ui:Connect(field.FocusLost, function() self.ui:Safe(callback, field.Text) end)
    return field
end
function Tab:Select(text, options, initial, callback)
    local selected = initial
    local control
    local function caption()
        local name = tostring(selected)
        for _, option in ipairs(options) do if option.id == selected then name = option.label end end
        return (type(text) == "function" and text() or text) .. ": " .. name .. "  ›"
    end
    control = self:Button(caption, function()
        self.ui:Choose(type(text) == "function" and text() or text, options, selected, function(id)
            selected = id; self.ui:RefreshText(); self.ui:Safe(callback, id)
        end)
    end)
    return control
end

return UI

end)()

-- Visual shell only. Example controls modify their own UI and preferences.
local preferences = Settings.new("InterfaceShell", game:GetService("Players").LocalPlayer.UserId)
local geometry = preferences:Get("geometry", {})
if type(geometry) ~= "table" then geometry = {} end
local language = preferences:Get("language", "PT")
local function tr(pt, en) return language == "PT" and pt or en end
local env = type(getgenv) == "function" and getgenv() or _G
for _, key in ipairs({"StarterBaseDemo", "InterfaceShellDemo"}) do
    if type(env[key]) == "table" and type(env[key].Destroy) == "function" then env[key]:Destroy() end
end
local app = UI.new({Title = "MINHA HUB", Logo = "H", Subtitle = "S E U   P R O J E T O",
    Width = tonumber(geometry.width) or 500, Height = tonumber(geometry.height) or 820, Position = geometry,
    OnGeometry = function(value) preferences:Set("geometry", value) end})
env.InterfaceShellDemo = app
local actions = 0
local function exampleAction(name)
    actions += 1
    app:SetStatus(tostring(name) .. tr(" · exemplo executado: ", " · example executed: ") .. actions, "success")
end
local function option(group, number, icon)
    local key = "example_" .. number
    return group:Toggle(function() return tr("Opção de exemplo ", "Example option ") .. number end,
        preferences:Get(key, false), function(enabled)
            preferences:Set(key, enabled)
            app:SetStatus(tr("Opção ", "Option ") .. number .. (enabled and tr(" ligada · demonstração", " enabled · demo") or tr(" desligada · demonstração", " disabled · demo")), "success")
        end, {Icon = icon or "◆", Description = function() return tr("Altera somente este exemplo visual.", "Only changes this visual example.") end})
end
local first = app:AddTab("tab1", function() return tr("Aba 1", "Tab 1") end, "⚔")
local a = first:Section(function() return tr("CATEGORIA A", "CATEGORY A") end)
option(a, 1, "◇"); option(a, 2, "♧"); option(a, 3, "★")
a:Select(function() return tr("Seletor de exemplo", "Example selector") end,
    {{id = "A", label = "Exemplo A"}, {id = "B", label = "Exemplo B"}, {id = "C", label = "Exemplo C"}}, "A", function(id) exampleAction("Exemplo " .. id) end)
local b = first:Section(function() return tr("CATEGORIA B", "CATEGORY B") end)
option(b, 4, "✦"); option(b, 5, "♜")
local c = first:Section(function() return tr("CATEGORIA C", "CATEGORY C") end, true)
option(c, 6, "☷")

local second = app:AddTab("tab2", function() return tr("Aba 2", "Tab 2") end, "🛡")
local panel = second:Section(function() return tr("PAINEL DE EXEMPLO", "EXAMPLE PANEL") end)
panel:Label(function() return tr("Título de exemplo\nDescrição editável do seu painel.", "Example title\nEditable description for your panel.") end)
panel:Select(function() return tr("Modo de exemplo", "Example mode") end,
    {{id = "1", label = "Exemplo 1"}, {id = "2", label = "Exemplo 2"}}, "1", function(id) exampleAction("Modo " .. id) end)
option(panel, 7, "▷"); option(panel, 8, "↻")
panel:Button(function() return tr("Botão de exemplo", "Example button") end, function() exampleAction(tr("Botão", "Button")) end)

local third = app:AddTab("tab3", function() return tr("Aba 3", "Tab 3") end, "⚒")
local cards = third:Section(function() return tr("ITENS DE EXEMPLO", "EXAMPLE ITEMS") end)
for _, name in ipairs({"A", "B", "C"}) do
    cards:Button("◇  Exemplo " .. name .. "  ›", function()
        app:Choose("Exemplo " .. name, {{id = "1", label = "Primeira opção"}, {id = "2", label = "Segunda opção"}}, "1", function(id) exampleAction(name .. " / " .. id) end)
    end)
end
local fields = third:Section(function() return tr("CAMPOS", "FIELDS") end)
fields:Input(function() return tr("Quantidade de exemplo", "Example quantity") end, "0", function(text) app:SetStatus(tr("Valor informado: ", "Value entered: ") .. text) end)

local fourth = app:AddTab("tab4", function() return tr("Aba 4", "Tab 4") end, "⭐")
local list = fourth:Section(function() return tr("LISTA DE EXEMPLO", "EXAMPLE LIST") end)
option(list, 9, "1"); option(list, 10, "2"); option(list, 11, "3")
list:Button(function() return tr("Limpar contador de exemplos", "Clear example counter") end, function() actions = 0; app:SetStatus(tr("Contador zerado.", "Counter cleared.")) end)

local fifth = app:AddTab("tab5", function() return tr("Aba 5", "Tab 5") end, "↔")
local controls = fifth:Section(function() return tr("CONTROLES", "CONTROLS") end)
controls:Input(function() return tr("Nome de exemplo", "Example name") end, preferences:Get("exampleText", "Exemplo"), function(text)
    preferences:Set("exampleText", text); app:SetStatus(tr("Texto salvo: ", "Text saved: ") .. text:sub(1, 65))
end)
option(controls, 12, "◇")
controls:Button(function() return tr("Confirmar exemplo", "Confirm example") end, function() exampleAction("Confirmar") end)

local sixth = app:AddTab("tab6", function() return tr("Aba 6", "Tab 6") end, "🎁")
local examples = sixth:Section(function() return tr("EXEMPLOS ADICIONAIS", "MORE EXAMPLES") end)
option(examples, 13, "✦"); option(examples, 14, "☆")
examples:Button(function() return tr("Mostrar aviso", "Show warning") end, function()
    app:SetStatus(tr("Aviso de exemplo. Nenhuma ação no jogo.", "Example warning. No gameplay action."), "warning")
end)

local seventh = app:AddTab("tab7", function() return tr("Aba 7", "Tab 7") end, "⚙")
local settings = seventh:Section(function() return tr("AJUSTES DA INTERFACE", "INTERFACE SETTINGS") end)
settings:Select(function() return tr("Idioma", "Language") end, {{id = "PT", label = "Português"}, {id = "EN", label = "English"}}, language, function(id)
    language = id; preferences:Set("language", id); app:RefreshText(); app:SelectTab("tab7"); app:SetStatus(tr("Idioma atualizado.", "Language updated."), "success")
end)
settings:Button(function() return tr("Minimizar", "Minimize") end, function() app:Minimize(true) end)
settings:Label(function() return tr("Arraste pelo cabeçalho e redimensione pelo canto. Right Ctrl minimiza/restaura. Os exemplos não executam ações no jogo.",
    "Drag the header and resize the corner. Right Ctrl minimizes/restores. Examples do not perform gameplay actions.") end, true)
app:SelectTab("tab1")
app:SetStatus(tr("Interface de exemplo · aguardando interação", "Example interface · waiting for interaction"))
return app
