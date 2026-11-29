-- STARTER UI — independent generic interface demo; no game automation.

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
    bg = Color3.fromRGB(15, 19, 29), panel = Color3.fromRGB(23, 29, 42),
    field = Color3.fromRGB(29, 37, 53), line = Color3.fromRGB(53, 67, 89),
    text = Color3.fromRGB(235, 240, 249), muted = Color3.fromRGB(153, 169, 191),
    accent = Color3.fromRGB(104, 158, 255), green = Color3.fromRGB(67, 195, 142),
    warning = Color3.fromRGB(244, 192, 92),
}
local function make(class, properties, parent)
    local object = Instance.new(class)
    for key, value in pairs(properties) do object[key] = value end
    object.Parent = parent
    return object
end
local function round(object, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, object)
end
local function outline(object, color)
    make("UIStroke", {Color = color or C.line, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, object)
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
    for key, tab in pairs(self.tabs) do
        tab.page.Visible = key == id
        tab.button.BackgroundColor3 = key == id and C.field or C.panel
        tab.button.TextColor3 = key == id and C.accent or C.muted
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
    local compact = width < 580
    if compact then
        self.nav.Position = UDim2.fromOffset(12, 64)
        self.nav.Size = UDim2.new(1, -24, 0, 38)
        self.content.Position = UDim2.fromOffset(12, 116)
        self.content.Size = UDim2.new(1, -24, 1, -168)
    else
        self.nav.Position = UDim2.fromOffset(12, 70)
        self.nav.Size = UDim2.fromOffset(142, height - 126)
        self.content.Position = UDim2.fromOffset(168, 70)
        self.content.Size = UDim2.new(1, -182, 1, -126)
    end
    for index, tab in ipairs(self.order) do
        tab.button.Position = compact and UDim2.new((index - 1) / #self.order, 2, 0, 0) or UDim2.fromOffset(0, (index - 1) * 44)
        tab.button.Size = compact and UDim2.new(1 / #self.order, -4, 1, 0) or UDim2.new(1, 0, 0, 36)
    end
    local x = self.main.Position.X.Scale * viewport.X + self.main.Position.X.Offset
    local y = self.main.Position.Y.Scale * viewport.Y + self.main.Position.Y.Offset
    self.main.Position = UDim2.fromOffset(math.clamp(x, 0, math.max(0, viewport.X - width)), math.clamp(y, 0, math.max(0, viewport.Y - height)))
end
function UI:Choose(title, options, current, callback)
    for _, object in ipairs(self.choices:GetChildren()) do if object:IsA("TextButton") then object:Destroy() end end
    self.modalTitle.Text = title
    for index, option in ipairs(options) do
        local control = button(self.choices, (option.id == current and "•  " or "") .. tostring(option.label))
        control.Size = UDim2.new(1, -8, 0, 36); control.LayoutOrder = index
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
    local self = setmetatable({connections = {}, bindings = {}, tabs = {}, order = {}, width = dimension(options.Width, 720),
        height = dimension(options.Height, 500), destroyed = false}, UI)
    local player = Players.LocalPlayer
    assert(player, "Run the interface on a client")
    local parent
    if type(gethui) == "function" then local ok, result = pcall(gethui); if ok then parent = result end end
    if not parent then parent = player:WaitForChild("PlayerGui") end
    self.gui = make("ScreenGui", {Name = "StarterBaseGUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 50}, parent)
    self.main = make("Frame", {Name = "Window", BackgroundColor3 = C.bg, BorderSizePixel = 0,
        Position = UDim2.new(0.5, -self.width / 2, 0.5, -self.height / 2)}, self.gui)
    round(self.main, 12); outline(self.main)
    local header = make("Frame", {Name = "Header", BackgroundTransparency = 1, Size = UDim2.new(1, -100, 0, 58), Active = true}, self.main)
    local title = label(header, options.Title or "STARTER UI", 18)
    title.Font = Enum.Font.GothamBold; title.Position = UDim2.fromOffset(18, 11); title.Size = UDim2.new(1, -24, 0, 24)
    local subtitle = label(header, options.Subtitle or "Independent interface base", 11, C.muted)
    subtitle.Position = UDim2.fromOffset(18, 35); subtitle.Size = UDim2.new(1, -24, 0, 18)
    self.headerTitle, self.headerSubtitle = title, subtitle
    local minimize = button(self.main, "−"); minimize.Position = UDim2.new(1, -88, 0, 14); minimize.Size = UDim2.fromOffset(32, 30)
    local close = button(self.main, "×"); close.Position = UDim2.new(1, -48, 0, 14); close.Size = UDim2.fromOffset(32, 30)
    self:Connect(minimize.Activated, function() self:Minimize(true) end)
    self:Connect(close.Activated, function() self:Destroy() end)
    self.restore = button(self.gui, "S")
    self.restore.Name = "Restore"; self.restore.Size = UDim2.fromOffset(46, 40)
    self.restore.Position = UDim2.new(0, 14, 0.5, -20); self.restore.Visible = false
    self:Connect(self.restore.Activated, function() self:Minimize(false) end)
    self.nav = make("Frame", {Name = "Tabs", BackgroundColor3 = C.panel, BorderSizePixel = 0}, self.main); round(self.nav)
    self.content = make("Frame", {Name = "Content", BackgroundTransparency = 1}, self.main)
    self.status = label(self.main, "Ready", 12, C.muted)
    self.status.Position = UDim2.new(0, 18, 1, -40); self.status.Size = UDim2.new(1, -54, 0, 28)
    local resize = button(self.main, "◢"); resize.Position = UDim2.new(1, -29, 1, -29); resize.Size = UDim2.fromOffset(24, 24)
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
function UI:AddTab(id, text)
    assert(type(id) == "string" and not self.tabs[id], "Tab id must be unique")
    local tab = setmetatable({ui = self, count = 0}, Tab)
    tab.page = make("ScrollingFrame", {Name = id, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollBarThickness = 3, ScrollBarImageColor3 = C.line, Visible = false}, self.content)
    make("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, tab.page)
    make("UIPadding", {PaddingRight = UDim.new(0, 7), PaddingBottom = UDim.new(0, 8)}, tab.page)
    tab.button = button(self.nav, ""); self:Text(tab.button, text)
    self.tabs[id] = tab; self.order[#self.order + 1] = tab
    self:Connect(tab.button.Activated, function() self:SelectTab(id) end)
    self:Layout(); if not self.selected then self:SelectTab(id) end
    return tab
end
function Tab:Row(height)
    self.count += 1
    local row = make("Frame", {Name = "Row" .. self.count, Size = UDim2.new(1, 0, 0, height or 48),
        BackgroundColor3 = C.panel, BorderSizePixel = 0, LayoutOrder = self.count}, self.page)
    round(row)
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
function Tab:Toggle(text, initial, callback)
    local row = self:Row(52)
    local caption = label(row, "", 13); caption.Position = UDim2.fromOffset(12, 8); caption.Size = UDim2.new(1, -82, 0, 36)
    self.ui:Text(caption, text)
    local control = button(row, ""); control.Position = UDim2.new(1, -58, 0, 14); control.Size = UDim2.fromOffset(44, 24)
    local knob = make("Frame", {Size = UDim2.fromOffset(18, 18), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, control); round(knob, 18)
    local value = initial == true
    local function paint() control.BackgroundColor3 = value and C.green or C.line; knob.Position = UDim2.fromOffset(value and 23 or 3, 3) end
    local handle = {}
    function handle:Set(nextValue, silent) value = nextValue == true; paint(); if not silent then row:SetAttribute("Value", value); self.uiOwner:Safe(callback, value) end end
    function handle:Get() return value end
    handle.uiOwner = self.ui
    self.ui:Connect(control.Activated, function() handle:Set(not value) end); paint()
    return handle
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

-- Neutral demonstration. Every callback affects this interface only.
local Players = game:GetService("Players")
local preferences = Settings.new("StarterBase", Players.LocalPlayer.UserId)
local geometry = preferences:Get("geometry", {})
if type(geometry) ~= "table" then geometry = {} end
local language = preferences:Get("language", "PT")
local function tr(pt, en) return language == "PT" and pt or en end
local env = type(getgenv) == "function" and getgenv() or _G
if type(env.StarterBaseDemo) == "table" and type(env.StarterBaseDemo.Destroy) == "function" then
    env.StarterBaseDemo:Destroy()
end
local app = UI.new({Title = "STARTER UI", Subtitle = "BASE INDEPENDENTE / INDEPENDENT BASE",
    Width = tonumber(geometry.width) or 720, Height = tonumber(geometry.height) or 500,
    Position = geometry, OnGeometry = function(value) preferences:Set("geometry", value) end})
env.StarterBaseDemo = app
local clicks = 0
local home = app:AddTab("home", function() return tr("Início", "Home") end)
home:Label(function() return tr("Sua interface começa aqui.", "Your interface starts here.") end)
home:Label(function() return tr("Interface genérica e editável. Os exemplos abaixo só atualizam esta janela.",
    "A generic, editable interface. The examples below only update this window.") end, true)
home:Label(function() return tr("Cliques de demonstração: ", "Demo clicks: ") .. clicks end)
home:Button(function() return tr("Testar botão", "Test button") end, function()
    clicks += 1; app:RefreshText()
    app:SetStatus(tr("Botão funcionando. Contador: ", "Button working. Counter: ") .. clicks, "success")
end)
local controls = app:AddTab("controls", function() return tr("Componentes", "Components") end)
controls:Toggle(function() return tr("Opção de exemplo", "Example option") end, preferences:Get("exampleEnabled", false), function(enabled)
    local saved = preferences:Set("exampleEnabled", enabled)
    app:SetStatus((enabled and tr("Opção ligada", "Option enabled") or tr("Opção desligada", "Option disabled"))
        .. (saved and tr(" · preferência salva", " · preference saved") or tr(" · apenas nesta sessão", " · this session only")), "success")
end)
controls:Input(function() return tr("Texto de exemplo", "Example text") end, preferences:Get("exampleText", "Olá!"), function(text)
    preferences:Set("exampleText", text)
    app:SetStatus(tr("Texto recebido: ", "Text received: ") .. text:sub(1, 80))
end)
controls:Select(function() return tr("Seletor de exemplo", "Example selector") end,
    {{id = "A", label = "A"}, {id = "B", label = "B"}, {id = "C", label = "C"}}, preferences:Get("exampleSelection", "A"), function(id)
        preferences:Set("exampleSelection", id); app:SetStatus(tr("Selecionado: ", "Selected: ") .. id, "success")
end)
controls:Button(function() return tr("Mostrar aviso de exemplo", "Show example warning") end, function()
    app:SetStatus(tr("Este é um aviso de demonstração.", "This is a demonstration warning."), "warning")
end)
local settings = app:AddTab("settings", function() return tr("Ajustes", "Settings") end)
settings:Select(function() return tr("Idioma", "Language") end, {{id = "PT", label = "Português"}, {id = "EN", label = "English"}}, language, function(id)
    language = id; preferences:Set("language", id); app:RefreshText()
    app:SetStatus(tr("Idioma atualizado.", "Language updated."), "success")
end)
settings:Label(function() return tr("Arraste pelo cabeçalho. Redimensione pelo canto inferior direito. Right Ctrl minimiza ou restaura.",
    "Drag the header. Resize from the bottom-right corner. Right Ctrl minimizes or restores.") end, true)
settings:Button(function() return tr("Minimizar interface", "Minimize interface") end, function() app:Minimize(true) end)
app:SelectTab("home")
app:SetStatus(tr("Pronto · base independente carregada", "Ready · independent base loaded"), "success")
return app
