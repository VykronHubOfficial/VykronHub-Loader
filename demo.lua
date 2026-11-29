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
